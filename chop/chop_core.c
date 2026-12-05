#include <string.h>
#include "chop.h"

const char *const chop_messages[] = {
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

int chop_split_even(struct chop *c)
{
    struct wave_view *w = c->w;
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

int chop_check_sizes(struct chop *c, uint32_t *total)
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

int chop_pick_pads(struct chop *c)
{
    unsigned first = c->bank * 16 + c->pad, i, j;
    int note;

    if (c->bank > 3 || c->pad > 15 || first + c->parts > 64)
        return -1;
    c->prog = os_program_id();
    if (!c->prog)
        return -1;

    for (i = 0; i < c->parts; i++) {
        note = os_pad_note(first + i) & 0xFF;
        if (note < NOTE_FIRST || note > NOTE_LAST)
            return -1;
        for (j = 0; j < i; j++)
            if (c->notes[j] == note)
                return -1;
        c->notes[i] = note;
    }
    return 0;
}

static int next_name(struct chop *c)
{
    const char *src = os_desc_name(c->w->desc);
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
    } while (!os_sound_name_free(c->name));

    return 0;
}

static int cancelled(struct chop *c)
{
    int k;

    if (os_key_pending()) {
        k = os_key_read() & 0xFF;
        if (k == 'M' || k == KEY_F4)
            c->aborted = 1;
    }
    return c->aborted;
}

static int copy_slice(struct chop *c, int id, uint32_t len, uint32_t alloc)
{
    uint32_t from = os_desc_base(c->w->desc) + c->cut[c->made - 1];
    uint32_t to = os_desc_base(os_sound_desc(id));
    uint32_t done;
    uint16_t n;
    int ch;

    for (ch = 0; ch <= c->w->stereo; ch++) {
        for (done = 0; done < len; done += n) {
            if (cancelled(c))
                return -1;
            n = len - done > COPY_CHUNK ? COPY_CHUNK : len - done;
            os_sample_copy(from + done, to + done, n);
        }
        if (alloc > len)
            os_sample_zero(to + len, alloc - len);

        from += c->w->length;
        to += alloc;
    }

    os_sound_set(id, os_desc_loop_vol(c->w->desc), w_effective_tune(c), len);
    os_defaults_mark(id);
    return 0;
}

int chop_create(struct chop *c)
{
    enum chop_msg msg = MSG_NONE;
    uint32_t total, len, alloc;
    unsigned i;
    int id;

    c->text = 0;
    c->made = 0;
    c->serial = 0;
    c->busy_lock = 0;
    c->aborted = 0;

    if (!c->w->count || c->w->status || chop_check_sizes(c, &total)) {
        msg = MSG_BAD_REGIONS;
        goto fail;
    }
    if (chop_pick_pads(c)) {
        msg = MSG_BAD_PADS;
        goto fail;
    }
    if (os_seq_busy() || os_voices_busy()) {
        msg = MSG_BUSY;
        goto fail;
    }
    os_voices_release();
    if (os_dsp_grab()) {
        msg = MSG_BUSY;
        goto fail;
    }
    c->busy_lock = 1;
    os_seq_lock(1);
    if (os_seq_busy() || os_voices_busy()) {
        msg = MSG_BUSY;
        goto fail;
    }

    os_sound_flush();
    if (os_free_slots() < c->parts) {
        msg = MSG_NO_SLOTS;
        goto fail;
    }
    if (os_free_samples() < total) {
        msg = MSG_NO_RAM;
        goto fail;
    }

    while (c->made < c->parts) {
        c->progress_mode = 1;
        os_loading_draw(c);
        if (cancelled(c)) {
            msg = MSG_CANCELLED;
            goto fail;
        }
        if (next_name(c)) {
            msg = MSG_NO_NAMES;
            goto fail;
        }

        len = c->cut[c->made + 1] - c->cut[c->made];
        alloc = len < MIN_SLICE ? MIN_SLICE : len;
        id = os_sound_alloc(c->name, alloc, c->w->stereo);
        if (id < 0) {
            msg = MSG_NO_RAM;
            goto fail;
        }
        c->ids[c->made++] = id;

        if (copy_slice(c, id, len, alloc)) {
            msg = MSG_CANCELLED;
            goto fail;
        }
    }

    if (cancelled(c) || os_warm_all(c) || c->aborted || c->w->lcd_error) {
        msg = MSG_CANCELLED;
        goto fail;
    }
    if (os_program_id() != c->prog) {
        msg = MSG_BAD_PADS;
        goto fail;
    }
    for (i = 0; i < c->parts; i++)
        *os_program_pad_sound(c->prog, c->notes[i]) = c->ids[i];
    goto unlock;

fail:
    while (c->made > 0)
        os_sound_free(c->ids[--c->made]);
unlock:
    if (c->busy_lock) {
        os_seq_lock(0);
        os_dsp_release();
        c->busy_lock = 0;
    }
    if (c->w->count)
        c->w->base = os_desc_base(c->w->desc);
    c->progress_mode = 0;
    c->msg = msg;
    c->text = chop_messages[msg];
    if (msg)
        w_view_changed(c->w);
    return msg;
}

uint32_t chop_column_frame(const struct chop *c, unsigned col)
{
    uint32_t len = c->w->length;

    return len / PLOT_COLUMNS * col + len % PLOT_COLUMNS * col / PLOT_COLUMNS;
}

static int amplitude(const struct wave_view *w, int col)
{
    return (uint8_t)(w->peaks[2 * col + 1] - w->peaks[2 * col]);
}

static void set_min_gap(struct chop *c)
{
    c->min_frames = ((uint32_t)c->gap * 441 + 9) / 10;
    if (!c->min_frames)
        c->min_frames = 1;
}

static void check_target(struct chop *c)
{
    uint32_t len = c->w->end - c->w->start, used = 0;
    unsigned fit = 0;

    c->text = 0;
    c->limit = 0;
    if (!c->target)
        return;

    while (fit < c->target) {
        used += c->min_frames;
        if (used > len)
            break;
        fit++;
    }
    c->limit = fit ? fit : 1;
    if (c->limit < c->target)
        c->text = chop_messages[MSG_GAP_LIMIT];
}

/* move each even cut to the strongest attack within a third of a slice */
void chop_fit_transients(struct chop *c)
{
    struct wave_view *w = c->w;
    uint32_t radius, lo, hi, f;
    int x, first, last, best, score, rise, center;
    unsigned k, dist, d;

    check_target(c);
    if (c->limit) {
        c->parts = c->limit;
        chop_split_even(c);
    }
    if (!c->limit || c->parts < 2)
        goto done;

    radius = (c->w->end - c->w->start) / c->parts / 3;
    for (k = 1; k < c->parts; k++) {
        center = w_column(w, c->cut[k]);
        lo = c->cut[k] - radius;
        hi = c->cut[k] + radius;
        if (c->cut[k - 1] + c->min_frames > lo)
            lo = c->cut[k - 1] + c->min_frames;
        if (c->cut[k + 1] - c->min_frames < hi)
            hi = c->cut[k + 1] - c->min_frames;

        first = w_column(w, lo);
        if (first == 0)
            first = 1;
        last = w_column(w, hi);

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

        f = chop_column_frame(c, best);
        if (f >= lo && f <= hi)
            c->cut[k] = f;
    }
done:
    if (c->selected >= c->parts)
        c->selected = 0;
}

void chop_detect(struct chop *c)
{
    struct wave_view *w = c->w;
    uint32_t f, last;
    unsigned x, hold = 0;
    int prev = 0, a;

    if (w->pending) {
        c->redetect = 1;
        c->text = "WAIT FOR WAVE / STOP PLAYBACK";
        return;
    }
    c->redetect = 0;
    set_min_gap(c);
    c->parts = 1;
    chop_split_even(c);

    for (x = 0; x < PLOT_COLUMNS && c->parts < MAX_SLICES; x++) {
        a = amplitude(w, x);
        if (a - prev < c->sense || x < hold) {
            prev = a;
            continue;
        }
        prev = a;

        f = chop_column_frame(c, x);
        last = c->cut[c->parts - 1];
        if (f <= last || f >= w->end)
            continue;
        if (f - last < c->min_frames || w->end - f < c->min_frames)
            continue;

        c->cut[c->parts] = f;
        c->cut[c->parts + 1] = w->end;
        c->parts++;
        hold = x + 1;
    }

    chop_fit_transients(c);
}
