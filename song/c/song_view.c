#include "song.h"
#include <stdio.h>
#include <string.h>

#define X0 30
#define NVR 3
#define RY0 18
#define RYS 12
#define BY 54

uint8_t song_fb[64 * 30];
static int gx1, gy1, gx2, gy2;
static char lbl[24];

static int pxa(int x, int y, uint8_t **p, uint8_t *m)
{
    if ((unsigned)x >= 240 || (unsigned)y >= 64) return -1;
    *p = song_fb + y * 30 + (x >> 3);
    *m = (uint8_t)(0x80 >> (x & 7));
    return 0;
}

static void pset(int x, int y)
{
    uint8_t *p, m;
    if (!pxa(x, y, &p, &m)) *p |= m;
}

enum { R_CLR, R_SET, R_XOR };

static void rect(int mode)
{
    int x1 = gx1, x2 = gx2 > 239 ? 239 : gx2;
    if (x1 > x2) return;
    for (int y = gy1; y <= gy2 && y <= 63; y++)
        for (int x = x1; x <= x2; x++) {
            uint8_t *p, m;
            if (pxa(x, y, &p, &m)) continue;
            if (mode == R_SET) *p |= m;
            else if (mode == R_XOR) *p ^= m;
            else *p &= (uint8_t)~m;
        }
}

static void hrow(int y)
{
    int a = gy1, b = gy2;
    gy1 = gy2 = y;
    rect(R_SET);
    gy1 = a;
    gy2 = b;
}

static void frame(void)
{
    hrow(gy1);
    hrow(gy2);
    for (int y = gy1; y <= gy2; y++) {
        pset(gx1, y);
        pset(gx2, y);
    }
}

static void hline(int x1, int x2, int y)
{
    int a = gx1, b = gx2;
    gx1 = x1;
    gx2 = x2;
    hrow(y);
    gx1 = a;
    gx2 = b;
}

static void vdot(int x, int y1, int y2)
{
    for (int y = y1; y <= y2; y += 2) pset(x, y);
}

static void gchar(int x, int y, char c)
{
    if (x > 235 || y > 57) return;
    if ((uint8_t)c < 0x20 || (uint8_t)c > 0x7F) c = '?';
    const uint8_t *g = song_font + (c - 0x20) * 7;
    uint8_t *p = song_fb + y * 30 + (x >> 3);
    for (int r = 0; r < 7; r++, p += 30) {
        uint16_t w = (uint16_t)((g[r] & 0x1F) << 11) >> (x & 7);
        p[0] |= (uint8_t)(w >> 8);
        if (p < song_fb + 30 * 64 - 1) p[1] |= (uint8_t)w;
    }
}

static int gtext(int x, int y, int xmax, const char *s)
{
    for (; *s && x <= xmax - 5; s++, x += 6) gchar(x, y, *s);
    return x;
}

static const char *fmtn(unsigned v, int digits, char *buf)
{
    snprintf(buf, 12, "%0*u", digits, v % (digits == 2 ? 100 : 1000));
    return buf;
}

void song_fill1(song_t *s, int q)
{
    char n[17];
    os_seq_name(q, -1, n);
    if (!memcmp(n, "(unused)        ", 16)) memset(s->names[q], ' ', 16);
    else memcpy(s->names[q], n, 16);
}

void song_fill_names(song_t *s)
{
    for (int q = 1; q <= MAXS; q++) song_fill1(s, q);
}

static void mkname(const song_t *s, int q)
{
    memcpy(lbl, s->names[q], 16);
    int n = 16;
    while (n && lbl[n - 1] == ' ') n--;
    lbl[n] = 0;
    if (!n) snprintf(lbl, sizeof lbl, "SEQ%02u", q % 100);
}

static void lcat(const char *t)
{
    size_t n = strlen(lbl);
    while (n < 22 && *t) lbl[n++] = *t++;
    lbl[n < 22 ? n : 22] = 0;
}

