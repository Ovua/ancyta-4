#include "chop.h"

static const uint8_t typeord[5] = { M_MANUAL, M_TRANSIENT, M_LAZY, M_BPM, M_REGIONS };
static const uint8_t divsteps[6] = { 4, 8, 16, 32, 12, 24 };

static int editslice(struct chop *c);
static int typekey(struct chop *c, int key);
static int edgekey(struct chop *c, int key);

static int pluskey(int k) { return k == '+' || k == 0x1C || k == 0xF1; }
static int minuskey(int k) { return k == '-' || k == 0x1D || k == 0xF2; }

static void resplit(struct chop *c)
{
    if (chopsplit(c)) {
        c->parts = 1;
        chopsplit(c);
    }
}

void chopopen(struct chop *c)
{
    struct wview *w = c->w;

    c->assignone = 0;
    wcommitnum(w);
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
    c->progmode = 0;
    c->lazyrun = c->previewing = c->confirm = 0;
    c->text = 0;

    w->zoommode = w->zoom = 0;
    w->viewst = 0;
    w->viewlen = w->length;

    if (w->count && !w->status) {
        wpadgate(w, 1);
        wchanged(w);
        resplit(c);
    }
}

void chopstop(struct chop *c)
{
    if (!c->previewing)
        return;
    if (!xportbusy())
        vstopall();
    c->previewing = 0;
    c->lazyrun = 0;
}

int chopplay(struct chop *c)
{
    struct wview *w = c->w;
    uint32_t start, end, from, to;
    uint8_t tune, ctune;

    if (c->previewing) {
        if (c->lazyrun || vbusy()) {
            chopstop(c);
            return R_REDRAW;
        }
        c->previewing = 0;
        c->lazyrun = 0;
    }
    if (xportbusy()) {
        c->text = "STOP SEQUENCE FOR AUDITION";
        return R_REDRAW;
    }

    dwindow(w->desc, &tune, &start, &end, 0);
    ctune = wtune(c);

    if (c->view == V_LAZY) {
        dwindow(w->desc, &ctune, &start, &end, 1);
        vstopall();
        w->playv = 0xFFFF;
        preview(did(w->desc));
        dwindow(w->desc, &tune, &start, &end, 1);

        c->parts = 1;
        c->selected = 0;
        chopsplit(c);
        c->lazyrun = 1;
    } else {
        from = c->cut[c->selected];
        to = c->cut[c->selected + 1];
        if (c->mode == M_MANUAL && c->view == V_EDGE && c->point > from && c->point < to)
            to = c->point;

        dwindow(w->desc, &ctune, &from, &to, 1);
        w->playv = 0xFFFF;
        preview(did(w->desc));
        dwindow(w->desc, &tune, &start, &end, 1);
    }
    c->previewing = 1;
    return R_REDRAW;
}

static int playpos(struct chop *c, uint32_t *pos)
{
    struct wview *w = c->w;
    uint32_t p, best = 0xFFFFFFFF;
    int v, found = -1;

    if (seqlocked() || dsptry())
        return -1;

    if (w->playv < 32 && !wvoicepos(w, w->playv, &p)
        && p >= w->start && p < w->end) {
        found = w->playv;
        best = p;
    } else {
        for (v = 0; v < 32; v++) {
            if (wvoicepos(w, v, &p) || p < w->start || p >= w->end)
                continue;
            if (p < best) {
                best = p;
                found = v;
            }
        }
    }
    dsprel();

    if (found < 0)
        return -1;
    w->playv = found;
    *pos = best;
    return 0;
}

static void lazymark(struct chop *c)
{
    uint32_t p;

    if (c->parts >= MAX_SLICES || playpos(c, &p))
        return;
    if (p >= c->w->end || p <= c->cut[c->parts - 1])
        return;

    c->cut[c->parts] = p;
    c->cut[c->parts + 1] = c->w->end;
    c->selected = c->parts;
    c->parts++;
}

int choppoll(struct chop *c)
{
    uint32_t p;

    if (!c->lazyrun || playpos(c, &p) == 0)
        return 0;
    if (!vownfree())
        return 0;
    c->lazyrun = 0;
    c->previewing = 0;
    return 1;
}

static int inscut(struct chop *c, unsigned at, uint32_t frame)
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
        c->w->zoommode = 0;
        c->text = 0;
        wfitedge(c);
    }
    return R_REDRAW;
}

static int splitjoin(struct chop *c)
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
        return inscut(c, c->selected + 1, a + (b - a) / 2);
    }

    if (!c->selected)
        return R_IGNORE;
    for (i = c->selected; i < c->parts; i++)
        c->cut[i] = c->cut[i + 1];
    c->parts--;
    c->selected--;
    return R_REDRAW;
}

