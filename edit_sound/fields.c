#include "editor.h"
#include "bpm.h"

#define KEY_ENTER   0x0D
#define KEY_F1      0x78
#define KEY_F2      0x79
#define KEY_INC     0x1C
#define KEY_DEC     0x1D
#define WHEEL_UP    0xF1
#define WHEEL_DN    0xF2

#define NFIELDS     6
#define LASTGROUP   2
#define MAXZOOM     8
#define ZOOMWAIT    15
#define PEAKMID     0x1A
#define TRIMREPEAT  1024
#define PITCHREPEAT 24
#define VOLREPEAT   200
#define PITCHMAX    120
#define VOLMAX      200

#define D_VOLUME    17
#define D_TUNE      18
#define D_START     0x14
#define D_END       0x18
#define DESC_FIRST  0x4800
#define DESC_LAST   0x59DC

static uint32_t *selected(EDST *e)
{
    return e->field == FLD_END ? &e->end : &e->start;
}

static uint32_t scaled(const EDST *e, uint32_t v)
{
    return v * (uint16_t)e->scale;
}

int firstgroup(const EDST *e)
{
    return e->ndigits == 6;
}

void numformat(EDST *e)
{
    e->scale = 1;
    e->ndigits = 6;
    if (e->length >= 1000000) {
        if (!e->zoom)
            e->scale = e->length >= 10000000 ? 100 : 10;
        else
            e->ndigits = e->length >= 10000000 ? 8 : 7;
    }
    if (e->group < firstgroup(e))
        e->group = firstgroup(e);
}

uint32_t composenum(EDST *e)
{
    uint32_t v = *selected(e), q, units, rest;
    uint16_t sc = e->scale, d = e->draft;

    rest = v % sc;
    q = v / sc;
    units = q % 1000;
    q /= 1000;

    if (e->group == LASTGROUP) {
        units = d;
    } else if (e->group == 0) {
        q = (uint32_t)d * 1000 + q % 1000;
    } else {
        q = (q / 1000) * 1000 + d;
    }
    return scaled(e, q * 1000 + units) + rest;
}

void clampstore(EDST *e, uint32_t v)
{
    uint8_t *d = osdesc(e->desc);
    int off;

    if (e->field == FLD_START) {
        if (v > e->end)
            v = e->end;
        e->start = v;
        off = D_START;
    } else {
        if (v > e->length)
            v = e->length;
        if (v < e->start)
            v = e->start;
        e->end = v;
        off = D_END;
    }
    d[off] = v;
    d[off + 1] = v >> 8;
    d[off + 2] = v >> 16;
    d[off + 3] = v >> 24;
}

int volvalue(const EDST *e)
{
    return osdesc(e->desc)[D_VOLUME];
}

void volstore(EDST *e, int v)
{
    if (v > VOLMAX)
        v = VOLMAX;
    if (v < 0)
        v = 0;
    if (e->desc >= DESC_FIRST && e->desc <= DESC_LAST)
        osdesc(e->desc)[D_VOLUME] = v;
}

int pitchvalue(EDST *e)
{
    if (!e->count)
        e->tune = 0;
    else if (e->page != PG_TRIM)
        e->tune = (int8_t)osdesc(e->desc)[D_TUNE];
    return e->tune;
}

void pitchstore(EDST *e, int v)
{
    if (v > PITCHMAX)
        v = PITCHMAX;
    if (v < -PITCHMAX)
        v = -PITCHMAX;
    e->tune = v;
    if (e->page != PG_TRIM)
        osdesc(e->desc)[D_TUNE] = v;
}

void commitnum(EDST *e)
{
    switch (e->field) {
    case FLD_BPM:
        bpmcommit(e);
        return;
    case FLD_VOLUME:
        if (e->digits) {
            volstore(e, e->draft);
            e->digits = 0;
        }
        return;
    case FLD_PITCH:
        if (e->digits) {
            pitchstore(e, e->draft);
            e->digits = 0;
        }
        return;
    }
    if (!e->digits)
        return;
    clampstore(e, composenum(e));
    e->digits = 0;
}

