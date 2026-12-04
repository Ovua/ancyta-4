#include "msv_page.h"
#include "memory_save.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define PVMAX 441000u
#define MINLEN 0x1B9

static const int GRT[3][4] = {{3, 4, 20, 50}, {2, 3, 24, 70}, {1, 2, 32, 120}};
static const uint8_t MKEYS[9] = {0x4D, 0x4C, 0x46, 0x47, 0x4F, 0x48, 0x45, 0x4E, 0x44};

int msv_nav(int page, uint8_t *key, uint8_t *f)
{
    if (page != 7) return 0;
    *f = 0;
    if (*key != 0x0D) return 0;
    *f = 1;
    *key = 0x75;
    return 1;
}

msv_calc_t msv_calc(const msv_sound_t *s, int g)
{
    msv_calc_t c;
    c.L = GRT[g][0];
    c.M = GRT[g][1];
    c.frames = s->frames;
    c.ch = s->stereo ? 2 : 1;
    c.tune = s->tune;
    c.tune_after = s->tune - GRT[g][3];
    c.out = (uint32_t)((uint64_t)s->frames * c.L / c.M);
    return c;
}

int msv_check(msv_state_t *st, const msv_sound_t *s, const msv_calc_t *c)
{
    (void)s;
    if (c->tune_after < -120) { st->msg = "TUNE TOO LOW FOR THIS REDUCTION"; return -1; }
    if (c->out < MINLEN) { st->msg = "SOUND TOO SHORT"; return -1; }
    st->msg = "STOP AUDIO FIRST";
    if (!os_msv_idle()) return -1;
    os_msv_stop();
    if (os_msv_dsp_take()) return -1;
    st->msg = "SEQUENCE MEMORY TOO FULL";
    if (!os_msv_seq_room()) return -1;
    st->msg = NULL;
    return 0;
}

void msv_draw(const msv_state_t *st)
{
    msv_sound_t *s = os_msv_desc(st->slot);
    msv_calc_t c = msv_calc(s, st->grade);
    static const char *const G[3] = {"3/4 (-25%)", "2/3 (-33%)", "1/2 (-50%)"};
    static const char *const K[3] = {"13.0", "11.6", " 8.7"};
    char b[64];
    os_msv_title("Memory Save");
    snprintf(b, sizeof b, "Sound:%.16s%s", s->name, c.ch == 1 ? "    Mono" : "    Stereo");
    os_msv_line(1, b);
    uint32_t in = c.frames * c.ch, out = c.out * c.ch;
    snprintf(b, sizeof b, "Size:%luK -> %luK   Free:%luK", (unsigned long)(in >> 10), (unsigned long)(out >> 10),
             (unsigned long)(os_msv_free_mem() >> 10));
    os_msv_line(2, b);
    snprintf(b, sizeof b, "Reduce to:%s  Tune:%+d.%d>%+d.%d", G[st->grade], c.tune / 10, abs(c.tune % 10),
             c.tune_after / 10, abs(c.tune_after % 10));
    os_msv_line(3, b);
    if (st->msg) os_msv_line(4, st->msg);
    else {
        snprintf(b, sizeof b, "Highs cut, -3 dB at %s kHz", K[st->grade]);
        os_msv_line(4, b);
    }
    os_msv_line(5, st->confirm ? "Press <Do it> again to overwrite" : "The sound will be overwritten.");
    os_msv_line(7, "<Preview> <Original>  <Do it>   <Back>");
}

static void deltmp(msv_state_t *st)
{
    if (st->tmp < 0) return;
    if (os_msv_sounding()) os_msv_stop();
    os_msv_free(st->tmp);
    st->tmp = -1;
}

