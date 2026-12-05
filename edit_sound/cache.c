#include <string.h>
#include "editor.h"
#include "bpm.h"

#define NSLOTS      64
#define SLOT0       0x40
#define SLOTLEN     508
#define FREE        0xFFFF
#define MANUAL      0x8000
#define HEAD        4
#define PEAKMID     0x1A
#define COLS        236
#define PLOTX       2
#define DESC0       0x4800
#define DESCLEN     36
#define MAXSEG      0x100

#define E_NAME      2
#define E_LEN       18
#define E_BASE      22
#define E_STEREO    26
#define E_VIEWST    28
#define E_VIEWLEN   32
#define E_PEAKS     36

static uint16_t get16(const uint8_t *p)
{
    return p[0] | p[1] << 8;
}

static uint32_t get32(const uint8_t *p)
{
    return get16(p) | (uint32_t)get16(p + 2) << 16;
}

static void put16(uint8_t *p, uint16_t v)
{
    p[0] = v;
    p[1] = v >> 8;
}

static void put32(uint8_t *p, uint32_t v)
{
    put16(p, v);
    put16(p + 2, v >> 16);
}

static uint8_t *slot(uint16_t i)
{
    return wcache + SLOT0 + i * SLOTLEN;
}

void cacheclear(void)
{
    int i;

    for (i = 0; i < NSLOTS; i++)
        put16(slot(i), FREE);
    put16(wcache, 0x5756);
    put16(wcache + 2, 0x3035);
    memset(wcache + 4, 0, 8);
    memset(wcache + 0x7F40, 0, 160);
    memset(wcache + 0x7FEC, 0, 16);
}

int coord(EDST *e, uint32_t frame)
{
    uint32_t f, acc = 0;
    int x = 0, i;

    if (!e->viewlen || frame < e->viewst)
        return PLOTX;
    f = frame - e->viewst;
    if (f >= e->viewlen)
        return PLOTX + COLS - 1;

    e->miny = f;
    e->maxy = f >> 16;
    for (i = 0; i < COLS - 1; i++) {
        acc += f;
        if (acc >= e->viewlen) {
            acc -= e->viewlen;
            x++;
        }
    }
    return x + PLOTX;
}

static int sameclip(const EDST *e, const uint8_t *s)
{
    return !memcmp(s + E_NAME, osdesc(e->desc), 16)
        && get32(s + E_LEN) == e->length
        && get32(s + E_BASE) == e->base
        && get16(s + E_STEREO) == (uint16_t)e->stereo;
}

static void overview(EDST *e)
{
    uint8_t *s = wcache + e->overview - E_LEN;
    uint32_t vs = e->viewst, vl = e->viewlen;
    unsigned x0, w, c, i;

    bpmload(e, e->overview - E_LEN);
    e->viewst = 0;
    e->viewlen = e->length;
    x0 = coord(e, vs) - PLOTX;
    w = coord(e, vs + vl) - PLOTX - x0;

    for (c = 0; c < COLS; c++) {
        i = (uint32_t)c * w / (COLS - 1) + x0;
        e->peaks[2 * c] = s[E_PEAKS + 2 * i];
        e->peaks[2 * c + 1] = s[E_PEAKS + 2 * i + 1];
    }
    e->viewst = vs;
    e->viewlen = vl;
    e->approx = 1;
}

void cachefetch(EDST *e)
{
    uint8_t *s;
    int i;

    e->pending = 1;
    e->approx = 0;
    e->overview = 0xFFFF;

    for (i = 0; i < NSLOTS; i++) {
        s = slot(i);
        if ((get16(s) & ~MANUAL) != e->desc || !sameclip(e, s))
            continue;
        if (!get32(s + E_VIEWST) && get32(s + E_VIEWLEN) == e->length)
            e->overview = s - wcache + E_LEN;
        if (get32(s + E_VIEWST) != e->viewst || get32(s + E_VIEWLEN) != e->viewlen)
            continue;

        bpmload(e, s - wcache);
        memcpy(e->peaks, s + E_PEAKS, sizeof e->peaks);
        e->pending = 0;
        return;
    }
    if (e->overview != 0xFFFF)
        overview(e);
}

