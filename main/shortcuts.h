#ifndef ANCYTA_SHORTCUTS_H
#define ANCYTA_SHORTCUTS_H
#include "../other/settings.h"

typedef enum { MK_ORIGINAL, MK_KEY_SEQUENCE } MAINKEYACT;

typedef struct {
    MAINKEYACT action;
    int link;
    const uint8_t *keys;
    int nkeys;
} MAINKEYRES;

MAINKEYRES mainsoftkey(const ANCYTASETS *s, int fkey);
const char *mainsoftlbl(const ANCYTASETS *s, int fkey, int soloon);

#endif
