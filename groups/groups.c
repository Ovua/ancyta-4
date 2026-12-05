#include "groups.h"

struct vowner vowners[NUM_VOICES];

static const char *const softkeys[4] = { "ALL", "CLEAR", "UNDO", "BACK" };

int grpvoice(int note, int group, int ispad)
{
    int ok = cacheok();
    uint32_t pgm = curpgm();
    int ingrp = group >= 1 && group <= NUM_GROUPS;
    int v;

    if (ok && ispad && ingrp) {
        for (v = 0; v < NUM_VOICES; v++) {
            if (vactive(v) && vowners[v].program == pgm
                && vowners[v].group == group)
                vrelease(v);
        }
    }

    v = vgrab(note, group);
    if (ok && v >= 0 && v < NUM_VOICES) {
        vowners[v].program = pgm;
        vowners[v].group = ingrp ? group : 0;
    }
    return v;
}

static uint8_t *padrec(const struct grppage *g, int pad)
{
    int note = padnote(pad);

    if (note < NOTE_FIRST || note > NOTE_LAST)
        return 0;
    return noterec(g->program, note);
}

static void saveundo(struct grppage *g)
{
    int i;

    for (i = 0; i < NOTES_PER_PGM; i++)
        g->undo[i] = noterec(g->program, NOTE_FIRST + i)[REC_GROUP];
    g->hasundo = 1;
}

void grpopen(struct grppage *g)
{
    g->group = 1;
    g->bank = 0;
    g->pad = 0;
    g->focus = FOCUS_GROUP;
    g->ask = ASK_NONE;
    g->hasundo = 0;
    g->digits = 0;
    g->program = curpgm();
}

static int onenter(struct grppage *g)
{
    uint8_t *rec;

    if (g->digits) {
        g->digits = 0;
        return GK_STAY;
    }
    rec = padrec(g, g->bank * PADS_PER_BANK + g->pad);
    if (!rec)
        return GK_WAIT;
    if (rec[REC_GROUP] >= NOTE_FIRST) {
        g->ask = ASK_REPLACE;
        return GK_STAY;
    }
    saveundo(g);
    rec[REC_GROUP] = rec[REC_GROUP] == g->group ? GROUP_NONE : g->group;
    return GK_STAY;
}

static int answer(struct grppage *g, int key)
{
    int ask = g->ask, i;
    uint8_t *rec;

    if (key != KEY_ENTER)
        return GK_WAIT;

    g->ask = ASK_NONE;
    saveundo(g);

    if (ask == ASK_REPLACE) {
        rec = padrec(g, g->bank * PADS_PER_BANK + g->pad);
        if (rec)
            rec[REC_GROUP] = g->group;
    } else if (ask == ASK_ALL) {
        for (i = 0; i < PADS_PER_BANK; i++) {
            rec = padrec(g, g->bank * PADS_PER_BANK + i);
            if (rec)
                rec[REC_GROUP] = g->group;
        }
    } else {
        for (i = NOTE_FIRST; i <= NOTE_LAST; i++) {
            rec = noterec(g->program, i);
            if (rec[REC_GROUP] == g->group)
                rec[REC_GROUP] = GROUP_NONE;
        }
    }
    return GK_STAY;
}

static int askall(struct grppage *g)
{
    int i;

    g->ask = ASK_ALL;
    for (i = 0; i < PADS_PER_BANK; i++) {
        uint8_t *rec = padrec(g, g->bank * PADS_PER_BANK + i);
        if (!rec)
            return GK_WAIT;
        if (rec[REC_GROUP] >= NOTE_FIRST)
            return GK_STAY;
    }
    return answer(g, KEY_ENTER);
}

static int steppad(struct grppage *g, int d)
{
    int p = g->pad + d;

    if (p < 0 || p >= PADS_PER_BANK)
        return GK_WAIT;
    g->pad = p;
    return GK_STAY;
}

static int chgval(struct grppage *g, int d)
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

int grpkey(struct grppage *g, int key)
{
    int i;

    switch (key) {
    case 'h': case 'H': case 'P': case 'N':
        return GK_WAIT;
    case 'M':
        g->digits = 0;
        return GK_MAIN;
    }

    if (key == KEY_BACK || curpgm() != g->program) {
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
        g->pad = lastpad() & 15;
        g->bank = (lastbank() >> 4) & 3;
        g->focus = FOCUS_PADS;
        return GK_STAY;
    case KEY_ALL:
        return askall(g);
    case KEY_CLEAR:
        g->ask = ASK_CLEAR;
        return GK_STAY;
    case KEY_UNDO:
        if (!g->hasundo)
            return GK_WAIT;
        for (i = 0; i < NOTES_PER_PGM; i++)
            noterec(g->program, NOTE_FIRST + i)[REC_GROUP] = g->undo[i];
        g->hasundo = 0;
        return GK_STAY;
    case KEY_ENTER:
        return onenter(g);
    case '<':
    case '>':
        g->digits = 0;
        if (g->focus == FOCUS_PADS)
            return steppad(g, key == '>' ? 1 : -1);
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
        return steppad(g, 4);
    case '!':
        g->digits = 0;
        if (g->focus == FOCUS_PADS)
            return steppad(g, -4);
        g->focus = FOCUS_PADS;
        g->pad = 12;
        return GK_STAY;
    case '+': case 0x1C: case 0xF1:
        return chgval(g, 1);
    case '-': case 0x1D: case 0xF2:
        return chgval(g, -1);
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

void grpdraw(const struct grppage *g)
{
    int i, x, y, pad, val;
    uint8_t *rec;

    oclr();
    otext(2, 1, "MUTE GROUPS");
    otext(108, 1, "GROUP:");
    onum(144, 1, g->group);
    otext(192, 1, "BANK:");
    ochr(222, 1, 'A' + g->bank);
    otext(2, 9, "PAD: PLAY/SELECT  ENTER: MEMBER");

    if (g->program) {
        /* top row of the grid is pads 13-16, like the panel */
        for (i = 0; i < PADS_PER_BANK; i++) {
            x = (i % 4) * 60 + 4;
            y = (i / 4) * 8 + 18;
            pad = 12 - (i / 4) * 4 + i % 4;

            x = onum(x, y, g->bank * PADS_PER_BANK + pad + 1);
            x = ochr(x, y, ':');
            rec = padrec(g, g->bank * PADS_PER_BANK + pad);
            val = (rec && rec[REC_GROUP] <= NUM_GROUPS) ? rec[REC_GROUP] : 0;
            onum(x, y, val);

            if (g->focus == FOCUS_PADS && pad == g->pad)
                obox((i % 4) * 60 + 3, y - 1, 46, 9);
        }
        if (g->focus == FOCUS_GROUP)
            obox(143, 0, 14, 9);
        else if (g->focus == FOCUS_BANK)
            obox(221, 0, 8, 9);
    }

    okeys(softkeys);
    if (g->ask) {
        oclrline(9);
        if (g->ask == ASK_CLEAR)
            otext(2, 9, "CLEAR GROUP? ENTER:YES F4:NO");
        else
            otext(2, 9, "REPLACE CUTOFF 1? ENTER:YES F4:NO");
    }
    oflush();
}
