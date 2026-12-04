#ifndef ANCYTA_JOURNAL_H
#define ANCYTA_JOURNAL_H
#include <stdint.h>

#define J_ENTRIES 64
#define J_ALIASES 4
#define J_QUEUE 64
#define J_NOTES 128
#define EV_LEN 7

enum { R_NEW = 1, R_OLD, R_COMPLETE, R_SHORT, R_COPY_OLD, R_DIRECT, R_MOVE, R_LIVE };
enum { N_NONE, N_UNDONE, N_EMPTY, N_LOST };

typedef struct {
    uint8_t type, seq, note, before;
    uint16_t off, seg;
    uint8_t data[8];
} j_record_t;

typedef struct {
    uint8_t state, seq, note, track;
    uint16_t id, parent;
    uint32_t alias[J_ALIASES];
    uint8_t ev[EV_LEN];
    uint8_t before[EV_LEN];
    uint8_t has_before, next_alias;
} j_entry_t;

typedef struct {
    uint16_t id;
    uint32_t addr;
    uint8_t ev[EV_LEN];
    uint8_t valid;
} j_old_t;

typedef struct {
    uint16_t native, active, valid, nextid;
    uint16_t qhead, qtail, qover, requests, notice, noticetime;
    uint16_t jslot, jseq, lock, epoch, key_epoch, requestseq;
    uint8_t lifetime;
    j_entry_t journal[J_ENTRIES];
    j_old_t oldmap[J_NOTES];
    uint16_t pending[J_NOTES];
    j_record_t queue[J_QUEUE];
    uint16_t qepoch[J_QUEUE];
    uint16_t owners[J_NOTES];
    uint8_t before[J_NOTES];
} journal_t;

typedef struct {
    uint8_t *seqnum, *seq_lock_cnt;
    uint16_t *tick;
    uint32_t seq_start, seq_end;
    uint8_t *note_state, *note_before, *note_kind, *note_aux;
    uint16_t *note_word;
} j_os_t;

extern j_os_t *jos;
extern uint16_t producer_epoch;
uint8_t *os_lin(uint32_t lin);
uint16_t os_sync_epoch(void);

uint32_t j_linear(uint16_t off, uint16_t seg);
void j_init(journal_t *j);
void j_clear(journal_t *j);
int j_queue(journal_t *j, const j_record_t *r, uint16_t epoch);
void j_key(journal_t *j);
void j_idle(journal_t *j);
int j_undo(journal_t *j);
void j_run(journal_t *j, int gate);
void j_before_note(journal_t *j, uint8_t note);
int j_live_note(journal_t *j, uint8_t note, uint8_t track, uint32_t lin);

#endif
