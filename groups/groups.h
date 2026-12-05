#ifndef ANCYTA_GROUPS_H
#define ANCYTA_GROUPS_H

#include <stdint.h>

#define NUM_GROUPS      16
#define NUM_VOICES      32
#define PADS_PER_BANK   16
#define NOTES_PER_PGM   64

#define NOTE_FIRST      35
#define NOTE_LAST       98

/* byte 7 of a note record: Akai cutoff note (35..98) or our group 1..16 */
#define REC_GROUP       7
#define GROUP_NONE      34

#define KEY_ENTER       13
#define KEY_ALL         0x78
#define KEY_CLEAR       0x79
#define KEY_UNDO        0x7A
#define KEY_BACK        0x75

enum { FOCUS_GROUP, FOCUS_BANK, FOCUS_PADS };
enum { ASK_NONE, ASK_REPLACE, ASK_ALL, ASK_CLEAR };
enum { GK_STAY, GK_BACK, GK_MAIN, GK_WAIT };

struct voice_owner {
    uint32_t program;
    uint8_t group;
};

struct groups_page {
    uint16_t group, bank, pad, focus;
    uint16_t ask;
    uint16_t digits, draft;
    int have_undo;
    uint32_t program;
    uint8_t undo[NOTES_PER_PGM];
};

uint32_t os_program_id(void);
uint8_t *os_note_record(uint32_t program, int note);
int os_pad_note(int pad);
int os_voice_active(int v);
void os_voice_release(int v);
int os_voice_alloc(int note, int group);
uint8_t os_last_pad(void);
uint8_t os_last_bank_reg(void);
int os_cache_valid(void);

void os_clear_frame(void);
void os_text(int x, int y, const char *s);
int os_char(int x, int y, char c);
int os_small_number(int x, int y, int v);
void os_outline(int x, int y, int w, int h);
void os_softkeys(const char *const k[4]);
void os_clear_line(int y);
void os_flush(void);

extern struct voice_owner group_owners[NUM_VOICES];

int groups_voice_on(int note, int group, int is_pad);
void groups_open(struct groups_page *g);
int groups_key(struct groups_page *g, int key);
void groups_draw(const struct groups_page *g);

#endif
