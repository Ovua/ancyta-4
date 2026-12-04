#include "groups.h"

voice_owner_t group_owners[VOICES];

static const char *const SOFT[4] = {"ALL", "CLEAR", "UNDO", "BACK"};

int groups_voice_on(int note, int group, int is_pad)
{
    int valid = os_cache_valid();
    uint32_t prog = os_program_id();
    if (valid && is_pad && group >= 1 && group <= GROUPS)
        for (int v = 0; v < VOICES; v++)
            if (os_voice_active(v) && group_owners[v].program == prog && group_owners[v].group == group) os_voice_release(v);
    int v = os_voice_alloc(note, group);
    if (v >= 0 && v < VOICES && valid) {
        group_owners[v].program = prog;
        group_owners[v].group = (uint8_t)(group >= 1 && group <= GROUPS ? group : 0);
    }
    return v;
}

static uint8_t *pad_record(const groups_page_t *g, int pad)
{
    int n = os_pad_note(pad);
    if (n < NOTE_FIRST || n > NOTE_LAST) return 0;
    return os_note_record(g->program, n);
}

static uint8_t *selected(const groups_page_t *g)
{
    return pad_record(g, (g->bank << 4) + g->pad);
}

static void snapshot(groups_page_t *g)
{
    for (int i = 0; i < 64; i++) g->snapshot[i] = os_note_record(g->program, NOTE_FIRST + i)[REC_GROUP];
    g->undo = 1;
}

void groups_open(groups_page_t *g)
{
    g->group = 1;
    g->bank = g->pad = g->focus = g->confirm = g->undo = g->digits = 0;
    g->program = os_program_id();
}

static void set_selected(groups_page_t *g, int toggle)
{
    snapshot(g);
    uint8_t *r = selected(g);
    if (!r) return;
    uint8_t v = (uint8_t)g->group;
    if (toggle && r[REC_GROUP] == v) v = GROUP_NONE;
    r[REC_GROUP] = v;
}

static void fill_bank(groups_page_t *g)
{
    g->confirm = GC_NONE;
    snapshot(g);
    for (int i = 0; i < 16; i++) {
        uint8_t *r = pad_record(g, (g->bank << 4) + i);
        if (r) r[REC_GROUP] = (uint8_t)g->group;
    }
}

static void clear_group(groups_page_t *g)
{
    g->confirm = GC_NONE;
    snapshot(g);
    for (int n = NOTE_FIRST; n <= NOTE_LAST; n++) {
        uint8_t *r = os_note_record(g->program, n);
        if (r[REC_GROUP] == g->group) r[REC_GROUP] = GROUP_NONE;
    }
}

static int move_pad(groups_page_t *g, int d)
{
    int p = (int)g->pad + d;
    if (p < 0 || p > 15) return GK_WAIT;
    g->pad = (uint16_t)p;
    return GK_STAY;
}

