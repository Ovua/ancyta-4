#ifndef ANCYTA_TS_PROCESS_H
#define ANCYTA_TS_PROCESS_H

#include <stdint.h>

#define TS_ENAME    0xFFF8
#define TS_EALLOC   0xFFF9
#define TS_EMEM     0xFFFA
#define TS_EBUSY    0xFFFB
#define TS_ENOSND   0xFFFC
#define TS_ERANGE   0xFFFD
#define TS_EBPM     0xFFFE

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
