#include "editor.h"
#include "bpm.h"

#define COLS        236
#define ZERO        26
#define BLOCKMAX    2048
#define RIGHT       0x3000
#define POLLMASK    31

uint8_t sampletoy(int16_t v)
{
    uint16_t a = v < 0 ? -(uint16_t)v : (uint16_t)v;
    uint16_t y = ((uint32_t)a * 15 + 16384) / 32768;

    return ZERO + (v < 0 ? y : -y);
}

static int16_t fixed(int16_t v)
{
    return -(int16_t)((int32_t)v * 15 / 128) + ZERO * 256;
}

static uint16_t shorty(EDST *e, unsigned ch)
{
    const int16_t *s = bpmsmp + ch + e->shortidx;
    int16_t a = fixed(s[0]);

    if (e->shortfrac)
        a += (int16_t)((int32_t)(int16_t)(fixed(s[1]) - a) * (int16_t)e->shortfrac / (COLS - 1));
    return (uint16_t)(a + 128) >> 8;
}

static void scanshort(EDST *e)
{
    uint16_t a;

    e->column = 0;
    for (e->channel = 0;; e->channel++) {
        osdmashort(e->base + e->viewst + (e->channel ? e->length : 0),
                   e->channel ? e->viewlen * 2 : 0, e->viewlen);
        osscan(e);
        if (e->scankey)
            return;
        if (e->channel >= (uint16_t)e->stereo)
            break;
    }

    e->shortstep = e->viewlen - 1;
    e->shortidx = 0;
    e->shortfrac = 0;
    for (;;) {
        e->shortfirst = e->shortsec = shorty(e, 0);
        if (e->stereo) {
            a = shorty(e, e->viewlen);
            if (a < e->shortfirst)
                e->shortfirst = a;
            if (a > e->shortsec)
                e->shortsec = a;
        }
        e->peaks[2 * e->column] = e->shortfirst;
        e->peaks[2 * e->column + 1] = e->shortsec;
        if (++e->column >= COLS)
            return;

        e->shortfrac += e->shortstep;
        if (e->shortfrac >= COLS - 1) {
            e->shortfrac -= COLS - 1;
            e->shortidx++;
        }
        if (!(e->column & POLLMASK)) {
            osscan(e);
            if (e->scankey)
                return;
        }
    }
}

static int refill(EDST *e)
{
    uint32_t left = e->viewlen - e->position;

    e->block = left > BLOCKMAX ? BLOCKMAX : left;
    e->shortidx = e->block;
    e->shortfrac = 0;
    for (e->channel = 0;; e->channel++) {
        osdmaread(e->base + e->position + e->viewst + (e->channel ? e->length : 0),
                  e->channel ? RIGHT : 0, e->block);
        if (e->channel >= (uint16_t)e->stereo)
            break;
    }
    osscan(e);
    return e->scankey;
}

static void minmax(EDST *e)
{
    const int16_t *s = bpmsmp + e->shortfrac / 2 + (e->channel ? RIGHT / 2 : 0);
    uint16_t i;

    for (i = 0; i < e->block; i++) {
        if (s[i] < e->minimum)
            e->minimum = s[i];
        if (s[i] > e->maximum)
            e->maximum = s[i];
    }
}

/* min/max per column straight from sample RAM, also feeding the BPM analysis */
void scanraw(EDST *e)
{
    uint32_t avail;

    bpmbegin(e);
    if (e->status)
        return;
    if (e->viewlen <= COLS) {
        scanshort(e);
        return;
    }
    if (e->request != 1) {
        wavfast(e);
        return;
    }

    e->shortidx = 0;
    e->shortfrac = 0;
    e->column = 0;
    e->position = 0;
    e->boundary = 0;
    e->erracc = 0;
    e->quotient = e->viewlen / COLS;
    e->remainder = e->viewlen % COLS;

    while (e->column < COLS) {
        e->shortsec = 0;
        e->minimum = 32767;
        e->maximum = -32768;
        e->boundary += e->quotient;
        e->erracc += e->remainder;
        if (e->erracc >= COLS) {
            e->erracc -= COLS;
            e->boundary++;
        }

        while ((avail = e->boundary - e->position) != 0) {
            if (!e->shortidx) {
                if (refill(e))
                    return;
                continue;
            }
            e->block = avail > e->shortidx ? e->shortidx : avail;
            for (e->channel = 0;; e->channel++) {
                if (e->request == 1)
                    bpmblock(e);
                minmax(e);
                if (e->channel || !e->stereo)
                    break;
            }
            e->shortsec = (e->shortsec - e->block) & 7;
            e->shortidx -= e->block;
            e->position += e->block;
            e->shortfrac += e->block * 2;
        }

        e->peaks[2 * e->column] = sampletoy(e->maximum);
        e->peaks[2 * e->column + 1] = sampletoy(e->minimum);
        e->column++;
    }
}

int trywave(EDST *e)
{
    int done;

    if (e->status || !e->pending || seqlocked() || seqbusy() || vbusy())
        return 0;
    vstopall();
    if (dspgrab())
        return 0;
    if (vbusy() || seqlocked() || seqbusy()) {
        dsprel();
        return 0;
    }

    seqlock(1);
    oswavescan(e);
    done = !e->scankey && !e->lcderr && e->column == COLS;
    if (done) {
        if (e->request == 1)
            bpmfinish(e);
        if (!e->scankey) {
            cachestore(e);
            e->pending = 0;
            e->approx = 0;
        }
    }
    e->request = 0;
    vrestore();
    seqlock(0);
    dsprel();

    if (!e->scankey && !e->lcderr && e->column == COLS) {
        chopwaveready(e);
        edredraw(e);
    }
    return 1;
}
