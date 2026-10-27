.intel_syntax noprefix
.code16
.arch i186
.section .text
.global _start
_start:
 mov ax,word ptr [bp-2]
 pushf
 pusha
 push es
 cmp ax,128
 jae done
 push ax
 lcall 0xfbb0,0x220
 pop ax
 jc done
 mov bx,ax
 shl bx,4
 add bx,di
 mov word ptr es:[bx+208],0
 lcall 0x6c00,0x70
done:
 pop es
 popa
 popf
 pop di
 pop si
 leave
 retf
