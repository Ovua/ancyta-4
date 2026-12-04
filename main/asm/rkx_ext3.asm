bits 16
cpu 386
org 0xA300
        push bp
        push es
        call 0x9808
        mov si,0x1a57
        mov ax,0x100
        call 0x9828
        mov si,0x1add
        mov ax,0x200
        call 0x9828
        pushf
        cli
        mov ax,[0x8e1e]
        mov dx,ax
        shr ax,byte 0x4
        add ax,[0x8e20]
        db 0x73,0x03
        jmp 0xa492
        add ax,byte +0x3
        db 0x73,0x03
        jmp 0xa492
        mov [cs:0x1d0a],ax
        mov bx,[0x8e2a]
        mov [cs:0x1d0e],bx
        shr bx,byte 0x4
        add bx,[0x8e2c]
        db 0x73,0x03
        jmp 0xa492
        sub bx,byte +0x2
        cmp ax,0x19df
        db 0x73,0x03
        jmp 0xa492
        cmp bx,0x6ffc
        db 0x76,0x03
        jmp 0xa492
        cmp ax,bx
        db 0x72,0x03
        jmp 0xa492
        mov [cs:0x1d0c],bx
        mov dx,[0x8e2c]
        mov [cs:0x1d10],dx
        mov word [0x8e2a],0x0
        mov [0x8e2c],ax
        popf
        sub bx,ax
        shr bx,byte 0x6
        mov [cs:0x1d1a],bx
        mov word [cs:0x1d12],0x0
        call 0xa4e4
        db 0x72,0x72
        xor bp,bp
        mov si,0x1e07
        mov ax,0x300
        call 0x9828
        mov ax,bp
        shr ax,1
        inc ax
        call 0x983a
        mov si,[cs:0x1d0a]
        mov es,si
        xor di,di
        call 0xa4a2
        mov [es:di],ax
        add di,byte +0x2
        cmp di,byte +0x10
        db 0x72,0xF2
        inc si
        cmp si,[cs:0x1d0c]
        db 0x72,0xE6
        mov si,[cs:0x1d0a]
        mov es,si
        xor di,di
        call 0xa4a2
        cmp [es:di],ax
        db 0x75,0x1A
        add di,byte +0x2
        cmp di,byte +0x10
        db 0x72,0xF0
        inc si
        cmp si,[cs:0x1d0c]
        db 0x72,0xE4
        add bp,byte +0x2
        cmp bp,byte +0x4e
        db 0x72,0xA7
        jmp short 0xa406
        mov [cs:0x1d12],si
        mov [cs:0x1d14],di
        mov [cs:0x1d16],ax
        mov ax,[es:di]
        mov [cs:0x1d18],ax
        pushf
        cli
        mov ax,[cs:0x1d0e]
        mov [0x8e2a],ax
        mov ax,[cs:0x1d10]
        mov [0x8e2c],ax
        popf
        call 0x9808
        mov si,0x1a57
        mov ax,0x100
        call 0x9828
        mov si,0x1a6f
        mov ax,0x200
        call 0x9828
        mov ax,[cs:0x1d1a]
        call 0x983a
        mov si,0x18fd
        call 0x982b
        mov si,0x1a25
        cmp word [cs:0x1d12],byte +0x0
        db 0x74,0x03
        mov si,0x1a3e
        mov ax,0x300
        call 0x9828
        cmp word [cs:0x1d12],byte +0x0
        db 0x74,0x2E
        mov si,0x1ac7
        mov ax,0x400
        call 0x9828
        mov ax,[cs:0x1d12]
        call 0x985b
        mov ax,[cs:0x1d14]
        call 0x985b
        mov si,0x1e4e
        mov ax,0x600
        call 0x9828
        mov ax,[cs:0x1d16]
        call 0x985b
        mov ax,[cs:0x1d18]
        call 0x985b
        mov si,0x1a7b
        mov ax,0x500
        call 0x9828
        call 0x989e
        pop es
        pop bp
        ret
        popf
        mov si,0x1aa1
        mov ax,0x400
        call 0x9828
        call 0x989e
        pop es
        pop bp
        ret
        cmp bp,byte +0x8
        db 0x74,0x0A
        db 0x77,0x0D
        mov bx,bp
        mov ax,[cs:bx+0x1d26]
        ret
        mov ax,si
        xor ax,di
        ret
        cmp bp,byte +0x4a
        db 0x73,0x17
        mov cx,bp
        sub cx,byte +0xa
        shr cx,1
        and cx,byte +0xf
        mov ax,0x1
        shl ax,cl
        cmp bp,byte +0x2a
        db 0x72,0x02
        not ax
        ret
        mov ax,si
        rol ax,byte 0x3
        xor ax,di
        xor ax,bp
        mov cx,0x6255
        mul cx
        add ax,0x3619
        ret
        xor bp,bp
        mov si,[cs:0x1d0a]
        xor di,di
        cmp bp,byte +0x3
        db 0x72,0x0E
        cmp bp,byte +0x4
        db 0x77,0x09
        mov si,[cs:0x1d0c]
        dec si
        mov di,0xe
        mov es,si
        xor ax,ax
        cmp bp,byte +0x2
        db 0x74,0x05
        cmp bp,byte +0x4
        db 0x75,0x02
        not ax
        or bp,bp
        db 0x74,0x0C
        cmp [es:di],ax
        db 0x75,0x40
        cmp bp,byte +0x5
        db 0x74,0x05
        not ax
        mov [es:di],ax
        cmp bp,byte +0x3
        db 0x72,0x17
        cmp bp,byte +0x4
        db 0x77,0x12
        sub di,byte +0x2
        db 0x73,0xCE
        mov di,0xe
        dec si
        cmp si,[cs:0x1d0a]
        db 0x73,0xC3
        jmp short 0xa551
        add di,byte +0x2
        cmp di,byte +0x10
        db 0x72,0xB9
        xor di,di
        inc si
        cmp si,[cs:0x1d0c]
        db 0x72,0xAF
        inc bp
        cmp bp,byte +0x6
        db 0x72,0x8F
        clc
        ret
        mov [cs:0x1d12],si
        mov [cs:0x1d14],di
        mov [cs:0x1d16],ax
        mov ax,[es:di]
        mov [cs:0x1d18],ax
        stc
        ret
        pusha
        mov cl,0x8
        call 0xcf92:0x148
        mov dx,0xc00b
        in al,dx
        xor ax,ax
        out 0x60,ax
        mov ax,[cs:0x1d30]
        mov dx,[cs:0x1d32]
        ror ax,byte 0x4
        mov bx,ax
        and bx,0xf000
        and ax,0xfff
        ror dx,byte 0x4
        or ah,dh
        mov si,ax
        mov al,dl
        cbw
        or ax,0x100
        out 0x66,ax
        mov ax,si
        out 0x64,ax
        mov ax,bx
        out 0x62,ax
        mov ax,0x100
        out 0x60,ax
        mov ax,0xf
        out 0x66,ax
        mov ax,0xffff
        out 0x64,ax
        mov ax,0x1000
        out 0x62,ax
        mov ax,0x2
        out 0x60,ax
        mov ax,0x100
        out 0x66,ax
        mov dx,0xc001
        mov al,0x3
        out dx,al
        mov ax,[cs:0x1d2e]
        mov bx,ax
        shl ax,byte 0x4
        mov dx,0xc004
        out dx,ax
        mov ax,bx
        shr ax,byte 0xc
        or al,0x30
        mov dx,0xc006
        out dx,al
        mov ax,0xfff
        mov dx,0xc002
        out dx,ax
        mov al,0x49
        cmp word [cs:0x1d38],byte +0x0
        db 0x74,0x02
        mov al,0x45
        mov dx,0xc00a
        out dx,al
        mov cl,0xf7
        call 0xcf92:0x163
        mov ax,0x4f
        cmp word [cs:0x1d38],byte +0x0
        db 0x74,0x03
        mov ax,0x6f
        out 0x68,ax
        mov bx,0x20
        xor cx,cx
        mov dx,0xc00b
        in al,dx
        test al,0x8
        db 0x75,0x07
        loop 0xa61e
        dec bx
        db 0x75,0xF6
        jmp short 0xa651
        cmp word [cs:0x1d38],byte +0x0
        db 0x75,0x25
        mov si,[cs:0x1d30]
        shl si,byte 0xc
        mov bx,0x20
        xor cx,cx
        xor ax,ax
        out 0x60,ax
        in ax,0x62
        and ax,0xf000
        cmp ax,si
        db 0x74,0x0B
        loop 0xa63f
        dec bx
        db 0x75,0xEE
        call 0xa65d
        popa
        stc
        ret
        call 0xa65d
        popa
        clc
        ret
        mov ax,0x80
        out 0x68,ax
        mov cl,0x8
        call 0xcf92:0x148
        ret
