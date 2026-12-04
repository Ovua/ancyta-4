#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define HALF 0x40000
#define IMG 0x80000

static uint8_t img[IMG], lse[HALF], mso[HALF];

static uint32_t crc32(const uint8_t *p, size_t n)
{
    uint32_t c = 0xFFFFFFFF;
    while (n--) {
        c ^= *p++;
        for (int k = 0; k < 8; k++) c = c >> 1 ^ (0xEDB88320 & -(c & 1));
    }
    return ~c;
}

static size_t load(const char *f, uint8_t *b, size_t max)
{
    FILE *h = fopen(f, "rb");
    if (!h) {
        fprintf(stderr, "%s: cannot open\n", f);
        exit(1);
    }
    size_t n = fread(b, 1, max, h);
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

int main(int argc, char **argv)
{
    if (argc != 3) {
        fprintf(stderr, "usage: %s ANCYTA_T4Z2_LSE.bin ANCYTA_T4Z2_MSO.bin\n", argv[0]);
        return 1;
    }
    if (load(argv[1], lse, HALF) != HALF || load(argv[2], mso, HALF) != HALF) {
        fprintf(stderr, "inputs must be 256 KB each\n");
        return 1;
    }
    if (crc32(lse, HALF) != 0x7F418369 || crc32(mso, HALF) != 0x2D077F6D) {
        fprintf(stderr, "inputs are not the T4Z2 release\n");
        return 1;
    }
    for (int i = 0; i < HALF; i++) {
        img[2 * i] = lse[i];
        img[2 * i + 1] = mso[i];
    }
    static uint8_t bank[0x4000];
    memcpy(bank, img + 0x74000, sizeof bank);

    static uint8_t mod[0x400];
    size_t n = load("core/ui_scope.bin", mod, sizeof mod);
    if (n > 0x2E0) {
        fprintf(stderr, "core/ui_scope.bin: %zu bytes, the slot holds 736\n", n);
        return 1;
    }
    if (img[0x3B69B] != 0xB9 || img[0x3B69C] != 0x34 || img[0x3B69D] != 0x1F) {
        fprintf(stderr, "loader not found\n");
        return 1;
    }
    memset(img + 0x2AD20, 0xFF, 0x2E0);
    memcpy(img + 0x2AD20, mod, n);
    uint16_t len = (uint16_t)(0x1D20 + n);
    img[0x3B69C] = (uint8_t)len;
    img[0x3B69D] = (uint8_t)(len >> 8);

    if (memcmp(bank, img + 0x74000, sizeof bank)) {
        fprintf(stderr, "protected bank changed\n");
        return 1;
    }
    for (int i = 0; i < HALF; i++) {
        lse[i] = img[2 * i];
        mso[i] = img[2 * i + 1];
    }
    save("build/ANCYTA_V53_LSE.bin", lse, HALF);
    save("build/ANCYTA_V53_MSO.bin", mso, HALF);
    return 0;
}
