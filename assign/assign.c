#include <stdio.h>
#include "assign.h"

#define SHOW_TICKS  200
#define PGM_NOTES   0x3E
#define NOTE_SIZE   24
#define FIRSTNOTE   35
#define NPADS       64

void asgstart(ASG *a, uint8_t sound)
{
    a->sound = sound;
    a->state = ASG_WAITING;
}

int asgnoteon(ASG *a, int live, int seqrun, uint8_t note, uint8_t padreg, uint8_t bankreg)
{
    if (a->state != ASG_WAITING || !live || seqrun)
        return 0;

    a->note = note;
    a->pad = padreg & 0x0F;
    a->bank = (bankreg >> 4) & 3;
    a->state = ASG_TAKEN;
    return 1;
}

/* while waiting for the pad the hit must not sound the old sample */
int asgblocked(const ASG *a, int live, int seqrun, uint8_t note)
{
    if (!live || seqrun)
        return 0;
    if (a->state == ASG_WAITING)
        return 1;
    return a->state == ASG_TAKEN && note == a->note;
}

static void takepad(ASG *a, uint8_t *pgm, SNDFADES *sf, uint32_t length)
{
    uint8_t *n = pgm + PGM_NOTES + (a->note - FIRSTNOTE) * NOTE_SIZE;

    if (n[0] == a->sound)
        return;
    n[0] = a->sound;
    kppadtakessnd(sf, n, a->sound, length);
}

int asgpoll(ASG *a, int onactions, int keypend, uint8_t *pgm, SNDFADES *sf,
            uint32_t length, int (*play)(int))
{
    uint8_t i;

    if (a->state == ASG_IDLE)
        return 0;
    if (!onactions) {
        a->state = ASG_IDLE;
        return 0;
    }

    if (a->state == ASG_SHOWN) {
        if (keypend || (uint16_t)(ostick - a->tick) >= SHOW_TICKS) {
            a->state = ASG_IDLE;
            return 1;
        }
        return 0;
    }
    if (a->state != ASG_TAKEN)
        return 0;
 // fixed
    a->state = ASG_SHOWN;
    a->tick = ostick;
    i = a->note - FIRSTNOTE;
    if (i >= NPADS) {
        a->state = ASG_IDLE;
        return 1;
    }
    takepad(a, pgm, sf, length);
    play((int8_t)a->sound);
    return 1;
}

const char *asgtitle(const ASG *a, char buf[40])
{
    switch (a->state) {
    case ASG_WAITING:
        return "HIT A PAD TO ASSIGN";
    case ASG_SHOWN:
        sprintf(buf, "ASSIGNED TO %c%02u  NOTE %02u", 'A' + a->bank,
                (a->pad + 1) % 100, a->note % 100);
        return buf;
    default:
        return "EDIT SOUND / ACTIONS";
    }
}
