#include "names.h"
#include <stdio.h>
#include <string.h>

int new_sound_name(const char *src, const char *code, int keep, name_exists_fn exists, void *ctx, char out[17])
{
    char base[17];
    size_t n = strlen(src);
    while (n && src[n - 1] == ' ') n--;
    for (int k = 1; k < 1000; k++) {
        char suf[12];
        int sl = snprintf(suf, sizeof suf, "_%s%d", code, k);
        size_t room = 16 - (size_t)sl;
        size_t m = keep > 0 && (size_t)keep < room ? (size_t)keep : room;
        if (m > n) m = n;
        memcpy(base, src, m);
        base[m] = 0;
        memcpy(out, base, m);
        memcpy(out + m, suf, (size_t)sl + 1);
        if (!exists(out, ctx)) return k;
    }
    return -1;
}

int live_name(name_exists_fn exists, void *ctx, char out[17])
{
    for (int k = 1; k < 100; k++) {
        snprintf(out, 17, "LIVE%02d", k);
        if (!exists(out, ctx)) return k;
    }
    return -1;
}
