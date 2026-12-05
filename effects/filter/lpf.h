#ifndef ANCYTA_LPF_H
#define ANCYTA_LPF_H
#include <stdint.h>

enum { AP_BANK_A = 99, AP_BANK_B, AP_BANK_C, AP_BANK_D, AP_ALL_PADS, AP_ALL_PGMS };

#define NOTE_FIRST 35
#define NOTE_LAST 98
#define NOTE_REC 0x18
#define PROGRAMS 24

typedef struct {
    uint8_t apply;
    uint8_t note;
} LPFPG;

uint8_t ospgmnum(void);
uint8_t oscurnote(void);
int ospadnote(int pad);
uint8_t *ospgmnotes(int program);
uint8_t *oscurpgmnotes(void);
void osdrwat(int row, int col, const char *s);
void osdrwnum(int row, int col, int value);
void osfldnum(int row, int col, const char *label, uint8_t *value, int min, int max);

void lpftitle(LPFPG *p);
void lpfaplshow(LPFPG *p);
int lpfparoff(int field);
void lpfedit(const LPFPG *p, int field, uint8_t value);

#endif
