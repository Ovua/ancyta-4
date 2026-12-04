#include "ui_scope.h"

static void draw(const char *s)
{
    uint8_t r, c;
    os_cursor_get(&r, &c);
    if (s) os_draw_at(0, 35, s);
    else os_draw_solo();
    os_cursor_set(r, c);
}

void scope_show(ui_scope_t *u)
{
    if (*sos->rec_flags & 0x80) draw("UNDO");
    else os_draw_counter();
    u->notice = 1;
    u->tick = *sos->tick;
}

void scope_idle(ui_scope_t *u)
{
    if (*sos->lifetime == 1) {
        uint8_t m = *sos->transport & 0x3F;
        if (m != 4 && m != 0x10) *sos->mode = m;
    }
    if (!u->notice || (uint16_t)(*sos->tick - u->tick) < 40) return;
    u->notice = 0;
    if (*sos->rec_flags & 0x80) draw(0);
}

void scope_close(ui_scope_t *u)
{
    u->notice = 0;
}

uint16_t scope_owner_epoch(uint8_t note)
{
    uint16_t e = sos->owners[note];
    return e ? e : *sos->epoch;
}

static void retry_inner(void)
{
    if (*sos->lifetime != 1) return;
    uint8_t note = sos->pkt[2];
    if (note >= 128 || scope_owner_epoch(note) != *sos->epoch) {
        *sos->retry = 0;
        return;
    }
    *sos->ack = 0;
    os_live_register();
    if (*sos->ack && !*sos->qover) *sos->retry = 0;
}

void scope_live_complete(ui_scope_t *u)
{
    uint8_t k = sos->pkt[0];
    if (k == 0x80 && *sos->seqnum == u->live_sequence) {
        *sos->retry = 1;
        retry_inner();
    } else if (k == 0x90 || k == 0x80) {
        u->live_sequence = *sos->seqnum;
        *sos->retry = 0;
    }
}

void scope_live_retry(void)
{
    if (*sos->retry) retry_inner();
}
