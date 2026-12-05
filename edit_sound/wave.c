#include <stdio.h>
#include <string.h>
#include "wave.h"

#define LVL_MID         0x1A
#define LVL_RANGE       15
#define SMP_PER_10MS    441
#define MENU_BYTES      270
#define ENV_TOP         10
#define ENV_MID         26
#define ENV_BOTTOM      42
#define XPORT_MASK      0x3F

#define KEY_HELP        0x48
#define KEY_LEFT        '<'
#define KEY_RIGHT       '>'
#define KEY_UP          '^'
#define KEY_DOWN        '!'
#define KEY_WHEELUP     0xF1
#define KEY_WHEELDN     0xF2
#define KEY_SKIP        0x78

int16_t wavlbuf[WAVE_NSAMP];
int16_t wavrbuf[WAVE_NSAMP];

static unsigned step;
static uint8_t blocks;
static uint8_t hsel = HSEL_ZOOM;
static int oldfld, oldgrp;

static void minmax(const int16_t *s, unsigned n, int16_t *lo, int16_t *hi)
{
    unsigned i;

    for (i = 0; i < n; i++, s += step) {
        if (*s < *lo)
            *lo = *s;
        if (*s > *hi)
            *hi = *s;
    }
}

uint8_t wavlvl(int16_t v)
{
    uint32_t a = v < 0 ? (uint16_t)-v : (uint16_t)v;
    uint16_t r = (a * LVL_RANGE + 0x4000) / 0x8000;

    return v < 0 ? LVL_MID + r : LVL_MID - r;
}

static int fetch(WAVED *ed, uint32_t p, uint32_t *bs, uint32_t *be)
{
    uint32_t left = ed->vwlen - p;
    unsigned n = left > WAVE_NSAMP ? WAVE_NSAMP : left;
    uint32_t a = ed->addr + ed->vwst + p;

    *bs = p;
    *be = p + n;
    osdma(a, wavlbuf, n, 1);
    if (ed->stereo)
        osdma(a + ed->length, wavrbuf, n, 1);

    if ((++blocks & 3) == 0) {
        osedpoll(ed);
        if (ed->abort)
            return -1;
    }
    return 0;
}

int wavproc(WAVED *ed)
{
    uint32_t per = ed->vwlen / WAVE_COLS, rem = ed->vwlen % WAVE_COLS;
    uint32_t p = 0, upto = 0, bs = 0, be = 0, lim;
    unsigned acc = 0, n;
    int16_t lo = 0, hi = 0;
    int col;

    step = 1;
    if (per > 512) {
        step = (per + 511) >> 9;
        if (per >= 0x10000 || step > WAVE_MAXSTEP)
            step = WAVE_MAXSTEP;
    }

    ed->colsdone = 0;
    for (col = 0; col < WAVE_COLS; col++) {
        upto += per;
        acc += rem;
        if (acc >= WAVE_COLS) {
            acc -= WAVE_COLS;
            upto++;
        }

        lo = 0x7FFF;
        hi = -0x8000;
        while (p < upto) {
            if (p >= be && fetch(ed, p, &bs, &be))
                return -1;
            lim = (upto < be ? upto : be) - p;
            n = (lim + step - 1) / step;
            minmax(wavlbuf + (p - bs), n, &lo, &hi);
            if (ed->stereo)
                minmax(wavrbuf + (p - bs), n, &lo, &hi);
            p += n * step;
        }

        ed->level[col][0] = wavlvl(hi);
        ed->level[col][1] = wavlvl(lo);
        ed->colsdone = col + 1;
    }
    ed->vmin = lo;
    ed->vmax = hi;
    return 0;
}

static uint8_t *firstnote(int snd)
{
    uint8_t *n = pgmnotes + PGM_NOTES;
    int i;

    for (i = 0; i < 64; i++, n += NOTE_SIZE)
        if (n[NOTE_SOUND] == (uint8_t)snd)
            return n;
    return 0;
}

static uint8_t *curnote(const WAVED *ed)
{
    return ed->sndpresent ? firstnote(ed->sndidx) : 0;
}

uint32_t wavenvsmps(uint8_t v)
{
    if (v > 100)
        v = 100;
    return (uint32_t)envelopems[v] * SMP_PER_10MS / 10;
}

