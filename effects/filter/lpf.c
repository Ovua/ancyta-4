#include "lpf.h"

static const char *const APPLY[6] = {"BANK A  ", "BANK B  ", "BANK C  ", "BANK D  ", "ALL PADS", "ALL PGMS"};
static const int16_t OFF[6] = {-0x2FC, -0x2F4, -0x2FB, -0x2FA, -0x2F9, -0x2F8};

void lpf_title(lpf_page_t *p)
{
    uint8_t pgm = (uint8_t)(os_program_number() + 1);
    os_field_number(0, 0x18, "=========== Filter (Pgm:", &pgm, 1, 2);
    p->note = os_current_note();
    p->apply = p->note;
    os_draw_at(0, 26, ") ============");
    os_field_number(5, 0, "Apply to:", &p->apply, NOTE_FIRST, AP_ALL_PGMS);
    lpf_apply_show(p);
}

void lpf_apply_show(lpf_page_t *p)
{
    uint8_t a = p->apply;
    if (a <= 98) {
        p->note = a;
        os_draw_number(5, 11, (int8_t)a);
        os_draw_at(5, 15, "  ");
        return;
    }
    if (a <= AP_BANK_D) {
        int n = os_pad_note((a - AP_BANK_A) << 4);
        if (n >= NOTE_FIRST && n <= NOTE_LAST) p->note = (uint8_t)n;
    }
    os_draw_at(5, 9, APPLY[a - AP_BANK_A]);
}

int lpf_param_offset(int field)
{
    if (field < 4 || field > 14) return -1;
    return OFF[(field - 4) >> 1];
}

static void all_notes(uint8_t *notes, int off, uint8_t v)
{
    for (int n = 0; n < 64; n++) notes[(NOTE_FIRST + n) * NOTE_REC + off] = v;
}

void lpf_edit(const lpf_page_t *p, int field, uint8_t v)
{
    int off = lpf_param_offset(field);
    if (off < 0 || p->apply <= 98) return;
    switch (p->apply) {
    case AP_ALL_PGMS:
        for (int g = 0; g < PROGRAMS; g++) {
            uint8_t *n = os_program_notes(g);
            if (n) all_notes(n, off, v);
        }
        break;
    case AP_ALL_PADS:
        all_notes(os_current_program_notes(), off, v);
        break;
    default: {
        uint8_t *notes = os_current_program_notes();
        int first = (p->apply - AP_BANK_A) << 4;
        for (int pad = first; pad < first + 16; pad++) {
            int n = os_pad_note(pad);
            if (n >= NOTE_FIRST && n <= NOTE_LAST) notes[n * NOTE_REC + off] = v;
        }
    }
    }
}
