#include "fx_pages.h"
#include "../../reverb/c/reverb.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define BLK 256
#define PVN 176400u

fx_field_t fx_reverb_fields[5] = {
    {"SIZE", 2, 12, 0, 100, 60, FMT_NUM, 86},  {"DECAY", 122, 12, 0, 100, 60, FMT_NUM, 206},
    {"DAMP", 2, 22, 0, 100, 40, FMT_NUM, 86},  {"PRE-DLY ms", 122, 22, 0, 40, 10, FMT_NUM, 206},
    {"MIX %", 2, 32, 0, 100, 30, FMT_NUM, 86},
};
fx_field_t fx_ts_fields[3] = {
    {"FROM BPM", 2, 12, 40, 240, 120, FMT_NUM, 86},
    {"TO BPM", 2, 22, 40, 240, 120, FMT_NUM, 86},
    {"QUALITY", 2, 32, 0, 1, 1, FMT_QUALITY, 86},
};

static const uint16_t PT[49] = {0, 380, 761, 1146, 1532, 1920, 2311, 2704, 3099, 3497, 3897, 4299, 4704, 5111, 5520, 5932, 6346,
                                6762, 7181, 17034, 17513, 17994, 18477, 18964, 19454, 19946, 20441, 20939, 21440, 21944, 22451,
                                22961, 23473, 23989, 38496, 39099, 39705, 40314, 40928, 41544, 42165, 42788, 43416, 44047, 44682,
                                45320, 45963, 46609, 47258};

uint32_t fx_pitch(int8_t t)
{
    int v = t, oct = 0;
    if (v < 0) { v += 120; oct = -1; }
    if (v >= 120) { v -= 120; oct = 1; }
    uint32_t p = 0x10000u + PT[v];
    return oct > 0 ? p << 1 : oct < 0 ? p >> 1 : p;
}

unsigned fx_bpm_adj(unsigned b, int8_t pitch)
{
    if (!b) return 0;
    if (b > 130) b >>= 1;
    uint32_t p = fx_pitch(pitch);
    return (unsigned)((b * (p & 0xFFFF) + 0x8000) >> 16) + b * (p >> 16);
}

const char *fx_ts_message(uint16_t c)
{
    if (c == 0xFFFE) return "SET BPM 40-240";
    if (c == 0xFFFD) return "RANGE 50-200%";
    if (c == 0xFFFC) return "NO SOUND";
    if (c == 0xFFFB) return "STOP AUDIO FIRST";
    if (c >= 0xFFF4 && c <= 0xFFFA) return "NOT ENOUGH MEMORY";
    return "CANCELLED";
}

static void stopv(void) { os_voices_release(); }

void fx_freetmp(fx_page_t *p)
{
    if (p->tslot < 0) return;
    os_free_slot(p->tslot);
    p->tslot = -1;
    p->tpv = 0;
}

int fx_getkey(fx_page_t *p)
{
    if (p->pk) {
        int k = p->pk;
        p->pk = 0;
        return k;
    }
    return os_fx_key() & 0xFF;
}

int fx_text(int x, int y, const char *s)
{
    for (; *s; s++, x += 6) os_draw_char(x, y, *s);
    return x;
}

void fx_inv(int x, int y, int w, int h)
{
    uint8_t *fb = os_fb();
    for (int r = 0; r < h; r++)
        for (int i = 0; i < w; i++) fb[(y + r) * 30 + ((x + i) >> 3)] ^= (uint8_t)(1 << ((x + i) & 7));
}

const char *fx_num(int v, int db, char *b)
{
    if (db && v) snprintf(b, 12, "%+d", v);
    else snprintf(b, 12, "%d", v < 0 ? -v : v);
    return b;
}

