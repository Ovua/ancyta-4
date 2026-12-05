#include <stdio.h>
#include "diag.h"

#define CPU_PATTERNS    0x4E
#define SRAM_PATTERNS   0x29
#define PAT_RETENTION   0x27
#define PAT_MOVE        0x28
#define RETAIN_TICKS    600

#define BLOCK_WORDS     0x1000
#define BLOCK_STEP      0x1000
#define PROGRESS_MASK   0x7FFFF
#define MOVE_STEP       0x2000

#define CPU_LO_MIN      0x19DF
#define SEGTOP          0x6FFC

#define BACKLINE "                              <Back>"

static const uint16_t solid[4] = {0xFFFF, 0x5555, 0xAAAA, 0x0000};

static const char *const ledname[16] = {
    "EDIT LOOP", "SIMUL SEQ", "TRANSPOSE", "WAIT FOR KEY",
    "COUNT IN", "AUTO PUNCH", "REC", "OVERDUB",
    "PLAY", "BANK A", "BANK B", "BANK C",
    "BANK D", "FULL LEVEL", "16 LEVELS", "AFTER"
};

enum { S_PASS, S_FAIL, S_DMA, S_ABORT };

static void dec(unsigned v)
{
    char b[8];

    snprintf(b, sizeof b, "%u", v);
    ostxtmore(b);
}

static void hex(uint16_t v)
{
    char b[8];

    snprintf(b, sizeof b, "%04X", v);
    ostxtmore(b);
}

static void title(void)
{
    osclear("HARDWARE DIAGNOSTIC");
}

static void waitback(void)
{
    ostxt(7, BACKLINE);
    while ((oskey() & 0xFF) != K_BACK)
        ;
}

int diagkey(int key)
{
    if (key == K_F2)
        return 0x4BB;
    if (key == K_F1)
        return 0x5A6;
    return 0;
}

static void clockinfo(void)
{
    title();
    ostxt(1, "CPU: NEC V53");
    ostxt(2, "NOMINAL CLOCK: 16 MHz (SPECIFICATION)");
    ostxt(3, "ACTUAL MHz: NOT MEASURED");
    ostxt(5, "Needs an independent clock reference.");
    waitback();
}

void diagrun(void)
{
    uint8_t k;

    title();
    if (*dos->seqsta || *dos->transport || *dos->recarm) {
        ostxt(2, "STOP PLAY/REC AND DISARM REC ARM FIRST");
        waitback();
        return;
    }

    for (;;) {
        title();
        ostxt(1, "SAMPLE RAM DETECTED: ");
        dec(*dos->sramunits * 2);
        ostxtmore(" MiB");
        ostxt(2, "SAMPLE RAM FREE: ");
        dec((uint16_t)(ossramfree() >> 9));
        ostxtmore(" KiB");
        ostxt(3, "1 CPU RAM TEST     2 SAMPLE RAM");
        ostxt(4, "3 KEYS / PADS      4 LED TEST");
        ostxt(5, "5 CPU CLOCK INFO");
        ostxt(7, BACKLINE);

        do {
            k = oskey();
        } while ((k < '1' || k > '5') && k != K_BACK);

        switch (k) {
        case '1': cpuramtst(); break;
        case '2': sramtst(); break;
        case '3': keytst(); break;
        case '4': ledtst(); break;
        case '5': clockinfo(); break;
        default:  return;
        }
    }
}

uint16_t cpupat(int p, uint16_t seg, uint16_t off)
{
    uint16_t v;

    if (p < 8)
        return solid[p >> 1];
    if (p == 8)
        return seg ^ off;
    if (p < 0x4A) {
        v = 1u << (((p - 10) >> 1) & 15);
        return p >= 0x2A ? (uint16_t)~v : v;
    }
    v = (seg << 3 | seg >> 13) ^ off ^ p;
    return v * 0x6255u + 0x3619;
}

typedef struct {
    uint16_t seg, off, want, got;
} FAULT;

/* March C-: up w0, up r0w1, up r1w0, down r0w1, down r1w0, up r0 */
static int march(uint16_t lo, uint16_t hi, FAULT *f)
{
    uint32_t words = (uint32_t)(hi - lo) * 8, n, k;
    uint16_t want, *w;
    int e, down;

    for (e = 0; e < 6; e++) {
        down = e == 3 || e == 4;
        want = (e == 2 || e == 4) ? 0xFFFF : 0;

        for (n = 0; n < words; n++) {
            k = down ? words - 1 - n : n;
            w = osseg(lo + k / 8) + k % 8;
            if (e && *w != want) {
                f->seg = lo + k / 8;
                f->off = k % 8 * 2;
                f->want = want;
                f->got = *w;
                return -1;
            }
            if (e != 5)
                *w = e ? (uint16_t)~want : want;
        }
    }
    return 0;
}

