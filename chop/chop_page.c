#include "chop.h"

static const uint8_t type_order[5] = { M_MANUAL, M_TRANSIENT, M_LAZY, M_BPM, M_REGIONS };
static const uint8_t div_steps[6] = { 4, 8, 16, 32, 12, 24 };

static int edit_slice(struct chop *c);
static int type_key(struct chop *c, int key);
static int edge_key(struct chop *c, int key);

static int plus_key(int k) { return k == '+' || k == 0x1C || k == 0xF1; }
static int minus_key(int k) { return k == '-' || k == 0x1D || k == 0xF2; }

static void resplit(struct chop *c)
{
    if (chop_split_even(c)) {
        c->parts = 1;
        chop_split_even(c);
    }
}

void chop_open(struct chop *c)
{
    struct wave_view *w = c->w;

    c->assign_one = 0;
    w_commit_number(w);
    w->page = 1;

    c->view = V_TYPE;
    c->mode = M_REGIONS;
    c->field = F_MODE;
    c->edge = 0;
    c->redetect = 0;
    c->target = 0;
    c->gap = 20;
    c->sense = 4;
    c->tune = 0;
    c->parts = 16;
    c->bank = c->pad = c->selected = 0;
    c->bars = 1;
    c->beats = 4;
    c->div = 2;
    c->progress_mode = 0;
    c->lazy_running = c->previewing = c->confirm = 0;
    c->text = 0;

    w->zoom_mode = w->zoom = 0;
    w->view_start = 0;
    w->view_length = w->length;

    if (w->count && !w->status) {
        w_pad_gate(w, 1);
        w_view_changed(w);
        resplit(c);
    }
}

void chop_stop(struct chop *c)
{
    if (!c->previewing)
        return;
    if (!os_transport_busy())
        os_voices_release();
    c->previewing = 0;
    c->lazy_running = 0;
}

int chop_play(struct chop *c)
{
    struct wave_view *w = c->w;
    uint32_t start, end, from, to;
    uint8_t tune, chop_tune;

    if (c->previewing) {
        if (c->lazy_running || os_voices_busy()) {
            chop_stop(c);
            return R_REDRAW;
        }
        c->previewing = 0;
        c->lazy_running = 0;
    }
    if (os_transport_busy()) {
        c->text = "STOP SEQUENCE FOR AUDITION";
        return R_REDRAW;
    }

    os_desc_window(w->desc, &tune, &start, &end, 0);
    chop_tune = w_effective_tune(c);

    if (c->view == V_LAZY) {
        os_desc_window(w->desc, &chop_tune, &start, &end, 1);
        os_voices_release();
        w->play_voice = 0xFFFF;
        os_preview_sound(os_desc_id(w->desc));
        os_desc_window(w->desc, &tune, &start, &end, 1);

        c->parts = 1;
        c->selected = 0;
        chop_split_even(c);
        c->lazy_running = 1;
    } else {
        from = c->cut[c->selected];
        to = c->cut[c->selected + 1];
        if (c->mode == M_MANUAL && c->view == V_EDGE && c->point > from && c->point < to)
            to = c->point;

        os_desc_window(w->desc, &chop_tune, &from, &to, 1);
        w->play_voice = 0xFFFF;
        os_preview_sound(os_desc_id(w->desc));
        os_desc_window(w->desc, &tune, &start, &end, 1);
    }
    c->previewing = 1;
    return R_REDRAW;
}

static int play_position(struct chop *c, uint32_t *pos)
{
    struct wave_view *w = c->w;
    uint32_t p, best = 0xFFFFFFFF;
    int v, found = -1;

    if (os_seq_locked() || os_dsp_try())
        return -1;

    if (w->play_voice < 32 && !w_voice_position(w, w->play_voice, &p)
        && p >= w->start && p < w->end) {
        found = w->play_voice;
        best = p;
    } else {
        for (v = 0; v < 32; v++) {
            if (w_voice_position(w, v, &p) || p < w->start || p >= w->end)
                continue;
            if (p < best) {
                best = p;
                found = v;
            }
        }
    }
    os_dsp_release();

    if (found < 0)
        return -1;
    w->play_voice = found;
    *pos = best;
    return 0;
}

