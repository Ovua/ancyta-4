#include "time_stretch.h"
#include <math.h>
#include <stdlib.h>
#include <string.h>

#define HS_MAX 1024
#define XF 32
#define TA 377
#define TP 64
#define MAXON 255
#define MAXCUT 512

typedef struct { int D, cs, cp, fp, f, Lo; } TSQ;
static const TSQ QP[3] = {
    {256, 16, 16, 32, 8, 256},
    {512, 16, 32, 128, 8, 1024},
    {512, 8, 32, 256, 4, 1024},
};

static int16_t WIN[HS_MAX];
static int winready;

static void wininit(void)
{
    if (winready) return;
    for (int i = 0; i < HS_MAX; i++) {
        int v = (int)(32768.0 * (1.0 - cos(M_PI * (i + 0.5) / HS_MAX)) / 2.0);
        WIN[i] = (int16_t)(v > 32767 ? 32767 : v);
    }
    winready = 1;
}

static inline int16_t xfv(int p, int f, int w)
{
    int v = p + ((((f >> 1) - (p >> 1)) * w) >> 14);
    return (int16_t)(v & 0xFFFF);
}

static inline long imax(long a, long b) { return a > b ? a : b; }
static inline long imin(long a, long b) { return a < b ? a : b; }

static int64_t sad(const int16_t *x, long p, long r, int n, int step, int64_t best)
{
    int64_t s = 0;
    for (int k = 0; k < n; k += 8) {
        int e = k + 8 < n ? k + 8 : n;
        for (int j = k; j < e; j++) {
            long i = (long)j * step;
            s += abs((int)x[p + i] - (int)x[r + i]);
        }
        if (s > best) return -1;
    }
    return s;
}

size_t tsattacks(const int16_t *x, size_t n, uint32_t *pos, size_t max)
{
    size_t nb = n / 256, cnt = 0;
    if (!nb) return 0;
    int32_t *E = malloc(nb * sizeof *E);
    int32_t mx = 0;
    for (size_t b = 0; b < nb; b++) {
        int prev = x[b * 256] >> 1;
        int32_t s = 0;
        for (size_t k = b * 256 + 2; k < (b + 1) * 256; k += 2) {
            int v = x[k] >> 1;
            s += abs(v - prev) >> 6;
            prev = v;
        }
        E[b] = s;
        if (s > mx) mx = s;
    }
    int32_t ring[4] = {0, 0, 0, 0};
    size_t lim = max < MAXON ? max : MAXON;
    for (size_t b = 0; b < nb; b++) {
        int32_t e = E[b];
        if (b > 0) {
            int32_t thr = ring[0];
            for (int i = 1; i < 4; i++) if (ring[i] > thr) thr = ring[i];
            if ((mx >> 6) > thr) thr = mx >> 6;
            if ((int64_t)e > 4 * (int64_t)thr && (cnt == 0 || b * 256 - pos[cnt - 1] >= 4096) && cnt < lim)
                pos[cnt++] = (uint32_t)(b * 256);
        }
        ring[0] = ring[1]; ring[1] = ring[2]; ring[2] = ring[3]; ring[3] = e;
    }
    free(E);
    return cnt;
}

static size_t cutsdrums(const int16_t *x, size_t n, uint32_t *res, int minlen)
{
    size_t nb = n / 256, cnt = 0;
    int32_t mx = 0;
    for (size_t b = 0; b < nb; b += 4) {
        int32_t s = 0;
        int prev = x[b * 256];
        for (size_t k = b * 256; k < (b + 1) * 256; k += 2) {
            int v = x[k], d = abs(v - prev);
            s += d < 32767 ? d : 32767;
            prev = v;
        }
        if (s > mx) mx = s;
    }
    res[cnt++] = 0;
    long last = 0;
    int32_t ring[4] = {0, 0, 0, 0};
    int prev = n ? x[0] : 0;
    for (size_t b = 0; b < nb; b++) {
        int32_t s = 0;
        for (size_t k = b * 256; k < (b + 1) * 256; k += 2) {
            int v = x[k], d = abs(v - prev);
            s += d < 32767 ? d : 32767;
            prev = v;
        }
        if (b > 0) {
            long t = (long)(b - 1) * 256;
            int32_t m = ring[0];
            for (int i = 1; i < 4; i++) if (ring[i] > m) m = ring[i];
            if ((int64_t)s > 8 * (int64_t)m + mx / 64 && t - last >= minlen && cnt < MAXCUT) {
                res[cnt++] = (uint32_t)t;
                last = t;
            }
        }
        ring[0] = ring[1]; ring[1] = ring[2]; ring[2] = ring[3]; ring[3] = s;
    }
    return cnt;
}

typedef struct {
    int16_t *out;
    size_t len;
} SINK;

