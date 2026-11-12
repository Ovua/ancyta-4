FBO     equ 0x1591
font:   incbin "os/font.bin"
gx1:    dw 0
gy1:    dw 0
gx2:    dw 0
gy2:    dw 0

gon:    cmp byte [cs:gmode],0
        jne .f
        mov byte [cs:gmode],1
        OS 0xC4C8,0x0F5F
        ret
.f:     OS 0xC4C8,0x0F0D
        ret

goff:   cmp byte [cs:gmode],0
        je .x
        mov byte [cs:gmode],0
        OS 0xC4C8,0x0409
.x:     ret

fbclr:  push di
        push es
        push ds
        pop es
        mov di,FBO
        mov cx,960
        xor ax,ax
        cld
        rep stosw
        pop es
        pop di
        ret

pxa:    cmp cx,240
        jae .o
        cmp dx,64
        jae .o
        push cx
        mov di,dx
        imul di,di,30
        mov ax,cx
        shr ax,3
        add di,ax
        add di,FBO
        and cl,7
        mov al,80h
        shr al,cl
        pop cx
        clc
        ret
.o:     stc
        ret
pset:   push ax
        push di
        call pxa
        jc .x
        or [di],al
.x:     pop di
        pop ax
        ret
pclr:   push ax
        push di
        call pxa
        jc .x
        not al
        and [di],al
.x:     pop di
        pop ax
        ret
pxor:   push ax
        push di
        call pxa
        jc .x
        xor [di],al
.x:     pop di
        pop ax
        ret

rmode:  db 0
rectop: push ax
        push bx
        push cx
        push dx
        push si
        push di
        mov ax,[cs:gx1]
        mov bx,[cs:gx2]
        cmp ax,bx
        jg .x
        cmp bx,239
        jbe .c1
        mov bx,239
.c1:
        mov cx,ax
        and cl,7
        mov dl,0FFh
        shr dl,cl
        mov cx,bx
        and cl,7
        mov dh,80h
        sar dh,cl
        shr ax,3
        shr bx,3
        mov si,[cs:gy1]
.y:     cmp si,[cs:gy2]
        jg .x
        cmp si,63
        ja .x
        mov di,si
        imul di,di,30
        add di,FBO
        push di
        add di,ax
        mov cx,bx
        sub cx,ax
        jnz .multi
        mov ch,dl
        and ch,dh
        call .op
        jmp short .ny
.multi: push cx
        mov ch,dl
        call .op
        pop cx
        dec cx
.mid:   jcxz .last
        inc di
        push cx
        mov ch,0FFh
        call .op
        pop cx
        dec cx
        jmp short .mid
.last:  inc di
        mov ch,dh
        call .op
.ny:    pop di
        inc si
        jmp short .y
.x:     pop di
        pop si
        pop dx
        pop cx
        pop bx
        pop ax
        ret
.op:    cmp byte [cs:rmode],1
        je .so
        ja .xo
        not ch
        and [di],ch
        not ch
        ret
.so:    or [di],ch
        ret
.xo:    xor [di],ch
        ret
xorrect:
        mov byte [cs:rmode],2
        jmp rectop
clrrect:
        mov byte [cs:rmode],0
        jmp rectop

hrow:   push word [cs:gy1]
        push word [cs:gy2]
        mov [cs:gy1],ax
        mov [cs:gy2],ax
        mov byte [cs:rmode],1
        call rectop
        pop word [cs:gy2]
        pop word [cs:gy1]
        ret

frame:  push cx
        push dx
        mov ax,[cs:gy1]
        call hrow
        mov ax,[cs:gy2]
        call hrow
        mov cx,[cs:gx1]
        call .v
        mov cx,[cs:gx2]
        call .v
        pop dx
        pop cx
        ret
.v:     mov dx,[cs:gy1]
.v1:    cmp dx,[cs:gy2]
        jg .vx
        call pset
        inc dx
        jmp short .v1
.vx:    ret

hline:  push word [cs:gx1]
        push word [cs:gx2]
        mov [cs:gx1],cx
        mov [cs:gx2],bx
        mov ax,dx
        call hrow
        pop word [cs:gx2]
        pop word [cs:gx1]
        ret

vdot:   cmp dx,bx
        jg .x
        call pset
        add dx,2
        jmp short vdot
.x:     ret

gtext:  push si
        push di
.c:     mov al,[cs:si]
        or al,al
        jz .x
        lea di,[bx-5]
        cmp cx,di
        jg .x
        call gchar
        inc si
        add cx,6
        jmp short .c
.x:     pop di
        pop si
        ret

gchar:  push ax
        push bx
        push cx
        push dx
        push si
        push di
        cmp cx,235
        ja .x
        cmp dx,57
        ja .x
        cmp al,20h
        jb .q
        cmp al,7Fh
        jbe .ok
.q:     mov al,'?'
.ok:    sub al,20h
        xor ah,ah
        mov si,ax
        shl si,3
        sub si,ax
        add si,font
        mov di,dx
        imul di,di,30
        mov ax,cx
        shr ax,3
        add di,ax
        add di,FBO
        and cl,7
        mov bh,7
.r:     xor ax,ax
        mov ah,[cs:si]
        and ah,1Fh
        shl ax,3
        shr ax,cl
        or [di],ah
        cmp di,FBO+30*64-1
        jae .n
        or [di+1],al
.n:     inc si
        add di,30
        dec bh
        jnz .r
.x:     pop di
        pop si
        pop dx
        pop cx
        pop bx
        pop ax
        ret

fmtn:   push bx
        push dx
        push di
        mov di,buf+8
        mov byte [cs:di],0
        xor ch,ch
.l:     xor dx,dx
        mov bx,10
        div bx
        add dl,'0'
        dec di
        mov [cs:di],dl
        loop .l
        mov si,di
        pop di
        pop dx
        pop bx
        ret
