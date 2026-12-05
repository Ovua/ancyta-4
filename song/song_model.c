#include <string.h>
#include "song.h"

#define TS_44       0x0404
#define LEN_CAP     9999
#define EVBUF       4096
#define BLOB_VER    2
#define BLOB_HDR    4
#define ITEM_BYTES  5

static const char nm_data[]   = "SONG DATA       ";
static const char nm_play[]   = "SONG            ";
static const char nm_unused[] = "(unused)        ";

static int songcont(const SONGST *s)
{
    return SONGFLAG + s->song;
}

static int isseq(uint8_t c)
{
    return c && !(c & SONGFLAG);
}

uint16_t songseqcl(const SONGST *s, int seq)
{
    return s->clen[seq & 0xFF];
}

uint16_t songitlen(const SONGST *s, const SONGBLK *b)
{
    uint32_t v = (uint32_t)songseqcl(s, b->seq) * b->reps;

    return v > 0xFFFF ? 0xFFFF : v;
}

uint16_t songitend(const SONGST *s, const SONGBLK *b)
{
    uint16_t l = songitlen(s, b);
    uint32_t e;

    if (l == 0)
        return 0;
    e = (uint32_t)l + b->bar;
    return e > 0xFFFF ? 0xFFFF : e - 1;
}

uint16_t songcontlen(const SONGST *s, int c)
{
    uint16_t m = 0, e;
    int i;

    if (!(c & SONGFLAG))
        return songseqcl(s, c);

    for (i = 0; i < MAXI; i++) {
        if (s->items[i].container != c)
            continue;
        e = songitend(s, &s->items[i]);
        if (e > m)
            m = e;
    }
    return m;
}

void songcalcl(SONGST *s)
{
    SONGBLK *b;
    uint16_t e;
    int i, pass, changed = 1;

    memcpy(s->clen, s->seqlen, 98 * 2);
    memset(s->hasc, 0, 98);
    for (i = 0; i < MAXI; i++)
        if (isseq(s->items[i].container))
            s->hasc[s->items[i].container] = 1;

    /* a sequence used as a container grows to fit what is inside it */
    for (pass = 0; pass < MAXDEP + 2 && changed; pass++) {
        changed = 0;
        for (i = 0; i < MAXI; i++) {
            b = &s->items[i];
            if (!isseq(b->container))
                continue;
            e = songitend(s, b);
            if (e > LEN_CAP)
                e = LEN_CAP;
            if (e > s->clen[b->container]) {
                s->clen[b->container] = e;
                changed = 1;
            }
        }
    }

    s->deepf = changed;
    s->sempty = songcontlen(s, songcont(s)) == 0;
}

static int contains(const SONGST *s, int x, int c, int left)
{
    int i;

    if (x == c || left == 0)
        return 1;
    for (i = 0; i < MAXI; i++)
        if (s->items[i].container == x && contains(s, s->items[i].seq, c, left - 1))
            return 1;
    return 0;
}

int songcontains(const SONGST *s, int x, int c)
{
    return contains(s, x, c, MAXDEP + 2);
}

static int addflat(SONGST *s, int seq, int reps, uint16_t bar)
{
    FLAT *f;

    if (s->nflat >= MAXF) {
        s->experr = 1;
        return -1;
    }
    f = &s->flat[s->nflat++];
    f->seq = seq;
    f->reps = reps;
    f->bar = bar;
    return 0;
}

int songexpand(SONGST *s, int c, uint16_t origin, int depth)
{
    SONGBLK *b;
    uint16_t at, len;
    int i, q, r;

    for (i = 0; i < MAXI; i++) {
        b = &s->items[i];
        if (!b->container || b->container != c)
            continue;

        at = b->bar + origin - 1;
        q = b->seq;

        if (!s->hasc[q]) {
            if (s->seqlen[q] && addflat(s, q, b->reps, at))
                return -1;
            continue;
        }

        if (depth == 0) {
            s->experr = 2;
            return -1;
        }
        len = songseqcl(s, q);
        if (len == 0)
            continue;

        for (r = 0; r < b->reps; r++, at += len) {
            if (songexpand(s, q, at, depth - 1))
                return -1;
            if (s->seqlen[q] && addflat(s, q, 1, at))
                return -1;
        }
    }
    return 0;
}

