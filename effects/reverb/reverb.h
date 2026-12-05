#ifndef ANCYTA_REVERB_H
#define ANCYTA_REVERB_H
#include <stdint.h>
#include <stddef.h>

typedef struct { int size, decay, damp, predelayms, mix; } RVBPARS;

void rvbproc(const int16_t *l, const int16_t *r, size_t n,
                    const RVBPARS *p, size_t nout, int16_t *outl, int16_t *outr);

#endif