static void draw(fx_page_t *p, const fx_sound_t *s)
{
    char b[12];
    os_draw_clear();
    fx_text(4, 0, p->kind == FX_REVERB ? "REVERB" : "TIME STRETCH");
    int cx = p->kind == FX_REVERB ? 60 : 84;
    if (p->msg) {
        cx = fx_text(cx, 0, p->msg);
        if (p->pct >= 0) {
            cx = fx_text(cx, 0, fx_num(p->pct, 0, b));
            os_draw_char(cx, 0, '%');
        }
    } else if (s->present)
        for (int i = 0; i < 16 && s->name[i]; i++, cx += 6) os_draw_char(cx, 0, s->name[i]);
    for (int i = 0; i < p->nfld; i++) {
        fx_field_t *f = &p->ftab[i];
        fx_text(f->x, f->y, f->label);
        const char *v = f->fmt == FMT_QUALITY ? (f->value ? "HIGH" : "FAST") : fx_num(f->value, f->fmt == FMT_DB, b);
        fx_text(f->vx, f->y, v);
        if (i == p->fsel) fx_inv(f->x - 2, f->y - 1, 118, 9);
    }
    static const char *const K1[4] = {"PROCESS", "", "PLAY/STOP", "BACK"};
    static const char *const K2[4] = {"PROCESS", "KEEP", "PLAY/STOP", "BACK"};
    const char *const *k = K1;
    if (p->tslot >= 0) {
        fx_text(4, 44, "PLAY:RESULT  KEEP:NEW SOUND");
        k = K2;
    }
    for (int i = 0; i < 4; i++) {
        os_draw_key(i * 60, 0x37, 60, 9);
        fx_text(i * 60 + 3, 0x38, k[i]);
    }
    os_draw_flush();
}

static int busy(void) { return os_voices_sounding() || os_fx_audio_busy(); }

static void dma(uint32_t a, int16_t *b, unsigned n, int rd)
{
    os_dma_lock++;
    os_fx_dma(a, b, n, rd);
    os_dma_lock--;
}

static int run(fx_page_t *p, fx_sound_t *s)
{
    p->pct = -1;
    if (!s->present || s->busy || s->end < s->start || s->end == s->start) {
        p->msg = "NO SOUND";
        return -1;
    }
    uint32_t n = s->end - s->start;
    p->tcl = 0;
    if (!p->full && n > PVN) {
        n = PVN;
        p->tcl = 1;
    }
    p->in_len = n;
    p->src = s->addr + s->start;
    p->src_r = s->roff;
    p->sst = (uint8_t)s->stereo;
    uint32_t out = n;
    uint8_t ost = p->sst;
    if (p->kind == FX_REVERB) {
        if (!p->tcl) out += 88200;
        out = (out + 1) & ~1u;
        ost = 1;
    }
    p->out_len = out;
    p->ost = ost;
    p->alloc_len = out < 0x1B9 ? 0x1B9 : out;
    if (busy()) { p->msg = "STOP AUDIO FIRST"; return -1; }
    stopv();
    if (os_dsp_take()) { p->msg = "STOP AUDIO FIRST"; return -1; }
    os_dma_lock++;
    int rc = -1;
    if (busy()) { p->msg = "STOP AUDIO FIRST"; goto rel; }
    if (os_work_claim()) { p->msg = "NOT ENOUGH MEMORY"; goto rel; }
    p->msg = "CALCULATING ";
    p->pct = 0;
    draw(p, s);
    uint64_t need = (uint64_t)p->alloc_len << ost;
    if (os_free_samples() < need || os_name_free(s->name, p->kind == FX_REVERB ? "RV" : "EQ", p->name) < 0) {
        p->msg = "NOT ENOUGH MEMORY";
        goto rel;
    }
    p->slot = os_new_sound(p->name, p->alloc_len, ost);
    if (p->slot < 0) { p->msg = "NOT ENOUGH MEMORY"; goto rel; }
    p->dst = os_slot_addr(p->slot);
    int16_t *il = calloc(n + 1, 2), *ir = p->sst ? calloc(n + 1, 2) : NULL;
    int16_t *ol = calloc(out + 4, 2), *orr = calloc(out + 4, 2);
    for (uint32_t i = 0; i < n; i += BLK) {
        unsigned c = n - i > BLK ? BLK : (unsigned)(n - i);
        dma(p->src + i, il + i, c, 1);
        if (ir) dma(p->src + p->src_r + i, ir + i, c, 1);
    }
    reverb_params_t rp = {fx_reverb_fields[0].value, fx_reverb_fields[1].value, fx_reverb_fields[2].value,
                          fx_reverb_fields[3].value, fx_reverb_fields[4].value};
    if (p->kind == FX_REVERB) reverb_process(il, ir, n, &rp, out, ol, orr);
    else fx_eq_apply(il, ir, n, ol, orr);
    unsigned nb = 0;
    for (p->pos = 0; p->pos < out; p->pos += BLK) {
        unsigned c = out - p->pos > BLK ? BLK : (unsigned)(out - p->pos);
        dma(p->dst + p->pos, ol + p->pos, c, 0);
        if (ost) dma(p->dst + p->alloc_len + p->pos, orr + p->pos, c, 0);
        if ((++nb & 7) == 0) {
            int k = fx_getkey(p);
            if (k && (p->full ? k == 0x75 : 1)) {
                if (!p->full && k != 0x7A) p->pk = (uint8_t)k;
                os_free_slot(p->slot);
                p->msg = "CANCELLED";
                p->pct = -1;
                goto done;
            }
            if ((nb & 31) == 0) {
                p->pct = (int)(((p->pos >> 8) * 100) / ((p->out_len >> 8) + 1));
                draw(p, s);
            }
        }
    }
    os_slot_set(p->slot, s, out);
    p->pct = -1;
    p->tslot = p->slot;
    p->msg = NULL;
    rc = 0;
done:
    free(il);
    free(ir);
    free(ol);
    free(orr);
    os_work_release();
rel:
    os_dsp_to_voices();
    os_dma_lock--;
    os_dsp_release();
    return rc;
}

