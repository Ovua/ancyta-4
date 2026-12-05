#ifndef ANCYTA_RKX_H
#define ANCYTA_RKX_H
#include <stdint.h>
#include "../other/settings.h"
#include "../mixer/delay_tempo.h"

typedef struct {
    uint8_t kq[8], kqn, kqi;
    uint8_t navpg;
    uint8_t aplto;
    uint8_t reloc;
    char fxret;
    uint16_t lasttmpo;
    uint32_t lastfx;
} RKX;

typedef struct {
    uint8_t on, vol[3], pan[3];
    uint16_t time[3];
    uint8_t fdbk[3];
} FXDATA;

extern volatile uint8_t oskey, ospg, osfld;
extern uint8_t ospar[6];
uint8_t *ospgmnotes(int program);
int ospadnote(int pad);
int ossndcnt(void);
FXDATA *osfxdata(uint32_t *id);
void osfxsend(FXDATA *fx);
uint16_t ostmporaw(uint16_t *factor);
void osprint(const char *s);

uint8_t rkxgetkey(RKX *r);
int rkxnavfix(RKX *r, uint8_t *key);
void rkxsoftkeys(const char *const labels[4], char out[41]);
int rkxmainkey(RKX *r, const ANCYTASETS *s, int key);
const char *rkxclntxt(int clean, int which);
int rkxcntrcol(int clean, int onmain, int which);
void rkxgrpwr(int group, int program, int offset, uint16_t value, int size);
void rkxfltrst(int aplto, int program, int note);
int rkxtmpo(void);
void rkxfxsync(RKX *r, const uint8_t par[6]);
void rkxfxsv(uint8_t par[6], const int dl[3], int sync, RKX *r);
void rkxpre(int preset, int dl[3], int *sync);
int rkxokkey(int key);
int rkxstepkey(RKX *r, int key);
void rkxmixbar(uint8_t *fb, const uint8_t bar[270]);

#endif
