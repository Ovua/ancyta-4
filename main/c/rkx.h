#ifndef ANCYTA_RKX_H
#define ANCYTA_RKX_H
#include <stdint.h>
#include "../../other/c/settings.h"
#include "../../mixer/c/delay_tempo.h"

typedef struct {
    uint8_t kq[8], kqn, kqi;
    uint8_t navpg;
    uint8_t apply_to;
    uint8_t reloc;
    char fxret;
    uint16_t last_tempo;
    uint32_t last_fx;
} rkx_t;

typedef struct {
    uint8_t on, vol[3], pan[3];
    uint16_t time[3];
    uint8_t fdbk[3];
} fx_data_t;

extern volatile uint8_t os_key, os_page, os_field;
extern uint8_t os_par[6];
uint8_t *os_program_notes(int program);
int os_pad_note(int pad);
int os_sound_count(void);
fx_data_t *os_fx_data(uint32_t *id);
void os_fx_send(fx_data_t *fx);
uint16_t os_tempo_raw(uint16_t *factor);
void os_print(const char *s);

uint8_t rkx_getkey(rkx_t *r);
int rkx_navfix(rkx_t *r, uint8_t *key);
void rkx_softkeys(const char *const labels[4], char out[41]);
int rkx_main_key(rkx_t *r, const ancyta_settings_t *s, int key);
const char *rkx_clean_text(int clean, int which);
int rkx_counter_col(int clean, int on_main, int which);
void rkx_group_write(int group, int program, int offset, uint16_t value, int size);
void rkx_filter_reset(int apply_to, int program, int note);
int rkx_tempo(void);
void rkx_fxsync(rkx_t *r, const uint8_t par[6]);
void rkx_fx_save(uint8_t par[6], const int dl[3], int sync, rkx_t *r);
void rkx_preset(int preset, int dl[3], int *sync);
int rkx_ok_key(int key);
int rkx_step_key(rkx_t *r, int key);
void rkx_mixbar(uint8_t *fb, const uint8_t bar[270]);

#endif
