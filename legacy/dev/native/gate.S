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

 mov ax,0x7a00
 mov es,ax
 xor di,di
 xor ax,ax
 mov cx,12288
 cld
 rep stosw
 mov dx,0xff30
 in ax,dx
 push ax
 mov ax,6
 out dx,ax
 mov ax,0x6000
 mov ds,ax
 mov ax,0x7e00
 mov es,ax
 xor si,si
 xor di,di
 mov cx,4096
 rep movsw
 pop ax
 out dx,ax
 mov ax,0x7a00
 mov es,ax
 mov word ptr es:[MAGIC],0x4244
 popf
 pop es
 pop ds
 popa
 retf

.org 0x1e0
stretch_guard:
 cmp word ptr ss:[bp-5476],0
 jne stretch_known
 mov word ptr ss:[bp-5462],0
 mov word ptr ss:[bp-5460],0
 mov word ptr ss:[bp-5302],1
 mov ax,-27
 retf
stretch_known:
 ljmp 0xb99a,0x0800
