#include "song.h"

extern volatile uint16_t os_bar_stopped, os_bar_playing, os_seq_end;
extern volatile uint8_t os_transport_mode_flags, os_page, os_cur_seq_reg, os_dma_busy, os_stop_flag;
void os_queue_key(uint8_t k);

static int on_song(const song_t *s) { return s->active && os_page == 0x47; }

uint16_t song_nowbar_of(void)
{
    uint16_t b = (os_transport_mode_flags & 0x15) ? os_bar_playing : os_bar_stopped;
    return b ? b : 1;
}

int song_rec_allowed(song_t *s)
{
    if (!on_song(s)) return 1;
    s->recrej = 1;
    return 0;
}

uint8_t song_stop_event(const song_t *s)
{
    os_stop_flag = 0;
    return on_song(s) ? 0x50 : 0;
}

int song_play_gate(song_t *s, uint8_t *key)
{
    if (!on_song(s) || (*key != 0x59 && *key != 0x5A)) return !os_dma_busy;
    if (s->stale || s->sempty || os_cur_seq_reg != T_SEQ) {
        s->playreq = 1;
        os_queue_key(0x7E);
        return 0;
    }
    if (*key == 0x59 && os_bar_stopped > os_seq_end) *key = 0x5A;
    return !os_dma_busy;
}

void song_counter(song_t *s)
{
    if (!on_song(s) || !s->inkey || !s->gmode || s->cur != 0x80 + s->song) return;
    if (song_nowbar_of() == s->lastnow) return;
    song_nowview(s);
    song_draw(s);
}
