#include "fx_pages.h"
#include "../reverb/reverb.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define BLK 256
#define PVN 176400u

FXFLD fxrvbfields[5] = {
    {"SIZE", 2, 12, 0, 100, 60, FMT_NUM, 86},  {"DECAY", 122, 12, 0, 100, 60, FMT_NUM, 206},
    {"DAMP", 2, 22, 0, 100, 40, FMT_NUM, 86},  {"PRE-DLY ms", 122, 22, 0, 40, 10, FMT_NUM, 206},
    {"MIX %", 2, 32, 0, 100, 30, FMT_NUM, 86},
};
FXFLD fxtsfields[3] = {
    {"FROM BPM", 2, 12, 40, 240, 120, FMT_NUM, 86},
    {"TO BPM", 2, 22, 40, 240, 120, FMT_NUM, 86},
    {"QUALITY", 2, 32, 0, 1, 1, FMT_QUALITY, 86},
};

static const uint16_t PT[49] = {0, 380, 761, 1146, 1532, 1920, 2311, 2704, 3099, 3497, 3897, 4299, 4704, 5111, 5520, 5932, 6346,
                                6762, 7181, 17034, 17513, 17994, 18477, 18964, 19454, 19946, 20441, 20939, 21440, 21944, 22451,
                                22961, 23473, 23989, 38496, 39099, 39705, 40314, 40928, 41544, 42165, 42788, 43416, 44047, 44682,
                                45320, 45963, 46609, 47258};

uint32_t fxpit(int8_t t)
{
    int v = t, oct = 0;
    if (v < 0) { v += 120; oct = -1; }
    if (v >= 120) { v -= 120; oct = 1; }
    uint32_t p = 0x10000u + PT[v];
    return oct > 0 ? p << 1 : oct < 0 ? p >> 1 : p;
}

unsigned fxbpmadj(unsigned b, int8_t pitch)
{
    if (!b) return 0;
    if (b > 130) b >>= 1;
    uint32_t p = fxpit(pitch);
    return (unsigned)((b * (p & 0xFFFF) + 0x8000) >> 16) + b * (p >> 16);
}

const char *fxtsmsg(uint16_t c)
{
    if (c == 0xFFFE) return "SET BPM 40-240";
    if (c == 0xFFFD) return "RANGE 50-200%";
    if (c == 0xFFFC) return "NO SOUND";
    if (c == 0xFFFB) return "STOP AUDIO FIRST";
    if (c >= 0xFFF4 && c <= 0xFFFA) return "NOT ENOUGH MEMORY";
    return "CANCELLED";
}

static void stopv(void) { osvoicesrelease(); }

void fxfreetmp(FXPG *p)
{
    if (p->tslot < 0) return;
    osfreeslot(p->tslot);
    p->tslot = -1;
    p->tpv = 0;
}

int fxgetkey(FXPG *p)
{
    if (p->pk) {
        int k = p->pk;
        p->pk = 0;
        return k;
    }
    return osfxkey() & 0xFF;
}

int fxtxt(int x, int y, const char *s)
{
    for (; *s; s++, x += 6) osdrwchar(x, y, *s);
    return x;
}

void fxinv(int x, int y, int w, int h)
{
    uint8_t *fb = osfb();
    for (int r = 0; r < h; r++)
        for (int i = 0; i < w; i++) fb[(y + r) * 30 + ((x + i) >> 3)] ^= (uint8_t)(1 << ((x + i) & 7));
}

const char *fxnum(int v, int db, char *b)
{
    if (db && v) snprintf(b, 12, "%+d", v);
    else snprintf(b, 12, "%d", v < 0 ? -v : v);
    return b;
}

static void draw(FXPG *p, const FXSND *s)
{
    char b[12];
    osdrwclear();
    fxtxt(4, 0, p->kind == FX_REVERB ? "REVERB" : "TIME STRETCH");
    int cx = p->kind == FX_REVERB ? 60 : 84;
    if (p->msg) {
        cx = fxtxt(cx, 0, p->msg);
        if (p->pct >= 0) {
            cx = fxtxt(cx, 0, fxnum(p->pct, 0, b));
            osdrwchar(cx, 0, '%');
        }
    } else if (s->present)
        for (int i = 0; i < 16 && s->name[i]; i++, cx += 6) osdrwchar(cx, 0, s->name[i]);
    for (int i = 0; i < p->nfld; i++) {
        FXFLD *f = &p->ftab[i];
        fxtxt(f->x, f->y, f->label);
        const char *v = f->fmt == FMT_QUALITY ? (f->value ? "HIGH" : "FAST") : fxnum(f->value, f->fmt == FMT_DB, b);
        fxtxt(f->vx, f->y, v);
        if (i == p->fsel) fxinv(f->x - 2, f->y - 1, 118, 9);
    }
    static const char *const K1[4] = {"PROCESS", "", "PLAY/STOP", "BACK"};
    static const char *const K2[4] = {"PROCESS", "KEEP", "PLAY/STOP", "BACK"};
    const char *const *k = K1;
    if (p->tslot >= 0) {
        fxtxt(4, 44, "PLAY:RESULT  KEEP:NEW SOUND");
        k = K2;
    }
    for (int i = 0; i < 4; i++) {
        osdrwkey(i * 60, 0x37, 60, 9);
        fxtxt(i * 60 + 3, 0x38, k[i]);
    }
    osdrwflush();
}

