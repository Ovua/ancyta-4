#include "wave.h"
#include <stdio.h>
#include <string.h>

int16_t wavlbuf[WAVE_NSAMP];
int16_t wavrbuf[WAVE_NSAMP];

static unsigned step;
static uint8_t blocks;
static uint8_t hsel = HSEL_ZOOM;
static int svdfld, svdgrp;

static void scan(const int16_t *s, unsigned n, int16_t *mn, int16_t *mx)
{
    int16_t lo = *mn, hi = *mx;
    for (; n; n--, s += step) {
        if (*s < lo) lo = *s;
        if (*s > hi) hi = *s;
    }
    *mn = lo;
    *mx = hi;
}

uint8_t wavlvl(int16_t v)
{
    int neg = v < 0;
    uint32_t a = neg ? (uint16_t)-v : (uint16_t)v;
    uint16_t r = (uint16_t)((a * 15 + 0x4000) / 0x8000);
    return (uint8_t)((neg ? r : (uint16_t)-r) + 0x1A);
}

static int load(WAVED *ed, uint32_t p, uint32_t *bs, uint32_t *be)
{
    uint32_t left = ed->vwlen - p;
    unsigned n = left > WAVE_NSAMP ? WAVE_NSAMP : (unsigned)left;
    uint32_t a = ed->addr + ed->vwst + p;
    *bs = p;
    *be = p + n;
    osdma(a, wavlbuf, n, 1);
    if (ed->stereo) osdma(a + ed->length, wavrbuf, n, 1);
    if ((++blocks & 3) == 0) {
        osedpoll(ed);
        if (ed->abort) return -1;
    }
    return 0;
}

int wavproc(WAVED *ed)
{
    uint32_t q = ed->vwlen / WAVE_COLS, r = ed->vwlen % WAVE_COLS;
    uint32_t p = 0, t = 0, bs = 0, be = 0;
    unsigned acc = 0;
    int16_t mn = 0, mx = 0;
    step = 1;
    if (q > 512) step = q >= 0x10000 || (q + 511) >> 9 > WAVE_MAXSTEP ? WAVE_MAXSTEP : (unsigned)((q + 511) >> 9);
    ed->colsdone = 0;
    for (int col = 0; col < WAVE_COLS; col++) {
        t += q;
        acc += (unsigned)r;
        if (acc >= WAVE_COLS) { acc -= WAVE_COLS; t++; }
        mn = 0x7FFF;
        mx = (int16_t)0x8000;
        while (p < t) {
            if (p >= be && load(ed, p, &bs, &be)) return -1;
            uint32_t lim = (t < be ? t : be) - p;
            unsigned cnt = (unsigned)((lim + step - 1) / step);
            scan(wavlbuf + (p - bs), cnt, &mn, &mx);
            if (ed->stereo) scan(wavrbuf + (p - bs), cnt, &mn, &mx);
            p += (uint32_t)cnt * step;
        }
        ed->level[col][0] = wavlvl(mx);
        ed->level[col][1] = wavlvl(mn);
        ed->colsdone = col + 1;
    }
    ed->vmin = mn;
    ed->vmax = mx;
    return 0;
}

static int cursnd(const WAVED *ed)
{
    return ed->sndpresent ? ed->sndidx : -1;
}

static uint8_t *firstnote(int sound)
{
    for (int i = 0; i < 64; i++) {
        uint8_t *n = pgmnotes + 0x3E + i * NOTE_SIZE;
        if (n[NOTE_SOUND] == (uint8_t)sound) return n;
    }
    return NULL;
}

uint32_t wavenvsmps(uint8_t v)
{
    if (v > 100) v = 100;
    return (uint32_t)envelopems[v] * 441 / 10;
}

int wavfades(WAVED *ed, uint32_t *fin, uint32_t *fout)
{
    *fin = *fout = 0;
    int s = cursnd(ed);
    uint8_t *n = s < 0 ? NULL : firstnote(s);
    if (!n) return 0;
    *fin = wavenvsmps(n[NOTE_ATTACK]);
    if (n[NOTE_DECAY_MODE] == 0) *fout = wavenvsmps(n[NOTE_DECAY]);
    return 1;
}

