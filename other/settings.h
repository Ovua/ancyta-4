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
    int shortcutson;
    int maincln;
    int autoloadoff;
    int livesampling;
    int fkey[4];
    int dlynote[3];
    int dlysync;
} ANCYTASETS;

void setsunpack(const uint8_t par[6], ANCYTASETS *s);
void setspack(const ANCYTASETS *s, uint8_t par[6]);
void setsdefaults(ANCYTASETS *s);
const char *linknm(int link);

#endif
