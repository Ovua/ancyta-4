#include "delay_tempo.h"

static const uint8_t NFAC[14] = {0, 6, 8, 12, 16, 18, 24, 32, 36, 48, 72, 96, 144, 192};
static const char *const NOTES[14] = {"OFF", "1/32", "1/16T", "1/16", "1/8T", "1/16.", "1/8",
                                      "1/4T", "1/8.", "1/4", "1/4.", "1/2", "1/2.", "1/1"};
static const char *const PRESETS[7] = {"FX OFF", "SLAP", "ECHO 1/4", "DOTTED", "PING-PONG", "ROOM", "DOUBLER"};
static const delay_t PR[7][3] = {
    {{0, 50, 333, 0, 0}, {0, 50, 666, 0, 0}, {0, 50, 999, 0, 0}},
    {{60, 50, 90, 0, 0}, {0, 50, 666, 0, 0}, {0, 50, 999, 0, 0}},
    {{50, 50, 500, 40, 9}, {0, 50, 666, 0, 0}, {0, 50, 999, 0, 0}},
    {{50, 50, 375, 35, 8}, {0, 50, 666, 0, 0}, {0, 50, 999, 0, 0}},
    {{55, 20, 250, 0, 6}, {45, 80, 500, 0, 9}, {35, 20, 750, 0, 10}},
    {{35, 30, 23, 20, 0}, {35, 70, 37, 20, 0}, {30, 50, 53, 15, 0}},
    {{70, 100, 15, 0, 0}, {60, 0, 27, 0, 0}, {0, 50, 999, 0, 0}},
};

int tempo_tenths(uint16_t base, uint16_t factor)
{
    uint32_t p = (uint32_t)base * factor;
    int t = (int)((p + (1u << 10)) >> 11);
    return t > 3000 ? 3000 : t < 300 ? 300 : t;
}

int delay_ms(int nv, int tempo)
{
    if (nv <= 0 || nv > 13) return 0;
    uint32_t ms = (uint32_t)NFAC[nv] * 12500u / (uint32_t)tempo;
    if (ms > 1486) ms = 1486;
    return ms ? (int)ms : 1;
}

const char *delay_note_name(int nv) { return NOTES[nv < 0 || nv > 13 ? 0 : nv]; }
const char *delay_preset_name(int p) { return PRESETS[p < 0 || p > 6 ? 0 : p]; }

int delay_preset(int p, delay_t out[3])
{
    if (p < 0 || p > 6) return -1;
    for (int i = 0; i < 3; i++) out[i] = PR[p][i];
    return p != 0;
}
