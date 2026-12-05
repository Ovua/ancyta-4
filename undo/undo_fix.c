#include <string.h>
#include "undo_fix.h"

#define ST_RECORD   0x0A
#define EV_END      0xFF
#define EV_DELTA    0x88
#define EV_BAR      0xA8
#define EV_NOTE     0x98
#define EV_TYPE     0xF8
#define EVLEN       7
#define LIN_LIMIT   0x80000

enum { BY_ADDR, BY_NOTE };

static uint8_t rectake;

uint32_t ulin(uint16_t seg, uint16_t off)
{
    return ((uint32_t)seg << 4) + off;
}

void undonorm(MOVEREC *m)
{
    if (m->src >= m->dst || !m->len)
        return;
    m->src -= m->len - 1;
    m->dst -= m->len - 1;
}

int undotake(uint8_t st, uint8_t *ram)
{
    uint8_t rec = (st | 2) == ST_RECORD;

    if (rec == rectake)
        return 0;
    rectake = rec;
    if (!rec)
        return 0;

    memset(ram + U_JOURNAL, 0, U_QUEUE - U_JOURNAL);
    ram[U_JSLOT] = ram[U_JSLOT + 1] = 0;
    ram[U_REQ] = ram[U_REQ + 1] = 0;
    return 1;
}

static uint32_t wrap(const SEQRING *g, uint32_t p)
{
    if (p == g->w)
        p = g->r;
    if (p == g->p1)
        p = g->p0;
    return p;
}

static int data14(const SEQRING *g, uint32_t p, uint16_t *v)
{
    uint8_t lo, hi;

    p = wrap(g, p + 1);
    lo = seqrd(p);
    p = wrap(g, p + 1);
    hi = seqrd(p);
    if ((lo | hi) & 0x80)
        return -1;
    *v = lo | hi << 7;
    return 0;
}

static int samenote(const SEQRING *g, uint32_t p, const uint8_t *n)
{
    int i;

    for (i = 0; i < 4; i++, p++) {
        p = wrap(g, p);
        if (seqrd(p) != n[i])
            return 0;
    }
    return 1;
}

static int scan(const SEQRING *g, int mode, uint32_t want, uint16_t wbar, uint16_t wtick,
                const uint8_t *note, uint16_t *obar, uint16_t *otick, uint32_t *oaddr)
{
    uint16_t bar = 0, tick = 0, v;
    unsigned cnt = 0;
    uint32_t p = g->start;
    uint8_t c;

    if (seqrd(p) == EV_END)
        p++;

    for (;;) {
        p = wrap(g, p);
        if (++cnt >= U_MAXB)
            return -1;
        c = seqrd(p);
        if (!(c & 0x80) || c == EV_END)
            return -1;

        if (mode == BY_ADDR && p == want) {
            *obar = bar;
            *otick = tick;
            return 0;
        }
        if (mode == BY_NOTE && (c & EV_TYPE) == EV_NOTE && bar == wbar && tick == wtick
            && samenote(g, p, note)) {
            *oaddr = p;
            return 0;
        }

        if (c == EV_DELTA) {
            if (data14(g, p, &v))
                return -1;
            tick += v;
        } else if ((c & EV_TYPE) == EV_BAR) {
            if (data14(g, p, &v))
                return -1;
            bar = v;
            tick = 0;
        }

        // skip the data bytes up to the next status byte
        for (p++;; p++) {
            p = wrap(g, p);
            if (seqrd(p) & 0x80)
                break;
            if (++cnt >= U_MAXB)
                return -1;
        }
    }
}

int uscanpos(const SEQRING *g, uint32_t a, uint16_t *bar, uint16_t *tick)
{
    return scan(g, BY_ADDR, a, 0, 0, NULL, bar, tick, NULL);
}

int uscannote(const SEQRING *g, uint16_t bar, uint16_t tick, const uint8_t n[7], uint32_t *a)
{
    return scan(g, BY_NOTE, 0, bar, tick, n, NULL, NULL, a);
}

void undopos(const SEQRING *g, UNDOENT *e, uint16_t *jslot)
{
    e->posknown = 0;
    if (e->alias[0] && !uscanpos(g, e->alias[0], &e->bar, &e->tick))
        e->posknown = 1;
    *jslot = (*jslot + 1) & 63;
}

int ulive(const SEQRING *g, uint32_t a)
{
    uint32_t e = a + EVLEN;
    int ok;

    if (g->r <= g->w)
        ok = a >= g->r && e <= g->w;
    else if (a >= g->r)
        ok = e <= g->p1;
    else
        ok = a >= g->p0 && e <= g->w;
    return ok ? 0 : -1;
}

int undook(const SEQRING *g, uint32_t a)
{
    if (a >= LIN_LIMIT || (a & 0xFFFF) > 0x10000 - EVLEN)
        return -1;
    return ulive(g, a);
}

int undofind(const SEQRING *g, UNDOENT *e, int seqrunning, int playerld)
{
    uint32_t a;

    if (e->posknown != 1 || seqrunning || !playerld)
        return -1;
    if (uscannote(g, e->bar, e->tick, e->note, &a) || ulive(g, a))
        return -1;
    e->alias[0] = a;
    return 0;
}
