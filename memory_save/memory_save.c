#include "memory_save.h"
#include <math.h>
#include <stdlib.h>

static const int GR[3][4] = {{3, 4, 50, 20}, {2, 3, 70, 24}, {1, 2, 120, 32}};

static double i0(double x)
{
    double s = 1, t = 1;
    for (int k = 1; k < 30; k++) { t *= (x / 2 / k) * (x / 2 / k); s += t; }
    return s;
}

static double kaiser(int n, int N, double beta)
{
    double r = 2.0 * n / (N - 1) - 1;
    double a = 1 - r * r;
    return i0(beta * sqrt(a > 0 ? a : 0)) / i0(beta);
}

static int32_t *phases(int L, int M, int T, double beta, double cut)
{
    int N = L * T;
    double fc = cut / (2 * M);
    double *h = malloc(sizeof(double) * N);
    for (int j = 0; j < N; j++) {
        double t = j - (N - 1) / 2.0;
        double s = t == 0 ? 2 * fc : sin(2 * M_PI * fc * t) / (M_PI * t);
        h[j] = s * kaiser(j, N, beta) * L;
    }
    int32_t *P = malloc(sizeof(int32_t) * L * T);
    for (int p = 0; p < L; p++) {
        int32_t sum = 0;
        for (int k = 0; k < T; k++) { P[p * T + k] = (int32_t)rint(h[p + k * L] * 32768); sum += P[p * T + k]; }
        P[p * T + T / 2] += 32768 - sum;
    }
    free(h);
    return P;
}

int msv_tune_compensation(enum msv_grade g) { return GR[g][2]; }

size_t msv_output_length(size_t n, enum msv_grade g) { return n * GR[g][0] / GR[g][1]; }

size_t msv_resample(const int16_t *x, size_t n, enum msv_grade g, int16_t *y)
{
    int L = GR[g][0], M = GR[g][1], T = GR[g][3];
    int32_t *P = phases(L, M, T, 7.5, 0.85);
    size_t no = msv_output_length(n, g);
    long Dly = (long)(L * T) / 2;
    for (size_t k = 0; k < no; k++) {
        long u = (long)k * M + Dly, i = u / L;
        int ph = (int)(u % L);
        const int32_t *c = P + ph * T;
        int64_t acc = 0;
        for (int t = 0; t < T; t++) {
            long j = i - t;
            if (j >= 0 && (size_t)j < n) acc += (int64_t)c[t] * x[j];
        }
        int64_t v = (acc + 16384) >> 15;
        y[k] = (int16_t)(v > 32767 ? 32767 : v < -32768 ? -32768 : v);
    }
    free(P);
    return no;
}
