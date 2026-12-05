#ifndef ANCYTA_REC_ARM_H
#define ANCYTA_REC_ARM_H
#include <stdint.h>

enum { ST_OFF = 0, ST_OPEN = 1, ST_WAIT = 2, ST_REC = 3, ST_BUSY = 6 };
enum { F_VRES = 1, F_SCAN = 2, F_DIRTY = 4, F_TAKEOK = 8, F_LATCH = 0x10, F_SAVED = 0x20, F_MUTED = 0x40, F_INMAIN = 0x80 };
enum { F2_NOTE = 1, F2_CANC = 2, F2_HOLD = 4, F2_GEO = 8 };
enum { F3_CNT = 1, F3_ERAS = 2, F3_SEEN = 4, F3_FOUND = 8, F3_POUT = 0x10, F3_PREQ = 0x20, F3_DROP = 0x40 };
enum { E_NONE, E_NOPAD, E_NOMEM, E_DIGIT, E_NOSLOT, E_LOOP, E_LONG, E_MISS };

#define WARM 100
#define LATE 8
#define RING 0x2400

typedef struct {
    uint8_t state, pad, fval, flags, f2, f3, err, olds;
    uint8_t pkt[5];
    uint32_t plin;
    char t0[8], t1[8];
    uint16_t tick, wst, lpos, ltick, pass, scan, pidx, ptick, ncnt, holdat;
    int16_t d;
    uint32_t n;
    uint16_t svrt, slot;
    uint8_t svpre;
    uint32_t svdesc[2];
} RECARM;

typedef struct { uint16_t bar, tick; uint8_t track; } NOTEPOS;

typedef struct {
    NOTEPOS last[64];
    NOTEPOS now;
} RECTAB;

typedef struct {
    uint8_t seqsta, transport, loopon, loopbar, trk, digital, monitor, prerec, threshold, nssta, stereo;
    uint16_t rectm, tick, tcpos, tcs, tc2g;
    uint8_t tcwin;
    uint32_t loopst, loopend;
    uint16_t bar, btick;
    uint16_t seqfreehi, seqfreelo;
    uint8_t seqbusy, seqlock;
} OSSTA;

extern OSSTA *os;
extern int16_t *osring;
int ospadnote(int pad);
uint8_t *ospadvoice(int pad);
void osnoteev(const uint8_t pkt[5]);
uint16_t ostmpotenths(void);
uint16_t osdmaidx(void);
uint32_t osfreesmps(void);
int osallocsnd(const char *name, uint32_t len, int stereo);
void osfreesnd(int slot);
void osinopen(int on);
int osdspfree(void);
void oswakemain(void);
void ostransportleds(void);
void ossndkeep(int slot, uint32_t end);
void osnsgeo(RECARM *r);
void osnsst(RECARM *r, uint16_t idx);
void osnstick(void);
void osnsfinish(void);
void osredrawfld(void);
uint16_t osrectmmax(void);
int osnotewritten(uint8_t note, uint32_t *lin);

void rabldtxt(RECARM *r);
int rathrscan(const RECARM *r, uint16_t to, int16_t threshold);
int16_t racalcd(void);
uint32_t raticks2frames(uint16_t ticks, uint16_t tenths);
int racalctake(RECARM *r, uint16_t ticks, uint16_t *rectm);
void raeng(RECARM *r, RECTAB *tb);
int raersdec(RECARM *r, RECTAB *tb, uint32_t lin, uint8_t note, uint8_t trk, uint8_t vel, uint8_t var);
void rafldchange(RECARM *r);
int raarm(RECARM *r);
void rapoll(RECARM *r, RECTAB *tb);
void racncl(RECARM *r);
void ramainexit(RECARM *r, RECTAB *tb);
int ravoicersv(const RECARM *r, int voice);
void rabldnm(int n, char out[17]);

#endif
