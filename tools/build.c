#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define IMG 0x80000
#define HALF 0x40000

typedef struct { const char *name, *dir, *defs; uint32_t off; } module_t;

static const module_t MODULES[] = {
    {"rkx", "main", "", 0x8000},
    {"song", "song", "", 0x4000},
    {"fx", "effects", "-DKSEG=0x6C00", 0xC000},
    {"fxp", "effects", "-DKSEG=0x6C00", 0xBC00},
    {"kp", "edit_sound", "-DKSEG=0x6C00 -DFXDPREV=0x3EC7", 0x2B000},
    {"help", "edit_sound", "", 0x7FAE},
    {"msv", "memory_save", "", 0x29B80},
    {"lpf", "effects", "", 0x2FEA4},
    {"dska", "disk", "-DKSEG=0x6C00", 0x9F3A},
    {"dskb", "disk", "-DKSEG=0x6C00 -DFXDPREV=0x3EC7", 0xA238},
    {"rarm", "rec_arm", "", 0xA088},
    {"live", "rec_arm", "", 0xA1D0},
    {"asg", "assign", "-DKSEG=0x6C00", 0xA242},
    {"led46", "undo", "", 0x7ABC0},
    {"loader", "core", "-DSONG_LEN=0x3FF7 -DFX_LEN=0x3FF8 -DX_LEN=0x3C00 -DKP_LEN=0x0E0E", 0x3B675},
    {"rkx_ext1", "main", "", 0x96F4},
    {"rkx_ext2", "main", "", 0x9D4C},
    {"rkx_ext3", "main", "", 0xA300},
    {"rkx_ext4", "main", "", 0xAF80},
    {"undo_module", "undo", "", 0x28000},
    {"rs_module", "core", "", 0x29000},
    {"rs_ext1", "core", "", 0x2AB00},
    {"rs_ext2", "core", "", 0x2AD20},
    {"rec_arm_core", "rec_arm", "", 0x2E990},
};
static const char *const DIRS[] = {"main", "effects", "edit_sound", "song", "undo", "rec_arm", "assign", "memory_save", "disk", "core"};
static const uint32_t EXPECT_LSE = 0x7F418369, EXPECT_MSO = 0x2D077F6D;

static uint8_t *readf(const char *p, long *n)
{
    FILE *f = fopen(p, "rb");
    if (!f) return NULL;
    fseek(f, 0, SEEK_END);
    *n = ftell(f);
    fseek(f, 0, SEEK_SET);
    uint8_t *b = malloc((size_t)*n + 1);
    if (fread(b, 1, (size_t)*n, f) != (size_t)*n) *n = -1;
    fclose(f);
    return b;
}

static int writef(const char *p, const uint8_t *b, long n)
{
    FILE *f = fopen(p, "wb");
    if (!f) return -1;
    size_t w = fwrite(b, 1, (size_t)n, f);
    fclose(f);
    return w == (size_t)n ? 0 : -1;
}

static uint32_t crc32(const uint8_t *b, long n)
{
    uint32_t c = 0xFFFFFFFF;
    for (long i = 0; i < n; i++) {
        c ^= b[i];
        for (int k = 0; k < 8; k++) c = c >> 1 ^ (0xEDB88320 & -(c & 1));
    }
    return ~c;
}

static int hexv(int c) { return c <= '9' ? c - '0' : (c | 0x20) - 'a' + 10; }

int main(int argc, char **argv)
{
    if (argc < 3) {
        fprintf(stderr, "usage: build R55_LSE.bin R55_MSO.bin [outdir]\n");
        return 2;
    }
    const char *out = argc > 3 ? argv[3] : "build";
    char cmd[2048], path[512];
    long nl, nm;
    uint8_t *lse = readf(argv[1], &nl), *mso = readf(argv[2], &nm);
    if (!lse || !mso || nl != HALF || nm != HALF) {
        fprintf(stderr, "R55 images must be 256 KB each\n");
        return 1;
    }
    uint8_t *m = malloc(IMG), keep[0x4000];
    for (long i = 0; i < HALF; i++) {
        m[2 * i] = lse[i];
        m[2 * i + 1] = mso[i];
    }
    snprintf(cmd, sizeof cmd, "mkdir -p os %s", out);
    if (system(cmd)) return 1;
    writef("os/base.bin", m, IMG);
    writef("os/font.bin", m + 0x7FC2E, 672);
    memcpy(keep, m + 0x74000, sizeof keep);
    char inc[512] = "";
    for (size_t i = 0; i < sizeof DIRS / sizeof *DIRS; i++) {
        size_t l = strlen(inc);
        snprintf(inc + l, sizeof inc - l, "-I %s/asm/ ", DIRS[i]);
    }
    for (size_t i = 0; i < sizeof MODULES / sizeof *MODULES; i++) {
        const module_t *md = &MODULES[i];
        snprintf(path, sizeof path, "%s/%s.bin", out, md->name);
        snprintf(cmd, sizeof cmd, "nasm -f bin %s -I ./ %s -o %s %s/asm/%s.asm", inc, md->defs, path, md->dir, md->name);
        if (system(cmd)) {
            fprintf(stderr, "nasm failed: %s\n", md->name);
            return 1;
        }
        long n;
        uint8_t *b = readf(path, &n);
        if (!b || n < 0 || md->off + (uint32_t)n > IMG) return 1;
        memcpy(m + md->off, b, (size_t)n);
        free(b);
    }
    FILE *p = fopen("patches/T4Z2.txt", "r");
    if (!p) return 1;
    static char line[65536];
    while (fgets(line, sizeof line, p)) {
        char *sp = strchr(line, ' ');
        if (!sp) continue;
        uint32_t off = (uint32_t)strtoul(line, NULL, 16);
        for (char *h = sp + 1; h[0] > ' ' && h[1] > ' ' && off < IMG; h += 2) m[off++] = (uint8_t)(hexv(h[0]) << 4 | hexv(h[1]));
    }
    fclose(p);
    if (memcmp(keep, m + 0x74000, sizeof keep)) {
        fprintf(stderr, "protected bank changed\n");
        return 1;
    }
    for (long i = 0; i < HALF; i++) {
        lse[i] = m[2 * i];
        mso[i] = m[2 * i + 1];
    }
    uint32_t cl = crc32(lse, HALF), cm = crc32(mso, HALF);
    snprintf(path, sizeof path, "%s/ANCYTA_T4Z2_LSE.bin", out);
    writef(path, lse, HALF);
    snprintf(path, sizeof path, "%s/ANCYTA_T4Z2_MSO.bin", out);
    writef(path, mso, HALF);
    printf("ANCYTA_T4Z2_LSE.bin CRC32 %08X %s\n", cl, cl == EXPECT_LSE ? "OK" : "MISMATCH");
    printf("ANCYTA_T4Z2_MSO.bin CRC32 %08X %s\n", cm, cm == EXPECT_MSO ? "OK" : "MISMATCH");
    return cl == EXPECT_LSE && cm == EXPECT_MSO ? 0 : 1;
}
