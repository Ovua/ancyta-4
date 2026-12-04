#include "wave.h"
#include <stdio.h>
#include <string.h>

int16_t wave_lbuf[WAVE_NSAMP];
int16_t wave_rbuf[WAVE_NSAMP];

static unsigned step;
static uint8_t blocks;
static uint8_t hsel = HSEL_ZOOM;
static int saved_field, saved_group;

static void scan(const int16_t *s, unsigned n, int16_t *mn, int16_t *mx)
{
    int16_t lo = *mn, hi = *mx;
    for (; n; n--, s += step) {
        if (*s < lo) lo = *s;
        if (*s > hi) hi = *s;
    }
    *mn = lo;
    *mx = hi;
}

uint8_t wave_level(int16_t v)
{
    int neg = v < 0;
    uint32_t a = neg ? (uint16_t)-v : (uint16_t)v;
    uint16_t r = (uint16_t)((a * 15 + 0x4000) / 0x8000);
    return (uint8_t)((neg ? r : (uint16_t)-r) + 0x1A);
}

static int load(wave_editor_t *ed, uint32_t p, uint32_t *bs, uint32_t *be)
{
    uint32_t left = ed->view_len - p;
    unsigned n = left > WAVE_NSAMP ? WAVE_NSAMP : (unsigned)left;
    uint32_t a = ed->addr + ed->view_start + p;
    *bs = p;
    *be = p + n;
    os_dma(a, wave_lbuf, n, 1);
    if (ed->stereo) os_dma(a + ed->length, wave_rbuf, n, 1);
    if ((++blocks & 3) == 0) {
        os_editor_poll(ed);
        if (ed->abort) return -1;
    }
    return 0;
}

int wave_process(wave_editor_t *ed)
{
    uint32_t q = ed->view_len / WAVE_COLS, r = ed->view_len % WAVE_COLS;
    uint32_t p = 0, t = 0, bs = 0, be = 0;
    unsigned acc = 0;
    int16_t mn = 0, mx = 0;
    step = 1;
    if (q > 512) step = q >= 0x10000 || (q + 511) >> 9 > WAVE_MAXSTEP ? WAVE_MAXSTEP : (unsigned)((q + 511) >> 9);
    ed->cols_done = 0;
    for (int col = 0; col < WAVE_COLS; col++) {
        t += q;
        acc += (unsigned)r;
        if (acc >= WAVE_COLS) { acc -= WAVE_COLS; t++; }
        mn = 0x7FFF;
        mx = (int16_t)0x8000;
        while (p < t) {
            if (p >= be && load(ed, p, &bs, &be)) return -1;
            uint32_t lim = (t < be ? t : be) - p;
            unsigned cnt = (unsigned)((lim + step - 1) / step);
            scan(wave_lbuf + (p - bs), cnt, &mn, &mx);
            if (ed->stereo) scan(wave_rbuf + (p - bs), cnt, &mn, &mx);
            p += (uint32_t)cnt * step;
        }
        ed->level[col][0] = wave_level(mx);
        ed->level[col][1] = wave_level(mn);
        ed->cols_done = col + 1;
    }
    ed->vmin = mn;
    ed->vmax = mx;
    return 0;
}

static int cur_sound(const wave_editor_t *ed)
{
    return ed->sound_present ? ed->sound_index : -1;
}

static uint8_t *first_note(int sound)
{
    for (int i = 0; i < 64; i++) {
        uint8_t *n = program_notes + 0x3E + i * NOTE_SIZE;
        if (n[NOTE_SOUND] == (uint8_t)sound) return n;
    }
    return NULL;
}

uint32_t wave_env_samples(uint8_t v)
{
    if (v > 100) v = 100;
    return (uint32_t)envelope_ms[v] * 441 / 10;
}

int wave_fades(wave_editor_t *ed, uint32_t *fin, uint32_t *fout)
{
    *fin = *fout = 0;
    int s = cur_sound(ed);
    uint8_t *n = s < 0 ? NULL : first_note(s);
    if (!n) return 0;
    *fin = wave_env_samples(n[NOTE_ATTACK]);
    if (n[NOTE_DECAY_MODE] == 0) *fout = wave_env_samples(n[NOTE_DECAY]);
    return 1;
}

