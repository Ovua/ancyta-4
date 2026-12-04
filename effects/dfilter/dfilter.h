#ifndef ANCYTA_DFILTER_H
#define ANCYTA_DFILTER_H
#include <stdint.h>

typedef struct {
    uint16_t g, k, c, pg, ps, pn, mc, type, res, rm, mix;
} dfilter_coef_t;

typedef struct { int32_t s1, s2; } dfilter_state_t;

int dfilter_block(const dfilter_coef_t *c, dfilter_state_t *st, int16_t *x, unsigned n, int *clipped);
int dfilter_preview_limit(int preview, uint32_t *total, int *limited);

#endif
