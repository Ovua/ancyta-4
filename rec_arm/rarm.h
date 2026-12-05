#ifndef ANCYTA_RARM_H
#define ANCYTA_RARM_H
#include <stdint.h>

typedef struct {
    uint32_t at;
    uint16_t factor;
} TEMPOEV;

typedef struct {
    uint8_t track, flags;
    uint8_t *trkhdr;
    uint32_t now, start;
    uint32_t buf;
    uint16_t armed;
} RECTRK;

typedef struct {
    uint8_t *busy, *transport, *seqnum, *recreq, *livesmp;
    uint16_t *armreq, *factor;
    uint8_t *ntempo;
    const TEMPOEV *tempo;
    RECTRK *trk;
} RARMOS;

extern RARMOS *ros;
void osarmtrack(RECTRK *t, int seq);
uint32_t osseqnow(void);
uint32_t osarmat(RECTRK *t, uint16_t armed);
void osarmzero(RECTRK *t);
void osarmbuf(uint32_t buf);
void osfield(const char *label, uint8_t *value, int width, int kind);

int rarmensure(void);
void rarmlivefld(void);

#endif