static void lazy_mark(struct chop *c)
{
    uint32_t p;

    if (c->parts >= MAX_SLICES || play_position(c, &p))
        return;
    if (p >= c->w->end || p <= c->cut[c->parts - 1])
        return;

    c->cut[c->parts] = p;
    c->cut[c->parts + 1] = c->w->end;
    c->selected = c->parts;
    c->parts++;
}

int chop_poll(struct chop *c)
{
    uint32_t p;

    if (!c->lazy_running || play_position(c, &p) == 0)
        return 0;
    if (!os_voice_owned_free())
        return 0;
    c->lazy_running = 0;
    c->previewing = 0;
    return 1;
}

static int insert_cut(struct chop *c, unsigned at, uint32_t frame)
{
    unsigned i;

    for (i = c->parts + 1; i > at; i--)
        c->cut[i] = c->cut[i - 1];
    c->cut[at] = frame;
    c->parts++;

    if (c->mode == M_MANUAL) {
        c->w->field = 2;
        c->edge = 1;
        c->w->digits = 0;
        c->w->zoom_mode = 0;
        c->text = 0;
        w_edge_fit(c);
    }
    return R_REDRAW;
}

static int split_or_join(struct chop *c)
{
    uint32_t a, b;
    unsigned i;

    if (c->edge) {
        if (c->parts >= MAX_SLICES)
            return R_IGNORE;
        a = c->cut[c->selected];
        b = c->cut[c->selected + 1];
        if (b - a < 2)
            return R_IGNORE;
        return insert_cut(c, c->selected + 1, a + (b - a) / 2);
    }

    if (!c->selected)
        return R_IGNORE;
    for (i = c->selected; i < c->parts; i++)
        c->cut[i] = c->cut[i + 1];
    c->parts--;
    c->selected--;
    return R_REDRAW;
}

static void manual_point_reset(struct chop *c)
{
    if (c->selected + 1 == c->parts)
        c->point = c->cut[c->selected];
    else
        c->point = c->cut[c->selected + 1];
    c->text = 0;
}

static void manual_point_clamp(struct chop *c)
{
    uint32_t lo = c->cut[c->selected], hi = c->cut[c->selected + 1];

    if (c->point < lo)
        c->point = lo;
    if (c->point > hi)
        c->point = hi;
}

static int manual_cut(struct chop *c)
{
    uint32_t lo = c->cut[c->selected], hi = c->cut[c->selected + 1];

    chop_stop(c);
    w_edge_commit(c);

    if (c->parts >= MAX_SLICES)
        c->text = "MAX 64 SLICES";
    else if (c->point <= lo || c->point > hi)
        c->text = "MOVE CUT FIRST";
    else if (c->point == hi)
        c->text = "END: USE ASSIGN";
    else
        return insert_cut(c, c->selected + 1, c->point);
    return R_REDRAW;
}

static void choose_type(struct chop *c)
{
    c->redetect = 0;
    c->target = 0;
    c->gap = 20;
    c->view = V_REVIEW;
    c->field = F_COUNT;
    c->selected = 0;
    c->parts = 16;
    c->text = 0;
    c->w->digits = 0;

    switch (c->mode) {
    case M_BPM:
        c->bars = 1;
        c->beats = 4;
        c->div = 2;
        c->field = F_BARS;
        break;
    case M_LAZY:
        c->view = V_LAZY;
        c->parts = 1;
        c->field = F_SLICE;
        break;
    case M_MANUAL:
        c->parts = 1;
        c->field = F_SLICE;
        break;
    case M_TRANSIENT:
        c->parts = 1;
        break;
    }
    resplit(c);
}

static int show_types(struct chop *c)
{
    chop_stop(c);
    c->view = V_TYPE;
    c->w->digits = 0;
    return R_REDRAW;
}

