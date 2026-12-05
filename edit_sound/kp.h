#ifndef ANCYTA_KP_H
#define ANCYTA_KP_H

#include <stdint.h>

typedef enum { KD_PASS, KD_UP, KD_WHEEL } KPDIGRES;

typedef struct {
    uint16_t ms;
    uint16_t lasttick, settick;
    uint8_t func, target, pending;
} FADEENT;

typedef struct {
    uint8_t rec[128][3];
    uint32_t sig[128];
} SNDFADES;

extern volatile uint16_t ostick;
extern const uint16_t envelopems[101];

KPDIGRES kpfadedig(FADEENT *f, int key, uint8_t hsel);
uint8_t kpfadeval(FADEENT *f, int value, int step);
uint8_t *kpsndrec(SNDFADES *s, uint8_t slot, uint32_t length, int *fresh);
void kppadtakessnd(SNDFADES *s, uint8_t *note, uint8_t sound, uint32_t length);

const char *kprecarmleft(int clean);
const char *kprecarmright(int clean);
int kpmainnav(int field, int key, int *newfld);

int kpmodekey(uint8_t key);
int kpfxnm(const char *src, const char cc[2], int (*exists)(const char *), char out[17]);
void kpr55nm(char *name);
int kpresamplingidx(const uint8_t *list, int count, uint16_t showndesc);

#endif