static void patterns(uint16_t lo, uint16_t hi, FAULT *f)
{
    uint16_t s, o, v;
    int p;

    for (p = 0; p < CPU_PATTERNS && !f->seg; p += 2) {
        ostxt(3, "PATTERN: ");
        dec(p / 2 + 1);

        for (s = lo; s < hi; s++)
            for (o = 0; o < 16; o += 2)
                osseg(s)[o / 2] = cpupat(p, s, o);

        for (s = lo; s < hi && !f->seg; s++) {
            for (o = 0; o < 16; o += 2) {
                v = cpupat(p, s, o);
                if (osseg(s)[o / 2] != v) {
                    f->seg = s;
                    f->off = o;
                    f->want = v;
                    f->got = osseg(s)[o / 2];
                    break;
                }
            }
        }
    }
}

int cpuramtst(void)
{
    uint16_t oldoff, oldseg, hi, kib;
    uint32_t lo, top;
    FAULT f = {0, 0, 0, 0};

    title();
    ostxt(1, "CPU RAM: FREE AREA ONLY");
    ostxt(2, "MARCH C- + 39 FULL-RANGE PATTERNS");

    lo = (uint32_t)(*dos->heapoff >> 4) + *dos->heapseg + 3;
    oldoff = *dos->topoff;
    oldseg = *dos->topseg;
    top = (uint32_t)(oldoff >> 4) + oldseg;
    if (lo > 0xFFFF || top > 0xFFFF || lo < CPU_LO_MIN || top - 2 > SEGTOP || lo >= top - 2) {
        ostxt(4, "NOT RUN: MEMORY BUSY / BOUNDS INVALID");
        waitback();
        return -1;
    }

    hi = top - 2;
    *dos->topoff = 0;
    *dos->topseg = lo;
    kib = (hi - lo) >> 6;
    if (!march(lo, hi, &f))
        patterns(lo, hi, &f);
    *dos->topoff = oldoff;
    *dos->topseg = oldseg;

    title();
    ostxt(1, "CPU RAM: FREE AREA ONLY");
    ostxt(2, "TEST SIZE: ");
    dec(kib);
    ostxtmore(" KiB");
    ostxt(3, f.seg ? "FAIL - MISMATCH DETECTED" : "PASS - TESTED RANGE ONLY");
    if (f.seg) {
        ostxt(4, "FAIL ADDRESS SEG:OFF ");
        hex(f.seg);
        hex(f.off);
        ostxt(6, "EXPECTED / READ: ");
        hex(f.want);
        hex(f.got);
    }
    ostxt(5, "Sample RAM / occupied RAM NOT TESTED.");
    waitback();
    return f.seg ? 1 : 0;
}

void keytst(void)
{
    uint16_t mask = 0, k;

    title();
    ostxt(1, "KEY/PAD INPUT - RAW EVENTS");
    ostxt(4, "Events received; no automatic PASS.");
    ostxt(5, "Pad pressure/velocity not measured.");
    ostxt(7, BACKLINE);

    for (;;) {
        k = oskey();
        if ((k & 0xFF) == K_BACK)
            return;
        ostxt(2, "LAST CODE (HEX): ");
        hex(k);
        if ((k & 0xFF) != K_PAD)
            continue;
        mask |= 1u << (*dos->pad & 15);
        ostxt(3, "PAD SEEN MASK (HEX): ");
        hex(mask);
    }
}

static void setleds(uint16_t m)
{
    int i;

    for (i = 0; i < 16; i++)
        osled(i, (m >> i) & 1);
}

void ledtst(void)
{
    uint16_t saved = *dos->leds, ok = 0, bad = 0, bit;
    uint8_t k;
    int id;

    setleds(0);
    for (id = 0; id < 16; id++) {
        bit = 1u << id;
        setleds(bit);
        title();
        ostxt(1, "LED TEST - VISUAL CONFIRMATION");
        ostxt(2, "LED OUTPUT ID: ");
        dec(id);
        ostxt(3, ledname[id]);
        ostxt(4, "Only this LED should be illuminated.");
        ostxt(7, "<Yes>     <Fault>    <Skip>     <Back>");

        do {
            k = oskey();
        } while (k != K_BACK && k != K_F1 && k != K_F2 && k != K_F3);
        if (k == K_BACK)
            break;
        if (k == K_F1)
            ok |= bit;
        else if (k == K_F2)
            bad |= bit;
    }
    setleds(saved);

    title();
    ostxt(2, "CONFIRMED MASK: ");
    hex(ok);
    ostxt(3, "FAULT MASK:     ");
    hex(bad);
    ostxt(5, "Result confirmed by user, not sensed.");
    waitback();
}

