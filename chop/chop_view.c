#include "chop.h"

const char *const zoom_labels[9] = { "1", "2", "4", "8", "16", "32", "64", "128", "256" };

static const char *const type_names[5] = {
    "1 MANUAL",
    "2 TRANSIENT",
    "3 LAZY CHOP",
    "4 BPM / MUSICAL DIVISION",
    "5 REGIONS / EQUAL PARTS",
};
static const uint8_t type_order[5] = { M_MANUAL, M_TRANSIENT, M_LAZY, M_BPM, M_REGIONS };
static const char *const div_names[6] = { "1/4", "1/8", "1/16", "1/32", "1/8T", "1/16T" };

static const char *const keys_type[4]    = { "SELECT", "", "", "BACK" };
static const char *const keys_review[4]  = { "ASSIGN", "EDIT", "PLAY/STP", "BACK" };
static const char *const keys_lazy[4]    = { "ASSIGN", "PLAY/MARK", "EDIT", "BACK" };
static const char *const keys_edge[4]    = { "START", "END", "PLAY/STP", "BACK" };
static const char *const keys_manual[4]  = { "ADD CUT", "PLAY/STP", "ASSIGN", "BACK" };
static const char *const keys_assign[4]  = { "TYPE", "EDIT", "CREATE", "BACK" };
static const char *const keys_confirm[4] = { "YES", "", "", "NO" };

#define TOP_ROW_WORDS   135
#define BOTTOM_WORDS    300
#define BOTTOM_START    660
#define KEYS_START      825

static void draw_types(struct chop *c)
{
    int i, y;

    w_clear_frame();
    w_text(2, 1, "CHOP - SELECT TYPE");
    for (i = 0; i < 5; i++) {
        y = 10 + i * 9;
        w_text(4, y, type_names[i]);
        if (type_order[i] == c->mode)
            w_outline(1, y - 1, 237, 9);
    }
    w_softkeys(keys_type);
    w_flush();
}

static void draw_name(int x, int y, const char *s)
{
    int i;

    for (i = 0; i < 16 && s[i]; i++)
        x = w_char(x, y, s[i]);
}

static void draw_counter(int x, int y, struct chop *c)
{
    x = w_number(x, y, c->selected + 1);
    x = w_char(x, y, '/');
    w_number(x, y, c->parts);
}

static void draw_manual_header(struct chop *c)
{
    int x;

    w_clear_words(0, TOP_ROW_WORDS);
    if (c->text)
        w_text(0, 1, c->text);
    else
        draw_name(0, 1, os_desc_name(c->w->desc));

    w_text(98, 1, "MANUAL");
    draw_counter(140, 1, c);

    if (c->w->zoom_mode) {
        x = w_text(182, 1, "+/-x");
        w_text(x, 1, zoom_labels[c->w->zoom]);
    } else {
        w_text(182, 1, "H:ZOOM");
    }
}

static void draw_settings(struct chop *c)
{
    int x;

    switch (c->mode) {
    case M_TRANSIENT:
        x = w_text(2, 46, "PADS:");
        if (c->target)
            w_number(x, 46, c->target);
        else
            w_text(x, 46, "AUTO");
        x = w_text(72, 46, "SENSE:");
        w_number(x, 46, c->sense);
        break;
    case M_BPM:
        x = w_text(2, 46, "BARS:");
        w_number(x, 46, c->bars);
        x = w_text(50, 46, "BEATS: ");
        w_number(x, 46, c->beats);
        x = w_text(108, 46, "DIV:");
        w_text(x, 46, div_names[c->div]);
        break;
    default:
        x = w_text(2, 46, "SLICES:");
        w_number(x, 46, c->parts);
        if (c->mode == M_MANUAL)
            w_text(64, 46, ".:SPLIT");
        break;
    }

    x = w_text(c->mode == M_BPM ? 170 : 150, 46, "PITCH:");
    w_pitch_text(x, 46, c->tune);
}