static int engine(const msv_sound_t *s, int grade, uint32_t dst, uint32_t plane, uint32_t n_out, int cancel)
{
    int16_t *in = malloc((size_t)s->frames * 2 + 2), *out = malloc((size_t)msv_output_length(s->frames, grade) * 2 + 16);
    int rc = 0;
    for (int ch = 0; ch < (s->stereo ? 2 : 1) && !rc; ch++) {
        for (uint32_t i = 0; i < s->frames; i += 512) {
            unsigned c = s->frames - i > 512 ? 512 : (unsigned)(s->frames - i);
            os_msv_dma(s->addr + (ch ? s->frames : 0) + i, in + i, c, 1);
        }
        msv_resample(in, s->frames, grade, out);
        for (uint32_t i = 0; i < n_out; i += 512) {
            unsigned c = n_out - i > 512 ? 512 : (unsigned)(n_out - i);
            os_msv_dma(dst + (ch ? plane : 0) + i, out + i, c, 0);
            if (cancel && os_msv_key()) { rc = -1; break; }
        }
    }
    free(in);
    free(out);
    return rc;
}

static int preview(msv_state_t *st)
{
    msv_sound_t *s = os_msv_desc(st->slot);
    msv_calc_t c = msv_calc(s, st->grade);
    if (msv_check(st, s, &c)) return -1;
    uint32_t np = c.out > PVMAX ? PVMAX : c.out;
    if (os_msv_free_mem() < ((uint64_t)np << (c.ch - 1))) { st->msg = "NOT ENOUGH MEMORY FOR THE PREVIEW"; return -1; }
    st->tmp = os_msv_new("MEMSAVE PREVIEW", np, c.ch - 1);
    if (st->tmp < 0) { st->msg = "NOT ENOUGH MEMORY FOR THE PREVIEW"; return -1; }
    st->tmpg = st->grade;
    msv_sound_t *d = os_msv_desc(st->tmp);
    if (engine(s, st->grade, d->addr, np, np, 1)) {
        deltmp(st);
        st->msg = "PREVIEW CANCELLED";
        return -1;
    }
    d->loop = s->loop;
    d->tune = (int8_t)c.tune_after;
    d->start = 0;
    d->end = np;
    st->msg = "PREVIEW READY";
    return 0;
}

static void apply(msv_state_t *st)
{
    deltmp(st);
    msv_sound_t *s = os_msv_desc(st->slot);
    msv_calc_t c = msv_calc(s, st->grade);
    if (msv_check(st, s, &c)) return;
    engine(s, st->grade, s->addr, c.out, c.out, 0);
    s->start = (uint32_t)((uint64_t)s->start * c.L / c.M);
    uint32_t e = s->end == c.frames ? c.out : (uint32_t)(((uint64_t)s->end * c.L + c.M - 1) / c.M);
    s->end = e > c.out ? c.out : e;
    s->frames = c.out;
    s->tune = (int8_t)c.tune_after;
    os_msv_compact();
    st->msg = "DONE: MEMORY SAVED";
}

int msv_run(msv_state_t *st, int slot)
{
    st->slot = slot;
    st->tmp = -1;
    st->exit_key = 0;
    st->confirm = 0;
    st->msg = NULL;
    for (;;) {
        msv_draw(st);
        int k;
        while (!(k = os_msv_key())) {}
        if (k == 0x2B || k == 0xF1 || k == 0x2D || k == 0xF2) {
            int g = st->grade + (k == 0x2B || k == 0xF1 ? -1 : 1);
            if (g < 0 || g > 2) continue;
            st->grade = g;
            st->confirm = 0;
            st->msg = NULL;
        } else if (k == 0x79 || k == 0x78) {
            st->confirm = 0;
            st->msg = NULL;
            if (os_msv_sounding()) {
                os_msv_stop();
                continue;
            }
            if (k == 0x79) os_msv_play(st->slot);
            else {
                if (st->tmp >= 0 && st->tmpg != st->grade) deltmp(st);
                if (st->tmp < 0 && preview(st)) continue;
                os_msv_play(st->tmp);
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
            if (k != 0x75) st->exit_key = k;
            if (os_msv_sounding()) os_msv_stop();
            deltmp(st);
            return st->exit_key;
        }
    }
}
