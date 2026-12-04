#include "resample.h"
#include <stdio.h>
#include <string.h>

static const uint16_t P_RATE[3] = {44100, 39900, 26040};
static const uint16_t P_BITS[3] = {2, 1, 1};
static const uint16_t BITS[3] = {8, 12, 16};
static const uint8_t NAV[4][5] = {{0, 4, 1, 0, 3}, {3, 2, 2, 4, 1}, {0, 4, 4, 0, 3}, {3, 1, 2, 4, 1}};
static const char *const PRESETS[4] = {"MPC3000", "S950", "SP1200", "CUSTOM"};

const int16_t RS_S950[3][5] = {{7766, 15533, 7766, -12199, -2482}, {8762, 17525, 8762, -13764, -4902}, {11265, 22530, 11265, -17694, -10981}};
const int16_t RS_SP1200[4][5] = {{4326, 4326, 0, 7732, 0}, {4242, 3723, 4239, 11215, -7035}, {9139, 5661, 9142, 4502, -12061}, {12709, 4116, 12713, 2052, -15207}};

int rs_preset_index(const rs_page_t *p)
{
    for (int i = 0; i < 3; i++)
        if (p->rate == P_RATE[i] && p->bits == P_BITS[i]) return i;
    return RP_CUSTOM;
}

void rs_set_preset(rs_page_t *p, int i)
{
    p->rate = P_RATE[i];
    p->bits = P_BITS[i];
}

static void changed(rs_page_t *p)
{
    if (rs_preset_index(p) == RP_CUSTOM) p->mode = RM_SETTING;
    p->pending = 1;
    p->error = 0;
}

static uint16_t clamp_rate(uint16_t r)
{
    return r < RS_MIN ? RS_MIN : r > RS_FULL ? RS_FULL : r;
}

static void commit(rs_page_t *p)
{
    if (!p->digits) return;
    if (p->field == RF_RATE) p->rate = clamp_rate(p->entry);
    else p->bits = p->entry <= 8 ? 0 : p->entry <= 12 ? 1 : 2;
    p->digits = 0;
    changed(p);
}

void rs_page_init(rs_page_t *p, int sound)
{
    memset(p, 0, sizeof *p);
    p->cur_sound = (uint16_t)sound;
    p->field = RF_RATE;
    p->rate = RS_FULL;
    p->bits = 2;
    p->pending = 1;
    p->preview = -1;
    p->processed = -1;
}

static int stop(rs_page_t *p)
{
    int was = p->preview != -1 && os_voices_busy();
    if (was) os_preview_stop(p->preview);
    p->preview = -1;
    return was;
}

static int stop_all(rs_page_t *p)
{
    stop(p);
    if (os_voices_busy()) {
        p->error = 0xFFFB;
        return -5;
    }
    return os_page_release();
}

static void play(rs_page_t *p)
{
    if (os_transport_busy() || os_voices_busy()) {
        p->error = 0xFFFB;
        return;
    }
    int s;
    if (p->processed != -1) {
        if (p->aborted) return;
        s = p->processed;
    } else {
        if (!os_sound_count()) return;
        s = p->cur_sound;
    }
    p->preview = (int16_t)s;
    os_preview_start(s);
}

static int select_sound(rs_page_t *p, int idx)
{
    if (idx == p->cur_sound) return 0;
    if (stop_all(p)) return -1;
    p->cur_sound = (uint16_t)idx;
    os_select_sound(idx);
    changed(p);
    return 0;
}

static int adjust(rs_page_t *p, int d)
{
    commit(p);
    switch (p->field) {
    case RF_SOUND: {
        int n = os_sound_next(p->cur_sound, d);
        if (n < os_sound_count()) select_sound(p, n);
        return 1;
    }
    case RF_BITS: {
        int b = (int)p->bits + d;
        p->bits = (uint16_t)(b < 0 ? 0 : b > 2 ? 2 : b);
        break;
    }
    case RF_PRESET: {
        int i = rs_preset_index(p);
        if (i == RP_CUSTOM) i = d >= 0 ? 0 : 2;
        else if (d >= 0) i = i + 1 < 3 ? i + 1 : 0;
        else i = i ? i - 1 : 2;
        rs_set_preset(p, i);
        break;
    }
    case RF_MODE:
        if (rs_preset_index(p) == RP_CUSTOM) return 1;
        p->mode = d >= 0 ? RM_HIFI : RM_SETTING;
        break;
    default: {
        int32_t r = (int32_t)p->rate + d;
        p->rate = (uint16_t)(r < (int32_t)RS_MIN ? (int32_t)RS_MIN : r > (int32_t)RS_FULL ? (int32_t)RS_FULL : r);
    }
    }
    changed(p);
    return 1;
}

