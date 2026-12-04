#include "dfilter.h"

#define PVN 176400u

static int32_t cdc(int32_t v, uint16_t b)
{
    return (int32_t)(((int64_t)v * b + 0x8000) >> 16);
}

int dfilter_block(const dfilter_coef_t *c, dfilter_state_t *st, int16_t *x, unsigned n, int *clip)
{
    if (c->k) return -1;
    int32_t s1 = st->s1, s2 = st->s2;
    for (unsigned i = 0; i < n; i++) {
        int32_t v0 = (int32_t)x[i] * 256;
        int32_t v1 = cdc(cdc(v0 - s2, c->g) + s1, c->c);
        s1 = 2 * v1 - s1;
        int32_t gv1 = cdc(v1, c->g);
        int32_t out = s2 + gv1;
        s2 += 2 * gv1;
        if (!(c->type == 0 && c->mix == 100)) {
            int32_t a = v1;
            if (c->res) a = cdc(a, c->rm);
            a *= 2;
            if (c->type == 2) out = a;
            else if (c->type == 3) {
                a = cdc(a, c->pg) << c->ps;
                if (c->pn) a = -a;
                out = v0 + a;
            } else
                out = v0 - a - out;
            if (c->mix != 100) out = v0 + cdc(out - v0, c->mc);
        }
        int32_t r = (out + 0x80) >> 8;
        if (r > 32767 || r < -32768) {
            *clip = 1;
            r = r > 0 ? 32767 : -32768;
        }
        x[i] = (int16_t)r;
    }
    st->s1 = s1;
    st->s2 = s2;
    return 0;
}

int dfilter_preview_limit(int preview, uint32_t *total, int *limited)
{
    *limited = 0;
    if (!preview || *total <= PVN) return 0;
    *total = PVN;
    *limited = 1;
    return 1;
}
