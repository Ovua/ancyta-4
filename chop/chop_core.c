#include <string.h>
#include "chop.h"

const char *const chopmsgs[] = {
    0,
    "INVALID REGIONS",
    "CHECK PAD RANGE / NOTE MAP",
    "STOP PLAYBACK BEFORE ADD",
    "NOT ENOUGH SOUND SLOTS",
    "NOT ENOUGH SAMPLE RAM",
    "CANNOT CREATE UNIQUE NAMES",
    "CANCELLED - PADS UNCHANGED",
    "MIN GAP LIMITS PAD COUNT",
};

int chopsplit(struct chop *c)
{
    struct wview *w = c->w;
    uint32_t len, step, pos;
    unsigned rem, acc = 0, i;

    if (c->parts < 1 || c->parts > MAX_SLICES || w->end < w->start)
        return -1;
    len = w->end - w->start;
    if (len < c->parts)
        return -1;

    step = len / c->parts;
    rem = len % c->parts;
    pos = w->start;
    for (i = 0; i <= c->parts; i++) {
        c->cut[i] = pos;
        pos += step;
        acc += rem;
        if (acc >= c->parts) {
            acc -= c->parts;
            pos++;
        }
    }
    return 0;
}

int checksizes(struct chop *c, uint32_t *total)
{
    uint32_t sum = 0, n;
    unsigned i;

    if (c->parts < 1 || c->parts > MAX_SLICES)
        return -1;

    for (i = 0; i < c->parts; i++) {
        if (c->cut[i + 1] < c->cut[i])
            return -1;
        n = c->cut[i + 1] - c->cut[i];
        if (n == 0)
            return -1;
        if (n < MIN_SLICE)
            n = MIN_SLICE;
        if (sum + n < sum)
            return -1;
        sum += n;
    }
    if (c->cut[c->parts] > c->w->length)
        return -1;

    *total = c->w->stereo ? sum * 2 : sum;
    return 0;
}

int pickpads(struct chop *c)
{
    unsigned first = c->bank * 16 + c->pad, i, j;
    int note;

    if (c->bank > 3 || c->pad > 15 || first + c->parts > 64)
        return -1;
    c->prog = curpgm();
    if (!c->prog)
        return -1;

    for (i = 0; i < c->parts; i++) {
        note = padnote(first + i) & 0xFF;
        if (note < NOTE_FIRST || note > NOTE_LAST)
            return -1;
        for (j = 0; j < i; j++)
            if (c->notes[j] == note)
                return -1;
        c->notes[i] = note;
    }
    return 0;
}

static int nextname(struct chop *c)
{
    const char *src = dname(c->w->desc);
    char *p;
    int n;

    do {
        if (++c->serial > 999)
            return -1;

        memset(c->name, 0, sizeof c->name);
        for (n = 0; n < 8 && src[n]; n++)
            c->name[n] = src[n];
        while (n > 0 && c->name[n - 1] == ' ')
            n--;

        p = c->name + n;
        memcpy(p, "_chop", 5);
        p += 5;
        if (c->serial >= 100)
            *p++ = '0' + c->serial / 100;
        if (c->serial >= 10)
            *p++ = '0' + c->serial / 10 % 10;
        *p = '0' + c->serial % 10;
    } while (!snamefree(c->name));

    return 0;
}

static int cancelled(struct chop *c)
{
    int k;

    if (keyready()) {
        k = keyread() & 0xFF;
        if (k == 'M' || k == KEY_F4)
            c->aborted = 1;
    }
    return c->aborted;
}

static int copyslice(struct chop *c, int id, uint32_t len, uint32_t alloc)
{
    uint32_t from = dbase(c->w->desc) + c->cut[c->made - 1];
    uint32_t to = dbase(sdesc(id));
    uint32_t done;
    uint16_t n;
    int ch;

    for (ch = 0; ch <= c->w->stereo; ch++) {
        for (done = 0; done < len; done += n) {
            if (cancelled(c))
                return -1;
            n = len - done > COPY_CHUNK ? COPY_CHUNK : len - done;
            smpcopy(from + done, to + done, n);
        }
        if (alloc > len)
            smpzero(to + len, alloc - len);

        from += c->w->length;
        to += alloc;
    }

    sset(id, dloopvol(c->w->desc), wtune(c), len);
    defmark(id);
    return 0;
}