static void lenone(SONGST *s, int q)
{
    uint8_t ev[EVBUF];
    uint16_t n = osldseq(q);
    unsigned k, b;

    s->seqlen[q] = n;
    s->seqts[q] = 0;
    if (n == 0)
        return;

    k = ostsevents(ev, sizeof ev);
    songtsscan(s, ev, k, n);
    for (b = 2; b <= n; b++)
        if (s->tmpts[b] != s->tmpts[1])
            return;
    s->seqts[q] = s->tmpts[1];
}

void songlens(SONGST *s)
{
    SONGBLK *b;
    int q, i;

    for (q = 1; q <= MAXS; q++) {
        s->seqlen[q] = 0;
        for (i = 0; i < MAXI; i++) {
            b = &s->items[i];
            if (b->container && (b->container == q || b->seq == q)) {
                lenone(s, q);
                break;
            }
        }
    }
}

int songlen(SONGST *s, uint16_t *len)
{
    songcalcl(s);
    *len = songcontlen(s, songcont(s));
    return (s->deepf || *len > MAXBAR) ? -1 : 0;
}

void songbuildrows(SONGST *s)
{
    unsigned n = 0;
    int q, i;

    for (q = 1; q <= MAXS; q++) {
        for (i = 0; i < MAXI; i++) {
            if (s->items[i].container && s->items[i].container == s->cur && s->items[i].seq == q) {
                s->rows[n++] = q;
                break;
            }
        }
    }
    s->nrows = n;
}

int songrowof(const SONGST *s, int seq)
{
    int i;

    for (i = 0; i < s->nrows; i++)
        if (s->rows[i] == seq)
            return i;
    return 0xFF;
}

SONGBLK *songsel(SONGST *s)
{
    SONGBLK *b;

    if (s->sel == 0xFF)
        return 0;
    b = &s->items[s->sel];
    return (b->container && b->container == s->cur) ? b : 0;
}

void songtsscan(SONGST *s, const uint8_t *ev, unsigned n, unsigned bars)
{
    unsigned i = 0, guard, bar, b;
    uint16_t prev = TS_44;
    uint8_t c, num, den;

    memset(s->tmpts, 0, (bars + 1) * 2);
    if (n > 0 && ev[0] == 0xFF)
        i = 1;

    for (guard = 65534; guard && i < n; guard--) {
        c = ev[i];
        if (c == 0xFF || c < 0x80)
            break;
        i++;

        if ((c & 0xF8) == 0xA8) {
            if (i + 4 > n)
                break;
            bar = ev[i] | ev[i + 1] << 7;
            num = ev[i + 2];
            den = ev[i + 3];
            i += 4;
            if (bar && bar <= bars && num && den)
                s->tmpts[bar] = num | den << 8;
            continue;
        }
        while (i < n && ev[i] < 0x80)
            i++;
    }

    for (b = 1; b <= bars; b++) {
        if (!s->tmpts[b])
            s->tmpts[b] = prev;
        prev = s->tmpts[b];
    }
}

static unsigned seqts(SONGST *s, int q)
{
    uint8_t ev[EVBUF];
    unsigned n = s->seqlen[q], b, k;

    if (s->seqts[q]) {
        for (b = 1; b <= n; b++)
            s->tmpts[b] = s->seqts[q];
        return n;
    }
    osldseq(q);
    k = ostsevents(ev, sizeof ev);
    songtsscan(s, ev, k, n);
    return n;
}

static int ownerseq(const SONGST *s, unsigned bar)
{
    return s->own[bar] == 0xFF ? 0 : s->flat[s->own[bar]].seq;
}

