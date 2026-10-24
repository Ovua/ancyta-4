.intel_syntax noprefix
.code16
.arch i186
.section .text
.global _start
_start:
 jmp alpha_poll
.org 0x10
 jmp filter_entry
.org 0x20
 jmp filter_poll
.org 0x30
 jmp filter_footer
.org 0x40
 jmp filter_idle56
.org 0x50
 jmp grid_loading56
.org 0x58
 jmp grid_boxes56
.org 0x60
 jmp mixer_dispatch
.org 0x70
 jmp pattern_entry
.org 0x80
 jmp pattern_poll
.org 0x90
 jmp pattern_footer
.org 0xa0
 jmp prepare_sequence_edit
.org 0xb0
 jmp multi_menu_poll
.org 0xc0
 jmp multi_menu_footer
.org 0xd0
 jmp multi_input
.org 0xe0
 jmp multi_play
.org 0xf0
 jmp multi_stop

alpha_poll:
 pusha
 push es
 mov ax,0
 mov es,ax
 xor si,si
1:
 mov al,es:[si+0x6b43]
 mov cs:[si+saved_footer],al
 inc si
 cmp si,40
 jb 1b
 mov si,offset clipboard_footer
 call footer_text
 call alpha_cursor
 pop es
 popa
 lcall 0xd6e0,0
 cmp ax,0x78
 je alpha_copy
 cmp ax,0x79
 je alpha_paste
 jmp alpha_return
alpha_copy:
 pusha
 push es
 xor cx,cx
 mov cl,[0x7d77]
 cmp cx,1
 jb alpha_copy_done
 cmp cx,40
 ja alpha_copy_done
 xor si,si
2:
 mov al,[si+0x7d4a]
 mov cs:[si+clipboard],al
 inc si
 loop 2b
 mov byte ptr cs:[si+clipboard],0
 mov byte ptr cs:[clipboard_valid],1
alpha_copy_done:
 pop es
 popa
 xor ax,ax
 jmp alpha_return
alpha_paste:
 pusha
 cmp byte ptr cs:[clipboard_valid],0
 je alpha_paste_done
 cmp byte ptr [0x7d77],1
 jb alpha_paste_done
 cmp byte ptr [0x7d77],40
 ja alpha_paste_done
 mov byte ptr [0x7d74],1
 push cs
 push offset clipboard
 lcall 0xb060,0x8e6
 add sp,4
alpha_paste_done:
 popa
 xor ax,ax
alpha_return:
 pusha
 push es
 mov si,offset saved_footer
 call footer_text
 call alpha_cursor
 pop es
 popa
 retf
alpha_cursor:
 xor ax,ax
 mov al,[0x7d75]
 add al,[0x7d73]
 push ax
 mov al,[0x7d76]
 push ax
 lcall 0xb1b1,0x26
 add sp,4
 ret
footer_text:
 push 0
 push 7
 lcall 0xb1b1,0x26
 add sp,4
 push cs
 push si
 lcall 0xb1b1,0x5b
 add sp,4
 ret
clipboard_footer:
 .asciz "[Copy]    [Paste]    ENTER:OK  MAIN:Back"

mixer_dispatch:
 cmp bx,6
 jne 1f
mix_batch_again:
 lcall 0xc4c8,0x1860
 or ax,ax
 jz mix_batch_again
 mov dl,al
 ljmp 0xc4c8,0x94
1:
 ljmp 0xfbb0,320

filter_entry:
 mov byte ptr cs:[filter_active56],1
 mov byte ptr cs:[filter_render_valid56],0
 mov ax,1
 lcall 0xfbb0,496
 mov byte ptr cs:[filter_all],0
 mov byte ptr cs:[filter_valid],0
 mov ax,1
 lcall 0xfbb0,512
 lcall 0xc887,0xef3
 push ax
 mov byte ptr cs:[filter_active56],0
 xor ax,ax
 lcall 0xfbb0,496
 int 0x43
 xor ax,ax
 lcall 0xfbb0,512
 pop ax
 retf
filter_footer:
 pusha
 push es
 mov si,offset filter_pad_keys
 cmp byte ptr cs:[filter_all],0
 je 1f
 mov si,offset filter_all_keys
1:
 call footer_text
 pop es
 popa
 retf
filter_poll:
 pusha
 push es
 mov ax,ss:[bp-3]
 cmp ax,cs:[filter_identity]
 jne filter_baseline
 cmp byte ptr cs:[filter_valid],0
 je filter_baseline
 cmp byte ptr cs:[filter_all],0
 je filter_baseline
 xor si,si
