#ifndef ANCYTA_UI_SCOPE_H
#define ANCYTA_UI_SCOPE_H
#include <stdint.h>

typedef struct {
    uint8_t notice, live_sequence;
    uint16_t tick;
} ui_scope_t;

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
    uint8_t *rec_flags, *pkt, *transport, *seqnum;
    uint16_t *tick, *owners, *retry, *qover;
    uint16_t *epoch;
    uint8_t *lifetime, *mode, *ack;
} scope_os_t;
extern scope_os_t *sos;
#define REC_FLAGS (*sos->rec_flags)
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

void os_draw_at(int row, int col, const char *s);
void os_draw_counter(void);
void os_draw_solo(void);
void os_cursor_save(void);
void os_cursor_restore(void);
void os_live_register(void);

void scope_show(void);
void scope_idle(void);
void scope_close(void);
uint16_t scope_owner_epoch(uint16_t note);
void scope_live_complete(void);
void scope_live_retry(void);

#endif
