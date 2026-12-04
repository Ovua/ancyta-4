#include "ui_scope.h"

static ui_scope_t u = {0, 0xFF, 0};

static void draw(const char *s)
{
    os_cursor_save();
    if (s) os_draw_at(0, 35, s);
    else os_draw_solo();
    os_cursor_restore();
}

void scope_show(void)
{
    if (REC_FLAGS & 0x80) draw("UNDO");
    else os_draw_counter();
    u.notice = 1;
    u.tick = TICK;
}

void scope_idle(void)
{
    if (LIFETIME == 1) {
        uint8_t m = TRANSPORT & 0x3F;
        if (m != 4 && m != 0x10) MODE = m;
    }
    if (!u.notice || (uint16_t)(TICK - u.tick) < 40) return;
    u.notice = 0;
    if (REC_FLAGS & 0x80) draw(0);
}

void scope_close(void)
{
    u.notice = 0;
}

uint16_t scope_owner_epoch(uint16_t note)
{
    uint16_t e = OWNER(note);
    return e ? e : EPOCH;
}

static void retry_inner(void)
{
    if (LIFETIME != 1) return;
    uint8_t note = PKT(2);
    if (note >= 128 || scope_owner_epoch(note) != EPOCH) {
        RETRY = 0;
        return;
    }
    ACK = 0;
    os_live_register();
    if (ACK && !QOVER) RETRY = 0;
}

void scope_live_complete(void)
{
    uint8_t k = PKT(0);
    if (k == 0x80 && SEQNUM == u.live_sequence) {
        RETRY = 1;
        retry_inner();
    } else if (k == 0x90 || k == 0x80) {
        u.live_sequence = SEQNUM;
        RETRY = 0;
    }
}

void scope_live_retry(void)
{
    if (RETRY) retry_inner();
}
