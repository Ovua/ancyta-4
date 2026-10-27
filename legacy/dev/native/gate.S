.intel_syntax noprefix
.code16
.arch i186
.section .text
.include "bpm.inc"
.global _start
_start:
 jmp gate
.org 0x10
 jmp install
gate:
 push bx
 push cx
 push si
 push di
 push bp
 push ds
 push es
 push ax
 lcall 0xfbb0,544
 pop ax
 jc missing
 push ax
 push cx
 mov cx,es:[di+2258]
 mov ax,0x7a00
 mov es,ax
 xor di,di
 mov es:[di+2258],cx
 pop cx
 pop ax
 cmp word ptr es:[di+MAGIC],0x4244
 jne missing
 push ax
 mov ax,0x8010
 mov ds,ax
 pop ax
 lcall 0x7e00,0
 jmp returned
missing:
 xor ax,ax
 xor dx,dx
returned:
 pop es
 pop ds
 pop bp
 pop di
 pop si
 pop cx
 pop bx
 retf
install:
 pusha
 push ds
 push es
 pushf
 cli

 mov ax,0x7000
 mov es,ax
 xor di,di
 xor ax,ax
 mov cx,32768
 cld
 rep stosw

 mov ax,6
 call select_rom_page
 push ax
 mov ax,0x6000
 mov ds,ax
 mov ax,0x7e00
 mov es,ax
 xor si,si
 xor di,di
 mov cx,4096
 rep movsw
 mov ax,0x7900
 mov es,ax
 mov si,0x2000
 xor di,di
 mov cx,2048
 rep movsw
 mov ax,0x7800
 mov es,ax
 mov si,0x3000
 xor di,di
 mov cx,2048
 rep movsw

 mov ax,7
 call select_rom_page
 mov ax,0x7400
 mov es,ax
 xor si,si
 xor di,di
 mov cx,8192
 rep movsw
 mov ax,10
 call select_rom_page
 mov ax,0x7000
 mov es,ax
 xor si,si
 xor di,di
 mov cx,8192
 rep movsw
 mov ax,11
 call select_rom_page
 mov ax,0x6c00
 mov es,ax
 xor si,si
 xor di,di
 mov cx,8192
 rep movsw
 pop ax
 call select_rom_page
 mov ax,0x7a00
 mov es,ax
 mov word ptr es:[MAGIC],0x4244
 popf
 pop es
 pop ds
 popa
 retf

select_rom_page:
 push dx
 push es
 push bx
 xor bx,bx
 mov es,bx
 push word ptr es:[0x54]
 push word ptr es:[0x56]
 mov word ptr es:[0x54],offset page_normal
 mov word ptr es:[0x56],cs
 .byte 0x0f,0xf0,0x15
page_normal:
 mov dx,0xff30
 mov bx,ax
 in ax,dx
 and ax,0x03ff
 xchg ax,bx
 out dx,ax
 mov ax,bx
 .byte 0x0f,0xe0,0x15
page_expanded:
 pop word ptr es:[0x56]
 pop word ptr es:[0x54]
 pop bx
 pop es
 pop dx
 ret

.org 0x1e0
stretch_guard:
 cmp word ptr ss:[bp-5476],20
 jb stretch_source_unknown
 cmp word ptr ss:[bp-5476],300
 jbe stretch_target_check
stretch_source_unknown:
 mov word ptr ss:[bp-5462],0
 mov word ptr ss:[bp-5460],0
 mov word ptr ss:[bp-5302],1
 mov ax,-27
 retf
stretch_target_check:
 cmp word ptr ss:[bp-5300],20
 jb stretch_target_unknown
 cmp word ptr ss:[bp-5300],300
 jbe stretch_known
stretch_target_unknown:
 mov word ptr ss:[bp-5462],0
 mov word ptr ss:[bp-5460],0
 mov word ptr ss:[bp-5302],0
 mov ax,-28
 retf
stretch_known:
 ljmp 0xb99a,0x0800

.include "core_symbols.inc"
.org 0x280
rom_native_keep:
 pushf
 call native_service_ready
 jc 1f
 popf
 ljmp 0x7e00,CORE_NATIVE_KEEP
1:popf
 lcall 0xd0c0,0x086f
 retf
rom_native_save_entry:
 pushf
 call native_service_ready
 jc 1f
 popf
 ljmp 0x7e00,CORE_NATIVE_SAVE_ENTRY
1:popf
 push bp
 mov bp,sp
 sub sp,0x20
 ljmp 0xe905,0x004f
rom_native_save_close:
 pushf
 call native_service_ready
 jc 1f
 popf
 ljmp 0x7e00,CORE_NATIVE_SAVE_CLOSE
1:popf
 ljmp 0xcee6,0x0086
