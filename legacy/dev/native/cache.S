.intel_syntax noprefix
.code16
.arch i186
.section .text
.global _start
_start:
 .byte 0xe9
 .word cache_load - . - 2
 nop
 .byte 0xe9
 .word cache_save - . - 2
 nop
 .byte 0xe9
 .word cache_clear - . - 2
 nop
 ljmp 0xf100,0xaa10
 .org 0x14,0xff
 .byte 0xe9
 .word guarded_scan - . - 2
cache_load:
 pusha
 push es
 cmp word ptr [bp-6826],0
 jne miss
 call 0x250
 jc miss
 mov ax,word ptr [bp-4]
 inc ax
 cmp word ptr es:[bx],ax
 jne miss
 lea si,[bp-32]
 mov cx,8
check:
 mov ax,word ptr ss:[si]
 cmp ax,word ptr es:[bx+2]
 jne miss
 add bx,2
 add si,2
 loop check
 mov ax,word ptr [bp-62]
 cmp ax,word ptr es:[bx+2]
 jne miss
 lea si,[bp-624]
 mov cx,240
unpack:
 mov al,byte ptr es:[di]
 mov ah,al
 and al,0xf0
 shl ah,4
 mov word ptr ss:[si],ax
 inc di
 add si,2
 loop unpack
 mov word ptr [bp-6864],1
 pop es
 popa
 clc
 retf
miss:
 pop es
 popa
 stc
 retf
cache_save:
 pusha
 push es
 cmp word ptr [bp-3302],0
 jne save_done
 cmp word ptr [bp-6826],0
 jne save_done
 call 0x250
 jc save_done
 mov ax,word ptr [bp-4]
 inc ax
 cmp word ptr es:[bx],ax
 je existing
 push bx
 mov bx,dx
 inc word ptr es:[bx+2256]
 pop bx
existing:
 mov word ptr es:[bx],ax
 lea si,[bp-32]
 mov cx,8
meta:
 mov ax,word ptr ss:[si]
 mov word ptr es:[bx+2],ax
 add si,2
 add bx,2
 loop meta
 mov ax,word ptr [bp-62]
 mov word ptr es:[bx+2],ax
 lea si,[bp-624]
 mov cx,240
pack:
 mov ax,word ptr ss:[si]
 and al,0xf0
 shr ah,4
 or al,ah
 mov byte ptr es:[di],al
 inc di
 add si,2
 loop pack
save_done:
 pop es
 popa
 retf
cache_clear:
 pusha
 push es
 lcall 0xfbb0,0x0220
 jc clear_done
 cmp word ptr es:[di+6878],0
 jne clear_done
 mov word ptr es:[di+2256],0
 lea bx,[di+2280]
 mov cx,17
zero:
 mov word ptr es:[bx],0
 add bx,24
 loop zero
clear_done:
 pop es
 popa
 retf
guarded_scan:
 pusha
 cmp word ptr ds:[0xa7ae],0
 jne busy
 lcall 0xd09d,5
 or ax,ax
 jnz busy
 lcall 0xf100,0x60
 popa
 retf
busy:
 mov word ptr [bp-6862],1
 mov word ptr [bp-110],1
 popa
 retf
