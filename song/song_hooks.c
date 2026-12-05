#include "song.h"

extern volatile uint16_t osbarstopped, osbarplaying, osseqend;
extern volatile uint8_t ostransportmodeflags, ospg, oscurseqreg, osdmabusy, osstopflag;
void osqueuekey(uint8_t k);

static int onsong(const SONGST *s) { return s->active && ospg == 0x47; }

uint16_t songnowbarof(void)
{
    uint16_t b = (ostransportmodeflags & 0x15) ? osbarplaying : osbarstopped;
    return b ? b : 1;
}

int songrecallowed(SONGST *s)
{
    if (!onsong(s)) return 1;
    s->recrej = 1;
    return 0;
}

uint8_t songstopev(const SONGST *s)
{
    osstopflag = 0;
    return onsong(s) ? 0x50 : 0;
}

int songplaygate(SONGST *s, uint8_t *key)
{
    if (!onsong(s) || (*key != 0x59 && *key != 0x5A)) return !osdmabusy;
    if (s->stale || s->sempty || oscurseqreg != T_SEQ) {
        s->playreq = 1;
        osqueuekey(0x7E);
        return 0;
    }
    if (*key == 0x59 && osbarstopped > osseqend) *key = 0x5A;
    return !osdmabusy;
}

void songcntr(SONGST *s)
{
    if (!onsong(s) || !s->inkey || !s->gmode || s->cur != 0x80 + s->song) return;
    if (songnowbarof() == s->lastnow) return;
    songnowview(s);
    songdrw(s);
}
