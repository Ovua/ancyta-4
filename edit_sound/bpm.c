#include <string.h>
#include "bpm.h"

#define BIN         882
#define MINLEN      88200u
#define FULLLEN     882000u
#define MAXPOS      0xE0000u
#define WINDOW      400
#define MINWIN      100
#define LAGMIN      12
#define LAGMAX      75
#define BPMMIN      40
#define BPMMAX      240
#define CUR         11
#define CACHE_START 0x40
#define CACHE_BYTES 508
#define CACHE_HEAD  52
#define CACHE_TAIL  0x7FE0
#define MANUAL      0x8000
#define DRAW_X      98
#define DRAW_Y      1
#define FLD_BPM     5
#define NSLOTS      64

static const uint8_t isqrt[129] = {
    0, 8, 11, 13, 16, 17, 19, 21, 22, 24, 25, 26, 27, 28, 29, 30, 32, 32, 33, 34,
    35, 36, 37, 38, 39, 40, 40, 41, 42, 43, 43, 44, 45, 45, 46, 47, 48, 48, 49, 49,
    50, 51, 51, 52, 53, 53, 54, 54, 55, 56, 56, 57, 57, 58, 58, 59, 59, 60, 60, 61,
    61, 62, 62, 63, 64, 64, 64, 65, 65, 66, 66, 67, 67, 68, 68, 69, 69, 70, 70, 71,
    71, 72, 72, 72, 73, 73, 74, 74, 75, 75, 75, 76, 76, 77, 77, 77, 78, 78, 79, 79,
    80, 80, 80, 81, 81, 81, 82, 82, 83, 83, 83, 84, 84, 85, 85, 85, 86, 86, 86, 87,
    87, 88, 88, 88, 89, 89, 89, 90, 90
};

static const uint8_t prior[LAGMAX - LAGMIN + 1] = {
    139, 154, 168, 180, 192, 202, 211, 219, 226, 233, 238, 242, 246, 249, 251, 253,
    254, 255, 255, 255, 254, 253, 252, 251, 249, 247, 245, 243, 240, 238, 235, 232,
    229, 226, 223, 220, 217, 214, 211, 208, 205, 202, 199, 196, 192, 189, 186, 183,
    180, 177, 174, 171, 168, 166, 163, 160, 157, 154, 152, 149, 147, 144, 141, 139
};

void bpmclear(BPMED *e)
{
    e->manual = 0;
    bpmcache[CUR] = 0;
}

int bpmvisible(const BPMED *e)
{
    return e->end >= e->start && e->end - e->start >= MINLEN;
}

void bpmbegin(BPMED *e)
{
    bw->active = 0;
    if (e->request != 1 || e->manual || e->zoom || e->viewst || e->viewlen != e->length)
        return;
    bpmclear(e);
    if (e->length < MINLEN)
        return;

    if (e->length >= FULLLEN)
        bw->n = BPM_NMAX;
    else
        bw->n = (e->length + BIN - 1) / BIN;
    bw->active = 1;

    memset(bw->feat, 0, sizeof bw->feat + sizeof bw->act);
    memset(bw->cross, 0, sizeof bw->cross);
    bw->wpos = 0;
    bw->hits = 0;
    bw->pass = 0;
    bw->exact = 0;
    bw->max = 0;
    bw->s.sum = 0;
}

static unsigned absdiff(int16_t a, int16_t b)
{
    return a >= b ? (uint16_t)(a - b) : (uint16_t)(b - a);
}

/* one value every 8 samples: peak level, peak change and zero crossings per 20 ms bin */
void bpmblock(BPMED *e)
{
    uint32_t pos = e->position + e->shortsec;
    uint16_t bin, left, n;
    const int16_t *s;
    int16_t dc, v;
    unsigned m;

    if (bw->active != 1 || e->block <= e->shortsec || pos >= MAXPOS)
        return;

    bin = pos / BIN;
    left = BIN - pos % BIN;
    s = bpmsmp + e->shortsec + e->shortfrac / 2 + (e->channel ? 0x1800 : 0);
    n = e->block - e->shortsec;
    dc = bw->s.dc[e->channel ? 1 : 0];

    while (bin < bw->n && n) {
        v = *s;
        if ((v ^ dc) < 0 && bw->cross[bin] != 255)
            bw->cross[bin]++;

        m = absdiff(v, dc) >> 8;
        if (m > 128)
            m = 128;
        if (m > bw->act[bin])
            bw->act[bin] = m;

        dc = v;
        m = (uint16_t)(v < 0 ? -v : v) >> 8;
        if (m > bw->feat[bin])
            bw->feat[bin] = m;

        if (n <= 8)
            break;
        n -= 8;
        s += 8;
        left -= 8;
        if ((int16_t)left <= 0) {
            left += BIN;
            bin++;
        }
    }
    bw->s.dc[e->channel ? 1 : 0] = dc;
}

