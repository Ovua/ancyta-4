#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "fx_pages.h"
#include "../reverb/reverb.h"

#define BLK         256
#define PREVIEW_MAX 176400u
#define RVB_TAIL    88200
#define MIN_ALLOC   0x1B9
#define DESC_BASE   0x4800
#define DESC_SIZE   0x24
#define LCD_ROW     30

#define KEY_ENTER   0x0D
#define KEY_F1      0x78
#define KEY_F2      0x79
#define KEY_F3      0x7A
#define KEY_F4      0x75
#define KEY_PLAY    0xF3

#define E_MEM_LO    0xFFF4
#define E_MEM_HI    0xFFFA

FXFLD fxrvbfields[5] = {
    { "SIZE",       2,   12, 0, 100, 60, FMT_NUM, 86 },
    { "DECAY",      122, 12, 0, 100, 60, FMT_NUM, 206 },
    { "DAMP",       2,   22, 0, 100, 40, FMT_NUM, 86 },
    { "PRE-DLY ms", 122, 22, 0, 40,  10, FMT_NUM, 206 },
    { "MIX %",      2,   32, 0, 100, 30, FMT_NUM, 86 },
};

FXFLD fxtsfields[3] = {
    { "FROM BPM", 2, 12, 40, 240, 120, FMT_NUM, 86 },
    { "TO BPM",   2, 22, 40, 240, 120, FMT_NUM, 86 },
    { "QUALITY",  2, 32, 0,  1,   1,   FMT_QUALITY, 86 },
};

/* fraction above 1.0 for each tenth of a semitone across one octave, 16.16 */
static const uint16_t pitchtab[120] = {
    0, 380, 761, 1146, 1532, 1920, 2311, 2704, 3099, 3497, 3897, 4299,
    4704, 5111, 5520, 5932, 6346, 6762, 7181, 7602, 8026, 8452, 8880, 9312,
    9745, 10181, 10620, 11061, 11505, 11951, 12400, 12851, 13305, 13762, 14222, 14684,
    15148, 15616, 16086, 16559, 17034, 17513, 17994, 18477, 18964, 19454, 19946, 20441,
    20939, 21440, 21944, 22451, 22961, 23473, 23989, 24507, 25029, 25554, 26081, 26612,
    27146, 27683, 28223, 28766, 29312, 29862, 30414, 30970, 31529, 32092, 32657, 33226,
    33798, 34373, 34952, 35534, 36120, 36709, 37301, 37897, 38496, 39099, 39705, 40314,
    40928, 41544, 42165, 42788, 43416, 44047, 44682, 45320, 45963, 46609, 47258, 47912,
    48569, 49230, 49895, 50563, 51236, 51912, 52593, 53277, 53965, 54658, 55354, 56054,
    56759, 57467, 58179, 58896, 59617, 60342, 61071, 61805, 62542, 63284, 64031, 64781
};

uint32_t fxpit(int8_t t)
{
    int v = t;
    uint32_t p;

    if (v < 0)
        return (0x10000u + pitchtab[v + 120]) >> 1;
    if (v >= 120)
        return (0x10000u + pitchtab[v - 120]) << 1;
    p = 0x10000u + pitchtab[v];
    return p;
}

unsigned fxbpmadj(unsigned b, int8_t pitch)
{
    uint32_t p;

    if (b == 0)
        return 0;
    if (b > 130)
        b >>= 1;
    p = fxpit(pitch);
    return ((b * (p & 0xFFFF) + 0x8000) >> 16) + b * (p >> 16);
}

const char *fxtsmsg(uint16_t c)
{
    switch (c) {
    case 0xFFFE: return "SET BPM 40-240";
    case 0xFFFD: return "RANGE 50-200%";
    case 0xFFFC: return "NO SOUND";
    case 0xFFFB: return "STOP AUDIO FIRST";
    }
    if (c >= E_MEM_LO && c <= E_MEM_HI)
        return "NOT ENOUGH MEMORY";
    return "CANCELLED";
}

void fxfreetmp(FXPG *p)
{
    if (p->tslot < 0)
        return;
    osfreeslot(p->tslot);
    p->tslot = -1;
    p->tpv = 0;
}

int fxgetkey(FXPG *p)
{
    int k = p->pk;

    if (k) {
        p->pk = 0;
        return k;
    }
    return osfxkey() & 0xFF;
}

int fxtxt(int x, int y, const char *s)
{
    for (; *s; s++, x += 6)
        osdrwchar(x, y, *s);
    return x;
}

