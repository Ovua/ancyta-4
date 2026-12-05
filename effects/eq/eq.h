#ifndef ANCYTA_EQ_H
#define ANCYTA_EQ_H

#include <stddef.h>
#include <stdint.h>

#define EQ_FREQ_STEPS   109
#define EQ_Q_STEPS      17

enum eqtype { EQ_LOCUT, EQ_LOSHELF, EQ_BELL, EQ_NOTCH, EQ_HISHELF, EQ_HICUT };

typedef struct {
    int on;
    enum eqtype type;
    int freqidx, gndb, qidx;
} EQBAND;

void eqproc(const int16_t *x, size_t n, const EQBAND bands[4], int outgndb, int16_t *y);

#endif
