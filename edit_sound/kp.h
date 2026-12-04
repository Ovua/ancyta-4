#ifndef ANCYTA_KP_H
#define ANCYTA_KP_H
#include <stdint.h>

typedef enum { KD_PASS, KD_UP, KD_WHEEL } kp_digit_result_t;
typedef enum { ASG_IDLE, ASG_WAITING, ASG_TAKEN, ASG_SHOWN } assign_state_t;
typedef enum { PV_NONE, PV_OK, PV_NO_MEMORY, PV_ERROR } preview_status_t;

typedef struct {
    uint16_t ms;
    uint16_t last_tick;
    uint16_t set_tick;
    uint8_t func;
    uint8_t target;
    uint8_t pending;
} fade_entry_t;

typedef struct {
    assign_state_t state;
    uint8_t sound, note, pad, bank;
    uint16_t tick;
} assign_t;

typedef struct {
    uint8_t rec[128][3];
    uint32_t sig[128];
} sound_fades_t;

extern volatile uint16_t os_tick;
extern const uint16_t envelope_ms[101];

kp_digit_result_t kp_fade_digit(fade_entry_t *f, int key, uint8_t hsel);
uint8_t kp_fade_value(fade_entry_t *f, int value, int step);
uint8_t *kp_sound_record(sound_fades_t *s, uint8_t slot, uint32_t length, int *fresh);
void kp_pad_takes_sound(sound_fades_t *s, uint8_t *note, uint8_t sound, uint32_t length);

const char *kp_disk_line4(preview_status_t st, int code, char buf[40]);
int kp_is_snd(const char *name);

void kp_assign_start(assign_t *a, uint8_t sound);
int kp_assign_note_on(assign_t *a, int live, int seq_running, uint8_t note, uint8_t pad_reg, uint8_t bank_reg);
int kp_assign_voice_blocked(const assign_t *a, int live, int seq_running, uint8_t note);
int kp_assign_poll(assign_t *a, int on_actions, int key_pending, uint8_t *program, sound_fades_t *sf, uint32_t length, int (*play)(int));
const char *kp_assign_title(const assign_t *a, char buf[40]);

const char *kp_rec_arm_left(int clean);
const char *kp_rec_arm_right(int clean);
int kp_main_nav(int field, int key, int *new_field);

int kp_mode_key(uint8_t key);
int kp_effect_name(const char *src, const char cc[2], int (*exists)(const char *), char out[17]);
void kp_r55_name(char *name);
int kp_resampling_index(const uint8_t *list, int count, uint16_t shown_desc);

#endif
