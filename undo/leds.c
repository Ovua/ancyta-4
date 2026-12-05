#include "leds.h"

#define NLEDS 16

void ledset(uint8_t id, uint8_t on)
{
    if (id < NLEDS) {
        if (on)
            ledmask |= 1u << id;
        else
            ledmask &= ~(1u << id);
    }
    osledout(on << 8 | id);
}