static int wheel(rs_page_t *p, int d)
{
    uint16_t dt = (uint16_t)(os_tick() - p->last_tick), c = os_wheel_count();
    if (!c) c = 1;
    if (p->field == RF_RATE && dt < 20) c = (uint16_t)(c * 100);
    if (c > 1000) c = 1000;
    p->last_tick = os_tick();
    return adjust(p, d * c);
}

static int digit(rs_page_t *p, int k)
{
    if (p->field == RF_SOUND || p->field == RF_MODE) return 0;
    if (p->field == RF_PRESET) {
        if (k < '1' || k > '3') return 0;
        rs_set_preset(p, k - '1');
        changed(p);
        return 1;
    }
    uint32_t v = 0;
    if (p->digits) {
        if (p->digits >= 5) return 0;
        v = p->entry;
    }
    v = v * 10 + (uint32_t)(k - '0');
    if (v > 0xFFFF) return 0;
    p->entry = (uint16_t)v;
    p->digits++;
    return 1;
}

int rs_key(rs_page_t *p, int k)
{
    switch (k) {
    case 0x75:
        if (stop_all(p)) return 1;
        return 0x75;
    case 0x79:
        commit(p);
        stop(p);
        return 0x79;
    case 0x78:
        commit(p);
        p->exit_code = 0;
        p->requested = 1;
        if (!stop_all(p)) {
            p->progress = 0;
            p->pending = 1;
            p->error = (uint16_t)os_process(p);
        }
        return p->exit_code ? p->exit_code : 1;
    case 0x7A:
        commit(p);
        if (!stop(p)) play(p);
        return 1;
    case 0x44:
        commit(p);
        stop(p);
        play(p);
        return 1;
    case '.':
        if (p->digits) return 1;
        commit(p);
        stop(p);
        play(p);
        return 1;
    case 0x0D:
        commit(p);
        return 1;
    case '<': case '>': case '^': case '!': {
        commit(p);
        int t = k == '<' ? 0 : k == '>' ? 1 : k == '^' ? 2 : 3;
        p->field = NAV[t][p->field];
        return 1;
    }
    case '+': case 0x1C: return adjust(p, 1);
    case '-': case 0x1D: return adjust(p, -1);
    case 0xF1: return wheel(p, 1);
    case 0xF2: return wheel(p, -1);
    }
    if (k >= 0x80 && k <= 0xBF) {
        int i = os_pad_sound(k & 0x3F);
        if (i < 0 || select_sound(p, i)) return 0;
        commit(p);
        stop(p);
        play(p);
        return 1;
    }
    if (k >= '0' && k <= '9') return digit(p, k);
    if (k >= 0x41 && k <= 0x4F) return k;
    return 0;
}

int rs_valid(const rs_page_t *p)
{
    return p->rate >= RS_MIN && p->rate <= RS_FULL && p->bits <= 2;
}

static void num(int x, int y, unsigned v)
{
    char b[8];
    snprintf(b, sizeof b, "%u", v);
    os_draw_text(x, y, b);
}

void rs_draw(const rs_page_t *p)
{
    int ready = p->processed != -1 && !p->aborted;
    os_draw_text(4, 0, "RESAMPLING");
    if (p->error) os_draw_error(p->error);
    else os_draw_text(0x8E, 0, !ready ? "PRESS PROCESS" : p->pending ? "CHANGES PENDING" : "READY");
    os_draw_text(4, 0x0B, "SOUND");
    os_draw_text(0x3A, 0x0B, os_sound_count() ? os_sound_name(p->cur_sound) : "NO SOUND");
    os_draw_text(4, 0x16, "PRESET");
    os_draw_text(0x3A, 0x16, PRESETS[rs_preset_index(p)]);
    os_draw_text(0xBE, 0x16, "1/2/3");
    os_draw_text(4, 0x21, "MODE");
    os_draw_text(0x3A, 0x21, p->mode ? "HIGH FIDELITY" : "SETTING ONLY");
    os_draw_text(0xC4, 0x21, "+/-");
    os_draw_text(4, 0x2C, "RATE");
    unsigned r = p->field == RF_RATE && p->digits ? p->entry : p->rate;
    char b[12];
    snprintf(b, sizeof b, "%u", r);
    num(0x3A, 0x2C, r);
    os_draw_text(0x3A + 6 * ((int)strlen(b) + 1), 0x2C, "Hz");
    os_draw_text(0x97, 0x2C, "BITS");
    num(0xBB, 0x2C, p->field == RF_BITS && p->digits ? p->entry : BITS[p->bits]);
    static const int BX[5][4] = {{0x38, 9, 0x66, 11}, {0x38, 0x2A, 0x4E, 11}, {0xB9, 0x2A, 0x20, 11}, {0x38, 0x14, 0x66, 11}, {0x38, 0x1F, 0x66, 11}};
    os_draw_box(BX[p->field][0], BX[p->field][1], BX[p->field][2], BX[p->field][3]);
    static const char *const SK[4] = {"PROCESS", "KEEP", "PLAY/STOP", "BACK"};
    for (int i = 0; i < 4; i++) {
        os_draw_box(i * 60, 0x37, 60, 9);
        if (i != 1 || ready) os_draw_text(i * 60 + 3, 0x38, SK[i]);
    }
    os_flush();
}