static uint16_t rise(void)
{
    uint16_t top = 0, held = 0, prev = 0, older = 0, a, m, r;
    int i;

    for (i = 0; i < bw->n; i++) {
        a = bw->feat[i];
        m = a;
        if (m < prev)
            m = prev;
        if (m < older)
            m = older;
        older = prev;
        prev = a;

        r = m >= held ? m - held : 0;
        held = m;
        bw->feat[i] = r;
        if (i >= 3 && r > top)
            top = r;
    }
    return top;
}

static void peaks(void)
{
    uint16_t lo = 0xFFFF, hi = 0, prev = 0, older = 0, a;
    int i, keep;

    bw->s.peak = 0;
    for (i = 0; i < bw->n; i++) {
        a = bw->feat[i];
        keep = a >= bw->thr && a >= prev && a >= older;
        if (keep && i + 1 < bw->n)
            keep = a > bw->feat[i + 1] && (i + 2 >= bw->n || a > bw->feat[i + 2]);

        if (keep) {
            bw->hits++;
            if (a < lo)
                lo = a;
            if (a > hi)
                hi = a;
            bw->feat[i] = isqrt[a > 128 ? 128 : a];
        } else {
            bw->feat[i] = 0;
        }
        bw->norm += bw->feat[i] * bw->feat[i];
        older = prev;
        prev = a;
    }
    bw->s.peak = hi;
    bw->exact = (uint16_t)(lo * 20) >= (uint16_t)(hi * 19);
}

static uint16_t pulse(void)
{
    uint16_t step, end, sum, cnt, idx, a, v, top = 0, t;
    uint32_t total = 0;

    step = (bw->test << 4) + (int16_t)((int16_t)bw->offset * 16 / (int16_t)bw->match);
    end = bw->n << 4;
    bw->rlag = step;
    bw->rmatch = end;

    for (t = 0; t < bw->test; t++) {
        uint16_t p = t << 4;

        sum = cnt = 0;
        for (;;) {
            idx = (uint16_t)(p + 8) >> 4;
            if (idx >= bw->n)
                break;
            a = bw->feat[idx];
            if (idx && a < bw->feat[idx - 1])
                a = bw->feat[idx - 1];
            if (idx + 1 < bw->n && a < bw->feat[idx + 1])
                a = bw->feat[idx + 1];
            sum += a;
            cnt++;
            p += step;
            if (p >= end)
                break;
        }
        if (cnt < 3)
            continue;
        v = (uint32_t)sum * sum / (uint16_t)(cnt << 4);
        total += v;
        if (v > top)
            top = v;
    }
    bw->rtest = t;
    bw->rscore = total;
    bw->rbest = (bw->rbest & 0xFFFF0000u) | top;
    return top - (uint16_t)(total / bw->test);
}

static uint32_t rank(void)
{
    return ((uint32_t)pulse() << 6) + bw->total;
}

static void keepcand(uint32_t r)
{
    BPMCAND *c = &bw->cand[bw->test - LAGMIN];

    c->rank = r;
    c->total = bw->total;
    c->match = bw->match;
    c->offset = bw->offset;
}

static void loadcand(uint16_t lag)
{
    BPMCAND *c = &bw->cand[lag - LAGMIN];

    bw->bestprim = c->total;
    bw->bestmatch = c->match;
    bw->bestoff = c->offset;
}

static uint32_t weigh(uint32_t score, uint16_t lag)
{
    score >>= 8;
    if (score > 0xFFFF)
        score = 0xFFFF;
    return bpmbaseprior(score * prior[lag - LAGMIN], lag);
}

static int near2(int a, int b)
{
    int d = a - b;

    return d >= -2 && d <= 2;
}

static void octave(void)
{
    uint16_t lag = bw->lag, l;
    uint32_t s;

    if (!bw->best || lag < LAGMIN || lag > LAGMAX)
        return;
    if (bw->exact == 1 && lag < 19)
        return;

    bw->layer = lag;
    bw->period = lag;
    bw->score = weigh(bw->best, lag);

    for (l = LAGMIN; l <= LAGMAX; l++) {
        if (!near2(2 * l, lag) && !near2(2 * lag, l))
            continue;
        if (!bw->cand[l - LAGMIN].rank)
            continue;
        s = weigh(bw->cand[l - LAGMIN].rank, l);
        if (s <= bw->score)
            continue;
        bw->primary = s;
        loadcand(l);
        if (!bpmbaseok())
            continue;
        bw->score = bw->primary;
        bw->period = l;
    }
    bw->lag = bw->period;
    loadcand(bw->lag);
}

