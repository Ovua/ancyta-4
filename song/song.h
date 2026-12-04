#ifndef ANCYTA_SONG_H
#define ANCYTA_SONG_H
#include <stdint.h>

#define T_SEQ 98
#define D_SEQ 99
#define MAXS 97
#define MAXI 160
#define MAXSONG 20
#define NAMEL 12
#define MAXF 250
#define MAXDEP 8
#define MAXBAR 999
#define NTRK 99
#define BLOBMAX (99 * 12)

typedef struct { uint8_t container, seq; uint16_t bar; uint8_t reps; } song_block_t;
typedef struct { uint8_t seq, reps; uint16_t bar; } flat_t;

typedef struct {
    song_block_t items[MAXI];
    flat_t flat[MAXF];
    uint8_t fal[MAXF];
    uint8_t own[1000];
    uint16_t tsa[1000];
    uint16_t tmpts[1000];
    char snames[MAXSONG][NAMEL];
    uint8_t sloop[MAXSONG];
    uint8_t blob[BLOBMAX + 2];
    char cbuf[NTRK * 16 + 1];
    char saved[NTRK * 16];
    uint8_t rows[MAXS + 1];
    uint16_t clen[100];
    uint8_t hasc[100];
    uint16_t seqlen[100];
    uint16_t seqts[100];
    unsigned nflat;
    uint8_t song, cur, stk[MAXDEP], nstk, sel, tsel, emode, efld, edig;
    uint16_t vbar, bpb;
    uint8_t vrow, nrows, experr, deepf, sempty, stale, pend, loaded, prevseq, playreq, gmode, savok;
    uint8_t nmode, sdirty, addnew, addprev, active, inkey, recrej;
    uint16_t edval, lastnow;
    char names[100][16];
    const char *msg;
} song_t;

int os_load_seq(int seq);
void os_unload_player(void);
void os_select_seq(int seq);
int os_current_seq(void);
void os_seq_name(int seq, int track, char out[17]);
void os_set_seq_name(int seq, int track, const char *name);
int os_copy_seq(int from, int to);
void os_delete_seq(int seq);
int os_insert_bars(int count, int num, int den);
void os_reload_player(void);
void os_delete_bars(int from, int to);
int os_copy_events(int src, int last_bar, int copies, int dest_bar, int dest_seq);
int os_create_seq(int seq);
int os_transport_idle(void);
int os_ts_events(uint8_t *buf, unsigned max);
void song_set_loop(song_t *s);

uint16_t song_seqcl(const song_t *s, int seq);
uint16_t song_itlen(const song_t *s, const song_block_t *b);
uint16_t song_itend(const song_t *s, const song_block_t *b);
void song_calcl(song_t *s);
uint16_t song_contlen(const song_t *s, int c);
int song_contains(const song_t *s, int x, int c);
int song_expand(song_t *s, int c, uint16_t origin, int depth);
void song_lens(song_t *s);
int song_len(song_t *s, uint16_t *len);
void song_buildrows(song_t *s);
int song_rowof(const song_t *s, int seq);
song_block_t *song_selected(song_t *s);
void song_tsscan(song_t *s, const uint8_t *ev, unsigned n, unsigned bars);
void song_mkts(song_t *s, uint16_t len);
int song_render(song_t *s);
unsigned song_mkblob(song_t *s);
void song_enc(song_t *s, unsigned n);
void song_dec(song_t *s);
void song_save(song_t *s);
void song_clear(song_t *s);
void song_load(song_t *s);
void song_sanity(song_t *s);

extern uint8_t song_fb[64 * 30];
extern const uint8_t song_font[96 * 7];
extern volatile uint16_t os_tempo_tenths;
uint16_t song_nowbar(void);
void os_lcd_graphic(int first);
void os_lcd_text(void);
int os_getkey(void);
void os_play_start(void);
void os_stop_rec(void);
uint8_t os_transport_state(void);
uint8_t os_transport_flags_now(void);

void song_draw(song_t *s);
void song_fixview(song_t *s);
int song_nowview(song_t *s);
void song_fill_names(song_t *s);
void song_fill1(song_t *s, int seq);
void song_page(song_t *s);

#endif
