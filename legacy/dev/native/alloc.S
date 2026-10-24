.intel_syntax noprefix
.code16
.arch i186
.section .text
.global _start
_start:
 mov ax,word ptr [bp-2]
 pushf
 push ax
 lcall 0xb99a,3476
 pop ax
 pusha
 push es
 push ax
 mov bx,ax
 mov ax,5
 lcall 0xb99a,0x9c0
 pop ax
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
 cmp word ptr es:[di+2258],0
 jne done
 inc ax
 lea bx,[di+2280]
 mov cx,17
slot:
 cmp word ptr es:[bx],ax
 jne next
 mov word ptr es:[bx],0
next:
 add bx,24
 loop slot
done:
 pop es
 popa
 popf
 pop di
 pop si
 leave
 retf
