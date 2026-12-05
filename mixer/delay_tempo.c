#include "delay_tempo.h"

#define NNOTES      14
#define NPRESETS    7
#define MAXDELAY    1486
#define TEMPO_MIN   300
#define TEMPO_MAX   3000

/* note lengths in 1/48 beat */
static const uint8_t notelen[NNOTES] = {0, 6, 8, 12, 16, 18, 24, 32, 36, 48, 72, 96, 144, 192};

static const char *const notename[NNOTES] = {
    "OFF", "1/32", "1/16T", "1/16", "1/8T", "1/16.", "1/8",
    "1/4T", "1/8.", "1/4", "1/4.", "1/2", "1/2.", "1/1"
};

static const char *const prename[NPRESETS] = {
    "FX OFF", "SLAP", "ECHO 1/4", "DOTTED", "PING-PONG", "ROOM", "DOUBLER"
};

static const DLYCFG presets[NPRESETS][3] = {
    {{0, 50, 333, 0, 0},   {0, 50, 666, 0, 0},   {0, 50, 999, 0, 0}},
    {{60, 50, 90, 0, 0},   {0, 50, 666, 0, 0},   {0, 50, 999, 0, 0}},
    {{50, 50, 500, 40, 9}, {0, 50, 666, 0, 0},   {0, 50, 999, 0, 0}},
    {{50, 50, 375, 35, 8}, {0, 50, 666, 0, 0},   {0, 50, 999, 0, 0}},
    {{55, 20, 250, 0, 6},  {45, 80, 500, 0, 9},  {35, 20, 750, 0, 10}},
    {{35, 30, 23, 20, 0},  {35, 70, 37, 20, 0},  {30, 50, 53, 15, 0}},
    {{70, 100, 15, 0, 0},  {60, 0, 27, 0, 0},    {0, 50, 999, 0, 0}},
};

int tmpotenths(uint16_t base, uint16_t factor)
{
    uint32_t p = (uint32_t)base * factor;
    int t = (p + (1u << 10)) >> 11;

    if (t > TEMPO_MAX)
        return TEMPO_MAX;
    if (t < TEMPO_MIN)
        return TEMPO_MIN;
    return t;
}

int dlyms(int nv, int tempo)
{
    uint32_t ms;

    if (nv <= 0 || nv >= NNOTES)
        return 0;
    ms = (uint32_t)notelen[nv] * 12500u / (uint32_t)tempo;
    if (ms > MAXDELAY)
        ms = MAXDELAY;
    return ms ? (int)ms : 1;
}

const char *dlynotenm(int nv)
{
    return notename[nv < 0 || nv >= NNOTES ? 0 : nv];
}

const char *dlyprenm(int p)
{
    return prename[p < 0 || p >= NPRESETS ? 0 : p];
}

int dlypre(int p, DLYCFG out[3])
{
    int i;

    if (p < 0 || p >= NPRESETS)
        return -1;
    for (i = 0; i < 3; i++)
        out[i] = presets[p][i];
    return p != 0;
}