static int aligned(const SONGST *s, unsigned e, unsigned slen, uint16_t last)
{
    unsigned bar = s->flat[e].bar, left = s->flat[e].reps * slen, sb = 1;

    for (; left && bar <= last; left--, bar++) {
        if (s->tmpts[sb] != s->tsa[bar])
            return 0;
        if (++sb > slen)
            sb = 1;
    }
    return 1;
}

void songmkts(SONGST *s, uint16_t last)
{
    unsigned e, bar, cnt, slen, b;
    uint32_t d;
    uint16_t v = TS_44;
    int q;

    if (last > MAXBAR)
        last = MAXBAR;
    memset(s->own, 0xFF, sizeof s->own);
    memset(s->tsa, 0, sizeof s->tsa);

    for (e = 0; e < s->nflat; e++) {
        d = (uint32_t)s->seqlen[s->flat[e].seq] * s->flat[e].reps;
        cnt = d > 0xFFFF ? 0xFFFF : d;
        for (bar = s->flat[e].bar; cnt && bar <= last; bar++, cnt--)
            if (s->own[bar] == 0xFF || s->flat[s->own[bar]].bar > s->flat[e].bar)
                s->own[bar] = e;
    }

    for (q = 1; q <= MAXS; q++) {
        for (bar = 1; bar <= last && ownerseq(s, bar) != q; bar++)
            ;
        if (bar > last)
            continue;
        slen = seqts(s, q);
        for (bar = 1; bar <= last; bar++)
            if (ownerseq(s, bar) == q)
                s->tsa[bar] = s->tmpts[(bar - s->flat[s->own[bar]].bar) % slen + 1];
    }

    for (b = 1; b <= last; b++) {
        if (s->tsa[b]) {
            v = s->tsa[b];
            break;
        }
    }
    for (b = 1; b <= last; b++) {
        if (!s->tsa[b])
            s->tsa[b] = v;
        v = s->tsa[b];
    }

    memset(s->fal, 0, sizeof s->fal);
    for (q = 1; q <= MAXS; q++) {
        for (e = 0; e < s->nflat && s->flat[e].seq != q; e++)
            ;
        if (e == s->nflat)
            continue;
        slen = seqts(s, q);
        for (; e < s->nflat; e++)
            if (s->flat[e].seq == q)
                s->fal[e] = aligned(s, e, slen, last);
    }
}

static int ours(int q, const char *expect)
{
    char n[17];

    osseqnm(q, -1, n);
    return !memcmp(n, expect, 16) || !memcmp(n, nm_unused, 16);
}

static int buildbars(SONGST *s, uint16_t last)
{
    uint16_t ts;
    int end, st, r;

    for (end = last; end > 0; end = st - 1) {
        ts = s->tsa[end];
        st = end;
        while (st > 1 && s->tsa[st - 1] == ts)
            st--;
        r = osinsertbars(end - st + 1, ts & 0xFF, ts >> 8);
        osreloadplayer();
        if (r < 0)
            return -1;
    }
    return 0;
}

static int copyall(SONGST *s)
{
    FLAT *f;
    uint16_t bar;
    unsigned e;
    int r;

    for (e = 0; e < s->nflat; e++) {
        f = &s->flat[e];
        if (s->fal[e]) {
            if (oscopyevents(f->seq, s->seqlen[f->seq] + 1, f->reps, f->bar, T_SEQ))
                return -1;
            continue;
        }
        bar = f->bar;
        for (r = 0; r < f->reps; r++, bar += s->seqlen[f->seq])
            if (oscopyevents(f->seq, s->seqlen[f->seq] + 1, 1, bar, T_SEQ))
                return -1;
    }
    return 0;
}

