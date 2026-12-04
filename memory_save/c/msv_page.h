#ifndef ANCYTA_MSV_PAGE_H
#define ANCYTA_MSV_PAGE_H
#include <stdint.h>

typedef struct {
    char name[16];
    int8_t tune;
    uint8_t stereo;
    uint32_t addr, start, end, frames;
    uint16_t loop;
} msv_sound_t;

typedef struct {
    int slot, tmp, tmpg, grade, confirm;
    const char *msg;
    int exit_key;
} msv_state_t;

int os_msv_key(void);
int os_msv_sounding(void);
void os_msv_stop(void);
void os_msv_play(int slot);
void os_msv_free(int slot);
msv_sound_t *os_msv_desc(int slot);
uint32_t os_msv_free_mem(void);
int os_msv_new(const char *name, uint32_t len, int stereo);
int os_msv_idle(void);
int os_msv_dsp_take(void);
int os_msv_seq_room(void);
void os_msv_compact(void);
void os_msv_dma(uint32_t a, int16_t *b, unsigned n, int read);
void os_msv_line(int row, const char *text);
void os_msv_title(const char *t);

typedef struct { uint32_t frames, out; int ch, tune, tune_after, L, M; } msv_calc_t;

msv_calc_t msv_calc(const msv_sound_t *s, int grade);
int msv_check(msv_state_t *st, const msv_sound_t *s, const msv_calc_t *c);
void msv_draw(const msv_state_t *st);
int msv_run(msv_state_t *st, int slot);
int msv_nav(int page, uint8_t *key, uint8_t *enter_flag);

#endif
