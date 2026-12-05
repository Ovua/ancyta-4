#include <stdio.h>
#include <string.h>
#include "resample.h"

#define KEY_BACK    0x75
#define KEY_KEEP    0x79
#define KEY_PROCESS 0x78
#define KEY_PLAY    0x7A
#define KEY_PAD     0x44
#define KEY_ENTER   0x0D
#define KEY_INC     0x1C
#define KEY_DEC     0x1D
#define WHEEL_UP    0xF1
#define WHEEL_DN    0xF2

#define ERR_BUSY    0xFFFB
#define FASTWHEEL   20
#define MAXSTEP     1000
#define FILTSHIFT   2

static const uint16_t prerate[3] = {44100, 39900, 26040};
static const uint16_t prebits[3] = {2, 1, 1};
static const uint16_t bitcount[3] = {8, 12, 16};
static const char *const prename[4] = {"MPC3000", "S950", "SP1200", "CUSTOM"};

/* cursor moves for < > ^ ! from each field */
static const uint8_t nav[4][5] = {
    {0, 4, 1, 0, 3},
    {3, 2, 2, 4, 1},
    {0, 4, 4, 0, 3},
    {3, 1, 2, 4, 1}
};

const int16_t s950coef[3][5] = {
    {7766, 15533, 7766, -12199, -2482},
    {8762, 17525, 8762, -13764, -4902},
    {11265, 22530, 11265, -17694, -10981}
};
const int16_t sp1200coef[4][5] = {
    {4326, 4326, 0, 7732, 0},
    {4242, 3723, 4239, 11215, -7035},
    {9139, 5661, 9142, 4502, -12061},
    {12709, 4116, 12713, 2052, -15207}
};

int rspreidx(const RSPG *p)
{
    int i;

    for (i = 0; i < 3; i++)
        if (p->rate == prerate[i] && p->bits == prebits[i])
            return i;
    return RP_CUSTOM;
}

void rssetpre(RSPG *p, int i)
{
    p->rate = prerate[i];
    p->bits = prebits[i];
}

static void changed(RSPG *p)
{
    if (rspreidx(p) == RP_CUSTOM)
        p->mode = RM_SETTING;
    p->pending = 1;
    p->error = 0;
}

static uint16_t clamprate(int32_t r)
{
    if (r < (int32_t)RS_MIN)
        return RS_MIN;
    if (r > (int32_t)RS_FULL)
        return RS_FULL;
    return r;
}

static void commit(RSPG *p)
{
    if (!p->digits)
        return;
    if (p->field == RF_RATE)
        p->rate = clamprate(p->entry);
    else if (p->entry <= 8)
        p->bits = 0;
    else
        p->bits = p->entry <= 12 ? 1 : 2;
    p->digits = 0;
    changed(p);
}

void rspginit(RSPG *p, int sound)
{
    memset(p, 0, sizeof *p);
    p->cursnd = sound;
    p->field = RF_RATE;
    p->rate = RS_FULL;
    p->bits = 2;
    p->pending = 1;
    p->preview = -1;
    p->processed = -1;
}

static int stop(RSPG *p)
{
    int was = p->preview != -1 && osvoicesbusy();

    if (was)
        osprvstop(p->preview);
    p->preview = -1;
    return was;
}

static int stopall(RSPG *p)
{
    stop(p);
    if (osvoicesbusy()) {
        p->error = ERR_BUSY;
        return -5;
    }
    return ospgrelease();
}

static void play(RSPG *p)
{
    int s;

    if (ostransportbusy() || osvoicesbusy()) {
        p->error = ERR_BUSY;
        return;
    }
    if (p->processed != -1) {
        if (p->aborted)
            return;
        s = p->processed;
    } else {
        if (!ossndcnt())
            return;
        s = p->cursnd;
    }
    p->preview = s;
    osprvst(s);
}

static void restart(RSPG *p)
{
    commit(p);
    stop(p);
    play(p);
}

static int selsnd(RSPG *p, int idx)
{
    if (idx == p->cursnd)
        return 0;
    if (stopall(p))
        return -1;
    p->cursnd = idx;
    osselsnd(idx);
    changed(p);
    return 0;
}

static int adjust(RSPG *p, int d)
{
    int i, n;

    commit(p);
    switch (p->field) {
    case RF_SOUND:
        n = ossndnxt(p->cursnd, d);
        if (n < ossndcnt())
            selsnd(p, n);
        return 1;
    case RF_BITS:
        i = p->bits + d;
        p->bits = i < 0 ? 0 : i > 2 ? 2 : i;
        break;
    case RF_PRESET:
        i = rspreidx(p);
        if (i == RP_CUSTOM)
            i = d >= 0 ? 0 : 2;
        else if (d >= 0)
            i = i < 2 ? i + 1 : 0;
        else
            i = i ? i - 1 : 2;
        rssetpre(p, i);
        break;
    case RF_MODE:
        if (rspreidx(p) == RP_CUSTOM)
            return 1;
        p->mode = d >= 0 ? RM_HIFI : RM_SETTING;
        break;
    default:
        p->rate = clamprate((int32_t)p->rate + d);
        break;
    }
    changed(p);
    return 1;
}