filter_parameter:
 mov bx,bp
 sub bx,si
 mov dl,ss:[bx-4]
 cmp dl,cs:[si+filter_old]
 je filter_next
 xor ax,ax
 mov al,cs:[si+filter_offsets]
 les bx,[0xe5f9]
 add bx,0x3e
 add bx,ax
 mov cx,64
filter_write:
 mov es:[bx],dl
 add bx,24
 loop filter_write
filter_next:
 inc si
 cmp si,6
 jb filter_parameter
filter_baseline:
 mov ax,ss:[bp-3]
 mov cs:[filter_identity],ax
 mov byte ptr cs:[filter_valid],1
 xor si,si
filter_save:
 mov bx,bp
 sub bx,si
 mov al,ss:[bx-4]
 mov cs:[si+filter_old],al
 inc si
 cmp si,6
 jb filter_save
 pop es
 popa
filter_wait:
 push 0x84
 lcall 0xb060,0x35d
 add sp,2
 cmp ax,0x79
 jne filter_poll_done
 xor byte ptr cs:[filter_all],1
 push cs
 call filter_footer
 jmp filter_wait
filter_poll_done:
 cmp ax,0x7a
 jne 1f
 call filter_reset56
 xor ax,ax
1:retf
filter_offsets:
 .byte 14,22,15,16,17,18
filter_pad_keys:
 .asciz "PLAY      PAD       RESET     BACK"
filter_all_keys:
 .asciz "PLAY      ALL       RESET     BACK"

pattern_entry:
 mov byte ptr cs:[filter_active56],2
 mov byte ptr cs:[filter_render_valid56],0
 lcall 0x6c00,0xe0
 mov byte ptr cs:[pattern_mode],1
 mov word ptr cs:[pattern_edit],0
 lcall 0xb060,0xd
 lcall 0xb1b1,2
 mov byte ptr [0xd7ca],0
 mov byte ptr [0xd7cb],0x47
 lcall 0xe704,7
 lcall 0xb3fd,6
 mov byte ptr cs:[filter_active56],0
 lcall 0x6c00,0xf0
 mov byte ptr cs:[pattern_mode],0
 cmp word ptr cs:[pattern_edit],0
 je pattern_done
 lcall 0xe704,0x81
 mov byte ptr [0x8c8b],0
 push 1
 push word ptr cs:[pattern_edit]
 push ds
 push 0x9208
 lcall 0xe521,6
 add sp,8
 lcall 0xde32,0xf
 lcall 0xe688,0x68
 or byte ptr [0x9748],0x40
 or byte ptr [0x9749],0x80
 mov ax,0x4d
pattern_done:
 retf
pattern_poll:
 push 4
 lcall 0xb060,0x35d
 add sp,2
 cmp byte ptr cs:[pattern_mode],0
 je pattern_poll_done
 cmp ax,0x79
 jne pattern_poll_done

 cmp word ptr [0xa7ae],0
 jne pattern_ignore
 mov ax,ss:[bp-6]
 cmp ax,1
 jb pattern_ignore
 cmp ax,99
 ja pattern_ignore
 mov cs:[pattern_edit],ax
 mov ax,0x4d
 jmp pattern_poll_done
pattern_ignore:
 jmp pattern_poll
pattern_poll_done:
 retf
pattern_footer:
 cmp byte ptr cs:[pattern_mode],0
 jne 1f
 ljmp 0xb1b1,0x5b
1:
 pusha
 push es
 mov si,offset pattern_keys
 call footer_text
 pop es
 popa
 retf
pattern_keys:
 .asciz "INS/DEL   EDIT PTN  STEP-1    STEP+1"

prepare_sequence_edit:
 pusha
 push es
 cmp byte ptr [0x9208],0
 je sequence_edit_ready
 push 0
 xor ax,ax
 mov al,[0x8c8c]
 push ax
 push ds
 push 0x9208
 lcall 0xe521,6
 add sp,8
 cmp byte ptr [0x9208],0
 je sequence_edit_ready
 or ax,ax
 js 1f
 mov ax,-3
1:
 push ax
 lcall 0xb3c7,7
 add sp,2
 pop es
 popa
 stc
 retf
sequence_edit_ready:
 pop es
 popa
 clc
 retf

.include "multi_midi.S"
.include "workflow56.S"

.org 0xf00
clipboard_valid: .byte 0
clipboard: .space 41,0
saved_footer: .space 41,0
filter_all: .byte 0
filter_valid: .byte 0
filter_identity: .word 0
filter_old: .space 6,0
pattern_mode: .byte 0
pattern_edit: .word 0
.org 0xf70
multi_active: .byte 0
multi_track: .byte 0
multi_sequence: .byte 0
