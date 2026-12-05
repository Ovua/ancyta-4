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
    uint16_t shortsec, shortfrac;
    uint32_t viewst, viewlen;
    int16_t zoom, zoommode, approx, page;
    int16_t tune;
    uint16_t confirm, parent, total, done, sid;
    uint8_t index[ED_NSND], marks[ED_NSND];
} EDST;

uint8_t *osdesc(uint16_t desc);
extern uint16_t oscursnd;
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

#endif
