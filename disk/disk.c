#include <stdio.h>
#include <string.h>
#include "disk.h"

#define KEY_ENTER   0x0D
#define KEY_F1      0x78
#define KEY_F4      0x75
#define PG_DISK     0x46
#define FLD_FILE    7
#define KEEPLOAD    -2
#define NAMELEN     16
#define SHORTNAME   8

void dskdrop(DSKPV *d)
{
    if (!d->on)
        return;
    d->on = 0;
    osvoicesoff();
    osdelsnd(d->slot);
}

static int findsnd(const char *name)
{
    int i;

    for (i = 0; i < DSK_NSND; i++)
        if (!memcmp(ossnddesc(i), name, NAMELEN))
            return i;
    return -1;
}

/* returns the last slot that was empty at the previous call and is used now */
static int newslot(DSKPV *d)
{
    uint8_t used;
    int i, slot = -1;

    for (i = 0; i < DSK_NSND; i++) {
        used = ossnddesc(i)[0];
        if (used && !d->map[i])
            slot = i;
        d->map[i] = used;
    }
    return slot;
}

static void longname(DSKPV *d, const char *file)
{
    int h, r, i;

    h = osfopen(file);
    if (h < 0)
        return;
    r = osfread(h, d->hdr, sizeof d->hdr);
    osfclose(h);
    if (r)
        return;

    for (i = 2; i < 2 + NAMELEN; i++)
        if (d->hdr[i] >= 'a' && d->hdr[i] <= 'z')
            d->hdr[i] -= 32;
    if (!memcmp(d->hdr + 2, d->name, SHORTNAME))
        memcpy(d->name, d->hdr + 2, NAMELEN);
}

int dskpreview(DSKPV *d, const char *file)
{
    int slot, r;

    dskdrop(d);
    memcpy(d->name, file, SHORTNAME);
    memset(d->name + SHORTNAME, ' ', NAMELEN - SHORTNAME);
    longname(d, file);

    slot = findsnd(d->name);
    if (slot >= 0) {
        osplaysnd(slot);
        return 0;
    }

    newslot(d);
    osdskmode(0);
    r = osloadsnd(file);
    if (r)
        return r;
    slot = newslot(d);
    if (slot < 0)
        return -1;

    d->slot = slot;
    d->on = 1;
    memcpy(d->file, file, DSK_FNAME);
    osplaysnd(slot);
    return 0;
}

int dskpage(DSKPV *d, const char *file)
{
    int r = osloadpage(file);

    if (!d->on)
        return r;
    if (r == KEEPLOAD && !memcmp(file, d->file, DSK_FNAME)) {
        d->on = 0;
        return 0;
    }
    dskdrop(d);
    return r;
}

int dskissnd(const char *name)
{
    const char *end = memchr(name, 0, DSK_FNAME);

    return end && end - name >= 3 && !memcmp(end - 3, "SND", 3);
}

static int toggle(DSKPV *d)
{
    if (osplaying()) {
        osvoicesoff();
        return 0;
    }
    osplaysnd(d->slot);
    return 0;
}

int dskkey(DSKPV *d, int key, int drives, int hasfile, const char *file)
{
    if (key != KEY_F4 || (!d->enter && drives))
        return key == KEY_F1 ? DK_LOAD : DK_PASS;

    d->enter = 0;
    if (!hasfile || !dskissnd(file))
        return DK_DONE;

    if (d->on && !memcmp(file, d->file, DSK_FNAME))
        d->status = toggle(d);
    else
        d->status = dskpreview(d, file);
    d->fresh = 1;
    return DK_DONE;
}

/* ENTER on the file field works as F4 <Play>, also with more drives */
int dskenter(DSKPV *d, int page, int field, int *key)
{
    if (page != PG_DISK || field != FLD_FILE)
        return 0;
    d->enter = 0;
    if (*key != KEY_ENTER)
        return 0;
    d->enter = 1;
    *key = KEY_F4;
    return 1;
}

const char *dsksoftkeys(int drives)
{
    return drives ? "<Load>   <Erase>   <Rename>" : "<Load>   <Erase>   <Rename>   <Play>";
}

const char *dskline4(DSKPV *d, int sndline, char buf[40])
{
    if (!sndline)
        return NULL;
    if (!d->fresh)
        return "Enter : Preview";
    d->fresh = 0;

    if (d->status == 0)
        return "Enter : Preview";
    if (d->status == -1)
        return "Preview: no new sound in memory";
    sprintf(buf, "Preview: load error %c (as F1 Load)", '0' + (d->status & 0x0F));
    return buf;
}