void wave_set_notes(wave_editor_t *ed, int off, uint8_t v)
{
    int s = cur_sound(ed);
    if (s < 0) return;
    for (int i = 0; i < 64; i++) {
        uint8_t *n = program_notes + 0x3E + i * NOTE_SIZE;
        if (n[NOTE_SOUND] != (uint8_t)s) continue;
        n[off] = v;
        if (off == NOTE_DECAY) n[NOTE_DECAY_MODE] = 0;
    }
}

int wave_reverse_find(const wave_editor_t *ed, const reverse_table_t *t)
{
    for (int i = 0; i < WAVE_REVN; i++)
        if (t->used[i] && t->e[i].addr == ed->addr && t->e[i].length == ed->length &&
            !memcmp(t->e[i].name, ed->name, 16))
            return i;
    return -1;
}

void wave_reverse_add(const wave_editor_t *ed, reverse_table_t *t, uint32_t a, uint32_t b)
{
    int i = 0;
    while (i < WAVE_REVN && t->used[i]) i++;
    if (i == WAVE_REVN) {
        i = t->oldest;
        t->oldest = (uint8_t)((t->oldest + 1) & (WAVE_REVN - 1));
    }
    t->used[i] = 1;
    memcpy(t->e[i].name, ed->name, 16);
    t->e[i].addr = ed->addr;
    t->e[i].length = ed->length;
    t->e[i].a = a;
    t->e[i].b = b;
}

static void rev_buf(int16_t *b, unsigned n)
{
    for (unsigned i = 0, j = n - 1; i < n / 2; i++, j--) {
        int16_t x = b[i];
        b[i] = b[j];
        b[j] = x;
    }
}

static void locked_dma(uint32_t addr, int16_t *buf, unsigned n, int read)
{
    os_dma_lock++;
    os_dma(addr, buf, n, read);
    os_dma_lock--;
}

static void rev_channel(uint32_t base, uint32_t a, uint32_t b)
{
    while (b > a) {
        uint32_t half = (b - a) / 2;
        unsigned n = half > WAVE_NSAMP ? WAVE_NSAMP : (unsigned)half;
        if (!n) break;
        locked_dma(base + a, wave_lbuf, n, 1);
        locked_dma(base + b - n, wave_rbuf, n, 1);
        rev_buf(wave_lbuf, n);
        rev_buf(wave_rbuf, n);
        locked_dma(base + a, wave_rbuf, n, 0);
        locked_dma(base + b - n, wave_lbuf, n, 0);
        a += n;
        b -= n;
    }
}

int wave_reverse(wave_editor_t *ed, uint32_t a, uint32_t b)
{
    os_voices_release();
    for (int tries = 20; tries; tries--) {
        if (os_dsp_take()) return -1;
        if (!os_voices_sounding()) {
            rev_channel(ed->addr, a, b);
            if (ed->stereo) rev_channel(ed->addr + ed->length, a, b);
            os_dsp_to_voices();
            os_dsp_release();
            return 0;
        }
        os_dsp_release();
        uint16_t t0 = os_tick;
        while (os_tick == t0) {}
    }
    return -1;
}

static int idle(const wave_editor_t *ed)
{
    return ed->sound_present && !ed->busy && !os_transport && !(os_transport_flags & 0x3F) && !os_dma_lock;
}

static int idle_live(const wave_editor_t *ed)
{
    return ed->sound_present && !ed->busy;
}

enum { K_HELP = 0x48, K_LEFT = 0x3C, K_RIGHT = 0x3E, K_UP = 0x5E, K_DOWN = 0x21, K_WUP = 0xF1, K_WDN = 0xF2, K_SKIP = 0x78 };