static int wheel(RSPG *p, int d)
{
    uint16_t dt = ostick() - p->lasttick, c = oswheelcnt();

    if (!c)
        c = 1;
    if (p->field == RF_RATE && dt < FASTWHEEL)
        c *= 100;
    if (c > MAXSTEP)
        c = MAXSTEP;
    p->lasttick = ostick();
    return adjust(p, d * c);
}

static int digit(RSPG *p, int k)
{
    uint32_t v = 0;

    if (p->field == RF_SOUND || p->field == RF_MODE)
        return 0;
    if (p->field == RF_PRESET) {
        if (k < '1' || k > '3')
            return 0;
        rssetpre(p, k - '1');
        changed(p);
        return 1;
    }

    if (p->digits) {
        if (p->digits >= 5)
            return 0;
        v = p->entry;
    }
    v = v * 10 + (k - '0');
    if (v > 0xFFFF)
        return 0;
    p->entry = v;
    p->digits++;
    return 1;
}

int rskey(RSPG *p, int k)
{
    int i;

    switch (k) {
    case KEY_BACK:
        return stopall(p) ? 1 : KEY_BACK;
    case KEY_KEEP:
        commit(p);
        stop(p);
        return KEY_KEEP;
    case KEY_PROCESS:
        commit(p);
        p->exitcode = 0;
        p->requested = 1;
        if (!stopall(p)) {
            p->progress = 0;
            p->pending = 1;
            p->error = osproc(p);
        }
        return p->exitcode ? p->exitcode : 1;
    case KEY_PLAY:
        commit(p);
        if (!stop(p))
            play(p);
        return 1;
    case KEY_PAD:
        restart(p);
        return 1;
    case '.':
        if (!p->digits)
            restart(p);
        return 1;
    case KEY_ENTER:
        commit(p);
        return 1;
    case '<':
    case '>':
    case '^':
    case '!':
        commit(p);
        i = k == '<' ? 0 : k == '>' ? 1 : k == '^' ? 2 : 3;
        p->field = nav[i][p->field];
        return 1;
    case '+':
    case KEY_INC:
        return adjust(p, 1);
    case '-':
    case KEY_DEC:
        return adjust(p, -1);
    case WHEEL_UP:
        return wheel(p, 1);
    case WHEEL_DN:
        return wheel(p, -1);
    }

    if (k >= 0x80 && k <= 0xBF) {
        i = ospadsnd(k & 0x3F);
        if (i < 0 || selsnd(p, i))
            return 0;
        restart(p);
        return 1;
    }
    if (k >= '0' && k <= '9')
        return digit(p, k);
    if (k >= 0x41 && k <= 0x4F)
        return k;
    return 0;
}

int rsok(const RSPG *p)
{
    return p->rate >= RS_MIN && p->rate <= RS_FULL && p->bits <= 2;
}

static void num(int x, int y, unsigned v)
{
    char b[8];

    snprintf(b, sizeof b, "%u", v);
    osdrwtxt(x, y, b);
}

void rsdrw(const RSPG *p)
{
    static const int fbox[5][4] = {
        {0x38, 0x09, 0x66, 11},
        {0x38, 0x2A, 0x4E, 11},
        {0xB9, 0x2A, 0x20, 11},
        {0x38, 0x14, 0x66, 11},
        {0x38, 0x1F, 0x66, 11}
    };
    static const char *const soft[4] = {"PROCESS", "KEEP", "PLAY/STOP", "BACK"};
    int ready = p->processed != -1 && !p->aborted, i;
    const int *bx = fbox[p->field];
    unsigned r;
    char b[12];

    osdrwtxt(4, 0, "RESAMPLING");
    if (p->error)
        osdrwerror(p->error);
    else if (!ready)
        osdrwtxt(0x8E, 0, "PRESS PROCESS");
    else
        osdrwtxt(0x8E, 0, p->pending ? "CHANGES PENDING" : "READY");

    osdrwtxt(4, 0x0B, "SOUND");
    osdrwtxt(0x3A, 0x0B, ossndcnt() ? ossndnm(p->cursnd) : "NO SOUND");
    osdrwtxt(4, 0x16, "PRESET");
    osdrwtxt(0x3A, 0x16, prename[rspreidx(p)]);
    osdrwtxt(0xBE, 0x16, "1/2/3");
    osdrwtxt(4, 0x21, "MODE");
    osdrwtxt(0x3A, 0x21, p->mode ? "HIGH FIDELITY" : "SETTING ONLY");
    osdrwtxt(0xC4, 0x21, "+/-");

    r = p->field == RF_RATE && p->digits ? p->entry : p->rate;
    snprintf(b, sizeof b, "%u", r);
    osdrwtxt(4, 0x2C, "RATE");
    num(0x3A, 0x2C, r);
    osdrwtxt(0x3A + 6 * (strlen(b) + 1), 0x2C, "Hz");
    osdrwtxt(0x97, 0x2C, "BITS");
    num(0xBB, 0x2C, p->field == RF_BITS && p->digits ? p->entry : bitcount[p->bits]);

    osdrwbox(bx[0], bx[1], bx[2], bx[3]);
    for (i = 0; i < 4; i++) {
        osdrwbox(i * 60, 0x37, 60, 9);
        if (i != 1 || ready)
            osdrwtxt(i * 60 + 3, 0x38, soft[i]);
    }
    osflush();
}

