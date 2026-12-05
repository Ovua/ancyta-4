#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "msv_page.h"
#include "memory_save.h"

#define PG_MSV      7
#define PVMAX       441000u
#define MINLEN      0x1B9
#define CHUNK       512
#define TUNE_MIN    -120

#define KEY_ENTER   0x0D
#define KEY_BACK    0x75
#define KEY_ORIG    0x79
#define KEY_PREVIEW 0x78
#define KEY_DOIT    0x7A
#define WHEEL_UP    0xF1
#define WHEEL_DN    0xF2

static const int ratio[3][2] = {{3, 4}, {2, 3}, {1, 2}};
static const int tunedrop[3] = {50, 70, 120};
static const uint8_t modekeys[9] = {0x4D, 0x4C, 0x46, 0x47, 0x4F, 0x48, 0x45, 0x4E, 0x44};

int msvnav(int page, uint8_t *key, uint8_t *f)
{
    if (page != PG_MSV)
        return 0;
    *f = 0;
    if (*key != KEY_ENTER)
        return 0;
    *f = 1;
    *key = KEY_BACK;
    return 1;
}

MSVCALC msvcalc(const MSVSND *s, int g)
{
    MSVCALC c;

    c.L = ratio[g][0];
    c.M = ratio[g][1];
    c.frames = s->frames;
    c.ch = s->stereo ? 2 : 1;
    c.tune = s->tune;
    c.tuneafter = s->tune - tunedrop[g];
    c.out = (uint64_t)s->frames * c.L / c.M;
    return c;
}

int msvchk(MSVSTA *st, const MSVSND *s, const MSVCALC *c)
{
    (void)s;

    if (c->tuneafter < TUNE_MIN) {
        st->msg = "TUNE TOO LOW FOR THIS REDUCTION";
        return -1;
    }
    if (c->out < MINLEN) {
        st->msg = "SOUND TOO SHORT";
        return -1;
    }

    st->msg = "STOP AUDIO FIRST";
    if (!osmsvidle())
        return -1;
    osmsvstop();
    if (osmsvdsptake())
        return -1;

    st->msg = "SEQUENCE MEMORY TOO FULL";
    if (!osmsvseqroom())
        return -1;
    st->msg = NULL;
    return 0;
}

void msvdrw(const MSVSTA *st)
{
    static const char *const grname[3] = {"3/4 (-25%)", "2/3 (-33%)", "1/2 (-50%)"};
    static const char *const corner[3] = {"13.0", "11.6", " 8.7"};
    MSVSND *s = osmsvdesc(st->slot);
    MSVCALC c = msvcalc(s, st->grade);
    uint32_t in = c.frames * c.ch, out = c.out * c.ch;
    char b[64];

    osmsvtitle("Memory Save");
    snprintf(b, sizeof b, "Sound:%.16s%s", s->name, c.ch == 1 ? "    Mono" : "    Stereo");
    osmsvline(1, b);
    snprintf(b, sizeof b, "Size:%luK -> %luK   Free:%luK", (unsigned long)(in >> 10),
             (unsigned long)(out >> 10), (unsigned long)(osmsvfreemem() >> 10));
    osmsvline(2, b);
    snprintf(b, sizeof b, "Reduce to:%s  Tune:%+d.%d>%+d.%d", grname[st->grade],
             c.tune / 10, abs(c.tune % 10), c.tuneafter / 10, abs(c.tuneafter % 10));
    osmsvline(3, b);

    if (st->msg) {
        osmsvline(4, st->msg);
    } else {
        snprintf(b, sizeof b, "Highs cut, -3 dB at %s kHz", corner[st->grade]);
        osmsvline(4, b);
    }
    osmsvline(5, st->confirm ? "Press <Do it> again to overwrite" : "The sound will be overwritten.");
    osmsvline(7, "<Preview> <Original>  <Do it>   <Back>");
}

static void deltmp(MSVSTA *st)
{
    if (st->tmp < 0)
        return;
    if (osmsvsounding())
        osmsvstop();
    osmsvfree(st->tmp);
    st->tmp = -1;
}

static unsigned chunk(uint32_t total, uint32_t i)
{
    return total - i > CHUNK ? CHUNK : total - i;
}

