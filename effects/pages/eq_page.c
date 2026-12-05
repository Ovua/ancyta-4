#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "fx_pages.h"
#include "../eq/eq.h"

#define NBANDS      4
#define NPOS        120
#define YMID        31
#define YTOP        9
#define YBOT        53
#define LCD_W       240
#define LCD_H       64
#define LCD_ROW     30
#define OUT_MIN     -12
#define OUT_MAX     6

#define KEY_F1      0x78
#define KEY_F2      0x79
#define KEY_F3      0x7A
#define KEY_F4      0x75
#define KEY_PLAY    0xF3

extern const uint8_t eqfpos[109], eqqgrp[17], eqqx10[17], eqshelf[60], eqshape[480];

typedef struct {
    int on, type, freq, gain, q;
} EQB;

static EQB bands[NBANDS] = {
    { 1, EQ_LOSHELF, 21, 0, 4 },
    { 1, EQ_BELL,    45, 0, 6 },
    { 1, EQ_BELL,    77, 0, 6 },
    { 1, EQ_HISHELF, 97, 0, 4 },
};
static int outgain;
static int cur;         /* band 0..3, or NBANDS for the output gain */
static int fld;

static const int fldmin[5] = { 0, 0, -12, 0, 0 };
static const int fldmax[5] = { 5, 108, 12, 16, 1 };
static const int fldx[5] = { 12, 66, 114, 150, 186 };
static const int fldw[5] = { 50, 44, 32, 32, 20 };
static const char *const typename[6] = {
    "LO CUT", "LO SHELF", "BELL", "NOTCH", "HI SHELF", "HI CUT"
};
static const uint16_t octhz[12] = {
    1920, 2034, 2155, 2283, 2419, 2563, 2715, 2877, 3048, 3229, 3421, 3624
};
static uint8_t curve[NPOS];

static int hasgain(int t)
{
    return t == EQ_LOSHELF || t == EQ_BELL || t == EQ_HISHELF;
}

static int *fldptr(EQB *b, int f)
{
    switch (f) {
    case 0: return &b->type;
    case 1: return &b->freq;
    case 2: return &b->gain;
    case 3: return &b->q;
    default: return &b->on;
    }
}

static const char *gaintxt(int g, char *b)
{
    char n[12];

    sprintf(b, "%sdB", fxnum(g, 1, n));
    return b;
}

static const char *freqtxt(int k, char *b)
{
    int oct = k / 12 - 6;
    unsigned v = octhz[k % 12], t;

    if (oct >= 0)
        v <<= oct;
    else
        v = (v + (1u << (-oct - 1))) >> -oct;

    if (v < 1000) {
        sprintf(b, "%uHz", v);
    } else {
        t = (v + 50) / 100;
        sprintf(b, "%u.%ukHz", t / 10, t % 10);
    }
    return b;
}

static const char *qtxt(int q, char *b)
{
    unsigned x = eqqx10[q];

    if (x >= 100)
        strcpy(b, "Q10");
    else
        sprintf(b, "Q%u.%u", x / 10, x % 10);
    return b;
}

static int level(int pos)
{
    const uint8_t *g;
    int sum = outgain * 16, i, d, v;
    EQB *b;

    for (i = 0; i < NBANDS; i++) {
        b = &bands[i];
        if (!b->on)
            continue;
        d = pos - eqfpos[b->freq];
        g = eqshape + eqqgrp[b->q] * NPOS;

        switch (b->type) {
        case EQ_BELL:
            v = (g[abs(d) >> 2] * b->gain) >> 4;
            break;
        case EQ_NOTCH:
            v = (int8_t)g[30 + (abs(d) >> 2)] * 4;
            break;
        case EQ_LOCUT:
            v = (int8_t)g[60 + ((119 - d) >> 2)] * 4;
            break;
        case EQ_HICUT:
            v = (int8_t)g[60 + ((d + 119) >> 2)] * 4;
            break;
        case EQ_HISHELF:
            v = (eqshelf[(119 - d) >> 2] * b->gain) >> 4;
            break;
        default:
            v = (eqshelf[(d + 119) >> 2] * b->gain) >> 4;
            break;
        }
        sum += v;
    }
    return sum;
}

