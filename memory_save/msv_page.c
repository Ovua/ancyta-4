#include "msv_page.h"
#include "memory_save.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define PVMAX 441000u
#define MINLEN 0x1B9

static const int GRT[3][4] = {{3, 4, 20, 50}, {2, 3, 24, 70}, {1, 2, 32, 120}};
static const uint8_t MKEYS[9] = {0x4D, 0x4C, 0x46, 0x47, 0x4F, 0x48, 0x45, 0x4E, 0x44};

int msvnav(int page, uint8_t *key, uint8_t *f)
{
    if (page != 7) return 0;
    *f = 0;
    if (*key != 0x0D) return 0;
    *f = 1;
    *key = 0x75;
    return 1;
}

MSVCALC msvcalc(const MSVSND *s, int g)
{
    MSVCALC c;
    c.L = GRT[g][0];
    c.M = GRT[g][1];
    c.frames = s->frames;
    c.ch = s->stereo ? 2 : 1;
    c.tune = s->tune;
    c.tuneafter = s->tune - GRT[g][3];
    c.out = (uint32_t)((uint64_t)s->frames * c.L / c.M);
    return c;
}

int msvchk(MSVSTA *st, const MSVSND *s, const MSVCALC *c)
{
    (void)s;
    if (c->tuneafter < -120) { st->msg = "TUNE TOO LOW FOR THIS REDUCTION"; return -1; }
    if (c->out < MINLEN) { st->msg = "SOUND TOO SHORT"; return -1; }
    st->msg = "STOP AUDIO FIRST";
    if (!osmsvidle()) return -1;
    osmsvstop();
    if (osmsvdsptake()) return -1;
    st->msg = "SEQUENCE MEMORY TOO FULL";
    if (!osmsvseqroom()) return -1;
    st->msg = NULL;
    return 0;
}

void msvdrw(const MSVSTA *st)
{
    MSVSND *s = osmsvdesc(st->slot);
    MSVCALC c = msvcalc(s, st->grade);
    static const char *const G[3] = {"3/4 (-25%)", "2/3 (-33%)", "1/2 (-50%)"};
    static const char *const K[3] = {"13.0", "11.6", " 8.7"};
    char b[64];
    osmsvtitle("Memory Save");
    snprintf(b, sizeof b, "Sound:%.16s%s", s->name, c.ch == 1 ? "    Mono" : "    Stereo");
    osmsvline(1, b);
    uint32_t in = c.frames * c.ch, out = c.out * c.ch;
    snprintf(b, sizeof b, "Size:%luK -> %luK   Free:%luK", (unsigned long)(in >> 10), (unsigned long)(out >> 10),
             (unsigned long)(osmsvfreemem() >> 10));
    osmsvline(2, b);
    snprintf(b, sizeof b, "Reduce to:%s  Tune:%+d.%d>%+d.%d", G[st->grade], c.tune / 10, abs(c.tune % 10),
             c.tuneafter / 10, abs(c.tuneafter % 10));
    osmsvline(3, b);
    if (st->msg) osmsvline(4, st->msg);
    else {
        snprintf(b, sizeof b, "Highs cut, -3 dB at %s kHz", K[st->grade]);
        osmsvline(4, b);
    }
    osmsvline(5, st->confirm ? "Press <Do it> again to overwrite" : "The sound will be overwritten.");
    osmsvline(7, "<Preview> <Original>  <Do it>   <Back>");
}

static void deltmp(MSVSTA *st)
{
    if (st->tmp < 0) return;
    if (osmsvsounding()) osmsvstop();
    osmsvfree(st->tmp);
    st->tmp = -1;
}

