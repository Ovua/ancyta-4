fx_clear_far:
 call clear_frame
 retf
fx_character_far:
 call character
 retf
fx_integer_far:
 call ui_integer
 retf
fx_outline_far:
 call outline
 retf
fx_flush_far:
 call flush
 retf
fx_mark_far:
 call defaults_mark
 retf
fx_rebuild_far:
 call rebuild_list
 retf
fx_load_far:
 call load_sound
 retf
fx_alpha_far:
 call native_alpha_selection
 retf
fx_descriptor_far:
 call chop_warm_descriptor
 retf
scan_wave:
 call scan_wave_native
 ret
fx_scan_far:
 call scan_wave
 retf
fx_scan_raw_far:
 call scan_wave_native
 retf
fx_store_far:
 call cache_store
 retf
fx_loading_far:
 call loading_draw
 retf

bpm_clear_current:
 SAVE
 mov word [bp+BPM_MANUAL],0
 mov ax,CACHE_SEG
 mov es,ax
 mov byte [es:11],0
 RESTORE
 ret

tempo_back:
 mov word [bp+PAGE],0
 mov word [bp+DIGITS],0
 call rebuild_list
 jmp chop_refresh
