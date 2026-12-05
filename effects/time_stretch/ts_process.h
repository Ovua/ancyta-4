#ifndef ANCYTA_TS_PROCESS_H
#define ANCYTA_TS_PROCESS_H
#include <stdint.h>

#define TS_E_NAME 0xFFF8
#define TS_E_ALLOC 0xFFF9
#define TS_E_MEM 0xFFFA
#define TS_E_BUSY 0xFFFB
#define TS_E_NOSOUND 0xFFFC
#define TS_E_RANGE 0xFFFD
#define TS_E_BPM 0xFFFE

typedef struct {
    int present, busy, stereo;
    uint32_t addr, roff, start, end;
    const char *name;
    uint8_t loopmode, tune;
} TSSRC;

typedef struct {
    int from, to, quality, mode;
    uint32_t pitch;
    int makecur;
} TSREQ;

int ostsbusy(void);
int ostsdsptake(void);
void ostsdsprelease(void);
uint32_t ostsfree(void);
int ostsnm(const char *src, char out[17]);
int ostsnew(const char *name, uint32_t len, int stereo, uint32_t *addr);
void ostsfreeslot(int slot);
void ostsdma(uint32_t addr, int16_t *buf, unsigned n, int read);
int ostspollabort(void);
void ostssetdesc(int slot, const TSSRC *src, uint32_t len);
int ostsmakecur(int slot, int to);

int tschk(int from, int to);
uint32_t tsrsmplen(uint32_t len, uint32_t p);
void tsrsmp(const int16_t *s, uint32_t nsrc, uint32_t pos, unsigned count, uint32_t p, int16_t *out);
int tsproc(const TSSRC *src, const TSREQ *rq, int *slot);

#endif