void wavsetnotes(WAVED *ed, int off, uint8_t v)
{
    int s = cursnd(ed);
    if (s < 0) return;
    for (int i = 0; i < 64; i++) {
        uint8_t *n = pgmnotes + 0x3E + i * NOTE_SIZE;
        if (n[NOTE_SOUND] != (uint8_t)s) continue;
        n[off] = v;
        if (off == NOTE_DECAY) n[NOTE_DECAY_MODE] = 0;
    }
}

int wavrevfind(const WAVED *ed, const REVTAB *t)
{
    for (int i = 0; i < WAVE_REVN; i++)
        if (t->used[i] && t->e[i].addr == ed->addr && t->e[i].length == ed->length &&
            !memcmp(t->e[i].name, ed->name, 16))
            return i;
    return -1;
}

void wavrevadd(const WAVED *ed, REVTAB *t, uint32_t a, uint32_t b)
{
    int i = 0;
    while (i < WAVE_REVN && t->used[i]) i++;
    if (i == WAVE_REVN) {
        i = t->oldest;
        t->oldest = (uint8_t)((t->oldest + 1) & (WAVE_REVN - 1));
    }
    t->used[i] = 1;
    memcpy(t->e[i].name, ed->name, 16);
    t->e[i].addr = ed->addr;
    t->e[i].length = ed->length;
    t->e[i].a = a;
    t->e[i].b = b;
}

static void revbuf(int16_t *b, unsigned n)
{
    for (unsigned i = 0, j = n - 1; i < n / 2; i++, j--) {
        int16_t x = b[i];
        b[i] = b[j];
        b[j] = x;
    }
}

static void lockeddma(uint32_t addr, int16_t *buf, unsigned n, int read)
{
    osdmalock++;
    osdma(addr, buf, n, read);
    osdmalock--;
}

static void revch(uint32_t base, uint32_t a, uint32_t b)
{
    while (b > a) {
        uint32_t half = (b - a) / 2;
        unsigned n = half > WAVE_NSAMP ? WAVE_NSAMP : (unsigned)half;
        if (!n) break;
        lockeddma(base + a, wavlbuf, n, 1);
        lockeddma(base + b - n, wavrbuf, n, 1);
        revbuf(wavlbuf, n);
        revbuf(wavrbuf, n);
        lockeddma(base + a, wavrbuf, n, 0);
        lockeddma(base + b - n, wavlbuf, n, 0);
        a += n;
        b -= n;
    }
}

int wavrev(WAVED *ed, uint32_t a, uint32_t b)
{
    osvoicesrelease();
    for (int tries = 20; tries; tries--) {
        if (osdsptake()) return -1;
        if (!osvoicessounding()) {
            revch(ed->addr, a, b);
            if (ed->stereo) revch(ed->addr + ed->length, a, b);
            osdsptovoices();
            osdsprelease();
            return 0;
        }
        osdsprelease();
        uint16_t t0 = ostick;
        while (ostick == t0) {}
    }
    return -1;
}

static int idle(const WAVED *ed)
{
    return ed->sndpresent && !ed->busy && !ostransport && !(ostransportflags & 0x3F) && !osdmalock;
}

static int idlelive(const WAVED *ed)
{
    return ed->sndpresent && !ed->busy;
}

enum { K_HELP = 0x48, K_LEFT = 0x3C, K_RIGHT = 0x3E, K_UP = 0x5E, K_DOWN = 0x21, K_WUP = 0xF1, K_WDN = 0xF2, K_SKIP = 0x78 };

