#include "song.h"
#include <string.h>

static const char CHARS[] = " ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789-#";
#define NCH 38

static int idle(void) { return ostransportsta() == 0 && ostransportflagsnow() == 0; }

static void dirty(SONGST *s)
{
    s->stale = 1;
    s->sdirty = 1;
    songcalcl(s);
    songbuildrows(s);
}

static void flushsave(SONGST *s)
{
    if (!s->sdirty && !s->pend) return;
    if (idle()) {
        s->sdirty = 0;
        songsv(s);
    } else {
        s->pend = 1;
        s->sdirty = 0;
    }
}

static int freeit(const SONGST *s)
{
    for (int i = 0; i < MAXI; i++)
        if (!s->items[i].container) return i;
    return -1;
}

static int seqok(const SONGST *s, int q)
{
    return (s->cur & 0x80) || !songcontains(s, q, s->cur);
}

static int seqrec(const SONGST *s, int q)
{
    return s->hasc[q] || s->seqlen[q] || s->names[q][0] != ' ';
}

static uint16_t contend(const SONGST *s)
{
    uint16_t m = 0;
    for (int i = 0; i < MAXI; i++)
        if (s->items[i].container && s->items[i].container == s->cur) {
            uint16_t e = songitend(s, &s->items[i]);
            if (e > m) m = e;
        }
    return m;
}

static void lenif(SONGST *s, int q)
{
    if (!idle()) return;
    uint16_t n = (uint16_t)osldseq(q);
    s->seqlen[q] = n;
}

static void nearest(SONGST *s, int q, uint16_t bar)
{
    unsigned best = 0xFFFF;
    for (int i = 0; i < MAXI; i++) {
        SONGBLK *b = &s->items[i];
        if (!b->container || b->container != s->cur || b->seq != q) continue;
        unsigned d;
        if (bar < b->bar) d = b->bar - bar;
        else {
            uint16_t e = songitend(s, b);
            d = bar <= e ? 0 : bar - e;
        }
        if (d < best) {
            best = d;
            s->sel = (uint8_t)i;
        }
    }
}

static void selfirst(SONGST *s)
{
    s->sel = 0xFF;
    if (s->nrows) nearest(s, s->rows[0], 0);
}

static void rowmove(SONGST *s, int dir)
{
    SONGBLK *c = songsel(s);
    if (!c) return;
    int best = 0xFF;
    for (int i = 0; i < MAXI; i++) {
        SONGBLK *b = &s->items[i];
        if (b->container != s->cur || b->seq != c->seq || i == s->sel) continue;
        if (dir > 0 ? (b->bar < c->bar || (b->bar == c->bar && i < s->sel))
                    : (b->bar > c->bar || (b->bar == c->bar && i > s->sel)))
            continue;
        if (best == 0xFF || (dir > 0 ? b->bar < s->items[best].bar : b->bar > s->items[best].bar)) best = i;
    }
    if (best != 0xFF) s->sel = (uint8_t)best;
}

static void rowstep(SONGST *s, int dir)
{
    SONGBLK *b = songsel(s);
    if (!b) return;
    int r = songrowof(s, b->seq) + dir;
    if (r < 0) {
        if (s->cur == 0x80 + s->song) s->tsel = 1;
        return;
    }
    if (r >= s->nrows) return;
    nearest(s, s->rows[r], b->bar);
}

static void enterc(SONGST *s)
{
    s->nmode = 0;
    s->vbar = 1;
    s->vrow = 0;
    s->emode = 0;
    s->tsel = 0;
    songbuildrows(s);
    selfirst(s);
    songfixview(s);
}

static void setsong(SONGST *s, int n)
{
    s->song = (uint8_t)n;
    s->cur = (uint8_t)(0x80 + n);
    s->nstk = 0;
    s->stale = 1;
    songcalcl(s);
    enterc(s);
    s->tsel = 1;
    s->nmode = 0;
}

