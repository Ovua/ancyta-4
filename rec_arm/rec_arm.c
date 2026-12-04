#include "rec_arm.h"
#include <stdio.h>
#include <string.h>

static const char ERRT[7][8] = {"NO PAD ", "NO MEM ", "DIGITAL", "NO SLOT", "LOOP?  ", "TOO LNG", "MISSED "};

static void pad_text(int pad, char *o)
{
    o[0] = (char)('A' + (pad >> 4));
    o[1] = (char)('0' + ((pad & 15) + 1) / 10);
    o[2] = (char)('0' + ((pad & 15) + 1) % 10);
}

void ra_build_texts(rec_arm_t *r)
{
    if (r->err && r->err <= E_MISS) memcpy(r->t0, ERRT[r->err - 1], 7);
    else if (!r->err && (r->flags & F_TAKEOK)) {
        pad_text(r->pad, r->t0);
        memcpy(r->t0 + 3, " OK ", 4);
    } else
        memcpy(r->t0, "OFF    ", 7);
    r->t0[7] = 0;
    pad_text(r->pad, r->t1);
    r->t1[3] = ' ';
    const char *s = r->state == ST_WAIT ? "RDY" : r->state == ST_REC ? "REC" : (r->state == ST_OPEN || r->state == ST_BUSY) ? "..." : "   ";
    memcpy(r->t1 + 4, s, 3);
    r->t1[7] = 0;
}

static void post_dirty(rec_arm_t *r)
{
    r->flags |= F_DIRTY;
    os_wake_main();
}

static int rec_mode(void) { return os->seq_state == 8 || os->seq_state == 0x0A; }

static int loop_ok(void)
{
    return os->loop_on && os->loop_bar == 1 && os->loop_start == 0;
}

static uint16_t pass_ticks(void)
{
    uint32_t d = os->loop_end - os->loop_start;
    return d > 0xFFFF ? 0 : (uint16_t)d;
}

int ra_thr_scan(const rec_arm_t *r, uint16_t to, int16_t th)
{
    int32_t t = (int32_t)th * 0x147;
    for (uint16_t i = r->scan; i != to;) {
        if (i >= RING) {
            i = 0;
            if (i == to) break;
        }
        int32_t v = os_ring[i];
        if (v < 0) v = -v;
        if ((int16_t)t <= (int16_t)v) return 1;
        i++;
    }
    return 0;
}

static void send_note(rec_arm_t *r, int on)
{
    r->pkt[0] = on ? 0x90 : 0x80;
    r->pkt[1] = os->trk;
    r->pkt[2] = (uint8_t)os_pad_note(r->pad);
    r->pkt[3] = on ? 0x7F : 0x40;
    r->pkt[4] = on ? 0x40 : 0x00;
    os_note_event(r->pkt);
}

int16_t ra_calc_d(void)
{
    int f = os->tc_pos, s = os->tc_s;
    if (!f || f == s) return 0;
    if (os->tc_win == 1) return (int16_t)(f >= s ? s - f : -f);
    if (os->tc_win != 0) return 0;
    return (int16_t)(f >= s ? (os->tc_2g & 0xFF) - f : s - f);
}

uint32_t ra_ticks2frames(uint16_t c, uint16_t t)
{
    uint64_t n = (uint64_t)c * 0x434A9;
    return (uint32_t)(n / t);
}

int ra_calc_take(rec_arm_t *r, uint16_t ticks, uint16_t *rt)
{
    if (!ticks) return -1;
    uint16_t t = os_tempo_tenths();
    if (!t) return -1;
    r->n = ra_ticks2frames(ticks, t);
    if ((r->n >> 16) >= 4410) return -1;
    uint32_t q = (r->n + 4409) / 4410;
    uint16_t mx = os_rec_time_max();
    if (!os->stereo) mx <<= 1;
    if (q > mx) return -1;
    *rt = (uint16_t)q;
    return 0;
}

static void note_seen(rec_arm_t *r)
{
    uint32_t lin;
    if (!os_note_written(r->pkt[2], &lin)) return;
    r->plin = lin;
    r->f3 |= F3_SEEN;
}

static void note_release(rec_arm_t *r)
{
    if (!(r->f2 & F2_NOTE)) return;
    r->f2 &= ~F2_NOTE;
    send_note(r, 0);
}