int wavfades(WAVED *ed, uint32_t *fin, uint32_t *fout)
{
    uint8_t *n = curnote(ed);

    *fin = 0;
    *fout = 0;
    if (!n)
        return 0;

    *fin = wavenvsmps(n[NOTE_ATTACK]);
    if (n[NOTE_DECAYMODE] == 0)
        *fout = wavenvsmps(n[NOTE_DECAY]);
    return 1;
}

void wavsetnotes(WAVED *ed, int off, uint8_t v)
{
    uint8_t *n = pgmnotes + PGM_NOTES;
    int i;

    if (!ed->sndpresent)
        return;
    for (i = 0; i < 64; i++, n += NOTE_SIZE) {
        if (n[NOTE_SOUND] != (uint8_t)ed->sndidx)
            continue;
        n[off] = v;
        if (off == NOTE_DECAY)
            n[NOTE_DECAYMODE] = 0;
    }
}

int wavrevfind(const WAVED *ed, const REVTAB *t)
{
    int i;

    for (i = 0; i < WAVE_REVN; i++) {
        if (t->used[i] && t->e[i].addr == ed->addr && t->e[i].length == ed->length
            && !memcmp(t->e[i].name, ed->name, 16))
            return i;
    }
    return -1;
}

void wavrevadd(const WAVED *ed, REVTAB *t, uint32_t a, uint32_t b)
{
    REVENT *e;
    int i = 0;

    while (i < WAVE_REVN && t->used[i])
        i++;
    if (i == WAVE_REVN) {
        i = t->oldest;
        t->oldest = (t->oldest + 1) % WAVE_REVN;
    }

    e = &t->e[i];
    t->used[i] = 1;
    memcpy(e->name, ed->name, 16);
    e->addr = ed->addr;
    e->length = ed->length;
    e->a = a;
    e->b = b;
}

static void flip(int16_t *b, unsigned n)
{
    int16_t *e = b + n - 1, x;

    while (b < e) {
        x = *b;
        *b++ = *e;
        *e-- = x;
    }
}

static void dmalocked(uint32_t addr, int16_t *buf, unsigned n, int read)
{
    osdmalock++;
    osdma(addr, buf, n, read);
    osdmalock--;
}

/* swap from both ends inward, one buffer per side */
static void revchan(uint32_t base, uint32_t a, uint32_t b)
{
    uint32_t half;
    unsigned n;

    while (b > a) {
        half = (b - a) / 2;
        n = half > WAVE_NSAMP ? WAVE_NSAMP : half;
        if (n == 0)
            break;

        dmalocked(base + a, wavlbuf, n, 1);
        dmalocked(base + b - n, wavrbuf, n, 1);
        flip(wavlbuf, n);
        flip(wavrbuf, n);
        dmalocked(base + a, wavrbuf, n, 0);
        dmalocked(base + b - n, wavlbuf, n, 0);

        a += n;
        b -= n;
    }
}

int wavrev(WAVED *ed, uint32_t a, uint32_t b)
{
    uint16_t t0;
    int tries;

    osvoicesrelease();
    for (tries = 0; tries < 20; tries++) {
        if (osdsptake())
            return -1;
        if (!osvoicessounding()) {
            revchan(ed->addr, a, b);
            if (ed->stereo)
                revchan(ed->addr + ed->length, a, b);
            osdsptovoices();
            osdsprelease();
            return 0;
        }
        osdsprelease();

        t0 = ostick;
        while (ostick == t0)
            ;
    }
    return -1;
}

static int stopped(const WAVED *ed)
{
    return ed->sndpresent && !ed->busy && !ostransport
        && !(ostransportflags & XPORT_MASK) && !osdmalock;
}

static WAVKEYRES revwheel(WAVED *ed, REVTAB *t, int dir)
{
    uint32_t a, b;
    int i;

    if (!stopped(ed))
        return WK_MAIN;
    osedflushdigs(ed);

    i = wavrevfind(ed, t);
    if (i >= 0) {
        if (dir > 0 || wavrev(ed, t->e[i].a, t->e[i].b))
            return WK_MAIN;
        t->used[i] = 0;
        return WK_REPROCESS;
    }
    if (dir < 0)
        return WK_MAIN;

    a = ed->start;
    b = ed->end > ed->length ? ed->length : ed->end;
    if (b < a || b - a < 2 || wavrev(ed, a, b))
        return WK_MAIN;
    wavrevadd(ed, t, a, b);
    return WK_REPROCESS;
}

