#include "diag.h"
#include <stdio.h>

static const uint16_t BASE[4] = {0xFFFF, 0x5555, 0xAAAA, 0x0000};
static const char *const LEDS[16] = {"EDIT LOOP", "SIMUL SEQ", "TRANSPOSE", "WAIT FOR KEY", "COUNT IN", "AUTO PUNCH", "REC", "OVERDUB",
                                     "PLAY", "BANK A", "BANK B", "BANK C", "BANK D", "FULL LEVEL", "16 LEVELS", "AFTER"};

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
    ostxt(7, "                              <Back>");
    while ((oskey() & 0xFF) != K_BACK) {
    }
}

int diagkey(int key)
{
    if (key == K_F2) return 0x4BB;
    if (key == K_F1) return 0x5A6;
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
    title();
    if (*dos->seqsta || *dos->transport || *dos->recarm) {
        ostxt(2, "STOP PLAY/REC AND DISARM REC ARM FIRST");
        waitback();
        return;
    }
    for (;;) {
        title();
        ostxt(1, "SAMPLE RAM DETECTED: ");
        dec((unsigned)(*dos->sramunits * 2));
        ostxtmore(" MiB");
        ostxt(2, "SAMPLE RAM FREE: ");
        dec((unsigned)(uint16_t)(ossramfree() >> 9));
        ostxtmore(" KiB");
        ostxt(3, "1 CPU RAM TEST     2 SAMPLE RAM");
        ostxt(4, "3 KEYS / PADS      4 LED TEST");
        ostxt(5, "5 CPU CLOCK INFO");
        ostxt(7, "                              <Back>");
        uint8_t k;
        do k = (uint8_t)oskey();
        while (k != '1' && k != '2' && k != '3' && k != '4' && k != '5' && k != K_BACK);
        switch (k) {
        case '1': cpuramtst(); break;
        case '2': sramtst(); break;
        case '3': keytst(); break;
        case '4': ledtst(); break;
        case '5': clockinfo(); break;
        default: return;
        }
    }
}

uint16_t cpupat(int p, uint16_t seg, uint16_t off)
{
    if (p < 8) return BASE[p >> 1];
    if (p == 8) return seg ^ off;
    if (p < 0x4A) {
        uint16_t v = (uint16_t)(1u << (((p - 10) >> 1) & 15));
        return p >= 0x2A ? (uint16_t)~v : v;
    }
    uint16_t a = (uint16_t)((seg << 3 | seg >> 13) ^ off ^ p);
    return (uint16_t)(a * 0x6255u + 0x3619);
}

static int march(uint16_t lo, uint16_t hi, uint16_t *fs, uint16_t *fo, uint16_t *ex, uint16_t *rd)
{
    for (int e = 0; e < 6; e++) {
        int down = e == 3 || e == 4;
        uint16_t want = (e == 2 || e == 4) ? 0xFFFF : 0;
        for (uint32_t n = 0; n < (uint32_t)(hi - lo) * 8; n++) {
            uint32_t k = down ? (uint32_t)(hi - lo) * 8 - 1 - n : n;
            uint16_t s = (uint16_t)(lo + k / 8), o = (uint16_t)(k % 8 * 2);
            uint16_t *w = osseg(s) + o / 2;
            if (e && *w != want) {
                *fs = s;
                *fo = o;
                *ex = want;
                *rd = *w;
                return -1;
            }
            if (e != 5) *w = e ? (uint16_t)~want : want;
        }
    }
    return 0;
}

