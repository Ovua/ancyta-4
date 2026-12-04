#include "song.h"
#include <string.h>

static const char S_DDATA[] = "SONG DATA       ";
static const char S_DPLAY[] = "SONG            ";
static const char S_UNUSED[] = "(unused)        ";

static int songc(const song_t *s) { return 0x80 + s->song; }

uint16_t song_seqcl(const song_t *s, int seq) { return s->clen[seq & 0xFF]; }

uint16_t song_itlen(const song_t *s, const song_block_t *b)
{
    uint32_t v = (uint32_t)song_seqcl(s, b->seq) * b->reps;
    return v > 0xFFFF ? 0xFFFF : (uint16_t)v;
}

uint16_t song_itend(const song_t *s, const song_block_t *b)
{
    uint16_t l = song_itlen(s, b);
    if (!l) return 0;
    uint32_t e = (uint32_t)l + b->bar;
    return e > 0xFFFF ? 0xFFFF : (uint16_t)(e - 1);
}

uint16_t song_contlen(const song_t *s, int c)
{
    if (!(c & 0x80)) return song_seqcl(s, c);
    uint16_t m = 0;
    for (int i = 0; i < MAXI; i++)
        if (s->items[i].container == c) {
            uint16_t e = song_itend(s, &s->items[i]);
            if (e > m) m = e;
        }
    return m;
}

void song_calcl(song_t *s)
{
    memcpy(s->clen, s->seqlen, 98 * 2);
    memset(s->hasc, 0, 98);
    for (int i = 0; i < MAXI; i++) {
        uint8_t c = s->items[i].container;
        if (c && !(c & 0x80)) s->hasc[c] = 1;
    }
    s->deepf = 0;
    int settled = 0;
    for (int pass = 0; pass < MAXDEP + 2 && !settled; pass++) {
        int changed = 0;
        for (int i = 0; i < MAXI; i++) {
            song_block_t *b = &s->items[i];
            if (!b->container || (b->container & 0x80)) continue;
            uint16_t e = song_itend(s, b);
            if (!e) continue;
            if (e > 9999) e = 9999;
            if (e > s->clen[b->container]) {
                s->clen[b->container] = e;
                changed = 1;
            }
        }
        settled = !changed;
    }
    if (!settled) s->deepf = 1;
    s->sempty = song_contlen(s, songc(s)) == 0;
}

static int contains_r(const song_t *s, int x, int c, int *lv)
{
    if (x == c || *lv == 0) return 1;
    (*lv)--;
    for (int i = 0; i < MAXI; i++)
        if (s->items[i].container == x && contains_r(s, s->items[i].seq, c, lv)) {
            (*lv)++;
            return 1;
        }
    (*lv)++;
    return 0;
}

int song_contains(const song_t *s, int x, int c)
{
    int lv = MAXDEP + 2;
    return contains_r(s, x, c, &lv);
}

static int addflat(song_t *s, int seq, int reps, uint16_t bar)
{
    if (s->nflat >= MAXF) {
        s->experr = 1;
        return -1;
    }
    s->flat[s->nflat++] = (flat_t){(uint8_t)seq, (uint8_t)reps, bar};
    return 0;
}

int song_expand(song_t *s, int c, uint16_t origin, int depth)
{
    for (int i = 0; i < MAXI; i++) {
        song_block_t *b = &s->items[i];
        if (!b->container || b->container != c) continue;
        uint16_t abs = (uint16_t)(b->bar + origin - 1);
        int q = b->seq;
        if (!s->hasc[q]) {
            if (!s->seqlen[q]) continue;
            if (addflat(s, q, b->reps, abs)) return -1;
            continue;
        }
        if (!depth) {
            s->experr = 2;
            return -1;
        }
        uint16_t len = song_seqcl(s, q);
        if (!len) continue;
        for (int r = b->reps; r; r--, abs = (uint16_t)(abs + len)) {
            if (song_expand(s, q, abs, depth - 1)) return -1;
            if (s->seqlen[q] && addflat(s, q, 1, abs)) return -1;
        }
    }
    return 0;
}