static uint16_t win_end(const rec_arm_t *r)
{
    if (r->f3 & F3_ERAS) {
        int e = r->pass + r->d;
        if (e >= r->pass - 1) return (uint16_t)e;
    }
    return (uint16_t)(r->pass - 1);
}

static void tbl_commit(rec_arm_t *r, rec_table_t *tb)
{
    if (r->pad >= 64) return;
    note_pos_t p = {0, 0, r->pkt[1]};
    if (r->f3 & F3_FOUND) {
        p.bar = tb->now.bar;
        p.tick = tb->now.tick;
    }
    tb->last[r->pad] = p;
}

static void punch_out(void)
{
    uint8_t m = os->transport & 0x3F;
    if (m != 0x10 && m != 0x04) return;
    os->transport = 1;
    os_transport_leds();
}

static void pass_end_now(rec_arm_t *r, rec_table_t *tb)
{
    if (!(r->f3 & (F3_CNT | F3_POUT | F3_PREQ))) return;
    if (r->f3 & F3_CNT) tbl_commit(r, tb);
    r->f3 &= ~(F3_CNT | F3_POUT | F3_PREQ | F3_ERAS);
    note_release(r);
    punch_out();
}

void ra_engine(rec_arm_t *r, rec_table_t *tb)
{
    if (r->f3 & F3_CNT) {
        if (!(r->f3 & F3_SEEN)) note_seen(r);
        r->ncnt++;
        if (!(r->f2 & F2_HOLD) && r->state == ST_REC && r->ncnt >= r->holdat) {
            os->seq_lock++;
            r->f2 |= F2_HOLD;
        } else if (r->ncnt >= r->pass) {
            note_release(r);
            if (r->ncnt > win_end(r)) {
                tbl_commit(r, tb);
                r->f3 &= ~(F3_CNT | F3_ERAS);
                if (r->f3 & F3_POUT) {
                    r->f3 |= F3_PREQ;
                    os_wake_main();
                }
            }
        }
    }
    switch (r->state) {
    case ST_REC:
        if (os->ns_state == 3 || (os->ns_state == 2 && (uint16_t)(os->rec_time * 10) <= os->tick)) os_wake_main();
        return;
    case ST_OPEN:
        if ((uint16_t)(os->tick - r->wst) >= WARM) os_wake_main();
        return;
    case ST_WAIT:
        break;
    default:
        return;
    }
    if ((r->flags & F_LATCH) || (r->f2 & F2_CANC)) {
        os_wake_main();
        return;
    }
    if (r->f3 & F3_CNT) return;
    uint16_t pass = pass_ticks();
    if (!rec_mode() || !loop_ok() || os->seq_busy || (!os->seq_free_hi && os->seq_free_lo < 0x20) || !pass) {
        r->flags &= ~F_SCAN;
        return;
    }
    uint16_t idx = os_dma_index(), now = os->tick;
    if (!(r->flags & F_SCAN) || (uint16_t)(now - r->ptick) > 5 || !ra_thr_scan(r, idx, (int8_t)os->threshold)) {
        r->flags |= F_SCAN;
        r->scan = r->pidx = idx;
        r->ptick = now;
        return;
    }
    uint16_t rt;
    if (ra_calc_take(r, pass, &rt)) {
        r->err = E_LONG;
        r->flags &= ~F_SCAN;
        r->f2 |= F2_CANC;
        os_wake_main();
        return;
    }
    r->pass = pass;
    r->ncnt = 0;
    int16_t d = ra_calc_d();
    send_note(r, 1);
    r->f2 |= F2_NOTE;
    r->lpos = r->pidx;
    r->ltick = r->ptick;
    r->d = d;
    uint8_t f3 = F3_CNT;
    uint16_t c = pass, ad = (uint16_t)(d < 0 ? -d : d);
    if (ad < pass / 4) {
        f3 |= F3_ERAS;
        if (d < 0) c = (uint16_t)(c - ad);
    }
    r->f3 = f3;
    tb->now.bar = 0;
    uint16_t m = (uint16_t)(os_tempo_tenths() / 125 + 2);
    r->holdat = m < c / 2 ? (uint16_t)(c - m) : 0xFFFF;
    r->flags &= ~F_SCAN;
    r->flags |= F_LATCH;
    os_wake_main();
}

