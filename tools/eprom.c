#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define HALF        0x40000
#define IMG         0x80000
#define LSE_CRC     0x7F418369
#define MSO_CRC     0x2D077F6D
#define OUT_LSE     0x034E1CF7
#define OUT_MSO     0x6CEB7671

#define BANK        0x74000
#define BANKLEN     0x4000
#define PAGE        0x08000
#define PAGELEN     0x4000
#define THUNK       0x10000
#define THUNKCS     0x4000

static uint8_t img[IMG], lse[HALF], mso[HALF], org[PAGELEN];
static uint8_t *tp;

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

static uint32_t save(const char *f, const uint8_t *b, size_t n)
{
    FILE *h = fopen(f, "wb");
    uint32_t c = crc32(b, n);

    if (!h || fwrite(b, 1, n, h) != n) {
        fprintf(stderr, "%s: cannot write\n", f);
        exit(1);
    }
    fclose(h);
    printf("%s CRC32 %08X\n", f, (unsigned)c);
    return c;
}

static int fail(const char *msg)
{
    fprintf(stderr, "%s\n", msg);
    return 1;
}

static void put(const char *hex)
{
    char b[3] = {0};

    while (hex[0] > ' ' && hex[1] > ' ') {
        b[0] = hex[0];
        b[1] = hex[1];
        *tp++ = (uint8_t)strtoul(b, NULL, 16);
        hex += 2;
    }
}

static void w16(unsigned v)
{
    *tp++ = v;
    *tp++ = v >> 8;
}

static unsigned r16(unsigned a)
{
    return org[a] | org[a + 1] << 8;
}

static void body(unsigned a, int n)
{
    int k, cut = 0;

    for (k = 0; k < n; k++) {
        if (!cut && org[a + k] == 0x2E) {
            cut = 1;
            continue;
        }
        *tp++ = org[a + k];
    }
}

static void lea(unsigned a)
{
    int k = 0, mod, rm;

    while (org[a + k] == 0x2E || org[a + k] == 0xF3)
        k++;
    if (org[a + k] == 0xA4 || org[a + k] == 0xA5) {
        put("89F0");
        return;
    }
    k++;
    mod = org[a + k] >> 6;
    rm = org[a + k] & 7;
    if (mod == 0 && rm == 4) {
        put("89F0");
        return;
    }
    *tp++ = 0x8D;
    *tp++ = org[a + k] & 0xC7;
    if (mod == 1)
        *tp++ = org[a + k + 1];
    else if (mod == 2 || (mod == 0 && rm == 6)) {
        *tp++ = org[a + k + 1];
        *tp++ = org[a + k + 2];
    }
}

static int site(unsigned a, int n, const char *kind)
{
    unsigned t = THUNKCS + (unsigned)(tp - (img + THUNK)), rel;
    uint8_t *p = img + PAGE + a;
    int k;

    if (!strcmp(kind, "A")) {
        put("1E68DF151F");
        body(a, n);
        put("1FC3");
    } else if (!strcmp(kind, "B")) {
        put("1E9C50");
        lea(a);
        put("3D1022B8DF1572028CC88ED8589D");
        body(a, n);
        put("1FC3");
    } else if (!strcmp(kind, "C")) {
        put("50505589E51E68DF151FA1");
        w16(r16(a + 3));
        put("1F8746068946045D58C3");
    } else if (!strcmp(kind, "D")) {
        put("5589E5501E8B460468DF151FA3");
        w16(r16(a + 3));
        put("1F585DC20200");
    } else if (!strcmp(kind, "F1")) {
        put("50505589E58B46068946028B4604C74604");
        w16(r16(a + 2));
        put("C74606DF155DC3");
    } else if (!strcmp(kind, "F2")) {
        put("68DF1507BF");
        w16(r16(a + 3));
        put("C3");
    } else if (!strcmp(kind, "F3")) {
        put("50505589E58B4606894602");
        for (k = 1; k < n - 1; k++)
            *tp++ = org[a + k];
        put("894604C74606DF155DC3");
    } else if (!strcmp(kind, "F4")) {
        put("560E565589E5C74602");
        w16(a + 7);
        put("C74608DF155DEA");
        for (k = 3; k < 7; k++)
            *tp++ = org[a + k];
    } else
        return -1;
    rel = (t - (a + 3)) & 0xFFFF;
    p[0] = 0xE8;
    p[1] = rel;
    p[2] = rel >> 8;
    memset(p + 3, 0x90, n - 3);
    return 0;
}

int main(int argc, char **argv)
{
    static uint8_t bank[BANKLEN];
    char line[256], kind[8], hex[256];
    unsigned a;
    int i, n;
    FILE *f;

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

    if (!(f = fopen("core/eprom_layout.txt", "r")))
        return fail("core/eprom_layout.txt: cannot open");
    while (fgets(line, sizeof line, f))
        if (sscanf(line, "%x %255s", &a, hex) == 2 && a + strlen(hex) / 2 <= IMG) {
            tp = img + a;
            put(hex);
        }
    fclose(f);

    for (i = 0; i < PAGELEN; i++)
        if (img[THUNK + i] != 0xFF)
            return fail("thunk page not empty");
    memcpy(org, img + PAGE, PAGELEN);
    tp = img + THUNK;
    if (!(f = fopen("main/eprom_sites.txt", "r")))
        return fail("main/eprom_sites.txt: cannot open");
    while (fgets(line, sizeof line, f))
        if (sscanf(line, "%x %d %7s", &a, &n, kind) == 3)
            if (a + n > PAGELEN || n < 3 || site(a, n, kind))
                return fail(line);
    fclose(f);
    if (tp > img + THUNK + PAGELEN)
        return fail("thunks do not fit");

    if (memcmp(bank, img + BANK, BANKLEN))
        return fail("protected bank changed");
    for (i = 0; i < HALF; i++) {
        lse[i] = img[2 * i];
        mso[i] = img[2 * i + 1];
    }
    if (save("build/ANCYTA_T4Z3_LSE.bin", lse, HALF) != OUT_LSE)
        return fail("LSE differs from the release");
    if (save("build/ANCYTA_T4Z3_MSO.bin", mso, HALF) != OUT_MSO)
        return fail("MSO differs from the release");
    return 0;
}
