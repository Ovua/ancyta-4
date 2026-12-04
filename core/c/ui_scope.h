#ifndef ANCYTA_UI_SCOPE_H
#define ANCYTA_UI_SCOPE_H
#include <stdint.h>

typedef struct {
    uint8_t notice, live_sequence;
    uint16_t tick;
} ui_scope_t;

typedef struct {
    uint8_t *rec_flags, *pkt, *transport, *seqnum;
    uint16_t *tick, *owners, *retry, *qover;
    uint16_t *epoch;
    uint8_t *lifetime, *mode, *ack;
} scope_os_t;

extern scope_os_t *sos;
void os_draw_at(int row, int col, const char *s);
void os_draw_counter(void);
void os_draw_solo(void);
void os_cursor_get(uint8_t *row, uint8_t *col);
void os_cursor_set(uint8_t row, uint8_t col);
void os_live_register(void);

void scope_show(ui_scope_t *u);
void scope_idle(ui_scope_t *u);
void scope_close(ui_scope_t *u);
uint16_t scope_owner_epoch(uint8_t note);
void scope_live_complete(ui_scope_t *u);
void scope_live_retry(void);

#endif