static int engine(const MSVSND *s, int grade, uint32_t dst, uint32_t plane, uint32_t nout, int cancel)
{
    int16_t *in = malloc((size_t)s->frames * 2 + 2);
    int16_t *out = malloc(msvoutlen(s->frames, grade) * 2 + 16);
    int nch = s->stereo ? 2 : 1, ch, rc = 0;
    uint32_t i;

    for (ch = 0; ch < nch && !rc; ch++) {
        for (i = 0; i < s->frames; i += CHUNK)
            osmsvdma(s->addr + (ch ? s->frames : 0) + i, in + i, chunk(s->frames, i), 1);

        msvrsmp(in, s->frames, grade, out);

        for (i = 0; i < nout; i += CHUNK) {
            osmsvdma(dst + (ch ? plane : 0) + i, out + i, chunk(nout, i), 0);
            if (cancel && osmsvkey()) {
                rc = -1;
                break;
            }
        }
    }
    free(in);
    free(out);
    return rc;
}

static int nomem(MSVSTA *st)
{
    st->msg = "NOT ENOUGH MEMORY FOR THE PREVIEW";
    return -1;
}

static int preview(MSVSTA *st)
{
    MSVSND *s = osmsvdesc(st->slot), *d;
    MSVCALC c = msvcalc(s, st->grade);
    uint32_t np;

    if (msvchk(st, s, &c))
        return -1;
    np = c.out > PVMAX ? PVMAX : c.out;
    if (osmsvfreemem() < ((uint64_t)np << (c.ch - 1)))
        return nomem(st);
    st->tmp = osmsvnew("MEMSAVE PREVIEW", np, c.ch - 1);
    if (st->tmp < 0)
        return nomem(st);
    st->tmpg = st->grade;

    d = osmsvdesc(st->tmp);
    if (engine(s, st->grade, d->addr, np, np, 1)) {
        deltmp(st);
        st->msg = "PREVIEW CANCELLED";
        return -1;
    }
    d->loop = s->loop;
    d->tune = c.tuneafter;
    d->start = 0;
    d->end = np;
    st->msg = "PREVIEW READY";
    return 0;
}

static void apply(MSVSTA *st)
{
    MSVSND *s;
    MSVCALC c;
    uint32_t e;

    deltmp(st);
    s = osmsvdesc(st->slot);
    c = msvcalc(s, st->grade);
    if (msvchk(st, s, &c))
        return;

    engine(s, st->grade, s->addr, c.out, c.out, 0);
    s->start = (uint64_t)s->start * c.L / c.M;
    if (s->end == c.frames)
        e = c.out;
    else
        e = ((uint64_t)s->end * c.L + c.M - 1) / c.M;
    s->end = e > c.out ? c.out : e;
    s->frames = c.out;
    s->tune = c.tuneafter;
    osmsvcompact();
    st->msg = "DONE: MEMORY SAVED";
}

static void listen(MSVSTA *st, int k)
{
    st->confirm = 0;
    st->msg = NULL;
    if (osmsvsounding()) {
        osmsvstop();
        return;
    }
    if (k == KEY_ORIG) {
        osmsvplay(st->slot);
        return;
    }
    if (st->tmp >= 0 && st->tmpg != st->grade)
        deltmp(st);
    if (st->tmp < 0 && preview(st))
        return;
    osmsvplay(st->tmp);
}

int msvrun(MSVSTA *st, int slot)
{
    int k, g;

    st->slot = slot;
    st->tmp = -1;
    st->exitkey = 0;
    st->confirm = 0;
    st->msg = NULL;

    for (;;) {
        msvdrw(st);
        while (!(k = osmsvkey()))
            ;

        if (k == '+' || k == WHEEL_UP || k == '-' || k == WHEEL_DN) {
            g = st->grade + (k == '+' || k == WHEEL_UP ? -1 : 1);
            if (g < 0 || g > 2)
                continue;
            st->grade = g;
            st->confirm = 0;
            st->msg = NULL;
        } else if (k == KEY_ORIG || k == KEY_PREVIEW) {
            listen(st, k);
        } else if (k == KEY_DOIT) {
            if (!st->confirm) {
                st->confirm = 1;
                st->msg = NULL;
            } else {
                st->confirm = 0;
                apply(st);
            }
        } else if (k == KEY_BACK || memchr(modekeys, k, sizeof modekeys)) {
            if (k != KEY_BACK)
                st->exitkey = k;
            if (osmsvsounding())
                osmsvstop();
            deltmp(st);
            return st->exitkey;
        }
    }
}
