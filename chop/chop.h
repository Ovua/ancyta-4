#ifndef ANCYTA_CHOP_H
#define ANCYTA_CHOP_H
#include <stdint.h>

#define CHOP_MAX 64
#define CHOP_MIN_FRAMES 441
#define PLOT_W 236
#define NOTE_FIRST 35
#define NOTE_LAST 98

enum { CHOP_OK, CHOP_BAD_REGIONS, CHOP_BAD_PADS, CHOP_BUSY, CHOP_NO_SLOTS, CHOP_NO_RAM, CHOP_NO_NAMES, CHOP_CANCELLED, CHOP_GAP_LIMIT };

typedef struct {
    uint32_t start, end, length;
    int stereo, count, status, lcd_error;
    uint16_t desc;
    uint8_t peaks[2 * PLOT_W + 4];
    uint32_t base;
    uint16_t digits, draft, field, group, zoom_mode, zoom, pending, play_voice, page;
    uint32_t view_start, view_length;
} editor_view_t;

typedef struct {
    editor_view_t *ed;
    uint32_t bound[CHOP_MAX + 1];
    uint8_t ids[CHOP_MAX], notes[CHOP_MAX];
    char name[17];
    uint16_t parts, field, bank, pad, selected, beats, div, made, serial;
    uint32_t len, alloc, total, quot;
    uint16_t rem, acc;
    uint32_t prog;
    uint16_t abort, lock, mode, message;
    uint16_t sense, target, gap, limit, cut, preview, progress_mode, assign_one;
    uint32_t minframes;
    uint16_t view, edge, redetect, run, confirm, bars, save_parts;
    int16_t tune;
    uint32_t point;
} chop_t;

enum { CV_REVIEW, CV_TYPE, CV_EDGE, CV_ASSIGN, CV_LAZY };
enum { CM_REGIONS, CM_BPM, CM_LAZY, CM_MANUAL, CM_TRANSIENT };
enum { CR_REFRESH, CR_WAIT, CR_MAIN, CR_LEAVE, CR_SOUNDS, CR_EXTERNAL, CR_FAST };

extern const char *const CHOP_MESSAGES[];

int os_pad_note(int pad);
uint32_t os_program_id(void);
uint8_t *os_program_pad_sound(uint32_t prog, int note);
int os_seq_busy(void);
int os_voices_busy(void);
void os_voices_release(void);
int os_dsp_grab(void);
void os_dsp_release(void);
void os_seq_lock(int on);
void os_sound_flush(void);
int os_free_slots(void);
uint32_t os_free_samples(void);
int os_sound_alloc(const char *name, uint32_t frames, int stereo);
void os_sound_free(int id);
int os_sound_name_free(const char *name);
const char *os_sound_desc_name(uint16_t desc);
uint32_t os_sound_desc_base(uint16_t desc);
uint16_t os_sound_desc(int id);
void os_sound_set(int id, uint16_t loop_vol, uint8_t tune, uint32_t end);
uint16_t os_sound_loop_vol(uint16_t desc);
void os_sample_copy(uint32_t src, uint32_t dst, uint16_t frames);
void os_sample_zero(uint32_t dst, uint16_t frames);
void os_defaults_mark(int id);
int os_key_pending(void);
int os_key_read(void);
void os_loading_draw(chop_t *c);
void os_view_changed(void);
int os_warm_all(chop_t *c);
uint8_t chop_effective_tune(const chop_t *c);
int coordinate(const editor_view_t *ed, uint32_t frame);

void ed_view_changed(editor_view_t *e);
void ed_pad_gate(editor_view_t *e, int on);
void ed_commit_number(editor_view_t *e);
void ed_rebuild_list(editor_view_t *e);
void ed_load_sound(editor_view_t *e);
void ed_select_sound(editor_view_t *e, int id);
void ed_edge_fit_view(chop_t *c);
int ed_edge_field(chop_t *c);
int ed_edge_move(chop_t *c, int key);
void ed_edge_commit_pending(chop_t *c);
void ed_edge_follow_boundary(chop_t *c);
uint32_t ed_edge_region_range(chop_t *c);
void ed_center_view(editor_view_t *e, uint32_t frame);
uint32_t ed_compose_number(editor_view_t *e, uint32_t frame);
uint32_t ed_wheel_delta(uint16_t clicks);
int ed_pitch_adjust(chop_t *c, int d);
void ed_pitch_commit(chop_t *c);
void ed_pitch_fast_draw(chop_t *c);
int ed_cursor_voice(editor_view_t *e, int voice, uint32_t *pos);
uint16_t os_wheel_clicks(void);
int os_voice_sounding(void);
void os_preview_sound(int id);
uint16_t os_desc_id(uint16_t desc);
void os_desc_window(uint16_t desc, uint8_t *tune, uint32_t *start, uint32_t *end, int set);
int os_voice_owned_free(void);
int os_dsp_try(void);
int os_create_external(chop_t *c);
uint16_t os_tick(void);
int os_transport_busy(void);
int os_seq_locked(void);
uint8_t os_last_pad(void);
uint8_t os_last_bank_reg(void);
int ed_pitch_digit(chop_t *c, int key);
void ed_clear_frame(void);
void ed_clear_rows(int first_word, int words);
int ed_text(int x, int y, const char *s);
int ed_char(int x, int y, char ch);
int ed_number(int x, int y, unsigned v);
int ed_integer(int x, int y, unsigned v);
void ed_outline(int x, int y, int w, int h);
void ed_invert(int x, int y, int w, int h);
void ed_softkeys(const char *const k[4]);
void ed_draw_frame(editor_view_t *e);
void ed_flush(void);
void ed_duration(chop_t *c);
int ed_pitch_display(int x, int y, int16_t tune);
int ed_pitch_box_width(int16_t tune);
int os_external_draw(chop_t *c);
unsigned os_external_count(chop_t *c);
extern const char *chop_text;
extern const char *const ZOOM_LABELS[9];

int chop_partition(chop_t *c);
int chop_measure(chop_t *c);
int chop_destinations(chop_t *c);
int chop_name(chop_t *c);
int chop_create(chop_t *c);
void chop_gap_frames(chop_t *c);
void chop_feasible(chop_t *c);
void chop_transient_fit(chop_t *c);
uint32_t chop_column_frame(const chop_t *c, unsigned col);

void chop_open(chop_t *c);
int chop_key(chop_t *c, int key);
void chop_stop(chop_t *c);
int chop_play(chop_t *c);
void chop_mark(chop_t *c);
int chop_poll(chop_t *c);
int chop_position(chop_t *c, uint32_t *pos);
int chop_detect(chop_t *c);
int chop_split(chop_t *c);
int chop_join(chop_t *c);
int chop_insert_cut(chop_t *c, unsigned at, uint32_t frame);
void chop_manual_select_point(chop_t *c);
int chop_manual_cut(chop_t *c);
void chop_manual_clamp(chop_t *c);
void chop_draw(chop_t *c);

#endif
