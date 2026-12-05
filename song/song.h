#ifndef ANCYTA_SONG_H
#define ANCYTA_SONG_H

#include <stdint.h>

#define T_SEQ       98          /* the rendered song plays from here */
#define D_SEQ       99          /* song data is kept in its track names */
#define MAXS        97
#define MAXI        160
#define MAXSONG     20
#define NAMEL       12
#define MAXF        250
#define MAXDEP      8
#define MAXBAR      999
#define NTRK        99
#define BLOBMAX     (99 * 12)
#define SONGFLAG    0x80

typedef struct {
    uint8_t container, seq;
    uint16_t bar;
    uint8_t reps;
} SONGBLK;

typedef struct {
    uint8_t seq, reps;
    uint16_t bar;
} FLAT;

typedef struct {
    SONGBLK items[MAXI];
    FLAT flat[MAXF];
    uint8_t fal[MAXF];
    uint8_t own[1000];
    uint16_t tsa[1000];
    uint16_t tmpts[1000];
    char snames[MAXSONG][NAMEL];
    uint8_t sloop[MAXSONG];
    uint8_t blob[BLOBMAX + 2];
    char cbuf[NTRK * 16 + 1];
    char saved[NTRK * 16];
    uint8_t rows[MAXS + 1];
    uint16_t clen[100];
    uint8_t hasc[100];
    uint16_t seqlen[100];
    uint16_t seqts[100];
    unsigned nflat;
    uint8_t song, cur, stk[MAXDEP], nstk, sel, tsel, emode, efld, edig;
    uint16_t vbar, bpb;
    uint8_t vrow, nrows, experr, deepf, sempty, stale, pend, loaded, prevseq, playreq, gmode, savok;
    uint8_t nmode, sdirty, addnew, addprev, active, inkey, recrej;
    uint16_t edval, lastnow;
    char names[100][16];
    const char *msg;
} SONGST;

int osldseq(int seq);
void osunloadplayer(void);
void osselseq(int seq);
int oscurseq(void);
void osseqnm(int seq, int track, char out[17]);
void ossetseqnm(int seq, int track, const char *name);
int oscopyseq(int from, int to);
void osdeleteseq(int seq);
int osinsertbars(int count, int num, int den);
void osreloadplayer(void);
void osdeletebars(int from, int to);
int oscopyevents(int src, int lastbar, int copies, int destbar, int destseq);
int oscreateseq(int seq);
int ostransportidle(void);
int ostsevents(uint8_t *buf, unsigned max);
void songsetloop(SONGST *s);

uint16_t songseqcl(const SONGST *s, int seq);
uint16_t songitlen(const SONGST *s, const SONGBLK *b);
uint16_t songitend(const SONGST *s, const SONGBLK *b);
void songcalcl(SONGST *s);
uint16_t songcontlen(const SONGST *s, int c);
int songcontains(const SONGST *s, int x, int c);
int songexpand(SONGST *s, int c, uint16_t origin, int depth);
void songlens(SONGST *s);
int songlen(SONGST *s, uint16_t *len);
void songbuildrows(SONGST *s);
int songrowof(const SONGST *s, int seq);
SONGBLK *songsel(SONGST *s);
void songtsscan(SONGST *s, const uint8_t *ev, unsigned n, unsigned bars);
void songmkts(SONGST *s, uint16_t len);
int songrender(SONGST *s);
unsigned songmkblob(SONGST *s);
void songenc(SONGST *s, unsigned n);
void songdec(SONGST *s);
void songsv(SONGST *s);
void songclear(SONGST *s);
void songld(SONGST *s);
void songsanity(SONGST *s);

extern uint8_t songfb[64 * 30];
extern const uint8_t songfont[96 * 7];
extern volatile uint16_t ostmpotenths;
uint16_t songnowbar(void);
void oslcdgraphic(int first);
void oslcdtxt(void);
int osgetkey(void);
void osplayst(void);
void osstoprec(void);
uint8_t ostransportsta(void);
uint8_t ostransportflagsnow(void);

void songdrw(SONGST *s);
void songfixview(SONGST *s);
int songnowview(SONGST *s);
void songfillnames(SONGST *s);
void songfill1(SONGST *s, int seq);
void songpg(SONGST *s);

#endif