static WAVKEYRES wheel(WAVED *ed, REVTAB *t, int dir)
{
    if (hsel == HSEL_ZOOM) return WK_ZOOM;
    if (hsel == HSEL_REVERSE) {
        if (!idle(ed)) return WK_MAIN;
        osedflushdigs(ed);
        int i = wavrevfind(ed, t);
        if (i >= 0) {
            if (dir > 0) return WK_MAIN;
            if (wavrev(ed, t->e[i].a, t->e[i].b)) return WK_MAIN;
            t->used[i] = 0;
            return WK_REPROCESS;
        }
        if (dir < 0) return WK_MAIN;
        uint32_t a = ed->start, b = ed->end > ed->length ? ed->length : ed->end;
        if (b < a || b - a < 2) return WK_MAIN;
        if (wavrev(ed, a, b)) return WK_MAIN;
        wavrevadd(ed, t, a, b);
        return WK_REPROCESS;
    }
    if (!idlelive(ed)) return WK_MAIN;
    osedflushdigs(ed);
    int s = cursnd(ed);
    uint8_t *n = s < 0 ? NULL : firstnote(s);
    if (!n) return WK_MAIN;
    int off, v;
    if (hsel == HSEL_FADE_IN) {
        off = NOTE_ATTACK;
        v = n[NOTE_ATTACK];
    } else {
        off = NOTE_DECAY;
        v = n[NOTE_DECAY];
        if (n[NOTE_DECAY_MODE] != 0) {
            if (dir < 0) return WK_MAIN;
            v = 0;
        }
    }
    v += dir;
    if (v < 0) v = 0;
    if (v > 100) v = 100;
    wavsetnotes(ed, off, (uint8_t)v);
    return WK_DRAW;
}

WAVKEYRES wavkey(WAVED *ed, REVTAB *t, int key)
{
    if (key == K_HELP) {
        osedflushdigs(ed);
        if (!ed->menuopen) {
            svdfld = ed->field;
            svdgrp = ed->diggrp;
            ed->field = 0;
            hsel = HSEL_ZOOM;
        } else if (ed->field == 0) {
            ed->field = svdfld;
            ed->diggrp = svdgrp;
        }
        return WK_HELP;
    }
    if (ed->menuopen) {
        if (ed->field == 0) {
            switch (key) {
            case K_LEFT:
                osedflushdigs(ed);
                if (hsel) hsel--;
                return WK_DRAW;
            case K_RIGHT:
                osedflushdigs(ed);
                if (hsel < HSEL_ZOOM) { hsel++; return WK_DRAW; }
                ed->field = 1;
                ed->diggrp = osedfirstgrp(ed);
                return WK_FIELD;
            case K_WUP: return wheel(ed, t, 1);
            case K_WDN: return wheel(ed, t, -1);
            case K_UP:
                osedflushdigs(ed);
                ed->field = 3;
                return WK_FIELD;
            default: break;
            }
        } else if (key == K_DOWN && ed->field == 3) {
            osedflushdigs(ed);
            ed->field = 0;
            return WK_FIELD;
        } else if (key == K_LEFT && ed->field == 1 && ed->diggrp == osedfirstgrp(ed)) {
            hsel = HSEL_ZOOM;
        }
    }
    return key == K_SKIP ? WK_ORIGINAL : WK_DISPATCH;
}

static void pix(WAVED *ed, int x, int y, int on)
{
    uint8_t *p = ed->lcd + y * WAVE_ROW_BYTES + (x >> 3);
    uint8_t b = (uint8_t)(1 << (x & 7));
    if (on) *p |= b; else *p &= (uint8_t)~b;
}

static void pixxor(WAVED *ed, int x, int y)
{
    ed->lcd[y * WAVE_ROW_BYTES + (x >> 3)] ^= (uint8_t)(1 << (x & 7));
}

static unsigned frac15(uint32_t d, uint32_t div)
{
    uint32_t n = d * 15;
    while (div > 0xFFFF) { div >>= 1; n >>= 1; }
    if (!div || (n >> 16) >= div) return 15;
    return (unsigned)(n / div);
}

static unsigned envheight(const WAVED *ed, uint32_t p, uint32_t fin, uint32_t fout)
{
    unsigned h = 16;
    if (p < ed->start || p >= ed->end) return 16;
    if (fin && p - ed->start < fin) {
        unsigned v = frac15(p - ed->start, fin);
        if (v < h) h = v;
    }
    if (fout && ed->end - p <= fout) {
        unsigned v = frac15(ed->end - p, fout);
        if (v < h) h = v;
    }
    return h;
}

