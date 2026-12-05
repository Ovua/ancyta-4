#include "chop.h"

const char *const zoomlbl[9] = { "1", "2", "4", "8", "16", "32", "64", "128", "256" };

static const char *const typenames[5] = {
    "1 MANUAL",
    "2 TRANSIENT",
    "3 LAZY CHOP",
    "4 BPM / MUSICAL DIVISION",
    "5 REGIONS / EQUAL PARTS",
};
static const uint8_t typeord[5] = { M_MANUAL, M_TRANSIENT, M_LAZY, M_BPM, M_REGIONS };
static const char *const divnames[6] = { "1/4", "1/8", "1/16", "1/32", "1/8T", "1/16T" };

static const char *const ktype[4]    = { "SELECT", "", "", "BACK" };
static const char *const krev[4]  = { "ASSIGN", "EDIT", "PLAY/STP", "BACK" };
static const char *const klazy[4]    = { "ASSIGN", "PLAY/MARK", "EDIT", "BACK" };
static const char *const kedge[4]    = { "START", "END", "PLAY/STP", "BACK" };
static const char *const kman[4]  = { "ADD CUT", "PLAY/STP", "ASSIGN", "BACK" };
static const char *const kasgn[4]  = { "TYPE", "EDIT", "CREATE", "BACK" };
static const char *const kconf[4] = { "YES", "", "", "NO" };

#define TOP_ROW_WORDS   135
#define BOTTOM_WORDS    300
#define BOTTOM_START    660
#define KEYS_START      825

static void drawtypes(struct chop *c)
{
    int i, y;

    wclr();
    wtext(2, 1, "CHOP - SELECT TYPE");
    for (i = 0; i < 5; i++) {
        y = 10 + i * 9;
        wtext(4, y, typenames[i]);
        if (typeord[i] == c->mode)
            wbox(1, y - 1, 237, 9);
    }
    wkeys(ktype);
    wflush();
}

static void drawname(int x, int y, const char *s)
{
    int i;

    for (i = 0; i < 16 && s[i]; i++)
        x = wchr(x, y, s[i]);
}

static void drawcnt(int x, int y, struct chop *c)
{
    x = wnum(x, y, c->selected + 1);
    x = wchr(x, y, '/');
    wnum(x, y, c->parts);
}

static void drawmhead(struct chop *c)
{
    int x;

    wclrw(0, TOP_ROW_WORDS);
    if (c->text)
        wtext(0, 1, c->text);
    else
        drawname(0, 1, dname(c->w->desc));

    wtext(98, 1, "MANUAL");
    drawcnt(140, 1, c);

    if (c->w->zoommode) {
        x = wtext(182, 1, "+/-x");
        wtext(x, 1, zoomlbl[c->w->zoom]);
    } else {
        wtext(182, 1, "H:ZOOM");
    }
}

static void drawsets(struct chop *c)
{
    int x;

    switch (c->mode) {
    case M_TRANSIENT:
        x = wtext(2, 46, "PADS:");
        if (c->target)
            wnum(x, 46, c->target);
        else
            wtext(x, 46, "AUTO");
        x = wtext(72, 46, "SENSE:");
        wnum(x, 46, c->sense);
        break;
    case M_BPM:
        x = wtext(2, 46, "BARS:");
        wnum(x, 46, c->bars);
        x = wtext(50, 46, "BEATS: ");
        wnum(x, 46, c->beats);
        x = wtext(108, 46, "DIV:");
        wtext(x, 46, divnames[c->div]);
        break;
    default:
        x = wtext(2, 46, "SLICES:");
        wnum(x, 46, c->parts);
        if (c->mode == M_MANUAL)
            wtext(64, 46, ".:SPLIT");
        break;
    }

    x = wtext(c->mode == M_BPM ? 170 : 150, 46, "PITCH:");
    wpitchtxt(x, 46, c->tune);
}

