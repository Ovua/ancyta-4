#include <string.h>
#include "rkx.h"
#include "shortcuts.h"

#define KEY_DOWN    0x21
#define KEY_UP      0x5E
#define KEY_LEFT    0x3C
#define KEY_SOUND   0x4C
#define KEY_STEP    0x53

#define NOTE_BYTES  0x18
#define FIRSTNOTE   35
#define LASTNOTE    98
#define NNOTES      64
#define PARBASE     0x30A
#define ALLPGMS     6
#define WHOLEPGM    5
#define NPGMS       24

#define TEMPO_MIN   300
#define TEMPO_MAX   3000
#define SYNCBIT     0x10

#define LCDW        40
#define MIXROW      55
#define ROWBYTES    30

static const uint8_t fkeys[4] = {0x78, 0x79, 0x7A, 0x75};

uint8_t rkxgetkey(RKX *r)
{
    rkxfxsync(r, ospar);
    if (oskey)
        return oskey;
    if (!r->kqn)
        return 0;
    oskey = r->kq[r->kqi++];
    r->kqn--;
    return oskey;
}

/* field jumps for the two pages whose cursor layout the OS gets wrong */
int rkxnavfix(RKX *r, uint8_t *key)
{
    int f, to = -1;

    if (!r->navpg)
        return 0;
    f = osfld;

    if (*key == KEY_DOWN) {
        if (f == 0)
            to = 3;
        else if (f == 1)
            to = 2;
        else if (r->navpg == 1 && f >= 5 && f <= 7)
            to = 2;
        else if (r->navpg != 1 && f >= 8 && f <= 9)
            to = 2;
    } else if (*key == KEY_UP) {
        if (f >= 2 && f <= 4)
            to = 1;
        else if (f == 1)
            to = r->navpg == 1 ? 6 : 9;
    }
    if (to < 0)
        return 0;

    osfld = to;
    *key = KEY_LEFT;
    return 1;
}

void rkxsoftkeys(const char *const lab[4], char out[41])
{
    static const int centre[4] = {5, 15, 25, 35};
    int total = -1, gap, end = 0, any = 0;
    int i, n, x, lim;

    memset(out, ' ', LCDW);
    out[LCDW] = 0;

    for (i = 0; i < 4; i++)
        if (lab[i])
            total += strlen(lab[i]) + 1;
    gap = total <= LCDW;

    for (i = 0; i < 4; i++) {
        if (!lab[i])
            continue;
        n = strlen(lab[i]);
        x = centre[i] - n / 2;
        if (x < 0)
            x = 0;
        if (x > LCDW - n)
            x = LCDW - n;

        lim = any ? end + gap : 0;
        if (x < lim)
            x = lim;
        if (x > LCDW - n)
            x = LCDW - n;
        if (x < end)
            x = end;
        if (n > LCDW - x)
            n = LCDW - x;

        memcpy(out + x, lab[i], n);
        end = x + n;
        any = 1;
    }
}

int rkxmainkey(RKX *r, const ANCYTASETS *s, int key)
{
    const uint8_t *p;
    MAINKEYRES m;
    int i, n = 0;

    if (!s->shortcutson)
        return key;
    p = memchr(fkeys, key, 4);
    if (!p)
        return key;

    m = mainsoftkey(s, p - fkeys);
    if (m.action == MK_ORIGINAL || !m.nkeys)
        return key;
    if (m.link >= LINK_TK)
        return m.keys[0];

    // no sounds loaded: SOUND 6 goes straight to the empty page
    if (m.keys[0] == KEY_SOUND && m.nkeys > 1 && m.keys[1] == '6' && !ossndcnt()) {
        r->kq[n++] = '6';
    } else {
        for (i = 1; i < m.nkeys && n < 7; i++)
            r->kq[n++] = m.keys[i];
    }
    r->kqi = 0;
    r->kqn = n;
    return m.keys[0];
}

const char *rkxclntxt(int clean, int which)
{
    static const char *const txt[5] = {
        "Record ready", "----------", "----------", "Now", "------------ "
    };

    return clean ? txt[which] : NULL;
}

int rkxcntrcol(int clean, int onmain, int which)
{
    if (clean && onmain)
        return which ? 29 : 4;
    return which ? 0x15 : 10;
}

static void put(uint8_t *p, uint16_t v, int size)
{
    p[0] = v;
    if (size == 2)
        p[1] = v >> 8;
}

static void allnotes(uint8_t *pgm, int off, uint16_t v, int size)
{
    int n;

    for (n = 0; n < NNOTES; n++)
        put(pgm + off + (FIRSTNOTE + n) * NOTE_BYTES, v, size);
}

