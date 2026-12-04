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
} lpf_page_t;

uint8_t os_program_number(void);
uint8_t os_current_note(void);
int os_pad_note(int pad);
uint8_t *os_program_notes(int program);
uint8_t *os_current_program_notes(void);
void os_draw_at(int row, int col, const char *s);
void os_draw_number(int row, int col, int value);
void os_field_number(int row, int col, const char *label, uint8_t *value, int min, int max);

void lpf_title(lpf_page_t *p);
void lpf_apply_show(lpf_page_t *p);
int lpf_param_offset(int field);
void lpf_edit(const lpf_page_t *p, int field, uint8_t value);

#endif
