#include <string.h>
#include "editor.h"

#define KEY_ENTER   0x0D
#define KEY_F1      0x78
#define KEY_F2      0x79
#define KEY_F3      0x7A
#define KEY_F4      0x75
#define KEY_INC     0x1C
#define KEY_DEC     0x1D
#define WHEEL_UP    0xF1
#define WHEEL_DN    0xF2

#define DESC_NAME   0
#define DESC_STEREO 19
#define NAMELEN     16

enum { SC_LIST, SC_MARK, SC_ASK, SC_BLOCKED, SC_FAILED };
enum { DEL_OK, DEL_BUSY, DEL_FAILED };

static const char *const actkeys[4] = {"TRIM", "SOUNDS", "CHOP", "BACK"};
static const char *const listkeys[4] = {"EDIT", "DELETE", "RENAME", "BACK"};
static const char *const markkeys[4] = {"ALL", "NONE", "DELETE", "BACK"};
static const char *const yesno[4] = {"YES", "", "", "BACK"};
static const char *const retry[4] = {"RETRY", "", "", "BACK"};
static const char *const backonly[4] = {"", "", "", "BACK"};

int actionsopen(EDST *e)
{
    e->confirm = 0;
    edcommit(e);
    e->page = PG_ACTIONS;
    return EK_REFRESH;
}

int soundsedit(EDST *e)
{
    e->page = PG_WAVE;
    e->field = FLD_START;
    e->digits = 0;
    edload(e);
    return EK_REFRESH;
}

int soundsopen(EDST *e)
{
    edcommit(e);
    e->parent = e->page;
    e->page = PG_SOUNDS;
    e->confirm = 0;
    e->digits = 0;
    return EK_REFRESH;
}

static int chop(EDST *e)
{
    e->page = PG_WAVE;
    return EK_CHOP;
}

int actionskey(EDST *e, int key)
{
    switch (key) {
    case WHEEL_UP: case KEY_INC: case '!': case '>':
        if (e->confirm >= 3)
            return EK_WAIT;
        e->confirm++;
        return EK_REFRESH;
    case WHEEL_DN: case KEY_DEC: case '^': case '<':
        if (!e->confirm)
            return EK_WAIT;
        e->confirm--;
        return EK_REFRESH;
    case '1': case KEY_F1: case KEY_F4:
        return soundsedit(e);
    case '2': case KEY_F2:
        return soundsopen(e);
    case '3': case KEY_F3:
        return chop(e);
    case '4':
        return EK_FX;
    case 'M':
        return EK_MAIN;
    case KEY_ENTER:
        switch (e->confirm) {
        case 0: return soundsedit(e);
        case 1: return soundsopen(e);
        case 3: return EK_FX;
        default: return chop(e);
        }
    }
    return EK_WAIT;
}

void actionsdraw(const EDST *e)
{
    edclear();
    edtext(3, 2, "EDIT SOUND / ACTIONS");
    edtext(3, 14, "1. TRIM");
    edtext(3, 24, "2. SOUNDS");
    edtext(3, 34, "3. CHOP");
    edtext(3, 44, "4. EFFECTS");
    edbox(0, e->confirm * 10 + 12, 146, 11);
    edsoftkeys(actkeys);
    edflush();
}

static uint8_t *mark(EDST *e, int row)
{
    return &e->marks[e->index[row]];
}

static int marked(const EDST *e)
{
    int i, n = 0;

    for (i = 0; i < e->count; i++)
        if (e->marks[e->index[i]])
            n++;
    return n;
}

static void progress(const EDST *e)
{
    int x;

    edclear();
    x = edtext(4, 16, "DELETING ");
    x = edint(x, 16, e->done);
    x = edchar(x, 16, '/');
    edint(x, 16, e->total);
    edtext(4, 30, "PLEASE WAIT");
    edflush();
}

static void unlock(EDST *e)
{
    if (e->done)
        spadsclean();
    vrestore();
    seqlock(0);
    dsprel();
}

static int delmarked(EDST *e)
{
    if (seqbusy())
        return DEL_BUSY;
    vstopall();
    if (dspgrab())
        return DEL_BUSY;
    seqlock(1);
    if (vbusy() || seqbusy()) {
        seqlock(0);
        dsprel();
        return DEL_BUSY;
    }

    sflush();
    e->done = 0;
    for (e->sid = 0; e->sid < ED_NSND; e->sid++) {
        if (!e->marks[e->sid])
            continue;
        progress(e);
        if (e->lcderr || sfree(e->sid) < 0) {
            unlock(e);
            return DEL_FAILED;
        }
        e->done++;
    }
    unlock(e);
    return DEL_OK;
}

static int select(EDST *e, int d)
{
    uint16_t s = e->select + d;

    if (s >= (uint16_t)e->count)
        return EK_WAIT;
    e->select = s;
    oscursnd = s;
    edload(e);
    return EK_REFRESH;
}

static int browse(EDST *e, int key)
{
    switch (key) {
    case '.':
        return EK_PLAY;
    case '^': case '<': case '-': case KEY_DEC: case WHEEL_DN:
        return select(e, -1);
    case '!': case '>': case '+': case KEY_INC: case WHEEL_UP:
        return select(e, 1);
    }
    return EK_WAIT;
}

static int rename(EDST *e)
{
    int k = osrename(e, oscursnd);

    edrebuild(e);
    edload(e);
    e->confirm = 0;
    osgraphics();
    if (k == KEY_F4 || !k)
        return EK_REFRESH;
    e->exitkey = k;
    return EK_LEAVE;
}

