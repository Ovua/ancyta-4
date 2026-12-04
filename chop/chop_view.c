#include "chop.h"

static const char *const TYPE_LABELS[5] = {"1 MANUAL", "2 TRANSIENT", "3 LAZY CHOP", "4 BPM / MUSICAL DIVISION", "5 REGIONS / EQUAL PARTS"};
static const uint8_t TYPE_MODES[5] = {CM_MANUAL, CM_TRANSIENT, CM_LAZY, CM_BPM, CM_REGIONS};
static const char *const DIV_LABELS[6] = {"1/4", "1/8", "1/16", "1/32", "1/8T", "1/16T"};
static const char *const K_TYPE[4] = {"SELECT", "", "", "BACK"};
static const char *const K_REVIEW[4] = {"ASSIGN", "EDIT", "PLAY/STP", "BACK"};
static const char *const K_LAZY[4] = {"ASSIGN", "PLAY/MARK", "EDIT", "BACK"};
static const char *const K_EDGE[4] = {"START", "END", "PLAY/STP", "BACK"};
static const char *const K_MANUAL[4] = {"ADD CUT", "PLAY/STP", "ASSIGN", "BACK"};
static const char *const K_ASSIGN[4] = {"TYPE", "EDIT", "CREATE", "BACK"};
static const char *const K_CONFIRM[4] = {"YES", "", "", "NO"};

static void type_draw(chop_t *c)
{
    ed_clear_frame();
    ed_text(2, 1, "CHOP - SELECT TYPE");
    for (int i = 0; i < 5; i++) {
        int y = i * 9 + 10;
        ed_text(4, y, TYPE_LABELS[i]);
        if (TYPE_MODES[i] == c->mode) ed_outline(1, y - 1, 237, 9);
    }
    ed_softkeys(K_TYPE);
    ed_flush();
}

static int name16(int x, int y, const char *s)
{
    for (int i = 0; i < 16 && s[i]; i++) x = ed_char(x, y, s[i]);
    return x;
}

static void counter(int x, int y, unsigned sel, unsigned parts)
{
    x = ed_number(x, y, sel);
    x = ed_char(x, y, '/');
    ed_number(x, y, parts);
}

static void manual_header(chop_t *c)
{
    ed_clear_rows(0, 135);
    if (chop_text) ed_text(0, 1, chop_text);
    else name16(0, 1, os_sound_desc_name(c->ed->desc));
    ed_text(98, 1, "MANUAL");
    counter(140, 1, c->selected + 1u, c->parts);
    int x = ed_text(182, 1, c->ed->zoom_mode ? "+/-x" : "H:ZOOM");
    if (c->ed->zoom_mode) ed_text(x, 1, ZOOM_LABELS[c->ed->zoom]);
}

static void transient_controls(chop_t *c)
{
    int x = ed_text(2, 46, "PADS:");
    if (c->target) ed_number(x, 46, c->target);
    else ed_text(x, 46, "AUTO");
    x = ed_text(72, 46, "SENSE:");
    ed_number(x, 46, c->sense);
}

static void gap_draw(chop_t *c)
{
    int x = ed_text(156, 1, "MIN:");
    x = ed_integer(x, 1, c->gap);
    ed_text(x, 1, "ms");
}

static void bottom_message(const char *s, const char *const keys[4])
{
    ed_clear_rows(660, 300);
    ed_text(2, 46, s);
    ed_softkeys(keys);
}

