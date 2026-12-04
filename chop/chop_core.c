#include "chop.h"
#include <string.h>

const char *const CHOP_MESSAGES[] = {
    0, "INVALID REGIONS", "CHECK PAD RANGE / NOTE MAP", "STOP PLAYBACK BEFORE ADD", "NOT ENOUGH SOUND SLOTS",
    "NOT ENOUGH SAMPLE RAM", "CANNOT CREATE UNIQUE NAMES", "CANCELLED - PADS UNCHANGED", "MIN GAP LIMITS PAD COUNT",
};

int chop_partition(chop_t *c)
{
    editor_view_t *e = c->ed;
    if (c->parts < 1 || c->parts > CHOP_MAX || e->end < e->start) return -1;
    uint32_t span = e->end - e->start;
    if (span < c->parts) return -1;
    c->quot = span / c->parts;
    c->rem = (uint16_t)(span % c->parts);
    c->acc = 0;
    uint32_t p = e->start;
    for (unsigned i = 0; i <= c->parts; i++) {
        c->bound[i] = p;
        p += c->quot;
        c->acc = (uint16_t)(c->acc + c->rem);
        if (c->acc >= c->parts) {
            c->acc = (uint16_t)(c->acc - c->parts);
            p++;
        }
    }
    return 0;
}

int chop_measure(chop_t *c)
{
    if (c->parts < 1 || c->parts > CHOP_MAX) return -1;
    uint32_t t = 0;
    for (unsigned i = 0; i < c->parts; i++) {
        if (c->bound[i + 1] < c->bound[i]) return -1;
        uint32_t n = c->bound[i + 1] - c->bound[i];
        if (!n) return -1;
        if (n < CHOP_MIN_FRAMES) n = CHOP_MIN_FRAMES;
        if (t + n < t) return -1;
        t += n;
    }
    if (c->bound[c->parts] > c->ed->length) return -1;
    if (c->ed->stereo) t <<= 1;
    c->total = t;
    return 0;
}

int chop_destinations(chop_t *c)
{
    if (c->bank > 3 || c->pad > 15) return -1;
    unsigned first = c->bank * 16u + c->pad;
    if (first + c->parts > 64) return -1;
    c->prog = os_program_id();
    if (!c->prog) return -1;
    for (unsigned i = 0; i < c->parts; i++) {
        int n = os_pad_note((int)(first + i)) & 0xFF;
        if (n < NOTE_FIRST || n > NOTE_LAST) return -1;
        for (unsigned j = 0; j < i; j++)
            if (c->notes[j] == n) return -1;
        c->notes[i] = (uint8_t)n;
    }
    return 0;
}

int chop_name(chop_t *c)
{
    for (;;) {
        if (++c->serial > 999) return -1;
        memset(c->name, 0, sizeof c->name);
        const char *src = os_sound_desc_name(c->ed->desc);
        int n = 0;
        while (n < 8 && src[n]) {
            c->name[n] = src[n];
            n++;
        }
        while (n > 0 && c->name[n - 1] == ' ') n--;
        memcpy(c->name + n, "_chop", 5);
        n += 5;
        unsigned s = c->serial;
        if (s / 100) c->name[n++] = (char)('0' + s / 100);
        if (s >= 100 || (s % 100) / 10) c->name[n++] = (char)('0' + (s % 100) / 10);
        c->name[n] = (char)('0' + s % 10);
        if (os_sound_name_free(c->name)) return 0;
    }
}

static int cancel_check(chop_t *c)
{
    if (os_key_pending()) {
        int k = os_key_read() & 0xFF;
        if (k == 'M' || k == 0x75) c->abort = 1;
    }
    return c->abort;
}

static int copy_part(chop_t *c, int id)
{
    uint16_t dest = os_sound_desc(id);
    uint32_t sb = os_sound_desc_base(c->ed->desc), db = os_sound_desc_base(dest);
    for (int ch = 0; ch <= c->ed->stereo; ch++) {
        uint32_t src = sb + c->bound[c->made - 1] + (ch ? c->ed->length : 0);
        uint32_t dst = db + (ch ? c->alloc : 0);
        uint32_t pos = 0, remain = c->len;
        while (remain) {
            if (cancel_check(c)) return -1;
            uint16_t n = remain > 0x2400 ? 0x2400 : (uint16_t)remain;
            os_sample_copy(src + pos, dst + pos, n);
            pos += n;
            remain -= n;
        }
        if (c->alloc > c->len) os_sample_zero(dst + c->len, (uint16_t)(c->alloc - c->len));
    }
    os_sound_set(id, os_sound_loop_vol(c->ed->desc), chop_effective_tune(c), c->len);
    os_defaults_mark(id);
    return 0;
}