int groups_key(groups_page_t *g, int k)
{
    if (k == 'h' || k == 'H' || k == 'P' || k == 'N') return GK_WAIT;
    if (k == 'M') {
        g->digits = 0;
        return GK_MAIN;
    }
    if (k == 0x75 || os_program_id() != g->program) {
        if (g->confirm) {
            g->confirm = GC_NONE;
            return GK_STAY;
        }
        g->digits = 0;
        return GK_BACK;
    }
    if (!g->program) return GK_WAIT;
    if (g->confirm) {
        if (k != 13) return GK_WAIT;
        if (g->confirm == GC_ALL) fill_bank(g);
        else if (g->confirm == GC_CLEAR) clear_group(g);
        else {
            g->confirm = GC_NONE;
            set_selected(g, 0);
        }
        return GK_STAY;
    }
    switch (k) {
    case 'D':
        g->pad = os_last_pad() & 15;
        g->bank = (os_last_bank_reg() >> 4) & 3;
        g->focus = GF_PADS;
        return GK_STAY;
    case 0x78:
        g->confirm = GC_ALL;
        for (int i = 0; i < 16; i++) {
            uint8_t *r = pad_record(g, (g->bank << 4) + i);
            if (!r) return GK_WAIT;
            if (r[REC_GROUP] >= NOTE_FIRST) return GK_STAY;
        }
        fill_bank(g);
        return GK_STAY;
    case 0x79:
        g->confirm = GC_CLEAR;
        return GK_STAY;
    case 0x7A:
        if (!g->undo) return GK_WAIT;
        for (int i = 0; i < 64; i++) os_note_record(g->program, NOTE_FIRST + i)[REC_GROUP] = g->snapshot[i];
        g->undo = 0;
        return GK_STAY;
    case 13: {
        if (g->digits) {
            g->digits = 0;
            return GK_STAY;
        }
        uint8_t *r = selected(g);
        if (!r) return GK_WAIT;
        if (r[REC_GROUP] >= NOTE_FIRST) {
            g->confirm = GC_REPLACE;
            return GK_STAY;
        }
        set_selected(g, 1);
        return GK_STAY;
    }
    case '>': case '<':
        g->digits = 0;
        if (g->focus == GF_PADS) return move_pad(g, k == '>' ? 1 : -1);
        g->focus = GF_GROUP;
        return GK_STAY;
    case '^':
        g->digits = 0;
        if (g->focus != GF_PADS) return GK_WAIT;
        if (g->pad >= 12) {
            g->focus = GF_GROUP;
            return GK_STAY;
        }
        return move_pad(g, 4);
    case '!':
        g->digits = 0;
        if (g->focus == GF_PADS) return move_pad(g, -4);
        g->focus = GF_PADS;
        g->pad = 12;
        return GK_STAY;
    case '+': case 0x1C: case 0xF1:
    case '-': case 0x1D: case 0xF2: {
        int d = (k == '+' || k == 0x1C || k == 0xF1) ? 1 : -1;
        g->digits = 0;
        uint16_t *f = g->focus == GF_BANK ? &g->bank : &g->group;
        int lo = g->focus == GF_BANK ? 0 : 1, hi = g->focus == GF_BANK ? 3 : GROUPS;
        int v = (int)*f + d;
        if (v < lo || v > hi) return GK_WAIT;
        *f = (uint16_t)v;
        return GK_STAY;
    }
    }
    if (k < '0' || k > '9' || g->focus != GF_GROUP || g->digits >= 2) return GK_WAIT;
    g->draft = (uint16_t)((g->digits ? g->draft * 10 : 0) + (k - '0'));
    g->digits++;
    if (g->draft < 1 || g->draft > GROUPS) return GK_WAIT;
    g->group = g->draft;
    return GK_STAY;
}

void groups_draw(const groups_page_t *g)
{
    os_clear_frame();
    os_text(2, 1, "MUTE GROUPS");
    os_text(108, 1, "GROUP:");
    os_small_number(144, 1, g->group);
    os_text(192, 1, "BANK:");
    os_char(222, 1, (char)('A' + g->bank));
    os_text(2, 9, "PAD: PLAY/SELECT  ENTER: MEMBER");
    if (g->program) {
        for (int i = 0; i < 16; i++) {
            int x = (i & 3) * 60 + 4, y = (i >> 2) * 8 + 18;
            int pad = (i & 3) + 12 - (i & 12);
            int cx = os_small_number(x, y, (g->bank << 4) + pad + 1);
            cx = os_char(cx, y, ':');
            uint8_t *r = pad_record(g, (g->bank << 4) + pad);
            int v = r && r[REC_GROUP] <= GROUPS ? r[REC_GROUP] : 0;
            os_small_number(cx, y, v);
            if (g->focus == GF_PADS && pad == g->pad) os_outline(x - 1, y - 1, 46, 9);
        }
        if (g->focus != GF_PADS) {
            if (g->focus == GF_GROUP) os_outline(143, 0, 14, 9);
            else os_outline(221, 0, 8, 9);
        }
    }
    os_softkeys(SOFT);
    if (g->confirm) {
        os_clear_line(9);
        os_text(2, 9, g->confirm == GC_CLEAR ? "CLEAR GROUP? ENTER:YES F4:NO" : "REPLACE CUTOFF 1? ENTER:YES F4:NO");
    }
    os_flush();
}
