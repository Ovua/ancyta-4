#include "journal.h"
#include <string.h>

uint32_t j_linear(uint16_t off, uint16_t seg)
{
    return ((uint32_t)seg << 4) + off;
}

static uint32_t rec_addr(const j_record_t *r)
{
    return j_linear(r->off, r->seg);
}

void j_clear(journal_t *j)
{
    memset(j->journal, 0, sizeof j->journal);
    memset(j->oldmap, 0, sizeof j->oldmap);
    memset(j->pending, 0, sizeof j->pending);
    j->jslot = 0;
    j->requests = 0;
}

void j_init(journal_t *j)
{
    memset(j, 0, sizeof *j);
    memset(j->before, 0xFF, sizeof j->before);
    producer_epoch = 1;
    j->epoch = 1;
    j->lifetime = 1;
    j->active = 1;
}

static j_entry_t *find_alias(journal_t *j, uint32_t a)
{
    for (int i = 0; i < J_ENTRIES; i++) {
        j_entry_t *e = &j->journal[i];
        if (!e->state) continue;
        for (int k = 0; k < J_ALIASES; k++)
            if (e->alias[k] == a) return e;
    }
    return 0;
}

static j_entry_t *find_id(journal_t *j, uint16_t id)
{
    for (int i = 0; i < J_ENTRIES; i++)
        if (j->journal[i].state && j->journal[i].id == id) return &j->journal[i];
    return 0;
}

static void add_alias(j_entry_t *e, uint32_t a)
{
    for (int k = 0; k < J_ALIASES; k++)
        if (e->alias[k] == a) return;
    e->alias[e->next_alias] = a;
    e->next_alias = (uint8_t)((e->next_alias + 1) & 3);
}

static void invalidate_alias(journal_t *j, uint32_t a)
{
    for (int i = 0; i < J_ENTRIES; i++)
        for (int k = 0; k < J_ALIASES; k++)
            if (j->journal[i].alias[k] == a) j->journal[i].alias[k] = 0;
}

int j_queue(journal_t *j, const j_record_t *r, uint16_t epoch)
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

static void advance(journal_t *j)
{
    j->qtail = (uint16_t)((j->qtail + 1) & (J_QUEUE - 1));
}

static void rec_old(journal_t *j, const j_record_t *r, uint32_t a, uint16_t id)
{
    j_old_t *o = &j->oldmap[r->note & 0x7F];
    o->id = id;
    o->addr = a;
    memcpy(o->ev, r->data, EV_LEN);
    o->valid = 1;
}

static void rec_new(journal_t *j, const j_record_t *r)
{
    uint32_t a = rec_addr(r);
    invalidate_alias(j, a);
    j_entry_t *e = &j->journal[j->jslot];
    memset(e, 0, sizeof *e);
    e->state = 1;
    e->seq = r->seq;
    e->note = r->note;
    e->track = r->data[1];
    if (++j->nextid == 0) {
        j_clear(j);
        j->nextid++;
        return;
    }
    e->id = j->nextid;
    j->pending[r->note & 0x7F] = e->id;
    add_alias(e, a);
    memcpy(e->ev, r->data, EV_LEN);
    j_old_t *o = &j->oldmap[r->note & 0x7F];
    if (r->before == 0xFF) o->valid = 0;
    else if (o->valid) {
        e->parent = o->id;
        e->has_before = 1;
        memcpy(e->before, o->ev, EV_LEN);
        o->valid = 0;
    }
    j->jslot = (uint16_t)((j->jslot + 1) & (J_ENTRIES - 1));
}

static void rec_duration(journal_t *j, const j_record_t *r, int complete)
{
    uint16_t *p = &j->pending[r->note & 0x7F];
    j_entry_t *e = find_id(j, *p);
    if (!e) return;
    if (complete) e->ev[4] = r->data[0];
    e->ev[5] = r->data[1];
    e->ev[6] = r->data[2];
    e->state = 2;
    *p = 0;
}

