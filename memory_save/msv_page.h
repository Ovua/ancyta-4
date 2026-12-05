#ifndef ANCYTA_MSV_PAGE_H
#define ANCYTA_MSV_PAGE_H
#include <stdint.h>

typedef struct {
    char name[16];
    int8_t tune;
    uint8_t stereo;
    uint32_t addr, start, end, frames;
    uint16_t loop;
} MSVSND;

typedef struct {
    int slot, tmp, tmpg, grade, confirm;
    const char *msg;
    int exitkey;
} MSVSTA;

int osmsvkey(void);
int osmsvsounding(void);
void osmsvstop(void);
void osmsvplay(int slot);
void osmsvfree(int slot);
MSVSND *osmsvdesc(int slot);
uint32_t osmsvfreemem(void);
int osmsvnew(const char *name, uint32_t len, int stereo);
int osmsvidle(void);
int osmsvdsptake(void);
int osmsvseqroom(void);
void osmsvcompact(void);
void osmsvdma(uint32_t a, int16_t *b, unsigned n, int read);
void osmsvline(int row, const char *text);
void osmsvtitle(const char *t);

typedef struct { uint32_t frames, out; int ch, tune, tuneafter, L, M; } MSVCALC;

MSVCALC msvcalc(const MSVSND *s, int grade);
int msvchk(MSVSTA *st, const MSVSND *s, const MSVCALC *c);
void msvdrw(const MSVSTA *st);
int msvrun(MSVSTA *st, int slot);
int msvnav(int page, uint8_t *key, uint8_t *enterflag);

#endif