void fxinv(int x, int y, int w, int h)
{
    uint8_t *fb = osfb();
    int r, i;

    for (r = 0; r < h; r++)
        for (i = x; i < x + w; i++)
            fb[(y + r) * LCD_ROW + i / 8] ^= 1 << (i & 7);
}

const char *fxnum(int v, int db, char *b)
{
    if (db && v)
        sprintf(b, "%+d", v);
    else
        sprintf(b, "%d", v < 0 ? -v : v);
    return b;
}

static void draw(FXPG *p, const FXSND *s)
{
    static const char *const keys1[4] = { "PROCESS", "", "PLAY/STOP", "BACK" };
    static const char *const keys2[4] = { "PROCESS", "KEEP", "PLAY/STOP", "BACK" };
    const char *const *keys = keys1;
    const char *v;
    FXFLD *f;
    char b[12];
    int x, i;

    osdrwclear();
    fxtxt(4, 0, p->kind == FX_REVERB ? "REVERB" : "TIME STRETCH");

    x = p->kind == FX_REVERB ? 60 : 84;
    if (p->msg) {
        x = fxtxt(x, 0, p->msg);
        if (p->pct >= 0) {
            x = fxtxt(x, 0, fxnum(p->pct, 0, b));
            osdrwchar(x, 0, '%');
        }
    } else if (s->present) {
        for (i = 0; i < 16 && s->name[i]; i++, x += 6)
            osdrwchar(x, 0, s->name[i]);
    }

    for (i = 0; i < p->nfld; i++) {
        f = &p->ftab[i];
        fxtxt(f->x, f->y, f->label);
        if (f->fmt == FMT_QUALITY)
            v = f->value ? "HIGH" : "FAST";
        else
            v = fxnum(f->value, f->fmt == FMT_DB, b);
        fxtxt(f->vx, f->y, v);
        if (i == p->fsel)
            fxinv(f->x - 2, f->y - 1, 118, 9);
    }

    if (p->tslot >= 0) {
        fxtxt(4, 44, "PLAY:RESULT  KEEP:NEW SOUND");
        keys = keys2;
    }
    for (i = 0; i < 4; i++) {
        osdrwkey(i * 60, 0x37, 60, 9);
        fxtxt(i * 60 + 3, 0x38, keys[i]);
    }
    osdrwflush();
}

static int busy(void)
{
    return osvoicessounding() || osfxaudiobusy();
}

static void dma(uint32_t a, int16_t *b, unsigned n, int rd)
{
    osdmalock++;
    osfxdma(a, b, n, rd);
    osdmalock--;
}

static void readsrc(FXPG *p, int16_t *l, int16_t *r, uint32_t n)
{
    uint32_t i;
    unsigned c;

    for (i = 0; i < n; i += BLK) {
        c = n - i > BLK ? BLK : n - i;
        dma(p->src + i, l + i, c, 1);
        if (r)
            dma(p->src + p->srcr + i, r + i, c, 1);
    }
}

static int writeout(FXPG *p, FXSND *s, int16_t *l, int16_t *r)
{
    uint32_t out = p->outlen;
    unsigned nb = 0, c;
    int k;

    for (p->pos = 0; p->pos < out; p->pos += BLK) {
        c = out - p->pos > BLK ? BLK : out - p->pos;
        dma(p->dst + p->pos, l + p->pos, c, 0);
        if (p->ost)
            dma(p->dst + p->alloclen + p->pos, r + p->pos, c, 0);

        if (++nb % 8)
            continue;
        k = fxgetkey(p);
        if (k && (!p->full || k == KEY_F4)) {
            if (!p->full && k != KEY_F3)
                p->pk = k;
            return -1;
        }
        if (nb % 32 == 0) {
            p->pct = (p->pos >> 8) * 100 / ((p->outlen >> 8) + 1);
            draw(p, s);
        }
    }
    return 0;
}

