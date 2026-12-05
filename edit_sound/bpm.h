#ifndef ANCYTA_BPM_H
#define ANCYTA_BPM_H
#include <stdint.h>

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

typedef struct {
    int16_t request, manual, zoom, scankey;
    int16_t page, field, digits, draft;
    int16_t count, status, pending, approx, beats, tbpm;
    uint16_t desc;
    uint32_t viewst, viewlen, length, start, end;
    uint32_t position;
    uint16_t block, shortsec, shortfrac, channel;
    int8_t pitch;
} BPMED;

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
void osscankey(BPMED *e);
int edtext(int x, int y, const char *s);
int edint(int x, int y, unsigned v);
unsigned fxbpmadj(unsigned b, int8_t pitch);
void edcommit(BPMED *e);
void edzoomreset(BPMED *e);
void edredraw(BPMED *e);
void edfastbpm(BPMED *e);
void edclear(void);
void edbox(int x, int y, int w, int h);
void edsoftkeys(const char *const keys[4]);
void edflush(void);

void bpmclear(BPMED *e);
int bpmvisible(const BPMED *e);
void bpmbegin(BPMED *e);
void bpmblock(BPMED *e);
void bpmfinish(BPMED *e);
void bpmwindow(BPMED *e);
void bpmdraw(const BPMED *e);
void bpmsave(uint16_t entry);
void bpmload(BPMED *e, uint16_t entry);
void bpmset(BPMED *e, int v);
void bpmstep(BPMED *e, int step);
void bpmcommit(BPMED *e);
int bpmrequest(BPMED *e);

enum { TK_WAIT, TK_REFRESH, TK_BACK, TK_LEAVE };
void tempocalc(BPMED *e);
int tempoopen(BPMED *e);
int tempokey(BPMED *e, int key);
void tempodraw(const BPMED *e);

#endif
