#include "fx_pages.h"
#include "../eq/eq.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define NB 4
#define Y0 31
#define YT 9
#define YB 53

extern const uint8_t EQ_FPOS[109], EQ_QG[17], EQ_QX[17], EQ_SHF[60], EQ_GROUPS[480];

static int bands[NB][5] = {{1, 1, 21, 0, 4}, {1, 2, 45, 0, 6}, {1, 2, 77, 0, 6}, {1, 4, 97, 0, 4}};
static int eqout, ebd, efld;
static const int EMIN[5] = {0, 0, -12, 0, 0}, EMAX[5] = {5, 108, 12, 16, 1};
static const int EFX[5] = {12, 66, 114, 150, 186}, EFW[5] = {50, 44, 32, 32, 20};
static const char *const TYPES[6] = {"LO CUT", "LO SHELF", "BELL", "NOTCH", "HI SHELF", "HI CUT"};
static const uint16_t F12[12] = {1920, 2034, 2155, 2283, 2419, 2563, 2715, 2877, 3048, 3229, 3421, 3624};
static uint8_t ys[120];

static int hasgn(int t) { return t == 1 || t == 2 || t == 4; }

static const char *gtxt(int g, char *b)
{
    char n[12];
    snprintf(b, 16, "%sdB", fxnum(g, 1, n));
    return b;
}

static const char *ftxt(int k, char *b)
{
    int oct = k / 12 - 6;
    unsigned v = F12[k % 12];
    v = oct >= 0 ? v << oct : (v + (1u << (-oct - 1))) >> -oct;
    if (v < 1000) snprintf(b, 16, "%uHz", v);
    else {
        unsigned t = (v + 50) / 100;
        snprintf(b, 16, "%u.%ukHz", t / 10, t % 10);
    }
    return b;
}

static const char *qtxt(int q, char *b)
{
    unsigned x = EQ_QX[q];
    if (x / 10 >= 10) snprintf(b, 16, "Q10");
    else snprintf(b, 16, "Q%u.%u", x / 10, x % 10);
    return b;
}

static int edb(int p)
{
    int sum = eqout << 4;
    for (int i = 0; i < NB; i++) {
        int *b = bands[i];
        if (!b[0]) continue;
        int d = p - EQ_FPOS[b[2]];
        const uint8_t *g = EQ_GROUPS + EQ_QG[b[4]] * 120;
        int v;
        switch (b[1]) {
        case 2: v = (g[abs(d) >> 2] * b[3]) >> 4; break;
        case 3: v = (int8_t)g[30 + (abs(d) >> 2)] * 4; break;
        case 0: v = (int8_t)g[60 + ((-d + 119) >> 2)] * 4; break;
        case 5: v = (int8_t)g[60 + ((d + 119) >> 2)] * 4; break;
        case 4: v = (EQ_SHF[(-d + 119) >> 2] * b[3]) >> 4; break;
        default: v = (EQ_SHF[(d + 119) >> 2] * b[3]) >> 4; break;
        }
        sum += v;
    }
    return sum;
}

static void pset(int x, int y)
{
    if ((unsigned)x < 240 && (unsigned)y < 64) osfb()[y * 30 + (x >> 3)] |= (uint8_t)(1 << (x & 7));
}

static void rect(int x, int y, int w, int h, int xr)
{
    uint8_t *fb = osfb();
    for (int r = 0; r < h; r++)
        for (int i = 0; i < w; i++) {
            int px = x + i, py = y + r;
            if (px >= 240 || py >= 64) continue;
            uint8_t m = (uint8_t)(1 << (px & 7));
            if (xr) fb[py * 30 + (px >> 3)] ^= m;
            else fb[py * 30 + (px >> 3)] &= (uint8_t)~m;
        }
}

static void node(int i)
{
    int p = EQ_FPOS[bands[i][2]], x = p * 2 - 4, y = ys[p] - 5;
    if (x < 0) x = 0;
    if (x > 231) x = 231;
    if (y < YT) y = YT;
    if (y > YB - 9) y = YB - 9;
    rect(x, y, 9, 10, 0);
    osdrwchar(x + 2, y + 1, (char)('1' + i));
    if (!bands[i][0]) return;
    if (i == ebd) rect(x, y, 9, 10, 1);
    else osdrwkey(x, y, 9, 10);
}

