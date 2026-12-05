#include <string.h>
#include "song.h"

#define NOSEL       0xFF
#define SONGFLD     1
#define FIRSTNAME   2
#define LASTNAME    13
#define LOOPFLD     14

#define KEY_ENTER   0x0D
#define KEY_F1      0x78
#define KEY_F2      0x79
#define KEY_F3      0x7A
#define KEY_F4      0x75
#define KEY_STOP    0x50
#define KEY_MAIN    0x4D
#define KEY_REDRAW  0x7E

static const char namechars[] = " ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789-#";
#define NCHARS      38

static const uint8_t exitkeys[] = {
    0x41, 0x42, 0x43, 0x45, 0x46, 0x4A, 0x4B, 0x4C, 0x4F, 0x52, 0x53, 0x55,
    0x61, 0x62, 0x63, 0x64, 0x69, 0x6B, 0x6C, 0x73, 0x74, 0x2F
};
static const uint8_t pagekeys[] = {
    '+', '-', '0', '1', '2', '3', '4', '5', '6', '7', '8', '9',
    KEY_ENTER, '<', '>', '^', '!', KEY_F1, KEY_F2, KEY_F3, KEY_F4
};

static int idle(void)
{
    return ostransportsta() == 0 && ostransportflagsnow() == 0;
}

static int onsong(const SONGST *s)
{
    return s->cur == SONGFLAG + s->song;
}

static void changed(SONGST *s)
{
    s->stale = 1;
    s->sdirty = 1;
    songcalcl(s);
    songbuildrows(s);
}

static void flushsave(SONGST *s)
{
    if (!s->sdirty && !s->pend)
        return;
    s->sdirty = 0;
    if (idle())
        songsv(s);
    else
        s->pend = 1;
}

static int freeitem(const SONGST *s)
{
    int i;

    for (i = 0; i < MAXI; i++)
        if (!s->items[i].container)
            return i;
    return -1;
}

static int seqok(const SONGST *s, int q)
{
    return (s->cur & SONGFLAG) || !songcontains(s, q, s->cur);
}

static int recorded(const SONGST *s, int q)
{
    return s->hasc[q] || s->seqlen[q] || s->names[q][0] != ' ';
}

static int mine(const SONGST *s, const SONGBLK *b)
{
    return b->container && b->container == s->cur;
}

static uint16_t lastbar(const SONGST *s)
{
    uint16_t m = 0, e;
    int i;

    for (i = 0; i < MAXI; i++) {
        if (!mine(s, &s->items[i]))
            continue;
        e = songitend(s, &s->items[i]);
        if (e > m)
            m = e;
    }
    return m;
}

static void readlen(SONGST *s, int q)
{
    if (idle())
        s->seqlen[q] = osldseq(q);
}

static void nearest(SONGST *s, int q, uint16_t bar)
{
    unsigned best = 0xFFFF, d;
    SONGBLK *b;
    uint16_t e;
    int i;

    for (i = 0; i < MAXI; i++) {
        b = &s->items[i];
        if (!mine(s, b) || b->seq != q)
            continue;
        if (bar < b->bar) {
            d = b->bar - bar;
        } else {
            e = songitend(s, b);
            d = bar <= e ? 0 : bar - e;
        }
        if (d < best) {
            best = d;
            s->sel = i;
        }
    }
}

static void selfirst(SONGST *s)
{
    s->sel = NOSEL;
    if (s->nrows)
        nearest(s, s->rows[0], 0);
}

static void sideways(SONGST *s, int dir)
{
    SONGBLK *c = songsel(s), *b;
    int best = NOSEL, i, behind;

    if (!c)
        return;

    for (i = 0; i < MAXI; i++) {
        b = &s->items[i];
        if (b->container != s->cur || b->seq != c->seq || i == s->sel)
            continue;
        if (dir > 0)
            behind = b->bar < c->bar || (b->bar == c->bar && i < s->sel);
        else
            behind = b->bar > c->bar || (b->bar == c->bar && i > s->sel);
        if (behind)
            continue;
        if (best == NOSEL
            || (dir > 0 ? b->bar < s->items[best].bar : b->bar > s->items[best].bar))
            best = i;
    }
    if (best != NOSEL)
        s->sel = best;
}