static void mpreset(struct chop *c)
{
    if (c->selected + 1 == c->parts)
        c->point = c->cut[c->selected];
    else
        c->point = c->cut[c->selected + 1];
    c->text = 0;
}

static void mpclamp(struct chop *c)
{
    uint32_t lo = c->cut[c->selected], hi = c->cut[c->selected + 1];

    if (c->point < lo)
        c->point = lo;
    if (c->point > hi)
        c->point = hi;
}

static int mcut(struct chop *c)
{
    uint32_t lo = c->cut[c->selected], hi = c->cut[c->selected + 1];

    chopstop(c);
    wcommitedge(c);

    if (c->parts >= MAX_SLICES)
        c->text = "MAX 64 SLICES";
    else if (c->point <= lo || c->point > hi)
        c->text = "MOVE CUT FIRST";
    else if (c->point == hi)
        c->text = "END: USE ASSIGN";
    else
        return inscut(c, c->selected + 1, c->point);
    return R_REDRAW;
}

static void picktype(struct chop *c)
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

static int showtypes(struct chop *c)
{
    chopstop(c);
    c->view = V_TYPE;
    c->w->digits = 0;
    return R_REDRAW;
}

static int showrev(struct chop *c)
{
    struct wview *w = c->w;

    chopstop(c);
    c->view = V_REVIEW;
    c->field = F_SLICE;
    w->digits = 0;
    w->zoommode = 0;
    w->zoom = 0;
    w->viewst = 0;
    w->viewlen = w->length;
    wchanged(w);
    return R_REDRAW;
}

static int leavepg(struct chop *c, int result)
{
    if (result != R_LEAVE)
        wpadgate(c->w, 0);
    chopstop(c);
    c->w->page = 0;
    c->w->digits = 0;
    if (result == R_REDRAW)
        wrebuild(c->w);
    return result;
}

static int goback(struct chop *c)
{
    if (c->view != V_ASSIGN)
        return leavepg(c, R_REDRAW);
    if (c->mode == M_MANUAL)
        return editslice(c);
    return showrev(c);
}

static int editslice(struct chop *c)
{
    struct wview *w = c->w;

    if (c->view == V_LAZY) {
        if (!c->lazyrun)
            return chopplay(c);
        lazymark(c);
        return R_REDRAW;
    }
    if (c->redetect)
        return R_REDRAW;

    c->text = 0;
    chopstop(c);
    c->view = V_EDGE;
    c->edge = 1;
    w->field = 2;
    w->group = 2;
    w->digits = 0;
    w->zoommode = 0;
    wfitedge(c);
    return R_REDRAW;
}

