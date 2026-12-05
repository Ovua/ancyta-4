#include <stdio.h>
#include <string.h>
#include "rec_arm.h"

#define NPADS       64
#define LASTPAD     0x3F
#define MUTED       0xFF
#define MINFREE     0x4020
#define FRAMES_PER  4410
#define TICKFRAMES  0x434A9
#define THR_SCALE   0x147
#define SCANGAP     5
#define SEQFREEMIN  0x20

#define NS_ARMED    2
#define NS_DONE     3
#define NS_KEPT     4

static const char errtxt[7][8] = {
    "NO PAD ", "NO MEM ", "DIGITAL", "NO SLOT", "LOOP?  ", "TOO LNG", "MISSED "
};

static void padtxt(int pad, char *o)
{
    int n = (pad & 15) + 1;

    o[0] = 'A' + (pad >> 4);
    o[1] = '0' + n / 10;
    o[2] = '0' + n % 10;
}

void rabldtxt(RECARM *r)
{
    const char *s;

    if (r->err && r->err <= E_MISS) {
        memcpy(r->t0, errtxt[r->err - 1], 7);
    } else if (!r->err && (r->flags & F_TAKEOK)) {
        padtxt(r->pad, r->t0);
        memcpy(r->t0 + 3, " OK ", 4);
    } else {
        memcpy(r->t0, "OFF    ", 7);
    }
    r->t0[7] = 0;

    switch (r->state) {
    case ST_WAIT: s = "RDY"; break;
    case ST_REC:  s = "REC"; break;
    case ST_OPEN:
    case ST_BUSY: s = "..."; break;
    default:      s = "   "; break;
    }
    padtxt(r->pad, r->t1);
    r->t1[3] = ' ';
    memcpy(r->t1 + 4, s, 3);
    r->t1[7] = 0;
}

static void postdirty(RECARM *r)
{
    r->flags |= F_DIRTY;
    oswakemain();
}

static int recmode(void)
{
    return os->seqsta == 8 || os->seqsta == 0x0A;
}

static int loopok(void)
{
    return os->loopon && os->loopbar == 1 && os->loopst == 0;
}

static uint16_t passticks(void)
{
    uint32_t d = os->loopend - os->loopst;

    return d > 0xFFFF ? 0 : d;
}

static int live(const RECARM *r)
{
    return r->state == ST_OPEN || r->state == ST_WAIT || r->state == ST_REC;
}

int rathrscan(const RECARM *r, uint16_t to, int16_t th)
{
    int16_t t = th * THR_SCALE;
    int32_t v;
    uint16_t i = r->scan;

    while (i != to) {
        if (i >= RING) {
            i = 0;
            if (i == to)
                break;
        }
        v = osring[i];
        if (v < 0)
            v = -v;
        if (t <= (int16_t)v)
            return 1;
        i++;
    }
    return 0;
}

static void sendnote(RECARM *r, int on)
{
    r->pkt[0] = on ? 0x90 : 0x80;
    r->pkt[1] = os->trk;
    r->pkt[2] = ospadnote(r->pad);
    r->pkt[3] = on ? 0x7F : 0x40;
    r->pkt[4] = on ? 0x40 : 0x00;
    osnoteev(r->pkt);
}

int16_t racalcd(void)
{
    int f = os->tcpos, s = os->tcs;

    if (!f || f == s)
        return 0;
    if (os->tcwin == 1)
        return f >= s ? s - f : -f;
    if (os->tcwin != 0)
        return 0;
    return f >= s ? (os->tc2g & 0xFF) - f : s - f;
}

uint32_t raticks2frames(uint16_t c, uint16_t t)
{
    return (uint64_t)c * TICKFRAMES / t;
}

int racalctake(RECARM *r, uint16_t ticks, uint16_t *rt)
{
    uint16_t t, mx;
    uint32_t q;

    if (!ticks)
        return -1;
    t = ostmpotenths();
    if (!t)
        return -1;

    r->n = raticks2frames(ticks, t);
    if ((r->n >> 16) >= FRAMES_PER)
        return -1;
    q = (r->n + FRAMES_PER - 1) / FRAMES_PER;
    mx = osrectmmax();
    if (!os->stereo)
        mx <<= 1;
    if (q > mx)
        return -1;
    *rt = q;
    return 0;
}

static void noteseen(RECARM *r)
{
    uint32_t lin;

    if (!osnotewritten(r->pkt[2], &lin))
        return;
    r->plin = lin;
    r->f3 |= F3_SEEN;
}