static void controls(chop_t *c)
{
    if (c->view == CV_EDGE) {
        const char *const *k = K_EDGE;
        if (c->mode == CM_MANUAL) {
            manual_header(c);
            k = K_MANUAL;
        }
        ed_clear_rows(825, 135);
        ed_softkeys(k);
        if (c->mode == CM_MANUAL) return;
    } else {
        ed_clear_rows(0, 135);
        ed_clear_rows(660, 300);
        name16(2, 1, os_sound_desc_name(c->ed->desc));
        counter(114, 1, c->selected + 1u, c->parts);
        if (c->mode == CM_TRANSIENT) gap_draw(c);
        else ed_duration(c);
        if (c->mode == CM_TRANSIENT) transient_controls(c);
        else if (c->mode == CM_BPM) {
            int x = ed_text(2, 46, "BARS:");
            ed_number(x, 46, c->bars);
            x = ed_text(50, 46, "BEATS: ");
            ed_number(x, 46, c->beats);
            x = ed_text(108, 46, "DIV:");
            ed_text(x, 46, DIV_LABELS[c->div]);
        } else {
            int x = ed_text(2, 46, "SLICES:");
            ed_number(x, 46, c->parts);
        }
        if (c->mode == CM_MANUAL) ed_text(64, 46, ".:SPLIT");
        int x = ed_text(c->mode == CM_BPM ? 170 : 150, 46, "PITCH:");
        ed_pitch_display(x, 46, c->tune);
        ed_softkeys(c->view == CV_LAZY ? K_LAZY : K_REVIEW);
        if (c->field == 8) ed_outline(179, 0, 38, 9);
        else if (c->mode == CM_TRANSIENT) {
            if (c->field == 1) ed_outline(31, 44, 26, 11);
            else if (c->field == 2) ed_outline(107, 44, 14, 11);
        } else if (c->mode == CM_BPM) {
            if (c->field == 7) ed_outline(31, 44, 14, 11);
            else if (c->field == 1) ed_outline(91, 44, 14, 11);
            else if (c->field == 2) ed_outline(131, 44, 26, 11);
            else if (c->field == 5) ed_outline(113, 0, 13, 9);
            else ed_outline(205, 44, ed_pitch_box_width(c->tune), 11);
        } else {
            if (c->field == 1) ed_outline(43, 44, 14, 11);
            else if (c->field == 2) ed_outline(95, 44, 38, 11);
            else if (c->field == 5) ed_outline(113, 0, 13, 9);
            else if (c->field == 6) ed_outline(185, 44, ed_pitch_box_width(c->tune), 11);
        }
        if (c->view == CV_ASSIGN) {
            ed_clear_rows(660, 300);
            int ax = ed_text(2, 46, "TO PAD: ");
            ed_char(ax, 46, (char)('A' + c->bank));
            ed_number(ax + 8, 46, c->pad + 1u);
            ed_softkeys(K_ASSIGN);
            ed_outline(57, 44, 14, 11);
        }
    }
    if (c->confirm) {
        ed_clear_rows(660, 300);
        int x = ed_text(2, 46, "CREATE ");
        x = ed_number(x, 46, os_external_count(c));
        ed_text(x, 46, " / REPLACE PADS?");
        ed_softkeys(K_CONFIRM);
    } else if (chop_text)
        bottom_message(chop_text, K_REVIEW);
}

void chop_draw(chop_t *c)
{
    if (c->mode == CM_MANUAL && c->view == CV_ASSIGN && !c->confirm) {
        os_external_draw(c);
        return;
    }
    if (c->view == CV_TYPE) {
        type_draw(c);
        return;
    }
    editor_view_t *e = c->ed;
    uint32_t s = e->start, en = e->end;
    uint16_t dg = e->digits;
    e->digits = 0;
    e->start = c->bound[c->selected];
    e->end = c->bound[c->selected + 1];
    if (c->mode == CM_MANUAL && c->view == CV_EDGE) e->end = c->point;
    ed_draw_frame(e);
    e->digits = dg;
    e->start = s;
    e->end = en;
    for (unsigned i = 1; i < c->parts; i++) {
        if (i == c->selected || i == c->selected + 1u) continue;
        int x = coordinate(e, c->bound[i]);
        for (int y = 12; y < 42; y += 3) ed_invert(x, y, 1, 1);
    }
    controls(c);
    ed_flush();
}

const char *const ZOOM_LABELS[9] = {"1", "2", "4", "8", "16", "32", "64", "128", "256"};
