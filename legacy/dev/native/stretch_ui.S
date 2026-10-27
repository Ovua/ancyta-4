.intel_syntax noprefix
.code16
.arch i186
.section .text
.global _start
_start:
 mov ax,cs
 mov es,ax
 mov bx,0x40
 mov cx,5
 retf
.org 0x10
 jmp draw_stretch
.org 0x20
 jmp sync_tempo
.org 0x40

 .word target,-5300,20,300
 .word source,-5476,20,300
 .word attacks,-6970,0,3
 .word density,-6972,0,2
 .word texture,-6974,0,1
target: .asciz "TARGET BPM:"
source: .asciz "SOURCE BPM:"
attacks: .asciz "ATTACKS:"
density: .asciz "OVERLAP:"
texture: .asciz "TEXTURE:"
sync_label: .asciz "BPM SYNC"
next_page: .asciz "1/2"
last_page: .asciz "2/2"
unknown: .asciz "--"
attack_names: .word normal,off,soft,sharp
density_names: .word fast,fine,dense
texture_names: .word natural,grain
normal: .asciz "AUTO"
off: .asciz "OFF"
soft: .asciz "SOFT"
sharp: .asciz "SHARP"
fast: .asciz "FAST"
fine: .asciz "FINE"
dense: .asciz "DENSE"
natural: .asciz "NATURAL"
grain: .asciz "GRAIN"

draw_stretch:
 pusha
 push es
 mov di,ss:[bp-5302]
 and di,0xfffc
 mov dx,14
row:
 mov bx,di
 shl bx,3
 mov si,cs:[bx+0x40]
 push bx
 mov bx,3
 call text
 pop bx
 mov si,cs:[bx+0x42]
 mov ax,ss:[bp+si]
 mov bx,144
 cmp word ptr ss:[bp-3356],0
 je stored
 cmp di,ss:[bp-5302]
 jne stored
 mov ax,ss:[bp-3354]
 jmp numeric
stored:
 cmp di,1
 jne enum_value
 or ax,ax
 jnz numeric
 mov si,offset unknown
 call text
 jmp focus
enum_value:
 cmp di,2
 jb numeric
 mov si,ax
 shl si,1
 cmp di,2
 jne density_value
 mov si,cs:[si+attack_names]
 jmp enum_draw
density_value:
 cmp di,3
 jne texture_value
 mov si,cs:[si+density_names]
 jmp enum_draw
texture_value:
 mov si,cs:[si+texture_names]
enum_draw:
 call text
 jmp focus
numeric:
 call number
focus:
 cmp di,ss:[bp-5302]
 jne next_row
 push dx
 dec dx
 mov bx,143
 mov cx,85
 mov ax,9
 lcall 0xf100,24
 pop dx
next_row:
 add dx,10
 inc di
 cmp di,5
 jae footer
 cmp dx,54
 jb row
footer:

 mov bx,214
 mov dx,2
 mov si,offset next_page
 cmp word ptr ss:[bp-5302],4
 jb page_label
 mov si,offset last_page
page_label:
 call text
 pop es
 popa
 retf

number:
 pusha
 mov cx,0
 mov si,10
digits:
 push dx
 xor dx,dx
 div si
 mov si,dx
 pop dx
 push si
 inc cx
 mov si,10
 or ax,ax
 jnz digits
print_digits:
 pop ax
 add al,48
 call char
 add bx,6
 loop print_digits
 popa
 ret
text:
 pusha
text_loop:
 mov al,cs:[si]
 inc si
 or al,al
 jz text_done
 call char
 add bx,6
 jmp text_loop
text_done:
 popa
 ret
char:
 push bp
 sub bp,3612
 mov ah,5
 lcall 0xfbb0,0x2880
 pop bp
 ret

.org 0x300
footer_overlay:
 cmp word ptr ss:[bp-5298],2
 je footer_allowed58
 cmp word ptr ss:[bp-5298],4
 je footer_allowed58
 cmp word ptr ss:[bp-5298],5
 jne footer_done
footer_allowed58:
 cmp word ptr ss:[bp-10],10
 jne footer_done
 cmp word ptr ss:[bp-5342],0
 jne footer_done
 pusha
 mov bx,127
 mov dx,56
 mov si,offset reset_label58
 call footer_text54
 cmp word ptr ss:[bp-5298],2
 jne footer_pop58
 mov bx,64
 mov dx,56
 mov si,offset sync_label
 call footer_text54
footer_pop58:
 popa
footer_done:
 retf

sync_tempo:
 cmp word ptr ss:[bp-5298],2
 jne sync_done

 mov ax,[0x8c85]
 add ax,5
 xor dx,dx
 mov cx,10
 div cx
 cmp ax,20
 jb sync_done
 cmp ax,300
 ja sync_done
 mov ss:[bp-5300],ax
 mov word ptr ss:[bp-3356],0
 mov word ptr ss:[bp-5462],1
 mov word ptr ss:[bp-5340],1
 mov word ptr ss:[bp-92],0
sync_done:
 retf

footer_text54:
 pusha
1:mov al,cs:[si]
 inc si
 test al,al
 jz 2f
 lcall 0x7000,0x60
 add bx,6
 jmp 1b
2:popa
 ret

reset_label58: .asciz "RESET"
.org 0x400
.include "fx58_manager.S"
