#include <stdlib.h>
#include "ts_process.h"
#include "time_stretch.h"

#define BPM_MIN     40
#define BPM_MAX     240
#define UNITY       0x10000
#define DMA_BLOCK   0x800
#define MIN_ALLOC   0x1B9

int tschk(int from, int to)
{
    if (from < BPM_MIN || from > BPM_MAX || to < BPM_MIN || to > BPM_MAX)
        return TS_EBPM;
    if (to > 2 * from || from > 2 * to)
        return TS_ERANGE;
    return 0;
}

uint32_t tsrsmplen(uint32_t len, uint32_t p)
{
    if (p == UNITY)
        return len;
    return (((uint64_t)len << 16) + p - 1) / p;
}

void tsrsmp(const int16_t *s, uint32_t n, uint32_t pos, unsigned count, uint32_t p, int16_t *out)
{
    uint64_t a;
    uint32_t i;
    uint16_t f;
    int32_t x0, x1, d;
    unsigned k;

    for (k = 0; k < count; k++, pos++) {
        a = (uint64_t)pos * p;
        i = a >> 16;
        f = a;
        x0 = i < n ? s[i] : 0;
        x1 = i + 1 < n ? s[i + 1] : 0;
        d = (int16_t)((x1 >> 1) - (x0 >> 1));
        out[k] = x0 + (int16_t)((d * (f >> 1)) >> 14);
    }
}

static void dmablocks(uint32_t addr, int16_t *buf, uint32_t n, int read, int *abort)
{
    uint32_t i;
    unsigned c;

    for (i = 0; i < n; i += DMA_BLOCK) {
        c = n - i > DMA_BLOCK ? DMA_BLOCK : n - i;
        ostsdma(addr + i, buf + i, c, read);
        if (abort && ostspollabort())
            *abort = 1;
    }
}

int tsproc(const TSSRC *s, const TSREQ *rq, int *slot)
{
    uint32_t srcn, inn, outn, alloc, dst;
    int16_t *src, *in, *out;
    char name[17];
    int err, ch, stop = 0;

    *slot = -1;
    if (!s->present || s->busy)
        return TS_ENOSND;
    err = tschk(rq->from, rq->to);
    if (err)
        return err;
    if (s->end <= s->start)
        return TS_ENOSND;

    srcn = s->end - s->start;
    inn = tsrsmplen(srcn, rq->pitch);
    outn = tsoutlen(inn, rq->from, rq->to);
    if (outn == 0)
        return TS_ENOSND;
    alloc = outn < MIN_ALLOC ? MIN_ALLOC : outn;

    if (ostsbusy() || ostsdsptake())
        return TS_EBUSY;

    if (ostsfree() < ((uint64_t)alloc << (s->stereo ? 1 : 0))) {
        err = TS_EMEM;
        goto done;
    }
    if (ostsnm(s->name, name)) {
        err = TS_ENAME;
        goto done;
    }
    *slot = ostsnew(name, alloc, s->stereo, &dst);
    if (*slot < 0) {
        err = TS_EMEM;
        goto done;
    }

    for (ch = 0; ch <= s->stereo && !stop; ch++) {
        src = malloc((size_t)srcn * 2 + 2);
        dmablocks(s->addr + s->start + (ch ? s->roff : 0), src, srcn, 1, 0);

        in = src;
        if (rq->pitch != UNITY) {
            in = malloc((size_t)inn * 2 + 2);
            tsrsmp(src, srcn, 0, inn, rq->pitch, in);
        }

        out = calloc(alloc + 2048, 2);
        tsstr(in, inn, rq->from, rq->to, rq->mode ? TS_MUSIC : TS_DRUMS,
              rq->quality ? TS_HIGH : TS_FAST, out);
        dmablocks(dst + (ch ? alloc : 0), out, alloc, 0, &stop);

        free(out);
        if (in != src)
            free(in);
        free(src);
    }

    if (!stop) {
        ostssetdesc(*slot, s, outn);
        if (!rq->makecur || !ostsmakecur(*slot, rq->to))
            goto done;
    }
    err = -1;
    ostsfreeslot(*slot);
    *slot = -1;
done:
    ostsdsprelease();
    return err;
}