static void pset(int x, int y)
{
    if (x >= 0 && x < LCD_W && y >= 0 && y < LCD_H)
        osfb()[y * LCD_ROW + x / 8] |= 1 << (x & 7);
}

static void box(int x, int y, int w, int h, int flip)
{
    uint8_t *fb = osfb();
    int px, py;

    for (py = y; py < y + h && py < LCD_H; py++) {
        for (px = x; px < x + w && px < LCD_W; px++) {
            if (flip)
                fb[py * LCD_ROW + px / 8] ^= 1 << (px & 7);
            else
                fb[py * LCD_ROW + px / 8] &= ~(1 << (px & 7));
        }
    }
}

static void node(int i)
{
    int p = eqfpos[bands[i].freq];
    int x = p * 2 - 4, y = curve[p] - 5;

    if (x < 0)
        x = 0;
    if (x > 231)
        x = 231;
    if (y < YTOP)
        y = YTOP;
    if (y > YBOT - 9)
        y = YBOT - 9;

    box(x, y, 9, 10, 0);
    osdrwchar(x + 2, y + 1, '1' + i);
    if (!bands[i].on)
        return;
    if (i == cur)
        box(x, y, 9, 10, 1);
    else
        osdrwkey(x, y, 9, 10);
}

static void grid(void)
{
    static const int hline[5][2] = {
        { YMID, 2 }, { YMID - 10, 6 }, { YMID + 10, 6 }, { YMID - 21, 6 }, { YMID + 21, 6 }
    };
    static const int vx[3] = { 56, 134, 214 };
    static const char *const vlabel[3] = { "100", "1k", "10k" };
    int i, x, y;

    for (i = 0; i < 5; i++)
        for (x = 0; x < LCD_W; x += hline[i][1])
            pset(x, hline[i][0]);
    for (i = 0; i < 3; i++) {
        for (y = YTOP; y <= YBOT; y += 3)
            pset(vx[i], y);
        fxtxt(vx[i] + 2, 46, vlabel[i]);
    }
}

static void drawcurve(void)
{
    int s, y, v;

    for (s = 0; s < NPOS; s++) {
        y = YMID - ((level(s) * 7) >> 6);
        if (y < YTOP)
            y = YTOP;
        if (y > YBOT)
            y = YBOT;
        curve[s] = y;

        if (s > 0)
            for (v = y; v != curve[s - 1]; v += v < curve[s - 1] ? 1 : -1)
                pset(s * 2, v);
        pset(s * 2, y);
        pset(s * 2 + 1, y);
    }
}

static void eqdraw(FXPG *p)
{
    const char *keys[4];
    char b[16], n[12], outkey[24];
    EQB *d;
    int i, x;

    osdrwclear();
    grid();
    drawcurve();
    for (i = 0; i < NBANDS; i++)
        if (i != cur)
            node(i);
    if (cur < NBANDS)
        node(cur);

    if (p->msg) {
        fxtxt(0, 0, "EQ");
        x = fxtxt(30, 0, p->msg);
        if (p->pct >= 0) {
            x = fxtxt(x, 0, fxnum(p->pct, 0, n));
            osdrwchar(x, 0, '%');
        }
    } else if (cur >= NBANDS) {
        fxtxt(0, 0, "OUTPUT GAIN");
        fxtxt(84, 0, gaintxt(outgain, b));
        fxinv(83, 0, 32, 8);
    } else {
        d = &bands[cur];
        osdrwchar(0, 0, '1' + cur);
        fxtxt(fldx[0], 0, typename[d->type]);
        fxtxt(fldx[1], 0, freqtxt(d->freq, b));
        fxtxt(fldx[2], 0, hasgain(d->type) ? gaintxt(d->gain, b) : "--");
        fxtxt(fldx[3], 0, qtxt(d->q, b));
        fxtxt(fldx[4], 0, d->on ? "ON" : "OFF");
        fxinv(fldx[fld] - 1, 0, fldw[fld], 8);
    }

    sprintf(outkey, "OUT %s", gaintxt(outgain, b));
    keys[0] = "PROCESS";
    keys[1] = p->tslot >= 0 ? "KEEP" : outkey;
    keys[2] = "PLAY/STOP";
    keys[3] = "BACK";
    for (i = 0; i < 4; i++) {
        osdrwkey(i * 60, 0x37, 60, 9);
        fxtxt(i * 60 + 3, 0x38, keys[i]);
    }
    if (cur >= NBANDS)
        fxinv(61, 0x38, 58, 7);
    osdrwflush();
}

