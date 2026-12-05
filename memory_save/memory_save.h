#ifndef ANCYTA_MEMORY_SAVE_H
#define ANCYTA_MEMORY_SAVE_H
#include <stdint.h>
#include <stddef.h>

enum msvgrade { MSV_3_4 = 0, MSV_2_3 = 1, MSV_1_2 = 2 };

int msvtunecompensation(enum msvgrade g);
size_t msvoutlen(size_t n, enum msvgrade g);
size_t msvrsmp(const int16_t *x, size_t n, enum msvgrade g, int16_t *y);

#endif