static uint32_t correlate(uint16_t lag, uint16_t step)
{
    uint16_t layer, i, j;
    uint32_t total = 0, part;
    unsigned w;

    bw->rmatch = 0;
    for (layer = 1; layer <= step; layer <<= 1) {
        bw->test = layer;
        part = 0;
        i = (uint16_t)(lag * layer + step / 2) / step;
        for (j = 0; i < bw->n; i++, j++) {
            uint16_t p = bw->feat[i] * bw->feat[j];

            if (p) {
                bw->rmatch++;
                part += p;
            }
        }
        bw->rscore = part;
        for (w = step; w > layer; w >>= 1)
            part <<= 1;
        total += part;
    }
    bw->test = layer;
    return total;
}

static int refine(BPMED *e, uint16_t *period)
{
    uint16_t step = 8, centre, d;
    uint32_t sum;

    for (;;) {
        bw->exact = step;
        centre = (uint16_t)(*period + (step == 8 ? 16 : 32)) >> (step == 8 ? 5 : 6);
        bw->bestoff = centre;
        bw->rtest = centre - step;
        bw->rbest = 0;
        bw->rlag = 0;
        bw->rdist = 9;

        do {
            osscankey(e);
            if (e->scankey)
                return -1;
            sum = correlate(bw->rtest, step);
            bw->s.sum = sum;
            d = (int16_t)(centre - bw->rtest) < 0 ? bw->rtest - centre : centre - bw->rtest;
            if (bw->rmatch >= 3 && (sum > bw->rbest || (sum == bw->rbest && d < bw->rdist))) {
                bw->rbest = sum;
                bw->rlag = bw->rtest;
                bw->rdist = d;
            }
            bw->rtest++;
        } while (bw->rtest <= (uint16_t)(centre + step));

        if (bw->rlag) {
            *period = bw->rlag << (step == 8 ? 5 : 6);
            return 0;
        }
        if (step != 8)
            return 0;
        step = 4;
    }
}

static int candidates(BPMED *e)
{
    uint32_t sc, r;

    bw->test = LAGMIN;
    bw->max = LAGMAX;
    do {
        bw->total = 0;
        bw->match = 0;
        bw->offset = 0;
        for (bw->layer = 1; bw->layer <= 3; bw->layer++) {
            osscankey(e);
            if (e->scankey)
                return -1;
            bw->period = bw->test * bw->layer;
            bpmbaselayer();
            sc = bw->score;
            if (bw->layer == 1) {
                bw->primary = sc;
                sc <<= 1;
            }
            bw->total += sc;
        }

        if (bw->match >= 3) {
            bw->s.sum += bw->total;
            if (bw->primary << 2 >= bw->norm) {
                r = rank();
                keepcand(r);
                if (r > bw->best) {
                    bw->best = r;
                    bw->lag = bw->test;
                    bw->bestprim = bw->total;
                    bw->bestmatch = bw->match;
                    bw->bestoff = bw->offset;
                }
            }
        }
        bw->test++;
    } while (bw->test <= bw->max);
    return 0;
}

static int estimate(BPMED *e)
{
    uint16_t top, period, b;

    bw->lag = 0;
    bw->hits = 0;
    bw->s.sum = 0;
    bw->norm = 0;
    bw->best = 0;
    bw->bestprim = 0;
    memset(bw->cand, 0, sizeof bw->cand);

    if (bw->pass == 0) {
        top = rise();
        if ((uint16_t)(top << 2) < bw->max)
            return 0;
    } else {
        top = bpmbaseact();
    }
    if (top < 3)
        return 0;

    bw->thr = top / 12;
    if (bw->thr < (bw->pass ? 1 : 2))
        bw->thr = bw->pass ? 1 : 2;
    peaks();
    bpmbasehits();
    bw->s.sum = 0;
    if (bw->hits < 4)
        return 0;

    if (candidates(e))
        return -1;
    octave();
    if (!bpmbaseok())
        return 0;
    if (!bw->best)
        return -1;

    period = (int16_t)((int32_t)(int16_t)bw->bestoff * 256 / (int16_t)bw->bestmatch);
    period += bw->lag << 8;
    if (refine(e, &period))
        return -1;

    b = (768000u + (period >> 1)) / period;
    if (b < BPMMIN || b > BPMMAX)
        return 0;
    b = bpmbasetempo(b);
    bpmcache[CUR] = b;
    if (b >= 125 && b <= 200 && bw->pass == 1)
        return 0;
    return -1;
}

void bpmwindow(BPMED *e)
{
    if (bw->active != 1)
        return;
    bw->active = 0;
    bw->pass = 0;
    bpmbase();

    while (!estimate(e)) {
        if (e->scankey || bw->pass >= 2)
            return;
        bw->pass++;
    }
}

