#include <stdio.h>
#include <string.h>
#include "song.h"

#define LCD_W       240
#define LCD_H       64
#define LCD_ROW     30
#define XLEFT       30
#define NVROWS      3
#define ROWTOP      18
#define ROWSTEP     12
#define BOTTOM      54
#define LASTX       (LCD_W - 1)

uint8_t songfb[LCD_H * LCD_ROW];
static char lbl[24];

enum { R_CLR, R_SET, R_XOR };

static uint8_t *pix(int x, int y, uint8_t *mask)
{
    if (x < 0 || x >= LCD_W || y < 0 || y >= LCD_H)
        return 0;
    *mask = 0x80 >> (x & 7);
    return songfb + y * LCD_ROW + x / 8;
}

static void pset(int x, int y)
{
    uint8_t m, *p = pix(x, y, &m);

    if (p)
        *p |= m;
}

static void rect(int x1, int y1, int x2, int y2, int mode)
{
    uint8_t m, *p;
    int x, y;

    if (x2 > LASTX)
        x2 = LASTX;
    for (y = y1; y <= y2 && y < LCD_H; y++) {
        for (x = x1; x <= x2; x++) {
            p = pix(x, y, &m);
            if (!p)
                continue;
            if (mode == R_SET)
                *p |= m;
            else if (mode == R_XOR)
                *p ^= m;
            else
                *p &= ~m;
        }
    }
}

static void frame(int x1, int y1, int x2, int y2)
{
    int y;

    rect(x1, y1, x2, y1, R_SET);
    rect(x1, y2, x2, y2, R_SET);
    for (y = y1; y <= y2; y++) {
        pset(x1, y);
        pset(x2, y);
    }
}

static void vdots(int x, int y1, int y2)
{
    int y;

    for (y = y1; y <= y2; y += 2)
        pset(x, y);
}

static void gchar(int x, int y, char c)
{
    const uint8_t *g;
    uint8_t *p;
    uint16_t w;
    int r;

    if (x > 235 || y > 57)
        return;
    if ((uint8_t)c < 0x20 || (uint8_t)c > 0x7F)
        c = '?';

    g = songfont + (c - 0x20) * 7;
    p = songfb + y * LCD_ROW + x / 8;
    for (r = 0; r < 7; r++, p += LCD_ROW) {
        w = (uint16_t)((g[r] & 0x1F) << 11) >> (x & 7);
        p[0] |= w >> 8;
        if (p < songfb + sizeof songfb - 1)
            p[1] |= w & 0xFF;
    }
}

static int gtext(int x, int y, int xmax, const char *s)
{
    for (; *s && x <= xmax - 5; s++, x += 6)
        gchar(x, y, *s);
    return x;
}

static const char *num(unsigned v, int digits, char *buf)
{
    if (digits == 2)
        sprintf(buf, "%02u", v % 100);
    else
        sprintf(buf, "%03u", v % 1000);
    return buf;
}

void songfill1(SONGST *s, int q)
{
    char n[17];

    osseqnm(q, -1, n);
    if (!memcmp(n, "(unused)        ", 16))
        memset(s->names[q], ' ', 16);
    else
        memcpy(s->names[q], n, 16);
}

void songfillnames(SONGST *s)
{
    int q;

    for (q = 1; q <= MAXS; q++)
        songfill1(s, q);
}

static void seqlabel(const SONGST *s, int q)
{
    int n = 16;

    memcpy(lbl, s->names[q], 16);
    while (n > 0 && lbl[n - 1] == ' ')
        n--;
    lbl[n] = 0;
    if (n == 0)
        sprintf(lbl, "SEQ%02u", q % 100);
}

static void lblcat(const char *t)
{
    size_t n = strlen(lbl);

    while (n < 22 && *t)
        lbl[n++] = *t++;
    lbl[n] = 0;
}