static wave_key_result_t wheel(wave_editor_t *ed, reverse_table_t *t, int dir)
{
    if (hsel == HSEL_ZOOM) return WK_ZOOM;
    if (hsel == HSEL_REVERSE) {
        if (!idle(ed)) return WK_MAIN;
        os_editor_flush_digits(ed);
        int i = wave_reverse_find(ed, t);
        if (i >= 0) {
            if (dir > 0) return WK_MAIN;
            if (wave_reverse(ed, t->e[i].a, t->e[i].b)) return WK_MAIN;
            t->used[i] = 0;
            return WK_REPROCESS;
        }
        if (dir < 0) return WK_MAIN;
        uint32_t a = ed->start, b = ed->end > ed->length ? ed->length : ed->end;
        if (b < a || b - a < 2) return WK_MAIN;
        if (wave_reverse(ed, a, b)) return WK_MAIN;
        wave_reverse_add(ed, t, a, b);
        return WK_REPROCESS;
    }
    if (!idle_live(ed)) return WK_MAIN;
    os_editor_flush_digits(ed);
    int s = cur_sound(ed);
    uint8_t *n = s < 0 ? NULL : first_note(s);
    if (!n) return WK_MAIN;
    int off, v;
    if (hsel == HSEL_FADE_IN) {
        off = NOTE_ATTACK;
        v = n[NOTE_ATTACK];
    } else {
        off = NOTE_DECAY;
        v = n[NOTE_DECAY];
        if (n[NOTE_DECAY_MODE] != 0) {
            if (dir < 0) return WK_MAIN;
            v = 0;
        }
    }
    v += dir;
    if (v < 0) v = 0;
    if (v > 100) v = 100;
    wave_set_notes(ed, off, (uint8_t)v);
    return WK_DRAW;
}

wave_key_result_t wave_key(wave_editor_t *ed, reverse_table_t *t, int key)
{
    if (key == K_HELP) {
        os_editor_flush_digits(ed);
        if (!ed->menu_open) {
            saved_field = ed->field;
            saved_group = ed->digit_group;
            ed->field = 0;
            hsel = HSEL_ZOOM;
        } else if (ed->field == 0) {
            ed->field = saved_field;
            ed->digit_group = saved_group;
        }
        return WK_HELP;
    }
    if (ed->menu_open) {
        if (ed->field == 0) {
            switch (key) {
            case K_LEFT:
                os_editor_flush_digits(ed);
                if (hsel) hsel--;
                return WK_DRAW;
            case K_RIGHT:
                os_editor_flush_digits(ed);
                if (hsel < HSEL_ZOOM) { hsel++; return WK_DRAW; }
                ed->field = 1;
                ed->digit_group = os_editor_first_group(ed);
                return WK_FIELD;
            case K_WUP: return wheel(ed, t, 1);
            case K_WDN: return wheel(ed, t, -1);
            case K_UP:
                os_editor_flush_digits(ed);
                ed->field = 3;
                return WK_FIELD;
            default: break;
            }
        } else if (key == K_DOWN && ed->field == 3) {
            os_editor_flush_digits(ed);
            ed->field = 0;
            return WK_FIELD;
        } else if (key == K_LEFT && ed->field == 1 && ed->digit_group == os_editor_first_group(ed)) {
            hsel = HSEL_ZOOM;
        }
    }
    return key == K_SKIP ? WK_ORIGINAL : WK_DISPATCH;
}

static void pix(wave_editor_t *ed, int x, int y, int on)
{
    uint8_t *p = ed->lcd + y * WAVE_ROW_BYTES + (x >> 3);
    uint8_t b = (uint8_t)(1 << (x & 7));
    if (on) *p |= b; else *p &= (uint8_t)~b;
}

static void pix_xor(wave_editor_t *ed, int x, int y)
{
    ed->lcd[y * WAVE_ROW_BYTES + (x >> 3)] ^= (uint8_t)(1 << (x & 7));
}

static unsigned frac15(uint32_t d, uint32_t div)
{
    uint32_t n = d * 15;
    while (div > 0xFFFF) { div >>= 1; n >>= 1; }
    if (!div || (n >> 16) >= div) return 15;
    return (unsigned)(n / div);
}

static unsigned env_height(const wave_editor_t *ed, uint32_t p, uint32_t fin, uint32_t fout)
{
    unsigned h = 16;
    if (p < ed->start || p >= ed->end) return 16;
    if (fin && p - ed->start < fin) {
        unsigned v = frac15(p - ed->start, fin);
        if (v < h) h = v;
    }
    if (fout && ed->end - p <= fout) {
        unsigned v = frac15(ed->end - p, fout);
        if (v < h) h = v;
    }
    return h;
}

