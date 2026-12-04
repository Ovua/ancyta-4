#ifndef ANCYTA_TIME_STRETCH_H
#define ANCYTA_TIME_STRETCH_H
#include <stdint.h>
#include <stddef.h>

enum ts_mode { TS_MUSIC = 0, TS_DRUMS = 1 };
enum ts_quality { TS_FAST = 0, TS_MEDIUM = 1, TS_HIGH = 2 };

size_t ts_output_length(size_t n, int from_bpm, int to_bpm);
size_t ts_stretch(const int16_t *x, size_t n, int from_bpm, int to_bpm,
                  enum ts_mode mode, enum ts_quality q, int16_t *out);
size_t ts_attacks(const int16_t *x, size_t n, uint32_t *pos, size_t max);

#endif
