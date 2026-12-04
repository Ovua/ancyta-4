#include "chop.h"

static const uint8_t TYPE_MODES[5] = {CM_MANUAL, CM_TRANSIENT, CM_LAZY, CM_BPM, CM_REGIONS};
static const uint8_t DIV_VALUES[6] = {4, 8, 16, 32, 12, 24};

static const char MSG_LIMIT[] = "MAX 64 REGIONS / CHECK LENGTH";
static const char MSG_STOP_LAZY[] = "STOP SEQUENCE FOR AUDITION";
static const char MSG_WAIT[] = "WAIT FOR WAVE / STOP PLAYBACK";
static const char MSG_MOVE[] = "MOVE CUT FIRST";
static const char MSG_MAX[] = "MAX 64 SLICES";
static const char MSG_END[] = "END: USE ASSIGN";
static const char MSG_COPY[] = "COPYING... MAIN / F4 CANCEL";
const char *chop_text;

static int is_plus(int k) { return k == '+' || k == 0x1C || k == 0xF1; }
static int is_minus(int k) { return k == '-' || k == 0x1D || k == 0xF2; }

void chop_open(chop_t *c)
{
    editor_view_t *e = c->ed;
    c->assign_one = 0;
    ed_commit_number(e);
    e->page = 1;
    c->view = CV_TYPE;
    c->edge = c->redetect = c->target = 0;
    c->gap = 20;
    c->sense = 4;
    c->progress_mode = 0;
    c->tune = 0;
    c->mode = CM_REGIONS;
    c->field = 0;
    c->parts = 16;
    c->bank = c->pad = c->selected = 0;
    c->bars = 1;
    c->beats = 4;
    c->div = 2;
    c->run = c->preview = c->confirm = c->message = 0;
    chop_text = 0;
    e->zoom_mode = e->zoom = 0;
    e->view_start = 0;
    e->view_length = e->length;
    if (!e->count || e->status) return;
    ed_pad_gate(e, 1);
    ed_view_changed(e);
    if (chop_partition(c)) {
        c->parts = 1;
        chop_partition(c);
    }
}

void chop_stop(chop_t *c)
{
    if (!c->preview) return;
    if (!os_transport_busy()) os_voices_release();
    c->preview = c->run = 0;
}

static void preview_native(chop_t *c)
{
    c->ed->play_voice = 0xFFFF;
    os_preview_sound(os_desc_id(c->ed->desc));
}

static uint32_t manual_preview_end(const chop_t *c, uint32_t end)
{
    uint32_t p = c->point;
    if (p > c->bound[c->selected] && p < end) return p;
    return end;
}

int chop_play(chop_t *c)
{
    if (c->preview) {
        if (c->run || os_voices_busy()) {
            chop_stop(c);
            return CR_REFRESH;
        }
        c->preview = c->run = 0;
    }
    if (os_transport_busy()) {
        chop_text = MSG_STOP_LAZY;
        return CR_REFRESH;
    }
    uint8_t tune;
    uint32_t s, e;
    os_desc_window(c->ed->desc, &tune, &s, &e, 0);
    uint8_t t = chop_effective_tune(c);
    if (c->view == CV_LAZY) {
        os_desc_window(c->ed->desc, &t, &s, &e, 1);
        os_voices_release();
        preview_native(c);
        os_desc_window(c->ed->desc, &tune, &s, &e, 1);
        c->parts = 1;
        c->selected = 0;
        chop_partition(c);
        c->run = 1;
    } else {
        uint32_t ps = c->bound[c->selected], pe = c->bound[c->selected + 1];
        if (c->mode == CM_MANUAL && c->view == CV_EDGE) pe = manual_preview_end(c, pe);
        os_desc_window(c->ed->desc, &t, &ps, &pe, 1);
        preview_native(c);
        os_desc_window(c->ed->desc, &tune, &s, &e, 1);
    }
    c->preview = 1;
    return CR_REFRESH;
}