static void vote(void)
{
    uint8_t res = 0, a, b;
    int i, j;

    for (i = 0; i < bw->nvotes; i++) {
        a = bw->votes[i];
        if (!a)
            continue;
        if (!res)
            res = a;
        for (j = i + 1; j < bw->nvotes; j++) {
            b = bw->votes[j];
            if (b && (a > b ? a - b : b - a) <= 1) {
                bpmcache[CUR] = (a + b + 1) >> 1;
                return;
            }
        }
    }
    bpmcache[CUR] = res;
}

/* sounds over 8 s: 8 s windows, two that agree within 1 BPM decide */
void bpmfinish(BPMED *e)
{
    uint16_t left;

    if (bw->active != 1)
        return;
    if (bw->n <= WINDOW) {
        bpmwindow(e);
        return;
    }

    bw->wtotal = bw->n;
    bw->wpos = 0;
    memset(bw->votes, 0, sizeof bw->votes);
    bw->nvotes = 0;
    bw->wlen = 0;
    memcpy(bw->savefeat, bw->feat, sizeof bw->feat + sizeof bw->act);

    for (;;) {
        left = bw->wtotal - bw->wpos;
        if (left < WINDOW && bw->nvotes && (left < MINWIN || bw->votes[0] || bw->votes[1]))
            break;

        bw->wlen = left > WINDOW ? WINDOW : left;
        bw->n = bw->wlen;
        memcpy(bw->feat, bw->savefeat + bw->wpos, bw->wlen);
        memcpy(bw->act, bw->saveact + bw->wpos, bw->wlen);
        bpmclear(e);
        bw->active = 1;
        bpmwindow(e);
        if (e->scankey)
            return;

        bw->votes[bw->nvotes++] = bpmcache[CUR];
        bw->wpos += bw->wlen;
        if (bw->wpos >= bw->wtotal)
            break;
    }
    vote();
}

static uint8_t *side(uint16_t entry)
{
    uint16_t i = (uint16_t)(entry - CACHE_START) / CACHE_BYTES;

    return i < CACHE_HEAD ? bpmcache + 12 + i : bpmcache + CACHE_TAIL + i - CACHE_HEAD;
}

void bpmsave(uint16_t entry)
{
    *side(entry) = bpmcache[CUR];
}

void bpmload(BPMED *e, uint16_t entry)
{
    e->manual = (bpmcache[entry] | bpmcache[entry + 1] << 8) & MANUAL;
    bpmcache[CUR] = *side(entry);
}

void bpmdraw(const BPMED *e)
{
    unsigned v;
    int x;

    if (!bpmvisible(e))
        return;
    x = edtext(DRAW_X, DRAW_Y, "BPM");
    v = fxbpmadj(bpmcache[CUR], e->pitch);
    if (e->page == 0 && e->field == FLD_BPM && e->digits)
        v = e->draft;

    if (!v) {
        edtext(x, DRAW_Y, ":TAP");
        return;
    }
    x = edtext(x, DRAW_Y, e->manual ? ":" : "~");
    edint(x, DRAW_Y, v);
}

static int clampbpm(int v)
{
    if (v < BPMMIN)
        return BPMMIN;
    return v > BPMMAX ? BPMMAX : v;
}

void bpmset(BPMED *e, int v)
{
    uint16_t entry, *w;
    int i;

    if (!bpmvisible(e) || !e->count)
        return;
    if (v)
        v = clampbpm(v);
    bpmcache[CUR] = v;
    e->manual = v != 0;

    for (i = 0, entry = CACHE_START; i < NSLOTS; i++, entry += CACHE_BYTES) {
        w = (uint16_t *)(bpmcache + entry);
        if ((*w & ~MANUAL) != e->desc)
            continue;
        *side(entry) = bpmcache[CUR];
        *w &= ~MANUAL;
        if (e->manual)
            *w |= MANUAL;
    }
}

void bpmstep(BPMED *e, int step)
{
    int v;

    if (!bpmvisible(e) || !e->count || e->status)
        return;
    e->digits = 0;
    v = bpmcache[CUR] + step;
    if (v < BPMMIN)
        v = step > 0 ? BPMMIN : 0;
    else if (v > BPMMAX)
        v = BPMMAX;
    bpmset(e, v);
    edfastbpm(e);
}

void bpmcommit(BPMED *e)
{
    if (!bpmvisible(e) || !e->digits)
        return;
    bpmset(e, e->draft);
    e->digits = 0;
}

int bpmrequest(BPMED *e)
{
    if (!bpmvisible(e) || !e->count || e->status)
        return 0;
    edcommit(e);
    edzoomreset(e);
    e->manual = 0;
    e->request = 1;
    e->pending = 1;
    e->approx = 0;
    e->scankey = 0;
    edredraw(e);
    return 1;
}