static void ts_clamp(fx_page_t *p)
{
    p->tsdg = 0;
    for (int i = 0; i < 2; i++) {
        int v = fx_ts_fields[i].value;
        fx_ts_fields[i].value = v < 40 ? 40 : v > 240 ? 240 : v;
    }
}

static int ts_calc(fx_page_t *p, fx_sound_t *s)
{
    stopv();
    p->msg = "CALCULATING ";
    p->pct = -1;
    draw(p, s);
    int r = os_work_claim() ? 0xFFF4 : os_ts_process(p, s, fx_pitch(s->pitch));
    if (r >= 0 && !(r & 0x8000)) os_work_release();
    p->pct = -1;
    if (r < 0 || (r & 0x8000)) {
        p->msg = fx_ts_message((uint16_t)r);
        if (!strcmp(p->msg, "CANCELLED")) fx_getkey(p);
        return -1;
    }
    return r;
}

static void ts_play(fx_page_t *p, fx_sound_t *s)
{
    ts_clamp(p);
    if (p->tslot >= 0 && !p->dirty) {
        os_play_slot(p->tslot);
        return;
    }
    fx_freetmp(p);
    os_play_slot((s->desc - 0x4800) / 0x24);
}

static void ts_keep(fx_page_t *p, fx_sound_t *s)
{
    stopv();
    ts_clamp(p);
    if (!p->dirty && p->tslot >= 0) return;
    fx_freetmp(p);
    int r = ts_calc(p, s);
    if (r < 0) return;
    p->tslot = r;
    p->dirty = 0;
    p->msg = NULL;
}

static int ts_key(fx_page_t *p, int k)
{
    if (k >= '0' && k <= '9' && p->fsel < 2) {
        fx_field_t *f = &p->ftab[p->fsel];
        f->value = p->tsdg ? f->value * 10 + (k - '0') : k - '0';
        if (++p->tsdg >= 3) ts_clamp(p);
        p->dirty = 1;
        stopv();
        fx_freetmp(p);
        return 0;
    }
    ts_clamp(p);
    if (k == 0x0D) return 0;
    if (k == 0x79) {
        if (p->tslot < 0) return 0;
        stopv();
        int slot = p->tslot;
        p->tslot = -1;
        int r = os_rename_keep(slot, (uint16_t)fx_ts_fields[1].value);
        return !r || r == 0x75 ? -1 : 0;
    }
    return 1;
}

