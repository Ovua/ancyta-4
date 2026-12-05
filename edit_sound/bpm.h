#ifndef ANCYTA_BPM_H
#define ANCYTA_BPM_H
#include <stdint.h>
#include "editor.h"

#define BPM_NMAX    1000
#define BPM_NCAND   64
#define BPM_VOTES   4

typedef struct {
    uint32_t rank, total;
    uint16_t match, offset;
} BPMCAND;

/* work area at A2AE:1000, shared with the analysis routines of the base */
typedef struct {
    uint8_t feat[BPM_NMAX];
    uint8_t act[BPM_NMAX];
    uint8_t gap0[0x30];
    BPMCAND cand[BPM_NCAND];
    uint8_t gap1[0x500];
    uint16_t active, n, lag, pass, hits;
    uint16_t gap2[3];
    uint16_t max, thr, gap3, test, exact;
    union {
        uint32_t sum;
        int16_t dc[2];
        uint16_t peak;
    } s;
    uint16_t gap4;
    uint32_t norm;
    uint16_t layer, period;
    uint32_t score, primary, total;
    uint16_t match, offset;
    uint32_t best, bestprim;
    uint16_t bestmatch, bestoff;
    uint16_t rtest;
    uint32_t rscore, rbest;
    uint16_t rlag, rmatch, rdist;
    uint8_t gap5[0x3AC];
    uint8_t savefeat[BPM_NMAX];
    uint8_t saveact[BPM_NMAX];
    uint16_t wtotal, wpos;
    uint8_t votes[BPM_VOTES];
    uint16_t nvotes, wlen;
    uint8_t gap7[0x24];
    uint8_t cross[BPM_NMAX];
} BPMWORK;


extern BPMWORK *bw;
extern uint8_t *bpmcache;
extern const int16_t *bpmsmp;

void bpmbase(void);
uint16_t bpmbaseact(void);
void bpmbasehits(void);
void bpmbaselayer(void);
int bpmbaseok(void);
uint16_t bpmbasetempo(uint16_t bpm);
uint32_t bpmbaseprior(uint32_t score, uint16_t lag);
void osscankey(EDST *e);
unsigned fxbpmadj(unsigned b, int8_t pitch);
void edfastbpm(EDST *e);

void bpmclear(EDST *e);
int bpmvisible(const EDST *e);
void bpmbegin(EDST *e);
void bpmblock(EDST *e);
void bpmfinish(EDST *e);
void bpmwindow(EDST *e);
void bpmdraw(const EDST *e);
void bpmsave(uint16_t entry);
void bpmload(EDST *e, uint16_t entry);
void bpmset(EDST *e, int v);
void bpmstep(EDST *e, int step);
void bpmcommit(EDST *e);
int bpmrequest(EDST *e);

enum { TK_WAIT, TK_REFRESH, TK_BACK, TK_LEAVE };
void tempocalc(EDST *e);
int tempoopen(EDST *e);
int tempokey(EDST *e, int key);
void tempodraw(const EDST *e);

#endif
