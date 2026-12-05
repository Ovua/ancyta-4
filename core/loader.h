#ifndef ANCYTA_LOADER_H
#define ANCYTA_LOADER_H
#include <stdint.h>

typedef struct {
    uint16_t fromseg, fromoff;
    uint16_t toseg, tooff;
    uint16_t len;
} MODCOPY;

extern const MODCOPY modules[7];
void osfarcopy(uint16_t toseg, uint16_t tooff, uint16_t fromseg, uint16_t fromoff, uint16_t len);

void loadmodules(void);

#endif
