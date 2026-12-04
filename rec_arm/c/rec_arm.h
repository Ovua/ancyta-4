#ifndef ANCYTA_REC_ARM_H
#define ANCYTA_REC_ARM_H
#include <stdint.h>

enum { ST_OFF = 0, ST_OPEN = 1, ST_WAIT = 2, ST_REC = 3, ST_BUSY = 6 };
enum { F_VRES = 1, F_SCAN = 2, F_DIRTY = 4, F_TAKEOK = 8, F_LATCH = 0x10, F_SAVED = 0x20, F_MUTED = 0x40, F_INMAIN = 0x80 };
enum { F2_NOTE = 1, F2_CANC = 2, F2_HOLD = 4, F2_GEO = 8 };
enum { F3_CNT = 1, F3_ERAS = 2, F3_SEEN = 4, F3_FOUND = 8, F3_POUT = 0x10, F3_PREQ = 0x20, F3_DROP = 0x40 };
enum { E_NONE, E_NOPAD, E_NOMEM, E_DIGIT, E_NOSLOT, E_LOOP, E_LONG, E_MISS };

#define WARM 100
#define LATE 8
#define RING 0x2400

typedef struct {
    uint8_t state, pad, fval, flags, f2, f3, err, olds;
    uint8_t pkt[5];
    uint32_t plin;
    char t0[8], t1[8];
    uint16_t tick, wst, lpos, ltick, pass, scan, pidx, ptick, ncnt, holdat;
    int16_t d;
    uint32_t n;
    uint16_t save_rt, slot;
    uint8_t save_pre;
    uint32_t save_desc[2];
} rec_arm_t;

typedef struct { uint16_t bar, tick; uint8_t track; } note_pos_t;

typedef struct {
    note_pos_t last[64];
    note_pos_t now;
} rec_table_t;

typedef struct {
    uint8_t seq_state, transport, loop_on, loop_bar, trk, digital, monitor, pre_rec, threshold, ns_state, stereo;
    uint16_t rec_time, tick, tc_pos, tc_s, tc_2g;
    uint8_t tc_win;
    uint32_t loop_start, loop_end;
    uint16_t bar, btick;
    uint16_t seq_free_hi, seq_free_lo;
    uint8_t seq_busy, seq_lock;
} os_state_t;

extern os_state_t *os;
extern int16_t *os_ring;
int os_pad_note(int pad);
uint8_t *os_pad_voice(int pad);
void os_note_event(const uint8_t pkt[5]);
uint16_t os_tempo_tenths(void);
uint16_t os_dma_index(void);
uint32_t os_free_samples(void);
int os_alloc_sound(const char *name, uint32_t len, int stereo);
void os_free_sound(int slot);
void os_input_open(int on);
int os_dsp_free(void);
void os_wake_main(void);
void os_transport_leds(void);
void os_sound_keep(int slot, uint32_t end);
void os_ns_geometry(rec_arm_t *r);
void os_ns_start(rec_arm_t *r, uint16_t idx);
void os_ns_tick(void);
void os_ns_finish(void);
void os_redraw_field(void);
uint16_t os_rec_time_max(void);
int os_note_written(uint8_t note, uint32_t *lin);

void ra_build_texts(rec_arm_t *r);
int ra_thr_scan(const rec_arm_t *r, uint16_t to, int16_t threshold);
int16_t ra_calc_d(void);
uint32_t ra_ticks2frames(uint16_t ticks, uint16_t tenths);
int ra_calc_take(rec_arm_t *r, uint16_t ticks, uint16_t *rec_time);
void ra_engine(rec_arm_t *r, rec_table_t *tb);
int ra_erase_decide(rec_arm_t *r, rec_table_t *tb, uint32_t lin, uint8_t note, uint8_t trk, uint8_t vel, uint8_t var);
void ra_field_change(rec_arm_t *r);
int ra_arm(rec_arm_t *r);
void ra_poll(rec_arm_t *r, rec_table_t *tb);
void ra_cancel(rec_arm_t *r);
void ra_main_exit(rec_arm_t *r, rec_table_t *tb);
int ra_voice_reserved(const rec_arm_t *r, int voice);
void ra_build_name(int n, char out[17]);

#endif
