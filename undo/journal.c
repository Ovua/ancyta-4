#include <string.h>
#include "journal.h"

#define NOTEMASK    0x7F
#define NO_BEFORE   0xFF
#define EV_DELTA    0x88
#define EV_NOTE     0x98
#define LIN_LIMIT   0x80000
#define MAXREQ      64

#define ST_FREE     0
#define ST_OPEN     1
#define ST_DONE     2

enum { GATE_OFF = 1, GATE_KEY, GATE_RESET };

uint32_t jlinear(uint16_t off, uint16_t seg)
{
    return ((uint32_t)seg << 4) + off;
}

static uint32_t recaddr(const JREC *r)
{
    return jlinear(r->off, r->seg);
}

static uint32_t dataaddr(const JREC *r)
{
    return jlinear(r->data[0] | r->data[1] << 8, r->data[2] | r->data[3] << 8);
}

void jclear(JRN *j)
{
    memset(j->journal, 0, sizeof j->journal);
    memset(j->oldmap, 0, sizeof j->oldmap);
    memset(j->pending, 0, sizeof j->pending);
    j->jslot = 0;
    j->requests = 0;
}

void jinit(JRN *j)
{
    memset(j, 0, sizeof *j);
    memset(j->before, 0xFF, sizeof j->before);
    producerep = 1;
    j->epoch = 1;
    j->lifetime = 1;
    j->active = 1;
}

static JENT *findalias(JRN *j, uint32_t a)
{
    JENT *e;
    int i, k;

    for (i = 0; i < J_ENTRIES; i++) {
        e = &j->journal[i];
        if (!e->state)
            continue;
        for (k = 0; k < J_ALIASES; k++)
            if (e->alias[k] == a)
                return e;
    }
    return NULL;
}

static JENT *findid(JRN *j, uint16_t id)
{
    int i;

    for (i = 0; i < J_ENTRIES; i++)
        if (j->journal[i].state && j->journal[i].id == id)
            return &j->journal[i];
    return NULL;
}

static void addalias(JENT *e, uint32_t a)
{
    int k;

    for (k = 0; k < J_ALIASES; k++)
        if (e->alias[k] == a)
            return;
    e->alias[e->nxtalias] = a;
    e->nxtalias = (e->nxtalias + 1) & (J_ALIASES - 1);
}

static void dropalias(JRN *j, uint32_t a)
{
    int i, k;

    for (i = 0; i < J_ENTRIES; i++)
        for (k = 0; k < J_ALIASES; k++)
            if (j->journal[i].alias[k] == a)
                j->journal[i].alias[k] = 0;
}

static void movealias(JRN *j, JENT *e, uint32_t a)
{
    if (!e)
        return;
    dropalias(j, a);
    addalias(e, a);
}

int jqueue(JRN *j, const JREC *r, uint16_t epoch)
{
    uint16_t h, n;

    if (!j->lifetime || j->active != 1)
        return 0;
    if (j->lock) {
        j->qover = 1;
        return -1;
    }

    j->lock = 1;
    h = j->qhead;
    n = (h + 1) & (J_QUEUE - 1);
    j->qepoch[h] = epoch;
    if (n == j->qtail) {
        j->lock = 0;
        j->qover = 1;
        return -1;
    }
    j->queue[h] = *r;
    j->qhead = n;
    j->lock = 0;
    return 0;
}

static void recold(JRN *j, const JREC *r, uint32_t a, uint16_t id)
{
    JOLD *o = &j->oldmap[r->note & NOTEMASK];

    o->id = id;
    o->addr = a;
    memcpy(o->ev, r->data, EV_LEN);
    o->valid = 1;
}

static void recnew(JRN *j, const JREC *r)
{
    uint32_t a = recaddr(r);
    JENT *e = &j->journal[j->jslot];
    JOLD *o = &j->oldmap[r->note & NOTEMASK];

    dropalias(j, a);
    memset(e, 0, sizeof *e);
    e->state = ST_OPEN;
    e->seq = r->seq;
    e->note = r->note;
    e->track = r->data[1];

    // id wrapped: old parent links are meaningless now
    if (++j->nextid == 0) {
        jclear(j);
        j->nextid++;
        return;
    }
    e->id = j->nextid;
    j->pending[r->note & NOTEMASK] = e->id;
    addalias(e, a);
    memcpy(e->ev, r->data, EV_LEN);

    if (r->before == NO_BEFORE) {
        o->valid = 0;
    } else if (o->valid) {
        e->parent = o->id;
        e->hasbefore = 1;
        memcpy(e->before, o->ev, EV_LEN);
        o->valid = 0;
    }
    j->jslot = (j->jslot + 1) & (J_ENTRIES - 1);
}