int chopmake(struct chop *c)
{
    enum chopmsg msg = MSG_NONE;
    uint32_t total, len, alloc;
    unsigned i;
    int id;

    c->text = 0;
    c->made = 0;
    c->serial = 0;
    c->locked = 0;
    c->aborted = 0;

    if (!c->w->count || c->w->status || checksizes(c, &total)) {
        msg = MSG_BAD_REGIONS;
        goto fail;
    }
    if (pickpads(c)) {
        msg = MSG_BAD_PADS;
        goto fail;
    }
    if (seqbusy() || seqlocked() || vbusy()) {
        msg = MSG_BUSY;
        goto fail;
    }
    vstopall();
    if (dspgrab()) {
        msg = MSG_BUSY;
        goto fail;
    }
    c->locked = 1;
    seqlock(1);
    if (seqbusy() || vbusy()) {
        msg = MSG_BUSY;
        goto fail;
    }

    sflush();
    if (freeslots() < c->parts) {
        msg = MSG_NO_SLOTS;
        goto fail;
    }
    if (freesamps() < total) {
        msg = MSG_NO_RAM;
        goto fail;
    }

    while (c->made < c->parts) {
        c->progmode = 1;
        loaddraw(c);
        if (cancelled(c)) {
            msg = MSG_CANCELLED;
            goto fail;
        }
        if (nextname(c)) {
            msg = MSG_NO_NAMES;
            goto fail;
        }

        len = c->cut[c->made + 1] - c->cut[c->made];
        alloc = len < MIN_SLICE ? MIN_SLICE : len;
        id = salloc(c->name, alloc, c->w->stereo);
        if (id < 0) {
            msg = MSG_NO_RAM;
            goto fail;
        }
        c->ids[c->made++] = id;

        if (copyslice(c, id, len, alloc)) {
            msg = MSG_CANCELLED;
            goto fail;
        }
    }

    if (cancelled(c) || warmall(c) || c->aborted || c->w->lcderr) {
        msg = MSG_CANCELLED;
        goto fail;
    }
    if (curpgm() != c->prog) {
        msg = MSG_BAD_PADS;
        goto fail;
    }
    for (i = 0; i < c->parts; i++)
        *pgmsnd(c->prog, c->notes[i]) = c->ids[i];
    goto unlock;

fail:
    while (c->made > 0)
        sfree(c->ids[--c->made]);
unlock:
    if (c->locked) {
        vrestore();
        seqlock(0);
        dsprel();
        c->locked = 0;
    }
    if (c->w->count)
        c->w->base = dbase(c->w->desc);
    c->progmode = 0;
    c->msg = msg;
    c->text = chopmsgs[msg];
    if (msg)
        wchanged(c->w);
    return msg;
}

uint32_t colframe(const struct chop *c, unsigned col)
{
    uint32_t len = c->w->length;

    return len / PLOT_COLUMNS * col + len % PLOT_COLUMNS * col / PLOT_COLUMNS;
}

static int amplitude(const struct wview *w, int col)
{
    return (uint8_t)(w->peaks[2 * col + 1] - w->peaks[2 * col]);
}

static void setgap(struct chop *c)
{
    c->minfrm = ((uint32_t)c->gap * 441 + 9) / 10;
    if (!c->minfrm)
        c->minfrm = 1;
}

static void chktarget(struct chop *c)
{
    uint32_t len = c->w->end - c->w->start, used = 0;
    unsigned fit = 0;

    c->text = 0;
    c->limit = 0;
    if (!c->target)
        return;

    while (fit < c->target) {
        used += c->minfrm;
        if (used > len)
            break;
        fit++;
    }
    c->limit = fit ? fit : 1;
    if (c->limit < c->target)
        c->text = chopmsgs[MSG_GAP_LIMIT];
}

/* move each even cut to the strongest attack within a third of a slice */
void fittrans(struct chop *c)
{
    struct wview *w = c->w;
    uint32_t radius, lo, hi, f;
    int x, first, last, best, score, rise, center;
    unsigned k, dist, d;

    chktarget(c);
    if (c->limit) {
        c->parts = c->limit;
        chopsplit(c);
    }
    if (!c->limit || c->parts < 2)
        goto done;

    radius = (c->w->end - c->w->start) / c->parts / 3;
    for (k = 1; k < c->parts; k++) {
        center = wcol(w, c->cut[k]);
        lo = c->cut[k] - radius;
        hi = c->cut[k] + radius;
        if (c->cut[k - 1] + c->minfrm > lo)
            lo = c->cut[k - 1] + c->minfrm;
        if (c->cut[k + 1] - c->minfrm < hi)
            hi = c->cut[k + 1] - c->minfrm;

        first = wcol(w, lo);
        if (first == 0)
            first = 1;
        last = wcol(w, hi);

        best = 0;
        score = c->sense;
        dist = 0xFFFF;
        for (x = first; x <= last; x++) {
            rise = amplitude(w, x) - amplitude(w, x - 1);
            if (rise < score)
                continue;
            d = x > center ? x - center : center - x;
            if (rise == score && d >= dist)
                continue;
            score = rise;
            dist = d;
            best = x;
        }
        if (!best)
            continue;

        f = colframe(c, best);
        if (f >= lo && f <= hi)
            c->cut[k] = f;
    }
done:
    if (c->selected >= c->parts)
        c->selected = 0;
}

void chopdetect(struct chop *c)
{
    struct wview *w = c->w;
    uint32_t f, last;
    unsigned x, hold = 0;
    int prev = 0, a;

    if (w->pending) {
        c->redetect = 1;
        c->text = "WAIT FOR WAVE / STOP PLAYBACK";
        return;
    }
    c->redetect = 0;
    setgap(c);
    c->parts = 1;
    chopsplit(c);

    for (x = 0; x < PLOT_COLUMNS && c->parts < MAX_SLICES; x++) {
        a = amplitude(w, x);
        if (a - prev < c->sense || x < hold) {
            prev = a;
            continue;
        }
        prev = a;

        f = colframe(c, x);
        last = c->cut[c->parts - 1];
        if (f <= last || f >= w->end)
            continue;
        if (f - last < c->minfrm || w->end - f < c->minfrm)
            continue;

        c->cut[c->parts] = f;
        c->cut[c->parts + 1] = w->end;
        c->parts++;
        hold = x + 1;
    }

    fittrans(c);
}