static void eqdraw(FXPG *p)
{
    char b[16], n[12];
    osdrwclear();
    static const int HL[5][2] = {{Y0, 2}, {Y0 - 10, 6}, {Y0 + 10, 6}, {Y0 - 21, 6}, {Y0 + 21, 6}};
    for (int i = 0; i < 5; i++)
        for (int x = 0; x < 240; x += HL[i][1]) pset(x, HL[i][0]);
    static const struct { int x; const char *t; } VL[3] = {{56, "100"}, {134, "1k"}, {214, "10k"}};
    for (int i = 0; i < 3; i++) {
        for (int y = YT; y <= YB; y += 3) pset(VL[i].x, y);
        fxtxt(VL[i].x + 2, 46, VL[i].t);
    }
    for (int s = 0; s < 120; s++) {
        int y = Y0 - ((edb(s) * 7) >> 6);
        if (y < YT) y = YT;
        if (y > YB) y = YB;
        ys[s] = (uint8_t)y;
        if (s)
            for (int v = y; v != ys[s - 1]; v += v < ys[s - 1] ? 1 : -1) pset(s * 2, v);
        pset(s * 2, y);
        pset(s * 2 + 1, y);
    }
    for (int i = 0; i < NB; i++)
        if (i != ebd) node(i);
    if (ebd < NB) node(ebd);
    if (p->msg) {
        fxtxt(0, 0, "EQ");
        int x = fxtxt(30, 0, p->msg);
        if (p->pct >= 0) {
            x = fxtxt(x, 0, fxnum(p->pct, 0, n));
            osdrwchar(x, 0, '%');
        }
    } else if (ebd >= NB) {
        fxtxt(0, 0, "OUTPUT GAIN");
        fxtxt(84, 0, gtxt(eqout, b));
        fxinv(83, 0, 32, 8);
    } else {
        int *d = bands[ebd];
        osdrwchar(0, 0, (char)('1' + ebd));
        fxtxt(EFX[0], 0, TYPES[d[1]]);
        fxtxt(EFX[1], 0, ftxt(d[2], b));
        fxtxt(EFX[2], 0, hasgn(d[1]) ? gtxt(d[3], b) : "--");
        fxtxt(EFX[3], 0, qtxt(d[4], b));
        fxtxt(EFX[4], 0, d[0] ? "ON" : "OFF");
        fxinv(EFX[efld] - 1, 0, EFW[efld], 8);
    }
    char k2[24];
    snprintf(k2, sizeof k2, "OUT %s", gtxt(eqout, b));
    const char *K[4] = {"PROCESS", p->tslot >= 0 ? "KEEP" : k2, "PLAY/STOP", "BACK"};
    for (int i = 0; i < 4; i++) {
        osdrwkey(i * 60, 0x37, 60, 9);
        fxtxt(i * 60 + 3, 0x38, K[i]);
    }
    if (ebd >= NB) fxinv(61, 0x38, 58, 7);
    osdrwflush();
}

void fxeqapl(const int16_t *l, const int16_t *r, uint32_t n, int16_t *ol, int16_t *orr)
{
    EQBAND eb[NB];
    for (int i = 0; i < NB; i++)
        eb[i] = (EQBAND){bands[i][0], (enum eqtype)bands[i][1], bands[i][2], bands[i][3], bands[i][4]};
    eqproc(l, n, eb, eqout, ol);
    if (r) eqproc(r, n, eb, eqout, orr);
}

void fxeqpg(FXPG *p, FXSND *s)
{
    p->kind = FX_EQ;
    p->msg = NULL;
    p->pct = -1;
    p->dirty = 1;
    if (!s->present) {
        p->msg = "NO SOUND";
        eqdraw(p);
        while (!fxgetkey(p)) {}
        return;
    }
    for (;;) {
        eqdraw(p);
        int k;
        while (!(k = fxgetkey(p))) {}
        if (k == 0x75 || osmodekey((uint8_t)k)) {
            osvoicesrelease();
            fxfreetmp(p);
            return;
        }
        p->msg = NULL;
        if ((k >= 0x80 && k <= 0xBF) || k == 0xF3) {
            osvoicesrelease();
            fxprv(p, s);
            continue;
        }
        if (k == 0x7A) {
            if (osvoicessounding()) osvoicesrelease();
            else fxprv(p, s);
            continue;
        }
        if (k == 0x78) { fxproc(p, s); continue; }
        if (k == 0x79) {
            if (fxkeep(p, s)) return;
            continue;
        }
        if (k >= '1' && k <= '5') { ebd = k - '1'; continue; }
        if (k == 0x5E) { ebd = ebd - 1 < 0 || ebd >= NB ? NB - 1 : ebd - 1; continue; }
        if (k == 0x21) { ebd = ebd + 1 >= NB ? 0 : ebd + 1; continue; }
        if (k == 0x3C || k == 0x3E) {
            if (ebd >= NB) ebd = 0;
            else if (k == 0x3C && efld > 0) efld--;
            else if (k == 0x3E && efld < 4) efld++;
            continue;
        }
        int d = (k == 0xF1 || k == 0x2B) ? 1 : (k == 0xF2 || k == 0x2D) ? -1 : 0;
        if (!d) continue;
        if (ebd >= NB) {
            int v = eqout + d;
            if (v < -12 || v > 6) continue;
            eqout = v;
        } else {
            int *b = bands[ebd];
            if (efld == 2 && !hasgn(b[1])) continue;
            int idx = efld == 4 ? 0 : efld + 1, v = b[idx] + d;
            if (v < EMIN[efld] || v > EMAX[efld]) continue;
            b[idx] = v;
        }
        p->dirty = 1;
        p->tsdg = 0;
        osvoicesrelease();
        fxfreetmp(p);
    }
}