static void noterelease(RECARM *r)
{
    if (!(r->f2 & F2_NOTE))
        return;
    r->f2 &= ~F2_NOTE;
    sendnote(r, 0);
}

static uint16_t winend(const RECARM *r)
{
    int e = r->pass + r->d;

    if ((r->f3 & F3_ERAS) && e >= r->pass - 1)
        return e;
    return r->pass - 1;
}

static void tblcmt(RECARM *r, RECTAB *tb)
{
    NOTEPOS p = {0, 0, 0};

    if (r->pad >= NPADS)
        return;
    p.track = r->pkt[1];
    if (r->f3 & F3_FOUND) {
        p.bar = tb->now.bar;
        p.tick = tb->now.tick;
    }
    tb->last[r->pad] = p;
}

static void punchout(void)
{
    uint8_t m = os->transport & 0x3F;

    if (m != 0x10 && m != 0x04)
        return;
    os->transport = 1;
    ostransportleds();
}

static void passendnow(RECARM *r, RECTAB *tb)
{
    if (!(r->f3 & (F3_CNT | F3_POUT | F3_PREQ)))
        return;
    if (r->f3 & F3_CNT)
        tblcmt(r, tb);
    r->f3 &= ~(F3_CNT | F3_POUT | F3_PREQ | F3_ERAS);
    noterelease(r);
    punchout();
}

static void counting(RECARM *r, RECTAB *tb)
{
    if (!(r->f3 & F3_SEEN))
        noteseen(r);
    r->ncnt++;

    if (!(r->f2 & F2_HOLD) && r->state == ST_REC && r->ncnt >= r->holdat) {
        os->seqlock++;
        r->f2 |= F2_HOLD;
        return;
    }
    if (r->ncnt < r->pass)
        return;

    noterelease(r);
    if (r->ncnt <= winend(r))
        return;
    tblcmt(r, tb);
    r->f3 &= ~(F3_CNT | F3_ERAS);
    if (r->f3 & F3_POUT) {
        r->f3 |= F3_PREQ;
        oswakemain();
    }
}

static int canarm(uint16_t pass)
{
    if (!recmode() || !loopok() || os->seqbusy || !pass)
        return 0;
    return os->seqfreehi || os->seqfreelo >= SEQFREEMIN;
}

static void trigger(RECARM *r, RECTAB *tb, uint16_t pass)
{
    uint16_t rt, c = pass, ad, m;
    int16_t d;

    if (racalctake(r, pass, &rt)) {
        r->err = E_LONG;
        r->flags &= ~F_SCAN;
        r->f2 |= F2_CANC;
        oswakemain();
        return;
    }

    r->pass = pass;
    r->ncnt = 0;
    d = racalcd();
    sendnote(r, 1);
    r->f2 |= F2_NOTE;
    r->lpos = r->pidx;
    r->ltick = r->ptick;
    r->d = d;

    r->f3 = F3_CNT;
    ad = d < 0 ? -d : d;
    if (ad < pass / 4) {
        r->f3 |= F3_ERAS;
        if (d < 0)
            c -= ad;
    }
    tb->now.bar = 0;

    // hold the sequencer a little before the pass ends so the take lines up
    m = ostmpotenths() / 125 + 2;
    r->holdat = m < c / 2 ? c - m : 0xFFFF;
    r->flags &= ~F_SCAN;
    r->flags |= F_LATCH;
    oswakemain();
}

void raeng(RECARM *r, RECTAB *tb)
{
    uint16_t pass, idx, now;

    if (r->f3 & F3_CNT)
        counting(r, tb);

    if (r->state == ST_REC) {
        if (os->nssta == NS_DONE || (os->nssta == NS_ARMED && (uint16_t)(os->rectm * 10) <= os->tick))
            oswakemain();
        return;
    }
    if (r->state == ST_OPEN) {
        if ((uint16_t)(os->tick - r->wst) >= WARM)
            oswakemain();
        return;
    }
    if (r->state != ST_WAIT)
        return;

    if ((r->flags & F_LATCH) || (r->f2 & F2_CANC)) {
        oswakemain();
        return;
    }
    if (r->f3 & F3_CNT)
        return;

    pass = passticks();
    if (!canarm(pass)) {
        r->flags &= ~F_SCAN;
        return;
    }

    idx = osdmaidx();
    now = os->tick;
    if (!(r->flags & F_SCAN) || (uint16_t)(now - r->ptick) > SCANGAP
        || !rathrscan(r, idx, (int8_t)os->threshold)) {
        r->flags |= F_SCAN;
        r->scan = r->pidx = idx;
        r->ptick = now;
        return;
    }
    trigger(r, tb, pass);
}