static int busy(void) { return osvoicessounding() || osfxaudiobusy(); }

static void dma(uint32_t a, int16_t *b, unsigned n, int rd)
{
    osdmalock++;
    osfxdma(a, b, n, rd);
    osdmalock--;
}

static int run(FXPG *p, FXSND *s)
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
    p->inlen = n;
    p->src = s->addr + s->start;
    p->srcr = s->roff;
    p->sst = (uint8_t)s->stereo;
    uint32_t out = n;
    uint8_t ost = p->sst;
    if (p->kind == FX_REVERB) {
        if (!p->tcl) out += 88200;
        out = (out + 1) & ~1u;
        ost = 1;
    }
    p->outlen = out;
    p->ost = ost;
    p->alloclen = out < 0x1B9 ? 0x1B9 : out;
    if (busy()) { p->msg = "STOP AUDIO FIRST"; return -1; }
    stopv();
    if (osdsptake()) { p->msg = "STOP AUDIO FIRST"; return -1; }
    osdmalock++;
    int rc = -1;
    if (busy()) { p->msg = "STOP AUDIO FIRST"; goto rel; }
    if (osworkclaim()) { p->msg = "NOT ENOUGH MEMORY"; goto rel; }
    p->msg = "CALCULATING ";
    p->pct = 0;
    draw(p, s);
    uint64_t need = (uint64_t)p->alloclen << ost;
    if (osfreesmps() < need || osnmfree(s->name, p->kind == FX_REVERB ? "RV" : "EQ", p->name) < 0) {
        p->msg = "NOT ENOUGH MEMORY";
        goto rel;
    }
    p->slot = osnewsnd(p->name, p->alloclen, ost);
    if (p->slot < 0) { p->msg = "NOT ENOUGH MEMORY"; goto rel; }
    p->dst = osslotaddr(p->slot);
    int16_t *il = calloc(n + 1, 2), *ir = p->sst ? calloc(n + 1, 2) : NULL;
    int16_t *ol = calloc(out + 4, 2), *orr = calloc(out + 4, 2);
    for (uint32_t i = 0; i < n; i += BLK) {
        unsigned c = n - i > BLK ? BLK : (unsigned)(n - i);
        dma(p->src + i, il + i, c, 1);
        if (ir) dma(p->src + p->srcr + i, ir + i, c, 1);
    }
    RVBPARS rp = {fxrvbfields[0].value, fxrvbfields[1].value, fxrvbfields[2].value,
                          fxrvbfields[3].value, fxrvbfields[4].value};
    if (p->kind == FX_REVERB) rvbproc(il, ir, n, &rp, out, ol, orr);
    else fxeqapl(il, ir, n, ol, orr);
    unsigned nb = 0;
    for (p->pos = 0; p->pos < out; p->pos += BLK) {
        unsigned c = out - p->pos > BLK ? BLK : (unsigned)(out - p->pos);
        dma(p->dst + p->pos, ol + p->pos, c, 0);
        if (ost) dma(p->dst + p->alloclen + p->pos, orr + p->pos, c, 0);
        if ((++nb & 7) == 0) {
            int k = fxgetkey(p);
            if (k && (p->full ? k == 0x75 : 1)) {
                if (!p->full && k != 0x7A) p->pk = (uint8_t)k;
                osfreeslot(p->slot);
                p->msg = "CANCELLED";
                p->pct = -1;
                goto done;
            }
            if ((nb & 31) == 0) {
                p->pct = (int)(((p->pos >> 8) * 100) / ((p->outlen >> 8) + 1));
                draw(p, s);
            }
        }
    }
    osslotset(p->slot, s, out);
    p->pct = -1;
    p->tslot = p->slot;
    p->msg = NULL;
    rc = 0;
done:
    free(il);
    free(ir);
    free(ol);
    free(orr);
    osworkrelease();
rel:
    osdsptovoices();
    osdmalock--;
    osdsprelease();
    return rc;
}

static void tsclamp(FXPG *p)
{
    p->tsdg = 0;
    for (int i = 0; i < 2; i++) {
        int v = fxtsfields[i].value;
        fxtsfields[i].value = v < 40 ? 40 : v > 240 ? 240 : v;
    }
}

static int tscalc(FXPG *p, FXSND *s)
{
    stopv();
    p->msg = "CALCULATING ";
    p->pct = -1;
    draw(p, s);
    int r = osworkclaim() ? 0xFFF4 : ostsproc(p, s, fxpit(s->pitch));
    if (r >= 0 && !(r & 0x8000)) osworkrelease();
    p->pct = -1;
    if (r < 0 || (r & 0x8000)) {
        p->msg = fxtsmsg((uint16_t)r);
        if (!strcmp(p->msg, "CANCELLED")) fxgetkey(p);
        return -1;
    }
    return r;
}

