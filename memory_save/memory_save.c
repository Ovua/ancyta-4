#include <math.h>
#include <stdlib.h>
#include "memory_save.h"

#define KBETA   7.5
#define KCUT    0.85
#define UNITY   32768

typedef struct {
    int up, down, tune, taps;
} GRADE;

static const GRADE grades[3] = {
    {3, 4, 50, 20},
    {2, 3, 70, 24},
    {1, 2, 120, 32}
};

static double bessel0(double x)
{
    double s = 1, t = 1, q;
    int k;

    for (k = 1; k < 30; k++) {
        q = x / 2 / k;
        t *= q * q;
        s += t;
    }
    return s;
}

static double kaiser(int n, int len, double beta)
{
    double r = 2.0 * n / (len - 1) - 1;
    double a = 1 - r * r;

    return bessel0(beta * sqrt(a > 0 ? a : 0)) / bessel0(beta);
}

/* windowed sinc, split into polyphase rows that each sum to unity gain */
static int32_t *phases(int up, int down, int taps)
{
    int len = up * taps, j, p, k;
    double fc = KCUT / (2 * down), t, s;
    double *h = malloc(sizeof(double) * len);
    int32_t *pt = malloc(sizeof(int32_t) * len), *row, sum;

    for (j = 0; j < len; j++) {
        t = j - (len - 1) / 2.0;
        s = t == 0 ? 2 * fc : sin(2 * M_PI * fc * t) / (M_PI * t);
        h[j] = s * kaiser(j, len, KBETA) * up;
    }

    for (p = 0; p < up; p++) {
        row = pt + p * taps;
        sum = 0;
        for (k = 0; k < taps; k++) {
            row[k] = rint(h[p + k * up] * UNITY);
            sum += row[k];
        }
        row[taps / 2] += UNITY - sum;
    }
    free(h);
    return pt;
}

int msvtunecompensation(enum msvgrade g)
{
    return grades[g].tune;
}

size_t msvoutlen(size_t n, enum msvgrade g)
{
    return n * grades[g].up / grades[g].down;
}

size_t msvrsmp(const int16_t *x, size_t n, enum msvgrade g, int16_t *y)
{
    const GRADE *gr = &grades[g];
    int32_t *pt = phases(gr->up, gr->down, gr->taps);
    size_t no = msvoutlen(n, g), k;
    long delay = (long)(gr->up * gr->taps) / 2, u, i, j;
    const int32_t *c;
    int64_t acc, v;
    int t;

    for (k = 0; k < no; k++) {
        u = (long)k * gr->down + delay;
        i = u / gr->up;
        c = pt + (u % gr->up) * gr->taps;

        acc = 0;
        for (t = 0; t < gr->taps; t++) {
            j = i - t;
            if (j >= 0 && (size_t)j < n)
                acc += (int64_t)c[t] * x[j];
        }

        v = (acc + UNITY / 2) >> 15;
        if (v > 32767)
            v = 32767;
        else if (v < -32768)
            v = -32768;
        y[k] = v;
    }
    free(pt);
    return no;
}