int cpuramtst(void)
{
    title();
    ostxt(1, "CPU RAM: FREE AREA ONLY");
    ostxt(2, "MARCH C- + 39 FULL-RANGE PATTERNS");
    uint32_t lo = (uint32_t)(*dos->heapoff >> 4) + *dos->heapseg + 3;
    uint16_t oldoff = *dos->topoff, oldseg = *dos->topseg;
    uint32_t top = (uint32_t)(oldoff >> 4) + oldseg;
    if (lo > 0xFFFF || top > 0xFFFF || lo < 0x19DF || top - 2 > 0x6FFC || lo >= top - 2) {
        ostxt(4, "NOT RUN: MEMORY BUSY / BOUNDS INVALID");
        waitback();
        return -1;
    }
    uint16_t hi = (uint16_t)(top - 2);
    *dos->topoff = 0;
    *dos->topseg = (uint16_t)lo;
    uint16_t kib = (uint16_t)((hi - lo) >> 6), fs = 0, fo = 0, ex = 0, rd = 0;
    if (!march((uint16_t)lo, hi, &fs, &fo, &ex, &rd))
        for (int p = 0; p < 0x4E && !fs; p += 2) {
            ostxt(3, "PATTERN: ");
            dec((unsigned)(p / 2 + 1));
            for (uint16_t s = (uint16_t)lo; s < hi; s++)
                for (uint16_t o = 0; o < 16; o += 2) osseg(s)[o / 2] = cpupat(p, s, o);
            for (uint16_t s = (uint16_t)lo; s < hi && !fs; s++)
                for (uint16_t o = 0; o < 16; o += 2) {
                    uint16_t v = cpupat(p, s, o);
                    if (osseg(s)[o / 2] != v) {
                        fs = s;
                        fo = o;
                        ex = v;
                        rd = osseg(s)[o / 2];
                        break;
                    }
                }
        }
    *dos->topoff = oldoff;
    *dos->topseg = oldseg;
    title();
    ostxt(1, "CPU RAM: FREE AREA ONLY");
    ostxt(2, "TEST SIZE: ");
    dec(kib);
    ostxtmore(" KiB");
    ostxt(3, fs ? "FAIL - MISMATCH DETECTED" : "PASS - TESTED RANGE ONLY");
    if (fs) {
        ostxt(4, "FAIL ADDRESS SEG:OFF ");
        hex(fs);
        hex(fo);
        ostxt(6, "EXPECTED / READ: ");
        hex(ex);
        hex(rd);
    }
    ostxt(5, "Sample RAM / occupied RAM NOT TESTED.");
    waitback();
    return fs ? 1 : 0;
}

void keytst(void)
{
    uint16_t mask = 0;
    title();
    ostxt(1, "KEY/PAD INPUT - RAW EVENTS");
    ostxt(4, "Events received; no automatic PASS.");
    ostxt(5, "Pad pressure/velocity not measured.");
    ostxt(7, "                              <Back>");
    for (;;) {
        uint16_t k = oskey();
        if ((k & 0xFF) == K_BACK) return;
        ostxt(2, "LAST CODE (HEX): ");
        hex(k);
        if ((k & 0xFF) != K_PAD) continue;
        mask |= (uint16_t)(1u << (*dos->pad & 15));
        ostxt(3, "PAD SEEN MASK (HEX): ");
        hex(mask);
    }
}

static void setleds(uint16_t m)
{
    for (int i = 0; i < 16; i++) osled(i, (m >> i) & 1);
}