static void len1(song_t *s, int q)
{
    uint16_t n = (uint16_t)os_load_seq(q);
    s->seqlen[q] = n;
    s->seqts[q] = 0;
    if (!n) return;
    uint8_t ev[4096];
    unsigned k = (unsigned)os_ts_events(ev, sizeof ev);
    song_tsscan(s, ev, k, n);
    for (unsigned b = 2; b <= n; b++)
        if (s->tmpts[b] != s->tmpts[1]) return;
    s->seqts[q] = s->tmpts[1];
}

void song_lens(song_t *s)
{
    for (int q = 1; q <= MAXS; q++) {
        s->seqlen[q] = 0;
        for (int i = 0; i < MAXI; i++) {
            song_block_t *b = &s->items[i];
            if (b->container && (b->container == q || b->seq == q)) {
                len1(s, q);
                break;
            }
        }
    }
}

int song_len(song_t *s, uint16_t *len)
{
    song_calcl(s);
    *len = song_contlen(s, songc(s));
    return s->deepf || *len > MAXBAR ? -1 : 0;
}

void song_buildrows(song_t *s)
{
    unsigned n = 0;
    for (int q = 1; q <= MAXS; q++)
        for (int i = 0; i < MAXI; i++)
            if (s->items[i].container && s->items[i].container == s->cur && s->items[i].seq == q) {
                s->rows[n++] = (uint8_t)q;
                break;
            }
    s->nrows = (uint8_t)n;
}

int song_rowof(const song_t *s, int seq)
{
    for (int i = 0; i < s->nrows; i++)
        if (s->rows[i] == seq) return i;
    return 0xFF;
}

song_block_t *song_selected(song_t *s)
{
    if (s->sel == 0xFF) return NULL;
    song_block_t *b = &s->items[s->sel];
    return b->container && b->container == s->cur ? b : NULL;
}

void song_tsscan(song_t *s, const uint8_t *ev, unsigned n, unsigned bars)
{
    memset(s->tmpts, 0, (bars + 1) * 2);
    unsigned i = 0;
    if (i < n && ev[i] == 0xFF) i++;
    for (unsigned guard = 65535; --guard && i < n;) {
        uint8_t c = ev[i];
        if (c == 0xFF || c < 0x80) break;
        i++;
        if ((c & 0xF8) == 0xA8) {
            if (i + 4 > n) break;
            unsigned bar = ev[i] | ev[i + 1] << 7;
            uint8_t num = ev[i + 2], den = ev[i + 3];
            i += 4;
            if (bar && bar <= bars && num && den) s->tmpts[bar] = (uint16_t)(num | den << 8);
            continue;
        }
        while (i < n && ev[i] < 0x80) i++;
    }
    uint16_t prev = 0x0404;
    for (unsigned b = 1; b <= bars; b++) {
        if (!s->tmpts[b]) s->tmpts[b] = prev;
        prev = s->tmpts[b];
    }
}

static unsigned gettsof(song_t *s, int q)
{
    unsigned n = s->seqlen[q];
    if (s->seqts[q]) {
        for (unsigned b = 1; b <= n; b++) s->tmpts[b] = s->seqts[q];
        return n;
    }
    os_load_seq(q);
    uint8_t ev[4096];
    unsigned k = (unsigned)os_ts_events(ev, sizeof ev);
    song_tsscan(s, ev, k, n);
    return n;
}

static int ownseqof(const song_t *s, unsigned bar)
{
    return s->own[bar] == 0xFF ? 0 : s->flat[s->own[bar]].seq;
}