static void envcol(WAVED *ed, int x, unsigned h)
{
    int y = 10;
    for (; y < 26 - (int)h; y++) pix(ed, x, y, 0);
    pix(ed, x, y, 1);
    y = 26 + (int)h;
    pix(ed, x, y, 1);
    for (y++; y <= 42; y++) pix(ed, x, y, 0);
}

static void drwfades(WAVED *ed, uint32_t fin, uint32_t fout)
{
    if (!fin && !fout) return;
    uint32_t q = ed->vwlen / WAVE_COLS, r = ed->vwlen % WAVE_COLS, p = ed->vwst;
    unsigned acc = 0;
    for (int x = 2; x < 238; x++) {
        if (x > ed->linestx && x < ed->lineendx) {
            unsigned h = envheight(ed, p, fin, fout);
            if (h < 16) envcol(ed, x, h);
        }
        p += q;
        acc += (unsigned)r;
        if (acc >= WAVE_COLS) { acc -= WAVE_COLS; p++; }
    }
}

static void text(int x, const char *s)
{
    for (; *s; s++, x += 6) oschar(x, 1, *s);
}

static int width(const char *s)
{
    return (int)strlen(s) * 6;
}

static const char *zoomtxt(const WAVED *ed, char *buf)
{
    int lv = ed->zoomlvl > 8 ? 8 : ed->zoomlvl;
    snprintf(buf, 12, "+/-x%u", 1u << lv);
    return buf;
}

static const char *menuval(WAVED *ed, const REVTAB *t, char *buf)
{
    if (hsel == HSEL_REVERSE) return cursnd(ed) >= 0 && wavrevfind(ed, t) >= 0 ? "ON" : "OFF";
    int s = cursnd(ed);
    uint8_t *n = s < 0 ? NULL : firstnote(s);
    if (!n) return "NO PAD";
    uint8_t v = n[NOTE_ATTACK];
    if (hsel == HSEL_FADE_OUT) {
        if (n[NOTE_DECAY_MODE]) return "OFF";
        v = n[NOTE_DECAY];
    }
    snprintf(buf, 12, "%uMS", envelopems[v]);
    return buf;
}

static void drwmenu(WAVED *ed, const REVTAB *t)
{
    static const char *const LABEL[3] = {"FADE IN", "FADE OUT", "REVERSE"};
    static const int LX[3] = {0, 48, 102};
    char zb[12], vb[12];
    memset(ed->lcd, 0, 270);
    for (int i = 0; i < 3; i++) text(LX[i], LABEL[i]);
    const char *z = zoomtxt(ed, zb);
    int zx = 240 - width(z);
    text(zx, z);
    if (ed->field != 0) return;
    int x0, w;
    if (hsel == HSEL_ZOOM) {
        x0 = zx;
        w = width(z);
    } else {
        const char *v = menuval(ed, t, vb);
        text(zx - 6 - width(v), v);
        x0 = LX[hsel];
        w = width(LABEL[hsel]);
    }
    for (int x = x0 - 1 < 0 ? 0 : x0 - 1; x < x0 + w; x++)
        for (int y = 0; y < 9; y++) pixxor(ed, x, y);
}

static void drwhelpmore(WAVED *ed)
{
    for (int x = 186; x < 240; x++)
        for (int y = 0; y < 9; y++) pix(ed, x, y, 0);
    text(186, ed->logoflag ? "HELP~MORE" : "HELP:MORE");
}

void wavovl(WAVED *ed, const REVTAB *t)
{
    if (ed->sndpresent && ed->waveformpend && !ed->logoflag && !ostransport && !(ostransportflags & 0x3F))
        return;
    uint32_t fin, fout;
    int has = wavfades(ed, &fin, &fout);
    if (!ed->waveformpend && !ed->busy && has) drwfades(ed, fin, fout);
    if (ed->menuopen) drwmenu(ed, t);
    else drwhelpmore(ed);
}

void wavprvfades(int edact, uint8_t sound, uint8_t *voice)
{
    if (!edact) return;
    uint8_t *n = firstnote(sound);
    if (!n) return;
    voice[NOTE_ATTACK] = n[NOTE_ATTACK];
    if (n[NOTE_DECAY_MODE] == 0) voice[NOTE_DECAY] = n[NOTE_DECAY];
}
