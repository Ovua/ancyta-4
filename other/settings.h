#ifndef ANCYTA_SETTINGS_H
#define ANCYTA_SETTINGS_H
#include <stdint.h>

#define NSC 32
#define LINK_NONE 31
#define LINK_COUNT 36
#define LINK_TK 32
#define LINK_SOLO 33
#define LINK_TRACK_DN 34
#define LINK_TRACK_UP 35

typedef struct {
    int shortcuts_on;
    int main_clean;
    int autoload_off;
    int live_sampling;
    int fkey[4];
    int delay_note[3];
    int delay_sync;
} ancyta_settings_t;

void settings_unpack(const uint8_t par[6], ancyta_settings_t *s);
void settings_pack(const ancyta_settings_t *s, uint8_t par[6]);
void settings_defaults(ancyta_settings_t *s);
const char *link_name(int link);

#endif