static int aligned(const song_t *s, unsigned e, unsigned slen, uint16_t L)
{
    unsigned bar = s->flat[e].bar, total = s->flat[e].reps * slen, sb = 1;
    for (; total && bar <= L; total--, bar++) {
        if (s->tmpts[sb] != s->tsa[bar]) return 0;
        if (++sb > slen) sb = 1;
    }
    return 1;
}

void song_mkts(song_t *s, uint16_t L)
{
    if (L > MAXBAR) L = MAXBAR;
    memset(s->own, 0xFF, sizeof s->own);
    memset(s->tsa, 0, sizeof s->tsa);
    for (unsigned e = 0; e < s->nflat; e++) {
        uint32_t d = (uint32_t)s->seqlen[s->flat[e].seq] * s->flat[e].reps;
        unsigned cnt = d > 0xFFFF ? 0xFFFF : (unsigned)d;
        for (unsigned bar = s->flat[e].bar; cnt && bar <= L; bar++, cnt--)
            if (s->own[bar] == 0xFF || s->flat[s->own[bar]].bar > s->flat[e].bar) s->own[bar] = (uint8_t)e;
    }
    for (int q = 1; q <= MAXS; q++) {
        unsigned bar = 1;
        while (bar <= L && ownseqof(s, bar) != q) bar++;
        if (bar > L) continue;
        unsigned slen = gettsof(s, q);
        for (bar = 1; bar <= L; bar++)
            if (ownseqof(s, bar) == q) s->tsa[bar] = s->tmpts[(bar - s->flat[s->own[bar]].bar) % slen + 1];
    }
    uint16_t v = 0x0404;
    for (unsigned b = 1; b <= L; b++)
        if (s->tsa[b]) { v = s->tsa[b]; break; }
    for (unsigned b = 1; b <= L; b++) {
        if (!s->tsa[b]) s->tsa[b] = v;
        v = s->tsa[b];
    }
    memset(s->fal, 0, sizeof s->fal);
    for (int q = 1; q <= MAXS; q++) {
        unsigned e = 0;
        while (e < s->nflat && s->flat[e].seq != q) e++;
        if (e == s->nflat) continue;
        unsigned slen = gettsof(s, q);
        for (; e < s->nflat; e++)
            if (s->flat[e].seq == q) s->fal[e] = (uint8_t)aligned(s, e, slen, L);
    }
}

static int own_seq(int q, const char *expect)
{
    char n[17];
    os_seq_name(q, -1, n);
    return !memcmp(n, expect, 16) || !memcmp(n, S_UNUSED, 16);
}

int song_render(song_t *s)
{
    uint16_t L;
    s->stale = 0;
    if (!own_seq(T_SEQ, S_DPLAY)) { s->msg = "SEQ 98 IN USE: PLEASE CLEAR IT"; goto fail; }
    song_lens(s);
    if (song_len(s, &L)) { s->msg = s->deepf ? "MAX 8 LEVELS" : "SONG TOO LONG (MAX 999 BARS)"; goto fail; }
    s->nflat = 0;
    s->experr = 0;
    if (song_expand(s, songc(s), 1, MAXDEP)) {
        s->msg = s->experr == 2 ? "MAX 8 LEVELS" : "TOO MANY EXPANDED BLOCKS (MAX 250)";
        goto fail;
    }
    song_mkts(s, L);
    os_unload_player();
    os_delete_seq(T_SEQ);
    if (!s->nflat) {
        os_select_seq(s->prevseq);
        return 0;
    }
    unsigned lo = 0;
    for (unsigned e = 1; e < s->nflat; e++)
        if (s->flat[e].bar < s->flat[lo].bar) lo = e;
    if (os_copy_seq(s->flat[lo].seq, T_SEQ)) goto rerr;
    int b1 = os_load_seq(T_SEQ);
    if (!b1) goto rerr;
    for (int end = L; end;) {
        uint16_t ts = s->tsa[end];
        int st = end;
        while (st > 1 && s->tsa[st - 1] == ts) st--;
        int r = os_insert_bars(end - st + 1, ts & 0xFF, ts >> 8);
        os_reload_player();
        if (r < 0) goto rerr;
        end = st - 1;
    }
    os_delete_bars(L + 1, L + b1 + 1);
    if (os_load_seq(T_SEQ) != L) goto rerr;
    for (unsigned e = 0; e < s->nflat; e++) {
        flat_t *f = &s->flat[e];
        if (s->fal[e]) {
            if (os_copy_events(f->seq, s->seqlen[f->seq] + 1, f->reps, f->bar, T_SEQ)) goto rerr;
        } else {
            uint16_t bar = f->bar;
            for (int r = f->reps; r; r--, bar = (uint16_t)(bar + s->seqlen[f->seq]))
                if (os_copy_events(f->seq, s->seqlen[f->seq] + 1, 1, bar, T_SEQ)) goto rerr;
        }
    }
    os_select_seq(T_SEQ);
    os_set_seq_name(T_SEQ, -1, S_DPLAY);
    song_set_loop(s);
    return 0;
rerr:
    s->msg = "BUILD ERROR (MEMORY FULL?)";
fail:
    s->stale = 1;
    os_select_seq(s->prevseq);
    return -1;
}