static WAVKEYRES wheel(WAVED *ed, REVTAB *t, int dir)
{
    uint8_t *n;
    int off, v;

    if (hsel == HSEL_ZOOM)
        return WK_ZOOM;
    if (hsel == HSEL_REVERSE)
        return revwheel(ed, t, dir);

    if (!ed->sndpresent || ed->busy)
        return WK_MAIN;
    osedflushdigs(ed);
    n = curnote(ed);
    if (!n)
        return WK_MAIN;

    if (hsel == HSEL_FADEIN) {
        off = NOTE_ATTACK;
        v = n[NOTE_ATTACK];
    } else {
        off = NOTE_DECAY;
        v = n[NOTE_DECAY];
        if (n[NOTE_DECAYMODE]) {
            if (dir < 0)
                return WK_MAIN;
            v = 0;
        }
    }

    v += dir;
    if (v < 0)
        v = 0;
    if (v > 100)
        v = 100;
    wavsetnotes(ed, off, v);
    return WK_DRAW;
}

WAVKEYRES wavkey(WAVED *ed, REVTAB *t, int key)
{
    if (key == KEY_HELP) {
        osedflushdigs(ed);
        if (!ed->menuopen) {
            oldfld = ed->field;
            oldgrp = ed->diggrp;
            ed->field = 0;
            hsel = HSEL_ZOOM;
        } else if (ed->field == 0) {
            ed->field = oldfld;
            ed->diggrp = oldgrp;
        }
        return WK_HELP;
    }

    if (ed->menuopen && ed->field == 0) {
        switch (key) {
        case KEY_LEFT:
            osedflushdigs(ed);
            if (hsel > 0)
                hsel--;
            return WK_DRAW;
        case KEY_RIGHT:
            osedflushdigs(ed);
            if (hsel < HSEL_ZOOM) {
                hsel++;
                return WK_DRAW;
            }
            ed->field = 1;
            ed->diggrp = osedfirstgrp(ed);
            return WK_FIELD;
        case KEY_WHEELUP:
            return wheel(ed, t, 1);
        case KEY_WHEELDN:
            return wheel(ed, t, -1);
        case KEY_UP:
            osedflushdigs(ed);
            ed->field = 3;
            return WK_FIELD;
        }
    } else if (ed->menuopen) {
        if (key == KEY_DOWN && ed->field == 3) {
            osedflushdigs(ed);
            ed->field = 0;
            return WK_FIELD;
        }
        if (key == KEY_LEFT && ed->field == 1 && ed->diggrp == osedfirstgrp(ed))
            hsel = HSEL_ZOOM;
    }

    return key == KEY_SKIP ? WK_ORIGINAL : WK_DISPATCH;
}

void wavhelpsoft(WAVED *ed)
{
    if (ed->field != 1 && ed->field != 2) {
        oldfld = ed->field;
        oldgrp = ed->diggrp;
        ed->field = 0;
    }
    hsel = HSEL_ZOOM;
}

WAVKEYRES wavhelpfade(WAVED *ed)
{
    int f;

    if (hsel > HSEL_FADEOUT)
        return WK_DRAW;
    f = ed->field;
    ed->field = hsel + 1;
    osedfield(ed);
    ed->field = f;
    return WK_DRAW;
}

static void dot(WAVED *ed, int x, int y, int on)
{
    uint8_t *p = ed->lcd + y * LCD_ROW_BYTES + x / 8;
    uint8_t bit = 1 << (x & 7);

    if (on)
        *p |= bit;
    else
        *p &= ~bit;
}

static void flipdot(WAVED *ed, int x, int y)
{
    ed->lcd[y * LCD_ROW_BYTES + x / 8] ^= 1 << (x & 7);
}

static unsigned in15(uint32_t d, uint32_t span)
{
    uint32_t n = d * 15;

    while (span > 0xFFFF) {
        span >>= 1;
        n >>= 1;
    }
    if (span == 0 || (n >> 16) >= span)
        return 15;
    return n / span;
}

static unsigned envh(const WAVED *ed, uint32_t p, uint32_t fin, uint32_t fout)
{
    unsigned h = 16, v;

    if (p < ed->start || p >= ed->end)
        return 16;
    if (fin && p - ed->start < fin) {
        v = in15(p - ed->start, fin);
        if (v < h)
            h = v;
    }
    if (fout && ed->end - p <= fout) {
        v = in15(ed->end - p, fout);
        if (v < h)
            h = v;
    }
    return h;
}

