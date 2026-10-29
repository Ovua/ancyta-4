chop_position:
 push bx
 push cx
 push si
 push di
 push es
 cmp byte [0x9757],0
 jne .absent
 pushf
 cli
 mov ax,0xfb00
 mov es,ax
 les bx,[es:0x0846]
 cmp word [es:bx],1
 jb .locked
 cmp word [es:bx+2],0xffff
 jne .locked
 call 0xd1f7:0x0126
 popf
 or ax,ax
 jnz .absent
 mov si,[bp+PLAY_VOICE]
 cmp si,32
 jae .search
 call lazy_voice_position
 jnc .found
.search:
 xor si,si
 mov bx,0xffff
 mov cx,bx
 mov di,bx
.voice:
 call lazy_voice_position
 jc .next
 cmp dx,cx
 ja .next
 jb .earlier
 cmp ax,di
 jae .next
.earlier:
 mov bx,si
 mov cx,dx
 mov di,ax
.next:
 inc si
 cmp si,32
 jb .voice
 cmp bx,32
 jae .release_absent
 mov si,bx
 mov ax,di
 mov dx,cx
.found:
 mov [bp+PLAY_VOICE],si
 push ax
 push dx
 call 0xd1f7:0x012f
 pop dx
 pop ax
 clc
 jmp .return
.release_absent:
 call 0xd1f7:0x012f
.absent:
 stc
 jmp .return
.locked:
 popf
 jmp .absent
.return:
 pop es
 pop di
 pop si
 pop cx
 pop bx
 ret
lazy_voice_position:
 call cursor_voice
 jc .absent
 cmp dx,[bp+START+2]
 jb .absent
 ja .upper
 cmp ax,[bp+START]
 jb .absent
.upper:
 cmp dx,[bp+END+2]
 ja .absent
 jb .valid
 cmp ax,[bp+END]
 jae .absent
.valid:
 clc
 ret
.absent:
 stc
 ret
