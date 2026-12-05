#include "settings.h"

static const uint8_t fdef[4] = {0, 6, 1, 28};

static const char *const links[LINK_COUNT] = {
    "MUTE GRP", "ASSIGN", "ENVELOPE", "FILTER", "SAMPLE", "EDIT SND", "CHOP", "CH MANUAL",
    "CH TRANS", "LAZY CHOP", "BPM CHOP", "REGIONS", "EFFECTS", "TIME STRCH", "REVERB", "EQ",
    "D-FILTER", "COMPRESSOR", "MIXER", "FADERS", "FX TEMPO", "SONG", "STEP EDIT", "SEQ EDIT",
    "TIMING COR", "LOCATE", "ERASE", "LOOP", "DISK", "TEMPO", "OTHER", "NONE",
    "TK ON/OFF", "SOLO", "TRACK-", "TRACK+",
};

const char *linknm(int link)
{
    if (link < 0 || link >= LINK_COUNT)
        link = LINK_NONE;
    return links[link];
}

/* the "original key" flag for F4 lives in par[0] bit 3, F1-F3 in par[5] bits 5-7 */
static int origbit(const uint8_t par[6], int k)
{
    if (k == 3)
        return (par[0] >> 3) & 1;
    return (par[5] >> (5 + k)) & 1;
}

void setsunpack(const uint8_t par[6], ANCYTASETS *s)
{
    int k, lo, v;

    s->shortcutson = par[0] & 1;
    s->maincln = (par[0] >> 1) & 1;
    s->autoloadoff = (par[0] >> 2) & 1;

    for (k = 0; k < 4; k++) {
        lo = (par[1 + k / 2] >> ((k & 1) * 4)) & 15;
        v = ((par[0] >> (4 + k)) & 1) << 4 | lo;
        if (origbit(par, k))
            s->fkey[k] = LINK_TK + v;
        else
            s->fkey[k] = (v + fdef[k]) & (NSC - 1);
    }

    s->dlynote[0] = par[3] & 15;
    s->dlynote[1] = par[3] >> 4;
    s->livesampling = par[4] != 0;
    s->dlynote[2] = par[5] & 15;
    s->dlysync = (par[5] >> 4) & 1;
}

void setspack(const ANCYTASETS *s, uint8_t par[6])
{
    int k, c, v;

    par[0] = (s->shortcutson & 1) | (s->maincln & 1) << 1 | (s->autoloadoff & 1) << 2;
    par[1] = par[2] = 0;
    par[5] &= 0x1F;

    for (k = 0; k < 4; k++) {
        c = s->fkey[k];
        if (c >= LINK_TK) {
            v = c - LINK_TK;
            if (k == 3)
                par[0] |= 0x08;
            else
                par[5] |= 0x20 << k;
        } else {
            v = (c - fdef[k]) & (NSC - 1);
        }
        par[1 + k / 2] |= (v & 15) << ((k & 1) * 4);
        par[0] |= ((v >> 4) & 1) << (4 + k);
    }

    par[3] = (s->dlynote[0] & 15) | (s->dlynote[1] & 15) << 4;
    par[4] = s->livesampling != 0;
    par[5] = (par[5] & 0xE0) | (s->dlynote[2] & 15) | (s->dlysync & 1) << 4;
}

void setsdefaults(ANCYTASETS *s)
{
    uint8_t z[6] = {0};

    setsunpack(z, s);
}