int ra_erase_decide(rec_arm_t *r, rec_table_t *tb, uint32_t lin, uint8_t note, uint8_t trk, uint8_t vel, uint8_t var)
{
    if (!(r->f3 & F3_ERAS) || note != r->pkt[2] || trk != r->pkt[1]) return 0;
    int isnew = (r->f3 & F3_SEEN) && lin + 4 == r->plin;
    if (!isnew && !(r->f3 & F3_FOUND) && (uint16_t)(r->pass + r->d) == r->ncnt) isnew = 1;
    if (isnew) {
        r->f3 |= F3_FOUND;
        tb->now.bar = (uint16_t)(os->bar + 1);
        tb->now.tick = os->btick;
        return 0;
    }
    if ((r->f3 & F3_DROP) || r->pad >= 64 || vel != 0x7F || var != 0x40) return 0;
    note_pos_t *p = &tb->last[r->pad];
    if (p->bar != os->bar + 1 || p->tick != os->btick || p->track != trk) return 0;
    r->f3 |= F3_DROP;
    return 1;
}

void ra_build_name(int n, char out[17])
{
    memset(out, 0, 17);
    snprintf(out, 17, "LIVE%02d", n % 100);
}

static void restore_user(rec_arm_t *r)
{
    if (!(r->flags & F_SAVED)) return;
    os->pre_rec = r->save_pre;
    os->rec_time = r->save_rt;
    r->flags &= ~F_SAVED;
}

static void seq_resume(void)
{
    if (os->seq_lock) os->seq_lock--;
}

static void hold_release(rec_arm_t *r)
{
    if (!(r->f2 & F2_HOLD)) return;
    r->f2 &= ~F2_HOLD;
    seq_resume();
}

static void ns_exit(rec_arm_t *r, int kept)
{
    os_input_open(0);
    if (!kept) os_free_sound(r->slot);
    r->flags &= ~F_VRES;
}

static void unmute_pad(rec_arm_t *r)
{
    if (!(r->flags & F_MUTED)) return;
    r->flags &= ~F_MUTED;
    uint8_t *v = os_pad_voice(r->pad);
    if (*v == 0xFF) *v = r->olds;
}

void ra_cancel(rec_arm_t *r)
{
    if (r->state != ST_OPEN && r->state != ST_WAIT && r->state != ST_REC) return;
    r->state = ST_BUSY;
    r->flags &= ~F_LATCH;
    os->ns_state = 0;
    r->f3 = 0;
    os->seq_lock++;
    note_release(r);
    ns_exit(r, 0);
    seq_resume();
    hold_release(r);
    unmute_pad(r);
    r->state = ST_OFF;
    r->fval = 0;
    restore_user(r);
    post_dirty(r);
}

int ra_arm(rec_arm_t *r)
{
    r->err = 0;
    if (os->digital) { r->err = E_DIGIT; return -1; }
    r->pad &= 0x3F;
    if (!loop_ok()) { r->err = E_LOOP; return -1; }
    r->flags &= ~(F_SCAN | F_LATCH | F_MUTED);
    r->f2 = r->f3 = 0;
    r->state = ST_BUSY;
    ra_build_texts(r);
    os_redraw_field();
    os->monitor = 1;
    os->seq_lock++;
    uint32_t fr = os_free_samples();
    if (fr < 0x4020) { r->err = E_NOMEM; goto err; }
    char name[17];
    int slot = -1;
    for (int n = 1; n < 100; n++) {
        ra_build_name(n, name);
        slot = os_alloc_sound(name, fr, 0);
        if (slot != -1) break;
    }
    if (slot < 0) { r->err = slot == -3 || slot == -1 ? E_NOSLOT : E_NOMEM; goto err; }
    r->slot = (uint16_t)slot;
    os_ns_geometry(r);
    os_input_open(1);
    seq_resume();
    os->ns_state = 0;
    r->flags |= F_VRES;
    r->tick = r->wst = os->tick;
    r->state = ST_OPEN;
    uint16_t pass = pass_ticks(), rt;
    if (pass && ra_calc_take(r, pass, &rt)) {
        r->err = E_LONG;
        ra_cancel(r);
        return -1;
    }
    post_dirty(r);
    return 0;
err:
    seq_resume();
    r->state = ST_OFF;
    return -1;
}