static void updown(SONGST *s, int dir)
{
    SONGBLK *b = songsel(s);
    int r;

    if (!b)
        return;
    r = songrowof(s, b->seq) + dir;
    if (r < 0) {
        if (onsong(s))
            s->tsel = SONGFLD;
        return;
    }
    if (r < s->nrows)
        nearest(s, s->rows[r], b->bar);
}

static void enter(SONGST *s)
{
    s->nmode = 0;
    s->emode = 0;
    s->tsel = 0;
    s->vbar = 1;
    s->vrow = 0;
    songbuildrows(s);
    selfirst(s);
    songfixview(s);
}

static void setsong(SONGST *s, int n)
{
    s->song = n;
    s->cur = SONGFLAG + n;
    s->nstk = 0;
    s->stale = 1;
    songcalcl(s);
    enter(s);
    s->tsel = SONGFLD;
    s->nmode = 0;
}

static void additem(SONGST *s)
{
    SONGBLK *d, *c;
    uint32_t bar;
    int f, q;

    s->addprev = s->sel;
    f = freeitem(s);
    if (f < 0) {
        s->msg = "MAX 160 BLOCKS";
        return;
    }

    d = &s->items[f];
    c = songsel(s);
    if (c) {
        d->container = c->container;
        d->seq = c->seq;
        d->reps = c->reps;
        bar = songitend(s, c) + 1;
    } else {
        for (q = 1; q <= MAXS; q++)
            if (seqok(s, q) && s->names[q][0] != ' ')
                break;
        if (q > MAXS) {
            s->msg = "NO RECORDED SEQ";
            return;
        }
        bar = lastbar(s) + 1;
        d->container = s->cur;
        d->seq = q;
        d->reps = 1;
    }
    d->bar = bar > MAXBAR ? MAXBAR : bar;

    s->sel = s->addnew = f;
    s->emode = 1;
    s->efld = 0;
    s->edig = 0;
    readlen(s, d->seq);
    changed(s);
    songfixview(s);
}

static void editback(SONGST *s)
{
    uint8_t a = s->addnew;

    s->emode = 0;
    s->addnew = NOSEL;
    if (a == NOSEL || a != s->sel)
        return;

    s->items[a].container = 0;
    s->sel = s->addprev;
    changed(s);
    if (!songsel(s))
        selfirst(s);
    songfixview(s);
}

static void removeitem(SONGST *s)
{
    SONGBLK *b = songsel(s);
    uint8_t was = s->sel;

    if (!b)
        return;
    sideways(s, 1);
    if (s->sel == was)
        sideways(s, -1);
    if (s->sel == was)
        s->sel = NOSEL;

    b->container = 0;
    changed(s);
    if (!songsel(s))
        selfirst(s);
    songfixview(s);
}

static void openitem(SONGST *s)
{
    SONGBLK *b = songsel(s);

    if (!b)
        return;
    if (s->nstk >= MAXDEP) {
        s->msg = "MAX 8 LEVELS";
        return;
    }
    s->stk[s->nstk++] = s->cur;
    s->cur = b->seq;
    enter(s);
}

static void goback(SONGST *s)
{
    uint8_t left = s->cur;
    int i;

    if (!s->nstk)
        return;
    s->cur = s->stk[--s->nstk];
    enter(s);

    for (i = 0; i < MAXI; i++) {
        if (s->items[i].container == s->cur && s->items[i].seq == left) {
            s->sel = i;
            songfixview(s);
            return;
        }
    }
}

static char nextchar(char c, int dir)
{
    const char *p = strchr(namechars, c);
    int i = (p && c) ? p - namechars : 0;

    i += dir;
    if (i < 0)
        i = NCHARS - 1;
    if (i >= NCHARS)
        i = 0;
    return namechars[i];
}

static void setseq(SONGST *s, SONGBLK *b, int q)
{
    b->seq = q;
    readlen(s, q);
    songfill1(s, q);
    changed(s);
    songfixview(s);
}

