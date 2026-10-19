.intel_syntax noprefix
.code16
.arch i186
.section .text
.global _start
_start:
 lcall 0xfbb0, 0x0220
 jc fail
 cmp word ptr es:[di+2258],0
 jne fail
 mov dx,di
 lea bx,[di+2280]
 mov ax,word ptr [bp-4]
 inc ax
 xor si,si
search:
 cmp word ptr es:[bx],ax
 je found
 add bx,24
 inc si
 cmp si,17
 jb search
 mov bx,dx
 mov si,word ptr es:[bx+2256]
 cmp si,17
 jb found
 xor si,si
 mov word ptr es:[bx+2256],si
found:
 imul bx,si,24
 add bx,dx
 add bx,2280
 imul di,si,240
 add di,dx
 add di,2688
 clc
 ret
fail:
 stc
 ret