void ra_field_change(rec_arm_t *r)
{
    if (r->state == ST_BUSY) goto draw;
    if (r->state == ST_OFF) {
        if (!r->fval) {
            r->err = 0;
            r->flags &= ~F_TAKEOK;
        } else if (r->f3 & (F3_CNT | F3_POUT | F3_PREQ)) r->fval = 0;
        else {
            if ((r->flags & F_TAKEOK) && r->pad < 0x3F) r->pad++;
            r->flags &= ~F_TAKEOK;
            if (ra_arm(r)) r->fval = 0;
        }
        goto draw;
    }
    uint8_t v = r->fval;
    r->fval = 1;
    if (r->state == ST_REC || (r->flags & F_LATCH)) {
        if (!v) { r->err = 0; ra_cancel(r); }
    } else if (!v) {
        if (!r->pad) { r->err = 0; ra_cancel(r); }
        else r->pad--;
    } else if (v == 2 && r->pad < 0x3F)
        r->pad++;
draw:
    ra_build_texts(r);
    r->flags &= ~F_DIRTY;
    os_redraw_field();
}

static void ns_take(rec_arm_t *r)
{
    r->flags &= ~F_LATCH;
    uint16_t rt;
    if ((uint16_t)(os->tick - r->ltick) > LATE) goto miss;
    if (ra_calc_take(r, r->pass, &rt)) {
        r->err = E_LONG;
        ra_cancel(r);
        return;
    }
    os->seq_lock++;
    if ((uint16_t)(os->tick - r->ltick) > LATE) {
        seq_resume();
        goto miss;
    }
    r->save_pre = os->pre_rec;
    r->save_rt = os->rec_time;
    r->flags |= F_SAVED;
    os->pre_rec = 0;
    os->rec_time = rt;
    os_ns_start(r, r->lpos);
    seq_resume();
    uint8_t *v = os_pad_voice(r->pad);
    r->olds = *v;
    *v = 0xFF;
    r->flags |= F_MUTED;
    r->state = ST_REC;
    post_dirty(r);
    return;
miss:
    r->err = E_MISS;
    ra_cancel(r);
}

static void ns_finish(rec_arm_t *r)
{
    r->state = ST_BUSY;
    ra_build_texts(r);
    os_redraw_field();
    os->seq_lock++;
    os_ns_finish();
    os_sound_keep(r->slot, r->n - 1);
    os->ns_state = 4;
    ns_exit(r, 1);
    seq_resume();
    uint8_t *v = os_pad_voice(r->pad);
    v[0] = (uint8_t)r->slot;
    v[6] = 0;
    r->flags &= ~F_MUTED;
    r->flags |= F_TAKEOK;
    r->fval = 0;
    r->state = ST_OFF;
    restore_user(r);
    if (r->f3 & F3_CNT) r->f3 |= F3_POUT;
    else {
        note_release(r);
        punch_out();
    }
    hold_release(r);
    post_dirty(r);
}

void ra_poll(rec_arm_t *r, rec_table_t *tb)
{
    (void)tb;
    if (r->f3 & F3_PREQ) {
        r->f3 &= ~(F3_PREQ | F3_POUT);
        punch_out();
    }
    if (r->f2 & F2_CANC) {
        r->f2 &= ~F2_CANC;
        ra_cancel(r);
        return;
    }
    if (r->state != ST_OPEN && r->state != ST_WAIT && r->state != ST_REC) return;
    if (os->tick == r->tick) return;
    r->tick = os->tick;
    if (r->state == ST_REC && os->ns_state == 2 && (uint16_t)(os->rec_time * 10) <= os->tick) os_ns_tick();
    if (r->state == ST_OPEN) {
        if ((uint16_t)(os->tick - r->wst) < WARM) return;
        r->state = ST_WAIT;
        post_dirty(r);
        return;
    }
    if (r->state == ST_WAIT) {
        if (r->flags & F_LATCH) ns_take(r);
        return;
    }
    if (os->ns_state == 3) ns_finish(r);
}

void ra_main_exit(rec_arm_t *r, rec_table_t *tb)
{
    r->err = 0;
    ra_cancel(r);
    pass_end_now(r, tb);
    r->flags &= F_VRES;
}

int ra_voice_reserved(const rec_arm_t *r, int v)
{
    return (r->flags & F_VRES) && (v == 0 || v == 3 || v == 0x10 || v == 0x1F);
}
