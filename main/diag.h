#ifndef ANCYTA_DIAG_H
#define ANCYTA_DIAG_H
#include <stdint.h>

#define K_BACK 0x75
#define K_F1 0x78
#define K_F2 0x79
#define K_F3 0x7A
#define K_PAD 0x44

typedef struct {
    uint8_t *seq_state, *transport, *seq_lock, *rec_arm, *pad;
    uint16_t *sram_units, *heap_off, *heap_seg, *top_off, *top_seg, *leds;
} diag_os_t;

typedef struct {
    uint16_t pattern, phase, cycle, errors, size, buf, loop;
    uint32_t addr;
    int mismatch;
    uint32_t fail_addr;
    uint16_t expected, read;
} sram_test_t;

extern diag_os_t *dos;
void os_clear(const char *title);
void os_text(int row, const char *s);
void os_text_more(const char *s);
uint16_t os_key(void);
int os_key_peek(void);
void os_wait_tick(void);
uint32_t os_sram_free(void);
uint32_t os_sounds_loaded(void);
void os_voices_release(void);
int os_dsp_grab(void);
void os_dsp_release(void);
void os_led(int id, int on);
uint16_t *os_seg(uint16_t seg);
int os_sample_dma(uint16_t buf, uint32_t addr, int to_cpu);
void os_dma_off(void);

int diag_key(int key);
void diag_run(void);
uint16_t cpu_pattern(int p, uint16_t seg, uint16_t off);
int cpu_ram_test(void);
void key_test(void);
void led_test(void);
uint16_t sram_pattern(const sram_test_t *t, uint16_t di);
int sram_test(void);

#endif
