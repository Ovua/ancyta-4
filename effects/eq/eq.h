#ifndef ANCYTA_EQ_H
#define ANCYTA_EQ_H
#include <stdint.h>
#include <stddef.h>

enum eq_type { EQ_LO_CUT, EQ_LO_SHELF, EQ_BELL, EQ_NOTCH, EQ_HI_SHELF, EQ_HI_CUT };

typedef struct {
    int on;
    enum eq_type type;
    int freq_index;
    int gain_db;
    int q_index;
} eq_band_t;

#define EQ_FREQ_STEPS 109
#define EQ_Q_STEPS 17

void eq_process(const int16_t *x, size_t n, const eq_band_t bands[4], int out_gain_db, int16_t *y);

#endif