static int run(FXPG *p, FXSND *s)
{
    RVBPARS rp;
    int16_t *il, *ir, *ol, *orr;
    uint32_t n;
    int rc = -1;

    p->pct = -1;
    if (!s->present || s->busy || s->end <= s->start) {
        p->msg = "NO SOUND";
        return -1;
    }

    n = s->end - s->start;
    p->tcl = 0;
    if (!p->full && n > PREVIEW_MAX) {
        n = PREVIEW_MAX;
        p->tcl = 1;
    }
    p->inlen = n;
    p->src = s->addr + s->start;
    p->srcr = s->roff;
    p->sst = s->stereo;

    p->outlen = n;
    p->ost = p->sst;
    if (p->kind == FX_REVERB) {
        if (!p->tcl)
            p->outlen += RVB_TAIL;
        p->outlen = (p->outlen + 1) & ~1u;
        p->ost = 1;
    }
    p->alloclen = p->outlen < MIN_ALLOC ? MIN_ALLOC : p->outlen;

    if (busy()) {
        p->msg = "STOP AUDIO FIRST";
        return -1;
    }
    osvoicesrelease();
    if (osdsptake()) {
        p->msg = "STOP AUDIO FIRST";
        return -1;
    }
    osdmalock++;

    if (busy()) {
        p->msg = "STOP AUDIO FIRST";
        goto release;
    }
    if (osworkclaim()) {
        p->msg = "NOT ENOUGH MEMORY";
        goto release;
    }

    p->msg = "CALCULATING ";
    p->pct = 0;
    draw(p, s);

    if (osfreesmps() < ((uint64_t)p->alloclen << p->ost)
        || osnmfree(s->name, p->kind == FX_REVERB ? "RV" : "EQ", p->name) < 0) {
        p->msg = "NOT ENOUGH MEMORY";
        goto release;
    }
    p->slot = osnewsnd(p->name, p->alloclen, p->ost);
    if (p->slot < 0) {
        p->msg = "NOT ENOUGH MEMORY";
        goto release;
    }
    p->dst = osslotaddr(p->slot);

    il = calloc(n + 1, 2);
    ir = p->sst ? calloc(n + 1, 2) : 0;
    ol = calloc(p->outlen + 4, 2);
    orr = calloc(p->outlen + 4, 2);
    readsrc(p, il, ir, n);

    if (p->kind == FX_REVERB) {
        rp.size = fxrvbfields[0].value;
        rp.decay = fxrvbfields[1].value;
        rp.damp = fxrvbfields[2].value;
        rp.predelayms = fxrvbfields[3].value;
        rp.mix = fxrvbfields[4].value;
        rvbproc(il, ir, n, &rp, p->outlen, ol, orr);
    } else {
        fxeqapl(il, ir, n, ol, orr);
    }

    if (writeout(p, s, ol, orr)) {
        osfreeslot(p->slot);
        p->msg = "CANCELLED";
        p->pct = -1;
    } else {
        osslotset(p->slot, s, p->outlen);
        p->pct = -1;
        p->tslot = p->slot;
        p->msg = 0;
        rc = 0;
    }

    free(il);
    free(ir);
    free(ol);
    free(orr);
    osworkrelease();
release:
    osdsptovoices();
    osdmalock--;
    osdsprelease();
    return rc;
}

static void tsclamp(FXPG *p)
{
    int i, v;

    p->tsdg = 0;
    for (i = 0; i < 2; i++) {
        v = fxtsfields[i].value;
        if (v < 40)
            v = 40;
        if (v > 240)
            v = 240;
        fxtsfields[i].value = v;
    }
}

