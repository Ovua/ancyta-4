#ifndef ANCYTA_ASSIGN_H
#define ANCYTA_ASSIGN_H
#include <stdint.h>
#include "../edit_sound/kp.h"

typedef enum { ASG_IDLE, ASG_WAITING, ASG_TAKEN, ASG_SHOWN } ASGSTA;

typedef struct {
    ASGSTA state;
    uint8_t sound, note, pad, bank;
    uint16_t tick;
} ASG;

void asgstart(ASG *a, uint8_t sound);
int asgnoteon(ASG *a, int live, int seqrun, uint8_t note, uint8_t padreg, uint8_t bankreg);
int asgblocked(const ASG *a, int live, int seqrun, uint8_t note);
int asgpoll(ASG *a, int onactions, int keypend, uint8_t *pgm, SNDFADES *sf,
            uint32_t length, int (*play)(int));
const char *asgtitle(const ASG *a, char buf[40]);

#endif
