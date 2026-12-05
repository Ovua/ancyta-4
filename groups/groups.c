#include "groups.h"

struct voice_owner group_owners[NUM_VOICES];

static const char *const softkeys[4] = { "ALL", "CLEAR", "UNDO", "BACK" };

int groups_voice_on(int note, int group, int is_pad)
{
    int cache_ok = os_cache_valid();
    uint32_t pgm = os_program_id();
    int in_group = group >= 1 && group <= NUM_GROUPS;
    int v;

    if (cache_ok && is_pad && in_group) {
        for (v = 0; v < NUM_VOICES; v++) {
            if (os_voice_active(v) && group_owners[v].program == pgm
                && group_owners[v].group == group)
                os_voice_release(v);
        }
    }

    v = os_voice_alloc(note, group);
    if (cache_ok && v >= 0 && v < NUM_VOICES) {
        group_owners[v].program = pgm;
        group_owners[v].group = in_group ? group : 0;
    }
    return v;
}

static uint8_t *pad_record(const struct groups_page *g, int pad)
{
    int note = os_pad_note(pad);

    if (note < NOTE_FIRST || note > NOTE_LAST)
        return 0;
    return os_note_record(g->program, note);
}

static void save_undo(struct groups_page *g)
{
    int i;

    for (i = 0; i < NOTES_PER_PGM; i++)
        g->undo[i] = os_note_record(g->program, NOTE_FIRST + i)[REC_GROUP];
    g->have_undo = 1;
}

void groups_open(struct groups_page *g)
{
    g->group = 1;
    g->bank = 0;
    g->pad = 0;
    g->focus = FOCUS_GROUP;
    g->ask = ASK_NONE;
    g->have_undo = 0;
    g->digits = 0;
    g->program = os_program_id();
}

static int on_enter(struct groups_page *g)
{
    uint8_t *rec;

    if (g->digits) {
        g->digits = 0;
        return GK_STAY;
    }
    rec = pad_record(g, g->bank * PADS_PER_BANK + g->pad);
    if (!rec)
        return GK_WAIT;
    if (rec[REC_GROUP] >= NOTE_FIRST) {
        g->ask = ASK_REPLACE;
        return GK_STAY;
    }
    save_undo(g);
    rec[REC_GROUP] = rec[REC_GROUP] == g->group ? GROUP_NONE : g->group;
    return GK_STAY;
}

static int answer(struct groups_page *g, int key)
{
    int ask = g->ask, i;
    uint8_t *rec;

    if (key != KEY_ENTER)
        return GK_WAIT;

    g->ask = ASK_NONE;
    save_undo(g);

    if (ask == ASK_REPLACE) {
        rec = pad_record(g, g->bank * PADS_PER_BANK + g->pad);
        if (rec)
            rec[REC_GROUP] = g->group;
    } else if (ask == ASK_ALL) {
        for (i = 0; i < PADS_PER_BANK; i++) {
            rec = pad_record(g, g->bank * PADS_PER_BANK + i);
            if (rec)
                rec[REC_GROUP] = g->group;
        }
    } else {
        for (i = NOTE_FIRST; i <= NOTE_LAST; i++) {
            rec = os_note_record(g->program, i);
            if (rec[REC_GROUP] == g->group)
                rec[REC_GROUP] = GROUP_NONE;
        }
    }
    return GK_STAY;
}

static int ask_all(struct groups_page *g)
{
    int i;

    g->ask = ASK_ALL;
    for (i = 0; i < PADS_PER_BANK; i++) {
        uint8_t *rec = pad_record(g, g->bank * PADS_PER_BANK + i);
        if (!rec)
            return GK_WAIT;
        if (rec[REC_GROUP] >= NOTE_FIRST)
            return GK_STAY;
    }
    return answer(g, KEY_ENTER);
}

static int step_pad(struct groups_page *g, int d)
{
    int p = g->pad + d;

    if (p < 0 || p >= PADS_PER_BANK)
        return GK_WAIT;
    g->pad = p;
    return GK_STAY;
}

static int change_value(struct groups_page *g, int d)
{
    int v;

    g->digits = 0;
    if (g->focus == FOCUS_BANK) {
        v = g->bank + d;
        if (v < 0 || v > 3)
            return GK_WAIT;
        g->bank = v;
    } else {
        v = g->group + d;
        if (v < 1 || v > NUM_GROUPS)
            return GK_WAIT;
        g->group = v;
    }
    return GK_STAY;
}