rom_native_load_success:
 pushf
 call native_service_ready
 jc 1f
 popf
 ljmp 0x7e00,CORE_NATIVE_LOAD_SUCCESS
1:popf
 xor ax,ax
 pop di
 pop si
 leave
 retf
native_service_ready:
 pusha
 push ds
 push es
 lcall 0xfbb0,544
 jc native_not_ready
 mov ax,0x7a00
 mov es,ax
 cmp word ptr es:[MAGIC],0x4244
 jne native_not_ready
 mov ax,0x7e00
 mov es,ax
 cmp word ptr es:[0],CORE_FIRST_WORD
 jne native_not_ready
 pop es
 pop ds
 popa
 clc
 ret
native_not_ready:
 pop es
 pop ds
 popa
 stc
 ret

rom_global_input:
 push bp
 mov bp,sp
 push word ptr ss:[bp+6]
 push cs
 call global_input_native
 add sp,2
 cmp byte ptr ss:[bp+6],0x23
 je global_stop
 cmp byte ptr ss:[bp+6],0x58
 jne global_input_done
global_stop:
 pushf
 pusha
 push ds
 push es
 mov ax,0x8010
 mov ds,ax
 call native_service_ready
 jc 1f
 lcall 0x6c00,0x200
1: lcall 0xda43,2
 lcall 0xdd8a,0xe
 lcall 0xfbb0,416
 xor si,si
all_sound_off_loop:
 push si
 lcall 0xd21f,8
 add sp,2
 inc si
 cmp si,32
 jb all_sound_off_loop
 pop es
 pop ds
 popa
 popf
global_input_done:
 pop bp
 retf

global_input_native:
 push bp
 mov bp,sp
 sub sp,0x10
 push si
 push di
 ljmp 0xde5c,0x16

rom_alpha_poll:
 pushf
 call native_service_ready
 jc alpha_native
 popf
 ljmp 0x7800,0
alpha_native:
 popf
 ljmp 0xd6e0,0

rom_multi_input:
 pushf
 push ax
 push es
 mov ax,0x7800
 mov es,ax
 cmp byte ptr es:[0xf70],1
 pop es
 pop ax
 jne multi_input_original
 call native_service_ready
 jc multi_input_original
 popf
 ljmp 0x7800,0xd0
multi_input_original:
 popf
 push bp
 mov bp,sp
 sub sp,8
 ljmp 0xda43,0x362
rom_multi_play:
 pushf
 push bp
 mov bp,sp
 cmp word ptr ss:[bp+12],10
 pop bp
 jne multi_play_original
 call native_service_ready
 jc multi_play_original
 popf
 ljmp 0x7800,0xe0
multi_play_original:
 popf
 push bp
 mov bp,sp
 push es
 push si
 ljmp 0xdce4,0x11
rom_multi_stop:
 pushf
 push ax
 push es
 mov ax,0x7800
 mov es,ax
 cmp byte ptr es:[0xf70],1
 pop es
 pop ax
 jne multi_stop_original
 call native_service_ready
 jc multi_stop_original
 popf
 ljmp 0x7800,0xf0
multi_stop_original:
 popf
 ljmp 0xda43,2

rom_rate_reset:
 pushf
 call native_service_ready
 jc 1f
 lcall 0x6c00,0x180
 lcall 0x7400,0x90
1:popf
 retf
rom_rate_pitch:
 pushf
 call native_service_ready
 jc 1f
 popf
 ljmp 0x7400,0x20
1:popf
 mov ax,[bx+0x7164]
 mov ss:[bp-0x47],ax
 retf

rom_rate_native_copy:
 pushf
 pusha
 call native_service_ready
 jc 1f
 mov ax,si
 xor dx,dx
 mov cx,36
 div cx
 mov bx,ax
 mov ax,di
 xor dx,dx
 div cx
 lcall 0x7400,0x80
1:popa
 popf
 mov al,es:[si+0x4812]
 retf

rom_audio_voice:
 pushf
 call native_service_ready
 jc 1f
 popf
 ljmp 0x7400,0xf0
1:popf
 mov bx,ss:[bp-2]
 add bx,0x20
 retf

rom_audio_transport:
 pushf
 call native_service_ready
 jc 1f
 popf
 lcall 0x7400,0x100
 jc 2f
 jmp 3f
1:popf
3:cmp byte ptr [0x8623],0
 ljmp 0xdca2,9
2:retf

rom_fx_enum:
 call native_service_ready
 jc 1f
 lcall 0x6c00,0x190
 retf
1:cmp byte ptr es:[bx+0x4800],0
 retf
rom_fx_deleted:
 call native_service_ready
 jc 1f
 lcall 0x6c00,0x1900
1:xor ax,ax
 pop di
 pop si
 leave
 retf
