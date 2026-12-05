#include <stdlib.h>
#include <string.h>
#include "reverb.h"

#define NCOMB       4
#define NALLP       2
#define DECIM       4
#define PRE_PER_MS  11

static const int comblen[NCOMB] = { 1116, 1188, 1277, 1356 };
static const int allplen[2][NALLP] = { { 556, 441 }, { 579, 464 } };

typedef struct {
    int32_t *buf;
    int len, pos;
} LINE;

static int32_t sat(int32_t v)
{
    if (v > 32767)
        return 32767;
    if (v < -32768)
        return -32768;
    return v;
}

static void lineinit(LINE *l, int len)
{
    l->len = len > 0 ? len : 1;
    l->pos = 0;
    l->buf = calloc(l->len, sizeof(int32_t));
}

static int32_t linepush(LINE *l, int32_t v)
{
    int32_t old = l->buf[l->pos];

    l->buf[l->pos] = v;
    l->pos = (l->pos + 1) % l->len;
    return old;
}

void rvbproc(const int16_t *xl, const int16_t *xr, size_t n, const RVBPARS *p,
             size_t nout, int16_t *outl, int16_t *outr)
{
    LINE comb[NCOMB], allp[2][NALLP], pre;
    int32_t filt[NCOMB] = { 0 }, last[2] = { 0, 0 };
    int32_t fb = 22938 + p->decay * 92;
    int32_t dmp = p->damp * 131;
    int32_t wet = p->mix * 327, dry = (100 - p->mix) * 327;
    int npre = p->predelayms * PRE_PER_MS;
    size_t blocks = (nout + DECIM - 1) / DECIM, k, i;
    int16_t *tl = malloc(sizeof(int16_t) * blocks * DECIM);
    int16_t *tr = malloc(sizeof(int16_t) * blocks * DECIM);
    int j, c;

    for (j = 0; j < NCOMB; j++)
        lineinit(&comb[j], comblen[j] * (50 + p->size / 2) / 100 / DECIM);
    for (c = 0; c < 2; c++)
        for (j = 0; j < NALLP; j++)
            lineinit(&allp[c][j], allplen[c][j] / DECIM);
    lineinit(&pre, npre);

    // better for loop... Ivan check pls
    for (k = 0; k < blocks; k++) {
        int32_t xs[DECIM], d = 0, in, sum = 0;

        for (j = 0; j < DECIM; j++) {
            i = k * DECIM + j;
            if (i >= n)
                xs[j] = 0;
            else if (!xr)
                xs[j] = xl[i];
            else
                xs[j] = (xl[i] >> 1) + (xr[i] >> 1);
            d += xs[j] >> 2;
        }
        if (npre)
            d = linepush(&pre, d);
        in = d >> 4;

        for (j = 0; j < NCOMB; j++) {
            int32_t o = comb[j].buf[comb[j].pos];

            sum = sat(sum + o);
            filt[j] = o + ((((filt[j] >> 1) - (o >> 1)) * dmp) >> 14);
            linepush(&comb[j], sat(((filt[j] * fb) >> 15) + in));
        }

        for (c = 0; c < 2; c++) {
            int16_t *out = c ? tr : tl;
            int32_t v = sum, w, step, ws[DECIM];

            for (j = 0; j < NALLP; j++) {
                LINE *a = &allp[c][j];
                int32_t b = a->buf[a->pos];

                linepush(a, sat((b >> 1) + v));
                v = sat(b - v);
            }

            /* back up to the full rate with a straight line from the last block */
            w = sat(2 * v);
            step = ((w >> 1) - (last[c] >> 1)) >> 1;
            ws[0] = sat(last[c] + step);
            ws[1] = sat(ws[0] + step);
            ws[2] = sat(ws[1] + step);
            ws[3] = w;
            last[c] = w;

            for (j = 0; j < DECIM; j++)
                out[k * DECIM + j] = ((int64_t)xs[j] * dry + (int64_t)ws[j] * wet) >> 15;
        }
    }

    memcpy(outl, tl, sizeof(int16_t) * nout);
    memcpy(outr, tr, sizeof(int16_t) * nout);

    free(tl);
    free(tr);
    free(pre.buf);
    for (j = 0; j < NCOMB; j++)
        free(comb[j].buf);
    for (c = 0; c < 2; c++)
        for (j = 0; j < NALLP; j++)
            free(allp[c][j].buf);
}
