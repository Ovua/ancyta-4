#include "eq.h"
#include <math.h>

#define FB 6

static const double QV[EQ_Q_STEPS] = {0.3, 0.4, 0.5, 0.6, 0.7, 0.8, 1.0, 1.2, 1.4, 1.7, 2.0, 2.5, 3.0, 4.0, 5.0, 7.0, 10.0};

static int32_t GTAN[EQ_FREQ_STEPS], QK[EQ_Q_STEPS];
static int32_t SQ[25], ISQ[25], IA[25], BM[25], A1T[25], A2T[25], IA1[25], IA2[25], AA[25], OT[19];
static int KH, ready;

static double Av(int g) { return pow(10.0, g / 40.0); }

static void tables(void)
{
    if (ready) return;
    KH = -1;
    for (int k = 0; k < EQ_FREQ_STEPS; k++) {
        double f = 30.0 * pow(2.0, k / 12.0), t = tan(M_PI * f / 44100.0);
        GTAN[k] = (int32_t)rint(t < 0.5 ? t * 65536 : t * 16384);
        if (KH < 0 && t >= 0.5) KH = k;
    }
    for (int q = 0; q < EQ_Q_STEPS; q++) QK[q] = (int32_t)rint(4096 / QV[q]);
    for (int i = 0; i < 25; i++) {
        double A = Av(i - 12);
        SQ[i] = (int32_t)rint(16384 * sqrt(A));
        ISQ[i] = (int32_t)rint(16384 / sqrt(A));
        IA[i] = (int32_t)rint(8192 / A);
        BM[i] = (int32_t)rint(4096 * fabs(A - 1 / A));
        A1T[i] = (int32_t)rint(4096 * fabs(A - 1));
        A2T[i] = (int32_t)rint(4096 * fabs(A * A - 1));
        IA1[i] = (int32_t)rint(4096 * fabs(1 / A - 1));
        IA2[i] = (int32_t)rint(4096 * fabs(1 / (A * A) - 1));
        AA[i] = (int32_t)rint(4096 * A * A);
    }
    for (int g = -12; g <= 6; g++) OT[g + 12] = (int32_t)rint(pow(10.0, g / 20.0) * 4096);
    ready = 1;
}

static inline int64_t m16(int64_t a, int64_t b) { return (a * b + 0x8000) >> 16; }

typedef struct { int64_t g, a1, c1, c2, aa; int gs, neg, typ; int64_t ic1, ic2; } band_t;

static int active(const eq_band_t *b)
{
    return b->on && !((b->type == EQ_LO_SHELF || b->type == EQ_BELL || b->type == EQ_HI_SHELF) && b->gain_db == 0);
}

static void coefs(const eq_band_t *b, band_t *c)
{
    int gi = b->gain_db + 12, typ = b->type, g = b->gain_db, qi = b->q_index, k = b->freq_index;
    int64_t G16 = k < KH ? GTAN[k] : (int64_t)GTAN[k] << 2;
    if (typ == EQ_LO_SHELF) G16 = (G16 * ISQ[gi]) >> 14;
    if (typ == EQ_HI_SHELF) G16 = (G16 * SQ[gi]) >> 14;
    int64_t K12 = QK[qi];
    if (typ == EQ_BELL) K12 = (K12 * IA[gi]) >> 13;
    int64_t P = G16 + (K12 << 4), E = m16(G16, P), D = 65536 + E;
    int64_t a1 = ((((int64_t)1 << 32) / D) + 1) >> 1;
    c->a1 = a1 < 32767 ? a1 : 32767;
    if (G16 < 32768) { c->g = G16; c->gs = 0; } else { c->g = G16 >> 3; c->gs = 3; }
    c->c1 = c->c2 = c->aa = 0; c->neg = 0; c->typ = typ;
    switch (typ) {
    case EQ_BELL: c->c1 = ((int64_t)BM[gi] * QK[qi]) >> 12; c->neg = g < 0; break;
    case EQ_NOTCH: c->c1 = QK[qi]; c->neg = 1; break;
    case EQ_LO_CUT: c->c1 = QK[qi]; c->c2 = 4096; c->neg = 1; break;
    case EQ_LO_SHELF: c->c1 = ((int64_t)QK[qi] * A1T[gi]) >> 12; c->c2 = A2T[gi]; c->neg = g < 0; break;
    case EQ_HI_SHELF: c->c1 = ((int64_t)QK[qi] * IA1[gi]) >> 12; c->c2 = IA2[gi]; c->neg = g > 0; c->aa = AA[gi]; break;
    default: break;
    }
    c->ic1 = c->ic2 = 0;
}

void eq_process(const int16_t *x, size_t n, const eq_band_t bands[4], int out, int16_t *y)
{
    tables();
    band_t C[4];
    int nb = 0;
    for (int i = 0; i < 4; i++) if (active(&bands[i])) coefs(&bands[i], &C[nb++]);
    for (size_t s = 0; s < n; s++) {
        int64_t v0 = (int64_t)x[s] << FB;
        for (int i = 0; i < nb; i++) {
            band_t *c = &C[i];
            if (v0 < -(1 << 25)) v0 = -(1 << 25);
            if (v0 > (1 << 25) - 1) v0 = (1 << 25) - 1;
            int64_t v3 = v0 - c->ic2;
            int64_t p = m16(v3, c->g) << c->gs;
            int64_t t = c->ic1 + p;
            int64_t v1 = m16(t, c->a1) << 1;
            c->ic1 = 2 * v1 - c->ic1;
            int64_t v2 = c->ic2 + (m16(v1, c->g) << c->gs);
            c->ic2 = 2 * v2 - c->ic2;
            if (c->typ == EQ_HI_CUT) v0 = v2;
            else {
                int64_t w = m16(v1, c->c1);
                if (c->c2) w += m16(v2, c->c2);
                w <<= 4;
                v0 = c->neg ? v0 - w : v0 + w;
                if (c->aa) v0 = m16(v0, c->aa) << 4;
            }
        }
        if (out) v0 = m16(v0, OT[out + 12]) << 4;
        int64_t r = v0 >> FB;
        y[s] = (int16_t)(r > 32767 ? 32767 : r < -32768 ? -32768 : r);
    }
}