void centerview(EDST *e)
{
    uint32_t p = *selected(e), half = e->viewlen >> 1, top = e->length - e->viewlen;

    p = p >= half ? p - half : 0;
    e->viewst = p > top ? top : p;
}

void viewchanged(EDST *e)
{
    int i;

    e->zoomdue = ostick + ZOOMWAIT;
    for (i = 0; i < (int)sizeof e->peaks; i++)
        e->peaks[i] = PEAKMID;
    cachefetch(e);
}

void followcursor(EDST *e)
{
    uint32_t p, margin;

    if (!e->zoom || e->field == FLD_NAME || e->field >= FLD_PITCH)
        return;
    p = *selected(e);
    margin = e->viewlen >> 3;
    if (p >= e->viewst) {
        p -= e->viewst;
        if (p >= margin && p <= e->viewlen - margin)
            return;
    }
    centerview(e);
    viewchanged(e);
}

void zoomreset(EDST *e)
{
    if (e->page == PG_TRIM && chopfitview(e))
        return;
    e->zoom = 0;
    e->viewst = 0;
    e->viewlen = e->length;
    if (!e->status)
        viewchanged(e);
}

int fieldchanged(EDST *e)
{
    e->digits = 0;
    followcursor(e);
    edredraw(e);
    return EK_WAIT;
}

static int setfield(EDST *e, int f)
{
    e->field = f;
    return fieldchanged(e);
}

static int prevfield(EDST *e)
{
    if (e->field == 0)
        e->field = NFIELDS;
    e->field--;
    if (e->field == FLD_BPM && !bpmvisible(e))
        e->field--;
    return fieldchanged(e);
}

static int nextfield(EDST *e)
{
    e->field++;
    if (e->field == FLD_BPM && !bpmvisible(e))
        e->field++;
    if (e->field >= NFIELDS)
        e->field = FLD_NAME;
    return fieldchanged(e);
}

static int headbpm(EDST *e)
{
    return setfield(e, bpmvisible(e) ? FLD_BPM : FLD_VOLUME);
}

static int prevgroup(EDST *e)
{
    switch (e->field) {
    case FLD_BPM:
        return setfield(e, FLD_NAME);
    case FLD_VOLUME:
        return bpmvisible(e) ? headbpm(e) : setfield(e, FLD_NAME);
    case FLD_PITCH:
        e->group = LASTGROUP;
        return setfield(e, FLD_END);
    case FLD_NAME:
        return setfield(e, FLD_VOLUME);
    }
    if (e->group == firstgroup(e)) {
        e->field--;
        e->group = LASTGROUP;
    } else {
        e->group--;
    }
    return fieldchanged(e);
}

static int nextgroup(EDST *e)
{
    switch (e->field) {
    case FLD_BPM:
        return setfield(e, FLD_VOLUME);
    case FLD_VOLUME:
        return setfield(e, FLD_NAME);
    case FLD_PITCH:
        e->field = FLD_START;
        e->group = firstgroup(e);
        return fieldchanged(e);
    case FLD_NAME:
        return headbpm(e);
    }
    if (e->group != LASTGROUP) {
        e->group++;
        return fieldchanged(e);
    }
    e->field++;
    if (e->field >= FLD_VOLUME)
        e->field = FLD_NAME;
    e->group = firstgroup(e);
    return fieldchanged(e);
}

static uint16_t repeat(uint16_t max)
{
    uint16_t r = oswheel ? oswheel : 1;

    return r > max ? max : r;
}

static uint32_t wheelstep(const EDST *e, uint16_t clicks)
{
    uint32_t v = clicks;

    if (e->group != LASTGROUP) {
        v *= 1000;
        if (e->group != 1)
            v *= 1000;
    }
    return scaled(e, v);
}