int raersdec(RECARM *r, RECTAB *tb, uint32_t lin, uint8_t note, uint8_t trk, uint8_t vel, uint8_t var)
{
    NOTEPOS *p;
    int isnew;

    if (!(r->f3 & F3_ERAS) || note != r->pkt[2] || trk != r->pkt[1])
        return 0;

    isnew = (r->f3 & F3_SEEN) && lin + 4 == r->plin;
    if (!isnew && !(r->f3 & F3_FOUND) && (uint16_t)(r->pass + r->d) == r->ncnt)
        isnew = 1;
    if (isnew) {
        r->f3 |= F3_FOUND;
        tb->now.bar = os->bar + 1;
        tb->now.tick = os->btick;
        return 0;
    }

    if ((r->f3 & F3_DROP) || r->pad >= NPADS || vel != 0x7F || var != 0x40)
        return 0;
    p = &tb->last[r->pad];
    if (p->bar != os->bar + 1 || p->tick != os->btick || p->track != trk)
        return 0;
    r->f3 |= F3_DROP;
    return 1;
}

void rabldnm(int n, char out[17])
{
    memset(out, 0, 17);
    snprintf(out, 17, "LIVE%02d", n % 100);
}

static void restoreuser(RECARM *r)
{
    if (!(r->flags & F_SAVED))
        return;
    os->prerec = r->svpre;
    os->rectm = r->svrt;
    r->flags &= ~F_SAVED;
}

static void seqresume(void)
{
    if (os->seqlock)
        os->seqlock--;
}

static void holdrelease(RECARM *r)
{
    if (!(r->f2 & F2_HOLD))
        return;
    r->f2 &= ~F2_HOLD;
    seqresume();
}

static void nsexit(RECARM *r, int kept)
{
    osinopen(0);
    if (!kept)
        osfreesnd(r->slot);
    r->flags &= ~F_VRES;
}

static void unmutepad(RECARM *r)
{
    uint8_t *v;

    if (!(r->flags & F_MUTED))
        return;
    r->flags &= ~F_MUTED;
    v = ospadvoice(r->pad);
    if (*v == MUTED)
        *v = r->olds;
}

void racncl(RECARM *r)
{
    if (!live(r))
        return;
    r->state = ST_BUSY;
    r->flags &= ~F_LATCH;
    os->nssta = 0;
    r->f3 = 0;
    os->seqlock++;
    noterelease(r);
    nsexit(r, 0);
    seqresume();
    holdrelease(r);
    unmutepad(r);
    r->state = ST_OFF;
    r->fval = 0;
    restoreuser(r);
    postdirty(r);
}

static int newslot(uint32_t fr)
{
    char name[17];
    int n, slot = -1;

    for (n = 1; n < 100; n++) {
        rabldnm(n, name);
        slot = osallocsnd(name, fr, 0);
        if (slot != -1)
            break;
    }
    return slot;
}

static int armfail(RECARM *r, int err)
{
    r->err = err;
    seqresume();
    r->state = ST_OFF;
    return -1;
}

int raarm(RECARM *r)
{
    uint16_t pass, rt;
    uint32_t fr;
    int slot;

    r->err = 0;
    if (os->digital) {
        r->err = E_DIGIT;
        return -1;
    }
    r->pad &= LASTPAD;
    if (!loopok()) {
        r->err = E_LOOP;
        return -1;
    }

    r->flags &= ~(F_SCAN | F_LATCH | F_MUTED);
    r->f2 = r->f3 = 0;
    r->state = ST_BUSY;
    rabldtxt(r);
    osredrawfld();
    os->monitor = 1;
    os->seqlock++;

    fr = osfreesmps();
    if (fr < MINFREE)
        return armfail(r, E_NOMEM);
    slot = newslot(fr);
    if (slot < 0)
        return armfail(r, slot == -3 || slot == -1 ? E_NOSLOT : E_NOMEM);

    r->slot = slot;
    osnsgeo(r);
    osinopen(1);
    seqresume();
    os->nssta = 0;
    r->flags |= F_VRES;
    r->tick = r->wst = os->tick;
    r->state = ST_OPEN;

    pass = passticks();
    if (pass && racalctake(r, pass, &rt)) {
        r->err = E_LONG;
        racncl(r);
        return -1;
    }
    postdirty(r);
    return 0;
}

