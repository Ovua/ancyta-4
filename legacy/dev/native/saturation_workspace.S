.intel_syntax noprefix
.code16
.arch i186
.section .text
.global _start
_start:
 pushf
 push ax
 push bx
 push cx
 push dx
 push si
 push es
 lcall 0xf080,0x598
 lcall 0xfbb0,0x220
 lea di,[di+2688]
 sub di,bp
 pop es
 pop si
 pop dx
 pop cx
 pop bx
 pop ax
 popf
 ret
.org 0x40,0xff
.global sat_lookup
sat_lookup:
 push bx
 push cx
 push si
 push di
 push es
 mov si,bx
 lcall 0xfbb0,0x220
 add di,si
 mov dx,word ptr es:[di+2690]
 mov ax,word ptr es:[di+2688]
 pop es
 pop di
 pop si
 pop cx
 pop bx
 retf
