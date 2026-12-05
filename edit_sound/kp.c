#include "kp.h"
#include <stdio.h>
#include <string.h>

KPDIGRES kpfadedig(FADEENT *f, int key, uint8_t hsel)
{
    if (key == 0x5E) return KD_UP;
    if (key < '0' || key > '9' || hsel > 1) return KD_PASS;
    unsigned d = (unsigned)(key - '0');
    uint16_t now = ostick;
    uint16_t gap = (uint16_t)(now - f->lasttick);
    f->lasttick = now;
    uint32_t v = (gap > 150 || hsel != f->func) ? 0 : f->ms;
    f->func = hsel;
    v = v * 10 + d;
    if (v > 9999) v = d;
    f->ms = (uint16_t)v;
    if (v > 5000) v = 5000;
    unsigned i = 0;
    while (v > envelopems[i]) i++;
    if (i && (uint16_t)(v - envelopems[i - 1]) < (uint16_t)(envelopems[i] - v)) i--;
    f->target = (uint8_t)i;
    f->pending = 1;
    f->settick = ostick;
    return KD_WHEEL;
}

uint8_t kpfadeval(FADEENT *f, int value, int step)
{
    int v;
    if (f->pending && (f->pending = 0, (uint16_t)(ostick - f->settick) <= 10)) v = f->target;
    else {
        v = value + step;
        if (v < 0) v = 0;
    }
    return (uint8_t)(v > 100 ? 100 : v);
}

uint8_t *kpsndrec(SNDFADES *s, uint8_t slot, uint32_t length, int *fresh)
{
    slot &= 0x7F;
    *fresh = s->sig[slot] != length;
    if (*fresh) {
        s->sig[slot] = length;
        memset(s->rec[slot], 0, 3);
    }
    return s->rec[slot];
}

void kppadtakessnd(SNDFADES *s, uint8_t *note, uint8_t sound, uint32_t length)
{
    int fresh;
    uint8_t *r = kpsndrec(s, sound, length, &fresh);
    if (fresh) {
        note[0x0C] = 0;
        return;
    }
    note[0x0B] = r[0];
    note[0x0C] = r[1];
    note[0x0D] = 0;
}

const char *kpdiskline4(PRVSTAT st, int code, char buf[40])
{
    switch (st) {
    case PV_NO_MEMORY: return "Preview: no new sound in memory";
    case PV_ERROR:
        snprintf(buf, 40, "Preview: load error %c (as F1 Load)", '0' + (code & 0x0F));
        return buf;
    default: return "Enter : Preview";
    }
}

int kpissnd(const char *name)
{
    const char *z = memchr(name, 0, 20);
    return z && z - name >= 3 && !memcmp(z - 3, "SND", 3);
}

void kpasgst(ASG *a, uint8_t sound)
{
    a->sound = sound;
    a->state = ASG_WAITING;
}

int kpasgnoteon(ASG *a, int live, int seqrunning, uint8_t note, uint8_t padreg, uint8_t bankreg)
{
    if (a->state != ASG_WAITING || !live || seqrunning) return 0;
    a->note = note;
    a->state = ASG_TAKEN;
    a->pad = padreg & 0x0F;
    a->bank = (bankreg >> 4) & 3;
    return 1;
}

int kpasgvoiceblocked(const ASG *a, int live, int seqrunning, uint8_t note)
{
    if (!live || seqrunning) return 0;
    if (a->state == ASG_WAITING) return 1;
    return a->state == ASG_TAKEN && note == a->note;
}

int kpasgpoll(ASG *a, int onactions, int keypend, uint8_t *program, SNDFADES *sf, uint32_t length, int (*play)(int))
{
    if (a->state == ASG_IDLE) return 0;
    if (!onactions) {
        a->state = ASG_IDLE;
        return 0;
    }
    if (a->state == ASG_TAKEN) {
        a->state = ASG_SHOWN;
        a->tick = ostick;
        unsigned i = (unsigned)(uint8_t)(a->note - 35);
        if (i >= 64) {
            a->state = ASG_IDLE;
            return 1;
        }
        uint8_t *n = program + 0x3E + i * 24;
        if (n[0] != a->sound) {
            n[0] = a->sound;
            kppadtakessnd(sf, n, a->sound, length);
        }
        play((int8_t)a->sound);
        return 1;
    }
    if (a->state == ASG_SHOWN && (keypend || (uint16_t)(ostick - a->tick) >= 200)) {
        a->state = ASG_IDLE;
        return 1;
    }
    return 0;
}

const char *kpasgtitle(const ASG *a, char buf[40])
{
    if (a->state == ASG_WAITING) return "HIT A PAD TO ASSIGN";
    if (a->state == ASG_SHOWN) {
        snprintf(buf, 40, "ASSIGNED TO %c%02u  NOTE %02u", 'A' + a->bank, (a->pad + 1) % 100, a->note % 100);
        return buf;
    }
    return "EDIT SOUND / ACTIONS";
}

const char *kprecarmleft(int clean) { return clean ? "------------ " : "============ "; }
const char *kprecarmright(int clean) { return clean ? " -----------" : " ==========="; }

int kpmainnav(int field, int key, int *nf)
{
    if (key == 0x21) {
        if (field <= 7) *nf = 18;
        else if (field == 19) *nf = 7;
        else if (field >= 12) *nf = field - 1;
        else return 0;
        return 1;
    }
    if (key == 0x5E) {
        if (field == 19) { *nf = 4; return 1; }
        if (field >= 8 && field <= 11) { *nf = 18; return 1; }
    }
    return 0;
}

int kpmodekey(uint8_t k)
{
    static const uint8_t M[9] = {0x4D, 0x4C, 0x46, 0x47, 0x4F, 0x48, 0x45, 0x4E, 0x44};
    return memchr(M, k, 9) != NULL;
}

int kpfxnm(const char *src, const char cc[2], int (*exists)(const char *), char out[17])
{
    for (unsigned n = 1; n <= 999; n++) {
        int room = n < 10 ? 12 : n < 100 ? 11 : 10;
        int k = 0;
        for (const char *s = src; *s && k < room; s++) out[k++] = *s == ' ' ? '_' : *s;
        while (k && out[k - 1] == '_') k--;
        snprintf(out + k, (size_t)(17 - k), "_%c%c%u", cc[0], cc[1], n);
        if (!exists(out)) return (int)n;
    }
    return -1;
}

void kpr55nm(char *name)
{
    size_t n = strlen(name);
    if (n < 6) return;
    char *e = name + n;
    if (e[-6] != '_') return;
    for (int i = 5; i >= 4; i--) if (e[-i] < 'A' || e[-i] > 'Z') return;
    for (int i = 3; i >= 1; i--) if (e[-i] < '0' || e[-i] > '9') return;
    char *d = e - 3, *s = d;
    if (*s == '0') { s++; if (*s == '0') s++; }
    memmove(d, s, strlen(s) + 1);
}

int kpresamplingidx(const uint8_t *list, int count, uint16_t shown)
{
    for (int i = 0; i < count; i++)
        if ((uint16_t)(0x4800 + list[i] * 0x24) == shown) return i;
    return -1;
}
