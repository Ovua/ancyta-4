.intel_syntax noprefix
.code16
.arch i186
.section .text
.include "dev55_symbols.inc"
.include "wave_job67.inc"
.global _start
_start:
 retf
.org 0x10
 jmp service_focus
.org 0x20
 jmp chop_header55
.org 0x30
 jmp chop_input55
.org 0x40
 jmp chop_fields55
.org 0x50
 jmp chop_preview55
.org 0x60
 jmp chop_lineage55
.org 0x70
 jmp wave_invalidate55
.org 0x80
 jmp native_page56
 .org 0x90
 jmp levels_prepare56
.org 0xa0
 jmp levels_scope56
.org 0xb0
 jmp levels_input56
.org 0xc0
 jmp levels_header56
.org 0xd0
 jmp levels_preview56
.org 0xe0
 jmp native_box_enter56
.org 0xf0
 jmp native_box_leave56
 .org 0x100
 jmp fx_clone58
 .org 0x110
 jmp fx_swap58
 .org 0x120
 jmp fx_delete58
 .org 0x130
 jmp fx_registry58
 .org 0x140
 jmp fx_geometry58
 .org 0x150
 jmp fx_stage58
 .org 0x160
 jmp fx_select58
 .org 0x170
 jmp fx_forget58
 .org 0x180
 jmp fx_allocated58
 .org 0x190
 jmp fx_enum58
 .org 0x1a0
 jmp fx_ui_load58
 .org 0x1b0
 jmp fx_config58
.org 0x1c0
 jmp editor_wait67
.org 0x1d0
 jmp editor_idle67
.org 0x1e0
 jmp wave_cancel67
.org 0x1f0
 jmp wave_start67
.org 0x200
 jmp editor_cancel_active67
.org 0x210
 jmp wave_page67
.org 0x220
 jmp diag_key68
.org 0x230
 jmp diag_idle68
.org 0x240
 jmp diag_overlay68
.org 0x250
 jmp diag_reset68
.org 0x260
 jmp diag_marker68

service_focus:
 pusha
 push es
 mov ax,[0x3350]
 cmp ax,4
 je focus_rate
 cmp ax,6
 je focus_name
 cmp ax,7
 je focus_dest
 cmp ax,8
 je focus_pad
 cmp ax,5
 jne focus_done
 mov bx,47
 mov dx,24
 mov si,14
 jmp focus_rect
focus_name:
 mov bx,35
 mov dx,16
 mov si,98
 jmp focus_rect
focus_dest:
 mov bx,53
 mov dx,32
 mov si,62
 jmp focus_rect
focus_pad:
 mov bx,29
 mov dx,40
 mov si,20
 jmp focus_rect
focus_rate:
 mov bx,47
 mov dx,16
 mov si,32
focus_rect:
 mov ax,0x7000
 mov es,ax
 mov di,8
focus_row:
 push bx
 mov cx,si
focus_pixel:
 push bx
 push cx
 mov ax,dx
 imul ax,ax,30
 mov cx,bx
 and cx,7
 shr bx,3
 add bx,ax
 mov al,1
 shl al,cl
 xor es:[bx+0x3800],al
 pop cx
 pop bx
 inc bx
 loop focus_pixel
 pop bx
 inc dx
 dec di
 jnz focus_row
focus_done:
 pop es
 popa
 retf

.include "editor55.S"
