#include "lpf.h"

static const char *const applyname[6] = {
    "BANK A  ", "BANK B  ", "BANK C  ", "BANK D  ", "ALL PADS", "ALL PGMS"
};

/* filter fields 4..14 sit at these offsets back from the note record pointer */
static const int16_t paroff[6] = { -0x2FC, -0x2F4, -0x2FB, -0x2FA, -0x2F9, -0x2F8 };

void lpftitle(LPFPG *p)
{
    uint8_t pgm = ospgmnum() + 1;

    osfldnum(0, 0x18, "=========== Filter (Pgm:", &pgm, 1, 2);
    p->note = oscurnote();
    p->apply = p->note;
    osdrwat(0, 26, ") ============");
    osfldnum(5, 0, "Apply to:", &p->apply, NOTE_FIRST, AP_ALLPGMS);
    lpfaplshow(p);
}

void lpfaplshow(LPFPG *p)
{
    uint8_t a = p->apply;
    int n;

    if (a <= NOTE_LAST) {
        p->note = a;
        osdrwnum(5, 11, (int8_t)a);
        osdrwat(5, 15, "  ");
        return;
    }

    if (a <= AP_BANKD) {
        n = ospadnote((a - AP_BANKA) * 16);
        if (n >= NOTE_FIRST && n <= NOTE_LAST)
            p->note = n;
    }
    osdrwat(5, 9, applyname[a - AP_BANKA]);
}

int lpfparoff(int field)
{
    if (field < 4 || field > 14)
        return -1;
    return paroff[(field - 4) / 2];
}

static void setall(uint8_t *notes, int off, uint8_t v)
{
    int n;

    for (n = NOTE_FIRST; n <= NOTE_LAST; n++)
        notes[n * NOTE_REC + off] = v;
}

void lpfedit(const LPFPG *p, int field, uint8_t v)
{
    uint8_t *notes;
    int off = lpfparoff(field), pad, first, g, n;

    if (off < 0 || p->apply <= NOTE_LAST)
        return;

    if (p->apply == AP_ALLPGMS) {
        for (g = 0; g < PROGRAMS; g++) {
            notes = ospgmnotes(g);
            if (notes)
                setall(notes, off, v);
        }
        return;
    }

    notes = oscurpgmnotes();
    if (p->apply == AP_ALLPADS) {
        setall(notes, off, v);
        return;
    }

    first = (p->apply - AP_BANKA) * 16;
    for (pad = first; pad < first + 16; pad++) {
        n = ospadnote(pad);
        if (n >= NOTE_FIRST && n <= NOTE_LAST)
            notes[n * NOTE_REC + off] = v;
    }
}
