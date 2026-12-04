#ifndef ANCYTA_DELAY_TEMPO_H
#define ANCYTA_DELAY_TEMPO_H
#include <stdint.h>

typedef struct { uint8_t vol, pan; uint16_t time_ms; uint8_t fdbk, note; } delay_t;

int tempo_tenths(uint16_t base, uint16_t factor);
int delay_ms(int note_value, int tempo_tenths);
const char *delay_note_name(int note_value);
int delay_preset(int preset, delay_t out[3]);
const char *delay_preset_name(int preset);

#endif