static int show_review(struct chop *c)
{
    struct wave_view *w = c->w;

    chop_stop(c);
    c->view = V_REVIEW;
    c->field = F_SLICE;
    w->digits = 0;
    w->zoom_mode = 0;
    w->zoom = 0;
    w->view_start = 0;
    w->view_length = w->length;
    w_view_changed(w);
    return R_REDRAW;
}

static int leave_page(struct chop *c, int result)
{
    if (result != R_LEAVE)
        w_pad_gate(c->w, 0);
    chop_stop(c);
    c->w->page = 0;
    c->w->digits = 0;
    if (result == R_REDRAW)
        w_rebuild_list(c->w);
    return result;
}

static int go_back(struct chop *c)
{
    if (c->view != V_ASSIGN)
        return leave_page(c, R_REDRAW);
    if (c->mode == M_MANUAL)
        return edit_slice(c);
    return show_review(c);
}

static int edit_slice(struct chop *c)
{
    struct wave_view *w = c->w;

    if (c->view == V_LAZY) {
        if (!c->lazy_running)
            return chop_play(c);
        lazy_mark(c);
        return R_REDRAW;
    }
    if (c->redetect)
        return R_REDRAW;

    c->text = 0;
    chop_stop(c);
    c->view = V_EDGE;
    c->edge = 1;
    w->field = 2;
    w->group = 2;
    w->digits = 0;
    w->zoom_mode = 0;
    w_edge_fit(c);
    return R_REDRAW;
}

static int go_assign(struct chop *c)
{
    c->assign_one = 0;
    if (c->redetect)
        return R_REDRAW;

    if (c->view == V_LAZY) {
        chop_stop(c);
        c->view = V_REVIEW;
    }
    if (c->view == V_ASSIGN) {
        chop_stop(c);
        c->text = 0;
        c->confirm = 1;
        return R_REDRAW;
    }
    c->text = 0;
    c->w->digits = 0;
    c->view = V_ASSIGN;
    c->field = F_PAD;
    return R_REDRAW;
}

static int pad_hit(struct chop *c, int key)
{
    int slice, bank;

    if (c->view == V_LAZY) {
        if (!c->lazy_running)
            return chop_play(c);
        lazy_mark(c);
        return R_REDRAW;
    }

    if (key >= 0x80 && key <= 0xBF) {
        slice = key & 63;
    } else {
        bank = os_last_bank_reg() & 48;
        if (bank >= ((c->parts + 15) & ~15))
            return R_IGNORE;
        slice = bank + (os_last_pad() & 15);
    }
    if (slice >= c->parts)
        return R_IGNORE;

    if (c->view == V_EDGE)
        w_edge_commit(c);
    c->w->digits = 0;
    c->selected = slice;
    chop_stop(c);

    if (c->view == V_EDGE) {
        if (c->mode == M_MANUAL)
            manual_point_reset(c);
        w_edge_fit(c);
    }
    return chop_play(c);
}

static int field_allowed(const struct chop *c, int f)
{
    if (f == F_MODE)
        return 0;
    if (c->view == V_ASSIGN)
        return f == F_PAD;
    if (f == F_GAP)
        return c->view != V_LAZY && c->mode == M_TRANSIENT;
    if (f == F_BARS && c->mode != M_BPM)
        return 0;
    if (f == F_BANK || f == F_PAD)
        return 0;
    if (f == F_COUNT && (c->mode == M_LAZY || c->mode == M_MANUAL))
        return 0;
    if (f == F_DIV && c->mode != M_BPM && c->mode != M_TRANSIENT)
        return 0;
    return 1;
}

static int next_field(struct chop *c, int d)
{
    int f = c->field;

    c->w->digits = 0;
    do {
        f += d;
        if (f < 0 || f > F_GAP)
            f = d > 0 ? F_COUNT : F_GAP;
    } while (!field_allowed(c, f));
    c->field = f;
    return R_REDRAW;
}

