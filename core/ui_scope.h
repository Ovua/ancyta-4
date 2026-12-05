#ifndef ANCYTA_UI_SCOPE_H
#define ANCYTA_UI_SCOPE_H
#include <stdint.h>

typedef struct {
    uint8_t notice, liveseq;
    uint16_t tick;
} UISCP;

#ifdef __ia16__
#define OS8(s, o) (*(volatile uint8_t __far *)(((uint32_t)(s) << 16) | (o)))
#define OS16(s, o) (*(volatile uint16_t __far *)(((uint32_t)(s) << 16) | (o)))
#define REC_FLAGS OS8(0x6FF8, 0x0004)
#define PKT(i) OS8(0x6FF8, 0x003A + (i))
#define TRANSPORT OS8(0x8010, 0xA7AF)
#define SEQNUM OS8(0x8010, 0x8C8C)
#define TICK OS16(0x8010, 0xD69F)
#define OWNER(n) OS16(0x6DD4, 0x18C0 + 2 * (n))
#define RETRY OS16(0x6DD4, 0x003E)
#define QOVER OS16(0x6DD4, 0x0026)
#define EPOCH OS16(0x06DF, 0x0000)
#define MODE OS8(0x06DF, 0x0003)
#define LIFETIME OS8(0x06DF, 0x0004)
#define ACK OS8(0x06DF, 0x0005)
#else
typedef struct {
    uint8_t *recflags, *pkt, *transport, *seqnum;
    uint16_t *tick, *owners, *retry, *qover;
    uint16_t *epoch;
    uint8_t *lifetime, *mode, *ack;
} SCPOS;
extern SCPOS *sos;
#define REC_FLAGS (*sos->recflags)
#define PKT(i) (sos->pkt[i])
#define TRANSPORT (*sos->transport)
#define SEQNUM (*sos->seqnum)
#define TICK (*sos->tick)
#define OWNER(n) (sos->owners[n])
#define RETRY (*sos->retry)
#define QOVER (*sos->qover)
#define EPOCH (*sos->epoch)
#define MODE (*sos->mode)
#define LIFETIME (*sos->lifetime)
#define ACK (*sos->ack)
#endif

void osdrwat(int row, int col, const char *s);
void osdrwcntr(void);
void osdrwsolo(void);
void oscursv(void);
void oscurrestore(void);
void oslivereg(void);

void scpshow(void);
void scpidle(void);
void scpclose(void);
uint16_t scpownep(uint16_t note);
void scplivedone(void);
void scplivertry(void);

#endif
