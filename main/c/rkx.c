#include "rkx.h"
#include "shortcuts.h"
#include <string.h>

uint8_t rkx_getkey(rkx_t *r)
{
    rkx_fxsync(r, os_par);
    if (os_key) return os_key;
    if (!r->kqn) return 0;
    os_key = r->kq[r->kqi++];
    r->kqn--;
    return os_key;
}

int rkx_navfix(rkx_t *r, uint8_t *key)
{
    if (!r->navpg) return 0;
    int f = os_field, to = -1;
    if (*key == 0x21) {
        if (f == 0) to = 3;
        else if (f == 1) to = 2;
        else if (r->navpg == 1 ? (f >= 5 && f <= 7) : (f >= 8 && f <= 9)) to = 2;
    } else if (*key == 0x5E) {
        if (f >= 2 && f <= 4) to = 1;
        else if (f == 1) to = r->navpg == 1 ? 6 : 9;
    }
    if (to < 0) return 0;
    os_field = (uint8_t)to;
    *key = 0x3C;
    return 1;
}

void rkx_softkeys(const char *const lab[4], char out[41])
{
    static const int SKC[4] = {5, 15, 25, 35};
    memset(out, ' ', 40);
    out[40] = 0;
    int total = -1;
    for (int i = 0; i < 4; i++)
        if (lab[i]) total += (int)strlen(lab[i]) + 1;
    int gap = total <= 40, end = 0, any = 0;
    for (int i = 0; i < 4; i++) {
        if (!lab[i]) continue;
        int n = (int)strlen(lab[i]), x = SKC[i] - n / 2;
        if (x < 0) x = 0;
        if (x > 40 - n) x = 40 - n;
        int lim = any ? end + gap : 0;
        if (x < lim) x = lim;
        if (x > 40 - n) x = 40 - n;
        if (x < end) x = end;
        if (n > 40 - x) n = 40 - x;
        memcpy(out + x, lab[i], (size_t)n);
        end = x + n;
        any = 1;
    }
}

int rkx_main_key(rkx_t *r, const ancyta_settings_t *s, int key)
{
    static const uint8_t FK[4] = {0x78, 0x79, 0x7A, 0x75};
    if (!s->shortcuts_on) return key;
    int f = (int)(memchr(FK, key, 4) ? (const uint8_t *)memchr(FK, key, 4) - FK : -1);
    if (f < 0) return key;
    main_key_result_t m = main_soft_key(s, f);
    if (m.action == MK_ORIGINAL || !m.nkeys) return key;
    if (m.link >= 32) return m.keys[0];
    int n = 0;
    if (m.keys[0] == 0x4C && m.nkeys > 1 && m.keys[1] == '6' && !os_sound_count()) r->kq[n++] = '6';
    else
        for (int i = 1; i < m.nkeys && n < 7; i++) r->kq[n++] = m.keys[i];
    r->kqi = 0;
    r->kqn = (uint8_t)n;
    return m.keys[0];
}

const char *rkx_clean_text(int clean, int which)
{
    static const char *const C[5] = {"Record ready", "----------", "----------", "Now", "------------ "};
    return clean ? C[which] : NULL;
}

int rkx_counter_col(int clean, int on_main, int which)
{
    if (clean && on_main) return which ? 29 : 4;
    return which ? 0x15 : 10;
}

static void wone(uint8_t *p, uint16_t v, int size)
{
    p[0] = (uint8_t)v;
    if (size == 2) p[1] = (uint8_t)(v >> 8);
}

static void w64(uint8_t *prog, int off, uint16_t v, int size)
{
    for (int n = 0; n < 64; n++) wone(prog + off + (35 + n) * 0x18, v, size);
}

