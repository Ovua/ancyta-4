#ifndef ANCYTA_UNDO_FIX_H
#define ANCYTA_UNDO_FIX_H
#include <stdint.h>

#define U_JOURNAL 64
#define U_QUEUE 5184
#define U_REQ 40
#define U_JSLOT 46
#define U_MAXB 0xFFF0

typedef struct { uint32_t w, r, p0, p1, start; } SEQRING;

typedef struct {
    uint32_t alias[4];
    uint8_t note[7];
    uint16_t bar, tick;
    uint8_t posknown;
} UNDOENT;

typedef struct { uint32_t src, dst, len; } MOVEREC;

extern uint8_t (*seqrd)(uint32_t linear);

uint32_t ulin(uint16_t seg, uint16_t off);
void undonorm(MOVEREC *m);
int undotake(uint8_t seqsta, uint8_t *jrnram);
int uscanpos(const SEQRING *g, uint32_t addr, uint16_t *bar, uint16_t *tick);
int uscannote(const SEQRING *g, uint16_t bar, uint16_t tick, const uint8_t note[7], uint32_t *addr);
void undopos(const SEQRING *g, UNDOENT *e, uint16_t *jslot);
int undofind(const SEQRING *g, UNDOENT *e, int seqrunning, int playerld);
int ulive(const SEQRING *g, uint32_t a);
int undook(const SEQRING *g, uint32_t a);

#endif