static void dtitle(song_t *s)
{
    char b[12];
    int x = gtext(0, 0, 240, "SONG");
    gtext(24, 0, 240, fmtn(s->song, 2, b));
    (void)x;
    if (s->cur == 0x80 + s->song) {
        memcpy(lbl, s->snames[s->song - 1], NAMEL);
        lbl[NAMEL] = 0;
        gtext(42, 0, 240, lbl);
        gtext(132, 0, 240, s->sloop[s->song - 1] ? "LOOP:ON" : "LOOP:--");
    } else {
        x = 36;
        if (s->nstk > 1) x = gtext(x, 0, 240, " > ");
        x = gtext(x, 0, 240, s->nstk > 1 ? ".. > " : " > ");
        x = gtext(x, 0, 240, "SEQ");
        x = gtext(x, 0, 240, fmtn(s->cur, 2, b)) + 6;
        mkname(s, s->cur);
        if (!(lbl[0] == 'S' && lbl[1] == 'E' && lbl[2] == 'Q' && lbl[5] == 0)) gtext(x, 0, 180, lbl);
    }
    unsigned t = os_tempo_tenths;
    snprintf(lbl, sizeof lbl, "%u.%u BPM", t / 10 % 1000, t % 10);
    int w = (int)strlen(lbl) * 6;
    gtext(240 - w + 1, 0, 240, lbl);
    hline(0, 239, 8);
    if (!s->tsel) return;
    gy1 = 0;
    gy2 = 7;
    if (s->tsel == 1) { gx1 = 23; gx2 = 35; }
    else if (s->tsel == 14) { gx1 = 161; gx2 = 173; }
    else if (!s->nmode) { gx1 = 41; gx2 = 41 + NAMEL * 6; }
    else { gx1 = 41 + (s->tsel - 2) * 6; gx2 = gx1 + 6; }
    rect(R_XOR);
}

static void druler(song_t *s)
{
    char b[12];
    gtext(0, 10, X0, "SEQ");
    unsigned bar = s->vbar;
    for (int x = X0; x <= 240 - 18 && bar <= MAXBAR; x += s->bpb, bar++) gtext(x + 1, 10, 240, fmtn(bar, 3, b));
    if (s->cur != 0x80 + s->song) return;
    uint16_t now = song_nowbar();
    s->lastnow = now;
    if (now < s->vbar) return;
    unsigned x = (unsigned)(now - s->vbar) * s->bpb + X0;
    if (x > 240 - 20) return;
    gx1 = (int)x;
    gx2 = (int)x + 19;
    gy1 = 9;
    gy2 = 17;
    rect(R_XOR);
}

static void dblock(song_t *s, int idx, int top)
{
    song_block_t *b = &s->items[idx];
    char nb[12];
    uint32_t w = (uint32_t)(song_itlen(s, b) ? song_itlen(s, b) : 1) * s->bpb;
    if (w > 0xFFFF) w = 0xFFFF;
    int32_t xs = (int32_t)((int16_t)(b->bar - s->vbar)) * s->bpb + X0;
    int32_t xe = xs + (int32_t)w - 1;
    if (xe < X0) return;
    if (xs > 239) return;
    gx2 = xe > 239 ? 239 : (int)xe;
    gx1 = xs < X0 ? X0 : (int)xs;
    gy1 = top;
    gy2 = top + 10;
    rect(R_CLR);
    frame();
    mkname(s, b->seq);
    if (b->reps > 1) {
        lcat(" x");
        const char *r = fmtn(b->reps, 2, nb);
        if (*r == '0') r++;
        lcat(r);
    }
    if (s->hasc[b->seq]) lcat(" >");
    gtext(gx1 + 3, top + 2, gx2, lbl);
    if (!s->tsel && idx == s->sel) rect(R_XOR);
}