static void rec_move(journal_t *j, const j_record_t *r)
{
    uint32_t src = rec_addr(r);
    uint32_t dst = j_linear((uint16_t)(r->data[0] | r->data[1] << 8), (uint16_t)(r->data[2] | r->data[3] << 8));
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

static void rec_live(journal_t *j, const j_record_t *r)
{
    uint32_t a = rec_addr(r);
    j_entry_t *e = find_alias(j, a);
    if (e && !memcmp(r->data, e->ev, 5)) {
        j->pending[r->note & 0x7F] = e->id;
        return;
    }
    j_record_t n = *r;
    n.before = 0xFF;
    rec_new(j, &n);
}

void j_idle(journal_t *j)
{
    if (j->qover) {
        j_clear(j);
        j->qtail = j->qhead;
        j->qover = 0;
        j->notice = N_LOST;
    }
    uint16_t seq = *jos->seqnum;
    if (j->jseq != seq) {
        uint16_t req = seq == j->requestseq ? j->requests : 0;
        j_clear(j);
        j->requests = req;
        j->jseq = seq;
    }
    for (;;) {
        if (j->qtail == j->qhead) return;
        const j_record_t *r = &j->queue[j->qtail];
        uint16_t ep = j->qepoch[j->qtail];
        if (r->seq != *jos->seqnum) break;
        if (ep != j->epoch) {
            if (ep == producer_epoch) {
                j->epoch = os_sync_epoch();
                continue;
            }
            if (r->type == R_OLD) rec_old(j, r, rec_addr(r), 0);
            break;
        }
        switch (r->type) {
        case R_LIVE: rec_live(j, r); break;
        case R_NEW: rec_new(j, r); break;
        case R_OLD: {
            uint32_t a = rec_addr(r);
            j_entry_t *e = find_alias(j, a);
            rec_old(j, r, a, e ? e->id : 0);
            break;
        }
        case R_COMPLETE: rec_duration(j, r, 1); break;
        case R_SHORT: rec_duration(j, r, 0); break;
        case R_COPY_OLD: {
            j_old_t *o = &j->oldmap[r->note & 0x7F];
            o->valid = 0;
            j_entry_t *e = find_id(j, o->id);
            if (e) {
                uint32_t a = rec_addr(r);
                invalidate_alias(j, a);
                add_alias(e, a);
            }
            break;
        }
        case R_DIRECT: {
            j_entry_t *e = find_alias(j, j_linear((uint16_t)(r->data[0] | r->data[1] << 8), (uint16_t)(r->data[2] | r->data[3] << 8)));
            if (e) {
                uint32_t a = rec_addr(r);
                invalidate_alias(j, a);
                add_alias(e, a);
            }
            break;
        }
        case R_MOVE: rec_move(j, r); break;
        }
        break;
    }
    advance(j);
}

static int in_seq(uint32_t a)
{
    return a < 0x80000 && (a & 0xFFFF) <= 0xFFF9 && a >= jos->seq_start && a + 7 <= jos->seq_end;
}

static void undo_old_buffer(journal_t *j, j_entry_t *e)
{
    uint8_t n = e->note & 0x7F;
    j_old_t *o = &j->oldmap[n];
    if (!o->valid || o->id != e->id) return;
    if (!e->has_before) {
        o->valid = 0;
        jos->note_before[n] = 0xFF;
        if (jos->note_state[n] == 0xFD) jos->note_state[n] = 0xFF;
        return;
    }
    jos->note_kind[n] = e->before[0] & 7;
    jos->note_before[n] = e->before[3];
    jos->note_aux[n] = e->before[4];
    jos->note_word[n] = (uint16_t)(e->before[5] | e->before[6] << 8);
    o->id = e->parent;
    memcpy(o->ev, e->before, EV_LEN);
}

int j_undo(journal_t *j)
{
    if (!j->requests || producer_epoch != j->epoch || j->qhead != j->qtail || j->qover) return 0;
    (*jos->seq_lock_cnt)++;
    int done = 0;
    for (int i = 0; i < J_NOTES; i++)
        if (jos->note_state[i] < 0x80) goto out;
    for (;;) {
        j_entry_t *top = 0;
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
            if (in_seq(a) && !memcmp(os_lin(a), top->ev, EV_LEN)) live++;
            else top->alias[k] = 0;
        }
        if (!live) {
            top->state = 0;
            continue;
        }
        for (int k = 0; k < J_ALIASES; k++) {
            if (!top->alias[k]) continue;
            uint8_t *p = os_lin(top->alias[k]);
            if (top->has_before) memcpy(p, top->before, EV_LEN);
            else {
                p[0] = 0x88;
                memset(p + 1, 0, 6);
            }
        }
        undo_old_buffer(j, top);
        j_entry_t *par = top->parent ? find_id(j, top->parent) : 0;
        if (par)
            for (int k = 0; k < J_ALIASES; k++)
                if (top->alias[k]) add_alias(par, top->alias[k]);
        top->state = 0;
        j->notice = N_UNDONE;
        break;
    }
    j->requests--;
    j->noticetime = *jos->tick;
    j->valid = 0;
    done = 1;
out:
    (*jos->seq_lock_cnt)--;
    return done;
}

void j_key(journal_t *j)
{
    j->key_epoch = producer_epoch;
    j->native = 0;
    uint16_t s = *jos->seqnum;
    if (s != j->requestseq) {
        j->requests = 0;
        j->requestseq = s;
    }
    if (j->requests < 64) j->requests++;
}

void j_run(journal_t *j, int gate)
{
    if (gate == 1) return;
    if (gate == 3) {
        if (j->lifetime == 1 && j->active == 1) return;
        j_init(j);
    } else if (!j->lifetime || (j->active != 1 && gate == 2)) {
        j->native = 1;
        return;
    } else if (j->active != 1)
        j_init(j);
    if (gate == 2) {
        j_key(j);
        return;
    }
    for (int i = 0; i < 64; i++) {
        j_idle(j);
        if (j->qhead == j->qtail) {
            j_undo(j);
            return;
        }
    }
}

void j_before_note(journal_t *j, uint8_t note)
{
    note &= 0x7F;
    if (j->lifetime) {
        j->before[note] = jos->note_before[note];
        j->owners[note] = producer_epoch;
    }
    jos->note_before[note] = 0xFF;
}

int j_live_note(journal_t *j, uint8_t note, uint8_t track, uint32_t lin)
{
    if (!j->lifetime || note >= J_NOTES || !in_seq(lin)) return 0;
    const uint8_t *p = os_lin(lin);
    if ((p[0] & 0xF8) != 0x98 || p[2] != note || p[1] != track) return 0;
    j_record_t r = {R_LIVE, (uint8_t)*jos->seqnum, note, 0, (uint16_t)(lin & 0xFFFF), (uint16_t)((lin >> 16) << 12), {0}};
    memcpy(r.data, p, EV_LEN);
    j_queue(j, &r, producer_epoch);
    j_record_t c = {R_COMPLETE, (uint8_t)*jos->seqnum, note, 0, 0, 0, {p[4], p[5], p[6], 0, 0, 0, 0, 0}};
    j_queue(j, &c, producer_epoch);
    return 1;
}
