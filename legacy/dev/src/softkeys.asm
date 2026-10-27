softkeys:
 pusha
 xor bx,bx
.frame:
 push bx
 mov cx,59
.horizontal:
 mov dx,55
 call pixel
 mov dx,63
 call pixel
 inc bx
 loop .horizontal
 pop bx
 mov dx,56
.vertical:
 call pixel
 add bx,58
 call pixel
 sub bx,58
 inc dx
 cmp dx,63
 jb .vertical
 add bx,60
 cmp bx,240
 jb .frame
 mov bx,4
 mov dx,56
 mov di,4
.slot:
 mov cx,10
.char:
 mov al,[cs:si]
 test al,al
 jz .blank
 inc si
 jmp .ready
.blank:
 mov al,32
.ready:
 cmp cx,1
 je .skip
 call footer_character
.skip:
 add bx,6
 loop .char
 dec di
 jnz .slot
 popa
 ret

footer_character:
 call 0x7000:0x60
 ret
