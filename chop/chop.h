#ifndef ANCYTA_CHOP_H
#define ANCYTA_CHOP_H

#include <stdint.h>

#define MAX_SLICES      64
#define MIN_SLICE       441             /* 10 ms at 44.1 kHz */
#define PLOT_COLUMNS    236
#define COPY_CHUNK      0x2400
#define NOTE_FIRST      35
#define NOTE_LAST       98

#define KEY_ENTER       13
#define KEY_F1          0x78
#define KEY_F2          0x79
#define KEY_F3          0x7A
#define KEY_F4          0x75

enum chopmsg {
    MSG_NONE, MSG_BAD_REGIONS, MSG_BAD_PADS, MSG_BUSY, MSG_NO_SLOTS,
    MSG_NO_RAM, MSG_NO_NAMES, MSG_CANCELLED, MSG_GAP_LIMIT
};

enum chopview { V_REVIEW, V_TYPE, V_EDGE, V_ASSIGN, V_LAZY };
enum chopmode { M_REGIONS, M_BPM, M_LAZY, M_MANUAL, M_TRANSIENT };

/* what the caller does after a key */
enum { R_REDRAW, R_IGNORE, R_MAIN, R_LEAVE, R_SOUNDS, R_MANUAL_ASSIGN, R_NO_REDRAW };

enum chopfield {
    F_MODE, F_COUNT, F_DIV, F_BANK, F_PAD, F_SLICE, F_PITCH, F_BARS, F_GAP
};

struct wview {
    uint32_t start, end, length;
    int stereo, count, status, lcderr;
    uint16_t desc;
    uint8_t peaks[2 * PLOT_COLUMNS + 4];
    uint32_t base;
    uint16_t digits, draft, field, group;
    uint16_t zoommode, zoom, pending, playv, page;
    uint32_t viewst, viewlen;
};

struct chop {
    struct wview *w;

    uint32_t cut[MAX_SLICES + 1];
    uint16_t parts, selected;
    uint32_t point;

    uint16_t mode, view, field, confirm;
    uint16_t bank, pad;
    uint16_t bars, beats, div;
    uint16_t target, sense, gap, limit;
    uint32_t minfrm;
    int16_t tune;
    int edge;

    uint8_t ids[MAX_SLICES], notes[MAX_SLICES];
    uint16_t made, serial;
    char name[17];
    uint32_t prog;

    int previewing, lazyrun, redetect, assignone, locked, aborted;
    int progmode;
    enum chopmsg msg;
    const char *text;
};

extern const char *const chopmsgs[];
extern const char *const zoomlbl[9];

int padnote(int pad);
uint8_t lastpad(void);
uint8_t lastbank(void);
uint32_t curpgm(void);
uint8_t *pgmsnd(uint32_t prog, int note);

int seqbusy(void);
int xportbusy(void);
int seqlocked(void);
void seqlock(int on);
int vbusy(void);
void vstopall(void);
int vownfree(void);
int dspgrab(void);
int dsptry(void);
void dsprel(void);
void vrestore(void);

void sflush(void);
int freeslots(void);
uint32_t freesamps(void);
int salloc(const char *name, uint32_t frames, int stereo);
int sfree(int id);
int snamefree(const char *name);
uint16_t sdesc(int id);
uint16_t did(uint16_t desc);
const char *dname(uint16_t desc);
uint32_t dbase(uint16_t desc);
uint16_t dloopvol(uint16_t desc);
void dwindow(uint16_t desc, uint8_t *tune, uint32_t *start, uint32_t *end, int write);
void sset(int id, uint16_t loopvol, uint8_t tune, uint32_t end);
void defmark(int id);
void smpcopy(uint32_t src, uint32_t dst, uint16_t frames);
void smpzero(uint32_t dst, uint16_t frames);
void preview(int id);

int keyready(void);
int keyread(void);
uint16_t wheelclk(void);
void loaddraw(struct chop *c);
int warmall(struct chop *c);
int massign(struct chop *c);
void massigndraw(struct chop *c);
unsigned massigncnt(struct chop *c);

void wchanged(struct wview *w);
void wpadgate(struct wview *w, int on);
void wcommitnum(struct wview *w);
void wrebuild(struct wview *w);
void wload(struct wview *w);
int wcol(const struct wview *w, uint32_t frame);
void wcenter(struct wview *w, uint32_t frame);
uint32_t wcompose(struct wview *w, uint32_t frame);
uint32_t wwheel(uint16_t clicks);
int wvoicepos(struct wview *w, int voice, uint32_t *pos);
void wfitedge(struct chop *c);
int wedgefld(struct chop *c);
int wedgemove(struct chop *c, int key);
void wcommitedge(struct chop *c);
void wfollow(struct chop *c);
uint32_t wedgerng(struct chop *c);
int wpitchadj(struct chop *c, int d);
int wpitchdig(struct chop *c, int key);
void wpitchok(struct chop *c);
void wpitchdraw(struct chop *c);
uint8_t wtune(const struct chop *c);

void wclr(void);
void wclrw(int first, int count);
int wtext(int x, int y, const char *s);
int wchr(int x, int y, char ch);
int wnum(int x, int y, unsigned v);
int wint(int x, int y, unsigned v);
void wbox(int x, int y, int w, int h);
void winv(int x, int y, int w, int h);
void wkeys(const char *const k[4]);
void wdraw(struct wview *w);
void wflush(void);
void wdur(struct chop *c);
int wpitchtxt(int x, int y, int16_t tune);
int wpitchw(int16_t tune);

int chopsplit(struct chop *c);
int checksizes(struct chop *c, uint32_t *total);
int pickpads(struct chop *c);
int chopmake(struct chop *c);
uint32_t colframe(const struct chop *c, unsigned col);
void fittrans(struct chop *c);

void chopopen(struct chop *c);
int chopkey(struct chop *c, int key);
void chopstop(struct chop *c);
int chopplay(struct chop *c);
int choppoll(struct chop *c);
void chopdetect(struct chop *c);
void chopdraw(struct chop *c);

#endif