static int isoverview(const uint8_t *s)
{
    return get16(s) != FREE && !get32(s + E_VIEWST) && get32(s + E_LEN) == get32(s + E_VIEWLEN);
}

/* reuse this view's slot, else a free one, else the oldest zoomed view; full views are kept */
static int pickslot(EDST *e)
{
    uint16_t i, n, head;
    uint8_t *s;

    for (i = 0; i < NSLOTS; i++) {
        s = slot(i);
        if (get16(s) != FREE && (get16(s) & ~MANUAL) == e->desc
            && get32(s + E_VIEWST) == e->viewst && get32(s + E_VIEWLEN) == e->viewlen)
            return i;
    }
    for (i = 0; i < NSLOTS; i++)
        if (get16(slot(i)) == FREE)
            return i;

    head = get16(wcache + HEAD);
    if (head >= NSLOTS)
        head = 0;
    for (n = 0; n < NSLOTS; n++) {
        if (!isoverview(slot(head)))
            break;
        if (++head >= NSLOTS)
            head = 0;
    }
    if (n == NSLOTS && (e->zoom || e->viewst || e->viewlen != e->length))
        return -1;
    put16(wcache + HEAD, head + 1 >= NSLOTS ? 0 : head + 1);
    return head;
}

void cachestore(EDST *e)
{
    int i = pickslot(e);
    uint8_t *s;

    if (i < 0)
        return;
    s = slot(i);
    e->cacheslot = s - wcache;
    put16(s, FREE);
    memcpy(s + E_NAME, osdesc(e->desc), 16);
    put32(s + E_LEN, e->length);
    put32(s + E_BASE, e->base);
    put16(s + E_STEREO, e->stereo);
    put32(s + E_VIEWST, e->viewst);
    put32(s + E_VIEWLEN, e->viewlen);
    memcpy(s + E_PEAKS, e->peaks, sizeof e->peaks);
    bpmsave(e->cacheslot);
    put16(s, e->desc | (e->manual ? MANUAL : 0));
}

static int fits(const EDST *e)
{
    uint32_t top = e->base + e->length;
    uint16_t cap = ossmpunits;

    if (e->stereo)
        top += e->length;
    cap = cap && cap <= 16 ? cap << 4 : MAXSEG;
    return (top >> 16) < cap || ((top >> 16) == cap && !(top & 0xFFFF));
}

void edload(EDST *e)
{
    const uint8_t *d;

    bpmclear(e);
    e->progmode = 0;
    e->playvoice = 0xFFFF;
    e->zoom = 0;
    e->viewst = 0;
    e->status = 1;
    e->pending = 0;
    e->scankey = 0;
    memset(e->peaks, PEAKMID, sizeof e->peaks);
    if (!e->count)
        return;

    e->desc = DESC0 + e->index[e->select] * DESCLEN;
    d = osdesc(e->desc);
    e->length = get32(d + 0x1C);
    e->viewlen = e->length;
    if (!e->length || e->length >> 16 >= MAXSEG)
        return;
    if (get32(d + 0x20) >> 16 >= MAXSEG)
        return;
    e->base = get32(d + 0x20);
    e->stereo = d[0x13] != 0;
    if (!fits(e))
        return;

    sounddefaults((e->desc - DESC0) / DESCLEN);
    e->start = get32(d + 0x14);
    e->end = get32(d + 0x18);
    if (e->end > e->length || e->end < e->start)
        return;

    e->status = 0;
    cachefetch(e);
    if (e->page == PG_WAVE && e->field == FLD_BPM && !bpmvisible(e))
        e->field = FLD_NAME;
}
