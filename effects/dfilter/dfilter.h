#ifndef ANCYTA_DFILTER_H
#define ANCYTA_DFILTER_H

#include <stdint.h>

typedef struct {
    uint16_t g, k, c;
    uint16_t pg, ps, pn;
    uint16_t mc, type, res, rm, mix;
} DFILTERCF;

typedef struct {
    int32_t s1, s2;
} DFILTERSTA;

int dfilterblk(const DFILTERCF *c, DFILTERSTA *st, int16_t *x, unsigned n, int *clipped);
int dfilterprvlim(int preview, uint32_t *total, int *limited);

#endif
