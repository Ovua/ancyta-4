#include "undo_fix.h"
#include <string.h>

static uint8_t rec_take;

uint32_t u_lin(uint16_t seg, uint16_t off) { return ((uint32_t)seg << 4) + off; }

void undo_norm(move_record_t *m)
{
    if (m->src >= m->dst || !m->len) return;
    uint32_t k = m->len - 1;
    m->src -= k;
    m->dst -= k;
}

int undo_take(uint8_t st, uint8_t *ram)
{
    uint8_t rec = (uint8_t)((st | 2) == 0x0A);
    if (rec == rec_take) return 0;
    rec_take = rec;
    if (!rec) return 0;
    memset(ram + U_JOURNAL, 0, U_QUEUE - U_JOURNAL);
    ram[U_JSLOT] = ram[U_JSLOT + 1] = 0;
    ram[U_REQ] = ram[U_REQ + 1] = 0;
    return 1;
}

static uint32_t step0(const seq_ring_t *g, uint32_t p)
{
    if (p == g->w) p = g->r;
    if (p == g->p1) p = g->p0;
    return p;
}

static int d01(const seq_ring_t *g, uint32_t p, uint16_t *v)
{
    p = step0(g, p + 1);
    uint8_t a = seq_read(p);
    p = step0(g, p + 1);
    uint8_t b = seq_read(p);
    if ((a | b) & 0x80) return -1;
    *v = (uint16_t)(a | b << 7);
    return 0;
}

static int cmp4(const seq_ring_t *g, uint32_t p, const uint8_t *n)
{
    for (int i = 0; i < 4; i++, p++) {
        p = step0(g, p);
        if (seq_read(p) != n[i]) return 1;
    }
    return 0;
}

static int scan(const seq_ring_t *g, int mode, uint32_t want, uint16_t wbar, uint16_t wtick, const uint8_t *note,
                uint16_t *obar, uint16_t *otick, uint32_t *oaddr)
{
    uint16_t bar = 0, tick = 0;
    unsigned cnt = 0;
    uint32_t p = g->start;
    if (seq_read(p) == 0xFF) p++;
    for (;;) {
        p = step0(g, p);
        if (++cnt >= U_MAXB) return -1;
        uint8_t c = seq_read(p);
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
            if (seq_read(p) & 0x80) break;
            if (++cnt >= U_MAXB) return -1;
            p++;
        }
    }
}

int u_scan_pos(const seq_ring_t *g, uint32_t a, uint16_t *bar, uint16_t *tick)
{
    return scan(g, 0, a, 0, 0, NULL, bar, tick, NULL);
}

int u_scan_note(const seq_ring_t *g, uint16_t bar, uint16_t tick, const uint8_t n[7], uint32_t *a)
{
    return scan(g, 1, 0, bar, tick, n, NULL, NULL, a);
}

void undo_pos(const seq_ring_t *g, undo_entry_t *e, uint16_t *jslot)
{
    e->pos_known = 0;
    if (e->alias[0] && !u_scan_pos(g, e->alias[0], &e->bar, &e->tick)) e->pos_known = 1;
    *jslot = (uint16_t)((*jslot + 1) & 63);
}

int u_live(const seq_ring_t *g, uint32_t a)
{
    uint32_t e = a + 7;
    if (g->r <= g->w) return a >= g->r && e <= g->w ? 0 : -1;
    if (a >= g->r) return e <= g->p1 ? 0 : -1;
    return a >= g->p0 && e <= g->w ? 0 : -1;
}

int undo_valid(const seq_ring_t *g, uint32_t a)
{
    if (a >= 0x80000 || (a & 0xFFFF) > 0xFFF9) return -1;
    return u_live(g, a);
}

int undo_find(const seq_ring_t *g, undo_entry_t *e, int seq_running, int player_loaded)
{
    uint32_t a;
    if (e->pos_known != 1 || seq_running || !player_loaded) return -1;
    if (u_scan_note(g, e->bar, e->tick, e->note, &a) || u_live(g, a)) return -1;
    e->alias[0] = a;
    return 0;
}
