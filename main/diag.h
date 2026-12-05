#ifndef ANCYTA_DIAG_H
#define ANCYTA_DIAG_H
#include <stdint.h>

#define K_BACK 0x75
#define K_F1 0x78
#define K_F2 0x79
#define K_F3 0x7A
#define K_PAD 0x44

typedef struct {
    uint8_t *seqsta, *transport, *seqlock, *recarm, *pad;
    uint16_t *sramunits, *heapoff, *heapseg, *topoff, *topseg, *leds;
} DIAGOS;

typedef struct {
    uint16_t pattern, phase, cycle, errors, size, buf, loop;
    uint32_t addr;
    int mismatch;
    uint32_t failaddr;
    uint16_t expected, read;
} SRAMTST;

extern DIAGOS *dos;
void osclear(const char *title);
void ostxt(int row, const char *s);
void ostxtmore(const char *s);
uint16_t oskey(void);
int oskeypeek(void);
void oswaittick(void);
uint32_t ossramfree(void);
uint32_t ossoundsld(void);
void osvoicesrelease(void);
int osdspgrab(void);
void osdsprelease(void);
void osled(int id, int on);
uint16_t *osseg(uint16_t seg);
int ossmpdma(uint16_t buf, uint32_t addr, int tocpu);
void osdmaoff(void);

int diagkey(int key);
void diagrun(void);
uint16_t cpupat(int p, uint16_t seg, uint16_t off);
int cpuramtst(void);
void keytst(void);
void ledtst(void);
uint16_t srampat(const SRAMTST *t, uint16_t di);
int sramtst(void);

#endif
