#ifndef ANCYTA_FX_PAGES_H
#define ANCYTA_FX_PAGES_H

#include <stdint.h>

enum { FX_REVERB, FX_EQ, FX_TS };
enum { FMT_NUM, FMT_DB, FMT_LOW, FMT_MID, FMT_Q, FMT_HIGH, FMT_QUALITY };

typedef struct {
    const char *label;
    int x, y, min, max, value, fmt, vx;
} FXFLD;

typedef struct {
    int present, busy, stereo;
    uint32_t start, end, addr, roff;
    uint16_t desc;
    const char *name;
    int8_t pitch;
    uint8_t tapbpm;
    uint16_t keeparg;
} FXSND;

typedef struct {
    int kind, fsel, nfld;
    FXFLD *ftab;
    const char *msg;
    int pct;
    int tslot;
    uint8_t tpv, tcl, dirty, full, pk, tsdg;
    uint32_t inlen, outlen, alloclen, pos;
    uint32_t src, srcr, dst;
    uint8_t sst, ost;
    int slot;
    char name[20];
} FXPG;

extern FXFLD fxrvbfields[5];
extern FXFLD fxtsfields[3];

int osfxkey(void);
int osvoicessounding(void);
void osvoicesrelease(void);
void osplayslot(int slot);
void osfreeslot(int slot);
int osnewsnd(const char *name, uint32_t len, int stereo);
uint32_t osslotaddr(int slot);
void osslotset(int slot, const FXSND *src, uint32_t len);
uint32_t osfreesmps(void);
int osdsptake(void);
void osdsptovoices(void);
void osdsprelease(void);
int osworkclaim(void);
void osworkrelease(void);
int osmodekey(uint8_t k);
int osrenamekeep(int slot, uint16_t arg);
void osfxdma(uint32_t addr, int16_t *buf, unsigned n, int read);
int osnmfree(const char *src, const char cc[2], char out[17]);
void osdrwclear(void);
void osdrwchar(int x, int y, char c);
void osdrwkey(int x, int y, int w, int h);
void osdrwflush(void);
uint8_t *osfb(void);
int ostsproc(FXPG *p, const FXSND *s, uint32_t pitch);
uint8_t osfxaudiobusy(void);
extern volatile uint8_t osdmalock;

void fxpgrun(FXPG *p, FXSND *s, int kind);
void fxproc(FXPG *p, FXSND *s);
int fxkeep(FXPG *p, FXSND *s);
void fxprv(FXPG *p, FXSND *s);
void fxfreetmp(FXPG *p);
int fxgetkey(FXPG *p);
int fxtxt(int x, int y, const char *s);
void fxinv(int x, int y, int w, int h);
const char *fxnum(int v, int db, char *b);
void fxeqpg(FXPG *p, FXSND *s);
void fxeqapl(const int16_t *l, const int16_t *r, uint32_t n, int16_t *ol, int16_t *orr);
uint32_t fxpit(int8_t t);
unsigned fxbpmadj(unsigned bpm, int8_t pitch);
const char *fxtsmsg(uint16_t code);
int fxrecstop(uint16_t key, int recording, uint16_t *lentenths, uint16_t nowticks, uint16_t *saved, uint8_t *flag);

#endif
