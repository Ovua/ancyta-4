#ifndef ANCYTA_CHOP_H
#define ANCYTA_CHOP_H

#include <stdint.h>

#define MAX_SLICES      64
#define MIN_SLICE       441             /* 10 ms at 44.1 kHz */
#define PLOT_COLUMNS    236
#define COPY_CHUNK      0x2400
#define NOTE_FIRST      35
#define NOTE_LAST       98

#define KEY_ENTER       13
#define KEY_F1          0x78
#define KEY_F2          0x79
#define KEY_F3          0x7A
#define KEY_F4          0x75

enum chop_msg {
    MSG_NONE, MSG_BAD_REGIONS, MSG_BAD_PADS, MSG_BUSY, MSG_NO_SLOTS,
    MSG_NO_RAM, MSG_NO_NAMES, MSG_CANCELLED, MSG_GAP_LIMIT
};

enum chop_view { V_REVIEW, V_TYPE, V_EDGE, V_ASSIGN, V_LAZY };
enum chop_mode { M_REGIONS, M_BPM, M_LAZY, M_MANUAL, M_TRANSIENT };

/* what the caller does after a key */
enum { R_REDRAW, R_IGNORE, R_MAIN, R_LEAVE, R_SOUNDS, R_MANUAL_ASSIGN, R_NO_REDRAW };

enum chop_field {
    F_MODE, F_COUNT, F_DIV, F_BANK, F_PAD, F_SLICE, F_PITCH, F_BARS, F_GAP
};

struct wave_view {
    uint32_t start, end, length;
    int stereo, count, status, lcd_error;
    uint16_t desc;
    uint8_t peaks[2 * PLOT_COLUMNS + 4];
    uint32_t base;
    uint16_t digits, draft, field, group;
    uint16_t zoom_mode, zoom, pending, play_voice, page;
    uint32_t view_start, view_length;
};

struct chop {
    struct wave_view *w;

    uint32_t cut[MAX_SLICES + 1];
    uint16_t parts, selected;
    uint32_t point;

    uint16_t mode, view, field, confirm;
    uint16_t bank, pad;
    uint16_t bars, beats, div;
    uint16_t target, sense, gap, limit;
    uint32_t min_frames;
    int16_t tune;
    int edge;

    uint8_t ids[MAX_SLICES], notes[MAX_SLICES];
    uint16_t made, serial;
    char name[17];
    uint32_t prog;

    int previewing, lazy_running, redetect, assign_one, busy_lock, aborted;
    int progress_mode;
    enum chop_msg msg;
    const char *text;
};

extern const char *const chop_messages[];
extern const char *const zoom_labels[9];

int os_pad_note(int pad);
uint8_t os_last_pad(void);
uint8_t os_last_bank_reg(void);
uint32_t os_program_id(void);
uint8_t *os_program_pad_sound(uint32_t prog, int note);

int os_seq_busy(void);
int os_transport_busy(void);
int os_seq_locked(void);
void os_seq_lock(int on);
int os_voices_busy(void);
void os_voices_release(void);
int os_voice_owned_free(void);
int os_dsp_grab(void);
int os_dsp_try(void);
void os_dsp_release(void);

void os_sound_flush(void);
int os_free_slots(void);
uint32_t os_free_samples(void);
int os_sound_alloc(const char *name, uint32_t frames, int stereo);
void os_sound_free(int id);
int os_sound_name_free(const char *name);
uint16_t os_sound_desc(int id);
uint16_t os_desc_id(uint16_t desc);
const char *os_desc_name(uint16_t desc);
uint32_t os_desc_base(uint16_t desc);
uint16_t os_desc_loop_vol(uint16_t desc);
void os_desc_window(uint16_t desc, uint8_t *tune, uint32_t *start, uint32_t *end, int write);
void os_sound_set(int id, uint16_t loop_vol, uint8_t tune, uint32_t end);
void os_defaults_mark(int id);
void os_sample_copy(uint32_t src, uint32_t dst, uint16_t frames);
void os_sample_zero(uint32_t dst, uint16_t frames);
void os_preview_sound(int id);

int os_key_pending(void);
int os_key_read(void);
uint16_t os_wheel_clicks(void);
void os_loading_draw(struct chop *c);
int os_warm_all(struct chop *c);
int os_manual_assign(struct chop *c);
void os_manual_assign_draw(struct chop *c);
unsigned os_manual_assign_count(struct chop *c);

void w_view_changed(struct wave_view *w);
void w_pad_gate(struct wave_view *w, int on);
void w_commit_number(struct wave_view *w);
void w_rebuild_list(struct wave_view *w);
void w_load_sound(struct wave_view *w);
int w_column(const struct wave_view *w, uint32_t frame);
void w_center_view(struct wave_view *w, uint32_t frame);
uint32_t w_compose_number(struct wave_view *w, uint32_t frame);
uint32_t w_wheel_step(uint16_t clicks);
int w_voice_position(struct wave_view *w, int voice, uint32_t *pos);
void w_edge_fit(struct chop *c);
int w_edge_field(struct chop *c);
int w_edge_move(struct chop *c, int key);
void w_edge_commit(struct chop *c);
void w_edge_follow(struct chop *c);
uint32_t w_edge_range(struct chop *c);
int w_pitch_adjust(struct chop *c, int d);
int w_pitch_digit(struct chop *c, int key);
void w_pitch_commit(struct chop *c);
void w_pitch_redraw(struct chop *c);
uint8_t w_effective_tune(const struct chop *c);

void w_clear_frame(void);
void w_clear_words(int first, int count);
int w_text(int x, int y, const char *s);
int w_char(int x, int y, char ch);
int w_number(int x, int y, unsigned v);
int w_integer(int x, int y, unsigned v);
void w_outline(int x, int y, int w, int h);
void w_invert(int x, int y, int w, int h);
void w_softkeys(const char *const k[4]);
void w_draw_wave(struct wave_view *w);
void w_flush(void);
void w_duration(struct chop *c);
int w_pitch_text(int x, int y, int16_t tune);
int w_pitch_width(int16_t tune);

int chop_split_even(struct chop *c);
int chop_check_sizes(struct chop *c, uint32_t *total);
int chop_pick_pads(struct chop *c);
int chop_create(struct chop *c);
uint32_t chop_column_frame(const struct chop *c, unsigned col);
void chop_fit_transients(struct chop *c);

void chop_open(struct chop *c);
int chop_key(struct chop *c, int key);
void chop_stop(struct chop *c);
int chop_play(struct chop *c);
int chop_poll(struct chop *c);
void chop_detect(struct chop *c);
void chop_draw(struct chop *c);

#endif
