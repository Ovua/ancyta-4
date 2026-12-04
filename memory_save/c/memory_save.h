#ifndef ANCYTA_MEMORY_SAVE_H
#define ANCYTA_MEMORY_SAVE_H
#include <stdint.h>
#include <stddef.h>

enum msv_grade { MSV_3_4 = 0, MSV_2_3 = 1, MSV_1_2 = 2 };

int msv_tune_compensation(enum msv_grade g);
size_t msv_output_length(size_t n, enum msv_grade g);
size_t msv_resample(const int16_t *x, size_t n, enum msv_grade g, int16_t *y);

#endif