int groups_key(struct groups_page *g, int key)
{
    int i;

    switch (key) {
    case 'h': case 'H': case 'P': case 'N':
        return GK_WAIT;
    case 'M':
        g->digits = 0;
        return GK_MAIN;
    }

    if (key == KEY_BACK || os_program_id() != g->program) {
        if (g->ask) {
            g->ask = ASK_NONE;
            return GK_STAY;
        }
        g->digits = 0;
        return GK_BACK;
    }
    if (!g->program)
        return GK_WAIT;
    if (g->ask)
        return answer(g, key);

    switch (key) {
    case 'D':
        g->pad = os_last_pad() & 15;
        g->bank = (os_last_bank_reg() >> 4) & 3;
        g->focus = FOCUS_PADS;
        return GK_STAY;
    case KEY_ALL:
        return ask_all(g);
    case KEY_CLEAR:
        g->ask = ASK_CLEAR;
        return GK_STAY;
    case KEY_UNDO:
        if (!g->have_undo)
            return GK_WAIT;
        for (i = 0; i < NOTES_PER_PGM; i++)
            os_note_record(g->program, NOTE_FIRST + i)[REC_GROUP] = g->undo[i];
        g->have_undo = 0;
        return GK_STAY;
    case KEY_ENTER:
        return on_enter(g);
    case '<':
    case '>':
        g->digits = 0;
        if (g->focus == FOCUS_PADS)
            return step_pad(g, key == '>' ? 1 : -1);
        g->focus = FOCUS_GROUP;
        return GK_STAY;
    case '^':
        g->digits = 0;
        if (g->focus != FOCUS_PADS)
            return GK_WAIT;
        if (g->pad >= 12) {
            g->focus = FOCUS_GROUP;
            return GK_STAY;
        }
        return step_pad(g, 4);
    case '!':
        g->digits = 0;
        if (g->focus == FOCUS_PADS)
            return step_pad(g, -4);
        g->focus = FOCUS_PADS;
        g->pad = 12;
        return GK_STAY;
    case '+': case 0x1C: case 0xF1:
        return change_value(g, 1);
    case '-': case 0x1D: case 0xF2:
        return change_value(g, -1);
    }

    if (key < '0' || key > '9' || g->focus != FOCUS_GROUP || g->digits >= 2)
        return GK_WAIT;

    /* same as R55: a bad number leaves the group alone until the next key */
    g->draft = (g->digits ? g->draft * 10 : 0) + (key - '0');
    g->digits++;
    if (g->draft < 1 || g->draft > NUM_GROUPS)
        return GK_WAIT;
    g->group = g->draft;
    return GK_STAY;
}

void groups_draw(const struct groups_page *g)
{
    int i, x, y, pad, val;
    uint8_t *rec;

    os_clear_frame();
    os_text(2, 1, "MUTE GROUPS");
    os_text(108, 1, "GROUP:");
    os_small_number(144, 1, g->group);
    os_text(192, 1, "BANK:");
    os_char(222, 1, 'A' + g->bank);
    os_text(2, 9, "PAD: PLAY/SELECT  ENTER: MEMBER");

    if (g->program) {
        /* top row of the grid is pads 13-16, like the panel */
        for (i = 0; i < PADS_PER_BANK; i++) {
            x = (i % 4) * 60 + 4;
            y = (i / 4) * 8 + 18;
            pad = 12 - (i / 4) * 4 + i % 4;

            x = os_small_number(x, y, g->bank * PADS_PER_BANK + pad + 1);
            x = os_char(x, y, ':');
            rec = pad_record(g, g->bank * PADS_PER_BANK + pad);
            val = (rec && rec[REC_GROUP] <= NUM_GROUPS) ? rec[REC_GROUP] : 0;
            os_small_number(x, y, val);

            if (g->focus == FOCUS_PADS && pad == g->pad)
                os_outline((i % 4) * 60 + 3, y - 1, 46, 9);
        }
        if (g->focus == FOCUS_GROUP)
            os_outline(143, 0, 14, 9);
        else if (g->focus == FOCUS_BANK)
            os_outline(221, 0, 8, 9);
    }

    os_softkeys(softkeys);
    if (g->ask) {
        os_clear_line(9);
        if (g->ask == ASK_CLEAR)
            os_text(2, 9, "CLEAR GROUP? ENTER:YES F4:NO");
        else
            os_text(2, 9, "REPLACE CUTOFF 1? ENTER:YES F4:NO");
    }
    os_flush();
}
