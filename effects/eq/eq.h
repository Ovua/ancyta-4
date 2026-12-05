#ifndef ANCYTA_EQ_H
#define ANCYTA_EQ_H
#include <stdint.h>
#include <stddef.h>

enum eqtype { EQ_LO_CUT, EQ_LO_SHELF, EQ_BELL, EQ_NOTCH, EQ_HI_SHELF, EQ_HI_CUT };

typedef struct {
    int on;
    enum eqtype type;
    int freqidx;
    int gndb;
    int qidx;
} EQBAND;

#define EQ_FREQ_STEPS 109
#define EQ_Q_STEPS 17

void eqproc(const int16_t *x, size_t n, const EQBAND bands[4], int outgndb, int16_t *y);

#endif
