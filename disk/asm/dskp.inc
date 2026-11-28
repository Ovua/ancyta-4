dprev:  call 0x15DF:0x223E
        push 0x0DDF
        pop es
        push ds
        lds si,[bp+6]
        mov di,0x0410
        cld
        mov cx,4
        rep movsw
        mov al,' '
        mov cx,8
        rep stosb
        pop ds
        push word [bp+8]
        push word [bp+6]
        call 0xCEE6:0x0044
        add sp,4
        or ax,ax
        js .f
        mov si,ax
        push 18
        push si
        push 0x0DDF
        push 0x0420
        call 0xCF0C:0x0073
        add sp,8
        push ax
        push si
        call 0xCEE6:0x0086
        add sp,2
        pop ax
        or ax,ax
        jnz .f
        push ds
        push 0x0DDF
        pop ds
        push ds
        pop es
        mov si,0x0420+2
        mov cx,16
.u:     lodsb
        cmp al,'a'
        jb .v
        cmp al,'z'
        ja .v
        sub byte [si-1],32
.v:     loop .u
        mov si,0x0420+2
        mov di,0x0410
        mov cx,8
        repe cmpsb
        jne .g
        mov si,0x0420+2
        mov di,0x0410
        mov cl,16
        rep movsb
.g:     pop ds
.f:     call dk_find
        jnc .pl
        call dk_map
        push 0
        call 0xCF0C:0x0006
        add sp,2
        push word [bp+8]
        push word [bp+6]
        call 0xD7FA:0x000E
        add sp,4
        or ax,ax
        jnz .x
        call dk_map
        or bx,bx
        js .x
        mov [cs:0x607F],bx
        mov byte [cs:0x607E],1
        push ds
        lds si,[bp+6]
        mov di,0x04C0
        mov cx,20
        rep movsb
        pop ds
        xchg ax,bx
.pl:    push ax
        call 0xCFC6:0x0CE9
        add sp,2
        xor ax,ax
        retf
.x:     or ax,ax
        jnz .y
        dec ax
.y:     retf

dk_find:  push ds
        push 0x0DDF
        pop ds
        mov ax,0xA2AE
        mov es,ax
        mov bx,0x4800
        xor ax,ax
.l:     mov si,0x0410
        mov di,bx
        mov cx,8
        repe cmpsw
        je .e
        add bx,0x24
        inc ax
        cmp al,128
        jb .l
        stc
.e:     pop ds
        ret

dk_map:   push ds
        mov ax,0xA2AE
        mov ds,ax
        push 0x0DDF
        pop es
        mov si,0x4800
        mov di,0x0440
        mov bx,-1
        xor cx,cx
.l:     mov al,[si]
        add si,0x24
        or al,al
        jz .s
        cmp byte [es:di],0
        jne .s
        mov bx,cx
.s:     stosb
        inc cx
        cmp cl,128
        jb .l
        pop ds
        ret
