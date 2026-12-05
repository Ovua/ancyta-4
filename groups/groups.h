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

struct vowner {
    uint32_t program;
    uint8_t group;
};

struct grppage {
    uint16_t group, bank, pad, focus;
    uint16_t ask;
    uint16_t digits, draft;
    int hasundo;
    uint32_t program;
    uint8_t undo[NOTES_PER_PGM];
};

uint32_t curpgm(void);
uint8_t *noterec(uint32_t program, int note);
int padnote(int pad);
int vactive(int v);
void vrelease(int v);
int vgrab(int note, int group);
uint8_t lastpad(void);
uint8_t lastbank(void);
int cacheok(void);

void oclr(void);
void otext(int x, int y, const char *s);
int ochr(int x, int y, char c);
int onum(int x, int y, int v);
void obox(int x, int y, int w, int h);
void okeys(const char *const k[4]);
void oclrline(int y);
void oflush(void);

extern struct vowner vowners[NUM_VOICES];

int grpvoice(int note, int group, int ispad);
void grpopen(struct grppage *g);
int grpkey(struct grppage *g, int key);
void grpdraw(const struct grppage *g);

#endif