int chop_position(chop_t *c, uint32_t *pos)
{
    if (os_seq_locked() || os_dsp_try()) return -1;
    editor_view_t *e = c->ed;
    uint32_t p, best = 0xFFFFFFFF;
    int bv = -1;
    if (e->play_voice < 32 && !ed_cursor_voice(e, e->play_voice, &p) && p >= e->start && p < e->end) {
        bv = e->play_voice;
        best = p;
    } else
        for (int v = 0; v < 32; v++)
            if (!ed_cursor_voice(e, v, &p) && p >= e->start && p < e->end && p < best) {
                best = p;
                bv = v;
            }
    os_dsp_release();
    if (bv < 0) return -1;
    e->play_voice = (uint16_t)bv;
    *pos = best;
    return 0;
}

void chop_mark(chop_t *c)
{
    uint32_t p;
    if (c->parts >= CHOP_MAX || chop_position(c, &p) || p >= c->ed->end || p <= c->bound[c->parts - 1]) return;
    c->bound[c->parts] = p;
    c->bound[c->parts + 1] = c->ed->end;
    c->selected = c->parts++;
}

int chop_poll(chop_t *c)
{
    uint32_t p;
    if (!c->run || !chop_position(c, &p) || !os_voice_owned_free()) return 0;
    c->run = c->preview = 0;
    return 1;
}

int chop_insert_cut(chop_t *c, unsigned at, uint32_t f)
{
    for (unsigned i = c->parts + 1; i > at; i--) c->bound[i] = c->bound[i - 1];
    c->bound[at] = f;
    c->parts++;
    if (c->mode == CM_MANUAL) {
        c->ed->field = 2;
        c->edge = 1;
        c->ed->digits = 0;
        chop_text = 0;
        c->ed->zoom_mode = 0;
        ed_edge_fit_view(c);
    }
    return CR_REFRESH;
}

int chop_join(chop_t *c)
{
    if (!c->selected) return CR_WAIT;
    for (unsigned i = c->selected; i < c->parts; i++) c->bound[i] = c->bound[i + 1];
    c->parts--;
    c->selected--;
    return CR_REFRESH;
}

int chop_split(chop_t *c)
{
    if (!c->edge) return chop_join(c);
    if (c->parts >= CHOP_MAX) return CR_WAIT;
    uint32_t a = c->bound[c->selected], b = c->bound[c->selected + 1];
    if (b - a < 2) return CR_WAIT;
    return chop_insert_cut(c, c->selected + 1u, a + (b - a) / 2);
}

void chop_manual_select_point(chop_t *c)
{
    c->point = c->selected + 1u == c->parts ? c->bound[c->selected] : c->bound[c->selected + 1];
    chop_text = 0;
}

void chop_manual_clamp(chop_t *c)
{
    uint32_t lo = c->bound[c->selected], hi = c->bound[c->selected + 1];
    if (c->point < lo) c->point = lo;
    if (c->point > hi) c->point = hi;
}

int chop_manual_cut(chop_t *c)
{
    if (c->parts >= CHOP_MAX) {
        chop_text = MSG_MAX;
        return CR_REFRESH;
    }
    uint32_t lo = c->bound[c->selected], hi = c->bound[c->selected + 1], p = c->point;
    if (p <= lo || p > hi) {
        chop_text = MSG_MOVE;
        return CR_REFRESH;
    }
    if (p == hi) {
        chop_text = MSG_END;
        return CR_REFRESH;
    }
    return chop_insert_cut(c, c->selected + 1u, p);
}

int chop_detect(chop_t *c)
{
    editor_view_t *e = c->ed;
    if (e->pending) {
        c->redetect = 1;
        chop_text = MSG_WAIT;
        return 0;
    }
    c->redetect = 0;
    chop_gap_frames(c);
    c->parts = 1;
    chop_partition(c);
    unsigned prev = 0, after = 0;
    for (unsigned x = 0; x < PLOT_W; x++) {
        unsigned a = (uint8_t)(e->peaks[2 * x + 1] - e->peaks[2 * x]);
        int rise = (int)a - (int)prev;
        prev = a;
        if (rise < c->sense || x < after) continue;
        if (c->parts >= CHOP_MAX) break;
        uint32_t f = chop_column_frame(c, x);
        uint32_t last = c->bound[c->parts - 1];
        if (f > last && f < e->end && f - last >= c->minframes && e->end - f >= c->minframes) {
            c->bound[c->parts] = f;
            c->bound[c->parts + 1] = e->end;
            c->parts++;
            after = x + 1;
        }
    }
    chop_transient_fit(c);
    return 0;
}