void rsholdinit(RSHOLD *h, const RSPG *p)
{
    int c;

    for (c = 0; c < 2; c++) {
        h[c].phase = RS_FULL - p->rate;
        h[c].held = 0;
    }
}

static int16_t quant(int16_t v, uint16_t bits)
{
    if (bits == 0)
        return ((v > 0x7F00 ? 0x7F00 : v) + 0x80) & 0xFF00;
    if (bits == 1)
        return ((v > 0x7FF0 ? 0x7FF0 : v) + 8) & 0xFFF0;
    return v;
}

void rshold(RSHOLD *h, const RSPG *p, int16_t *s, uint16_t n)
{
    uint16_t ph = h->phase, i;
    int16_t v = h->held;
    uint32_t t;

    if (p->rate == RS_FULL && p->bits == 2)
        return;

    for (i = 0; i < n; i++) {
        t = (uint32_t)ph + p->rate;
        if (t >= RS_FULL) {
            ph = t - RS_FULL;
            v = quant(s[i], p->bits);
        } else {
            ph = t;
        }
        s[i] = v;
    }
    h->phase = ph;
    h->held = v;
}

void rsfltinit(RSFLT *f, const RSPG *p)
{
    memset(f, 0, sizeof *f);
    if (p->mode != RM_HIFI || p->bits != 1)
        return;
    if (p->rate == 39900) {
        f->coef = s950coef;
        f->stages = 3;
    } else if (p->rate == 26040) {
        f->coef = sp1200coef;
        f->stages = 4;
    }
}

static int16_t biquad(const int16_t *c, int16_t *z, int16_t x, int full)
{
    uint32_t u = (uint32_t)(x * c[0]) + (uint32_t)(z[0] * c[1]) + (uint32_t)(z[2] * c[3]);
    int32_t a;
    int16_t y;

    if (full)
        u += (uint32_t)(z[1] * c[2]) + (uint32_t)(z[3] * c[4]);
    a = u;
    if (a < 0)
        a += 0x3FFF;

    if (a > 0x1FFFFFFF)
        y = 0x7FFF;
    else if (a < -0x20000000)
        y = -0x8000;
    else
        y = a >> 14;

    z[1] = z[0];
    z[0] = x;
    z[3] = z[2];
    z[2] = y;
    return y;
}

void rsflt(RSFLT *f, int ch, int16_t *s, uint16_t n)
{
    const int16_t lim = 0x7FFF >> FILTSHIFT;
    int16_t x;
    uint16_t i;
    int k;

    if (!f->stages)
        return;

    for (i = 0; i < n; i++) {
        x = s[i] >> FILTSHIFT;
        // SP1200 first stage is a one-pole, it has no second taps
        for (k = 0; k < f->stages; k++)
            x = biquad(f->coef[k], f->st[ch][k], x, !(f->stages == 4 && k == 0));

        if (x > lim)
            s[i] = 0x7FFF;
        else if (x < -lim - 1)
            s[i] = -0x8000;
        else
            s[i] = x * (1 << FILTSHIFT);
    }
}

void rsrun(RSPG *p)
{
    static int16_t l[RS_BLOCK], r[RS_BLOCK];
    int st = osisstereo();
    uint32_t len = ossndlen(), pos = 0;
    uint16_t n;
    RSHOLD h[2];
    RSFLT f;

    rsholdinit(h, p);
    rsfltinit(&f, p);
    p->aborted = 0;

    while (pos < len) {
        n = len - pos > RS_BLOCK ? RS_BLOCK : len - pos;
        osblkrd(pos, n, l, st ? r : NULL);
        rsflt(&f, 0, l, n);
        rshold(&h[0], p, l, n);
        if (st) {
            rsflt(&f, 1, r, n);
            rshold(&h[1], p, r, n);
        }
        osblkwr(pos, n, l, st ? r : NULL);
        pos += n;
        if (osprogress()) {
            p->aborted = 1;
            break;
        }
    }
}
