#include "rarm.h"

#define F_ARMED     0x01
#define F_ATNOW     0x02
#define F_HDRMASK   0x0D
#define NOTRACK     0xFF
#define UNITY       0x1000

static int ready(void)
{
    RECTRK *t = ros->trk;

    return (t->flags & F_ARMED) && t->armed == 1 && !t->start;
}

static uint16_t factorat(uint32_t pos)
{
    int i;

    for (i = 0; i < *ros->ntempo; i++)
        if (ros->tempo[i].at > pos)
            break;
    return i ? ros->tempo[i - 1].factor : UNITY;
}

int rarmensure(void)
{
    RECTRK *t = ros->trk;

    if (ready())
        return 1;
    if (*ros->busy || *ros->transport || t->track == NOTRACK)
        return 0;

    *ros->recreq = 1;
    t->flags |= F_ARMED;
    if (t->trkhdr)
        t->trkhdr[0x1A] = t->flags & F_HDRMASK;
    osarmtrack(t, (int8_t)*ros->seqnum);
    *ros->armreq = 1;
    t->armed = 1;

    if (t->flags & F_ATNOW) {
        t->now = osseqnow();
        t->start = osarmat(t, t->armed);
    } else {
        osarmzero(t);
    }

    *ros->factor = factorat(t->start);
    osarmbuf(t->buf);
    return ready();
}

void rarmlivefld(void)
{
    osfield("Live sampling:", ros->livesmp, 0x20, 3);
}
