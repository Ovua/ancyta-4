#include "bpm.h"

#define PG_WAVE     0
#define PG_TEMPO    5
#define BEATS_DEF   4
#define BEATS_MAX   128
#define MINUTE      (44100u * 60)
#define BPMMIN      40
#define BPMMAX      240

#define KEY_ENTER   0x0D
#define KEY_F1      0x78
#define KEY_F2      0x79
#define KEY_F3      0x7A
#define KEY_F4      0x75
#define KEY_INC     0x1C
#define KEY_DEC     0x1D
#define WHEEL_UP    0xF1
#define WHEEL_DN    0xF2

static const char *const softkeys[4] = {"- BEAT", "+ BEAT", "APPLY", "BACK"};

/* the whole BPM whose bar count fits START-END best; 0 if none in 40-240 */
void tempocalc(BPMED *e)
{
    uint32_t len, total, p, d, best = 0xFFFFFFFFu;
    unsigned b;

    e->tbpm = 0;
    if (e->beats < 1 || e->beats > BEATS_MAX || e->end < e->start)
        return;
    len = e->end - e->start;
    if (!len)
        return;
    total = MINUTE * (uint16_t)e->beats;

    for (b = BPMMIN; b <= BPMMAX; b++) {
        p = len * b;
        if (b == BPMMIN && p > total)
            return;
        if (b == BPMMAX && p < total) {
            e->tbpm = 0;
            return;
        }
        d = p >= total ? p - total : total - p;
        if (d < best) {
            best = d;
            e->tbpm = b;
        }
    }
}

int tempoopen(BPMED *e)
{
    if (!bpmvisible(e) || !e->count || e->status)
        return TK_WAIT;
    e->beats = BEATS_DEF;
    e->page = PG_TEMPO;
    e->digits = 0;
    tempocalc(e);
    return TK_REFRESH;
}

static int setbeats(BPMED *e, int v)
{
    if (v < 1)
        v = 1;
    if (v > BEATS_MAX)
        v = BEATS_MAX;
    e->beats = v;
    tempocalc(e);
    return TK_REFRESH;
}

int tempokey(BPMED *e, int key)
{
    switch (key) {
    case KEY_F4:
        return TK_BACK;
    case KEY_F3:
        if (!e->tbpm)
            return TK_WAIT;
        bpmset(e, e->tbpm);
        return TK_BACK;
    case KEY_ENTER:
        e->digits = 0;
        return TK_REFRESH;
    case KEY_F2: case '+': case WHEEL_UP: case KEY_INC: case '>': case '!':
        e->digits = 0;
        return setbeats(e, e->beats + 1);
    case KEY_F1: case '-': case WHEEL_DN: case KEY_DEC: case '<': case '^':
        e->digits = 0;
        return setbeats(e, e->beats - 1);
    case 'H': case 'h': case 'D': case 'N': case 'P':
        return TK_WAIT;
    }

    if (key < '0' || key > '9')
        return TK_LEAVE;
    if (e->digits >= 3)
        return TK_WAIT;
    e->draft = (e->digits ? (uint16_t)e->draft * 10 : 0) + key - '0';
    e->digits++;
    return setbeats(e, (int16_t)e->draft);
}

void tempodraw(const BPMED *e)
{
    int x;

    edclear();
    edtext(2, 1, "BPM FROM LOOP LENGTH");
    x = edtext(2, 16, "BEATS: ");
    edint(x, 16, e->beats);
    edbox(43, 14, 26, 11);
    x = edtext(2, 29, "BPM: ");
    if (e->tbpm)
        edint(x, 29, e->tbpm);
    else
        edtext(x, 29, "OUT OF RANGE");
    edtext(2, 43, "SET BEATS IN THE TRIMMED LOOP");
    edsoftkeys(softkeys);
    edflush();
}
