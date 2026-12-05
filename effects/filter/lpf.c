#include "lpf.h"

static const char *const APPLY[6] = {"BANK A  ", "BANK B  ", "BANK C  ", "BANK D  ", "ALL PADS", "ALL PGMS"};
static const int16_t OFF[6] = {-0x2FC, -0x2F4, -0x2FB, -0x2FA, -0x2F9, -0x2F8};

void lpftitle(LPFPG *p)
{
    uint8_t pgm = (uint8_t)(ospgmnum() + 1);
    osfldnum(0, 0x18, "=========== Filter (Pgm:", &pgm, 1, 2);
    p->note = oscurnote();
    p->apply = p->note;
    osdrwat(0, 26, ") ============");
    osfldnum(5, 0, "Apply to:", &p->apply, NOTE_FIRST, AP_ALL_PGMS);
    lpfaplshow(p);
}

void lpfaplshow(LPFPG *p)
{
    uint8_t a = p->apply;
    if (a <= 98) {
        p->note = a;
        osdrwnum(5, 11, (int8_t)a);
        osdrwat(5, 15, "  ");
        return;
    }
    if (a <= AP_BANK_D) {
        int n = ospadnote((a - AP_BANK_A) << 4);
        if (n >= NOTE_FIRST && n <= NOTE_LAST) p->note = (uint8_t)n;
    }
    osdrwat(5, 9, APPLY[a - AP_BANK_A]);
}

int lpfparoff(int field)
{
    if (field < 4 || field > 14) return -1;
    return OFF[(field - 4) >> 1];
}

static void allnotes(uint8_t *notes, int off, uint8_t v)
{
    for (int n = 0; n < 64; n++) notes[(NOTE_FIRST + n) * NOTE_REC + off] = v;
}

void lpfedit(const LPFPG *p, int field, uint8_t v)
{
    int off = lpfparoff(field);
    if (off < 0 || p->apply <= 98) return;
    switch (p->apply) {
    case AP_ALL_PGMS:
        for (int g = 0; g < PROGRAMS; g++) {
            uint8_t *n = ospgmnotes(g);
            if (n) allnotes(n, off, v);
        }
        break;
    case AP_ALL_PADS:
        allnotes(oscurpgmnotes(), off, v);
        break;
    default: {
        uint8_t *notes = oscurpgmnotes();
        int first = (p->apply - AP_BANK_A) << 4;
        for (int pad = first; pad < first + 16; pad++) {
            int n = ospadnote(pad);
            if (n >= NOTE_FIRST && n <= NOTE_LAST) notes[n * NOTE_REC + off] = v;
        }
    }
    }
}
