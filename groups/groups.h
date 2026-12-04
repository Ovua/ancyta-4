#ifndef ANCYTA_GROUPS_H
#define ANCYTA_GROUPS_H
#include <stdint.h>

#define GROUPS 16
#define VOICES 32
#define NOTE_FIRST 35
#define NOTE_LAST 98
#define GROUP_NONE 34
#define REC_GROUP 7

enum { GF_GROUP, GF_BANK, GF_PADS };
enum { GC_NONE, GC_REPLACE, GC_ALL, GC_CLEAR };
enum { GK_STAY, GK_BACK, GK_MAIN, GK_WAIT };

typedef struct {
    uint32_t program;
    uint8_t group;
} voice_owner_t;

typedef struct {
    uint16_t group, bank, pad, focus, confirm, undo, digits, draft;
    uint32_t program;
    uint8_t snapshot[64];
} groups_page_t;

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

extern voice_owner_t group_owners[VOICES];

int groups_voice_on(int note, int group, int is_pad);
void groups_open(groups_page_t *g);
int groups_key(groups_page_t *g, int key);
void groups_draw(const groups_page_t *g);

#endif