static int engine(const MSVSND *s, int grade, uint32_t dst, uint32_t plane, uint32_t nout, int cancel)
{
    int16_t *in = malloc((size_t)s->frames * 2 + 2), *out = malloc((size_t)msvoutlen(s->frames, grade) * 2 + 16);
    int rc = 0;
    for (int ch = 0; ch < (s->stereo ? 2 : 1) && !rc; ch++) {
        for (uint32_t i = 0; i < s->frames; i += 512) {
            unsigned c = s->frames - i > 512 ? 512 : (unsigned)(s->frames - i);
            osmsvdma(s->addr + (ch ? s->frames : 0) + i, in + i, c, 1);
        }
        msvrsmp(in, s->frames, grade, out);
        for (uint32_t i = 0; i < nout; i += 512) {
            unsigned c = nout - i > 512 ? 512 : (unsigned)(nout - i);
            osmsvdma(dst + (ch ? plane : 0) + i, out + i, c, 0);
            if (cancel && osmsvkey()) { rc = -1; break; }
        }
    }
    free(in);
    free(out);
    return rc;
}

static int preview(MSVSTA *st)
{
    MSVSND *s = osmsvdesc(st->slot);
    MSVCALC c = msvcalc(s, st->grade);
    if (msvchk(st, s, &c)) return -1;
    uint32_t np = c.out > PVMAX ? PVMAX : c.out;
    if (osmsvfreemem() < ((uint64_t)np << (c.ch - 1))) { st->msg = "NOT ENOUGH MEMORY FOR THE PREVIEW"; return -1; }
    st->tmp = osmsvnew("MEMSAVE PREVIEW", np, c.ch - 1);
    if (st->tmp < 0) { st->msg = "NOT ENOUGH MEMORY FOR THE PREVIEW"; return -1; }
    st->tmpg = st->grade;
    MSVSND *d = osmsvdesc(st->tmp);
    if (engine(s, st->grade, d->addr, np, np, 1)) {
        deltmp(st);
        st->msg = "PREVIEW CANCELLED";
        return -1;
    }
    d->loop = s->loop;
    d->tune = (int8_t)c.tuneafter;
    d->start = 0;
    d->end = np;
    st->msg = "PREVIEW READY";
    return 0;
}

static void apply(MSVSTA *st)
{
    deltmp(st);
    MSVSND *s = osmsvdesc(st->slot);
    MSVCALC c = msvcalc(s, st->grade);
    if (msvchk(st, s, &c)) return;
    engine(s, st->grade, s->addr, c.out, c.out, 0);
    s->start = (uint32_t)((uint64_t)s->start * c.L / c.M);
    uint32_t e = s->end == c.frames ? c.out : (uint32_t)(((uint64_t)s->end * c.L + c.M - 1) / c.M);
    s->end = e > c.out ? c.out : e;
    s->frames = c.out;
    s->tune = (int8_t)c.tuneafter;
    osmsvcompact();
    st->msg = "DONE: MEMORY SAVED";
}

int msvrun(MSVSTA *st, int slot)
{
    st->slot = slot;
    st->tmp = -1;
    st->exitkey = 0;
    st->confirm = 0;
    st->msg = NULL;
    for (;;) {
        msvdrw(st);
        int k;
        while (!(k = osmsvkey())) {}
        if (k == 0x2B || k == 0xF1 || k == 0x2D || k == 0xF2) {
            int g = st->grade + (k == 0x2B || k == 0xF1 ? -1 : 1);
            if (g < 0 || g > 2) continue;
            st->grade = g;
            st->confirm = 0;
            st->msg = NULL;
        } else if (k == 0x79 || k == 0x78) {
            st->confirm = 0;
            st->msg = NULL;
            if (osmsvsounding()) {
                osmsvstop();
                continue;
            }
            if (k == 0x79) osmsvplay(st->slot);
            else {
                if (st->tmp >= 0 && st->tmpg != st->grade) deltmp(st);
                if (st->tmp < 0 && preview(st)) continue;
                osmsvplay(st->tmp);
            }
        } else if (k == 0x7A) {
            if (!st->confirm) {
                st->confirm = 1;
                st->msg = NULL;
            } else {
                st->confirm = 0;
                apply(st);
            }
        } else if (k == 0x75 || memchr(MKEYS, k, sizeof MKEYS)) {
            if (k != 0x75) st->exitkey = k;
            if (osmsvsounding()) osmsvstop();
            deltmp(st);
            return st->exitkey;
        }
    }
}