static void choose_type(chop_t *c)
{
    c->redetect = c->target = 0;
    c->gap = 20;
    c->view = CV_REVIEW;
    c->field = 1;
    c->selected = 0;
    c->parts = 16;
    if (c->mode == CM_BPM) {
        c->bars = 1;
        c->field = 7;
        c->beats = 4;
        c->div = 2;
    }
    chop_text = 0;
    c->ed->digits = 0;
    if (c->mode == CM_LAZY) c->view = CV_LAZY;
    if (c->mode >= CM_LAZY) {
        c->parts = 1;
        c->field = c->mode == CM_TRANSIENT ? 1 : 5;
    }
    if (chop_partition(c)) {
        c->parts = 1;
        chop_partition(c);
    }
}

static int type_key(chop_t *c, int k);
static int edit(chop_t *c);
static int edge_key(chop_t *c, int k);

static int types(chop_t *c)
{
    chop_stop(c);
    c->view = CV_TYPE;
    c->ed->digits = 0;
    return CR_REFRESH;
}

static int review(chop_t *c)
{
    editor_view_t *e = c->ed;
    chop_stop(c);
    c->view = CV_REVIEW;
    c->field = 5;
    e->digits = e->zoom_mode = e->zoom = 0;
    e->view_start = 0;
    e->view_length = e->length;
    ed_view_changed(e);
    return CR_REFRESH;
}

static int back(chop_t *c)
{
    if (c->view == CV_ASSIGN) return c->mode == CM_MANUAL ? edit(c) : review(c);
    ed_pad_gate(c->ed, 0);
    chop_stop(c);
    c->ed->page = 0;
    c->ed->digits = 0;
    ed_rebuild_list(c->ed);
    return CR_REFRESH;
}

static int main_exit(chop_t *c)
{
    ed_pad_gate(c->ed, 0);
    chop_stop(c);
    c->ed->page = 0;
    c->ed->digits = 0;
    return CR_MAIN;
}

static int edit(chop_t *c)
{
    if (c->view == CV_LAZY) {
        if (!c->run) return chop_play(c);
        chop_mark(c);
        return CR_REFRESH;
    }
    if (c->redetect) return CR_REFRESH;
    chop_text = 0;
    chop_stop(c);
    c->view = CV_EDGE;
    c->edge = 1;
    c->ed->field = c->ed->group = 2;
    c->ed->digits = c->ed->zoom_mode = 0;
    ed_edge_fit_view(c);
    return CR_REFRESH;
}

static int assign(chop_t *c)
{
    c->assign_one = 0;
    if (c->redetect) return CR_REFRESH;
    if (c->view == CV_LAZY) {
        chop_stop(c);
        c->view = CV_REVIEW;
    }
    if (c->view == CV_ASSIGN) {
        chop_stop(c);
        chop_text = 0;
        c->confirm = 1;
        return CR_REFRESH;
    }
    chop_text = 0;
    c->ed->digits = 0;
    c->view = CV_ASSIGN;
    c->field = 4;
    return CR_REFRESH;
}

static int pad(chop_t *c, int k)
{
    if (c->view == CV_LAZY) {
        if (!c->run) return chop_play(c);
        chop_mark(c);
        return CR_REFRESH;
    }
    int p;
    if (k >= 0x80 && k <= 0xBF) p = k & 63;
    else {
        int bank = os_last_bank_reg() & 48, n = os_last_pad() & 15;
        if (bank >= (int)((c->parts + 15u) & 0xFFF0)) return CR_WAIT;
        p = bank + n;
    }
    if (p >= c->parts) return CR_WAIT;
    if (c->view == CV_EDGE) ed_edge_commit_pending(c);
    c->ed->digits = 0;
    c->selected = (uint16_t)p;
    chop_stop(c);
    if (c->view == CV_EDGE) {
        if (c->mode == CM_MANUAL) chop_manual_select_point(c);
        ed_edge_fit_view(c);
    }
    return chop_play(c);
}