void rkx_group_write(int g, int program, int off, uint16_t v, int size)
{
    if (g == 6) {
        uint8_t *p;
        for (int i = 0; i < 24 && (p = os_program_notes(i)) != NULL; i++) w64(p, off, v, size);
        return;
    }
    uint8_t *p = os_program_notes(program);
    if (g == 5) {
        w64(p, off, v, size);
        return;
    }
    for (int pad = (g - 1) * 16; pad < g * 16; pad++) {
        int note = os_pad_note(pad);
        if (note >= 35 && note <= 98) wone(p + off + note * 0x18, v, size);
    }
}

void rkx_filter_reset(int apply_to, int program, int note)
{
    static const uint8_t REL[6] = {0x0E, 0x16, 0x0F, 0x10, 0x11, 0x12}, DEF[6] = {100, 0, 0, 0, 0, 0};
    int g = apply_to - 98;
    for (int i = 0; i < 6; i++) {
        int off = REL[i] - 0x30A;
        if (g > 0) rkx_group_write(g, program, off, DEF[i], 1);
        else os_program_notes(program)[note * 0x18 + off] = DEF[i];
    }
}

int rkx_tempo(void)
{
    uint16_t f;
    uint16_t b = os_tempo_raw(&f);
    uint32_t p = (uint32_t)b * f;
    uint32_t t = (((p >> 12) & 0xFFFF) + ((p >> 11) & 1)) & 0xFFFF;
    return t > 3000 ? 3000 : t < 300 ? 300 : (int)t;
}

static int dnote(const uint8_t par[6], int i)
{
    return i == 2 ? par[5] & 15 : i ? par[3] >> 4 : par[3] & 15;
}

void rkx_fxsync(rkx_t *r, const uint8_t par[6])
{
    if (!(par[5] & 0x10)) return;
    uint16_t t = (uint16_t)rkx_tempo();
    uint32_t id;
    fx_data_t *fx = os_fx_data(&id);
    if (t == r->last_tempo && id == r->last_fx) return;
    r->last_tempo = t;
    r->last_fx = id;
    int changed = 0;
    for (int i = 0; i < 3; i++) {
        int nv = dnote(par, i);
        if (!nv) continue;
        uint16_t ms = (uint16_t)delay_ms(nv, t);
        if (fx->time[i] != ms) {
            fx->time[i] = ms;
            changed = 1;
        }
    }
    if (changed && fx->on) os_fx_send(fx);
}

void rkx_fx_save(uint8_t par[6], const int dl[3], int sync, rkx_t *r)
{
    par[3] = (uint8_t)(dl[1] << 4 | dl[0]);
    par[5] = (uint8_t)((par[5] & 0xE0) | dl[2] | (sync ? 0x10 : 0));
    r->last_tempo = 0;
}

void rkx_preset(int p, int dl[3], int *sync)
{
    uint32_t id;
    fx_data_t *fx = os_fx_data(&id);
    delay_t d[3];
    delay_preset(p, d);
    *sync = 0;
    for (int i = 0; i < 3; i++) {
        fx->vol[i] = d[i].vol;
        fx->pan[i] = d[i].pan;
        fx->time[i] = d[i].time_ms;
        fx->fdbk[i] = d[i].fdbk;
        dl[i] = d[i].note;
        if (d[i].note) *sync = 1;
    }
    fx->on = p != 0;
    os_fx_send(fx);
}

int rkx_ok_key(int k)
{
    static const uint8_t OK[] = {0x01, 0x20, 0x2F, 0x41, 0x42, 0x45, 0x46, 0x47, 0x4A, 0x4B, 0x4C,
                                 0x4D, 0x4F, 0x52, 0x53, 0x55, 0x62, 0x69, 0x6C, 0x73, 0x74};
    return !(k >> 8) && memchr(OK, k & 0xFF, sizeof OK) != NULL;
}

int rkx_step_key(rkx_t *r, int k)
{
    if (!r->reloc) return k;
    r->reloc = 0;
    return 0x53;
}

void rkx_mixbar(uint8_t *fb, const uint8_t bar[270])
{
    memcpy(fb + 55 * 30, bar, 270);
}