static void editstep(SONGST *s, int dir)
{
    SONGBLK *b = songsel(s);
    int q, v;

    if (!b)
        return;

    switch (s->efld) {
    case 0:
        q = b->seq;
        do {
            q += dir;
            if (q == 0 || q > MAXS)
                return;
        } while (!seqok(s, q) || !recorded(s, q));
        setseq(s, b, q);
        return;
    case 1:
        v = b->bar + dir;
        if (v == 0 || v > MAXBAR)
            return;
        b->bar = v;
        break;
    default:
        v = b->reps + dir;
        if (v == 0 || v > 99)
            return;
        b->reps = v;
        break;
    }
    changed(s);
    songfixview(s);
}

static void step(SONGST *s, int dir)
{
    SONGBLK *b;
    char *c;
    int n;

    if (s->emode) {
        editstep(s, dir);
        return;
    }

    if (s->tsel == SONGFLD) {
        n = s->song + dir;
        if (n == 0 || n > MAXSONG)
            return;
        flushsave(s);
        setsong(s, n);
        return;
    }
    if (s->tsel == LOOPFLD) {
        s->sloop[s->song - 1] ^= 1;
        s->sdirty = 1;
        songsetloop(s);
        return;
    }
    if (s->tsel) {
        if (!s->nmode)
            return;
        c = &s->snames[s->song - 1][s->tsel - FIRSTNAME];
        *c = nextchar(*c, dir);
        s->sdirty = 1;
        return;
    }

    b = songsel(s);
    if (!b)
        return;
    if (dir > 0 && b->bar < MAXBAR)
        b->bar++;
    else if (dir < 0 && b->bar > 1)
        b->bar--;
    else
        return;
    changed(s);
    songfixview(s);
}

static void typed(SONGST *s, int d)
{
    SONGBLK *b = songsel(s);
    unsigned v;

    if (!b)
        return;
    v = s->edig ? (uint16_t)(s->edval * 10 + d) : (unsigned)d;
    s->edig++;
    s->edval = v;

    if (s->efld == 0) {
        if (v < 1)
            return;
        if (v > MAXS) {
            s->edig = 0;
            return;
        }
        if (!seqok(s, v)) {
            s->msg = "THIS SEQ CONTAINS THE PARENT";
            s->edig = 0;
            return;
        }
        setseq(s, b, v);
        return;
    }

    if (v == 0)
        return;
    if (s->efld == 1) {
        if (v > MAXBAR) {
            s->edig = 0;
            return;
        }
        b->bar = v;
    } else {
        if (v > 99) {
            s->edig = 0;
            return;
        }
        b->reps = v;
    }
    changed(s);
    songfixview(s);
}

static void play(SONGST *s)
{
    s->playreq = 0;
    flushsave(s);
    songcalcl(s);
    if (s->sempty) {
        s->msg = "EMPTY SONG: ADD INSERTS A SEQ";
        return;
    }

    if (s->stale || oscurseq() != T_SEQ) {
        s->msg = "BUILDING SONG...";
        songdrw(s);
        s->msg = 0;
        if (songrender(s))
            return;
        songfillnames(s);
    }
    songsetloop(s);
    osplayst();
}

static void titleside(SONGST *s, int dir)
{
    int t = s->tsel + dir;

    if (s->nmode) {
        if (t >= FIRSTNAME && t <= LASTNAME)
            s->tsel = t;
        return;
    }
    if (s->tsel == SONGFLD) {
        if (dir > 0)
            s->tsel = FIRSTNAME;
    } else if (s->tsel == LOOPFLD) {
        if (dir < 0)
            s->tsel = FIRSTNAME;
    } else {
        s->tsel = dir > 0 ? LOOPFLD : SONGFLD;
    }
}

static void pickfirst(SONGST *s)
{
    selfirst(s);
    songfixview(s);
}