static uint16_t *field_value(struct chop *c)
{
    switch (c->field) {
    case F_GAP:   return &c->gap;
    case F_BARS:  return &c->bars;
    case F_MODE:  return &c->mode;
    case F_BANK:  return &c->bank;
    case F_PAD:   return &c->pad;
    case F_SLICE: return &c->selected;
    case F_PITCH: return (uint16_t *)&c->tune;
    case F_COUNT:
        if (c->mode == M_TRANSIENT)
            return &c->target;
        return c->mode == M_BPM ? &c->beats : &c->parts;
    default:
        return c->mode == M_TRANSIENT ? &c->sense : &c->div;
    }
}

static int rebuild(struct chop *c, uint16_t *val, uint16_t old, uint16_t old_parts)
{
    uint32_t n;

    if (c->mode == M_TRANSIENT) {
        chop_detect(c);
        return R_REDRAW;
    }
    if (c->mode == M_BPM) {
        n = (uint32_t)div_steps[c->div] * c->beats * c->bars;
        if (n > 0xFFFF || n / 4 > MAX_SLICES)
            goto too_many;
        c->parts = n / 4;
    }
    if (chop_split_even(c))
        goto too_many;
    if (c->selected >= c->parts)
        c->selected = 0;
    return R_REDRAW;

too_many:
    *val = old;
    c->text = "MAX 64 REGIONS / CHECK LENGTH";
    c->parts = old_parts;
    chop_split_even(c);
    return R_REDRAW;
}

static int set_field(struct chop *c, int v)
{
    uint16_t *val = field_value(c);
    uint16_t old = *val, old_parts = c->parts;
    int lo = 0, hi;

    switch (c->field) {
    case F_GAP:   hi = 999; break;
    case F_BARS:  lo = 1; hi = 64; break;
    case F_MODE:  hi = 4; break;
    case F_BANK:  hi = 3; break;
    case F_PAD:   hi = 15; break;
    case F_PITCH: lo = -120; hi = 120; break;
    case F_SLICE: hi = c->parts - 1; break;
    case F_COUNT:
        lo = c->mode == M_TRANSIENT ? 0 : 1;
        hi = 64;
        break;
    default:
        lo = c->mode == M_TRANSIENT ? 1 : 0;
        hi = c->mode == M_TRANSIENT ? 30 : 5;
        break;
    }
    if (v < lo)
        v = lo;
    if (v > hi)
        v = hi;
    *val = v;

    switch (c->field) {
    case F_MODE:
        if (v == old)
            return R_REDRAW;
        chop_stop(c);
        c->selected = 0;
        c->parts = c->mode == M_LAZY ? 1 : 16;
        return rebuild(c, val, old, old_parts);
    case F_PITCH:
        w_pitch_redraw(c);
        return R_NO_REDRAW;
    case F_COUNT:
    case F_DIV:
    case F_BARS:
    case F_GAP:
        return rebuild(c, val, old, old_parts);
    }
    return R_REDRAW;
}

static int typed_digit(struct chop *c, int key)
{
    struct wave_view *w = c->w;
    unsigned max = 2, v;

    if (c->field == F_MODE || c->field == F_BANK)
        return R_IGNORE;
    if (c->field == F_DIV && c->mode != M_TRANSIENT)
        return R_IGNORE;
    if (c->field == F_GAP || c->field == F_PITCH)
        max = 3;
    if (w->digits >= max)
        return R_IGNORE;

    v = (w->digits ? w->draft * 10 : 0) + key - '0';
    w->draft = v;
    w->digits++;
    if (c->field == F_PAD || c->field == F_SLICE)
        v--;
    return set_field(c, (int16_t)v);
}

static int confirm_key(struct chop *c, int key)
{
    struct wave_view *w = c->w;

    if (key == KEY_F4) {
        c->confirm = 0;
        return R_REDRAW;
    }
    if (key != KEY_F1)
        return R_IGNORE;

    c->confirm = 0;
    w->digits = 0;
    c->text = "COPYING... MAIN / F4 CANCEL";
    if (w->lcd_error)
        return leave_page(c, R_MAIN);
    if (os_manual_assign(c))
        return R_REDRAW;

    if (c->assign_one) {
        w_view_changed(w);
        return edit_slice(c);
    }
    w->desc = os_sound_desc(c->ids[0]);
    w_pad_gate(w, 0);
    w->page = 0;
    w_rebuild_list(w);
    w_load_sound(w);
    return R_SOUNDS;
}