static void draw_field_box(struct chop *c)
{
    switch (c->field) {
    case F_GAP:
        w_outline(179, 0, 38, 9);
        return;
    case F_SLICE:
        w_outline(113, 0, 13, 9);
        return;
    case F_PITCH:
        w_outline(c->mode == M_BPM ? 205 : 185, 44, w_pitch_width(c->tune), 11);
        return;
    }

    if (c->mode == M_TRANSIENT) {
        if (c->field == F_COUNT)
            w_outline(31, 44, 26, 11);
        else if (c->field == F_DIV)
            w_outline(107, 44, 14, 11);
    } else if (c->mode == M_BPM) {
        if (c->field == F_BARS)
            w_outline(31, 44, 14, 11);
        else if (c->field == F_COUNT)
            w_outline(91, 44, 14, 11);
        else if (c->field == F_DIV)
            w_outline(131, 44, 26, 11);
    } else if (c->field == F_COUNT) {
        w_outline(43, 44, 14, 11);
    } else if (c->field == F_DIV) {
        w_outline(95, 44, 38, 11);
    }
}

static void draw_controls(struct chop *c)
{
    int x;

    if (c->view == V_EDGE) {
        if (c->mode == M_MANUAL)
            draw_manual_header(c);
        w_clear_words(KEYS_START, TOP_ROW_WORDS);
        w_softkeys(c->mode == M_MANUAL ? keys_manual : keys_edge);
        if (c->mode == M_MANUAL)
            return;
    } else {
        w_clear_words(0, TOP_ROW_WORDS);
        w_clear_words(BOTTOM_START, BOTTOM_WORDS);

        draw_name(2, 1, os_desc_name(c->w->desc));
        draw_counter(114, 1, c);
        if (c->mode == M_TRANSIENT) {
            x = w_text(156, 1, "MIN:");
            x = w_integer(x, 1, c->gap);
            w_text(x, 1, "ms");
        } else {
            w_duration(c);
        }

        draw_settings(c);
        w_softkeys(c->view == V_LAZY ? keys_lazy : keys_review);
        draw_field_box(c);

        if (c->view == V_ASSIGN) {
            w_clear_words(BOTTOM_START, BOTTOM_WORDS);
            x = w_text(2, 46, "TO PAD: ");
            w_char(x, 46, 'A' + c->bank);
            w_number(x + 8, 46, c->pad + 1);
            w_softkeys(keys_assign);
            w_outline(57, 44, 14, 11);
        }
    }

    if (c->confirm) {
        w_clear_words(BOTTOM_START, BOTTOM_WORDS);
        x = w_text(2, 46, "CREATE ");
        x = w_number(x, 46, os_manual_assign_count(c));
        w_text(x, 46, " / REPLACE PADS?");
        w_softkeys(keys_confirm);
    } else if (c->text) {
        w_clear_words(BOTTOM_START, BOTTOM_WORDS);
        w_text(2, 46, c->text);
        w_softkeys(keys_review);
    }
}

void chop_draw(struct chop *c)
{
    struct wave_view *w = c->w;
    uint32_t keep_start = w->start, keep_end = w->end;
    uint16_t keep_digits = w->digits;
    unsigned i;
    int x, y;

    if (c->mode == M_MANUAL && c->view == V_ASSIGN && !c->confirm) {
        os_manual_assign_draw(c);
        return;
    }
    if (c->view == V_TYPE) {
        draw_types(c);
        return;
    }

    /* the wave is drawn as if the selected slice were the whole sound */
    w->digits = 0;
    w->start = c->cut[c->selected];
    w->end = c->cut[c->selected + 1];
    if (c->mode == M_MANUAL && c->view == V_EDGE)
        w->end = c->point;
    w_draw_wave(w);
    w->start = keep_start;
    w->end = keep_end;
    w->digits = keep_digits;

    for (i = 1; i < c->parts; i++) {
        if (i == c->selected || i == c->selected + 1u)
            continue;
        x = w_column(w, c->cut[i]);
        for (y = 12; y < 42; y += 3)
            w_invert(x, y, 1, 1);
    }

    draw_controls(c);
    w_flush();
}