static void kadd(SONGST *s)
{
    s->addprev = s->sel;
    int f = freeit(s);
    if (f < 0) {
        s->msg = "MAX 160 BLOCKS";
        return;
    }
    SONGBLK *d = &s->items[f], *c = songsel(s);
    uint32_t bar;
    if (c) {
        d->container = c->container;
        d->seq = c->seq;
        d->reps = c->reps;
        bar = (uint32_t)songitend(s, c) + 1;
    } else {
        int q = 1;
        while (q <= MAXS && (!seqok(s, q) || s->names[q][0] == ' ')) q++;
        if (q > MAXS) {
            s->msg = "NO RECORDED SEQ";
            return;
        }
        bar = (uint32_t)contend(s) + 1;
        d->container = s->cur;
        d->seq = (uint8_t)q;
        d->reps = 1;
    }
    d->bar = (uint16_t)(bar > MAXBAR ? MAXBAR : bar);
    s->sel = s->addnew = (uint8_t)f;
    s->emode = 1;
    s->efld = 0;
    s->edig = 0;
    lenif(s, d->seq);
    dirty(s);
    songfixview(s);
}

static void edback(SONGST *s)
{
    s->emode = 0;
    uint8_t a = s->addnew;
    s->addnew = 0xFF;
    if (a == 0xFF || a != s->sel) return;
    s->items[a].container = 0;
    s->sel = s->addprev;
    dirty(s);
    if (!songsel(s)) selfirst(s);
    songfixview(s);
}

static void krem(SONGST *s)
{
    SONGBLK *b = songsel(s);
    if (!b) return;
    uint8_t orig = s->sel;
    rowmove(s, 1);
    if (s->sel == orig) rowmove(s, -1);
    if (s->sel == orig) s->sel = 0xFF;
    b->container = 0;
    dirty(s);
    if (!songsel(s)) selfirst(s);
    songfixview(s);
}

static void kopen(SONGST *s)
{
    SONGBLK *b = songsel(s);
    if (!b) return;
    if (s->nstk >= MAXDEP) {
        s->msg = "MAX 8 LEVELS";
        return;
    }
    s->stk[s->nstk++] = s->cur;
    s->cur = b->seq;
    enterc(s);
}

static void kback(SONGST *s)
{
    if (!s->nstk) return;
    uint8_t left = s->cur;
    s->cur = s->stk[--s->nstk];
    enterc(s);
    for (int i = 0; i < MAXI; i++)
        if (s->items[i].container == s->cur && s->items[i].seq == left) {
            s->sel = (uint8_t)i;
            songfixview(s);
            return;
        }
}

static char nxchar(char c, int dir)
{
    const char *p = strchr(CHARS, c);
    int i = p && c ? (int)(p - CHARS) : 0;
    i += dir;
    if (i < 0) i = NCH - 1;
    if (i >= NCH) i = 0;
    return CHARS[i];
}

static void edseq(SONGST *s, SONGBLK *b, int q)
{
    b->seq = (uint8_t)q;
    lenif(s, q);
    songfill1(s, q);
    dirty(s);
    songfixview(s);
}

static void edinc(SONGST *s, int dir)
{
    SONGBLK *b = songsel(s);
    if (!b) return;
    if (s->efld == 0) {
        int q = b->seq;
        do {
            q += dir;
            if (q == 0 || q > MAXS) return;
        } while (!seqok(s, q) || !seqrec(s, q));
        edseq(s, b, q);
        return;
    }
    if (s->efld == 1) {
        int v = b->bar + dir;
        if (v == 0 || v > MAXBAR) return;
        b->bar = (uint16_t)v;
    } else {
        int v = b->reps + dir;
        if (v == 0 || v > 99) return;
        b->reps = (uint8_t)v;
    }
    dirty(s);
    songfixview(s);
}

