#include <math.h>
#include <stdlib.h>
#include <string.h>
#include "time_stretch.h"

#define WINLEN      1024
#define XF          32
#define AFTER_HIT   377
#define BEFORE_HIT  64
#define MAXON       255
#define MAXCUT      512
#define BLK         256
#define MINGAP      4096
#define NOBEST      ((int64_t)1 << 62)

typedef struct {
    int range;      /* search +/- around the nominal position */
    int cstep;      /* coarse step */
    int cpts;       /* points compared, coarse */
    int fpts;       /* points compared, fine */
    int fine;       /* fine search +/- */
    int overlap;
} TSQ;

static const TSQ qset[3] = {
    { 256, 16, 16, 32, 8, 256 },
    { 512, 16, 32, 128, 8, 1024 },
    { 512, 8, 32, 256, 4, 1024 },
};

typedef struct {
    int16_t *out;
    size_t len;
} SINK;

typedef struct {
    const int16_t *x;
    long length;
    int frm, to;
    const uint32_t *ons;
    size_t non;
} SRC;

static int16_t win[WINLEN];

static void wininit(void)
{
    static int done;
    int i, v;

    if (done)
        return;
    for (i = 0; i < WINLEN; i++) {
        v = 32768.0 * (1.0 - cos(M_PI * (i + 0.5) / WINLEN)) / 2.0;
        win[i] = v > 32767 ? 32767 : v;
    }
    done = 1;
}

static int16_t xfade(int from, int to, int w)
{
    return from + ((((to >> 1) - (from >> 1)) * w) >> 14);
}

static long lmax(long a, long b) { return a > b ? a : b; }
static long lmin(long a, long b) { return a < b ? a : b; }

static int64_t sad(const int16_t *x, long p, long r, int n, int step, int64_t best)
{
    int64_t s = 0;
    long i;
    int j;

    for (j = 0; j < n; j++) {
        i = (long)j * step;
        s += abs(x[p + i] - x[r + i]);
        if ((j & 7) == 7 && s > best)
            return -1;
    }
    return s > best ? -1 : s;
}

size_t tsattacks(const int16_t *x, size_t n, uint32_t *pos, size_t max)
{
    size_t nb = n / BLK, cnt = 0, lim = max < MAXON ? max : MAXON, b, k;
    int32_t *en, top = 0, ring[4] = { 0, 0, 0, 0 }, s, thr;
    int prev, v, i;

    if (nb == 0)
        return 0;

    en = malloc(nb * sizeof *en);
    for (b = 0; b < nb; b++) {
        prev = x[b * BLK] >> 1;
        s = 0;
        for (k = b * BLK + 2; k < (b + 1) * BLK; k += 2) {
            v = x[k] >> 1;
            s += abs(v - prev) >> 6;
            prev = v;
        }
        en[b] = s;
        if (s > top)
            top = s;
    }

    for (b = 0; b < nb; b++) {
        if (b > 0) {
            thr = top >> 6;
            for (i = 0; i < 4; i++)
                if (ring[i] > thr)
                    thr = ring[i];
            if ((int64_t)en[b] > 4 * (int64_t)thr && cnt < lim
                && (cnt == 0 || b * BLK - pos[cnt - 1] >= MINGAP))
                pos[cnt++] = b * BLK;
        }
        memmove(ring, ring + 1, 3 * sizeof ring[0]);
        ring[3] = en[b];
    }

    free(en);
    return cnt;
}

static int32_t blkdiff(const int16_t *x, size_t b, int *prev)
{
    int32_t s = 0;
    size_t k;
    int d;

    for (k = b * BLK; k < (b + 1) * BLK; k += 2) {
        d = abs(x[k] - *prev);
        s += d < 32767 ? d : 32767;
        *prev = x[k];
    }
    return s;
}

