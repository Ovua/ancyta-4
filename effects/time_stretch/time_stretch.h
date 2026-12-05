#ifndef ANCYTA_TIME_STRETCH_H
#define ANCYTA_TIME_STRETCH_H
#include <stdint.h>
#include <stddef.h>

enum tsmode { TS_MUSIC = 0, TS_DRUMS = 1 };
enum tsquality { TS_FAST = 0, TS_MEDIUM = 1, TS_HIGH = 2 };

size_t tsoutlen(size_t n, int frombpm, int tobpm);
size_t tsstr(const int16_t *x, size_t n, int frombpm, int tobpm,
                  enum tsmode mode, enum tsquality q, int16_t *out);
size_t tsattacks(const int16_t *x, size_t n, uint32_t *pos, size_t max);

#endif