int songrender(SONGST *s)
{
    uint16_t last;
    unsigned lo, e;
    int b1;

    s->stale = 0;
    if (!ours(T_SEQ, nm_play)) {
        s->msg = "SEQ 98 IN USE: PLEASE CLEAR IT";
        goto fail;
    }

    songlens(s);
    if (songlen(s, &last)) {
        s->msg = s->deepf ? "MAX 8 LEVELS" : "SONG TOO LONG (MAX 999 BARS)";
        goto fail;
    }

    s->nflat = 0;
    s->experr = 0;
    if (songexpand(s, songcont(s), 1, MAXDEP)) {
        s->msg = s->experr == 2 ? "MAX 8 LEVELS" : "TOO MANY EXPANDED BLOCKS (MAX 250)";
        goto fail;
    }
    songmkts(s, last);

    osunloadplayer();
    osdeleteseq(T_SEQ);
    if (s->nflat == 0) {
        osselseq(s->prevseq);
        return 0;
    }

    lo = 0;
    for (e = 1; e < s->nflat; e++)
        if (s->flat[e].bar < s->flat[lo].bar)
            lo = e;
    if (oscopyseq(s->flat[lo].seq, T_SEQ))
        goto buildfail;
    b1 = osldseq(T_SEQ);
    if (!b1 || buildbars(s, last))
        goto buildfail;
    osdeletebars(last + 1, last + b1 + 1);
    if (osldseq(T_SEQ) != last || copyall(s))
        goto buildfail;

    osselseq(T_SEQ);
    ossetseqnm(T_SEQ, -1, nm_play);
    songsetloop(s);
    return 0;

buildfail:
    s->msg = "BUILD ERROR (MEMORY FULL?)";
fail:
    s->stale = 1;
    osselseq(s->prevseq);
    return -1;
}

static uint16_t sum16(const uint8_t *p, unsigned n)
{
    uint16_t sum = 0;
    unsigned i;

    for (i = 0; i < n; i++)
        sum += p[i];
    return sum;
}

unsigned songmkblob(SONGST *s)
{
    uint8_t *p = s->blob;
    unsigned k = BLOB_HDR, n = 0;
    uint16_t sum;
    SONGBLK *b;
    int i;

    p[0] = 'R';
    p[1] = 'S';
    p[2] = BLOB_VER;
    memcpy(p + k, s->snames, sizeof s->snames);
    k += sizeof s->snames;
    memcpy(p + k, s->sloop, sizeof s->sloop);
    k += sizeof s->sloop;

    for (i = 0; i < MAXI; i++) {
        b = &s->items[i];
        if (!b->container)
            continue;
        p[k++] = b->container;
        p[k++] = b->seq;
        p[k++] = b->bar & 0xFF;
        p[k++] = b->bar >> 8;
        p[k++] = b->reps;
        n++;
    }
    p[3] = n;

    sum = sum16(p, k);
    p[k++] = sum & 0xFF;
    p[k++] = sum >> 8;
    return k;
}

void songenc(SONGST *s, unsigned n)
{
    char *d = s->cbuf;
    uint8_t a, b, c;
    unsigned i;

    for (i = 0; i < n; i += 3, d += 4) {
        a = s->blob[i];
        b = s->blob[i + 1];
        c = s->blob[i + 2];
        d[0] = '0' + (a >> 2);
        d[1] = '0' + ((a & 3) << 4 | b >> 4);
        d[2] = '0' + ((b & 0x0F) << 2 | c >> 6);
        d[3] = '0' + (c & 0x3F);
    }
    while (d < s->cbuf + NTRK * 16)
        *d++ = '0';
}

void songdec(SONGST *s)
{
    const char *c = s->cbuf;
    uint32_t acc;
    unsigned i, v;
    int k;

    for (i = 0; i < BLOBMAX; i += 3, c += 4) {
        acc = 0;
        for (k = 0; k < 4; k++) {
            v = (uint8_t)(c[k] - '0');
            acc = (acc << 6 | (v > 63 ? 0 : v)) & 0xFFFFFF;
        }
        s->blob[i] = acc >> 16;
        s->blob[i + 1] = acc >> 8;
        s->blob[i + 2] = acc;
    }
}

static unsigned tracksfor(unsigned n)
{
    return ((n + 2) / 3 * 4 + 15) / 16;
}

static int dataseq(SONGST *s)
{
    char n[17];

    if (!ours(D_SEQ, nm_data))
        return -1;
    osseqnm(D_SEQ, -1, n);
    if (!memcmp(n, nm_unused, 16)) {
        oscreateseq(D_SEQ);
        ossetseqnm(D_SEQ, -1, nm_data);
        s->savok = 0;
    }
    return 0;
}

