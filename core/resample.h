#ifndef ANCYTA_RESAMPLE_H
#define ANCYTA_RESAMPLE_H
#include <stdint.h>

enum { RF_SOUND, RF_RATE, RF_BITS, RF_PRESET, RF_MODE };
enum { RP_MPC3000, RP_S950, RP_SP1200, RP_CUSTOM };
enum { RM_SETTING, RM_HIFI };

#define RS_FULL 44100u
#define RS_MIN 10000u
#define RS_BLOCK 0x400

typedef struct {
    uint16_t rate, bits, mode, field;
    uint16_t entry, digits;
    uint16_t pending, error, last_tick;
    int16_t preview;
    int16_t processed;
    uint16_t aborted, cur_sound, exit_code, requested, progress;
} rs_page_t;

typedef struct {
    uint16_t phase;
    int16_t held;
} rs_hold_t;

typedef struct {
    const int16_t (*coef)[5];
    int stages;
    int16_t st[2][7][4];
} rs_filter_t;

extern const int16_t RS_S950[3][5];
extern const int16_t RS_SP1200[4][5];

uint16_t os_tick(void);
uint16_t os_wheel_count(void);
int os_sound_count(void);
int os_sound_next(int cur, int dir);
const char *os_sound_name(int idx);
int os_select_sound(int idx);
int os_voices_busy(void);
void os_preview_start(int sound);
void os_preview_stop(int sound);
int os_transport_busy(void);
int os_process(rs_page_t *p);
int os_page_release(void);
int os_pad_sound(int pad);
void os_draw_text(int x, int y, const char *s);
void os_draw_box(int x, int y, int w, int h);
void os_draw_error(int code);
void os_flush(void);
int os_is_stereo(void);
uint32_t os_sound_len(void);
void os_block_read(uint32_t pos, uint16_t n, int16_t *l, int16_t *r);
void os_block_write(uint32_t pos, uint16_t n, const int16_t *l, const int16_t *r);
int os_progress(void);

int rs_preset_index(const rs_page_t *p);
void rs_set_preset(rs_page_t *p, int i);
void rs_page_init(rs_page_t *p, int sound);
int rs_key(rs_page_t *p, int key);
void rs_draw(const rs_page_t *p);
int rs_valid(const rs_page_t *p);
void rs_hold_init(rs_hold_t *h, const rs_page_t *p);
void rs_hold(rs_hold_t *h, const rs_page_t *p, int16_t *s, uint16_t n);
void rs_filter_init(rs_filter_t *f, const rs_page_t *p);
void rs_filter(rs_filter_t *f, int ch, int16_t *s, uint16_t n);
void rs_run(rs_page_t *p);

#endif