void rkxgrpwr(int g, int program, int off, uint16_t v, int size)
{
    uint8_t *p;
    int i, pad, note;

    if (g == ALLPGMS) {
        for (i = 0; i < NPGMS; i++) {
            p = ospgmnotes(i);
            if (!p)
                break;
            allnotes(p, off, v, size);
        }
        return;
    }

    p = ospgmnotes(program);
    if (g == WHOLEPGM) {
        allnotes(p, off, v, size);
        return;
    }
    for (pad = (g - 1) * 16; pad < g * 16; pad++) {
        note = ospadnote(pad);
        if (note >= FIRSTNOTE && note <= LASTNOTE)
            put(p + off + note * NOTE_BYTES, v, size);
    }
}

void rkxfltrst(int aplto, int program, int note)
{
    static const uint8_t field[6] = {0x0E, 0x16, 0x0F, 0x10, 0x11, 0x12};
    static const uint8_t defval[6] = {100, 0, 0, 0, 0, 0};
    int g = aplto - LASTNOTE, i, off;

    for (i = 0; i < 6; i++) {
        off = field[i] - PARBASE;
        if (g > 0)
            rkxgrpwr(g, program, off, defval[i], 1);
        else
            ospgmnotes(program)[note * NOTE_BYTES + off] = defval[i];
    }
}

int rkxtmpo(void)
{
    uint16_t f, b = ostmporaw(&f);
    uint32_t p = (uint32_t)b * f;
    uint32_t t = (((p >> 12) & 0xFFFF) + ((p >> 11) & 1)) & 0xFFFF;

    if (t > TEMPO_MAX)
        return TEMPO_MAX;
    if (t < TEMPO_MIN)
        return TEMPO_MIN;
    return t;
}

static int delaynote(const uint8_t par[6], int i)
{
    switch (i) {
    case 0:  return par[3] & 15;
    case 1:  return par[3] >> 4;
    default: return par[5] & 15;
    }
}

void rkxfxsync(RKX *r, const uint8_t par[6])
{
    uint16_t t, ms;
    uint32_t id;
    FXDATA *fx;
    int i, nv, changed = 0;

    if (!(par[5] & SYNCBIT))
        return;
    t = rkxtmpo();
    fx = osfxdata(&id);
    if (t == r->lasttmpo && id == r->lastfx)
        return;
    r->lasttmpo = t;
    r->lastfx = id;

    for (i = 0; i < 3; i++) {
        nv = delaynote(par, i);
        if (!nv)
            continue;
        ms = dlyms(nv, t);
        if (fx->time[i] != ms) {
            fx->time[i] = ms;
            changed = 1;
        }
    }
    if (changed && fx->on)
        osfxsend(fx);
}

void rkxfxsv(uint8_t par[6], const int dl[3], int sync, RKX *r)
{
    par[3] = dl[1] << 4 | dl[0];
    par[5] = (par[5] & 0xE0) | dl[2] | (sync ? SYNCBIT : 0);
    r->lasttmpo = 0;
}

void rkxpre(int p, int dl[3], int *sync)
{
    uint32_t id;
    FXDATA *fx = osfxdata(&id);
    DLYCFG d[3];
    int i;

    dlypre(p, d);
    *sync = 0;
    for (i = 0; i < 3; i++) {
        fx->vol[i] = d[i].vol;
        fx->pan[i] = d[i].pan;
        fx->time[i] = d[i].tmms;
        fx->fdbk[i] = d[i].fdbk;
        dl[i] = d[i].note;
        if (d[i].note)
            *sync = 1;
    }
    fx->on = p != 0;
    osfxsend(fx);
}

int rkxokkey(int k)
{
    static const uint8_t ok[] = {
        0x01, 0x20, 0x2F, 0x41, 0x42, 0x45, 0x46, 0x47, 0x4A, 0x4B, 0x4C,
        0x4D, 0x4F, 0x52, 0x53, 0x55, 0x62, 0x69, 0x6C, 0x73, 0x74
    };

    if (k >> 8)
        return 0;
    return memchr(ok, k & 0xFF, sizeof ok) != NULL;
}

int rkxstepkey(RKX *r, int k)
{
    if (!r->reloc)
        return k;
    r->reloc = 0;
    return KEY_STEP;
}

void rkxmixbar(uint8_t *fb, const uint8_t bar[270])
{
    memcpy(fb + MIXROW * ROWBYTES, bar, 270);
}
