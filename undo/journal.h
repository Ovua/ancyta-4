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
} JREC;

typedef struct {
    uint8_t state, seq, note, track;
    uint16_t id, parent;
    uint32_t alias[J_ALIASES];
    uint8_t ev[EV_LEN];
    uint8_t before[EV_LEN];
    uint8_t hasbefore, nxtalias;
} JENT;

typedef struct {
    uint16_t id;
    uint32_t addr;
    uint8_t ev[EV_LEN];
    uint8_t valid;
} JOLD;

typedef struct {
    uint16_t native, active, valid, nextid;
    uint16_t qhead, qtail, qover, requests, notice, noticetime;
    uint16_t jslot, jseq, lock, epoch, keyep, requestseq;
    uint8_t lifetime;
    JENT journal[J_ENTRIES];
    JOLD oldmap[J_NOTES];
    uint16_t pending[J_NOTES];
    JREC queue[J_QUEUE];
    uint16_t qepoch[J_QUEUE];
    uint16_t owners[J_NOTES];
    uint8_t before[J_NOTES];
} JRN;

typedef struct {
    uint8_t *seqnum, *seqlockcnt;
    uint16_t *tick;
    uint32_t seqst, seqend;
    uint8_t *notesta, *notebefore, *notekind, *noteaux;
    uint16_t *noteword;
} JOS;

extern JOS *jos;
extern uint16_t producerep;
uint8_t *oslin(uint32_t lin);
uint16_t ossyncep(void);

uint32_t jlinear(uint16_t off, uint16_t seg);
void jinit(JRN *j);
void jclear(JRN *j);
int jqueue(JRN *j, const JREC *r, uint16_t epoch);
void jkey(JRN *j);
void jidle(JRN *j);
int jundo(JRN *j);
void jrun(JRN *j, int gate);
void jbeforenote(JRN *j, uint8_t note);
int jlivenote(JRN *j, uint8_t note, uint8_t track, uint32_t lin);

#endif
