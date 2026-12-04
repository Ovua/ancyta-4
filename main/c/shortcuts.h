#ifndef ANCYTA_SHORTCUTS_H
#define ANCYTA_SHORTCUTS_H
#include "../../other/c/settings.h"

typedef enum { MK_ORIGINAL, MK_KEY_SEQUENCE } main_key_action_t;

typedef struct {
    main_key_action_t action;
    int link;
    const uint8_t *keys;
    int nkeys;
} main_key_result_t;

main_key_result_t main_soft_key(const ancyta_settings_t *s, int fkey);
const char *main_soft_label(const ancyta_settings_t *s, int fkey, int solo_on);

#endif