void fx_process(fx_page_t *p, fx_sound_t *s)
{
    if (p->kind == FX_TS) {
        ts_keep(p, s);
        return;
    }
    stopv();
    if (p->dirty || p->tpv || p->tslot < 0) {
        fx_freetmp(p);
        p->full = 2;
        run(p, s);
        if (p->tslot < 0) return;
        p->dirty = 0;
    }
}

int fx_keep(fx_page_t *p, fx_sound_t *s)
{
    if (p->tpv) fx_process(p, s);
    if (p->dirty || p->tslot < 0) return 0;
    stopv();
    int slot = p->tslot;
    p->tslot = -1;
    p->dirty = 1;
    int r = os_rename_keep(slot, s->keep_arg);
    return !r || r == 0x75 ? -1 : 0;
}

void fx_preview(fx_page_t *p, fx_sound_t *s)
{
    if (p->kind == FX_TS) {
        ts_play(p, s);
        return;
    }
    if (p->dirty || p->tslot < 0) {
        fx_freetmp(p);
        p->full = 0;
        run(p, s);
        if (p->tslot < 0) return;
        p->tpv = p->tcl;
        p->dirty = 0;
    }
    os_play_slot(p->tslot);
}

static void ts_init(fx_page_t *p, const fx_sound_t *s)
{
    (void)p;
    unsigned b = fx_bpm_adj(s->tap_bpm, s->pitch);
    if (!b) return;
    if (b < 40) b = 40;
    if (b > 240) b = 240;
    fx_ts_fields[0].value = fx_ts_fields[1].value = (int)b;
}

void fx_page_run(fx_page_t *p, fx_sound_t *s, int kind)
{
    if (kind == FX_EQ) {
        fx_eq_page(p, s);
        return;
    }
    p->kind = kind;
    p->ftab = kind == FX_TS ? fx_ts_fields : fx_reverb_fields;
    p->nfld = kind == FX_TS ? 3 : 5;
    if (kind == FX_TS) ts_init(p, s);
    p->fsel = 0;
    p->msg = NULL;
    p->pct = -1;
    p->dirty = 1;
    for (;;) {
        draw(p, s);
        int k;
        while (!(k = fx_getkey(p))) {}
        if (k == 0x75) {
            stopv();
            fx_freetmp(p);
            return;
        }
        if (os_mode_key((uint8_t)k)) {
            stopv();
            fx_freetmp(p);
            return;
        }
        p->msg = NULL;
        if (kind == FX_TS) {
            int r = ts_key(p, k);
            if (r < 0) return;
            if (r == 0) continue;
        } else if ((k >= 0x80 && k <= 0xBF) || k == 0xF3) {
            stopv();
            fx_preview(p, s);
            continue;
        }
        if (k == 0x79) {
            if (kind != FX_TS && fx_keep(p, s)) return;
            continue;
        }
        if (k == 0x7A) {
            if (os_voices_sounding()) stopv();
            else fx_preview(p, s);
            continue;
        }
        if (k == 0x78) {
            fx_process(p, s);
            continue;
        }
        int b = p->fsel, step = kind == FX_TS ? 1 : 2, d = 0;
        switch (k) {
        case 0x3C: b--; break;
        case 0x3E: b++; break;
        case 0x5E: b -= step; break;
        case 0x21: b += step; break;
        case 0xF1: case 0x2B: d = 1; break;
        case 0xF2: case 0x2D: d = -1; break;
        default: continue;
        }
        if (d) {
            fx_field_t *f = &p->ftab[p->fsel];
            int v = f->value + d;
            if (v < f->min || v > f->max) continue;
            f->value = v;
            p->dirty = 1;
            p->tsdg = 0;
            stopv();
            fx_freetmp(p);
        } else if (b >= 0 && b < p->nfld)
            p->fsel = b;
    }
}

int fx_rec_stop(uint16_t key, int recording, uint16_t *len, uint16_t now, uint16_t *saved, uint8_t *flag)
{
    if (key == 0x75) {
        if (*flag) {
            *len = *saved;
            *flag = 0;
        }
        return 0;
    }
    if (key == 0x79 && recording && !*flag) {
        *saved = *len;
        uint16_t t = now / 10;
        if (!t) t = 1;
        if (t < *saved) {
            *len = t;
            *flag = 1;
        }
    }
    return 1;
}
