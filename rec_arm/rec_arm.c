#include "rec_arm.h"
#include <stdio.h>
#include <string.h>

static const char ERRT[7][8] = {"NO PAD ", "NO MEM ", "DIGITAL", "NO SLOT", "LOOP?  ", "TOO LNG", "MISSED "};

static void padtxt(int pad, char *o)
{
    o[0] = (char)('A' + (pad >> 4));
    o[1] = (char)('0' + ((pad & 15) + 1) / 10);
    o[2] = (char)('0' + ((pad & 15) + 1) % 10);
}

void rabldtxt(RECARM *r)
{
    if (r->err && r->err <= E_MISS) memcpy(r->t0, ERRT[r->err - 1], 7);
    else if (!r->err && (r->flags & F_TAKEOK)) {
        padtxt(r->pad, r->t0);
        memcpy(r->t0 + 3, " OK ", 4);
    } else
        memcpy(r->t0, "OFF    ", 7);
    r->t0[7] = 0;
    padtxt(r->pad, r->t1);
    r->t1[3] = ' ';
    const char *s = r->state == ST_WAIT ? "RDY" : r->state == ST_REC ? "REC" : (r->state == ST_OPEN || r->state == ST_BUSY) ? "..." : "   ";
    memcpy(r->t1 + 4, s, 3);
    r->t1[7] = 0;
}

static void postdirty(RECARM *r)
{
    r->flags |= F_DIRTY;
    oswakemain();
}

static int recmode(void) { return os->seqsta == 8 || os->seqsta == 0x0A; }

static int loopok(void)
{
    return os->loopon && os->loopbar == 1 && os->loopst == 0;
}

static uint16_t passticks(void)
{
    uint32_t d = os->loopend - os->loopst;
    return d > 0xFFFF ? 0 : (uint16_t)d;
}

int rathrscan(const RECARM *r, uint16_t to, int16_t th)
{
    int32_t t = (int32_t)th * 0x147;
    for (uint16_t i = r->scan; i != to;) {
        if (i >= RING) {
            i = 0;
            if (i == to) break;
        }
        int32_t v = osring[i];
        if (v < 0) v = -v;
        if ((int16_t)t <= (int16_t)v) return 1;
        i++;
    }
    return 0;
}

static void sendnote(RECARM *r, int on)
{
    r->pkt[0] = on ? 0x90 : 0x80;
    r->pkt[1] = os->trk;
    r->pkt[2] = (uint8_t)ospadnote(r->pad);
    r->pkt[3] = on ? 0x7F : 0x40;
    r->pkt[4] = on ? 0x40 : 0x00;
    osnoteev(r->pkt);
}

int16_t racalcd(void)
{
    int f = os->tcpos, s = os->tcs;
    if (!f || f == s) return 0;
    if (os->tcwin == 1) return (int16_t)(f >= s ? s - f : -f);
    if (os->tcwin != 0) return 0;
    return (int16_t)(f >= s ? (os->tc2g & 0xFF) - f : s - f);
}

uint32_t raticks2frames(uint16_t c, uint16_t t)
{
    uint64_t n = (uint64_t)c * 0x434A9;
    return (uint32_t)(n / t);
}

int racalctake(RECARM *r, uint16_t ticks, uint16_t *rt)
{
    if (!ticks) return -1;
    uint16_t t = ostmpotenths();
    if (!t) return -1;
    r->n = raticks2frames(ticks, t);
    if ((r->n >> 16) >= 4410) return -1;
    uint32_t q = (r->n + 4409) / 4410;
    uint16_t mx = osrectmmax();
    if (!os->stereo) mx <<= 1;
    if (q > mx) return -1;
    *rt = (uint16_t)q;
    return 0;
}

static void noteseen(RECARM *r)
{
    uint32_t lin;
    if (!osnotewritten(r->pkt[2], &lin)) return;
    r->plin = lin;
    r->f3 |= F3_SEEN;
}

static void noterelease(RECARM *r)
{
    if (!(r->f2 & F2_NOTE)) return;
    r->f2 &= ~F2_NOTE;
    sendnote(r, 0);
}

static uint16_t winend(const RECARM *r)
{
    if (r->f3 & F3_ERAS) {
        int e = r->pass + r->d;
        if (e >= r->pass - 1) return (uint16_t)e;
    }
    return (uint16_t)(r->pass - 1);
}

static void tblcmt(RECARM *r, RECTAB *tb)
{
    if (r->pad >= 64) return;
    NOTEPOS p = {0, 0, r->pkt[1]};
    if (r->f3 & F3_FOUND) {
        p.bar = tb->now.bar;
        p.tick = tb->now.tick;
    }
    tb->last[r->pad] = p;
}

static void punchout(void)
{
    uint8_t m = os->transport & 0x3F;
    if (m != 0x10 && m != 0x04) return;
    os->transport = 1;
    ostransportleds();
}

