#ifndef ANCYTA_LEDS_H
#define ANCYTA_LEDS_H
#include <stdint.h>

extern volatile uint16_t ledmask;
void osledout(uint16_t idon);

void ledset(uint8_t id, uint8_t on);

#endif