int chop_key(struct chop *c, int key)
{
    if (c->mode == M_MANUAL && c->view == V_ASSIGN && !c->confirm)
        return R_MANUAL_ASSIGN;
    if (key >= 0x80 && key <= 0xBF)
        return c->view == V_TYPE ? R_IGNORE : pad_hit(c, key);
    if (key == 'h')
        return R_IGNORE;

    if (!c->confirm) {
        if (c->view == V_TYPE)
            return type_key(c, key);
        if (c->view == V_EDGE)
            return edge_key(c, key);
    }

    if (key == 'M')
        return leave_page(c, R_MAIN);
    if (key == 'P' || key == 'N')
        return R_IGNORE;
    if (key == 'D')
        return pad_hit(c, key);
    if (c->confirm)
        return confirm_key(c, key);

    switch (key) {
    case KEY_F4:
        if (c->view == V_REVIEW || c->view == V_LAZY)
            return show_types(c);
        return go_back(c);
    case KEY_F1:
        if (c->view == V_REVIEW || c->view == V_LAZY)
            return go_assign(c);
        return show_types(c);
    case KEY_F2:
        return edit_slice(c);
    case KEY_F3:
        if (c->view == V_LAZY) {
            chop_stop(c);
            c->view = V_REVIEW;
            return edit_slice(c);
        }
        return c->view == V_REVIEW ? chop_play(c) : go_assign(c);
    case '>': case '!':
        return next_field(c, 1);
    case '<': case '^':
        return next_field(c, -1);
    case KEY_ENTER:
        if (!c->w->digits)
            return chop_play(c);
        c->w->digits = 0;
        return R_REDRAW;
    case 'H':
        return R_IGNORE;
    case '.':
        if (c->mode != M_MANUAL || c->view != V_REVIEW)
            return R_IGNORE;
        c->edge = 1;
        return split_or_join(c);
    }

    if (plus_key(key) || minus_key(key)) {
        if (c->field == F_PITCH)
            return w_pitch_adjust(c, plus_key(key) ? 1 : -1);
        c->w->digits = 0;
        c->text = 0;
        return set_field(c, (int16_t)*field_value(c) + (plus_key(key) ? 1 : -1));
    }
    if (key >= '0' && key <= '9')
        return typed_digit(c, key);

    return leave_page(c, R_LEAVE);
}

static int type_key(struct chop *c, int key)
{
    int i, d = 0;

    if (key == 'M')
        return leave_page(c, R_MAIN);
    if (key == KEY_F4)
        return go_back(c);
    if (key == KEY_F3)
        return R_IGNORE;

    if (key >= '1' && key <= '5')
        c->mode = type_order[key - '1'];
    if ((key >= '1' && key <= '5') || key == KEY_ENTER || key == KEY_F1) {
        if (!c->w->count || c->w->status)
            return R_IGNORE;
        choose_type(c);
        if (c->mode == M_MANUAL) {
            manual_point_reset(c);
            return edit_slice(c);
        }
        if (c->mode == M_TRANSIENT)
            chop_detect(c);
        return R_REDRAW;
    }

    if (key == '!' || key == '>' || plus_key(key))
        d = 1;
    else if (key == '^' || key == '<' || minus_key(key))
        d = -1;
    else
        return R_IGNORE;

    for (i = 0; i < 5; i++)
        if (type_order[i] == c->mode)
            break;
    i = (i == 5 ? 0 : i) + d;
    if (i < 0)
        i = 4;
    else if (i > 4)
        i = 0;
    c->mode = type_order[i];
    return R_REDRAW;
}

static uint32_t *edge_target(struct chop *c, unsigned *idx)
{
    if (c->mode == M_MANUAL && c->w->field == 2) {
        *idx = 0;
        return &c->point;
    }
    *idx = c->selected + c->edge;
    return &c->cut[*idx];
}