static int confirmkey(EDST *e, int key)
{
    int r;

    if (key == KEY_F4) {
        e->confirm = e->confirm == SC_FAILED ? SC_LIST : SC_MARK;
        return EK_REFRESH;
    }
    if (key != KEY_F1)
        return EK_WAIT;
    if (e->confirm == SC_FAILED) {
        e->confirm = SC_LIST;
        return EK_REFRESH;
    }

    r = delmarked(e);
    if (r == DEL_BUSY) {
        e->confirm = SC_BLOCKED;
        return EK_REFRESH;
    }
    edrebuild(e);
    edload(e);
    e->confirm = r == DEL_OK ? SC_LIST : SC_FAILED;
    return EK_REFRESH;
}

static int markkey(EDST *e, int key)
{
    int i, n;

    switch (key) {
    case KEY_F4:
        e->confirm = SC_LIST;
        return EK_REFRESH;
    case KEY_F1:
        memset(e->marks, 0, sizeof e->marks);
        for (i = 0; i < e->count; i++)
            *mark(e, i) = 1;
        return EK_REFRESH;
    case KEY_F2:
        memset(e->marks, 0, sizeof e->marks);
        return EK_REFRESH;
    case KEY_F3:
        n = marked(e);
        if (!n)
            return EK_WAIT;
        e->total = n;
        e->confirm = SC_ASK;
        return EK_REFRESH;
    case KEY_ENTER:
        *mark(e, e->select) ^= 1;
        return EK_REFRESH;
    }
    return browse(e, key);
}

int soundskey(EDST *e, int key)
{
    switch (key) {
    case 'M':
        return EK_MAIN;
    case 'D':
        return EK_PAD;
    case 'P': case 'N': case 'h':
        return EK_WAIT;
    }
    if (e->confirm >= SC_ASK)
        return confirmkey(e, key);
    if (e->confirm == SC_MARK)
        return markkey(e, key);

    if (key == KEY_F4) {
        e->page = e->parent;
        return EK_REFRESH;
    }
    if (!e->count)
        return EK_WAIT;

    switch (key) {
    case KEY_F1:
    case KEY_ENTER:
        return soundsedit(e);
    case KEY_F2:
        memset(e->marks, 0, sizeof e->marks);
        *mark(e, e->select) ^= 1;
        e->confirm = SC_MARK;
        return EK_REFRESH;
    case KEY_F3:
        return rename(e);
    }
    return browse(e, key);
}

static void header(const EDST *e)
{
    int x;

    x = edtext(4, 2, e->confirm ? "DELETE SOUNDS" : "SOUND LIBRARY");
    if (e->confirm == SC_MARK) {
        x = edtext(112, 2, "SEL:");
        edint(x, 2, marked(e));
    }
    x = edint(174, 2, e->count ? e->select + 1 : e->select);
    x = edchar(x, 2, '/');
    edint(x, 2, e->count);
    for (x = 0; x < 240; x++)
        edpixel(x, 11);
}

static void row(const EDST *e, int i, int y)
{
    const uint8_t *d = osdesc(0x4800 + e->index[i] * 36);
    int x = 8, k;

    if (e->confirm == SC_MARK) {
        edchar(4, y, '[');
        edchar(10, y, e->marks[e->index[i]] ? 'x' : ' ');
        edchar(16, y, ']');
        x = 26;
    }
    edint(x, y, i + 1);

    x = e->confirm == SC_MARK ? 50 : 36;
    for (k = 0; k < NAMELEN && d[DESC_NAME + k]; k++)
        x = edchar(x, y, d[DESC_NAME + k]);
    edchar(174, y, d[DESC_STEREO] ? 'S' : 'M');
    if (i == e->select)
        edinvert(4, y - 1, 226, 9);
}

static void scrollbar(const EDST *e)
{
    uint32_t pos = (uint32_t)(uint16_t)e->select * 34;
    int y, i;

    for (y = 14; y < 51; y++)
        edpixel(236, y);
    y = 14 + ((uint16_t)e->count <= 1 ? 0 : pos / (uint16_t)(e->count - 1));
    for (i = 0; i < 3; i++, y++) {
        edpixel(235, y);
        edpixel(237, y);
    }
}

static void dialog(const EDST *e)
{
    int x;

    edclear();
    if (e->confirm == SC_BLOCKED) {
        edtext(4, 16, "STOP PLAYBACK BEFORE DELETE");
        edsoftkeys(retry);
        return;
    }
    if (e->confirm == SC_FAILED) {
        edtext(4, 16, "DELETE FAILED - LIST UPDATED");
        edsoftkeys(backonly);
        return;
    }
    x = edtext(4, 16, e->total == e->count ? "DELETE ALL " : "DELETE ");
    x = edint(x, 16, e->total);
    edtext(x, 16, " SOUNDS?");
    edtext(4, 30, "UNSELECTED SOUNDS ARE KEPT");
    edsoftkeys(yesno);
}

void soundsdraw(const EDST *e)
{
    int i, y, last;

    edclear();
    header(e);

    if (e->confirm == SC_MARK) {
        i = e->select - e->select % 3;
        last = 44;
    } else {
        i = e->select & ~3;
        last = 54;
    }
    for (y = 14; y < last && i < e->count; y += 10, i++)
        row(e, i, y);

    if (e->confirm == SC_MARK)
        edtext(4, 46, "ENTER: SELECT / DESELECT");
    scrollbar(e);
    edsoftkeys(e->confirm == SC_MARK ? markkeys : listkeys);
    if (e->confirm >= SC_ASK)
        dialog(e);
    edflush();
}