static int seg(const int16_t *x, long length, long a, long b, long n, int L, int q,
               SINK *snk, int16_t *tail, int tl, long guard, int frm, int to,
               const uint32_t *ons, size_t non)
{
    int Hs = L / 2;
    const TSQ *P = &QP[q];
    int D = P->D < Hs / 2 ? P->D : Hs / 2;
    int Lo = P->Lo < Hs ? P->Lo : Hs;
    int Lc = Lo, ws = HS_MAX / Lo;
    long o = 0, prev = -1, laston = -1;
    size_t ki = 0;
    int16_t *fr = malloc(sizeof(int16_t) * (Hs + Lo + XF + 8));
    int16_t *pend = malloc(sizeof(int16_t) * (Lo + 8));
    for (;;) {
        long r = n - o;
        long nom = imin(a + (o * to) / frm, b - 1);
        long p = -1;
        if (prev >= 0 && non) {
            while (ki < non && ((long)ons[ki] * frm) / to < o) ki++;
            if (ki < non) {
                long T = ((long)ons[ki] * frm) / to;
                if (o + Hs / 2 <= T && T < o + Hs + Hs / 2) {
                    p = imax(0, imin((long)ons[ki] - (T - o), length - L));
                    laston = ons[ki];
                    ki++;
                }
            }
        }
        if (p >= 0) {
        } else if (prev < 0) {
            p = nom;
        } else {
            long ref = prev + Hs;
            long lo = imax(imax(a - (a > XF ? XF : 0), nom - D), guard);
            long hi = imin(length - L, nom + D);
            if (laston >= 0) lo = imax(lo, laston + TA);
            if (ki < non && (long)ons[ki] - L + TP >= lo) hi = imin(hi, (long)ons[ki] - L + TP);
            if (hi < lo || ref + Lc > length) {
                p = imax(imin(nom, length - L), 0);
            } else {
                int64_t best = -1;
                long bp = nom;
                int st = Lc / P->cp; if (st < 1) st = 1;
                int npt = P->cp < Lc ? P->cp : Lc;
                for (long c = lo; c <= hi; c += P->cs) {
                    int64_t s = sad(x, c, ref, npt, st, best >= 0 ? best : ((int64_t)1 << 62));
                    if (s >= 0 && (best < 0 || s < best)) { best = s; bp = c; }
                }
                st = Lc / P->fp; if (st < 1) st = 1;
                npt = P->fp < Lc ? P->fp : Lc;
                best = -1;
                long b0 = bp;
                for (long c = imax(lo, b0 - P->f); c <= imin(hi, b0 + P->f); c++) {
                    int64_t s = sad(x, c, ref, npt, st, best >= 0 ? best : ((int64_t)1 << 62));
                    if (s >= 0 && (best < 0 || s < best)) { best = s; bp = c; }
                }
                p = bp;
            }
        }
        if (r <= Hs) {
            long m = r + XF;
            for (long i = 0; i < m; i++) fr[i] = p + i < length ? x[p + i] : 0;
            if (prev < 0) {
                long e = tl < m ? tl : m;
                for (long i = 0; i < e; i++) fr[i] = xfv(tail[i], fr[i], WIN[(i * HS_MAX) / tl]);
            } else {
                long e = Lo < m ? Lo : m;
                for (long i = 0; i < e; i++) if (i < r) fr[i] = xfv(pend[i], fr[i], WIN[i * ws]);
            }
            memcpy(snk->out + snk->len, fr, sizeof(int16_t) * r);
            snk->len += r;
            memcpy(tail, fr + r, sizeof(int16_t) * XF);
            free(fr); free(pend);
            return XF;
        }
        for (long i = 0; i < Hs + Lo; i++) fr[i] = p + i < length ? x[p + i] : 0;
        if (prev < 0) {
            for (int i = 0; i < tl; i++) fr[i] = xfv(tail[i], fr[i], WIN[(i * HS_MAX) / tl]);
            memcpy(snk->out + snk->len, fr, sizeof(int16_t) * Hs);
        } else {
            for (int i = 0; i < Lo; i++) snk->out[snk->len + i] = xfv(pend[i], fr[i], WIN[i * ws]);
            memcpy(snk->out + snk->len + Lo, fr + Lo, sizeof(int16_t) * (Hs - Lo));
        }
        snk->len += Hs;
        memcpy(pend, fr + Hs, sizeof(int16_t) * Lo);
        prev = p;
        o += Hs;
    }
}

size_t tsoutlen(size_t n, int frombpm, int tobpm)
{
    return ((uint64_t)n * frombpm + tobpm / 2) / tobpm;
}

size_t tsstr(const int16_t *x, size_t n, int frombpm, int tobpm,
                  enum tsmode mode, enum tsquality q, int16_t *out)
{
    wininit();
    int frm = frombpm, to = tobpm;
    size_t nout = tsoutlen(n, frm, to);
    uint32_t *cuts = malloc(sizeof(uint32_t) * (MAXCUT + 2));
    size_t nc;
    if (mode == TS_DRUMS) nc = cutsdrums(x, n, cuts, 4096);
    else { cuts[0] = 0; nc = 1; }
    cuts[nc++] = (uint32_t)n;
    uint32_t ons[MAXON];
    size_t non = 0;
    if (q == TS_HIGH && mode == TS_MUSIC) non = tsattacks(x, n, ons, MAXON);
    SINK sk;
    sk.out = malloc(sizeof(int16_t) * (nout + 8192));
    sk.len = 0;
    int16_t tail[XF];
    int tl = 0;
     // crazy loop. That algo works good. 
    for (size_t i = 0; i + 1 < nc; i++) {
        long a = cuts[i], b = cuts[i + 1];
        long A = ((long)a * frm) / to;
        long B = i < nc - 2 ? ((long)b * frm) / to : (long)nout;
        int Ls = 2048;
        while (Ls > 256 && Ls > b - a) Ls /= 2;
        long guard = (mode == TS_DRUMS && i > 0) ? a + 512 : 0;
        tl = seg(x, (long)n, a, b, B - A, Ls, q, &sk, tail, tl, guard, frm, to, ons, non);
    }
    size_t m = sk.len < nout ? sk.len : nout;
    memcpy(out, sk.out, sizeof(int16_t) * m);
    free(sk.out);
    free(cuts);
    return m;
}