static int field_move(chop_t *c, int d)
{
    c->ed->digits = 0;
    int f = c->field;
    for (;;) {
        f += d;
        if (f < 0 || f >= 9) f = d > 0 ? 1 : 8;
        if (!f) continue;
        if (c->view == CV_ASSIGN) {
            if (f != 4) continue;
            break;
        }
        if (f == 8) {
            if (c->view == CV_LAZY || c->mode != CM_TRANSIENT) continue;
            break;
        }
        if (f == 7 && c->mode != CM_BPM) continue;
        if (f == 3 || f == 4) continue;
        if (c->mode != CM_TRANSIENT && c->mode >= CM_LAZY && f == 1) continue;
        if (c->mode != CM_BPM && f == 2 && c->mode != CM_TRANSIENT) continue;
        break;
    }
    c->field = (uint16_t)f;
    return CR_REFRESH;
}

static uint16_t *field_ptr(chop_t *c)
{
    switch (c->field) {
    case 8: return &c->gap;
    case 7: return &c->bars;
    case 0: return &c->mode;
    case 1: return c->mode == CM_TRANSIENT ? &c->target : c->mode == CM_BPM ? &c->beats : &c->parts;
    case 2: return c->mode == CM_TRANSIENT ? &c->sense : &c->div;
    case 3: return &c->bank;
    case 4: return &c->pad;
    case 5: return &c->selected;
    default: return (uint16_t *)&c->tune;
    }
}

static int build(chop_t *c, uint16_t *f, uint16_t old)
{
    if (c->mode == CM_TRANSIENT) {
        chop_detect(c);
        return CR_REFRESH;
    }
    if (c->mode == CM_BPM) {
        uint32_t n = (uint32_t)DIV_VALUES[c->div] * c->beats * c->bars;
        if (n > 0xFFFF || (n >> 2) > CHOP_MAX) goto bad;
        c->parts = (uint16_t)(n >> 2);
    }
    if (chop_partition(c)) goto bad;
    if (c->selected >= c->parts) c->selected = 0;
    return CR_REFRESH;
bad:
    *f = old;
    chop_text = MSG_LIMIT;
    c->parts = c->save_parts;
    chop_partition(c);
    return CR_REFRESH;
}

static int set_value(chop_t *c, int v)
{
    c->save_parts = c->parts;
    uint16_t *f = field_ptr(c), old = *f;
    int lo = 0, hi = 63;
    switch (c->field) {
    case 8: hi = 999; break;
    case 7: hi = 64; lo = 1; break;
    case 0: hi = 4; break;
    case 1: hi = 64; lo = c->mode == CM_TRANSIENT ? 0 : 1; break;
    case 2: hi = c->mode == CM_TRANSIENT ? 30 : 5; lo = c->mode == CM_TRANSIENT ? 1 : 0; break;
    case 3: hi = 3; break;
    case 4: hi = 15; break;
    case 6: hi = 120; lo = -120; break;
    default: hi = c->parts - 1; break;
    }
    if (v < lo) v = lo;
    if (v > hi) v = hi;
    *f = (uint16_t)v;
    if (c->field == 0) {
        if (v == old) return CR_REFRESH;
        chop_stop(c);
        c->selected = 0;
        c->parts = c->mode == CM_LAZY ? 1 : 16;
        return build(c, f, old);
    }
    if (c->field == 6) {
        ed_pitch_fast_draw(c);
        return CR_FAST;
    }
    if (c->field == 7 || c->field == 8 || c->field <= 2) return build(c, f, old);
    return CR_REFRESH;
}

static int adjust(chop_t *c, int d)
{
    if (c->field == 6) return ed_pitch_adjust(c, d);
    c->ed->digits = 0;
    chop_text = 0;
    return set_value(c, (int16_t)*field_ptr(c) + d);
}

static int digit(chop_t *c, int k)
{
    editor_view_t *e = c->ed;
    int d = k - '0';
    if (c->field == 0 || c->field == 3) return CR_WAIT;
    if (c->field == 2 && c->mode != CM_TRANSIENT) return CR_WAIT;
    unsigned max = c->field == 8 ? 3 : c->field == 6 ? 3 : 2;
    if (e->digits >= max) return CR_WAIT;
    unsigned v = (e->digits ? e->draft : 0) * 10u + (unsigned)d;
    e->draft = (uint16_t)v;
    e->digits++;
    if (c->field >= 4 && c->field < 6) v--;
    return set_value(c, (int)(int16_t)v);
}