static void passendnow(RECARM *r, RECTAB *tb)
{
    if (!(r->f3 & (F3_CNT | F3_POUT | F3_PREQ))) return;
    if (r->f3 & F3_CNT) tblcmt(r, tb);
    r->f3 &= ~(F3_CNT | F3_POUT | F3_PREQ | F3_ERAS);
    noterelease(r);
    punchout();
}

void raeng(RECARM *r, RECTAB *tb)
{
    if (r->f3 & F3_CNT) {
        if (!(r->f3 & F3_SEEN)) noteseen(r);
        r->ncnt++;
        if (!(r->f2 & F2_HOLD) && r->state == ST_REC && r->ncnt >= r->holdat) {
            os->seqlock++;
            r->f2 |= F2_HOLD;
        } else if (r->ncnt >= r->pass) {
            noterelease(r);
            if (r->ncnt > winend(r)) {
                tblcmt(r, tb);
                r->f3 &= ~(F3_CNT | F3_ERAS);
                if (r->f3 & F3_POUT) {
                    r->f3 |= F3_PREQ;
                    oswakemain();
                }
            }
        }
    }
    switch (r->state) {
    case ST_REC:
        if (os->nssta == 3 || (os->nssta == 2 && (uint16_t)(os->rectm * 10) <= os->tick)) oswakemain();
        return;
    case ST_OPEN:
        if ((uint16_t)(os->tick - r->wst) >= WARM) oswakemain();
        return;
    case ST_WAIT:
        break;
    default:
        return;
    }
    if ((r->flags & F_LATCH) || (r->f2 & F2_CANC)) {
        oswakemain();
        return;
    }
    if (r->f3 & F3_CNT) return;
    uint16_t pass = passticks();
    if (!recmode() || !loopok() || os->seqbusy || (!os->seqfreehi && os->seqfreelo < 0x20) || !pass) {
        r->flags &= ~F_SCAN;
        return;
    }
    uint16_t idx = osdmaidx(), now = os->tick;
    if (!(r->flags & F_SCAN) || (uint16_t)(now - r->ptick) > 5 || !rathrscan(r, idx, (int8_t)os->threshold)) {
        r->flags |= F_SCAN;
        r->scan = r->pidx = idx;
        r->ptick = now;
        return;
    }
    uint16_t rt;
    if (racalctake(r, pass, &rt)) {
        r->err = E_LONG;
        r->flags &= ~F_SCAN;
        r->f2 |= F2_CANC;
        oswakemain();
        return;
    }
    r->pass = pass;
    r->ncnt = 0;
    int16_t d = racalcd();
    sendnote(r, 1);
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
    uint16_t m = (uint16_t)(ostmpotenths() / 125 + 2);
    r->holdat = m < c / 2 ? (uint16_t)(c - m) : 0xFFFF;
    r->flags &= ~F_SCAN;
    r->flags |= F_LATCH;
    oswakemain();
}

int raersdec(RECARM *r, RECTAB *tb, uint32_t lin, uint8_t note, uint8_t trk, uint8_t vel, uint8_t var)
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
    NOTEPOS *p = &tb->last[r->pad];
    if (p->bar != os->bar + 1 || p->tick != os->btick || p->track != trk) return 0;
    r->f3 |= F3_DROP;
    return 1;
}

void rabldnm(int n, char out[17])
{
    memset(out, 0, 17);
    snprintf(out, 17, "LIVE%02d", n % 100);
}

static void restoreuser(RECARM *r)
{
    if (!(r->flags & F_SAVED)) return;
    os->prerec = r->svpre;
    os->rectm = r->svrt;
    r->flags &= ~F_SAVED;
}

static void seqresume(void)
{
    if (os->seqlock) os->seqlock--;
}

static void holdrelease(RECARM *r)
{
    if (!(r->f2 & F2_HOLD)) return;
    r->f2 &= ~F2_HOLD;
    seqresume();
}

static void nsexit(RECARM *r, int kept)
{
    osinopen(0);
    if (!kept) osfreesnd(r->slot);
    r->flags &= ~F_VRES;
}

static void unmutepad(RECARM *r)
{
    if (!(r->flags & F_MUTED)) return;
    r->flags &= ~F_MUTED;
    uint8_t *v = ospadvoice(r->pad);
    if (*v == 0xFF) *v = r->olds;
}

void racncl(RECARM *r)
{
    if (r->state != ST_OPEN && r->state != ST_WAIT && r->state != ST_REC) return;
    r->state = ST_BUSY;
    r->flags &= ~F_LATCH;
    os->nssta = 0;
    r->f3 = 0;
    os->seqlock++;
    noterelease(r);
    nsexit(r, 0);
    seqresume();
    holdrelease(r);
    unmutepad(r);
    r->state = ST_OFF;
    r->fval = 0;
    restoreuser(r);
    postdirty(r);
}

