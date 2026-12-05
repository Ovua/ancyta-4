#include <stdio.h>
#include <string.h>
#include "kp.h"

#define TYPE_GAP        150
#define TYPED_FRESH     10
#define SHOW_TICKS      200
#define FADE_MAXMS      5000

#define PGM_NOTES       0x3E
#define NOTE_SIZE       24
#define NOTE_ATTACK     0x0B
#define NOTE_DECAY      0x0C
#define NOTE_DECAYMODE  0x0D
#define NOTE_FIRST      35

#define DESC_BASE       0x4800
#define DESC_SIZE       0x24

KPDIGRES kpfadedig(FADEENT *f, int key, uint8_t hsel)
{
    uint16_t now = ostick;
    uint32_t v;
    unsigned d, i;

    if (key == '^')
        return KD_UP;
    if (key < '0' || key > '9' || hsel > 1)
        return KD_PASS;

    d = key - '0';
    v = f->ms;
    if ((uint16_t)(now - f->lasttick) > TYPE_GAP || hsel != f->func)
        v = 0;
    f->lasttick = now;
    f->func = hsel;

    v = v * 10 + d;
    if (v > 9999)
        v = d;
    f->ms = v;

    if (v > FADE_MAXMS)
        v = FADE_MAXMS;
    for (i = 0; v > envelopems[i]; i++)
        ;
    if (i > 0 && (uint16_t)(v - envelopems[i - 1]) < (uint16_t)(envelopems[i] - v))
        i--;

    f->target = i;
    f->pending = 1;
    f->settick = ostick;
    return KD_WHEEL;
}

uint8_t kpfadeval(FADEENT *f, int value, int step)
{
    int v = value + step;

    if (f->pending) {
        f->pending = 0;
        if ((uint16_t)(ostick - f->settick) <= TYPED_FRESH)
            v = f->target;
    }
    if (v < 0)
        v = 0;
    return v > 100 ? 100 : v;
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
        note[NOTE_DECAY] = 0;
        return;
    }
    note[NOTE_ATTACK] = r[0];
    note[NOTE_DECAY] = r[1];
    note[NOTE_DECAYMODE] = 0;
}

const char *kpdiskline4(PRVSTAT st, int code, char buf[40])
{
    if (st == PV_NOMEM)
        return "Preview: no new sound in memory";
    if (st == PV_ERROR) {
        sprintf(buf, "Preview: load error %c (as F1 Load)", '0' + (code & 0x0F));
        return buf;
    }
    return "Enter : Preview";
}

int kpissnd(const char *name)
{
    const char *end = memchr(name, 0, 20);

    return end && end - name >= 3 && !memcmp(end - 3, "SND", 3);
}

void kpasgst(ASG *a, uint8_t sound)
{
    a->sound = sound;
    a->state = ASG_WAITING;
}

int kpasgnoteon(ASG *a, int live, int seqrun, uint8_t note, uint8_t padreg, uint8_t bankreg)
{
    if (a->state != ASG_WAITING || !live || seqrun)
        return 0;

    a->note = note;
    a->pad = padreg & 0x0F;
    a->bank = (bankreg >> 4) & 3;
    a->state = ASG_TAKEN;
    return 1;
}

int kpasgvoiceblocked(const ASG *a, int live, int seqrun, uint8_t note)
{
    if (!live || seqrun)
        return 0;
    if (a->state == ASG_WAITING)
        return 1;
    return a->state == ASG_TAKEN && note == a->note;
}

int kpasgpoll(ASG *a, int onactions, int keypend, uint8_t *pgm, SNDFADES *sf,
              uint32_t length, int (*play)(int))
{
    uint8_t *n;
    unsigned i;

    if (a->state == ASG_IDLE)
        return 0;
    if (!onactions) {
        a->state = ASG_IDLE;
        return 0;
    }

    if (a->state == ASG_SHOWN) {
        if (keypend || (uint16_t)(ostick - a->tick) >= SHOW_TICKS) {
            a->state = ASG_IDLE;
            return 1;
        }
        return 0;
    }
    if (a->state != ASG_TAKEN)
        return 0;

    a->state = ASG_SHOWN;
    a->tick = ostick;
    i = (uint8_t)(a->note - NOTE_FIRST);
    if (i >= 64) {
        a->state = ASG_IDLE;
        return 1;
    }

    n = pgm + PGM_NOTES + i * NOTE_SIZE;
    if (n[0] != a->sound) {
        n[0] = a->sound;
        kppadtakessnd(sf, n, a->sound, length);
    }
    play((int8_t)a->sound);
    return 1;
}

const char *kpasgtitle(const ASG *a, char buf[40])
{
    switch (a->state) {
    case ASG_WAITING:
        return "HIT A PAD TO ASSIGN";
    case ASG_SHOWN:
        sprintf(buf, "ASSIGNED TO %c%02u  NOTE %02u", 'A' + a->bank,
                (a->pad + 1) % 100, a->note % 100);
        return buf;
    default:
        return "EDIT SOUND / ACTIONS";
    }
}

const char *kprecarmleft(int clean)
{
    return clean ? "------------ " : "============ ";
}

const char *kprecarmright(int clean)
{
    return clean ? " -----------" : " ===========";
}

int kpmainnav(int field, int key, int *nf)
{
    if (key == '!') {
        if (field <= 7)
            *nf = 18;
        else if (field == 19)
            *nf = 7;
        else if (field >= 12)
            *nf = field - 1;
        else
            return 0;
        return 1;
    }

    if (key == '^') {
        if (field == 19) {
            *nf = 4;
            return 1;
        }
        if (field >= 8 && field <= 11) {
            *nf = 18;
            return 1;
        }
    }
    return 0;
}

int kpmodekey(uint8_t k)
{
    static const uint8_t modes[9] = { 'M', 'L', 'F', 'G', 'O', 'H', 'E', 'N', 'D' };

    return memchr(modes, k, sizeof modes) != 0;
}

int kpfxnm(const char *src, const char cc[2], int (*exists)(const char *), char out[17])
{
    const char *s;
    unsigned n;
    int k, room;

    for (n = 1; n <= 999; n++) {
        room = n < 10 ? 12 : n < 100 ? 11 : 10;
        k = 0;
        for (s = src; *s && k < room; s++)
            out[k++] = *s == ' ' ? '_' : *s;
        while (k > 0 && out[k - 1] == '_')
            k--;
        sprintf(out + k, "_%c%c%u", cc[0], cc[1], n);
        if (!exists(out))
            return n;
    }
    return -1;
}

/* NAME_XX007 -> NAME_XX7, as the R55 names were written */
void kpr55nm(char *name)
{
    size_t n = strlen(name);
    char *e = name + n, *d, *s;
    int i;

    if (n < 6 || e[-6] != '_')
        return;
    for (i = 5; i >= 4; i--)
        if (e[-i] < 'A' || e[-i] > 'Z')
            return;
    for (i = 3; i >= 1; i--)
        if (e[-i] < '0' || e[-i] > '9')
            return;

    d = s = e - 3;
    if (*s == '0') {
        s++;
        if (*s == '0')
            s++;
    }
    memmove(d, s, strlen(s) + 1);
}

int kpresamplingidx(const uint8_t *list, int count, uint16_t shown)
{
    int i;

    for (i = 0; i < count; i++)
        if ((uint16_t)(DESC_BASE + list[i] * DESC_SIZE) == shown)
            return i;
    return -1;
}