static void drows(song_t *s)
{
    char b[12];
    if (!s->nrows) {
        gtext(X0 + 4, RY0 + 2, 240, "EMPTY: ADD INSERTS A SEQ");
        return;
    }
    for (int r = 0; r < NVR && s->vrow + r < s->nrows; r++) {
        int q = s->rows[s->vrow + r], top = r * RYS + RY0;
        gtext(0, top + 2, X0, fmtn((unsigned)q, 2, b));
        for (int x = X0; x <= 239; x += s->bpb) vdot(x, top, top + 10);
        vdot(239, top, top + 10);
        for (int i = 0; i < MAXI; i++)
            if (s->items[i].container && s->items[i].container == s->cur && s->items[i].seq == q) dblock(s, i, top);
    }
    if (s->vrow) gchar(18, RY0 + 2, '^');
    if (s->vrow + NVR < s->nrows) gchar(18, RY0 + (NVR - 1) * RYS + 2, 'v');
}

static void key(int x1, int x2, const char *t)
{
    gx1 = x1;
    gx2 = x2;
    frame();
    int w = (int)strlen(t) * 6;
    gtext((x2 - x1 - w + 1) / 2 + x1, BY + 2, x2, t);
}

static void dbottom(song_t *s)
{
    char b[12];
    gy1 = BY;
    gy2 = 63;
    const char *m = s->msg;
    if (!m && !s->emode && !s->nmode && s->tsel >= 2 && s->tsel <= 13) m = "ENTER: EDIT NAME";
    if (m) {
        gx1 = 0;
        gx2 = 239;
        frame();
        gtext(3, BY + 2, 238, m);
        return;
    }
    if (s->emode || s->nmode) {
        key(120, 178, "OK");
        key(180, 239, "BACK");
        gx1 = 0;
        gx2 = 118;
        frame();
        if (s->nmode) {
            gtext(3, BY + 2, 118, "NAME: < > WHEEL");
            return;
        }
        song_block_t *bl = song_selected(s);
        if (!bl) return;
        int x = gtext(3, BY + 2, 118, "SEQ:");
        x = gtext(x, BY + 2, 118, fmtn(bl->seq, 2, b)) + 6;
        x = gtext(x, BY + 2, 118, "B:");
        x = gtext(x, BY + 2, 118, fmtn(bl->bar, 3, b)) + 6;
        x = gtext(x, BY + 2, 118, "R:");
        gtext(x, BY + 2, 118, fmtn(bl->reps, 2, b));
        static const int FX[3] = {3 + 6 * 4, 3 + 6 * 9, 3 + 6 * 15}, FW[3] = {12, 18, 12};
        gx1 = FX[s->efld] - 1;
        gx2 = gx1 + FW[s->efld];
        gy1 = BY + 1;
        gy2 = 62;
        rect(R_XOR);
        return;
    }
    key(0, 58, "ADD");
    key(60, 118, "REMOVE");
    key(120, 178, "OPEN");
    key(180, 239, "BACK");
}

void song_draw(song_t *s)
{
    memset(song_fb, 0, sizeof song_fb);
    dtitle(s);
    druler(s);
    drows(s);
    dbottom(s);
    os_lcd_graphic(!s->gmode);
    s->gmode = 1;
}

static unsigned nvis(const song_t *s) { return (240 - X0) / s->bpb; }

void song_fixview(song_t *s)
{
    uint16_t len = song_contlen(s, s->cur);
    s->bpb = len > 4 ? 26 : 52;
    unsigned nv = nvis(s);
    song_block_t *b;
    if (len <= nv) s->vbar = 1;
    else if ((b = song_selected(s)) != NULL) {
        if (b->bar < s->vbar) s->vbar = b->bar;
        else if (b->bar >= s->vbar + nv) s->vbar = (uint16_t)(b->bar - nv + 1);
    }
    int mx = s->nrows > NVR ? s->nrows - NVR : 0;
    if (s->vrow > mx) s->vrow = (uint8_t)mx;
    if ((b = song_selected(s)) == NULL) return;
    int r = song_rowof(s, b->seq);
    if (r == 0xFF) return;
    if (r < s->vrow) s->vrow = (uint8_t)r;
    else if (r >= s->vrow + NVR) s->vrow = (uint8_t)(r - NVR + 1);
}

int song_nowview(song_t *s)
{
    if (s->cur != 0x80 + s->song) return 0;
    uint16_t now = song_nowbar();
    if (now >= s->vbar && now < s->vbar + nvis(s)) return 0;
    s->vbar = now;
    return 1;
}