static void tsplay(FXPG *p, FXSND *s)
{
    tsclamp(p);
    if (p->tslot >= 0 && !p->dirty) {
        osplayslot(p->tslot);
        return;
    }
    fxfreetmp(p);
    osplayslot((s->desc - 0x4800) / 0x24);
}

static void tskeep(FXPG *p, FXSND *s)
{
    stopv();
    tsclamp(p);
    if (!p->dirty && p->tslot >= 0) return;
    fxfreetmp(p);
    int r = tscalc(p, s);
    if (r < 0) return;
    p->tslot = r;
    p->dirty = 0;
    p->msg = NULL;
}

static int tskey(FXPG *p, int k)
{
    if (k >= '0' && k <= '9' && p->fsel < 2) {
        FXFLD *f = &p->ftab[p->fsel];
        f->value = p->tsdg ? f->value * 10 + (k - '0') : k - '0';
        if (++p->tsdg >= 3) tsclamp(p);
        p->dirty = 1;
        stopv();
        fxfreetmp(p);
        return 0;
    }
    tsclamp(p);
    if (k == 0x0D) return 0;
    if (k == 0x79) {
        if (p->tslot < 0) return 0;
        stopv();
        int slot = p->tslot;
        p->tslot = -1;
        int r = osrenamekeep(slot, (uint16_t)fxtsfields[1].value);
        return !r || r == 0x75 ? -1 : 0;
    }
    return 1;
}

void fxproc(FXPG *p, FXSND *s)
{
    if (p->kind == FX_TS) {
        tskeep(p, s);
        return;
    }
    stopv();
    if (p->dirty || p->tpv || p->tslot < 0) {
        fxfreetmp(p);
        p->full = 2;
        run(p, s);
        if (p->tslot < 0) return;
        p->dirty = 0;
    }
}

int fxkeep(FXPG *p, FXSND *s)
{
    if (p->tpv) fxproc(p, s);
    if (p->dirty || p->tslot < 0) return 0;
    stopv();
    int slot = p->tslot;
    p->tslot = -1;
    p->dirty = 1;
    int r = osrenamekeep(slot, s->keeparg);
    return !r || r == 0x75 ? -1 : 0;
}

void fxprv(FXPG *p, FXSND *s)
{
    if (p->kind == FX_TS) {
        tsplay(p, s);
        return;
    }
    if (p->dirty || p->tslot < 0) {
        fxfreetmp(p);
        p->full = 0;
        run(p, s);
        if (p->tslot < 0) return;
        p->tpv = p->tcl;
        p->dirty = 0;
    }
    osplayslot(p->tslot);
}

static void tsinit(FXPG *p, const FXSND *s)
{
    (void)p;
    unsigned b = fxbpmadj(s->tapbpm, s->pitch);
    if (!b) return;
    if (b < 40) b = 40;
    if (b > 240) b = 240;
    fxtsfields[0].value = fxtsfields[1].value = (int)b;
}

void fxpgrun(FXPG *p, FXSND *s, int kind)
{
    if (kind == FX_EQ) {
        fxeqpg(p, s);
        return;
    }
    p->kind = kind;
    p->ftab = kind == FX_TS ? fxtsfields : fxrvbfields;
    p->nfld = kind == FX_TS ? 3 : 5;
    if (kind == FX_TS) tsinit(p, s);
    p->fsel = 0;
    p->msg = NULL;
    p->pct = -1;
    p->dirty = 1;
    for (;;) {
        draw(p, s);
        int k;
        while (!(k = fxgetkey(p))) {}
        if (k == 0x75) {
            stopv();
            fxfreetmp(p);
            return;
        }
        if (osmodekey((uint8_t)k)) {
            stopv();
            fxfreetmp(p);
            return;
        }
        p->msg = NULL;
        if (kind == FX_TS) {
            int r = tskey(p, k);
            if (r < 0) return;
            if (r == 0) continue;
        } else if ((k >= 0x80 && k <= 0xBF) || k == 0xF3) {
            stopv();
            fxprv(p, s);
            continue;
        }
        if (k == 0x79) {
            if (kind != FX_TS && fxkeep(p, s)) return;
            continue;
        }
        if (k == 0x7A) {
            if (osvoicessounding()) stopv();
            else fxprv(p, s);
            continue;
        }
        if (k == 0x78) {
            fxproc(p, s);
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
            FXFLD *f = &p->ftab[p->fsel];
            int v = f->value + d;
            if (v < f->min || v > f->max) continue;
            f->value = v;
            p->dirty = 1;
            p->tsdg = 0;
            stopv();
            fxfreetmp(p);
        } else if (b >= 0 && b < p->nfld)
            p->fsel = b;
    }
}

int fxrecstop(uint16_t key, int recording, uint16_t *len, uint16_t now, uint16_t *saved, uint8_t *flag)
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