static int tscalc(FXPG *p, FXSND *s)
{
    int r;

    osvoicesrelease();
    p->msg = "CALCULATING ";
    p->pct = -1;
    draw(p, s);

    r = osworkclaim() ? E_MEM_LO : ostsproc(p, s, fxpit(s->pitch));
    if (r >= 0 && !(r & 0x8000))
        osworkrelease();
    p->pct = -1;

    if (r < 0 || (r & 0x8000)) {
        p->msg = fxtsmsg(r);
        if (!strcmp(p->msg, "CANCELLED"))
            fxgetkey(p);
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
    osplayslot((s->desc - DESC_BASE) / DESC_SIZE);
}

static void tskeep(FXPG *p, FXSND *s)
{
    int r;

    osvoicesrelease();
    tsclamp(p);
    if (!p->dirty && p->tslot >= 0)
        return;

    fxfreetmp(p);
    r = tscalc(p, s);
    if (r < 0)
        return;
    p->tslot = r;
    p->dirty = 0;
    p->msg = 0;
}

static int keepresult(FXPG *p, uint16_t arg)
{
    int slot = p->tslot, r;

    osvoicesrelease();
    p->tslot = -1;
    r = osrenamekeep(slot, arg);
    return (r == 0 || r == KEY_F4) ? -1 : 0;
}

static int tskey(FXPG *p, int k)
{
    FXFLD *f;

    if (k >= '0' && k <= '9' && p->fsel < 2) {
        f = &p->ftab[p->fsel];
        f->value = p->tsdg ? f->value * 10 + k - '0' : k - '0';
        if (++p->tsdg >= 3)
            tsclamp(p);
        p->dirty = 1;
        osvoicesrelease();
        fxfreetmp(p);
        return 0;
    }

    tsclamp(p);
    if (k == KEY_ENTER)
        return 0;
    if (k == KEY_F2)
        return p->tslot < 0 ? 0 : keepresult(p, fxtsfields[1].value);
    return 1;
}

void fxproc(FXPG *p, FXSND *s)
{
    if (p->kind == FX_TS) {
        tskeep(p, s);
        return;
    }

    osvoicesrelease();
    if (!p->dirty && !p->tpv && p->tslot >= 0)
        return;
    fxfreetmp(p);
    p->full = 2;
    run(p, s);
    if (p->tslot >= 0)
        p->dirty = 0;
}

int fxkeep(FXPG *p, FXSND *s)
{
    if (p->tpv)
        fxproc(p, s);
    if (p->dirty || p->tslot < 0)
        return 0;
    p->dirty = 1;
    return keepresult(p, s->keeparg);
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
        if (p->tslot < 0)
            return;
        p->tpv = p->tcl;
        p->dirty = 0;
    }
    osplayslot(p->tslot);
}

void fxpgrun(FXPG *p, FXSND *s, int kind)
{
    FXFLD *f;
    unsigned b;
    int k, r, sel, d, v;

    if (kind == FX_EQ) {
        fxeqpg(p, s);
        return;
    }

    p->kind = kind;
    p->ftab = kind == FX_TS ? fxtsfields : fxrvbfields;
    p->nfld = kind == FX_TS ? 3 : 5;
    p->fsel = 0;
    p->msg = 0;
    p->pct = -1;
    p->dirty = 1;

    if (kind == FX_TS) {
        b = fxbpmadj(s->tapbpm, s->pitch);
        if (b) {
            if (b < 40)
                b = 40;
            if (b > 240)
                b = 240;
            fxtsfields[0].value = fxtsfields[1].value = b;
        }
    }

    for (;;) {
        draw(p, s);
        while ((k = fxgetkey(p)) == 0)
            ;

        if (k == KEY_F4 || osmodekey(k)) {
            osvoicesrelease();
            fxfreetmp(p);
            return;
        }
        p->msg = 0;

        if (kind == FX_TS) {
            r = tskey(p, k);
            if (r < 0)
                return;
            if (r == 0)
                continue;
        } else if ((k >= 0x80 && k <= 0xBF) || k == KEY_PLAY) {
            osvoicesrelease();
            fxprv(p, s);
            continue;
        }

        switch (k) {
        case KEY_F2:
            if (kind != FX_TS && fxkeep(p, s))
                return;
            continue;
        case KEY_F3:
            if (osvoicessounding())
                osvoicesrelease();
            else
                fxprv(p, s);
            continue;
        case KEY_F1:
            fxproc(p, s);
            continue;
        }

        sel = p->fsel;
        d = 0;
        switch (k) {
        case '<': sel--; break;
        case '>': sel++; break;
        case '^': sel -= kind == FX_TS ? 1 : 2; break;
        case '!': sel += kind == FX_TS ? 1 : 2; break;
        case 0xF1: case '+': d = 1; break;
        case 0xF2: case '-': d = -1; break;
        default: continue;
        }

        if (d == 0) {
            if (sel >= 0 && sel < p->nfld)
                p->fsel = sel;
            continue;
        }
        f = &p->ftab[p->fsel];
        v = f->value + d;
        if (v < f->min || v > f->max)
            continue;
        f->value = v;
        p->dirty = 1;
        p->tsdg = 0;
        osvoicesrelease();
        fxfreetmp(p);
    }
}

int fxrecstop(uint16_t key, int recording, uint16_t *len, uint16_t now, uint16_t *saved, uint8_t *flag)
{
    uint16_t t;

    if (key == KEY_F4) {
        if (*flag) {
            *len = *saved;
            *flag = 0;
        }
        return 0;
    }

    if (key == KEY_F2 && recording && !*flag) {
        *saved = *len;
        t = now / 10;
        if (t == 0)
            t = 1;
        if (t < *saved) {
            *len = t;
            *flag = 1;
        }
    }
    return 1;
}
