fx_open:
 call commit_number
 call pad_gate_on
 mov word [bp+PAGE],6
 push es
 mov ax,CACHE_SEG
 mov es,ax
 xor ax,ax
 cmp word [bp+COUNT],0
 je .bpm_ready
 cmp word [bp+STATUS],0
 jne .bpm_ready
 mov al,[es:11]
.bpm_ready:
 pop es
 call 0xb99a:7
 jmp chop_refresh
fx_key:
 call 0xb99a:10
 cmp ax,1
 je chop_refresh
 cmp ax,2
 je .back
 cmp ax,3
 je chop_refresh
 or ax,ax
 jz input_wait
 mov [bp+EXITKEY],ax
 jmp leave_wave
.back:
 call pad_gate_off
 mov word [bp+PAGE],4
 mov ax,[bp-800]
 mov si,[bp-724]
 mov cx,[bp-614]
 push ax
 push si
 push cx
 call load_sound
 pop cx
 pop si
 pop ax
 jcxz .no_source_change
 call 0xb99a:22
.no_source_change:
 jmp chop_refresh
fx_draw:
 call 0xb99a:13
 ret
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
fx_keep_far:
 call 0xc887:0x1c6e
 retf
fx_warm_far:
 call 0xc887:0x1c71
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
fx_rename_far:
 call rename_native_input
 xor ax,ax
 int 0x43
 push word [0xe40a]
 call 0xb99a:0x2d4d
 add sp,2
 push ax
 mov byte [0xd7ca],6
 mov byte [0x7664],1
 call pad_gate_off
 call graphics
 pop ax
 retf
fx_descriptor_far:
 call chop_warm_descriptor
 retf
fx_scan_far:
 call scan_wave
 retf
fx_store_far:
 call cache_store
 retf
fx_loading_far:
 call loading_draw
 retf
