#ifndef ANCYTA_WAVE_H
#define ANCYTA_WAVE_H
#include <stdint.h>

#define WAVE_COLS 236
#define WAVE_NSAMP 0x800
#define WAVE_MAXSTEP 8
#define WAVE_REVN 32
#define WAVE_ROW_BYTES 30

enum { HSEL_FADE_IN, HSEL_FADE_OUT, HSEL_REVERSE, HSEL_ZOOM };
enum { NOTE_SOUND = 0, NOTE_ATTACK = 0x0B, NOTE_DECAY = 0x0C, NOTE_DECAY_MODE = 0x0D, NOTE_SIZE = 24 };

typedef enum { WK_ORIGINAL, WK_DISPATCH, WK_HELP, WK_FIELD, WK_DRAW, WK_ZOOM, WK_MAIN, WK_REPROCESS } wave_key_result_t;

typedef struct {
    uint32_t addr;
    uint32_t length;
    uint32_t start;
    uint32_t end;
    int stereo;
    int sound_present;
    int busy;
    int waveform_pending;
    int logo_flag;
    int menu_open;
    int field;
    int digit_group;
    int auto_chop;
    int abort;
    int zoom_level;
    int line_start_x;
    int line_end_x;
    uint32_t view_start;
    uint32_t view_len;
    uint8_t level[WAVE_COLS][2];
    int cols_done;
    int16_t vmin, vmax;
    int sound_index;
    const char *name;
    uint8_t *lcd;
} wave_editor_t;

typedef struct {
    uint8_t used[WAVE_REVN];
    uint8_t oldest;
    struct { char name[16]; uint32_t addr, length, a, b; } e[WAVE_REVN];
} reverse_table_t;

extern int16_t wave_lbuf[WAVE_NSAMP];
extern int16_t wave_rbuf[WAVE_NSAMP];
extern const uint16_t envelope_ms[101];
extern uint8_t *program_notes;
extern volatile uint8_t os_dma_lock;
extern volatile uint8_t os_transport, os_transport_flags;
extern volatile uint16_t os_tick;

void os_dma(uint32_t addr, int16_t *buf, unsigned count, int read);
void os_editor_poll(wave_editor_t *ed);
void os_char(int x, int y, char c);
void os_voices_release(void);
int os_voices_sounding(void);
int os_dsp_take(void);
void os_dsp_release(void);
void os_dsp_to_voices(void);
int os_editor_flush_digits(wave_editor_t *ed);
int os_editor_first_group(wave_editor_t *ed);

int wave_process(wave_editor_t *ed);
uint8_t wave_level(int16_t v);
uint32_t wave_env_samples(uint8_t v);
int wave_fades(wave_editor_t *ed, uint32_t *fin, uint32_t *fout);
void wave_set_notes(wave_editor_t *ed, int offset, uint8_t v);
int wave_reverse_find(const wave_editor_t *ed, const reverse_table_t *t);
void wave_reverse_add(const wave_editor_t *ed, reverse_table_t *t, uint32_t a, uint32_t b);
int wave_reverse(wave_editor_t *ed, uint32_t a, uint32_t b);
wave_key_result_t wave_key(wave_editor_t *ed, reverse_table_t *t, int key);
void wave_overlay(wave_editor_t *ed, const reverse_table_t *t);
void wave_preview_fades(int editor_active, uint8_t sound, uint8_t *voice);

#endif
