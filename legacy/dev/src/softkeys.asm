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
 mov dx,57
 mov di,4
.slot:
 mov cx,10
.char:
 mov al,[cs:si]
 inc si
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
 pusha
 push es
 and ax,255
 cmp ax,32
 jb .done
 cmp ax,126
 ja .done
 sub ax,32
 mov cx,6
 push dx
 mul cx
 pop dx
 mov si,ax
 mov ax,0xb99a
 mov es,ax
 mov di,5
.row:
 mov al,[es:si+0x12c0]
 inc si
 mov cx,5
 push bx
.bit:
 test al,16
 jz .skip
 call pixel
.skip:
 shl al,1
 inc bx
 loop .bit
 pop bx
 inc dx
 dec di
 jnz .row
.done:
 cmp word [bp+LSTATE],2
 jne .restore
 call 0xb99a:0x100c
.restore:
 pop es
 popa
 ret
