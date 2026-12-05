#include "ts_process.h"
#include "time_stretch.h"
#include <stdlib.h>

int tschk(int from, int to)
{
    if (from < 40 || from > 240 || to < 40 || to > 240) return TS_E_BPM;
    if (to > 2 * from || from > 2 * to) return TS_E_RANGE;
    return 0;
}

uint32_t tsrsmplen(uint32_t len, uint32_t p)
{
    if (p == 0x10000) return len;
    uint64_t n = ((uint64_t)len << 16) + p - 1;
    return (uint32_t)(n / p);
}

void tsrsmp(const int16_t *s, uint32_t n, uint32_t pos, unsigned count, uint32_t p, int16_t *out)
{
    for (unsigned k = 0; k < count; k++, pos++) {
        uint64_t a = (uint64_t)pos * p;
        uint32_t i = (uint32_t)(a >> 16);
        uint16_t f = (uint16_t)a;
        int32_t x0 = i < n ? s[i] : 0, x1 = i + 1 < n ? s[i + 1] : 0;
        int32_t d = (int16_t)((x1 >> 1) - (x0 >> 1));
        int32_t prod = d * (int32_t)(f >> 1);
        out[k] = (int16_t)(x0 + (int16_t)(prod >> 14));
    }
}

static int16_t *load(const TSSRC *s, uint32_t base, uint32_t n)
{
    int16_t *b = malloc((size_t)n * 2 + 2);
    for (uint32_t i = 0; i < n; i += 0x800) {
        unsigned c = n - i > 0x800 ? 0x800 : (unsigned)(n - i);
        ostsdma(base + i, b + i, c, 1);
    }
    (void)s;
    return b;
}

int tsproc(const TSSRC *s, const TSREQ *rq, int *slot)
{
    *slot = -1;
    if (!s->present || s->busy) return TS_E_NOSOUND;
    int e = tschk(rq->from, rq->to);
    if (e) return e;
    if (s->end < s->start || s->end == s->start) return TS_E_NOSOUND;
    uint32_t srcn = s->end - s->start;
    uint32_t inn = tsrsmplen(srcn, rq->pitch);
    uint32_t outn = (uint32_t)tsoutlen(inn, rq->from, rq->to);
    if (!outn) return TS_E_NOSOUND;
    uint32_t alloc = outn < 0x1B9 ? 0x1B9 : outn;
    if (ostsbusy() || ostsdsptake()) return TS_E_BUSY;
    int rc = 0;
    char name[17];
    uint32_t dst;
    if (ostsfree() < ((uint64_t)alloc << (s->stereo ? 1 : 0))) { rc = TS_E_MEM; goto rel; }
    if (ostsnm(s->name, name)) { rc = TS_E_NAME; goto rel; }
    *slot = ostsnew(name, alloc, s->stereo, &dst);
    if (*slot < 0) { rc = TS_E_MEM; goto rel; }
    for (int ch = 0; ch <= s->stereo; ch++) {
        uint32_t base = s->addr + s->start + (ch ? s->roff : 0);
        int16_t *src = load(s, base, srcn), *in = src;
        if (rq->pitch != 0x10000) {
            in = malloc((size_t)inn * 2 + 2);
            tsrsmp(src, srcn, 0, inn, rq->pitch, in);
        }
        int16_t *out = calloc(alloc + 2048, 2);
        tsstr(in, inn, rq->from, rq->to, rq->mode ? TS_MUSIC : TS_DRUMS, (enum tsquality)(rq->quality ? TS_HIGH : TS_FAST), out);
        for (uint32_t i = 0; i < alloc; i += 0x800) {
            unsigned c = alloc - i > 0x800 ? 0x800 : (unsigned)(alloc - i);
            ostsdma(dst + (ch ? alloc : 0) + i, out + i, c, 0);
            if (ostspollabort()) rc = -1;
        }
        free(out);
        if (in != src) free(in);
        free(src);
        if (rc) break;
    }
    if (rc) goto fail;
    ostssetdesc(*slot, s, outn);
    if (rq->makecur && ostsmakecur(*slot, rq->to)) { rc = -1; goto fail; }
    goto rel;
fail:
    ostsfreeslot(*slot);
    *slot = -1;
rel:
    ostsdsprelease();
    return rc;
}
