#include "dfilter.h"

#define PREVIEW_MAX     176400u
#define TYPE_LP         0
#define TYPE_BP         2
#define TYPE_PEAK       3

static int32_t mulu(int32_t v, uint16_t b)
{
    return ((int64_t)v * b + 0x8000) >> 16;
}

int dfilterblk(const DFILTERCF *c, DFILTERSTA *st, int16_t *x, unsigned n, int *clip)
{
    int32_t s1 = st->s1, s2 = st->s2;
    int32_t in, v1, gv, out, a, r;
    unsigned i;

    if (c->k)
        return -1;

    for (i = 0; i < n; i++) {
        in = x[i] * 256;
        v1 = mulu(mulu(in - s2, c->g) + s1, c->c);
        s1 = 2 * v1 - s1;
        gv = mulu(v1, c->g);
        out = s2 + gv;
        s2 += 2 * gv;

        if (c->type != TYPE_LP || c->mix != 100) {
            a = c->res ? mulu(v1, c->rm) : v1;
            a *= 2;

            if (c->type == TYPE_BP) {
                out = a;
            } else if (c->type == TYPE_PEAK) {
                a = mulu(a, c->pg) << c->ps;
                out = in + (c->pn ? -a : a);
            } else {
                out = in - a - out;
            }

            if (c->mix != 100)
                out = in + mulu(out - in, c->mc);
        }

        r = (out + 0x80) >> 8;
        if (r > 32767) {
            r = 32767;
            *clip = 1;
        } else if (r < -32768) {
            r = -32768;
            *clip = 1;
        }
        x[i] = r;
    }

    st->s1 = s1;
    st->s2 = s2;
    return 0;
}

int dfilterprvlim(int preview, uint32_t *total, int *limited)
{
    *limited = 0;
    if (!preview || *total <= PREVIEW_MAX)
        return 0;
    *total = PREVIEW_MAX;
    *limited = 1;
    return 1;
}
