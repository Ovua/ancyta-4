enc:    push si
        push di
        mov si,blob
        mov di,cbuf
        mov bx,cx
        add bx,blob
.l:     cmp si,bx
        jae .pad
        mov al,[cs:si]
        mov ah,[cs:si+1]
        mov dl,[cs:si+2]

        push bx
        mov bl,al
        shr bl,2
        add bl,'0'
        mov [cs:di],bl
        mov bl,al
        and bl,3
        shl bl,4
        mov bh,ah
        shr bh,4
        or bl,bh
        add bl,'0'
        mov [cs:di+1],bl
        mov bl,ah
        and bl,0Fh
        shl bl,2
        mov bh,dl
        shr bh,6
        or bl,bh
        add bl,'0'
        mov [cs:di+2],bl
        mov bl,dl
        and bl,3Fh
        add bl,'0'
        mov [cs:di+3],bl
        pop bx
        add si,3
        add di,4
        jmp short .l
.pad:   cmp di,cbuf+NTRK*16
        jae .x
        mov byte [cs:di],'0'
        inc di
        jmp short .pad
.x:     pop di
        pop si
        ret

dec6:   push si
        push di
        mov si,cbuf
        mov di,blob
.l:     cmp di,blob+BLOBMAX
        jae .ok
        mov cx,4
        xor dx,dx
        xor bx,bx
        xor ax,ax
.c:     mov al,[cs:si]
        sub al,'0'
        cmp al,63
        jbe .v6
        xor al,al
.v6:

        push cx
        mov cx,6
.sh:    shl word [cs:acc],1
        rcl byte [cs:acc+2],1
        loop .sh
        pop cx
        or [cs:acc],al
        inc si
        loop .c
        mov al,[cs:acc+2]
        mov [cs:di],al
        mov al,[cs:acc+1]
        mov [cs:di+1],al
        mov al,[cs:acc]
        mov [cs:di+2],al
        mov word [cs:acc],0
        mov byte [cs:acc+2],0
        add di,3
        jmp short .l
.ok:    clc
        jmp short .x
.bad:   stc
.x:     pop di
        pop si
        ret
acc:    db 0,0,0
