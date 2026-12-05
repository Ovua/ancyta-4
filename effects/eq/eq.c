#include <math.h>
#include "eq.h"

#define FRAC        6
#define LIMIT       (1 << 25)
#define NGAIN       25
#define RATE        44100.0
#define LOWEST_HZ   30.0

static const double qval[EQ_Q_STEPS] = {
    0.3, 0.4, 0.5, 0.6, 0.7, 0.8, 1.0, 1.2, 1.4, 1.7, 2.0, 2.5, 3.0, 4.0, 5.0, 7.0, 10.0
};

static int32_t gtan[EQ_FREQ_STEPS], qk[EQ_Q_STEPS];
static int32_t sqa[NGAIN], isqa[NGAIN], inva[NGAIN], bellm[NGAIN];
static int32_t a1t[NGAIN], a2t[NGAIN], ia1[NGAIN], ia2[NGAIN], aa[NGAIN];
static int32_t outg[19];
static int khigh = -1;
static int ready;

typedef struct {
    int64_t g, a1, c1, c2, aa;
    int gs, neg, type;
    int64_t ic1, ic2;
} BAND;

static void tables(void)
{
    double f, t, a;
    int k, i;

    if (ready)
        return;

    for (k = 0; k < EQ_FREQ_STEPS; k++) {
        f = LOWEST_HZ * pow(2.0, k / 12.0);
        t = tan(M_PI * f / RATE);
        gtan[k] = rint(t < 0.5 ? t * 65536 : t * 16384);
        if (khigh < 0 && t >= 0.5)
            khigh = k;
    }
    for (k = 0; k < EQ_Q_STEPS; k++)
        qk[k] = rint(4096 / qval[k]);

    for (i = 0; i < NGAIN; i++) {
        a = pow(10.0, (i - 12) / 40.0);
        sqa[i] = rint(16384 * sqrt(a));
        isqa[i] = rint(16384 / sqrt(a));
        inva[i] = rint(8192 / a);
        bellm[i] = rint(4096 * fabs(a - 1 / a));
        a1t[i] = rint(4096 * fabs(a - 1));
        a2t[i] = rint(4096 * fabs(a * a - 1));
        ia1[i] = rint(4096 * fabs(1 / a - 1));
        ia2[i] = rint(4096 * fabs(1 / (a * a) - 1));
        aa[i] = rint(4096 * a * a);
    }
    for (i = -12; i <= 6; i++)
        outg[i + 12] = rint(pow(10.0, i / 20.0) * 4096);

    ready = 1;
}

static int64_t mul16(int64_t a, int64_t b)
{
    return (a * b + 0x8000) >> 16;
}

static int active(const EQBAND *b)
{
    if (!b->on)
        return 0;
    if (b->gndb == 0 && (b->type == EQ_LOSHELF || b->type == EQ_BELL || b->type == EQ_HISHELF))
        return 0;
    return 1;
}

static void setup(const EQBAND *b, BAND *c)
{
    int gi = b->gndb + 12, q = b->qidx;
    int64_t g16 = gtan[b->freqidx], k12 = qk[q], p, e, d, a1;

    if (b->freqidx >= khigh)
        g16 <<= 2;
    if (b->type == EQ_LOSHELF)
        g16 = (g16 * isqa[gi]) >> 14;
    if (b->type == EQ_HISHELF)
        g16 = (g16 * sqa[gi]) >> 14;
    if (b->type == EQ_BELL)
        k12 = (k12 * inva[gi]) >> 13;

    p = g16 + (k12 << 4);
    e = mul16(g16, p);
    d = 65536 + e;
    a1 = ((((int64_t)1 << 32) / d) + 1) >> 1;
    c->a1 = a1 < 32767 ? a1 : 32767;

    if (g16 < 32768) {
        c->g = g16;
        c->gs = 0;
    } else {
        c->g = g16 >> 3;
        c->gs = 3;
    }

    c->type = b->type;
    c->c1 = c->c2 = c->aa = 0;
    c->neg = 0;
    c->ic1 = c->ic2 = 0;

    switch (b->type) {
    case EQ_BELL:
        c->c1 = ((int64_t)bellm[gi] * qk[q]) >> 12;
        c->neg = b->gndb < 0;
        break;
    case EQ_NOTCH:
        c->c1 = qk[q];
        c->neg = 1;
        break;
    case EQ_LOCUT:
        c->c1 = qk[q];
        c->c2 = 4096;
        c->neg = 1;
        break;
    case EQ_LOSHELF:
        c->c1 = ((int64_t)qk[q] * a1t[gi]) >> 12;
        c->c2 = a2t[gi];
        c->neg = b->gndb < 0;
        break;
    case EQ_HISHELF:
        c->c1 = ((int64_t)qk[q] * ia1[gi]) >> 12;
        c->c2 = ia2[gi];
        c->neg = b->gndb > 0;
        c->aa = aa[gi];
        break;
    default:
        break;
    }
}

/* one state variable filter per band; HICUT takes the lowpass, the rest mix the bandpass back */
static int64_t band(BAND *c, int64_t v)
{
    int64_t v1, v2, w;

    if (v < -LIMIT)
        v = -LIMIT;
    if (v > LIMIT - 1)
        v = LIMIT - 1;

    v1 = mul16(c->ic1 + (mul16(v - c->ic2, c->g) << c->gs), c->a1) << 1;
    c->ic1 = 2 * v1 - c->ic1;
    v2 = c->ic2 + (mul16(v1, c->g) << c->gs);
    c->ic2 = 2 * v2 - c->ic2;

    if (c->type == EQ_HICUT)
        return v2;

    w = mul16(v1, c->c1);
    if (c->c2)
        w += mul16(v2, c->c2);
    w <<= 4;
    v = c->neg ? v - w : v + w;
    if (c->aa)
        v = mul16(v, c->aa) << 4;
    return v;
}

void eqproc(const int16_t *x, size_t n, const EQBAND bands[4], int out, int16_t *y)
{
    BAND bd[4];
    int64_t v;
    size_t s;
    int i, nb = 0;

    tables();
    for (i = 0; i < 4; i++)
        if (active(&bands[i]))
            setup(&bands[i], &bd[nb++]);

    for (s = 0; s < n; s++) {
        v = (int64_t)x[s] << FRAC;
        for (i = 0; i < nb; i++)
            v = band(&bd[i], v);
        if (out)
            v = mul16(v, outg[out + 12]) << 4;

        v >>= FRAC;
        if (v > 32767)
            v = 32767;
        if (v < -32768)
            v = -32768;
        y[s] = v;
    }
}