unsigned song_mkblob(song_t *s)
{
    uint8_t *p = s->blob;
    p[0] = 'R';
    p[1] = 'S';
    p[2] = 2;
    memcpy(p + 4, s->snames, sizeof s->snames);
    memcpy(p + 4 + sizeof s->snames, s->sloop, sizeof s->sloop);
    unsigned k = 4 + sizeof s->snames + sizeof s->sloop, n = 0;
    for (int i = 0; i < MAXI; i++) {
        song_block_t *b = &s->items[i];
        if (!b->container) continue;
        p[k++] = b->container;
        p[k++] = b->seq;
        p[k++] = (uint8_t)b->bar;
        p[k++] = (uint8_t)(b->bar >> 8);
        p[k++] = b->reps;
        n++;
    }
    p[3] = (uint8_t)n;
    uint16_t sum = 0;
    for (unsigned i = 0; i < k; i++) sum = (uint16_t)(sum + p[i]);
    p[k++] = (uint8_t)sum;
    p[k++] = (uint8_t)(sum >> 8);
    return k;
}

void song_enc(song_t *s, unsigned n)
{
    char *d = s->cbuf;
    for (unsigned i = 0; i < n; i += 3, d += 4) {
        uint8_t a = s->blob[i], b = s->blob[i + 1], c = s->blob[i + 2];
        d[0] = (char)('0' + (a >> 2));
        d[1] = (char)('0' + ((a & 3) << 4 | b >> 4));
        d[2] = (char)('0' + ((b & 0x0F) << 2 | c >> 6));
        d[3] = (char)('0' + (c & 0x3F));
    }
    while (d < s->cbuf + NTRK * 16) *d++ = '0';
}

void song_dec(song_t *s)
{
    const char *c = s->cbuf;
    for (unsigned i = 0; i < BLOBMAX; i += 3, c += 4) {
        uint32_t acc = 0;
        for (int k = 0; k < 4; k++) {
            unsigned v = (uint8_t)(c[k] - '0');
            acc = (acc << 6 | (v > 63 ? 0 : v)) & 0xFFFFFF;
        }
        s->blob[i] = (uint8_t)(acc >> 16);
        s->blob[i + 1] = (uint8_t)(acc >> 8);
        s->blob[i + 2] = (uint8_t)acc;
    }
}

static unsigned tracks_for(unsigned n)
{
    return ((n + 2) / 3 * 4 + 15) / 16;
}

static int mk99(song_t *s)
{
    if (!own_seq(D_SEQ, S_DDATA)) return -1;
    char n[17];
    os_seq_name(D_SEQ, -1, n);
    if (!memcmp(n, S_UNUSED, 16)) {
        os_create_seq(D_SEQ);
        os_set_seq_name(D_SEQ, -1, S_DDATA);
        s->savok = 0;
    }
    return 0;
}