static size_t drumcuts(const int16_t *x, size_t n, uint32_t *res, int minlen)
{
    size_t nb = n / BLK, cnt = 0, b;
    int32_t top = 0, ring[4] = { 0, 0, 0, 0 }, s, m;
    long last = 0, t;
    int prev, i;

    for (b = 0; b < nb; b += 4) {
        prev = x[b * BLK];
        s = blkdiff(x, b, &prev);
        if (s > top)
            top = s;
    }

    res[cnt++] = 0;
    prev = n ? x[0] : 0;
    for (b = 0; b < nb; b++) {
        s = blkdiff(x, b, &prev);
        if (b > 0) {
            t = (long)(b - 1) * BLK;
            m = ring[0];
            for (i = 1; i < 4; i++)
                if (ring[i] > m)
                    m = ring[i];
            if ((int64_t)s > 8 * (int64_t)m + top / 64 && t - last >= minlen && cnt < MAXCUT) {
                res[cnt++] = t;
                last = t;
            }
        }
        memmove(ring, ring + 1, 3 * sizeof ring[0]);
        ring[3] = s;
    }
    return cnt;
}

static long search(const SRC *s, const TSQ *q, long lo, long hi, long nom, long ref, int len)
{
    int64_t best = -1, d;
    long bp = nom, c, first;
    int st, npts;

    st = len / q->cpts;
    if (st < 1)
        st = 1;
    npts = q->cpts < len ? q->cpts : len;
    for (c = lo; c <= hi; c += q->cstep) {
        d = sad(s->x, c, ref, npts, st, best >= 0 ? best : NOBEST);
        if (d >= 0 && (best < 0 || d < best)) {
            best = d;
            bp = c;
        }
    }

    st = len / q->fpts;
    if (st < 1)
        st = 1;
    npts = q->fpts < len ? q->fpts : len;
    best = -1;
    first = bp;
    for (c = lmax(lo, first - q->fine); c <= lmin(hi, first + q->fine); c++) {
        d = sad(s->x, c, ref, npts, st, best >= 0 ? best : NOBEST);
        if (d >= 0 && (best < 0 || d < best)) {
            best = d;
            bp = c;
        }
    }
    return bp;
}

