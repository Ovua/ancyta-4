#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define HALF        0x40000
#define IMG         0x80000
#define LSE_CRC     0x7F418369
#define MSO_CRC     0x2D077F6D

#define BANK        0x74000
#define BANKLEN     0x4000
#define SLOT        0x2AD20
#define SLOTLEN     0x2E0
#define LOADER      0x3B69B
#define LOADBASE    0x1D20

static uint8_t img[IMG], lse[HALF], mso[HALF];

static uint32_t crc32(const uint8_t *p, size_t n)
{
    uint32_t c = 0xFFFFFFFF;
    int k;

    while (n--) {
        c ^= *p++;
        for (k = 0; k < 8; k++)
            c = c >> 1 ^ (0xEDB88320 & -(c & 1));
    }
    return ~c;
}

static size_t load(const char *f, uint8_t *b, size_t max)
{
    FILE *h = fopen(f, "rb");
    size_t n;

    if (!h) {
        fprintf(stderr, "%s: cannot open\n", f);
        exit(1);
    }
    n = fread(b, 1, max, h);
    fclose(h);
    return n;
}

static void save(const char *f, const uint8_t *b, size_t n)
{
    FILE *h = fopen(f, "wb");

    if (!h || fwrite(b, 1, n, h) != n) {
        fprintf(stderr, "%s: cannot write\n", f);
        exit(1);
    }
    fclose(h);
    printf("%s CRC32 %08X\n", f, (unsigned)crc32(b, n));
}

static int fail(const char *msg)
{
    fprintf(stderr, "%s\n", msg);
    return 1;
}

int main(int argc, char **argv)
{
    static uint8_t bank[BANKLEN], mod[0x400];
    uint16_t len;
    size_t n;
    int i;

    if (argc != 3) {
        fprintf(stderr, "usage: %s ANCYTA_T4Z2_LSE.bin ANCYTA_T4Z2_MSO.bin\n", argv[0]);
        return 1;
    }
    if (load(argv[1], lse, HALF) != HALF || load(argv[2], mso, HALF) != HALF)
        return fail("inputs must be 256 KB each");
    if (crc32(lse, HALF) != LSE_CRC || crc32(mso, HALF) != MSO_CRC)
        return fail("inputs are not the T4Z2 release");

    for (i = 0; i < HALF; i++) {
        img[2 * i] = lse[i];
        img[2 * i + 1] = mso[i];
    }
    memcpy(bank, img + BANK, BANKLEN);

    n = load("core/ui_scope.bin", mod, sizeof mod);
    if (n > SLOTLEN) {
        fprintf(stderr, "core/ui_scope.bin: %zu bytes, the slot holds 736\n", n);
        return 1;
    }
    if (img[LOADER] != 0xB9 || img[LOADER + 1] != 0x34 || img[LOADER + 2] != 0x1F)
        return fail("loader not found");

    memset(img + SLOT, 0xFF, SLOTLEN);
    memcpy(img + SLOT, mod, n);
    len = LOADBASE + n;
    img[LOADER + 1] = len;
    img[LOADER + 2] = len >> 8;

    if (memcmp(bank, img + BANK, BANKLEN))
        return fail("protected bank changed");

    for (i = 0; i < HALF; i++) {
        lse[i] = img[2 * i];
        mso[i] = img[2 * i + 1];
    }
    save("build/ANCYTA_V53_LSE.bin", lse, HALF);
    save("build/ANCYTA_V53_MSO.bin", mso, HALF);
    return 0;
}