int chop_create(chop_t *c)
{
    int msg = CHOP_OK;
    c->message = 0;
    c->made = c->lock = c->abort = c->serial = 0;
    if (!c->ed->count || c->ed->status || chop_measure(c)) {
        msg = CHOP_BAD_REGIONS;
        goto error;
    }
    if (chop_destinations(c)) {
        msg = CHOP_BAD_PADS;
        goto error;
    }
    if (os_seq_busy() || os_voices_busy()) {
        msg = CHOP_BUSY;
        goto error;
    }
    os_voices_release();
    if (os_dsp_grab()) {
        msg = CHOP_BUSY;
        goto error;
    }
    c->lock = 1;
    os_seq_lock(1);
    if (os_seq_busy() || os_voices_busy()) {
        msg = CHOP_BUSY;
        goto error;
    }
    os_sound_flush();
    if (os_free_slots() < c->parts) {
        msg = CHOP_NO_SLOTS;
        goto error;
    }
    if (os_free_samples() < c->total) {
        msg = CHOP_NO_RAM;
        goto error;
    }
    while (c->made < c->parts) {
        c->progress_mode = 1;
        os_loading_draw(c);
        if (cancel_check(c)) {
            msg = CHOP_CANCELLED;
            goto error;
        }
        if (chop_name(c)) {
            msg = CHOP_NO_NAMES;
            goto error;
        }
        c->len = c->bound[c->made + 1] - c->bound[c->made];
        c->alloc = c->len < CHOP_MIN_FRAMES ? CHOP_MIN_FRAMES : c->len;
        int id = os_sound_alloc(c->name, c->alloc, c->ed->stereo);
        if (id < 0) {
            msg = CHOP_NO_RAM;
            goto error;
        }
        c->ids[c->made++] = (uint8_t)id;
        if (copy_part(c, id)) {
            msg = CHOP_CANCELLED;
            goto error;
        }
    }
    if (cancel_check(c) || os_warm_all(c) || c->abort || c->ed->lcd_error) {
        msg = CHOP_CANCELLED;
        goto error;
    }
    if (os_program_id() != c->prog) {
        msg = CHOP_BAD_PADS;
        goto error;
    }
    for (unsigned i = 0; i < c->parts; i++) *os_program_pad_sound(c->prog, c->notes[i]) = c->ids[i];
    goto unlock;
error:
    while (c->made) os_sound_free(c->ids[--c->made]);
unlock:
    if (c->lock) {
        os_seq_lock(0);
        os_dsp_release();
        c->lock = 0;
    }
    if (c->ed->count) c->ed->base = os_sound_desc_base(c->ed->desc);
    c->progress_mode = 0;
    c->message = (uint16_t)msg;
    if (msg) os_view_changed();
    return msg;
}

void chop_gap_frames(chop_t *c)
{
    uint32_t f = ((uint32_t)c->gap * 441 + 9) / 10;
    c->minframes = f ? f : 1;
}

void chop_feasible(chop_t *c)
{
    c->message = 0;
    c->limit = 0;
    if (!c->target) return;
    c->len = c->ed->end - c->ed->start;
    uint32_t a = 0;
    unsigned n = 0;
    while (n < c->target) {
        a += c->minframes;
        if (a > c->len) break;
        n++;
    }
    if (!n) n = 1;
    c->limit = (uint16_t)n;
    if (n < c->target) c->message = CHOP_GAP_LIMIT;
}

uint32_t chop_column_frame(const chop_t *c, unsigned col)
{
    uint32_t q = c->ed->length / PLOT_W, r = c->ed->length % PLOT_W;
    return q * col + (r * col) / PLOT_W;
}

void chop_transient_fit(chop_t *c)
{
    chop_feasible(c);
    if (c->limit) {
        c->parts = c->limit;
        chop_partition(c);
        if (c->parts > 1) {
            uint32_t radius = c->quot / 3;
            for (c->cut = 1; c->cut < c->parts; c->cut++) {
                uint32_t *b = &c->bound[c->cut];
                int center = coordinate(c->ed, *b);
                uint32_t lo = *b - radius, hi = *b + radius;
                uint32_t lmin = b[-1] + c->minframes, hmax = b[1] - c->minframes;
                if (lmin > lo) lo = lmin;
                if (hmax < hi) hi = hmax;
                int first = coordinate(c->ed, lo), last = coordinate(c->ed, hi);
                if (!first) first = 1;
                int best = 0, score = c->sense;
                unsigned dist = 0xFFFF;
                for (int x = first; x <= last; x++) {
                    const uint8_t *p = &c->ed->peaks[2 * x];
                    int d = (uint8_t)(p[1] - p[0]) - (uint8_t)(p[-1] - p[-2]);
                    if (d < score) continue;
                    unsigned ad = (unsigned)(x > center ? x - center : center - x);
                    if (d == score && ad >= dist) continue;
                    score = d;
                    dist = ad;
                    best = x;
                }
                if (!best) continue;
                uint32_t f = chop_column_frame(c, (unsigned)best);
                if (f >= lo && f <= hi) *b = f;
            }
        }
    }
    if (c->selected >= c->parts) c->selected = 0;
}
