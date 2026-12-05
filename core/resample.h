#ifndef ANCYTA_RESAMPLE_H
#define ANCYTA_RESAMPLE_H
#include <stdint.h>

enum { RF_SOUND, RF_RATE, RF_BITS, RF_PRESET, RF_MODE };
enum { RP_MPC3000, RP_S950, RP_SP1200, RP_CUSTOM };
enum { RM_SETTING, RM_HIFI };

#define RS_FULL 44100u
#define RS_MIN 10000u
#define RS_BLOCK 0x400

typedef struct {
    uint16_t rate, bits, mode, field;
    uint16_t entry, digits;
    uint16_t pending, error, lasttick;
    int16_t preview;
    int16_t processed;
    uint16_t aborted, cursnd, exitcode, requested, progress;
} RSPG;

typedef struct {
    uint16_t phase;
    int16_t held;
} RSHOLD;

typedef struct {
    const int16_t (*coef)[5];
    int stages;
    int16_t st[2][7][4];
} RSFLT;

extern const int16_t s950coef[3][5];
extern const int16_t sp1200coef[4][5];

uint16_t ostick(void);
uint16_t oswheelcnt(void);
int ossndcnt(void);
int ossndnxt(int cur, int dir);
const char *ossndnm(int idx);
int osselsnd(int idx);
int osvoicesbusy(void);
void osprvst(int sound);
void osprvstop(int sound);
int ostransportbusy(void);
int osproc(RSPG *p);
int ospgrelease(void);
int ospadsnd(int pad);
void osdrwtxt(int x, int y, const char *s);
void osdrwbox(int x, int y, int w, int h);
void osdrwerror(int code);
void osflush(void);
int osisstereo(void);
uint32_t ossndlen(void);
void osblkrd(uint32_t pos, uint16_t n, int16_t *l, int16_t *r);
void osblkwr(uint32_t pos, uint16_t n, const int16_t *l, const int16_t *r);
int osprogress(void);

int rspreidx(const RSPG *p);
void rssetpre(RSPG *p, int i);
void rspginit(RSPG *p, int sound);
int rskey(RSPG *p, int key);
void rsdrw(const RSPG *p);
int rsok(const RSPG *p);
void rsholdinit(RSHOLD *h, const RSPG *p);
void rshold(RSHOLD *h, const RSPG *p, int16_t *s, uint16_t n);
void rsfltinit(RSFLT *f, const RSPG *p);
void rsflt(RSFLT *f, int ch, int16_t *s, uint16_t n);
void rsrun(RSPG *p);

#endif