static void recduration(JRN *j, const JREC *r, int complete)
{
    uint16_t *p = &j->pending[r->note & NOTEMASK];
    JENT *e = findid(j, *p);

    if (!e)
        return;
    if (complete)
        e->ev[4] = r->data[0];
    e->ev[5] = r->data[1];
    e->ev[6] = r->data[2];
    e->state = ST_DONE;
    *p = 0;
}

static void recmove(JRN *j, const JREC *r)
{
    uint32_t src = recaddr(r), dst = dataaddr(r), *a;
    uint32_t len = (uint32_t)(r->data[4] | r->data[5] << 8)
                 | (uint32_t)(r->data[6] | r->data[7] << 8) << 16;
    int i, k;

    for (i = 0; i < J_ENTRIES; i++) {
        for (k = 0; k < J_ALIASES; k++) {
            a = &j->journal[i].alias[k];
            if (!*a)
                continue;
            if (*a >= src && *a - src < len) {
                if (*a - src + EV_LEN <= len)
                    *a = *a - src + dst;
                else
                    *a = 0;
            } else if (*a >= dst && *a - dst < len) {
                *a = 0;
            }
        }
    }
}

static void reclive(JRN *j, const JREC *r)
{
    JENT *e = findalias(j, recaddr(r));
    JREC n;

    if (e && !memcmp(r->data, e->ev, 5)) {
        j->pending[r->note & NOTEMASK] = e->id;
        return;
    }
    n = *r;
    n.before = NO_BEFORE;
    recnew(j, &n);
}

static void apply(JRN *j, const JREC *r)
{
    JOLD *o;

    switch (r->type) {
    case R_LIVE:
        reclive(j, r);
        break;
    case R_NEW:
        recnew(j, r);
        break;
    case R_OLD: {
        JENT *e = findalias(j, recaddr(r));
        recold(j, r, recaddr(r), e ? e->id : 0);
        break;
    }
    case R_COMPLETE:
        recduration(j, r, 1);
        break;
    case R_SHORT:
        recduration(j, r, 0);
        break;
    case R_COPY_OLD:
        o = &j->oldmap[r->note & NOTEMASK];
        o->valid = 0;
        movealias(j, findid(j, o->id), recaddr(r));
        break;
    case R_DIRECT:
        movealias(j, findalias(j, dataaddr(r)), recaddr(r));
        break;
    case R_MOVE:
        recmove(j, r);
        break;
    }
}

void jidle(JRN *j)
{
    const JREC *r;
    uint16_t seq = *jos->seqnum, req, ep;

    if (j->qover) {
        jclear(j);
        j->qtail = j->qhead;
        j->qover = 0;
        j->notice = N_LOST;
    }
    if (j->jseq != seq) {
        req = seq == j->requestseq ? j->requests : 0;
        jclear(j);
        j->requests = req;
        j->jseq = seq;
    }

    for (;;) {
        if (j->qtail == j->qhead)
            return;
        r = &j->queue[j->qtail];
        ep = j->qepoch[j->qtail];
        if (r->seq != *jos->seqnum)
            break;
        if (ep == j->epoch) {
            apply(j, r);
            break;
        }
        if (ep != producerep) {
            if (r->type == R_OLD)
                recold(j, r, recaddr(r), 0);
            break;
        }
        j->epoch = ossyncep();
    }
    j->qtail = (j->qtail + 1) & (J_QUEUE - 1);
}

static int inseq(uint32_t a)
{
    if (a >= LIN_LIMIT || (a & 0xFFFF) > 0x10000 - EV_LEN)
        return 0;
    return a >= jos->seqst && a + EV_LEN <= jos->seqend;
}

static void undooldbuf(JRN *j, JENT *e)
{
    uint8_t n = e->note & NOTEMASK;
    JOLD *o = &j->oldmap[n];

    if (!o->valid || o->id != e->id)
        return;

    if (!e->hasbefore) {
        o->valid = 0;
        jos->notebefore[n] = 0xFF;
        if (jos->notesta[n] == 0xFD)
            jos->notesta[n] = 0xFF;
        return;
    }
    jos->notekind[n] = e->before[0] & 7;
    jos->notebefore[n] = e->before[3];
    jos->noteaux[n] = e->before[4];
    jos->noteword[n] = e->before[5] | e->before[6] << 8;
    o->id = e->parent;
    memcpy(o->ev, e->before, EV_LEN);
}

