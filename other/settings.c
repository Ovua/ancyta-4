#include "settings.h"

static const uint8_t FDEF[4] = {0, 6, 1, 28};

static const char *const LINKS[LINK_COUNT] = {
    "MUTE GRP", "ASSIGN", "ENVELOPE", "FILTER", "SAMPLE", "EDIT SND", "CHOP", "CH MANUAL",
    "CH TRANS", "LAZY CHOP", "BPM CHOP", "REGIONS", "EFFECTS", "TIME STRCH", "REVERB", "EQ",
    "D-FILTER", "COMPRESSOR", "MIXER", "FADERS", "FX TEMPO", "SONG", "STEP EDIT", "SEQ EDIT",
    "TIMING COR", "LOCATE", "ERASE", "LOOP", "DISK", "TEMPO", "OTHER", "NONE",
    "TK ON/OFF", "SOLO", "TRACK-", "TRACK+",
};

const char *linknm(int link) { return link >= 0 && link < LINK_COUNT ? LINKS[link] : LINKS[LINK_NONE]; }

static int bit6(const uint8_t par[6], int k)
{
    return k == 3 ? (par[0] >> 3) & 1 : (par[5] >> (5 + k)) & 1;
}

void setsunpack(const uint8_t par[6], ANCYTASETS *s)
{
    s->shortcutson = par[0] & 1;
    s->maincln = (par[0] >> 1) & 1;
    s->autoloadoff = (par[0] >> 2) & 1;
    for (int k = 0; k < 4; k++) {
        int lo = (par[1 + k / 2] >> ((k & 1) * 4)) & 15;
        int v = ((par[0] >> (4 + k)) & 1) << 4 | lo;
        s->fkey[k] = bit6(par, k) ? 32 + v : (v + FDEF[k]) & (NSC - 1);
    }
    s->dlynote[0] = par[3] & 15;
    s->dlynote[1] = par[3] >> 4;
    s->livesampling = par[4] != 0;
    s->dlynote[2] = par[5] & 15;
    s->dlysync = (par[5] >> 4) & 1;
}

void setspack(const ANCYTASETS *s, uint8_t par[6])
{
    par[0] = (uint8_t)((s->shortcutson & 1) | (s->maincln & 1) << 1 | (s->autoloadoff & 1) << 2);
    par[1] = par[2] = 0;
    par[5] &= 0x1F;
    for (int k = 0; k < 4; k++) {
        int c = s->fkey[k], hi = c >= 32;
        int v = hi ? c - 32 : (c - FDEF[k]) & (NSC - 1);
        if (hi) {
            if (k == 3) par[0] |= 0x08;
            else par[5] |= (uint8_t)(0x20 << k);
        }
        par[1 + k / 2] |= (uint8_t)((v & 15) << ((k & 1) * 4));
        par[0] |= (uint8_t)(((v >> 4) & 1) << (4 + k));
    }
    par[3] = (uint8_t)((s->dlynote[0] & 15) | (s->dlynote[1] & 15) << 4);
    par[4] = (uint8_t)(s->livesampling != 0);
    par[5] = (uint8_t)((par[5] & 0xE0) | (s->dlynote[2] & 15) | (s->dlysync & 1) << 4);
}

void setsdefaults(ANCYTASETS *s)
{
    uint8_t z[6] = {0};
    setsunpack(z, s);
}