static void drawbox(struct chop *c)
{
    switch (c->field) {
    case F_GAP:
        wbox(179, 0, 38, 9);
        return;
    case F_SLICE:
        wbox(113, 0, 13, 9);
        return;
    case F_PITCH:
        wbox(c->mode == M_BPM ? 205 : 185, 44, wpitchw(c->tune), 11);
        return;
    }

    if (c->mode == M_TRANSIENT) {
        if (c->field == F_COUNT)
            wbox(31, 44, 26, 11);
        else if (c->field == F_DIV)
            wbox(107, 44, 14, 11);
    } else if (c->mode == M_BPM) {
        if (c->field == F_BARS)
            wbox(31, 44, 14, 11);
        else if (c->field == F_COUNT)
            wbox(91, 44, 14, 11);
        else if (c->field == F_DIV)
            wbox(131, 44, 26, 11);
    } else if (c->field == F_COUNT) {
        wbox(43, 44, 14, 11);
    } else if (c->field == F_DIV) {
        wbox(95, 44, 38, 11);
    }
}

static void drawctl(struct chop *c)
{
    int x;

    if (c->view == V_EDGE) {
        if (c->mode == M_MANUAL)
            drawmhead(c);
        wclrw(KEYS_START, TOP_ROW_WORDS);
        wkeys(c->mode == M_MANUAL ? kman : kedge);
        if (c->mode == M_MANUAL)
            return;
    } else {
        wclrw(0, TOP_ROW_WORDS);
        wclrw(BOTTOM_START, BOTTOM_WORDS);

        drawname(2, 1, dname(c->w->desc));
        drawcnt(114, 1, c);
        if (c->mode == M_TRANSIENT) {
            x = wtext(156, 1, "MIN:");
            x = wint(x, 1, c->gap);
            wtext(x, 1, "ms");
        } else {
            wdur(c);
        }

        drawsets(c);
        wkeys(c->view == V_LAZY ? klazy : krev);
        drawbox(c);

        if (c->view == V_ASSIGN) {
            wclrw(BOTTOM_START, BOTTOM_WORDS);
            x = wtext(2, 46, "TO PAD: ");
            wchr(x, 46, 'A' + c->bank);
            wnum(x + 8, 46, c->pad + 1);
            wkeys(kasgn);
            wbox(57, 44, 14, 11);
        }
    }

    if (c->confirm) {
        wclrw(BOTTOM_START, BOTTOM_WORDS);
        x = wtext(2, 46, "CREATE ");
        x = wnum(x, 46, massigncnt(c));
        wtext(x, 46, " / REPLACE PADS?");
        wkeys(kconf);
    } else if (c->text) {
        wclrw(BOTTOM_START, BOTTOM_WORDS);
        wtext(2, 46, c->text);
        wkeys(krev);
    }
}

void chopdraw(struct chop *c)
{
    struct wview *w = c->w;
    uint32_t oldst = w->start, oldend = w->end;
    uint16_t olddig = w->digits;
    unsigned i;
    int x, y;

    if (c->mode == M_MANUAL && c->view == V_ASSIGN && !c->confirm) {
        massigndraw(c);
        return;
    }
    if (c->view == V_TYPE) {
        drawtypes(c);
        return;
    }

    /* the wave is drawn as if the selected slice were the whole sound */
    w->digits = 0;
    w->start = c->cut[c->selected];
    w->end = c->cut[c->selected + 1];
    if (c->mode == M_MANUAL && c->view == V_EDGE)
        w->end = c->point;
    wdraw(w);
    w->start = oldst;
    w->end = oldend;
    w->digits = olddig;

    for (i = 1; i < c->parts; i++) {
        if (i == c->selected || i == c->selected + 1u)
            continue;
        x = wcol(w, c->cut[i]);
        for (y = 12; y < 42; y += 3)
            winv(x, y, 1, 1);
    }

    drawctl(c);
    wflush();
}
