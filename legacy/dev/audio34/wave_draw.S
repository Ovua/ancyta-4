.intel_syntax noprefix
.code16
.arch i186
.section .text
.global _start
_start:
 pusha
 push es
 push ss
 pop es
 lea di,[bp-624]
 xor ax,ax
 mov cx,240
 cld
 rep stosw
 pop es
 popa
 retf
.org 0x20,0xff
vertical_span:
 pusha
 mov si,bx
 and bx,7
 push cx
 mov cx,bx
 mov bl,1
 shl bl,cl
 pop cx
 shr si,3
 mov ax,dx
 imul ax,ax,30
 add si,ax
 add si,bp
 sub si,3260
row:
 or byte ptr ss:[si],bl
 add si,30
 inc dx
 cmp dx,cx
 jle row
 popa
 retf