static void offchange(RECARM *r)
{
    if (!r->fval) {
        r->err = 0;
        r->flags &= ~F_TAKEOK;
        return;
    }
    if (r->f3 & (F3_CNT | F3_POUT | F3_PREQ)) {
        r->fval = 0;
        return;
    }
    if ((r->flags & F_TAKEOK) && r->pad < LASTPAD)
        r->pad++;
    r->flags &= ~F_TAKEOK;
    if (raarm(r))
        r->fval = 0;
}

static void livechange(RECARM *r)
{
    uint8_t v = r->fval;

    r->fval = 1;
    if (r->state == ST_REC || (r->flags & F_LATCH)) {
        if (!v) {
            r->err = 0;
            racncl(r);
        }
    } else if (!v) {
        if (r->pad) {
            r->pad--;
        } else {
            r->err = 0;
            racncl(r);
        }
    } else if (v == 2 && r->pad < LASTPAD) {
        r->pad++;
    }
}

void rafldchange(RECARM *r)
{
    if (r->state == ST_OFF)
        offchange(r);
    else if (r->state != ST_BUSY)
        livechange(r);

    rabldtxt(r);
    r->flags &= ~F_DIRTY;
    osredrawfld();
}

static int late(const RECARM *r)
{
    return (uint16_t)(os->tick - r->ltick) > LATE;
}

static void nstake(RECARM *r)
{
    uint8_t *v;
    uint16_t rt;

    r->flags &= ~F_LATCH;
    if (late(r)) {
        r->err = E_MISS;
        racncl(r);
        return;
    }
    if (racalctake(r, r->pass, &rt)) {
        r->err = E_LONG;
        racncl(r);
        return;
    }

    os->seqlock++;
    if (late(r)) {
        seqresume();
        r->err = E_MISS;
        racncl(r);
        return;
    }
    r->svpre = os->prerec;
    r->svrt = os->rectm;
    r->flags |= F_SAVED;
    os->prerec = 0;
    os->rectm = rt;
    osnsst(r, r->lpos);
    seqresume();

    v = ospadvoice(r->pad);
    r->olds = *v;
    *v = MUTED;
    r->flags |= F_MUTED;
    r->state = ST_REC;
    postdirty(r);
}

static void nsfinish(RECARM *r)
{
    uint8_t *v;

    r->state = ST_BUSY;
    rabldtxt(r);
    osredrawfld();
    os->seqlock++;
    osnsfinish();
    ossndkeep(r->slot, r->n - 1);
    os->nssta = NS_KEPT;
    nsexit(r, 1);
    seqresume();

    v = ospadvoice(r->pad);
    v[0] = r->slot;
    v[6] = 0;
    r->flags &= ~F_MUTED;
    r->flags |= F_TAKEOK;
    r->fval = 0;
    r->state = ST_OFF;
    restoreuser(r);

    if (r->f3 & F3_CNT) {
        r->f3 |= F3_POUT;
    } else {
        noterelease(r);
        punchout();
    }
    holdrelease(r);
    postdirty(r);
}

void rapoll(RECARM *r, RECTAB *tb)
{
    (void)tb;

    if (r->f3 & F3_PREQ) {
        r->f3 &= ~(F3_PREQ | F3_POUT);
        punchout();
    }
    if (r->f2 & F2_CANC) {
        r->f2 &= ~F2_CANC;
        racncl(r);
        return;
    }
    if (!live(r) || os->tick == r->tick)
        return;
    r->tick = os->tick;

    switch (r->state) {
    case ST_OPEN:
        if ((uint16_t)(os->tick - r->wst) < WARM)
            return;
        r->state = ST_WAIT;
        postdirty(r);
        break;
    case ST_WAIT:
        if (r->flags & F_LATCH)
            nstake(r);
        break;
    default:
        if (os->nssta == NS_ARMED && (uint16_t)(os->rectm * 10) <= os->tick)
            osnstick();
        if (os->nssta == NS_DONE)
            nsfinish(r);
        break;
    }
}

void ramainexit(RECARM *r, RECTAB *tb)
{
    r->err = 0;
    racncl(r);
    passendnow(r, tb);
    r->flags &= F_VRES;
}

int ravoicersv(const RECARM *r, int v)
{
    if (!(r->flags & F_VRES))
        return 0;
    return v == 0 || v == 3 || v == 0x10 || v == 0x1F;
}
