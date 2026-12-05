#ifndef ANCYTA_LPF_H
#define ANCYTA_LPF_H

#include <stdint.h>

#define NOTE_FIRST  35
#define NOTE_LAST   98
#define NOTE_REC    0x18
#define PROGRAMS    24

enum { AP_BANKA = 99, AP_BANKB, AP_BANKC, AP_BANKD, AP_ALLPADS, AP_ALLPGMS };

typedef struct {
    uint8_t apply;
    uint8_t note;
} LPFPG;

uint8_t ospgmnum(void);
uint8_t oscurnote(void);
int ospadnote(int pad);
uint8_t *ospgmnotes(int pgm);
uint8_t *oscurpgmnotes(void);
void osdrwat(int row, int col, const char *s);
void osdrwnum(int row, int col, int value);
void osfldnum(int row, int col, const char *label, uint8_t *value, int min, int max);

void lpftitle(LPFPG *p);
void lpfaplshow(LPFPG *p);
int lpfparoff(int field);
void lpfedit(const LPFPG *p, int field, uint8_t value);

#endif
