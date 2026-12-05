#include "journal.h"
#include <string.h>

uint32_t jlinear(uint16_t off, uint16_t seg)
{
    return ((uint32_t)seg << 4) + off;
}

static uint32_t recaddr(const JREC *r)
{
    return jlinear(r->off, r->seg);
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
    for (int i = 0; i < J_ENTRIES; i++) {
        JENT *e = &j->journal[i];
        if (!e->state) continue;
        for (int k = 0; k < J_ALIASES; k++)
            if (e->alias[k] == a) return e;
    }
    return 0;
}

static JENT *findid(JRN *j, uint16_t id)
{
    for (int i = 0; i < J_ENTRIES; i++)
        if (j->journal[i].state && j->journal[i].id == id) return &j->journal[i];
    return 0;
}

static void addalias(JENT *e, uint32_t a)
{
    for (int k = 0; k < J_ALIASES; k++)
        if (e->alias[k] == a) return;
    e->alias[e->nxtalias] = a;
    e->nxtalias = (uint8_t)((e->nxtalias + 1) & 3);
}

static void invalidatealias(JRN *j, uint32_t a)
{
    for (int i = 0; i < J_ENTRIES; i++)
        for (int k = 0; k < J_ALIASES; k++)
            if (j->journal[i].alias[k] == a) j->journal[i].alias[k] = 0;
}

