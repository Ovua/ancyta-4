#ifndef ANCYTA_REVERB_H
#define ANCYTA_REVERB_H
#include <stdint.h>
#include <stddef.h>

typedef struct { int size, decay, damp, predelay_ms, mix; } reverb_params_t;

void reverb_process(const int16_t *l, const int16_t *r, size_t n,
                    const reverb_params_t *p, size_t n_out, int16_t *out_l, int16_t *out_r);

#endif