uint16_t srampat(const SRAMTST *t, uint16_t di)
{
    int p = t->pattern;
    uint16_t a = (di >> 1) + (uint16_t)t->addr, v;

    if (p < 4) {
        v = solid[p];
    } else if (p == 4) {
        v = a;
    } else if (p == 5) {
        v = t->addr >> 16;
    } else if (p < 0x26) {
        v = 1u << ((p - 6) & 15);
        if (p >= 0x16)
            v = ~v;
    } else {
        if (p == PAT_MOVE && t->phase)
            a ^= 0x1000;
        a ^= (uint16_t)(t->addr >> 16);
        a ^= t->cycle;
        if (p == PAT_RETENTION)
            a ^= 0xA55A;
        a = a * 0x6255u + 0x3619;
        v = a ^ (uint16_t)(a >> 7 | a << 9);
    }
    return t->phase == 2 ? (uint16_t)~v : v;
}

static void fill(const SRAMTST *t, uint16_t *b)
{
    uint16_t i, v;

    for (i = 0; i < BLOCK_WORDS; i++) {
        v = srampat(t, i * 2);
        b[i] = t->phase ? (uint16_t)~v : v;
    }
}

static int verify(SRAMTST *t, const uint16_t *b)
{
    uint16_t i, v;

    for (i = 0; i < BLOCK_WORDS; i++) {
        v = srampat(t, i * 2);
        if (b[i] == v)
            continue;
        t->mismatch = 1;
        t->expected = v;
        t->read = b[i];
        t->failaddr = t->addr + i;
        return -1;
    }
    return 0;
}

static int aborted(void)
{
    return oskeypeek() == K_BACK;
}

static void progress(const SRAMTST *t)
{
    uint32_t done;

    title();
    ostxt(1, "SAMPLE RAM - DEEP MEMORY TEST");
    ostxt(2, "PATTERN: ");
    dec(t->pattern + 1u);
    ostxt(3, "PHASE (0-3): ");
    dec(t->phase);
    ostxt(4, "MiB COMPLETED THIS PHASE: ");
    if (t->phase >= 2)
        done = ((uint32_t)t->size << 16) - t->addr - BLOCK_STEP;
    else
        done = t->addr;
    dec((uint16_t)(done >> 16) >> 3);
    ostxt(7, "                              <Abort>");
    ostxt(5, "CYCLE / ERRORS: ");
    dec(t->cycle);
    ostxtmore(" / ");
    dec(t->errors);
    ostxt(6, "41 PATTERNS / INVERT / REVERSE / MOVE");
}

static int movetst(SRAMTST *t)
{
    uint16_t other = t->buf + 0x200;

    t->addr = 0;
    do {
        t->phase = 1;
        if (ossmpdma(t->buf, t->addr, 1) || ossmpdma(other, t->addr ^ 0x1000, 1))
            return -1;
        t->phase = 0;
        if (ossmpdma(t->buf, t->addr ^ 0x1000, 0) || ossmpdma(other, t->addr, 0))
            return -1;

        t->addr += MOVE_STEP;
        if (aborted()) {
            t->errors = 2;
            return 0;
        }
    } while ((uint16_t)(t->addr >> 16) < t->size);
    t->phase = 0;
    return 0;
}

static int retention(void)
{
    int n;

    ostxt(6, "RETENTION: 600 OS TICKS; F4 ABORT        ");
    for (n = 0; n < RETAIN_TICKS; n++) {
        oswaittick();
        if (aborted())
            return -1;
    }
    return 0;
}