static void title(SONGST *s)
{
    char b[12];
    unsigned t;
    int x;

    gtext(0, 0, LCD_W, "SONG");
    gtext(24, 0, LCD_W, num(s->song, 2, b));

    if (s->cur == SONGFLAG + s->song) {
        memcpy(lbl, s->snames[s->song - 1], NAMEL);
        lbl[NAMEL] = 0;
        gtext(42, 0, LCD_W, lbl);
        gtext(132, 0, LCD_W, s->sloop[s->song - 1] ? "LOOP:ON" : "LOOP:--");
    } else {
        x = 36;
        if (s->nstk > 1)
            x = gtext(x, 0, LCD_W, " > ");
        x = gtext(x, 0, LCD_W, s->nstk > 1 ? ".. > " : " > ");
        x = gtext(x, 0, LCD_W, "SEQ");
        x = gtext(x, 0, LCD_W, num(s->cur, 2, b)) + 6;
        seqlabel(s, s->cur);
        if (!(lbl[0] == 'S' && lbl[1] == 'E' && lbl[2] == 'Q' && lbl[5] == 0))
            gtext(x, 0, 180, lbl);
    }

    t = ostmpotenths;
    sprintf(lbl, "%u.%u BPM", t / 10 % 1000, t % 10);
    gtext(LCD_W - 6 * strlen(lbl) + 1, 0, LCD_W, lbl);
    rect(0, 8, LASTX, 8, R_SET);

    switch (s->tsel) {
    case 0:
        break;
    case 1:
        rect(23, 0, 35, 7, R_XOR);
        break;
    case 14:
        rect(161, 0, 173, 7, R_XOR);
        break;
    default:
        if (!s->nmode)
            rect(41, 0, 41 + NAMEL * 6, 7, R_XOR);
        else
            rect(41 + (s->tsel - 2) * 6, 0, 47 + (s->tsel - 2) * 6, 7, R_XOR);
        break;
    }
}

static void ruler(SONGST *s)
{
    unsigned bar = s->vbar, x;
    uint16_t now;
    char b[12];
    int px;

    gtext(0, 10, XLEFT, "SEQ");
    for (px = XLEFT; px <= LCD_W - 18 && bar <= MAXBAR; px += s->bpb, bar++)
        gtext(px + 1, 10, LCD_W, num(bar, 3, b));

    if (s->cur != SONGFLAG + s->song)
        return;
    now = songnowbar();
    s->lastnow = now;
    if (now < s->vbar)
        return;
    x = (unsigned)(now - s->vbar) * s->bpb + XLEFT;
    if (x <= LCD_W - 20)
        rect(x, 9, x + 19, 17, R_XOR);
}

static void block(SONGST *s, int idx, int top)
{
    SONGBLK *b = &s->items[idx];
    const char *r;
    char nb[12];
    uint32_t w;
    int32_t xs, xe;
    int x1, x2;

    w = songitlen(s, b);
    if (w == 0)
        w = 1;
    w *= s->bpb;
    if (w > 0xFFFF)
        w = 0xFFFF;

    xs = (int32_t)(int16_t)(b->bar - s->vbar) * s->bpb + XLEFT;
    xe = xs + (int32_t)w - 1;
    if (xe < XLEFT || xs > LASTX)
        return;
    x1 = xs < XLEFT ? XLEFT : xs;
    x2 = xe > LASTX ? LASTX : xe;

    rect(x1, top, x2, top + 10, R_CLR);
    frame(x1, top, x2, top + 10);

    seqlabel(s, b->seq);
    if (b->reps > 1) {
        lblcat(" x");
        r = num(b->reps, 2, nb);
        if (*r == '0')
            r++;
        lblcat(r);
    }
    if (s->hasc[b->seq])
        lblcat(" >");
    gtext(x1 + 3, top + 2, x2, lbl);

    if (!s->tsel && idx == s->sel)
        rect(x1, top, x2, top + 10, R_XOR);
}

static void rows(SONGST *s)
{
    char b[12];
    int r, q, top, x, i;

    if (!s->nrows) {
        gtext(XLEFT + 4, ROWTOP + 2, LCD_W, "EMPTY: ADD INSERTS A SEQ");
        return;
    }

    for (r = 0; r < NVROWS && s->vrow + r < s->nrows; r++) {
        q = s->rows[s->vrow + r];
        top = ROWTOP + r * ROWSTEP;
        gtext(0, top + 2, XLEFT, num(q, 2, b));
        for (x = XLEFT; x <= LASTX; x += s->bpb)
            vdots(x, top, top + 10);
        vdots(LASTX, top, top + 10);

        for (i = 0; i < MAXI; i++)
            if (s->items[i].container && s->items[i].container == s->cur && s->items[i].seq == q)
                block(s, i, top);
    }

    if (s->vrow)
        gchar(18, ROWTOP + 2, '^');
    if (s->vrow + NVROWS < s->nrows)
        gchar(18, ROWTOP + (NVROWS - 1) * ROWSTEP + 2, 'v');
}