void ledtst(void)
{
    uint16_t saved = *dos->leds, ok = 0, bad = 0;
    setleds(0);
    for (int id = 0; id < 16; id++) {
        uint16_t bit = (uint16_t)(1u << id);
        setleds(bit);
        title();
        ostxt(1, "LED TEST - VISUAL CONFIRMATION");
        ostxt(2, "LED OUTPUT ID: ");
        dec((unsigned)id);
        ostxt(3, LEDS[id]);
        ostxt(4, "Only this LED should be illuminated.");
        ostxt(7, "<Yes>     <Fault>    <Skip>     <Back>");
        uint8_t k;
        do k = (uint8_t)oskey();
        while (k != K_BACK && k != K_F1 && k != K_F2 && k != K_F3);
        if (k == K_BACK) break;
        if (k == K_F1) ok |= bit;
        if (k == K_F2) bad |= bit;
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
    uint16_t a = (uint16_t)((di >> 1) + (uint16_t)t->addr), v;
    if (p < 4) v = BASE[p];
    else if (p == 4) v = a;
    else if (p == 5) v = (uint16_t)(t->addr >> 16);
    else if (p < 0x26) {
        v = (uint16_t)(1u << ((p - 6) & 15));
        if (p >= 0x16) v = (uint16_t)~v;
    } else {
        if (p == 0x28 && t->phase) a ^= 0x1000;
        a ^= (uint16_t)(t->addr >> 16);
        a ^= t->cycle;
        if (p == 0x27) a ^= 0xA55A;
        a = (uint16_t)(a * 0x6255u + 0x3619);
        v = (uint16_t)(a ^ (uint16_t)(a >> 7 | a << 9));
    }
    return t->phase == 2 ? (uint16_t)~v : v;
}

static void fill(const SRAMTST *t, uint16_t *b)
{
    for (uint16_t i = 0; i < 0x1000; i++) {
        uint16_t v = srampat(t, (uint16_t)(i * 2));
        b[i] = t->phase ? (uint16_t)~v : v;
    }
}

static int verify(SRAMTST *t, const uint16_t *b)
{
    for (uint16_t i = 0; i < 0x1000; i++) {
        uint16_t v = srampat(t, (uint16_t)(i * 2));
        if (b[i] != v) {
            t->mismatch = 1;
            t->expected = v;
            t->read = b[i];
            t->failaddr = t->addr + i;
            return -1;
        }
    }
    return 0;
}

static int aborted(void)
{
    return oskeypeek() == K_BACK;
}

static void progress(const SRAMTST *t)
{
    title();
    ostxt(1, "SAMPLE RAM - DEEP MEMORY TEST");
    ostxt(2, "PATTERN: ");
    dec(t->pattern + 1u);
    ostxt(3, "PHASE (0-3): ");
    dec(t->phase);
    ostxt(4, "MiB COMPLETED THIS PHASE: ");
    uint32_t done = t->phase >= 2 ? ((uint32_t)t->size << 16) - t->addr - 0x1000 : t->addr;
    dec((unsigned)((uint16_t)(done >> 16) >> 3));
    ostxt(7, "                              <Abort>");
    ostxt(5, "CYCLE / ERRORS: ");
    dec(t->cycle);
    ostxtmore(" / ");
    dec(t->errors);
    ostxt(6, "41 PATTERNS / INVERT / REVERSE / MOVE");
}

static int movetst(SRAMTST *t)
{
    t->addr = 0;
    do {
        t->phase = 1;
        if (ossmpdma(t->buf, t->addr, 1)) return -1;
        if (ossmpdma((uint16_t)(t->buf + 0x200), t->addr ^ 0x1000, 1)) return -1;
        t->phase = 0;
        if (ossmpdma(t->buf, t->addr ^ 0x1000, 0)) return -1;
        if (ossmpdma((uint16_t)(t->buf + 0x200), t->addr, 0)) return -1;
        t->addr += 0x2000;
        if (aborted()) {
            t->errors = 2;
            return 0;
        }
    } while ((uint16_t)(t->addr >> 16) < t->size);
    t->phase = 0;
    return 0;
}

enum { S_PASS, S_FAIL, S_DMA, S_ABORT };

static int sramcycle(SRAMTST *t)
{
    for (t->pattern = 0; t->pattern < 0x29; t->pattern++)
        for (t->phase = 0; t->phase < 4; t->phase++) {
            int down = t->phase >= 2;
            t->addr = down ? ((uint32_t)t->size << 16) - 0x1000 : 0;
            if (down) progress(t);
            for (;;) {
                uint16_t *b = osseg(t->buf);
                fill(t, b);
                if (ossmpdma(t->buf, t->addr, t->phase != 0)) return S_DMA;
                if (t->phase) {
                    if (verify(t, b)) return S_FAIL;
                    if (t->phase != 3) {
                        for (int i = 0; i < 0x1000; i++) b[i] = (uint16_t)~b[i];
                        if (ossmpdma(t->buf, t->addr, 0)) return S_DMA;
                    }
                }
                if (aborted()) return S_ABORT;
                if (!down) {
                    t->addr += 0x1000;
                    if (!(t->addr & 0x7FFFF)) progress(t);
                    if ((uint16_t)(t->addr >> 16) >= t->size) break;
                } else {
                    if (!t->addr) break;
                    t->addr -= 0x1000;
                    if (!(t->addr & 0x7FFFF)) progress(t);
                }
            }
            if (t->pattern == 0x28 && !t->phase) {
                if (movetst(t)) return S_DMA;
                if (t->errors == 2) return S_ABORT;
            }
            if (t->pattern == 0x27 && !t->phase) {
                ostxt(6, "RETENTION: 600 OS TICKS; F4 ABORT        ");
                for (int n = 0; n < 600; n++) {
                    oswaittick();
                    if (aborted()) return S_ABORT;
                }
            }
        }
    return S_PASS;
}

int sramtst(void)
{
    static const char *const END[4] = {"PASS - ALL DETECTED SAMPLE RAM", "FAIL - MISMATCH DETECTED", "FAIL: SAMPLE DMA TIMEOUT", "ABORTED - TEST INCOMPLETE"};
    SRAMTST t = {0};
    title();
    ostxt(1, "SAMPLE RAM - DEEP MEMORY TEST");
    ostxt(3, "CLEARS ALL SAMPLE RAM. RESTART NEEDED.");
    const char *msg = "NOT RUN: MEMORY BUSY / BOUNDS INVALID";
    if (ossoundsld()) {
        msg = "Remove loaded sounds before this test.";
        goto refuse;
    }
    uint16_t u = *dos->sramunits;
    if (*dos->seqlock || *dos->seqsta || *dos->transport || u < 1 || u > 16) goto refuse;
    t.size = (uint16_t)(u << 4);
    ostxt(7, "<Once>    <Loop>               <Cancel>");
    uint8_t k;
    do {
        k = (uint8_t)oskey();
        if (k == K_BACK) return -1;
    } while (k != K_F1 && k != K_F2);
    t.loop = k == K_F2;
    osvoicesrelease();
    if (osdspgrab()) goto refuse;
    uint32_t b = (uint32_t)(*dos->heapoff >> 4) + *dos->heapseg;
    uint32_t top = (uint32_t)(*dos->topoff >> 4) + *dos->topseg;
    if (b > 0xFFFF || b + 0x1000 > 0xFFFF || ((b + 0x1000) & 0xF000) < 0x2000 || ((b + 0x1000) & 0xF000) > 0x6000 || top > 0x6FFC ||
        ((b + 0x1000) & 0xF000) + 0x402 > top) {
        osdsprelease();
        goto refuse;
    }
    t.buf = (uint16_t)((b + 0x1000) & 0xF000);
    *dos->topoff = 0;
    *dos->topseg = t.buf;
    (*dos->seqlock)++;
    int r;
    do {
        if (t.cycle != 0xFFFF) t.cycle++;
        r = sramcycle(&t);
    } while (r == S_PASS && t.loop);
    if (r == S_FAIL || r == S_DMA) t.errors = 1;
    if (r == S_ABORT) t.errors = 0;
    osdmaoff();
    title();
    ostxt(1, END[r]);
    if (t.mismatch) {
        ostxt(2, "FAIL WORD ADDRESS: ");
        hex((uint16_t)(t.failaddr >> 16));
        hex((uint16_t)t.failaddr);
        ostxt(3, "EXPECTED / READ: ");
        hex(t.expected);
        hex(t.read);
    }
    ostxt(4, "CYCLE / ERRORS: ");
    dec(t.cycle);
    ostxtmore(" / ");
    dec(t.errors);
    ostxt(5, "TEST ENDED. POWER OFF / ON TO RESTART.");
    for (;;) oskey();
refuse:
    ostxt(5, msg);
    waitback();
    return -1;
}