static void envcol(WAVED *ed, int x, unsigned h)
{
    int y;

    for (y = ENV_TOP; y < ENV_MID - (int)h; y++)
        dot(ed, x, y, 0);
    dot(ed, x, ENV_MID - h, 1);
    dot(ed, x, ENV_MID + h, 1);
    for (y = ENV_MID + h + 1; y <= ENV_BOTTOM; y++)
        dot(ed, x, y, 0);
}

static void drawfades(WAVED *ed, uint32_t fin, uint32_t fout)
{
    uint32_t per = ed->vwlen / WAVE_COLS, rem = ed->vwlen % WAVE_COLS;
    uint32_t p = ed->vwst;
    unsigned acc = 0, h;
    int x;

    if (!fin && !fout)
        return;

    for (x = 2; x < WAVE_COLS + 2; x++) {
        if (x > ed->linestx && x < ed->lineendx) {
            h = envh(ed, p, fin, fout);
            if (h < 16)
                envcol(ed, x, h);
        }
        p += per;
        acc += rem;
        if (acc >= WAVE_COLS) {
            acc -= WAVE_COLS;
            p++;
        }
    }
}

static int puttext(int x, const char *s)
{
    for (; *s; s++, x += 6)
        oschar(x, 1, *s);
    return x;
}

static const char *menuval(WAVED *ed, const REVTAB *t, char *buf)
{
    uint8_t *n;
    uint8_t v;

    if (hsel == HSEL_REVERSE)
        return ed->sndpresent && wavrevfind(ed, t) >= 0 ? "ON" : "OFF";

    n = curnote(ed);
    if (!n)
        return "NO PAD";
    v = n[NOTE_ATTACK];
    if (hsel == HSEL_FADEOUT) {
        if (n[NOTE_DECAYMODE])
            return "OFF";
        v = n[NOTE_DECAY];
    }
    sprintf(buf, "%uMS", envelopems[v]);
    return buf;
}

static void drawmenu(WAVED *ed, const REVTAB *t)
{
    static const char *const label[3] = { "FADE IN", "FADE OUT", "REVERSE" };
    static const int lx[3] = { 0, 48, 102 };
    char zbuf[12], vbuf[12];
    const char *val;
    int i, x, y, zx, x0, w;

    memset(ed->lcd, 0, MENU_BYTES);
    for (i = 0; i < 3; i++)
        puttext(lx[i], label[i]);

    sprintf(zbuf, "+/-x%u", 1u << (ed->zoomlvl > 8 ? 8 : ed->zoomlvl));
    zx = 240 - 6 * strlen(zbuf);
    puttext(zx, zbuf);
    if (ed->field != 0)
        return;

    if (hsel == HSEL_ZOOM) {
        x0 = zx;
        w = 6 * strlen(zbuf);
    } else {
        val = menuval(ed, t, vbuf);
        puttext(zx - 6 - 6 * strlen(val), val);
        x0 = lx[hsel];
        w = 6 * strlen(label[hsel]);
    }

    for (x = x0 > 0 ? x0 - 1 : 0; x < x0 + w; x++)
        for (y = 0; y < 9; y++)
            flipdot(ed, x, y);
}

void wavovl(WAVED *ed, const REVTAB *t)
{
    uint32_t fin, fout;
    int x, y, have;

    if (ed->sndpresent && ed->waveformpend && !ed->logoflag && !ostransport
        && !(ostransportflags & XPORT_MASK))
        return;

    have = wavfades(ed, &fin, &fout);
    if (have && !ed->waveformpend && !ed->busy)
        drawfades(ed, fin, fout);

    if (ed->menuopen) {
        drawmenu(ed, t);
        return;
    }
    for (x = 186; x < 240; x++)
        for (y = 0; y < 9; y++)
            dot(ed, x, y, 0);
    puttext(186, ed->logoflag ? "HELP~MORE" : "HELP:MORE");
}

void wavprvfades(int edact, uint8_t snd, uint8_t *voice)
{
    uint8_t *n;

    if (!edact)
        return;
    n = firstnote(snd);
    if (!n)
        return;

    voice[NOTE_ATTACK] = n[NOTE_ATTACK];
    if (n[NOTE_DECAYMODE] == 0)
        voice[NOTE_DECAY] = n[NOTE_DECAY];
}