static int confirm_key(chop_t *c, int k)
{
    if (k == 0x75) {
        c->confirm = 0;
        return CR_REFRESH;
    }
    if (k != 0x78) return CR_WAIT;
    c->confirm = 0;
    c->ed->digits = 0;
    chop_text = MSG_COPY;
    if (c->ed->lcd_error) return main_exit(c);
    if (os_create_external(c)) return CR_REFRESH;
    if (c->assign_one) {
        ed_view_changed(c->ed);
        return edit(c);
    }
    c->ed->desc = os_sound_desc(c->ids[0]);
    ed_pad_gate(c->ed, 0);
    c->ed->page = 0;
    ed_rebuild_list(c->ed);
    ed_load_sound(c->ed);
    return CR_SOUNDS;
}

int chop_key(chop_t *c, int k)
{
    if (c->mode == CM_MANUAL && c->view == CV_ASSIGN && !c->confirm) return CR_EXTERNAL;
    if (k >= 0x80 && k <= 0xBF) return c->view == CV_TYPE ? CR_WAIT : pad(c, k);
    if (k == 'h') return CR_WAIT;
    if (!c->confirm && c->view == CV_TYPE) return type_key(c, k);
    if (!c->confirm && c->view == CV_EDGE) return edge_key(c, k);
    if (k == 'M') return main_exit(c);
    if (k == 'P' || k == 'N') return CR_WAIT;
    if (k == 'D') return pad(c, k);
    if (c->confirm) return confirm_key(c, k);
    switch (k) {
    case 0x75:
        return c->view == CV_REVIEW || c->view == CV_LAZY ? types(c) : back(c);
    case 0x78:
        return c->view == CV_LAZY || c->view == CV_REVIEW ? assign(c) : types(c);
    case 0x79:
        return edit(c);
    case 0x7A:
        if (c->view == CV_LAZY) {
            chop_stop(c);
            c->view = CV_REVIEW;
            return edit(c);
        }
        return c->view == CV_REVIEW ? chop_play(c) : assign(c);
    case '>': case '!': return field_move(c, 1);
    case '<': case '^': return field_move(c, -1);
    case 13:
        if (!c->ed->digits) return chop_play(c);
        c->ed->digits = 0;
        return CR_REFRESH;
    case 'H': return CR_WAIT;
    case '.':
        if (c->mode != CM_MANUAL || c->view != CV_REVIEW) return CR_WAIT;
        c->edge = 1;
        return chop_split(c);
    }
    if (is_plus(k)) return adjust(c, 1);
    if (is_minus(k)) return adjust(c, -1);
    if (k >= '0' && k <= '9') return digit(c, k);
    chop_stop(c);
    c->ed->page = 0;
    c->ed->digits = 0;
    return CR_LEAVE;
}

static int type_key(chop_t *c, int k)
{
    if (k == 'M') return main_exit(c);
    if (k == 0x75) return back(c);
    if (k == 0x7A) return CR_WAIT;
    int choose = 0;
    if (k >= '1' && k <= '5') {
        c->mode = TYPE_MODES[k - '1'];
        choose = 1;
    } else if (k == 13 || k == 0x78)
        choose = 1;
    if (choose) {
        if (!c->ed->count || c->ed->status) return CR_WAIT;
        choose_type(c);
        if (c->mode == CM_MANUAL) {
            chop_manual_select_point(c);
            return edit(c);
        }
        if (c->mode == CM_TRANSIENT) chop_detect(c);
        return CR_REFRESH;
    }
    int d = (k == '!' || k == '>' || is_plus(k)) ? 1 : (k == '^' || k == '<' || is_minus(k)) ? -1 : 0;
    if (!d) return CR_WAIT;
    int i = 0;
    while (i < 5 && TYPE_MODES[i] != c->mode) i++;
    if (i == 5) i = 0;
    i += d;
    if (i < 0 || i >= 5) i = d > 0 ? 0 : 4;
    c->mode = TYPE_MODES[i];
    return CR_REFRESH;
}

