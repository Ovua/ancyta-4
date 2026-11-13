lpfedit:
        add sp,4
        push bx
        cmp bx,4
        jb .go
        cmp bx,14
        ja .go
        mov cl,[cs:lpfsc]
        sub cl,98
        jbe .go
        push si
        push di
        mov si,bx
        shr si,1
        mov di,bp
        sub di,si
        mov dl,[ss:di-2]
        mov di,[cs:bx+lpfoff-4]
        cmp cl,6
        je .allp
        les bx,[0xE5F9]
        cmp cl,5
        jne .bank
        add di,35*0x18
        call lpfn64
        jmp short .end
.bank:  dec cl
        shl cl,4
        mov ch,0
        mov si,cx
.bk:    push dx
        push es
        push bx
        push si
        call 0xD9F2:0x000C
        add sp,2
        pop bx
        pop es
        pop dx
        cmp ax,35
        jb .bn
        cmp ax,98
        ja .bn
        imul ax,ax,0x18
        add ax,di
        push bx
        add bx,ax
        mov [es:bx],dl
        pop bx
.bn:    inc si
        test si,15
        jnz .bk
        jmp short .end
.allp:  add di,35*0x18
        xor si,si
.pl:    push dx
        push si
        call 0xDA04:0x002B
        add sp,2
        mov bx,ax
        mov es,dx
        or ax,dx
        pop dx
        jz .end
        call lpfn64
        inc si
        cmp si,24
        jb .pl
.end:   pop di
        pop si
        pop bx
        push 0xC887
        push 0x12C3
        retf
.go:    pop bx
        push 0xC887
        mov ax,0xC887
        mov es,ax
        push word [es:bx+0x1307]
        retf

lpfn64: push bx
        mov cx,64
.l:     mov [es:bx+di],dl
        add bx,0x18
        loop .l
        pop bx
        ret

lpfoff: dw -0x2FC, -0x2F4, -0x2FB, -0x2FA, -0x2F9, -0x2F8