void fxeqapl(const int16_t *l, const int16_t *r, uint32_t n, int16_t *ol, int16_t *orr)
{
    EQBAND eb[NBANDS];
    int i;

    for (i = 0; i < NBANDS; i++) {
        eb[i].on = bands[i].on;
        eb[i].type = bands[i].type;
        eb[i].freqidx = bands[i].freq;
        eb[i].gndb = bands[i].gain;
        eb[i].qidx = bands[i].q;
    }
    eqproc(l, n, eb, outgain, ol);
    if (r)
        eqproc(r, n, eb, outgain, orr);
}

static int change(int d)
{
    int *v, nv;

    if (cur >= NBANDS) {
        nv = outgain + d;
        if (nv < OUT_MIN || nv > OUT_MAX)
            return 0;
        outgain = nv;
        return 1;
    }

    if (fld == 2 && !hasgain(bands[cur].type))
        return 0;
    v = fldptr(&bands[cur], fld);
    nv = *v + d;
    if (nv < fldmin[fld] || nv > fldmax[fld])
        return 0;
    *v = nv;
    return 1;
}

void fxeqpg(FXPG *p, FXSND *s)
{
    int k, d;

    p->kind = FX_EQ;
    p->msg = 0;
    p->pct = -1;
    p->dirty = 1;

    if (!s->present) {
        p->msg = "NO SOUND";
        eqdraw(p);
        while (!fxgetkey(p))
            ;
        return;
    }

    for (;;) {
        eqdraw(p);
        while ((k = fxgetkey(p)) == 0)
            ;

        if (k == KEY_F4 || osmodekey(k)) {
            osvoicesrelease();
            fxfreetmp(p);
            return;
        }
        p->msg = 0;

        if ((k >= 0x80 && k <= 0xBF) || k == KEY_PLAY) {
            osvoicesrelease();
            fxprv(p, s);
            continue;
        }

        switch (k) {
        case KEY_F3:
            if (osvoicessounding())
                osvoicesrelease();
            else
                fxprv(p, s);
            continue;
        case KEY_F1:
            fxproc(p, s);
            continue;
        case KEY_F2:
            if (fxkeep(p, s))
                return;
            continue;
        case '^':
            cur = (cur == 0 || cur >= NBANDS) ? NBANDS - 1 : cur - 1;
            continue;
        case '!':
            cur = cur + 1 >= NBANDS ? 0 : cur + 1;
            continue;
        case '<':
        case '>':
            if (cur >= NBANDS)
                cur = 0;
            else if (k == '<' && fld > 0)
                fld--;
            else if (k == '>' && fld < 4)
                fld++;
            continue;
        }

        if (k >= '1' && k <= '5') {
            cur = k - '1';
            continue;
        }

        d = 0;
        if (k == 0xF1 || k == '+')
            d = 1;
        else if (k == 0xF2 || k == '-')
            d = -1;
        if (d == 0 || !change(d))
            continue;

        p->dirty = 1;
        p->tsdg = 0;
        osvoicesrelease();
        fxfreetmp(p);
    }
}