int raarm(RECARM *r)
{
    r->err = 0;
    if (os->digital) { r->err = E_DIGIT; return -1; }
    r->pad &= 0x3F;
    if (!loopok()) { r->err = E_LOOP; return -1; }
    r->flags &= ~(F_SCAN | F_LATCH | F_MUTED);
    r->f2 = r->f3 = 0;
    r->state = ST_BUSY;
    rabldtxt(r);
    osredrawfld();
    os->monitor = 1;
    os->seqlock++;
    uint32_t fr = osfreesmps();
    if (fr < 0x4020) { r->err = E_NOMEM; goto err; }
    char name[17];
    int slot = -1;
    for (int n = 1; n < 100; n++) {
        rabldnm(n, name);
        slot = osallocsnd(name, fr, 0);
        if (slot != -1) break;
    }
    if (slot < 0) { r->err = slot == -3 || slot == -1 ? E_NOSLOT : E_NOMEM; goto err; }
    r->slot = (uint16_t)slot;
    osnsgeo(r);
    osinopen(1);
    seqresume();
    os->nssta = 0;
    r->flags |= F_VRES;
    r->tick = r->wst = os->tick;
    r->state = ST_OPEN;
    uint16_t pass = passticks(), rt;
    if (pass && racalctake(r, pass, &rt)) {
        r->err = E_LONG;
        racncl(r);
        return -1;
    }
    postdirty(r);
    return 0;
err:
    seqresume();
    r->state = ST_OFF;
    return -1;
}

void rafldchange(RECARM *r)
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
            if (raarm(r)) r->fval = 0;
        }
        goto draw;
    }
    uint8_t v = r->fval;
    r->fval = 1;
    if (r->state == ST_REC || (r->flags & F_LATCH)) {
        if (!v) { r->err = 0; racncl(r); }
    } else if (!v) {
        if (!r->pad) { r->err = 0; racncl(r); }
        else r->pad--;
    } else if (v == 2 && r->pad < 0x3F)
        r->pad++;
draw:
    rabldtxt(r);
    r->flags &= ~F_DIRTY;
    osredrawfld();
}

static void nstake(RECARM *r)
{
    r->flags &= ~F_LATCH;
    uint16_t rt;
    if ((uint16_t)(os->tick - r->ltick) > LATE) goto miss;
    if (racalctake(r, r->pass, &rt)) {
        r->err = E_LONG;
        racncl(r);
        return;
    }
    os->seqlock++;
    if ((uint16_t)(os->tick - r->ltick) > LATE) {
        seqresume();
        goto miss;
    }
    r->svpre = os->prerec;
    r->svrt = os->rectm;
    r->flags |= F_SAVED;
    os->prerec = 0;
    os->rectm = rt;
    osnsst(r, r->lpos);
    seqresume();
    uint8_t *v = ospadvoice(r->pad);
    r->olds = *v;
    *v = 0xFF;
    r->flags |= F_MUTED;
    r->state = ST_REC;
    postdirty(r);
    return;
miss:
    r->err = E_MISS;
    racncl(r);
}

static void nsfinish(RECARM *r)
{
    r->state = ST_BUSY;
    rabldtxt(r);
    osredrawfld();
    os->seqlock++;
    osnsfinish();
    ossndkeep(r->slot, r->n - 1);
    os->nssta = 4;
    nsexit(r, 1);
    seqresume();
    uint8_t *v = ospadvoice(r->pad);
    v[0] = (uint8_t)r->slot;
    v[6] = 0;
    r->flags &= ~F_MUTED;
    r->flags |= F_TAKEOK;
    r->fval = 0;
    r->state = ST_OFF;
    restoreuser(r);
    if (r->f3 & F3_CNT) r->f3 |= F3_POUT;
    else {
        noterelease(r);
        punchout();
    }
    holdrelease(r);
    postdirty(r);
}

void rapoll(RECARM *r, RECTAB *tb)
{
    (void)tb;
    if (r->f3 & F3_PREQ) {
        r->f3 &= ~(F3_PREQ | F3_POUT);
        punchout();
    }
    if (r->f2 & F2_CANC) {
        r->f2 &= ~F2_CANC;
        racncl(r);
        return;
    }
    if (r->state != ST_OPEN && r->state != ST_WAIT && r->state != ST_REC) return;
    if (os->tick == r->tick) return;
    r->tick = os->tick;
    if (r->state == ST_REC && os->nssta == 2 && (uint16_t)(os->rectm * 10) <= os->tick) osnstick();
    if (r->state == ST_OPEN) {
        if ((uint16_t)(os->tick - r->wst) < WARM) return;
        r->state = ST_WAIT;
        postdirty(r);
        return;
    }
    if (r->state == ST_WAIT) {
        if (r->flags & F_LATCH) nstake(r);
        return;
    }
    if (os->nssta == 3) nsfinish(r);
}

void ramainexit(RECARM *r, RECTAB *tb)
{
    r->err = 0;
    racncl(r);
    passendnow(r, tb);
    r->flags &= F_VRES;
}

int ravoicersv(const RECARM *r, int v)
{
    return (r->flags & F_VRES) && (v == 0 || v == 3 || v == 0x10 || v == 0x1F);
}
