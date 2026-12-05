#ifndef ANCYTA_EDITOR_H
#define ANCYTA_EDITOR_H
#include <stdint.h>

#define ED_NSND     128

enum { PG_WAVE, PG_TRIM, PG_GROUPS, PG_SOUNDS, PG_ACTIONS, PG_TEMPO, PG_FX };
enum { FLD_NAME, FLD_START, FLD_END, FLD_PITCH, FLD_VOLUME, FLD_BPM };
enum { EK_WAIT, EK_REFRESH, EK_PLAY, EK_MAIN, EK_PAD, EK_FX, EK_CHOP, EK_LEAVE };

typedef struct {
    int16_t exitkey, select, count, field, status, stereo;
    uint16_t desc;
    uint32_t length, start, end, position;
    uint16_t block, channel, digits, lcderr;
    int16_t scankey, request, manual, draft, beats, tbpm, pending;
    uint16_t shortsec, shortfrac, shortidx, shortstep, shortfirst;
    uint16_t column, erracc, remainder;
    int16_t minimum, maximum;
    uint32_t boundary, quotient;
    uint32_t viewst, viewlen;
    int16_t zoom, zoommode, approx, page;
    int16_t tune, group, scale, ndigits;
    uint16_t zoomdue, playvoice, overview, cacheslot, progmode, miny, maxy;
    uint32_t base;
    uint8_t peaks[2 * 236];
    uint16_t confirm, parent, total, done, sid;
    uint8_t index[ED_NSND], marks[ED_NSND];
} EDST;

uint8_t *osdesc(uint16_t desc);
extern uint16_t oscursnd;
extern volatile uint16_t ostick, oswheel;
extern uint16_t ossmpunits;
extern uint8_t *wcache;
void osplaysnd(int slot);
int seqbusy(void);
int vbusy(void);
void vstopall(void);
int dspgrab(void);
void seqlock(int on);
void dsprel(void);
void vrestore(void);
void sflush(void);
int sfree(int id);
void spadsclean(void);
int osrename(EDST *e, int snd);
void osgraphics(void);
int edtext(int x, int y, const char *s);
int edint(int x, int y, int v);
int edchar(int x, int y, char c);
void edpixel(int x, int y);
void edinvert(int x, int y, int w, int h);
void edclear(void);
void edbox(int x, int y, int w, int h);
void edsoftkeys(const char *const keys[4]);
void edflush(void);
void edcommit(EDST *e);
void edzoomreset(EDST *e);
void edredraw(EDST *e);
void edload(EDST *e);
void edrebuild(EDST *e);
void cachefetch(EDST *e);
void cacheclear(void);
void cachestore(EDST *e);
int coord(EDST *e, uint32_t frame);
int seqlocked(void);
void osdmaread(uint32_t addr, uint16_t dstoff, uint16_t n);
void osdmashort(uint32_t addr, uint16_t dstoff, uint16_t n);
void osscan(EDST *e);
int oswavescan(EDST *e);
void wavfast(EDST *e);
void chopwaveready(EDST *e);
int trywave(EDST *e);
void scanraw(EDST *e);
uint8_t sampletoy(int16_t v);
void sounddefaults(int id);
int chopfitview(EDST *e);
void edfastvol(EDST *e);
void edfastpitch(EDST *e);

int fieldchanged(EDST *e);
int fieldkey(EDST *e, int key);
void commitnum(EDST *e);
void numformat(EDST *e);
int firstgroup(const EDST *e);
uint32_t composenum(EDST *e);
void clampstore(EDST *e, uint32_t v);
void zoomreset(EDST *e);
void followcursor(EDST *e);
void centerview(EDST *e);
void viewchanged(EDST *e);
int playsound(EDST *e);
int volvalue(const EDST *e);
void volstore(EDST *e, int v);
int pitchvalue(EDST *e);
void pitchstore(EDST *e, int v);

#endif
