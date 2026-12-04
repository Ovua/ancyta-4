#ifndef ANCYTA_NAMES_H
#define ANCYTA_NAMES_H

typedef int (*name_exists_fn)(const char *name, void *ctx);

int new_sound_name(const char *src, const char *code, int keep, name_exists_fn exists, void *ctx, char out[17]);
int live_name(name_exists_fn exists, void *ctx, char out[17]);

#endif