void songsv(SONGST *s)
{
    char name[17], *c;
    unsigned n, nt, t;
    int cur, wrote = 0;

    if (!ostransportidle()) {
        s->pend = 1;
        return;
    }
    s->pend = 0;
    cur = oscurseq();

    if (dataseq(s)) {
        s->msg = "SEQ 99 IN USE: SONG NOT SAVED";
    } else {
        n = songmkblob(s);
        songenc(s, n);
        nt = tracksfor(n);
        for (t = 0; t < nt; t++) {
            c = s->cbuf + t * 16;
            if (s->savok && !memcmp(c, s->saved + t * 16, 16))
                continue;
            memcpy(name, c, 16);
            name[16] = 0;
            ossetseqnm(D_SEQ, t + 1, name);
            memcpy(s->saved + t * 16, c, 16);
            wrote = 1;
        }
        if (wrote)
            s->savok = 1;
    }

    if (wrote || cur != oscurseq())
        osselseq(cur);
}

void songclear(SONGST *s)
{
    memset(s->items, 0, sizeof s->items);
    memset(s->snames, ' ', sizeof s->snames);
    memset(s->sloop, 0, sizeof s->sloop);
}

void songld(SONGST *s)
{
    const uint8_t *p;
    unsigned nt = NTRK, blen = 0, t, k, i;
    char n[17];
    SONGBLK *b;

    s->loaded = 1;
    songclear(s);
    s->savok = 0;
    osseqnm(D_SEQ, -1, n);
    if (memcmp(n, nm_data, 16))
        return;

    for (t = 0; t < nt; t++) {
        osseqnm(D_SEQ, t + 1, n);
        memcpy(s->cbuf + t * 16, n, 16);
        memcpy(s->saved + t * 16, n, 16);
        if (t > 0)
            continue;

        songdec(s);
        if (s->blob[0] != 'R' || s->blob[1] != 'S' || s->blob[2] != BLOB_VER || s->blob[3] > MAXI)
            return;
        blen = s->blob[3] * ITEM_BYTES + BLOB_HDR + sizeof s->snames + sizeof s->sloop + 2;
        nt = tracksfor(blen);
    }

    songdec(s);
    k = blen - 2;
    if (sum16(s->blob, k) != (uint16_t)(s->blob[k] | s->blob[k + 1] << 8))
        return;

    memcpy(s->snames, s->blob + BLOB_HDR, sizeof s->snames);
    memcpy(s->sloop, s->blob + BLOB_HDR + sizeof s->snames, sizeof s->sloop);
    p = s->blob + BLOB_HDR + sizeof s->snames + sizeof s->sloop;
    for (i = 0; i < s->blob[3]; i++, p += ITEM_BYTES) {
        b = &s->items[i];
        b->container = p[0];
        b->seq = p[1];
        b->bar = p[2] | p[3] << 8;
        b->reps = p[4];
    }
    s->savok = 1;
    songsanity(s);
}

void songsanity(SONGST *s)
{
    char *n = &s->snames[0][0];
    SONGBLK *b;
    uint8_t c;
    unsigned i;
    int bad;

    for (i = 0; i < MAXI; i++) {
        b = &s->items[i];
        c = b->container;
        if (!c)
            continue;
        if (c & SONGFLAG)
            bad = !(c & 0x7F) || (c & 0x7F) > MAXSONG;
        else
            bad = c > MAXS || c == b->seq;
        if (!b->seq || b->seq > MAXS || !b->bar || b->bar > MAXBAR || !b->reps || b->reps > 99)
            bad = 1;
        if (bad)
            b->container = 0;
    }

    for (i = 0; i < sizeof s->snames; i++)
        if (n[i] < ' ' || n[i] > '_')
            n[i] = ' ';
    for (i = 0; i < MAXSONG; i++)
        s->sloop[i] &= 1;
}