static int pagekey(SONGST *s, int k)
{
    int d, f;

    s->msg = 0;
    if (k == '+' || k == '-') {
        step(s, k == '+' ? 1 : -1);
        return 1;
    }
    if (k >= '0' && k <= '9') {
        if (!s->emode)
            return 0;
        typed(s, k - '0');
        return 1;
    }

    s->edig = 0;
    flushsave(s);

    if (k == KEY_ENTER) {
        if (s->tsel >= FIRSTNAME && s->tsel <= LASTNAME) {
            s->nmode ^= 1;
            s->tsel = FIRSTNAME;
        } else if (s->tsel) {
            ;
        } else if (s->emode) {
            s->emode = 0;
            s->addnew = NOSEL;
        } else if (songsel(s)) {
            s->emode = 1;
            s->efld = 0;
        }
        return 1;
    }

    if (k == '<' || k == '>') {
        d = k == '>' ? 1 : -1;
        if (s->emode) {
            f = s->efld + d;
            if (f >= 0 && f <= 2)
                s->efld = f;
        } else if (s->tsel) {
            titleside(s, d);
        } else if (!songsel(s)) {
            pickfirst(s);
        } else {
            sideways(s, d);
            songfixview(s);
        }
        return 1;
    }

    if (s->nmode) {
        s->nmode = 0;
        s->tsel = FIRSTNAME;
        if (k == KEY_F3 || k == KEY_F4)
            return 1;
    }
    if (s->emode && k == KEY_F3) {
        s->emode = 0;
        s->addnew = NOSEL;
        return 1;
    }
    if (s->emode && k == KEY_F4) {
        editback(s);
        return 1;
    }
    s->emode = 0;
    s->addnew = NOSEL;

    switch (k) {
    case '^':
        if (s->tsel)
            break;
        if (songsel(s)) {
            updown(s, -1);
            songfixview(s);
        } else if (onsong(s)) {
            s->tsel = SONGFLD;
        }
        break;
    case '!':
        if (s->tsel) {
            s->tsel = 0;
            if (!songsel(s))
                pickfirst(s);
        } else if (!songsel(s)) {
            pickfirst(s);
        } else {
            updown(s, 1);
            songfixview(s);
        }
        break;
    case KEY_F1:
        s->tsel = 0;
        additem(s);
        break;
    case KEY_F2:
        if (!s->tsel) {
            removeitem(s);
            flushsave(s);
        }
        break;
    case KEY_F3:
        if (!s->tsel)
            openitem(s);
        break;
    case KEY_F4:
        s->tsel = 0;
        goback(s);
        break;
    default:
        return 0;
    }
    return 1;
}

void songpg(SONGST *s)
{
    uint8_t f;
    int prev = oscurseq(), k;

    if (prev != T_SEQ || !s->prevseq)
        s->prevseq = prev;
    s->active = 1;
    s->emode = 0;
    s->tsel = 0;
    s->msg = 0;
    s->playreq = 0;
    s->stale = 1;
    if (!s->pend)
        songld(s);
    if (s->song < 1 || s->song > MAXSONG)
        s->song = 1;
    s->cur = SONGFLAG + s->song;
    s->nstk = 0;

    if (idle()) {
        flushsave(s);
        songlens(s);
    }
    songfillnames(s);
    songcalcl(s);
    enter(s);
    songdrw(s);

    for (;;) {
        if (s->recrej) {
            s->recrej = 0;
            s->msg = "TO RECORD, GO TO MAIN";
            songdrw(s);
        }
        if (s->playreq) {
            play(s);
            songdrw(s);
        }

        s->inkey = 1;
        k = osgetkey();
        s->inkey = 0;
        if (!k)
            continue;

        if (k == KEY_REDRAW) {
            if (!s->playreq)
                continue;
            play(s);
        } else if (k == KEY_STOP) {
            if (s->playreq) {
                play(s);
            } else {
                flushsave(s);
                songnowview(s);
            }
        } else if (k == KEY_MAIN) {
            if (ostransportsta())
                break;
            f = ostransportflagsnow();
            if (f & 0x1E) {
                osstoprec();
                s->msg = "TO RECORD, GO TO MAIN";
            } else if (f & 1) {
                continue;
            } else {
                break;
            }
        } else if (memchr(exitkeys, k, sizeof exitkeys)) {
            break;
        } else if (!memchr(pagekeys, k, sizeof pagekeys) || !pagekey(s, k)) {
            continue;
        }
        songdrw(s);
    }

    flushsave(s);
    if (s->gmode) {
        s->gmode = 0;
        oslcdtxt();
    }
    if (idle() && s->prevseq != oscurseq())
        osselseq(s->prevseq);
    s->active = 0;
}