int jqueue(JRN *j, const JREC *r, uint16_t epoch)
{
    if (!j->lifetime || j->active != 1) return 0;
    if (j->lock) {
        j->qover = 1;
        return -1;
    }
    j->lock = 1;
    uint16_t h = j->qhead, n = (uint16_t)((h + 1) & (J_QUEUE - 1));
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

static void advance(JRN *j)
{
    j->qtail = (uint16_t)((j->qtail + 1) & (J_QUEUE - 1));
}

static void recold(JRN *j, const JREC *r, uint32_t a, uint16_t id)
{
    JOLD *o = &j->oldmap[r->note & 0x7F];
    o->id = id;
    o->addr = a;
    memcpy(o->ev, r->data, EV_LEN);
    o->valid = 1;
}

static void recnew(JRN *j, const JREC *r)
{
    uint32_t a = recaddr(r);
    invalidatealias(j, a);
    JENT *e = &j->journal[j->jslot];
    memset(e, 0, sizeof *e);
    e->state = 1;
    e->seq = r->seq;
    e->note = r->note;
    e->track = r->data[1];
    if (++j->nextid == 0) {
        jclear(j);
        j->nextid++;
        return;
    }
    e->id = j->nextid;
    j->pending[r->note & 0x7F] = e->id;
    addalias(e, a);
    memcpy(e->ev, r->data, EV_LEN);
    JOLD *o = &j->oldmap[r->note & 0x7F];
    if (r->before == 0xFF) o->valid = 0;
    else if (o->valid) {
        e->parent = o->id;
        e->hasbefore = 1;
        memcpy(e->before, o->ev, EV_LEN);
        o->valid = 0;
    }
    j->jslot = (uint16_t)((j->jslot + 1) & (J_ENTRIES - 1));
}

static void recduration(JRN *j, const JREC *r, int complete)
{
    uint16_t *p = &j->pending[r->note & 0x7F];
    JENT *e = findid(j, *p);
    if (!e) return;
    if (complete) e->ev[4] = r->data[0];
    e->ev[5] = r->data[1];
    e->ev[6] = r->data[2];
    e->state = 2;
    *p = 0;
}

static void recmove(JRN *j, const JREC *r)
{
    uint32_t src = recaddr(r);
    uint32_t dst = jlinear((uint16_t)(r->data[0] | r->data[1] << 8), (uint16_t)(r->data[2] | r->data[3] << 8));
    uint32_t len = (uint32_t)(r->data[4] | r->data[5] << 8) | (uint32_t)(r->data[6] | r->data[7] << 8) << 16;
    for (int i = 0; i < J_ENTRIES; i++)
        for (int k = 0; k < J_ALIASES; k++) {
            uint32_t *a = &j->journal[i].alias[k];
            if (!*a) continue;
            if (*a >= src && *a - src < len) {
                if (*a - src + 7 <= len) *a = *a - src + dst;
                else *a = 0;
            } else if (*a >= dst && *a - dst < len)
                *a = 0;
        }
}

static void reclive(JRN *j, const JREC *r)
{
    uint32_t a = recaddr(r);
    JENT *e = findalias(j, a);
    if (e && !memcmp(r->data, e->ev, 5)) {
        j->pending[r->note & 0x7F] = e->id;
        return;
    }
    JREC n = *r;
    n.before = 0xFF;
    recnew(j, &n);
}

void jidle(JRN *j)
{
    if (j->qover) {
        jclear(j);
        j->qtail = j->qhead;
        j->qover = 0;
        j->notice = N_LOST;
    }
    uint16_t seq = *jos->seqnum;
    if (j->jseq != seq) {
        uint16_t req = seq == j->requestseq ? j->requests : 0;
        jclear(j);
        j->requests = req;
        j->jseq = seq;
    }
    for (;;) {
        if (j->qtail == j->qhead) return;
        const JREC *r = &j->queue[j->qtail];
        uint16_t ep = j->qepoch[j->qtail];
        if (r->seq != *jos->seqnum) break;
        if (ep != j->epoch) {
            if (ep == producerep) {
                j->epoch = ossyncep();
                continue;
            }
            if (r->type == R_OLD) recold(j, r, recaddr(r), 0);
            break;
        }
        switch (r->type) {
        case R_LIVE: reclive(j, r); break;
        case R_NEW: recnew(j, r); break;
        case R_OLD: {
            uint32_t a = recaddr(r);
            JENT *e = findalias(j, a);
            recold(j, r, a, e ? e->id : 0);
            break;
        }
        case R_COMPLETE: recduration(j, r, 1); break;
        case R_SHORT: recduration(j, r, 0); break;
        case R_COPY_OLD: {
            JOLD *o = &j->oldmap[r->note & 0x7F];
            o->valid = 0;
            JENT *e = findid(j, o->id);
            if (e) {
                uint32_t a = recaddr(r);
                invalidatealias(j, a);
                addalias(e, a);
            }
            break;
        }
        case R_DIRECT: {
            JENT *e = findalias(j, jlinear((uint16_t)(r->data[0] | r->data[1] << 8), (uint16_t)(r->data[2] | r->data[3] << 8)));
            if (e) {
                uint32_t a = recaddr(r);
                invalidatealias(j, a);
                addalias(e, a);
            }
            break;
        }
        case R_MOVE: recmove(j, r); break;
        }
        break;
    }
    advance(j);
}

static int inseq(uint32_t a)
{
    return a < 0x80000 && (a & 0xFFFF) <= 0xFFF9 && a >= jos->seqst && a + 7 <= jos->seqend;
}

static void undooldbuf(JRN *j, JENT *e)
{
    uint8_t n = e->note & 0x7F;
    JOLD *o = &j->oldmap[n];
    if (!o->valid || o->id != e->id) return;
    if (!e->hasbefore) {
        o->valid = 0;
        jos->notebefore[n] = 0xFF;
        if (jos->notesta[n] == 0xFD) jos->notesta[n] = 0xFF;
        return;
    }
    jos->notekind[n] = e->before[0] & 7;
    jos->notebefore[n] = e->before[3];
    jos->noteaux[n] = e->before[4];
    jos->noteword[n] = (uint16_t)(e->before[5] | e->before[6] << 8);
    o->id = e->parent;
    memcpy(o->ev, e->before, EV_LEN);
}

int jundo(JRN *j)
{
    if (!j->requests || producerep != j->epoch || j->qhead != j->qtail || j->qover) return 0;
    (*jos->seqlockcnt)++;
    int done = 0;
    for (int i = 0; i < J_NOTES; i++)
        if (jos->notesta[i] < 0x80) goto out;
    for (;;) {
        JENT *top = 0;
        for (int i = 0; i < J_ENTRIES; i++)
            if (j->journal[i].state && (!top || j->journal[i].id > top->id)) top = &j->journal[i];
        if (!top) {
            j->notice = N_EMPTY;
            break;
        }
        if (top->state != 2) goto out;
        int live = 0;
        for (int k = 0; k < J_ALIASES; k++) {
            uint32_t a = top->alias[k];
            if (inseq(a) && !memcmp(oslin(a), top->ev, EV_LEN)) live++;
            else top->alias[k] = 0;
        }
        if (!live) {
            top->state = 0;
            continue;
        }
        for (int k = 0; k < J_ALIASES; k++) {
            if (!top->alias[k]) continue;
            uint8_t *p = oslin(top->alias[k]);
            if (top->hasbefore) memcpy(p, top->before, EV_LEN);
            else {
                p[0] = 0x88;
                memset(p + 1, 0, 6);
            }
        }
        undooldbuf(j, top);
        JENT *par = top->parent ? findid(j, top->parent) : 0;
        if (par)
            for (int k = 0; k < J_ALIASES; k++)
                if (top->alias[k]) addalias(par, top->alias[k]);
        top->state = 0;
        j->notice = N_UNDONE;
        break;
    }
    j->requests--;
    j->noticetime = *jos->tick;
    j->valid = 0;
    done = 1;
out:
    (*jos->seqlockcnt)--;
    return done;
}

void jkey(JRN *j)
{
    j->keyep = producerep;
    j->native = 0;
    uint16_t s = *jos->seqnum;
    if (s != j->requestseq) {
        j->requests = 0;
        j->requestseq = s;
    }
    if (j->requests < 64) j->requests++;
}

void jrun(JRN *j, int gate)
{
    if (gate == 1) return;
    if (gate == 3) {
        if (j->lifetime == 1 && j->active == 1) return;
        jinit(j);
    } else if (!j->lifetime || (j->active != 1 && gate == 2)) {
        j->native = 1;
        return;
    } else if (j->active != 1)
        jinit(j);
    if (gate == 2) {
        jkey(j);
        return;
    }
    for (int i = 0; i < 64; i++) {
        jidle(j);
        if (j->qhead == j->qtail) {
            jundo(j);
            return;
        }
    }
}

void jbeforenote(JRN *j, uint8_t note)
{
    note &= 0x7F;
    if (j->lifetime) {
        j->before[note] = jos->notebefore[note];
        j->owners[note] = producerep;
    }
    jos->notebefore[note] = 0xFF;
}

int jlivenote(JRN *j, uint8_t note, uint8_t track, uint32_t lin)
{
    if (!j->lifetime || note >= J_NOTES || !inseq(lin)) return 0;
    const uint8_t *p = oslin(lin);
    if ((p[0] & 0xF8) != 0x98 || p[2] != note || p[1] != track) return 0;
    JREC r = {R_LIVE, (uint8_t)*jos->seqnum, note, 0, (uint16_t)(lin & 0xFFFF), (uint16_t)((lin >> 16) << 12), {0}};
    memcpy(r.data, p, EV_LEN);
    jqueue(j, &r, producerep);
    JREC c = {R_COMPLETE, (uint8_t)*jos->seqnum, note, 0, 0, 0, {p[4], p[5], p[6], 0, 0, 0, 0, 0}};
    jqueue(j, &c, producerep);
    return 1;
}
