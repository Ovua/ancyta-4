#ifndef ANCYTA_DELAY_TEMPO_H
#define ANCYTA_DELAY_TEMPO_H
#include <stdint.h>

typedef struct { uint8_t vol, pan; uint16_t tmms; uint8_t fdbk, note; } DLYCFG;

int tmpotenths(uint16_t base, uint16_t factor);
int dlyms(int noteval, int tmpotenths);
const char *dlynotenm(int noteval);
int dlypre(int preset, DLYCFG out[3]);
const char *dlyprenm(int preset);

#endif