static int adjust(EDST *e, int dir)
{
    uint32_t *p, d;
    int n;

    commitnum(e);
    e->digits = 0;
    if (!e->count)
        return EK_WAIT;

    switch (e->field) {
    case FLD_NAME:
        n = e->select + dir;
        if (n < 0)
            n = e->count - 1;
        if (n >= e->count)
            n = 0;
        e->select = n;
        oscursnd = n;
        edload(e);
        edredraw(e);
        return EK_WAIT;
    case FLD_BPM:
        bpmstep(e, dir);
        return EK_WAIT;
    case FLD_VOLUME:
        e->digits = 0;
        volstore(e, volvalue(e) + dir * (int)repeat(VOLREPEAT));
        edfastvol(e);
        return EK_WAIT;
    case FLD_PITCH:
        e->digits = 0;
        pitchstore(e, pitchvalue(e) + dir * (int)repeat(PITCHREPEAT));
        edfastpitch(e);
        return EK_WAIT;
    }

    if (e->status)
        return EK_WAIT;
    d = wheelstep(e, repeat(TRIMREPEAT));
    p = selected(e);
    if (dir > 0)
        clampstore(e, *p + d);
    else
        clampstore(e, *p >= d ? *p - d : 0);
    followcursor(e);
    edredraw(e);
    return EK_WAIT;
}

static int zoomstep(EDST *e, int dir)
{
    uint32_t len;
    unsigned z;

    commitnum(e);
    if (e->status || !e->count)
        return EK_WAIT;
    z = e->zoom + dir;
    if (z > MAXZOOM)
        return EK_WAIT;
    e->zoom = z;

    len = e->length;
    while (z--)
        len = (uint32_t)(len + 1) >> 1;
    e->viewlen = len;
    centerview(e);
    viewchanged(e);
    edredraw(e);
    return EK_WAIT;
}

static int zoomtoggle(EDST *e)
{
    commitnum(e);
    e->zoommode ^= 1;
    if (!e->zoommode)
        zoomreset(e);
    edredraw(e);
    return EK_WAIT;
}

static int digit(EDST *e, int d)
{
    int limit = 3;

    if (e->status || !e->count || e->field == FLD_NAME)
        return EK_WAIT;
    if (e->field < FLD_PITCH && e->group == 0)
        limit = e->ndigits - 6;
    if (e->digits >= limit)
        return EK_WAIT;
    e->draft = (e->digits ? (uint16_t)e->draft * 10 : 0) + d;
    e->digits++;
    edredraw(e);
    return EK_WAIT;
}

static int enter(EDST *e)
{
    if (e->field == FLD_BPM && !e->digits)
        return tempoopen(e);
    commitnum(e);
    followcursor(e);
    edredraw(e);
    return EK_WAIT;
}

int playsound(EDST *e)
{
    commitnum(e);
    if (!e->count || e->status)
        return EK_WAIT;
    if (!seqbusy() && vbusy()) {
        vstopall();
        return EK_WAIT;
    }
    e->playvoice = 0xFFFF;
    osplaysnd(e->index[e->select]);
    return EK_WAIT;
}

int fieldkey(EDST *e, int key)
{
    switch (key) {
    case KEY_F1:
        commitnum(e);
        return setfield(e, FLD_START);
    case KEY_F2:
        commitnum(e);
        return setfield(e, FLD_END);
    case '^':
        commitnum(e);
        return prevfield(e);
    case '!':
        commitnum(e);
        return nextfield(e);
    case '<':
        commitnum(e);
        return prevgroup(e);
    case '>':
        commitnum(e);
        return nextgroup(e);
    case 'H':
        return zoomtoggle(e);
    case WHEEL_UP:
        return adjust(e, 1);
    case WHEEL_DN:
        return adjust(e, -1);
    case KEY_INC: case '+':
        return e->zoommode ? zoomstep(e, 1) : adjust(e, 1);
    case KEY_DEC: case '-':
        return e->zoommode ? zoomstep(e, -1) : adjust(e, -1);
    case KEY_ENTER:
        return enter(e);
    }
    if (key >= '0' && key <= '9')
        return digit(e, key - '0');
    return -1;
}
