#include "ui_scope.h"

static UISCP u = {0, 0xFF, 0};

static void draw(const char *s)
{
    oscursv();
    if (s) osdrwat(0, 35, s);
    else osdrwsolo();
    oscurrestore();
}

void scpshow(void)
{
    if (REC_FLAGS & 0x80) draw("UNDO");
    else osdrwcntr();
    u.notice = 1;
    u.tick = TICK;
}

void scpidle(void)
{
    if (LIFETIME == 1) {
        uint8_t m = TRANSPORT & 0x3F;
        if (m != 4 && m != 0x10) MODE = m;
    }
    if (!u.notice || (uint16_t)(TICK - u.tick) < 40) return;
    u.notice = 0;
    if (REC_FLAGS & 0x80) draw(0);
}

void scpclose(void)
{
    u.notice = 0;
}

uint16_t scpownep(uint16_t note)
{
    uint16_t e = OWNER(note);
    return e ? e : EPOCH;
}

static void rtryinner(void)
{
    if (LIFETIME != 1) return;
    uint8_t note = PKT(2);
    if (note >= 128 || scpownep(note) != EPOCH) {
        RETRY = 0;
        return;
    }
    ACK = 0;
    oslivereg();
    if (ACK && !QOVER) RETRY = 0;
}

void scplivedone(void)
{
    uint8_t k = PKT(0);
    if (k == 0x80 && SEQNUM == u.liveseq) {
        RETRY = 1;
        rtryinner();
    } else if (k == 0x90 || k == 0x80) {
        u.liveseq = SEQNUM;
        RETRY = 0;
    }
}

void scplivertry(void)
{
    if (RETRY) rtryinner();
}
