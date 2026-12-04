#ifndef ANCYTA_FX_PAGES_H
#define ANCYTA_FX_PAGES_H
#include <stdint.h>

enum { FX_REVERB, FX_EQ, FX_TS };
enum { FMT_NUM, FMT_DB, FMT_LOW, FMT_MID, FMT_Q, FMT_HIGH, FMT_QUALITY };

typedef struct { const char *label; int x, y, min, max, value, fmt, vx; } fx_field_t;

typedef struct {
    int present, busy, stereo;
    uint32_t start, end, addr, roff;
    uint16_t desc;
    const char *name;
    int8_t pitch;
    uint8_t tap_bpm;
    uint16_t keep_arg;
} fx_sound_t;

typedef struct {
    int kind, fsel, nfld;
    fx_field_t *ftab;
    const char *msg;
    int pct;
    int tslot;
    uint8_t tpv, tcl, dirty, full, pk, tsdg;
    uint32_t in_len, out_len, alloc_len, pos;
    uint32_t src, src_r, dst;
    uint8_t sst, ost;
    int slot;
    char name[20];
} fx_page_t;

extern fx_field_t fx_reverb_fields[5];
extern fx_field_t fx_ts_fields[3];

int os_fx_key(void);
int os_voices_sounding(void);
void os_voices_release(void);
void os_play_slot(int slot);
void os_free_slot(int slot);
int os_new_sound(const char *name, uint32_t len, int stereo);
uint32_t os_slot_addr(int slot);
void os_slot_set(int slot, const fx_sound_t *src, uint32_t len);
uint32_t os_free_samples(void);
int os_dsp_take(void);
void os_dsp_to_voices(void);
void os_dsp_release(void);
int os_work_claim(void);
void os_work_release(void);
int os_mode_key(uint8_t k);
int os_rename_keep(int slot, uint16_t arg);
void os_fx_dma(uint32_t addr, int16_t *buf, unsigned n, int read);
int os_name_free(const char *src, const char cc[2], char out[17]);
void os_draw_clear(void);
void os_draw_char(int x, int y, char c);
void os_draw_key(int x, int y, int w, int h);
void os_draw_flush(void);
uint8_t *os_fb(void);
int os_ts_process(fx_page_t *p, const fx_sound_t *s, uint32_t pitch);
uint8_t os_fx_audio_busy(void);
extern volatile uint8_t os_dma_lock;

void fx_page_run(fx_page_t *p, fx_sound_t *s, int kind);
void fx_process(fx_page_t *p, fx_sound_t *s);
int fx_keep(fx_page_t *p, fx_sound_t *s);
void fx_preview(fx_page_t *p, fx_sound_t *s);
void fx_freetmp(fx_page_t *p);
int fx_getkey(fx_page_t *p);
int fx_text(int x, int y, const char *s);
void fx_inv(int x, int y, int w, int h);
const char *fx_num(int v, int db, char *b);
void fx_eq_page(fx_page_t *p, fx_sound_t *s);
void fx_eq_apply(const int16_t *l, const int16_t *r, uint32_t n, int16_t *ol, int16_t *orr);
uint32_t fx_pitch(int8_t t);
unsigned fx_bpm_adj(unsigned bpm, int8_t pitch);
const char *fx_ts_message(uint16_t code);
int fx_rec_stop(uint16_t key, int recording, uint16_t *len_tenths, uint16_t now_ticks, uint16_t *saved, uint8_t *flag);

#endif
