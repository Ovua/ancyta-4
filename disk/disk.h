#ifndef ANCYTA_DISK_H
#define ANCYTA_DISK_H
#include <stdint.h>

#define DSK_NSND    128
#define DSK_FNAME   20

enum { DK_PASS, DK_DONE, DK_LOAD };

typedef struct {
    uint8_t on, slot;
    char file[DSK_FNAME];
    char name[16];
    uint8_t hdr[18];
    uint8_t map[DSK_NSND];
    int status;
    uint8_t fresh, enter;
} DSKPV;

void osvoicesoff(void);
int osplaying(void);
void osplaysnd(int slot);
void osdelsnd(int slot);
int osfopen(const char *file);
int osfread(int h, void *buf, unsigned n);
void osfclose(int h);
void osdskmode(int mode);
int osloadsnd(const char *file);
int osloadpage(const char *file);
const uint8_t *ossnddesc(int slot);

void dskdrop(DSKPV *d);
int dskpreview(DSKPV *d, const char *file);
int dskpage(DSKPV *d, const char *file);
int dskkey(DSKPV *d, int key, int drives, int hasfile, const char *file);
int dskenter(DSKPV *d, int page, int field, int *key);
const char *dsksoftkeys(int drives);
const char *dskline4(DSKPV *d, int sndline, char buf[40]);
int dskissnd(const char *name);

#endif