void rs_hold_init(rs_hold_t *h, const rs_page_t *p)
{
    for (int c = 0; c < 2; c++) {
        h[c].phase = (uint16_t)(RS_FULL - p->rate);
        h[c].held = 0;
    }
}

static int16_t quant(int16_t v, uint16_t bits)
{
    if (bits == 0) return (int16_t)(((v > 0x7F00 ? 0x7F00 : v) + 0x80) & 0xFF00);
    if (bits == 1) return (int16_t)(((v > 0x7FF0 ? 0x7FF0 : v) + 8) & 0xFFF0);
    return v;
}

void rs_hold(rs_hold_t *h, const rs_page_t *p, int16_t *s, uint16_t n)
{
    if (p->rate == RS_FULL && p->bits == 2) return;
    uint16_t ph = h->phase;
    int16_t v = h->held;
    for (uint16_t i = 0; i < n; i++) {
        uint32_t t = (uint32_t)ph + p->rate;
        if (t > 0xFFFF || t >= RS_FULL) {
            ph = (uint16_t)(t - RS_FULL);
            v = quant(s[i], p->bits);
        } else
            ph = (uint16_t)t;
        s[i] = v;
    }
    h->phase = ph;
    h->held = v;
}

void rs_filter_init(rs_filter_t *f, const rs_page_t *p)
{
    memset(f, 0, sizeof *f);
    if (p->mode != RM_HIFI || p->bits != 1) return;
    if (p->rate == 39900) {
        f->coef = RS_S950;
        f->stages = 3;
    } else if (p->rate == 26040) {
        f->coef = RS_SP1200;
        f->stages = 4;
    }
}

void rs_filter(rs_filter_t *f, int ch, int16_t *s, uint16_t n)
{
    if (!f->stages) return;
    const int sh = 2;
    for (uint16_t i = 0; i < n; i++) {
        int16_t x = (int16_t)(s[i] >> sh);
        for (int k = 0; k < f->stages; k++) {
            const int16_t *c = f->coef[k];
            int16_t *z = f->st[ch][k];
            uint32_t u = (uint32_t)(x * c[0]) + (uint32_t)(z[0] * c[1]) + (uint32_t)(z[2] * c[3]);
            if (!(f->stages == 4 && k == 0)) u += (uint32_t)(z[1] * c[2]) + (uint32_t)(z[3] * c[4]);
            int32_t a = (int32_t)u;
            if (a < 0) a += 0x3FFF;
            int16_t y = a > 0x1FFFFFFF ? 0x7FFF : a < -0x20000000 ? (int16_t)-0x8000 : (int16_t)(a >> 14);
            z[1] = z[0];
            z[0] = x;
            z[3] = z[2];
            z[2] = y;
            x = y;
        }
        int16_t lim = (int16_t)(0x7FFF >> sh);
        s[i] = x > lim ? 0x7FFF : x < -lim - 1 ? (int16_t)-0x8000 : (int16_t)(x * (1 << sh));
    }
}

void rs_run(rs_page_t *p)
{
    static int16_t l[RS_BLOCK], r[RS_BLOCK];
    rs_hold_t h[2];
    rs_filter_t f;
    rs_hold_init(h, p);
    rs_filter_init(&f, p);
    int st = os_is_stereo();
    uint32_t len = os_sound_len(), pos = 0;
    p->aborted = 0;
    while (pos < len) {
        uint16_t n = len - pos > RS_BLOCK ? RS_BLOCK : (uint16_t)(len - pos);
        os_block_read(pos, n, l, st ? r : 0);
        rs_filter(&f, 0, l, n);
        rs_hold(&h[0], p, l, n);
        if (st) {
            rs_filter(&f, 1, r, n);
            rs_hold(&h[1], p, r, n);
        }
        os_block_write(pos, n, l, st ? r : 0);
        pos += n;
        if (os_progress()) {
            p->aborted = 1;
            break;
        }
    }
}