static void env_column(wave_editor_t *ed, int x, unsigned h)
{
    int y = 10;
    for (; y < 26 - (int)h; y++) pix(ed, x, y, 0);
    pix(ed, x, y, 1);
    y = 26 + (int)h;
    pix(ed, x, y, 1);
    for (y++; y <= 42; y++) pix(ed, x, y, 0);
}

static void draw_fades(wave_editor_t *ed, uint32_t fin, uint32_t fout)
{
    if (!fin && !fout) return;
    uint32_t q = ed->view_len / WAVE_COLS, r = ed->view_len % WAVE_COLS, p = ed->view_start;
    unsigned acc = 0;
    for (int x = 2; x < 238; x++) {
        if (x > ed->line_start_x && x < ed->line_end_x) {
            unsigned h = env_height(ed, p, fin, fout);
            if (h < 16) env_column(ed, x, h);
        }
        p += q;
        acc += (unsigned)r;
        if (acc >= WAVE_COLS) { acc -= WAVE_COLS; p++; }
    }
}

static void text(int x, const char *s)
{
    for (; *s; s++, x += 6) os_char(x, 1, *s);
}

static int width(const char *s)
{
    return (int)strlen(s) * 6;
}

static const char *zoom_text(const wave_editor_t *ed, char *buf)
{
    int lv = ed->zoom_level > 8 ? 8 : ed->zoom_level;
    snprintf(buf, 12, "+/-x%u", 1u << lv);
    return buf;
}

static const char *menu_value(wave_editor_t *ed, const reverse_table_t *t, char *buf)
{
    if (hsel == HSEL_REVERSE) return cur_sound(ed) >= 0 && wave_reverse_find(ed, t) >= 0 ? "ON" : "OFF";
    int s = cur_sound(ed);
    uint8_t *n = s < 0 ? NULL : first_note(s);
    if (!n) return "NO PAD";
    uint8_t v = n[NOTE_ATTACK];
    if (hsel == HSEL_FADE_OUT) {
        if (n[NOTE_DECAY_MODE]) return "OFF";
        v = n[NOTE_DECAY];
    }
    snprintf(buf, 12, "%uMS", envelope_ms[v]);
    return buf;
}

static void draw_menu(wave_editor_t *ed, const reverse_table_t *t)
{
    static const char *const LABEL[3] = {"FADE IN", "FADE OUT", "REVERSE"};
    static const int LX[3] = {0, 48, 102};
    char zb[12], vb[12];
    memset(ed->lcd, 0, 270);
    for (int i = 0; i < 3; i++) text(LX[i], LABEL[i]);
    const char *z = zoom_text(ed, zb);
    int zx = 240 - width(z);
    text(zx, z);
    if (ed->field != 0) return;
    int x0, w;
    if (hsel == HSEL_ZOOM) {
        x0 = zx;
        w = width(z);
    } else {
        const char *v = menu_value(ed, t, vb);
        text(zx - 6 - width(v), v);
        x0 = LX[hsel];
        w = width(LABEL[hsel]);
    }
    for (int x = x0 - 1 < 0 ? 0 : x0 - 1; x < x0 + w; x++)
        for (int y = 0; y < 9; y++) pix_xor(ed, x, y);
}

static void draw_help_more(wave_editor_t *ed)
{
    for (int x = 186; x < 240; x++)
        for (int y = 0; y < 9; y++) pix(ed, x, y, 0);
    text(186, ed->logo_flag ? "HELP~MORE" : "HELP:MORE");
}

void wave_overlay(wave_editor_t *ed, const reverse_table_t *t)
{
    if (ed->sound_present && ed->waveform_pending && !ed->logo_flag && !os_transport && !(os_transport_flags & 0x3F))
        return;
    uint32_t fin, fout;
    int has = wave_fades(ed, &fin, &fout);
    if (!ed->waveform_pending && !ed->busy && has) draw_fades(ed, fin, fout);
    if (ed->menu_open) draw_menu(ed, t);
    else draw_help_more(ed);
}

void wave_preview_fades(int editor_active, uint8_t sound, uint8_t *voice)
{
    if (!editor_active) return;
    uint8_t *n = first_note(sound);
    if (!n) return;
    voice[NOTE_ATTACK] = n[NOTE_ATTACK];
    if (n[NOTE_DECAY_MODE] == 0) voice[NOTE_DECAY] = n[NOTE_DECAY];
}