static int goassign(struct chop *c)
{
    c->assignone = 0;
    if (c->redetect)
        return R_REDRAW;

    if (c->view == V_LAZY) {
        chopstop(c);
        c->view = V_REVIEW;
    }
    if (c->view == V_ASSIGN) {
        chopstop(c);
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

static int padhit(struct chop *c, int key)
{
    int slice, bank;

    if (c->view == V_LAZY) {
        if (!c->lazyrun)
            return chopplay(c);
        lazymark(c);
        return R_REDRAW;
    }

    if (key >= 0x80 && key <= 0xBF) {
        slice = key & 63;
    } else {
        bank = lastbank() & 48;
        if (bank >= ((c->parts + 15) & ~15))
            return R_IGNORE;
        slice = bank + (lastpad() & 15);
    }
    if (slice >= c->parts)
        return R_IGNORE;

    if (c->view == V_EDGE)
        wcommitedge(c);
    c->w->digits = 0;
    c->selected = slice;
    chopstop(c);

    if (c->view == V_EDGE) {
        if (c->mode == M_MANUAL)
            mpreset(c);
        wfitedge(c);
    }
    return chopplay(c);
}

static int fldok(const struct chop *c, int f)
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

static int nextfld(struct chop *c, int d)
{
    int f = c->field;

    c->w->digits = 0;
    do {
        f += d;
        if (f < 0 || f > F_GAP)
            f = d > 0 ? F_COUNT : F_GAP;
    } while (!fldok(c, f));
    c->field = f;
    return R_REDRAW;
}

static uint16_t *fldval(struct chop *c)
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

static int rebuild(struct chop *c, uint16_t *val, uint16_t old, uint16_t oldparts)
{
    uint32_t n;

    if (c->mode == M_TRANSIENT) {
        chopdetect(c);
        return R_REDRAW;
    }
    if (c->mode == M_BPM) {
        n = (uint32_t)divsteps[c->div] * c->beats * c->bars;
        if (n > 0xFFFF || n / 4 > MAX_SLICES)
            goto toomany;
        c->parts = n / 4;
    }
    if (chopsplit(c))
        goto toomany;
    if (c->selected >= c->parts)
        c->selected = 0;
    return R_REDRAW;

toomany:
    *val = old;
    c->text = "MAX 64 REGIONS / CHECK LENGTH";
    c->parts = oldparts;
    chopsplit(c);
    return R_REDRAW;
}

static int setfld(struct chop *c, int v)
{
    uint16_t *val = fldval(c);
    uint16_t old = *val, oldparts = c->parts;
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
        chopstop(c);
        c->selected = 0;
        c->parts = c->mode == M_LAZY ? 1 : 16;
        return rebuild(c, val, old, oldparts);
    case F_PITCH:
        wpitchdraw(c);
        return R_NO_REDRAW;
    case F_COUNT:
    case F_DIV:
    case F_BARS:
    case F_GAP:
        return rebuild(c, val, old, oldparts);
    }
    return R_REDRAW;
}

static int digit(struct chop *c, int key)
{
    struct wview *w = c->w;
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
    return setfld(c, (int16_t)v);
}

static int confkey(struct chop *c, int key)
{
    struct wview *w = c->w;

    if (key == KEY_F4) {
        c->confirm = 0;
        return R_REDRAW;
    }
    if (key != KEY_F1)
        return R_IGNORE;

    c->confirm = 0;
    w->digits = 0;
    c->text = "COPYING... MAIN / F4 CANCEL";
    if (w->lcderr)
        return leavepg(c, R_MAIN);
    if (massign(c))
        return R_REDRAW;

    if (c->assignone) {
        wchanged(w);
        return editslice(c);
    }
    w->desc = sdesc(c->ids[0]);
    wpadgate(w, 0);
    w->page = 0;
    wrebuild(w);
    wload(w);
    return R_SOUNDS;
}

int chopkey(struct chop *c, int key)
{
    if (c->mode == M_MANUAL && c->view == V_ASSIGN && !c->confirm)
        return R_MANUAL_ASSIGN;
    if (key >= 0x80 && key <= 0xBF)
        return c->view == V_TYPE ? R_IGNORE : padhit(c, key);
    if (key == 'h')
        return R_IGNORE;

    if (!c->confirm) {
        if (c->view == V_TYPE)
            return typekey(c, key);
        if (c->view == V_EDGE)
            return edgekey(c, key);
    }

    if (key == 'M')
        return leavepg(c, R_MAIN);
    if (key == 'P' || key == 'N')
        return R_IGNORE;
    if (key == 'D')
        return padhit(c, key);
    if (c->confirm)
        return confkey(c, key);

    switch (key) {
    case KEY_F4:
        if (c->view == V_REVIEW || c->view == V_LAZY)
            return showtypes(c);
        return goback(c);
    case KEY_F1:
        if (c->view == V_REVIEW || c->view == V_LAZY)
            return goassign(c);
        return showtypes(c);
    case KEY_F2:
        return editslice(c);
    case KEY_F3:
        if (c->view == V_LAZY) {
            chopstop(c);
            c->view = V_REVIEW;
            return editslice(c);
        }
        return c->view == V_REVIEW ? chopplay(c) : goassign(c);
    case '>': case '!':
        return nextfld(c, 1);
    case '<': case '^':
        return nextfld(c, -1);
    case KEY_ENTER:
        if (!c->w->digits)
            return chopplay(c);
        c->w->digits = 0;
        return R_REDRAW;
    case 'H':
        return R_IGNORE;
    case '.':
        if (c->mode != M_MANUAL || c->view != V_REVIEW)
            return R_IGNORE;
        c->edge = 1;
        return splitjoin(c);
    }

    if (pluskey(key) || minuskey(key)) {
        if (c->field == F_PITCH)
            return wpitchadj(c, pluskey(key) ? 1 : -1);
        c->w->digits = 0;
        c->text = 0;
        return setfld(c, (int16_t)*fldval(c) + (pluskey(key) ? 1 : -1));
    }
    if (key >= '0' && key <= '9')
        return digit(c, key);

    return leavepg(c, R_LEAVE);
}

static int typekey(struct chop *c, int key)
{
    int i, d = 0;

    if (key == 'M')
        return leavepg(c, R_MAIN);
    if (key == KEY_F4)
        return goback(c);
    if (key == KEY_F3)
        return R_IGNORE;

    if (key >= '1' && key <= '5')
        c->mode = typeord[key - '1'];
    if ((key >= '1' && key <= '5') || key == KEY_ENTER || key == KEY_F1) {
        if (!c->w->count || c->w->status)
            return R_IGNORE;
        picktype(c);
        if (c->mode == M_MANUAL) {
            mpreset(c);
            return editslice(c);
        }
        if (c->mode == M_TRANSIENT)
            chopdetect(c);
        return R_REDRAW;
    }

    if (key == '!' || key == '>' || pluskey(key))
        d = 1;
    else if (key == '^' || key == '<' || minuskey(key))
        d = -1;
    else
        return R_IGNORE;

    for (i = 0; i < 5; i++)
        if (typeord[i] == c->mode)
            break;
    i = (i == 5 ? 0 : i) + d;
    if (i < 0)
        i = 4;
    else if (i > 4)
        i = 0;
    c->mode = typeord[i];
    return R_REDRAW;
}

static uint32_t *edgeptr(struct chop *c, unsigned *idx)
{
    if (c->mode == M_MANUAL && c->w->field == 2) {
        *idx = 0;
        return &c->point;
    }
    *idx = c->selected + c->edge;
    return &c->cut[*idx];
}

static int edgeset(struct chop *c, uint32_t v)
{
    unsigned k;
    uint32_t *p = edgeptr(c, &k);
    uint32_t lo, hi;

    if (p == &c->point) {
        c->point = v;
        mpclamp(c);
    } else {
        lo = k ? c->cut[k - 1] + 1 : 0;
        hi = k < c->parts ? c->cut[k + 1] - 1 : c->w->length;
        if (v < lo)
            v = lo;
        if (v > hi)
            v = hi;
        *p = v;
        if (c->mode == M_MANUAL)
            mpclamp(c);
    }
    c->text = 0;
    wfollow(c);
    return R_REDRAW;
}

static int edgezoom(struct chop *c, int d)
{
    struct wview *w = c->w;
    uint32_t len;
    unsigned k;
    int z = w->zoom + d;

    if (z < 0 || z > 8)
        return R_IGNORE;
    w->zoom = z;

    len = wedgerng(c);
    while (z-- > 0)
        len = (len + 1) / 2;
    w->viewlen = len;

    if (w->zoom == 0) {
        wfitedge(c);
    } else {
        wcenter(w, *edgeptr(c, &k));
        wchanged(w);
    }
    return R_REDRAW;
}

static int edgekey(struct chop *c, int key)
{
    struct wview *w = c->w;
    uint32_t step, v;
    unsigned k;
    uint16_t clicks;
    int d;

    switch (key) {
    case 'M':
        return leavepg(c, R_MAIN);
    case KEY_F4:
        return c->mode == M_MANUAL ? showtypes(c) : showrev(c);
    case 'h': case 'N': case 'P':
        return R_IGNORE;
    case 'H':
        w->zoommode ^= 1;
        if (!w->zoommode)
            wfitedge(c);
        return R_REDRAW;
    case 'D':
        return padhit(c, key);
    case KEY_F1:
        if (c->mode == M_MANUAL)
            return mcut(c);
        wcommitedge(c);
        w->field = 1;
        return wedgefld(c);
    case KEY_F2:
        if (c->mode == M_MANUAL)
            return chopplay(c);
        wcommitedge(c);
        w->field = 2;
        return wedgefld(c);
    case KEY_F3:
        if (c->mode != M_MANUAL)
            return chopplay(c);
        wcommitedge(c);
        return goassign(c);
    case '.':
        return c->mode == M_MANUAL ? mcut(c) : splitjoin(c);
    case KEY_ENTER:
        if (w->field == 3) {
            wpitchok(c);
            return R_REDRAW;
        }
        if (!w->digits)
            return chopplay(c);
        w->digits = 0;
        return R_REDRAW;
    case '^': case '!': case '<': case '>':
        return wedgemove(c, key);
    }

    if (key == '+' || key == 0x1C || key == '-' || key == 0x1D) {
        d = (key == '+' || key == 0x1C) ? 1 : -1;
        if (w->zoommode)
            return edgezoom(c, d);
    } else if (key == 0xF1 || key == 0xF2) {
        d = key == 0xF1 ? 1 : -1;
    } else if (key >= '0' && key <= '9') {
        if (w->field == 3)
            return wpitchdig(c, key);
        if (w->digits >= 3)
            return R_IGNORE;
        w->draft = (w->digits ? w->draft * 10 : 0) + key - '0';
        w->digits++;
        return edgeset(c, wcompose(w, *edgeptr(c, &k)));
    } else {
        return R_IGNORE;
    }

    if (w->field == 3)
        return wpitchadj(c, d);

    w->digits = 0;
    clicks = wheelclk();
    if (clicks == 0)
        clicks = 1;
    if (clicks > 1024)
        clicks = 1024;
    step = wwheel(clicks);

    v = *edgeptr(c, &k);
    if (d > 0)
        v += step;
    else
        v = v > step ? v - step : 0;
    return edgeset(c, v);
}