static void kinc(SONGST *s, int dir)
{
    if (s->emode) {
        edinc(s, dir);
        return;
    }
    if (s->tsel == 1) {
        int n = s->song + dir;
        if (n == 0 || n > MAXSONG) return;
        flushsave(s);
        setsong(s, n);
        return;
    }
    if (s->tsel == 14) {
        s->sloop[s->song - 1] ^= 1;
        s->sdirty = 1;
        songsetloop(s);
        return;
    }
    if (s->tsel) {
        if (!s->nmode) return;
        char *c = &s->snames[s->song - 1][s->tsel - 2];
        *c = nxchar(*c, dir);
        s->sdirty = 1;
        return;
    }
    SONGBLK *b = songsel(s);
    if (!b) return;
    if (dir > 0) {
        if (b->bar >= MAXBAR) return;
        b->bar++;
    } else {
        if (b->bar <= 1) return;
        b->bar--;
    }
    dirty(s);
    songfixview(s);
}

static void eddig(SONGST *s, int d)
{
    SONGBLK *b = songsel(s);
    if (!b) return;
    unsigned v = s->edig ? (unsigned)(uint16_t)(s->edval * 10 + d) : (unsigned)d;
    s->edig++;
    s->edval = (uint16_t)v;
    if (s->efld == 0) {
        if (v < 1) return;
        if (v > MAXS) { s->edig = 0; return; }
        if (!seqok(s, (int)v)) {
            s->msg = "THIS SEQ CONTAINS THE PARENT";
            s->edig = 0;
            return;
        }
        edseq(s, b, (int)v);
        return;
    }
    if (!v) return;
    if (s->efld == 1) {
        if (v > MAXBAR) { s->edig = 0; return; }
        b->bar = (uint16_t)v;
    } else {
        if (v > 99) { s->edig = 0; return; }
        b->reps = (uint8_t)v;
    }
    dirty(s);
    songfixview(s);
}

static void doplay(SONGST *s)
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
        s->msg = NULL;
        if (songrender(s)) return;
        songfillnames(s);
    }
    songsetloop(s);
    osplayst();
}

static const uint8_t EXITK[] = {0x41, 0x42, 0x43, 0x45, 0x46, 0x4A, 0x4B, 0x4C, 0x4F, 0x52, 0x53, 0x55,
                                0x61, 0x62, 0x63, 0x64, 0x69, 0x6B, 0x6C, 0x73, 0x74, 0x2F, 0};
static const uint8_t PAGEK[] = {0x2B, 0x2D, '0', '1', '2', '3', '4', '5', '6', '7', '8', '9',
                                0x0D, 0x3C, 0x3E, 0x5E, 0x21, 0x78, 0x79, 0x7A, 0x75, 0};

static int titlelr(SONGST *s, int dir)
{
    int t = s->tsel;
    if (s->nmode) {
        t += dir;
        if (t >= 2 && t <= 13) s->tsel = (uint8_t)t;
        return 0;
    }
    if (t == 1) { if (dir == 1) s->tsel = 2; }
    else if (t == 14) { if (dir != 1) s->tsel = 2; }
    else s->tsel = dir == 1 ? 14 : 1;
    return 0;
}