/* stretch the piece a..b into n output samples, frame length l */
static int segment(const SRC *s, long a, long b, long n, int l, const TSQ *q,
                   SINK *snk, int16_t *tail, int tl, long guard)
{
    const int16_t *x = s->x;
    int hs = l / 2;
    int range = q->range < hs / 2 ? q->range : hs / 2;
    int lo_len = q->overlap < hs ? q->overlap : hs;
    int ws = WINLEN / lo_len;
    long o = 0, prev = -1, laston = -1, p, nom, t, lo, hi, m, i, e;
    size_t ki = 0;
    int16_t *fr = malloc(sizeof(int16_t) * (hs + lo_len + XF + 8));
    int16_t *pend = malloc(sizeof(int16_t) * (lo_len + 8));

    for (;;) {
        nom = lmin(a + o * s->to / s->frm, b - 1);
        p = -1;

        if (prev >= 0 && s->non) {
            while (ki < s->non && (long)s->ons[ki] * s->frm / s->to < o)
                ki++;
            if (ki < s->non) {
                t = (long)s->ons[ki] * s->frm / s->to;
                if (o + hs / 2 <= t && t < o + hs + hs / 2) {
                    p = lmax(0, lmin(s->ons[ki] - (t - o), s->length - l));
                    laston = s->ons[ki];
                    ki++;
                }
            }
        }

        if (p < 0 && prev < 0) {
            p = nom;
        } else if (p < 0) {
            lo = lmax(lmax(a - (a > XF ? XF : 0), nom - range), guard);
            hi = lmin(s->length - l, nom + range);
            if (laston >= 0)
                lo = lmax(lo, laston + AFTER_HIT);
            if (ki < s->non && (long)s->ons[ki] - l + BEFORE_HIT >= lo)
                hi = lmin(hi, (long)s->ons[ki] - l + BEFORE_HIT);

            if (hi < lo || prev + hs + lo_len > s->length)
                p = lmax(lmin(nom, s->length - l), 0);
            else
                p = search(s, q, lo, hi, nom, prev + hs, lo_len);
        }

        if (n - o <= hs)
            break;

        for (i = 0; i < hs + lo_len; i++)
            fr[i] = p + i < s->length ? x[p + i] : 0;
        if (prev < 0) {
            for (i = 0; i < tl; i++)
                fr[i] = xfade(tail[i], fr[i], win[i * WINLEN / tl]);
            memcpy(snk->out + snk->len, fr, sizeof(int16_t) * hs);
        } else {
            for (i = 0; i < lo_len; i++)
                snk->out[snk->len + i] = xfade(pend[i], fr[i], win[i * ws]);
            memcpy(snk->out + snk->len + lo_len, fr + lo_len, sizeof(int16_t) * (hs - lo_len));
        }
        snk->len += hs;
        memcpy(pend, fr + hs, sizeof(int16_t) * lo_len);
        prev = p;
        o += hs;
    }

    m = n - o + XF;
    for (i = 0; i < m; i++)
        fr[i] = p + i < s->length ? x[p + i] : 0;
    if (prev < 0) {
        e = tl < m ? tl : m;
        for (i = 0; i < e; i++)
            fr[i] = xfade(tail[i], fr[i], win[i * WINLEN / tl]);
    } else {
        e = lo_len < m ? lo_len : m;
        for (i = 0; i < e && i < n - o; i++)
            fr[i] = xfade(pend[i], fr[i], win[i * ws]);
    }
    memcpy(snk->out + snk->len, fr, sizeof(int16_t) * (n - o));
    snk->len += n - o;
    memcpy(tail, fr + (n - o), sizeof(int16_t) * XF);

    free(fr);
    free(pend);
    return XF;
}

size_t tsoutlen(size_t n, int frombpm, int tobpm)
{
    return ((uint64_t)n * frombpm + tobpm / 2) / tobpm;
}

size_t tsstr(const int16_t *x, size_t n, int frombpm, int tobpm,
             enum tsmode mode, enum tsquality q, int16_t *out)
{
    size_t nout = tsoutlen(n, frombpm, tobpm), nc, i, m;
    uint32_t *cuts = malloc(sizeof(uint32_t) * (MAXCUT + 2));
    uint32_t ons[MAXON];
    int16_t tail[XF];
    long a, b, from, upto, guard;
    int l, tl = 0;
    SINK snk;
    SRC s;

    wininit();

    if (mode == TS_DRUMS) {
        nc = drumcuts(x, n, cuts, MINGAP);
    } else {
        cuts[0] = 0;
        nc = 1;
    }
    cuts[nc++] = n;

    s.x = x;
    s.length = n;
    s.frm = frombpm;
    s.to = tobpm;
    s.ons = ons;
    s.non = 0;
    if (q == TS_HIGH && mode == TS_MUSIC)
        s.non = tsattacks(x, n, ons, MAXON);

    snk.out = malloc(sizeof(int16_t) * (nout + 8192));
    snk.len = 0;

     // crazy loop. That algo works good. 
    for (i = 0; i + 1 < nc; i++) {
        a = cuts[i];
        b = cuts[i + 1];
        from = a * frombpm / tobpm;
        upto = i < nc - 2 ? b * frombpm / tobpm : (long)nout;

        l = 2048;
        while (l > BLK && l > b - a)
            l /= 2;
        guard = (mode == TS_DRUMS && i > 0) ? a + 512 : 0;

        tl = segment(&s, a, b, upto - from, l, &qset[q], &snk, tail, tl, guard);
    }

    m = snk.len < nout ? snk.len : nout;
    memcpy(out, snk.out, sizeof(int16_t) * m);
    free(snk.out);
    free(cuts);
    return m;
}
