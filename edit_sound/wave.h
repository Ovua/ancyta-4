#ifndef ANCYTA_WAVE_H
#define ANCYTA_WAVE_H

#include <stdint.h>

#define WAVE_COLS       236
#define WAVE_NSAMP      0x800
#define WAVE_MAXSTEP    8
#define WAVE_REVN       32
#define LCD_ROW_BYTES   30

#define PGM_NOTES       0x3E
#define NOTE_SIZE       24
#define NOTE_SOUND      0
#define NOTE_ATTACK     0x0B
#define NOTE_DECAY      0x0C
#define NOTE_DECAYMODE  0x0D

enum { HSEL_FADEIN, HSEL_FADEOUT, HSEL_REVERSE, HSEL_ZOOM };

typedef enum {
    WK_ORIGINAL, WK_DISPATCH, WK_HELP, WK_FIELD, WK_DRAW, WK_ZOOM, WK_MAIN, WK_REPROCESS
} WAVKEYRES;

typedef struct {
    uint32_t addr, length;
    uint32_t start, end;
    int stereo;
    int sndpresent, busy, waveformpend, logoflag, menuopen;
    int field, diggrp, autochop, abort;
    int zoomlvl;
    int linestx, lineendx;
    uint32_t vwst, vwlen;
    uint8_t level[WAVE_COLS][2];
    int colsdone;
    int16_t vmin, vmax;
    int sndidx;
    const char *name;
    uint8_t *lcd;
} WAVED;

typedef struct {
    char name[16];
    uint32_t addr, length, a, b;
} REVENT;

typedef struct {
    uint8_t used[WAVE_REVN];
    uint8_t oldest;
    REVENT e[WAVE_REVN];
} REVTAB;

extern int16_t wavlbuf[WAVE_NSAMP];
extern int16_t wavrbuf[WAVE_NSAMP];
extern const uint16_t envelopems[101];
extern uint8_t *pgmnotes;
extern volatile uint8_t osdmalock;
extern volatile uint8_t ostransport, ostransportflags;
extern volatile uint16_t ostick;

void osdma(uint32_t addr, int16_t *buf, unsigned count, int read);
void osedpoll(WAVED *ed);
void oschar(int x, int y, char c);
void osvoicesrelease(void);
int osvoicessounding(void);
int osdsptake(void);
void osdsprelease(void);
void osdsptovoices(void);
int osedflushdigs(WAVED *ed);
int osedfirstgrp(WAVED *ed);
void osedfield(WAVED *ed);

int wavproc(WAVED *ed);
uint8_t wavlvl(int16_t v);
uint32_t wavenvsmps(uint8_t v);
int wavfades(WAVED *ed, uint32_t *fin, uint32_t *fout);
void wavsetnotes(WAVED *ed, int offset, uint8_t v);
int wavrevfind(const WAVED *ed, const REVTAB *t);
void wavrevadd(const WAVED *ed, REVTAB *t, uint32_t a, uint32_t b);
int wavrev(WAVED *ed, uint32_t a, uint32_t b);
WAVKEYRES wavkey(WAVED *ed, REVTAB *t, int key);
void wavhelpsoft(WAVED *ed);
WAVKEYRES wavhelpfade(WAVED *ed);
void wavovl(WAVED *ed, const REVTAB *t);
void wavprvfades(int edact, uint8_t sound, uint8_t *voice);

#endif
