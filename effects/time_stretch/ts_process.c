#include "ts_process.h"
#include "time_stretch.h"
#include <stdlib.h>

int ts_check(int from, int to)
{
    if (from < 40 || from > 240 || to < 40 || to > 240) return TS_E_BPM;
    if (to > 2 * from || from > 2 * to) return TS_E_RANGE;
    return 0;
}

uint32_t ts_resampled_length(uint32_t len, uint32_t p)
{
    if (p == 0x10000) return len;
    uint64_t n = ((uint64_t)len << 16) + p - 1;
    return (uint32_t)(n / p);
}

void ts_resample(const int16_t *s, uint32_t n, uint32_t pos, unsigned count, uint32_t p, int16_t *out)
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

static int16_t *load(const ts_source_t *s, uint32_t base, uint32_t n)
{
    int16_t *b = malloc((size_t)n * 2 + 2);
    for (uint32_t i = 0; i < n; i += 0x800) {
        unsigned c = n - i > 0x800 ? 0x800 : (unsigned)(n - i);
        os_ts_dma(base + i, b + i, c, 1);
    }
    (void)s;
    return b;
}

int ts_process(const ts_source_t *s, const ts_request_t *rq, int *slot)
{
    *slot = -1;
    if (!s->present || s->busy) return TS_E_NOSOUND;
    int e = ts_check(rq->from, rq->to);
    if (e) return e;
    if (s->end < s->start || s->end == s->start) return TS_E_NOSOUND;
    uint32_t src_n = s->end - s->start;
    uint32_t in_n = ts_resampled_length(src_n, rq->pitch);
    uint32_t out_n = (uint32_t)ts_output_length(in_n, rq->from, rq->to);
    if (!out_n) return TS_E_NOSOUND;
    uint32_t alloc = out_n < 0x1B9 ? 0x1B9 : out_n;
    if (os_ts_busy() || os_ts_dsp_take()) return TS_E_BUSY;
    int rc = 0;
    char name[17];
    uint32_t dst;
    if (os_ts_free() < ((uint64_t)alloc << (s->stereo ? 1 : 0))) { rc = TS_E_MEM; goto rel; }
    if (os_ts_name(s->name, name)) { rc = TS_E_NAME; goto rel; }
    *slot = os_ts_new(name, alloc, s->stereo, &dst);
    if (*slot < 0) { rc = TS_E_MEM; goto rel; }
    for (int ch = 0; ch <= s->stereo; ch++) {
        uint32_t base = s->addr + s->start + (ch ? s->roff : 0);
        int16_t *src = load(s, base, src_n), *in = src;
        if (rq->pitch != 0x10000) {
            in = malloc((size_t)in_n * 2 + 2);
            ts_resample(src, src_n, 0, in_n, rq->pitch, in);
        }
        int16_t *out = calloc(alloc + 2048, 2);
        ts_stretch(in, in_n, rq->from, rq->to, rq->mode ? TS_MUSIC : TS_DRUMS, (enum ts_quality)(rq->quality ? TS_HIGH : TS_FAST), out);
        for (uint32_t i = 0; i < alloc; i += 0x800) {
            unsigned c = alloc - i > 0x800 ? 0x800 : (unsigned)(alloc - i);
            os_ts_dma(dst + (ch ? alloc : 0) + i, out + i, c, 0);
            if (os_ts_poll_abort()) rc = -1;
        }
        free(out);
        if (in != src) free(in);
        free(src);
        if (rc) break;
    }
    if (rc) goto fail;
    os_ts_set_desc(*slot, s, out_n);
    if (rq->make_current && os_ts_make_current(*slot, rq->to)) { rc = -1; goto fail; }
    goto rel;
fail:
    os_ts_free_slot(*slot);
    *slot = -1;
rel:
    os_ts_dsp_release();
    return rc;
}
