.intel_syntax noprefix
.code16
.arch i186
.section .text
.global _start
_start:
read_page64:
 push si
 xor si,si
 jmp page_io64
write_page64:
 push si
 mov si,1
page_io64:

 push es
 push bx
 xor bx,bx
 mov es,bx
 push word ptr es:[0x58]
 push word ptr es:[0x5a]
 mov word ptr es:[0x58],offset normal64
 mov word ptr es:[0x5a],cs
 .byte 0x0f,0xf0,0x16
normal64:
 mov bx,ax
 in ax,dx
 and ax,0x3ff
 test si,si
 jz normal_done64
 xchg ax,bx
 out dx,ax
 mov ax,bx
normal_done64:
 .byte 0x0f,0xe0,0x16
expanded64:
 pop word ptr es:[0x5a]
 pop word ptr es:[0x58]
 pop bx
 pop es
 pop si
 retf