static int edge_set(struct chop *c, uint32_t v)
{
    unsigned k;
    uint32_t *p = edge_target(c, &k);
    uint32_t lo, hi;

    if (p == &c->point) {
        c->point = v;
        manual_point_clamp(c);
    } else {
        lo = k ? c->cut[k - 1] + 1 : 0;
        hi = k < c->parts ? c->cut[k + 1] - 1 : c->w->length;
        if (v < lo)
            v = lo;
        if (v > hi)
            v = hi;
        *p = v;
        if (c->mode == M_MANUAL)
            manual_point_clamp(c);
    }
    c->text = 0;
    w_edge_follow(c);
    return R_REDRAW;
}

static int edge_zoom(struct chop *c, int d)
{
    struct wave_view *w = c->w;
    uint32_t len;
    unsigned k;
    int z = w->zoom + d;

    if (z < 0 || z > 8)
        return R_IGNORE;
    w->zoom = z;

    len = w_edge_range(c);
    while (z-- > 0)
        len = (len + 1) / 2;
    w->view_length = len;

    if (w->zoom == 0) {
        w_edge_fit(c);
    } else {
        w_center_view(w, *edge_target(c, &k));
        w_view_changed(w);
    }
    return R_REDRAW;
}

static int edge_key(struct chop *c, int key)
{
    struct wave_view *w = c->w;
    uint32_t step, v;
    unsigned k;
    uint16_t clicks;
    int d;

    switch (key) {
    case 'M':
        return leave_page(c, R_MAIN);
    case KEY_F4:
        return c->mode == M_MANUAL ? show_types(c) : show_review(c);
    case 'h': case 'N': case 'P':
        return R_IGNORE;
    case 'H':
        w->zoom_mode ^= 1;
        if (!w->zoom_mode)
            w_edge_fit(c);
        return R_REDRAW;
    case 'D':
        return pad_hit(c, key);
    case KEY_F1:
        if (c->mode == M_MANUAL)
            return manual_cut(c);
        w_edge_commit(c);
        w->field = 1;
        return w_edge_field(c);
    case KEY_F2:
        if (c->mode == M_MANUAL)
            return chop_play(c);
        w_edge_commit(c);
        w->field = 2;
        return w_edge_field(c);
    case KEY_F3:
        if (c->mode != M_MANUAL)
            return chop_play(c);
        w_edge_commit(c);
        return go_assign(c);
    case '.':
        return c->mode == M_MANUAL ? manual_cut(c) : split_or_join(c);
    case KEY_ENTER:
        if (w->field == 3) {
            w_pitch_commit(c);
            return R_REDRAW;
        }
        if (!w->digits)
            return chop_play(c);
        w->digits = 0;
        return R_REDRAW;
    case '^': case '!': case '<': case '>':
        return w_edge_move(c, key);
    }

    if (key == '+' || key == 0x1C || key == '-' || key == 0x1D) {
        d = (key == '+' || key == 0x1C) ? 1 : -1;
        if (w->zoom_mode)
            return edge_zoom(c, d);
    } else if (key == 0xF1 || key == 0xF2) {
        d = key == 0xF1 ? 1 : -1;
    } else if (key >= '0' && key <= '9') {
        if (w->field == 3)
            return w_pitch_digit(c, key);
        if (w->digits >= 3)
            return R_IGNORE;
        w->draft = (w->digits ? w->draft * 10 : 0) + key - '0';
        w->digits++;
        return edge_set(c, w_compose_number(w, *edge_target(c, &k)));
    } else {
        return R_IGNORE;
    }

    if (w->field == 3)
        return w_pitch_adjust(c, d);

    w->digits = 0;
    clicks = os_wheel_clicks();
    if (clicks == 0)
        clicks = 1;
    if (clicks > 1024)
        clicks = 1024;
    step = w_wheel_step(clicks);

    v = *edge_target(c, &k);
    if (d > 0)
        v += step;
    else
        v = v > step ? v - step : 0;
    return edge_set(c, v);
}
