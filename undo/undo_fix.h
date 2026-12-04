#ifndef ANCYTA_UNDO_FIX_H
#define ANCYTA_UNDO_FIX_H
#include <stdint.h>

#define U_JOURNAL 64
#define U_QUEUE 5184
#define U_REQ 40
#define U_JSLOT 46
#define U_MAXB 0xFFF0

typedef struct { uint32_t w, r, p0, p1, start; } seq_ring_t;

typedef struct {
    uint32_t alias[4];
    uint8_t note[7];
    uint16_t bar, tick;
    uint8_t pos_known;
} undo_entry_t;

typedef struct { uint32_t src, dst, len; } move_record_t;

extern uint8_t (*seq_read)(uint32_t linear);

uint32_t u_lin(uint16_t seg, uint16_t off);
void undo_norm(move_record_t *m);
int undo_take(uint8_t seq_state, uint8_t *journal_ram);
int u_scan_pos(const seq_ring_t *g, uint32_t addr, uint16_t *bar, uint16_t *tick);
int u_scan_note(const seq_ring_t *g, uint16_t bar, uint16_t tick, const uint8_t note[7], uint32_t *addr);
void undo_pos(const seq_ring_t *g, undo_entry_t *e, uint16_t *jslot);
int undo_find(const seq_ring_t *g, undo_entry_t *e, int seq_running, int player_loaded);
int u_live(const seq_ring_t *g, uint32_t a);
int undo_valid(const seq_ring_t *g, uint32_t a);

#endif