static void softkey(int x1, int x2, const char *t)
{
    int w = 6 * strlen(t);

    frame(x1, BOTTOM, x2, LCD_H - 1);
    gtext((x2 - x1 - w + 1) / 2 + x1, BOTTOM + 2, x2, t);
}

static void editline(SONGST *s)
{
    static const int fx[3] = { 3 + 6 * 4, 3 + 6 * 9, 3 + 6 * 15 };
    static const int fw[3] = { 12, 18, 12 };
    SONGBLK *bl;
    char b[12];
    int x, y = BOTTOM + 2;

    softkey(120, 178, "OK");
    softkey(180, LASTX, "BACK");
    frame(0, BOTTOM, 118, LCD_H - 1);

    if (s->nmode) {
        gtext(3, y, 118, "NAME: < > WHEEL");
        return;
    }
    bl = songsel(s);
    if (!bl)
        return;

    x = gtext(3, y, 118, "SEQ:");
    x = gtext(x, y, 118, num(bl->seq, 2, b)) + 6;
    x = gtext(x, y, 118, "B:");
    x = gtext(x, y, 118, num(bl->bar, 3, b)) + 6;
    x = gtext(x, y, 118, "R:");
    gtext(x, y, 118, num(bl->reps, 2, b));
    rect(fx[s->efld] - 1, BOTTOM + 1, fx[s->efld] - 1 + fw[s->efld], 62, R_XOR);
}

static void bottom(SONGST *s)
{
    const char *m = s->msg;

    if (!m && !s->emode && !s->nmode && s->tsel >= 2 && s->tsel <= 13)
        m = "ENTER: EDIT NAME";
    if (m) {
        frame(0, BOTTOM, LASTX, LCD_H - 1);
        gtext(3, BOTTOM + 2, 238, m);
        return;
    }
    if (s->emode || s->nmode) {
        editline(s);
        return;
    }
    softkey(0, 58, "ADD");
    softkey(60, 118, "REMOVE");
    softkey(120, 178, "OPEN");
    softkey(180, LASTX, "BACK");
}

void songdrw(SONGST *s)
{
    memset(songfb, 0, sizeof songfb);
    title(s);
    ruler(s);
    rows(s);
    bottom(s);
    oslcdgraphic(!s->gmode);
    s->gmode = 1;
}

static unsigned visbars(const SONGST *s)
{
    return (LCD_W - XLEFT) / s->bpb;
}

void songfixview(SONGST *s)
{
    uint16_t len = songcontlen(s, s->cur);
    unsigned nv;
    SONGBLK *b;
    int top, r;

    s->bpb = len > 4 ? 26 : 52;
    nv = visbars(s);

    b = songsel(s);
    if (len <= nv) {
        s->vbar = 1;
    } else if (b) {
        if (b->bar < s->vbar)
            s->vbar = b->bar;
        else if (b->bar >= s->vbar + nv)
            s->vbar = b->bar - nv + 1;
    }

    top = s->nrows > NVROWS ? s->nrows - NVROWS : 0;
    if (s->vrow > top)
        s->vrow = top;

    if (!b)
        return;
    r = songrowof(s, b->seq);
    if (r == 0xFF)
        return;
    if (r < s->vrow)
        s->vrow = r;
    else if (r >= s->vrow + NVROWS)
        s->vrow = r - NVROWS + 1;
}

int songnowview(SONGST *s)
{
    uint16_t now;

    if (s->cur != SONGFLAG + s->song)
        return 0;
    now = songnowbar();
    if (now >= s->vbar && now < s->vbar + visbars(s))
        return 0;
    s->vbar = now;
    return 1;
}