static int pgkey(SONGST *s, int k)
{
    s->msg = NULL;
    if (k == 0x2B || k == 0x2D) {
        kinc(s, k == 0x2B ? 1 : -1);
        return 1;
    }
    if (k >= '0' && k <= '9') {
        if (!s->emode) return 0;
        eddig(s, k - '0');
        return 1;
    }
    s->edig = 0;
    flushsave(s);
    if (k == 0x0D) {
        if (s->tsel) {
            if (s->tsel >= 2 && s->tsel <= 13) {
                s->nmode ^= 1;
                s->tsel = 2;
            }
        } else if (!s->emode) {
            if (songsel(s)) {
                s->emode = 1;
                s->efld = 0;
            }
        } else {
            s->emode = 0;
            s->addnew = 0xFF;
        }
        return 1;
    }
    if (k == 0x3C || k == 0x3E) {
        int d = k == 0x3E ? 1 : -1;
        if (s->emode) {
            int f = s->efld + d;
            if (f >= 0 && f <= 2) s->efld = (uint8_t)f;
        } else if (s->tsel) titlelr(s, d);
        else if (!songsel(s)) {
            selfirst(s);
            songfixview(s);
        } else {
            rowmove(s, d);
            songfixview(s);
        }
        return 1;
    }
    if (s->nmode) {
        s->nmode = 0;
        s->tsel = 2;
        if (k == 0x7A || k == 0x75) return 1;
    }
    if (k == 0x7A && s->emode) {
        s->emode = 0;
        s->addnew = 0xFF;
        return 1;
    }
    if (k == 0x75 && s->emode) {
        edback(s);
        return 1;
    }
    s->emode = 0;
    s->addnew = 0xFF;
    switch (k) {
    case 0x5E:
        if (s->tsel) break;
        if (songsel(s)) {
            rowstep(s, -1);
            songfixview(s);
        } else if (s->cur == 0x80 + s->song) s->tsel = 1;
        break;
    case 0x21:
        if (s->tsel) {
            s->tsel = 0;
            if (!songsel(s)) {
                selfirst(s);
                songfixview(s);
            }
        } else if (!songsel(s)) {
            selfirst(s);
            songfixview(s);
        } else {
            rowstep(s, 1);
            songfixview(s);
        }
        break;
    case 0x78:
        s->tsel = 0;
        kadd(s);
        break;
    case 0x79:
        if (!s->tsel) {
            krem(s);
            flushsave(s);
        }
        break;
    case 0x7A:
        if (!s->tsel) kopen(s);
        break;
    case 0x75:
        s->tsel = 0;
        kback(s);
        break;
    default:
        return 0;
    }
    return 1;
}

void songpg(SONGST *s)
{
    int prev = oscurseq();
    if (prev != T_SEQ || !s->prevseq) s->prevseq = (uint8_t)prev;
    s->active = 1;
    s->emode = 0;
    s->tsel = 0;
    s->msg = NULL;
    s->playreq = 0;
    s->stale = 1;
    if (!s->pend) songld(s);
    if (s->song < 1 || s->song > MAXSONG) s->song = 1;
    s->cur = (uint8_t)(0x80 + s->song);
    s->nstk = 0;
    if (idle()) {
        flushsave(s);
        songlens(s);
    }
    songfillnames(s);
    songcalcl(s);
    enterc(s);
    songdrw(s);
    for (;;) {
        if (s->recrej) {
            s->recrej = 0;
            s->msg = "TO RECORD, GO TO MAIN";
            songdrw(s);
        }
        if (s->playreq) {
            doplay(s);
            songdrw(s);
        }
        s->inkey = 1;
        int k = osgetkey();
        s->inkey = 0;
        if (!k) continue;
        if (k == 0x7E) {
            if (!s->playreq) continue;
            doplay(s);
        } else if (k == 0x50) {
            if (s->playreq) doplay(s);
            else {
                flushsave(s);
                songnowview(s);
            }
        } else if (k == 0x4D) {
            if (ostransportsta()) break;
            uint8_t f = ostransportflagsnow();
            if (f & 0x1E) {
                osstoprec();
                s->msg = "TO RECORD, GO TO MAIN";
            } else if (f & 1) continue;
            else break;
        } else if (memchr(EXITK, k, sizeof EXITK - 1)) break;
        else if (!memchr(PAGEK, k, sizeof PAGEK - 1) || !pgkey(s, k)) continue;
        songdrw(s);
    }
    flushsave(s);
    if (s->gmode) {
        s->gmode = 0;
        oslcdtxt();
    }
    if (idle() && s->prevseq != oscurseq()) osselseq(s->prevseq);
    s->active = 0;
}
