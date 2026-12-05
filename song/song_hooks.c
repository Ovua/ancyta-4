#include "song.h"

#define PG_SONG     0x47
#define XPORT_RUN   0x15
#define KEY_PLAY    0x59
#define KEY_PLAYST  0x5A
#define KEY_STOP    0x50
#define KEY_REDRAW  0x7E

extern volatile uint16_t osbarstopped, osbarplaying, osseqend;
extern volatile uint8_t ostransportmodeflags, ospg, oscurseqreg, osdmabusy, osstopflag;
void osqueuekey(uint8_t k);

static int onsong(const SONGST *s)
{
    return s->active && ospg == PG_SONG;
}

uint16_t songnowbarof(void)
{
    uint16_t b = (ostransportmodeflags & XPORT_RUN) ? osbarplaying : osbarstopped;

    return b ? b : 1;
}

int songrecallowed(SONGST *s)
{
    if (!onsong(s))
        return 1;
    s->recrej = 1;
    return 0;
}

uint8_t songstopev(const SONGST *s)
{
    osstopflag = 0;
    return onsong(s) ? KEY_STOP : 0;
}

int songplaygate(SONGST *s, uint8_t *key)
{
    if (!onsong(s) || (*key != KEY_PLAY && *key != KEY_PLAYST))
        return !osdmabusy;

    if (s->stale || s->sempty || oscurseqreg != T_SEQ) {
        s->playreq = 1;
        osqueuekey(KEY_REDRAW);
        return 0;
    }
    if (*key == KEY_PLAY && osbarstopped > osseqend)
        *key = KEY_PLAYST;
    return !osdmabusy;
}

void songcntr(SONGST *s)
{
    if (!onsong(s) || !s->inkey || !s->gmode || s->cur != SONGFLAG + s->song)
        return;
    if (songnowbarof() == s->lastnow)
        return;
    songnowview(s);
    songdrw(s);
}
