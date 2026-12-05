#include "undo_fix.h"
#include <string.h>

static uint8_t rectake;

uint32_t ulin(uint16_t seg, uint16_t off) { return ((uint32_t)seg << 4) + off; }

void undonorm(MOVEREC *m)
{
    if (m->src >= m->dst || !m->len) return;
    uint32_t k = m->len - 1;
    m->src -= k;
    m->dst -= k;
}

int undotake(uint8_t st, uint8_t *ram)
{
    uint8_t rec = (uint8_t)((st | 2) == 0x0A);
    if (rec == rectake) return 0;
    rectake = rec;
    if (!rec) return 0;
    memset(ram + U_JOURNAL, 0, U_QUEUE - U_JOURNAL);
    ram[U_JSLOT] = ram[U_JSLOT + 1] = 0;
    ram[U_REQ] = ram[U_REQ + 1] = 0;
    return 1;
}

static uint32_t step0(const SEQRING *g, uint32_t p)
{
    if (p == g->w) p = g->r;
    if (p == g->p1) p = g->p0;
    return p;
}

static int d01(const SEQRING *g, uint32_t p, uint16_t *v)
{
    p = step0(g, p + 1);
    uint8_t a = seqrd(p);
    p = step0(g, p + 1);
    uint8_t b = seqrd(p);
    if ((a | b) & 0x80) return -1;
    *v = (uint16_t)(a | b << 7);
    return 0;
}

static int cmp4(const SEQRING *g, uint32_t p, const uint8_t *n)
{
    for (int i = 0; i < 4; i++, p++) {
        p = step0(g, p);
        if (seqrd(p) != n[i]) return 1;
    }
    return 0;
}

static int scan(const SEQRING *g, int mode, uint32_t want, uint16_t wbar, uint16_t wtick, const uint8_t *note,
                uint16_t *obar, uint16_t *otick, uint32_t *oaddr)
{
    uint16_t bar = 0, tick = 0;
    unsigned cnt = 0;
    uint32_t p = g->start;
    if (seqrd(p) == 0xFF) p++;
    for (;;) {
        p = step0(g, p);
        if (++cnt >= U_MAXB) return -1;
        uint8_t c = seqrd(p);
        if (!(c & 0x80) || c == 0xFF) return -1;
        if (mode == 0 && p == want) {
            *obar = bar;
            *otick = tick;
            return 0;
        }
        if (mode == 1 && (c & 0xF8) == 0x98 && bar == wbar && tick == wtick && !cmp4(g, p, note)) {
            *oaddr = p;
            return 0;
        }
        uint16_t v;
        if (c == 0x88) {
            if (d01(g, p, &v)) return -1;
            tick = (uint16_t)(tick + v);
        } else if ((c & 0xF8) == 0xA8) {
            if (d01(g, p, &v)) return -1;
            bar = v;
            tick = 0;
        }
        p++;
        for (;;) {
            p = step0(g, p);
            if (seqrd(p) & 0x80) break;
            if (++cnt >= U_MAXB) return -1;
            p++;
        }
    }
}

int uscanpos(const SEQRING *g, uint32_t a, uint16_t *bar, uint16_t *tick)
{
    return scan(g, 0, a, 0, 0, NULL, bar, tick, NULL);
}

int uscannote(const SEQRING *g, uint16_t bar, uint16_t tick, const uint8_t n[7], uint32_t *a)
{
    return scan(g, 1, 0, bar, tick, n, NULL, NULL, a);
}

void undopos(const SEQRING *g, UNDOENT *e, uint16_t *jslot)
{
    e->posknown = 0;
    if (e->alias[0] && !uscanpos(g, e->alias[0], &e->bar, &e->tick)) e->posknown = 1;
    *jslot = (uint16_t)((*jslot + 1) & 63);
}

int ulive(const SEQRING *g, uint32_t a)
{
    uint32_t e = a + 7;
    if (g->r <= g->w) return a >= g->r && e <= g->w ? 0 : -1;
    if (a >= g->r) return e <= g->p1 ? 0 : -1;
    return a >= g->p0 && e <= g->w ? 0 : -1;
}

int undook(const SEQRING *g, uint32_t a)
{
    if (a >= 0x80000 || (a & 0xFFFF) > 0xFFF9) return -1;
    return ulive(g, a);
}

int undofind(const SEQRING *g, UNDOENT *e, int seqrunning, int playerld)
{
    uint32_t a;
    if (e->posknown != 1 || seqrunning || !playerld) return -1;
    if (uscannote(g, e->bar, e->tick, e->note, &a) || ulive(g, a)) return -1;
    e->alias[0] = a;
    return 0;
}