void song_save(song_t *s)
{
    if (!os_transport_idle()) {
        s->pend = 1;
        return;
    }
    s->pend = 0;
    int cur = os_current_seq(), wrote = 0;
    if (mk99(s)) s->msg = "SEQ 99 IN USE: SONG NOT SAVED";
    else {
        unsigned n = song_mkblob(s);
        song_enc(s, n);
        unsigned nt = tracks_for(n);
        for (unsigned t = 0; t < nt; t++) {
            char *c = s->cbuf + t * 16;
            if (s->savok && !memcmp(c, s->saved + t * 16, 16)) continue;
            wrote = 1;
            char name[17];
            memcpy(name, c, 16);
            name[16] = 0;
            os_set_seq_name(D_SEQ, (int)t + 1, name);
            memcpy(s->saved + t * 16, c, 16);
        }
        if (wrote) s->savok = 1;
    }
    if (wrote || cur != os_current_seq()) os_select_seq(cur);
}

void song_clear(song_t *s)
{
    memset(s->items, 0, sizeof s->items);
    memset(s->snames, ' ', sizeof s->snames);
    memset(s->sloop, 0, sizeof s->sloop);
}

void song_load(song_t *s)
{
    char n[17];
    s->loaded = 1;
    song_clear(s);
    s->savok = 0;
    os_seq_name(D_SEQ, -1, n);
    if (memcmp(n, S_DDATA, 16)) return;
    unsigned nt = NTRK, blen = 0;
    for (unsigned t = 0; t < nt; t++) {
        os_seq_name(D_SEQ, (int)t + 1, n);
        memcpy(s->cbuf + t * 16, n, 16);
        memcpy(s->saved + t * 16, n, 16);
        if (t == 0) {
            song_dec(s);
            if (s->blob[0] != 'R' || s->blob[1] != 'S' || s->blob[2] != 2 || s->blob[3] > MAXI) return;
            blen = s->blob[3] * 5u + 4 + sizeof s->snames + sizeof s->sloop + 2;
            nt = tracks_for(blen);
        }
    }
    song_dec(s);
    unsigned k = blen - 2;
    uint16_t sum = 0;
    for (unsigned i = 0; i < k; i++) sum = (uint16_t)(sum + s->blob[i]);
    if (sum != (uint16_t)(s->blob[k] | s->blob[k + 1] << 8)) return;
    memcpy(s->snames, s->blob + 4, sizeof s->snames);
    memcpy(s->sloop, s->blob + 4 + sizeof s->snames, sizeof s->sloop);
    const uint8_t *p = s->blob + 4 + sizeof s->snames + sizeof s->sloop;
    for (unsigned i = 0; i < s->blob[3]; i++, p += 5)
        s->items[i] = (song_block_t){p[0], p[1], (uint16_t)(p[2] | p[3] << 8), p[4]};
    s->savok = 1;
    song_sanity(s);
}

void song_sanity(song_t *s)
{
    for (int i = 0; i < MAXI; i++) {
        song_block_t *b = &s->items[i];
        uint8_t c = b->container;
        if (!c) continue;
        int bad;
        if (c & 0x80) bad = !(c & 0x7F) || (c & 0x7F) > MAXSONG;
        else bad = c > MAXS || c == b->seq;
        bad |= !b->seq || b->seq > MAXS || !b->bar || b->bar > MAXBAR || !b->reps || b->reps > 99;
        if (bad) b->container = 0;
    }
    char *n = &s->snames[0][0];
    for (unsigned i = 0; i < sizeof s->snames; i++)
        if (n[i] < ' ' || n[i] > '_') n[i] = ' ';
    for (int i = 0; i < MAXSONG; i++) s->sloop[i] &= 1;
}