static int sweep(SRAMTST *t)
{
    int down = t->phase >= 2, i;
    uint16_t *b;

    t->addr = down ? ((uint32_t)t->size << 16) - BLOCK_STEP : 0;
    if (down)
        progress(t);

    for (;;) {
        b = osseg(t->buf);
        fill(t, b);
        if (ossmpdma(t->buf, t->addr, t->phase != 0))
            return S_DMA;

        if (t->phase) {
            if (verify(t, b))
                return S_FAIL;
            if (t->phase != 3) {
                for (i = 0; i < BLOCK_WORDS; i++)
                    b[i] = ~b[i];
                if (ossmpdma(t->buf, t->addr, 0))
                    return S_DMA;
            }
        }
        if (aborted())
            return S_ABORT;

        if (down) {
            if (!t->addr)
                return S_PASS;
            t->addr -= BLOCK_STEP;
        } else {
            t->addr += BLOCK_STEP;
        }
        if (!(t->addr & PROGRESS_MASK))
            progress(t);
        if (!down && (uint16_t)(t->addr >> 16) >= t->size)
            return S_PASS;
    }
}

static int sramcycle(SRAMTST *t)
{
    int r;

    for (t->pattern = 0; t->pattern < SRAM_PATTERNS; t->pattern++) {
        for (t->phase = 0; t->phase < 4; t->phase++) {
            r = sweep(t);
            if (r != S_PASS)
                return r;
            if (t->phase)
                continue;

            if (t->pattern == PAT_MOVE) {
                if (movetst(t))
                    return S_DMA;
                if (t->errors == 2)
                    return S_ABORT;
            }
            if (t->pattern == PAT_RETENTION && retention())
                return S_ABORT;
        }
    }
    return S_PASS;
}

static int sramsetup(SRAMTST *t, const char **msg)
{
    uint32_t b, top, buf;
    uint16_t u;
    uint8_t k;

    if (ossoundsld()) {
        *msg = "Remove loaded sounds before this test.";
        return -1;
    }
    u = *dos->sramunits;
    if (*dos->seqlock || *dos->seqsta || *dos->transport || u < 1 || u > 16)
        return -1;
    t->size = u << 4;

    ostxt(7, "<Once>    <Loop>               <Cancel>");
    do {
        k = oskey();
        if (k == K_BACK)
            return 1;
    } while (k != K_F1 && k != K_F2);
    t->loop = k == K_F2;

    osvoicesrelease();
    if (osdspgrab())
        return -1;

    b = (uint32_t)(*dos->heapoff >> 4) + *dos->heapseg;
    top = (uint32_t)(*dos->topoff >> 4) + *dos->topseg;
    buf = (b + 0x1000) & 0xF000;
    if (b > 0xFFFF || b + 0x1000 > 0xFFFF || buf < 0x2000 || buf > 0x6000
        || top > SEGTOP || buf + 0x402 > top) {
        osdsprelease();
        return -1;
    }
    t->buf = buf;
    return 0;
}

int sramtst(void)
{
    static const char *const result[4] = {
        "PASS - ALL DETECTED SAMPLE RAM",
        "FAIL - MISMATCH DETECTED",
        "FAIL: SAMPLE DMA TIMEOUT",
        "ABORTED - TEST INCOMPLETE"
    };
    const char *msg = "NOT RUN: MEMORY BUSY / BOUNDS INVALID";
    SRAMTST t = {0};
    int r;

    title();
    ostxt(1, "SAMPLE RAM - DEEP MEMORY TEST");
    ostxt(3, "CLEARS ALL SAMPLE RAM. RESTART NEEDED.");

    r = sramsetup(&t, &msg);
    if (r > 0)
        return -1;
    if (r < 0) {
        ostxt(5, msg);
        waitback();
        return -1;
    }

    *dos->topoff = 0;
    *dos->topseg = t.buf;
    (*dos->seqlock)++;
    do {
        if (t.cycle != 0xFFFF)
            t.cycle++;
        r = sramcycle(&t);
    } while (r == S_PASS && t.loop);

    if (r == S_FAIL || r == S_DMA)
        t.errors = 1;
    else if (r == S_ABORT)
        t.errors = 0;
    osdmaoff();

    title();
    ostxt(1, result[r]);
    if (t.mismatch) {
        ostxt(2, "FAIL WORD ADDRESS: ");
        hex(t.failaddr >> 16);
        hex(t.failaddr);
        ostxt(3, "EXPECTED / READ: ");
        hex(t.expected);
        hex(t.read);
    }
    ostxt(4, "CYCLE / ERRORS: ");
    dec(t.cycle);
    ostxtmore(" / ");
    dec(t.errors);
    ostxt(5, "TEST ENDED. POWER OFF / ON TO RESTART.");

    // sample RAM is garbage now, only a power cycle gets out of here
    for (;;)
        oskey();
}