static JENT *newest(JRN *j)
{
    JENT *top = NULL, *e;
    int i;

    for (i = 0; i < J_ENTRIES; i++) {
        e = &j->journal[i];
        if (e->state && (!top || e->id > top->id))
            top = e;
    }
    return top;
}

static int stillthere(JENT *e)
{
    int k, live = 0;

    for (k = 0; k < J_ALIASES; k++) {
        if (inseq(e->alias[k]) && !memcmp(oslin(e->alias[k]), e->ev, EV_LEN))
            live++;
        else
            e->alias[k] = 0;
    }
    return live;
}

static void revert(JRN *j, JENT *e)
{
    JENT *par;
    uint8_t *p;
    int k;

    for (k = 0; k < J_ALIASES; k++) {
        if (!e->alias[k])
            continue;
        p = oslin(e->alias[k]);
        if (e->hasbefore) {
            memcpy(p, e->before, EV_LEN);
        } else {
            p[0] = EV_DELTA;
            memset(p + 1, 0, EV_LEN - 1);
        }
    }
    undooldbuf(j, e);

    par = e->parent ? findid(j, e->parent) : NULL;
    if (par)
        for (k = 0; k < J_ALIASES; k++)
            if (e->alias[k])
                addalias(par, e->alias[k]);
    e->state = ST_FREE;
}

static int undoone(JRN *j)
{
    JENT *top;

    for (;;) {
        top = newest(j);
        if (!top) {
            j->notice = N_EMPTY;
            return 1;
        }
        if (top->state != ST_DONE)
            return 0;
        if (stillthere(top))
            break;
        top->state = ST_FREE;
    }
    revert(j, top);
    j->notice = N_UNDONE;
    return 1;
}

static int notesheld(void)
{
    int i;

    for (i = 0; i < J_NOTES; i++)
        if (jos->notesta[i] < 0x80)
            return 1;
    return 0;
}

int jundo(JRN *j)
{
    int done = 0;

    if (!j->requests || producerep != j->epoch || j->qhead != j->qtail || j->qover)
        return 0;

    (*jos->seqlockcnt)++;
    if (!notesheld() && undoone(j)) {
        j->requests--;
        j->noticetime = *jos->tick;
        j->valid = 0;
        done = 1;
    }
    (*jos->seqlockcnt)--;
    return done;
}

void jkey(JRN *j)
{
    uint16_t s = *jos->seqnum;

    j->keyep = producerep;
    j->native = 0;
    if (s != j->requestseq) {
        j->requests = 0;
        j->requestseq = s;
    }
    if (j->requests < MAXREQ)
        j->requests++;
}

void jrun(JRN *j, int gate)
{
    int i;

    if (gate == GATE_OFF)
        return;

    if (gate == GATE_RESET) {
        if (j->lifetime == 1 && j->active == 1)
            return;
        jinit(j);
    } else if (!j->lifetime || (j->active != 1 && gate == GATE_KEY)) {
        j->native = 1;
        return;
    } else if (j->active != 1) {
        jinit(j);
    }

    if (gate == GATE_KEY) {
        jkey(j);
        return;
    }
    for (i = 0; i < 64; i++) {
        jidle(j);
        if (j->qhead == j->qtail) {
            jundo(j);
            return;
        }
    }
}

void jbeforenote(JRN *j, uint8_t note)
{
    note &= NOTEMASK;
    if (j->lifetime) {
        j->before[note] = jos->notebefore[note];
        j->owners[note] = producerep;
    }
    jos->notebefore[note] = 0xFF;
}

int jlivenote(JRN *j, uint8_t note, uint8_t track, uint32_t lin)
{
    const uint8_t *p;
    JREC r = {R_LIVE, 0, 0, 0, 0, 0, {0}};
    JREC c = {R_COMPLETE, 0, 0, 0, 0, 0, {0}};

    if (!j->lifetime || note >= J_NOTES || !inseq(lin))
        return 0;
    p = oslin(lin);
    if ((p[0] & 0xF8) != EV_NOTE || p[2] != note || p[1] != track)
        return 0;

    r.seq = *jos->seqnum;
    r.note = note;
    r.off = lin & 0xFFFF;
    r.seg = (lin >> 16) << 12;
    memcpy(r.data, p, EV_LEN);
    jqueue(j, &r, producerep);

    c.seq = *jos->seqnum;
    c.note = note;
    c.data[0] = p[4];
    c.data[1] = p[5];
    c.data[2] = p[6];
    jqueue(j, &c, producerep);
    return 1;
}