static uint32_t *edge_ptr(chop_t *c)
{
    if (c->mode == CM_MANUAL && c->ed->field == 2) return &c->point;
    c->cut = (uint16_t)(c->selected + c->edge);
    return &c->bound[c->cut];
}

static int edge_store(chop_t *c, uint32_t v)
{
    if (c->mode == CM_MANUAL && c->ed->field == 2) {
        c->point = v;
        chop_manual_clamp(c);
    } else {
        uint32_t *b = edge_ptr(c);
        uint32_t lo = c->cut ? b[-1] + 1 : 0, hi = c->cut < c->parts ? b[1] - 1 : c->ed->length;
        if (v < lo) v = lo;
        if (v > hi) v = hi;
        *b = v;
        if (c->mode == CM_MANUAL) chop_manual_clamp(c);
    }
    chop_text = 0;
    ed_edge_follow_boundary(c);
    return CR_REFRESH;
}

static int edge_zoom(chop_t *c, int d)
{
    editor_view_t *e = c->ed;
    int z = (int)e->zoom + d;
    if (z < 0 || z > 8) return CR_WAIT;
    e->zoom = (uint16_t)z;
    uint32_t r = ed_edge_region_range(c);
    for (int i = 0; i < z; i++) r = (r + 1) >> 1;
    e->view_length = r;
    if (!z) ed_edge_fit_view(c);
    else {
        ed_center_view(e, *edge_ptr(c));
        ed_view_changed(e);
    }
    return CR_REFRESH;
}

static int edge_key(chop_t *c, int k)
{
    editor_view_t *e = c->ed;
    switch (k) {
    case 'M': return main_exit(c);
    case 0x75: return c->mode == CM_MANUAL ? types(c) : review(c);
    case 'h': case 'N': case 'P': return CR_WAIT;
    case 'H':
        e->zoom_mode ^= 1;
        if (!e->zoom_mode) ed_edge_fit_view(c);
        return CR_REFRESH;
    case 'D': return pad(c, k);
    case 0x78:
        if (c->mode == CM_MANUAL) goto cut;
        ed_edge_commit_pending(c);
        e->field = 1;
        return ed_edge_field(c);
    case 0x79:
        if (c->mode == CM_MANUAL) return chop_play(c);
        ed_edge_commit_pending(c);
        e->field = 2;
        return ed_edge_field(c);
    case 0x7A:
        if (c->mode != CM_MANUAL) return chop_play(c);
        ed_edge_commit_pending(c);
        return assign(c);
    case '.':
        if (c->mode == CM_MANUAL) goto cut;
        return chop_split(c);
    case 13:
        if (e->field == 3) {
            ed_pitch_commit(c);
            return CR_REFRESH;
        }
        if (!e->digits) return chop_play(c);
        e->digits = 0;
        return CR_REFRESH;
    case '^': case '!': case '<': case '>': return ed_edge_move(c, k);
    }
    int d = 0;
    if (k == '+' || k == 0x1C) {
        if (e->zoom_mode) return edge_zoom(c, 1);
        d = 1;
    } else if (k == '-' || k == 0x1D) {
        if (e->zoom_mode) return edge_zoom(c, -1);
        d = -1;
    } else if (k == 0xF1)
        d = 1;
    else if (k == 0xF2)
        d = -1;
    if (d) {
        if (e->field == 3) return ed_pitch_adjust(c, d);
        e->digits = 0;
        uint16_t n = os_wheel_clicks();
        if (!n) n = 1;
        if (n > 1024) n = 1024;
        uint32_t step = ed_wheel_delta(n), v = *edge_ptr(c);
        v = d > 0 ? v + step : (v >= step ? v - step : 0);
        return edge_store(c, v);
    }
    if (k < '0' || k > '9') return CR_WAIT;
    if (e->field == 3) return ed_pitch_digit(c, k);
    if (e->digits >= 3) return CR_WAIT;
    e->draft = (uint16_t)((e->digits ? e->draft : 0) * 10u + (unsigned)(k - '0'));
    e->digits++;
    return edge_store(c, ed_compose_number(e, *edge_ptr(c)));
cut:
    chop_stop(c);
    ed_edge_commit_pending(c);
    return chop_manual_cut(c);
}
