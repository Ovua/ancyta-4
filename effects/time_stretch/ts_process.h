#ifndef ANCYTA_TS_PROCESS_H
#define ANCYTA_TS_PROCESS_H
#include <stdint.h>

#define TS_E_NAME 0xFFF8
#define TS_E_ALLOC 0xFFF9
#define TS_E_MEM 0xFFFA
#define TS_E_BUSY 0xFFFB
#define TS_E_NOSOUND 0xFFFC
#define TS_E_RANGE 0xFFFD
#define TS_E_BPM 0xFFFE

typedef struct {
    int present, busy, stereo;
    uint32_t addr, roff, start, end;
    const char *name;
    uint8_t loop_mode, tune;
} ts_source_t;

typedef struct {
    int from, to, quality, mode;
    uint32_t pitch;
    int make_current;
} ts_request_t;

int os_ts_busy(void);
int os_ts_dsp_take(void);
void os_ts_dsp_release(void);
uint32_t os_ts_free(void);
int os_ts_name(const char *src, char out[17]);
int os_ts_name(const char *src, char out[14]);
int os_ts_new(const char *name, uint32_t len, int stereo, uint32_t *addr);
void os_ts_free_slot(int slot);
void os_ts_dma(uint32_t addr, int16_t *buf, unsigned n, int read);
int os_ts_poll_abort(void);
void os_ts_set_desc(int slot, const ts_source_t *src, uint32_t len);
int os_ts_make_current(int slot, int to);

int ts_check(int from, int to);
uint32_t ts_resampled_length(uint32_t len, uint32_t p);
void ts_resample(const int16_t *s, uint32_t n_src, uint32_t pos, unsigned count, uint32_t p, int16_t *out);
int ts_process(const ts_source_t *src, const ts_request_t *rq, int *slot);

#endif
