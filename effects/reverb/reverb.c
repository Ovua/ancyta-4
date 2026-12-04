#include "reverb.h"
#include <stdlib.h>
#include <string.h>

static const int CB[4] = {1116, 1188, 1277, 1356};
static const int APL[2] = {556, 441};
static const int APR[2] = {579, 464};

static inline int32_t sat(int32_t v) { return v > 32767 ? 32767 : v < -32768 ? -32768 : v; }

void reverb_process(const int16_t *xl, const int16_t *xr, size_t n,
                    const reverb_params_t *p, size_t n_out, int16_t *out_l, int16_t *out_r)
{
    int cl[4];
    for (int j = 0; j < 4; j++) cl[j] = (CB[j] * (50 + p->size / 2) / 100) / 4;
    int32_t fb = 22938 + p->decay * 92, dmp = p->damp * 131, wet = p->mix * 327, dry = (100 - p->mix) * 327;
    int pre = p->predelay_ms * 11;
    int32_t *cb[4], ci[4] = {0}, filt[4] = {0};
    for (int j = 0; j < 4; j++) cb[j] = calloc(cl[j], sizeof(int32_t));
    int apn[2][2] = {{APL[0] / 4, APL[1] / 4}, {APR[0] / 4, APR[1] / 4}};
    int32_t *ap[2][2];
    int ai[2][2] = {{0}};
    for (int c = 0; c < 2; c++) for (int j = 0; j < 2; j++) ap[c][j] = calloc(apn[c][j], sizeof(int32_t));
    int32_t *pd = calloc(pre > 0 ? pre : 1, sizeof(int32_t));
    int pi = 0;
    int32_t wp[2] = {0, 0};
    size_t blocks = (n_out + 3) / 4;
    int16_t *tl = malloc(sizeof(int16_t) * blocks * 4), *tr = malloc(sizeof(int16_t) * blocks * 4);
    // better for loop... Ivan check pls
    for (size_t k = 0; k < blocks; k++) {
        int32_t xs[4];
        for (int j = 0; j < 4; j++) {
            size_t i = 4 * k + j;
            if (i >= n) xs[j] = 0;
            else if (!xr) xs[j] = xl[i];
            else xs[j] = (xl[i] >> 1) + (xr[i] >> 1);
        }
        int32_t d = (xs[0] >> 2) + (xs[1] >> 2) + (xs[2] >> 2) + (xs[3] >> 2);
        if (pre) { int32_t t = pd[pi]; pd[pi] = d; d = t; pi = (pi + 1) % pre; }
        int32_t in = d >> 4, acc = 0;
        for (int j = 0; j < 4; j++) {
            int32_t o = cb[j][ci[j]];
            acc = sat(acc + o);
            filt[j] = o + ((((filt[j] >> 1) - (o >> 1)) * dmp) >> 14);
            cb[j][ci[j]] = sat(((filt[j] * fb) >> 15) + in);
            ci[j] = (ci[j] + 1) % cl[j];
        }
        for (int c = 0; c < 2; c++) {
            int32_t v = acc;
            for (int j = 0; j < 2; j++) {
                int32_t b = ap[c][j][ai[c][j]];
                ap[c][j][ai[c][j]] = sat((b >> 1) + v);
                v = sat(b - v);
                ai[c][j] = (ai[c][j] + 1) % apn[c][j];
            }
            int32_t w = sat(2 * v), e = wp[c], q = ((w >> 1) - (e >> 1)) >> 1;
            int32_t a1 = sat(e + q), a2 = sat(a1 + q), a3 = sat(a2 + q);
            int32_t ws[4] = {a1, a2, a3, w};
            int16_t *dst = c ? tr : tl;
            for (int j = 0; j < 4; j++) dst[4 * k + j] = (int16_t)(((int64_t)xs[j] * dry + (int64_t)ws[j] * wet) >> 15);
            wp[c] = w;
        }
    }
    memcpy(out_l, tl, sizeof(int16_t) * n_out);
    memcpy(out_r, tr, sizeof(int16_t) * n_out);
    free(tl); free(tr); free(pd);
    for (int j = 0; j < 4; j++) free(cb[j]);
    for (int c = 0; c < 2; c++) for (int j = 0; j < 2; j++) free(ap[c][j]);
}
