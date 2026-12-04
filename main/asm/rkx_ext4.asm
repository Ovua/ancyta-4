bits 16
cpu 386
org 0xAF80
        mov word [cs:0x1d1c],0x0
        call 0x9808
        mov si,0x1aff
        mov ax,0x100
        call 0x9828
        mov si,0x1b42
        mov ax,0x400
        call 0x9828
        mov si,0x1b66
        mov ax,0x500
        call 0x9828
        mov si,0x1951
        mov ax,0x700
        call 0x9828
        call 0x9881
        cmp al,0x75
        db 0x74,0x37
        push ax
        mov si,0x1b1a
        mov ax,0x200
        call 0x9828
        pop ax
        push ax
        call 0x985b
        pop ax
        cmp al,0x44
        db 0x75,0xE5
        mov cl,[0xd6ac]
        and cl,0xf
        mov ax,0x1
        shl ax,cl
        or [cs:0x1d1c],ax
        mov si,0x1b2c
        mov ax,0x300
        call 0x9828
        mov ax,[cs:0x1d1c]
        call 0x985b
        jmp short 0xafae
        ret
        mov ax,0x6ff4
        mov es,ax
        mov ax,[es:0x0]
        mov [cs:0x1d1e],ax
        mov word [cs:0x1d20],0x0
        mov word [cs:0x1d22],0x0
        mov word [cs:0x1d24],0x0
        xor dx,dx
        call 0xb0d2
        mov cx,[cs:0x1d24]
        mov dx,0x1
        shl dx,cl
        call 0xb0d2
        call 0x9808
        mov si,0x1b8a
        mov ax,0x100
        call 0x9828
        mov si,0x1ba9
        mov ax,0x200
        call 0x9828
        mov ax,[cs:0x1d24]
        call 0x983a
        mov bx,[cs:0x1d24]
        shl bx,1
        mov si,[cs:bx+0x1c4d]
        mov ax,0x300
        call 0x9828
        mov si,0x1bb9
        mov ax,0x400
        call 0x9828
        mov si,0x1bde
        mov ax,0x700
        call 0x9828
        call 0x9881
        cmp al,0x75
        db 0x74,0x32
        cmp al,0x7a
        db 0x74,0x1E
        mov cx,[cs:0x1d24]
        mov dx,0x1
        shl dx,cl
        cmp al,0x78
        db 0x74,0x0B
        cmp al,0x79
        db 0x75,0xE3
        or [cs:0x1d22],dx
        jmp short 0xb08a
        or [cs:0x1d20],dx
        inc word [cs:0x1d24]
        cmp word [cs:0x1d24],byte +0x10
        db 0x73,0x03
        jmp 0xb00f
        mov dx,[cs:0x1d1e]
        call 0xb0d2
        call 0x9808
        mov si,0x1c05
        mov ax,0x200
        call 0x9828
        mov ax,[cs:0x1d20]
        call 0x985b
        mov si,0x1c16
        mov ax,0x300
        call 0x9828
        mov ax,[cs:0x1d22]
        call 0x985b
        mov si,0x1c27
        mov ax,0x500
        call 0x9828
        call 0x989e
        ret
        pusha
        xor cx,cx
        mov al,cl
        xor ah,ah
        shr dx,1
        adc ah,0x0
        int 0x46
        inc cx
        cmp cx,byte +0x10
        db 0x72,0xEF
        popa
        ret
        push bp
        push es
        call 0x9808
        mov si,0x1d4c
        mov ax,0x100
        call 0x9828
        mov si,0x1d6a
        mov ax,0x300
        call 0x9828
        call 0xd0c0:0x279
        or ax,dx
        db 0x74,0x03
        jmp 0xb466
        cmp byte [0x9757],0x0
        db 0x74,0x03
        jmp 0xb461
        cmp byte [0xa7ae],0x0
        db 0x74,0x03
        jmp 0xb461
        cmp byte [0xa7af],0x0
        db 0x74,0x03
        jmp 0xb461
        mov ax,[0xfacc]
        cmp ax,byte +0x1
        db 0x73,0x03
        jmp 0xb461
        cmp ax,byte +0x10
        db 0x76,0x03
        jmp 0xb461
        shl ax,byte 0x4
        mov [cs:0x1d34],ax
        mov si,0x1db8
        mov ax,0x700
        call 0x9828
        call 0x9881
        cmp al,0x75
        db 0x75,0x03
        jmp 0xb472
        mov word [cs:0x1d46],0x0
        cmp al,0x78
        db 0x74,0x09
        cmp al,0x79
        db 0x75,0xE7
        inc word [cs:0x1d46]
        call 0xcfc6:0xd93
        call 0xd1f7:0x126
        or ax,ax
        db 0x74,0x03
        jmp 0xb461
        pushf
        cli
        mov ax,[0x8e1e]
        shr ax,byte 0x4
        add ax,[0x8e20]
        db 0x73,0x03
        jmp 0xb45b
        add ax,0x1000
        db 0x73,0x03
        jmp 0xb45b
        and ax,0xf000
        cmp ax,0x2000
        db 0x73,0x03
        jmp 0xb45b
        cmp ax,0x6000
        db 0x76,0x03
        jmp 0xb45b
        mov dx,ax
        add dx,0x402
        mov bx,[0x8e2a]
        shr bx,byte 0x4
        add bx,[0x8e2c]
        db 0x73,0x03
        jmp 0xb45b
        cmp bx,0x6ffc
        db 0x76,0x03
        jmp 0xb45b
        cmp dx,bx
        db 0x76,0x03
        jmp 0xb45b
        mov [cs:0x1d2e],ax
        mov word [0x8e2a],0x0
        mov [0x8e2c],ax
        inc byte [0x9757]
        popf
        mov word [cs:0x1d48],0x0
        mov word [cs:0x1d3a],0x0
        mov word [cs:0x1d44],0x0
        cmp word [cs:0x1d48],byte -0x1
        db 0x74,0x05
        inc word [cs:0x1d48]
        mov word [cs:0x1d36],0x0
        mov word [cs:0x1d38],0x0
        mov word [cs:0x1d30],0x0
        mov word [cs:0x1d32],0x0
        cmp word [cs:0x1d38],byte +0x2
        db 0x72,0x15
        mov ax,[cs:0x1d34]
        mov [cs:0x1d32],ax
        sub word [cs:0x1d30],0x1000
        sbb word [cs:0x1d32],byte +0x0
        call 0xb571
        mov ax,[cs:0x1d2e]
        mov es,ax
        call 0xb501
        call 0xa570
        db 0x73,0x03
        jmp 0xb3d6
        cmp word [cs:0x1d38],byte +0x0
        db 0x74,0x36
        call 0xb53b
        db 0x73,0x03
        jmp 0xb39f
        cmp word [cs:0x1d38],byte +0x3
        db 0x74,0x26
        xor di,di
        mov cx,0x1000
        not word [es:di]
        add di,byte +0x2
        loop 0xb26b
        push word [cs:0x1d38]
        mov word [cs:0x1d38],0x0
        call 0xa570
        pop word [cs:0x1d38]
        db 0x73,0x03
        jmp 0xb3d6
        push es
        push ds
        pop es
        mov bx,0x12bc
        call 0xfb00:0x725
        pop es
        db 0x78,0x08
        cmp cl,0x75
        db 0x75,0x03
        jmp 0xb3e2
        cmp word [cs:0x1d38],byte +0x2
        db 0x73,0x31
        add word [cs:0x1d30],0x1000
        adc word [cs:0x1d32],byte +0x0
        cmp word [cs:0x1d30],byte +0x0
        db 0x75,0x0C
        test word [cs:0x1d32],0x7
        db 0x75,0x03
        call 0xb571
        mov ax,[cs:0x1d32]
        cmp ax,[cs:0x1d34]
        db 0x73,0x03
        jmp 0xb23d
        jmp short 0xb310
        mov ax,[cs:0x1d30]
        or ax,[cs:0x1d32]
        db 0x74,0x2A
        sub word [cs:0x1d30],0x1000
        sbb word [cs:0x1d32],byte +0x0
        cmp word [cs:0x1d30],byte +0x0
        db 0x74,0x03
        jmp 0xb23d
        test word [cs:0x1d32],0x7
        db 0x74,0x03
        jmp 0xb23d
        call 0xb571
        jmp 0xb23d
        cmp word [cs:0x1d36],byte +0x28
        db 0x75,0x1B
        cmp word [cs:0x1d38],byte +0x0
        db 0x75,0x13
        call 0xb608
        db 0x73,0x03
        jmp 0xb3d6
        cmp word [cs:0x1d3a],byte +0x2
        db 0x75,0x03
        jmp 0xb3e2
        cmp word [cs:0x1d36],byte +0x27
        db 0x75,0x34
        cmp word [cs:0x1d38],byte +0x0
        db 0x75,0x2C
        mov si,0x1ee9
        mov ax,0x600
        call 0x9828
        mov bp,0x258
        push byte +0x1
        call 0xb060:0x0
        add sp,byte +0x2
        push es
        push ds
        pop es
        mov bx,0x12bc
        call 0xfb00:0x725
        pop es
        db 0x78,0x05
        cmp cl,0x75
        db 0x74,0x76
        dec bp
        db 0x75,0xE0
        inc word [cs:0x1d38]
        cmp word [cs:0x1d38],byte +0x4
        db 0x73,0x03
        jmp 0xb20f
        inc word [cs:0x1d36]
        cmp word [cs:0x1d36],byte +0x29
        db 0x73,0x03
        jmp 0xb208
        cmp word [cs:0x1d46],byte +0x0
        db 0x74,0x03
        jmp 0xb1f4
        mov si,0x1e93
        jmp short 0xb3ec
        mov word [cs:0x1d44],0x1
        mov [cs:0x1d3c],ax
        mov ax,[es:di]
        mov [cs:0x1d3e],ax
        shr di,1
        mov ax,[cs:0x1d30]
        mov dx,[cs:0x1d32]
        add ax,di
        adc dx,byte +0x0
        mov [cs:0x1d40],ax
        mov [cs:0x1d42],dx
        mov word [cs:0x1d3a],0x1
        mov si,0x1a3e
        jmp short 0xb3ec
        mov word [cs:0x1d3a],0x1
        mov si,0x1e60
        jmp short 0xb3ec
        mov word [cs:0x1d3a],0x0
        mov si,0x1e79
        push si
        call 0xa65d
        call 0x9808
        pop si
        mov ax,0x100
        call 0x9828
        cmp word [cs:0x1d44],byte +0x1
        db 0x75,0x2E
        mov si,0x1e3a
        mov ax,0x200
        call 0x9828
        mov ax,[cs:0x1d42]
        call 0x985b
        mov ax,[cs:0x1d40]
        call 0x985b
        mov si,0x1e4e
        mov ax,0x300
        call 0x9828
        mov ax,[cs:0x1d3c]
        call 0x985b
        mov ax,[cs:0x1d3e]
        call 0x985b
        mov si,0x1ed8
        mov ax,0x400
        call 0x9828
        mov ax,[cs:0x1d48]
        call 0x983a
        mov si,0x3604
        call 0x982b
        mov ax,[cs:0x1d3a]
        call 0x983a
        mov si,0x1de0
        mov ax,0x500
        call 0x9828
        call 0x9881
        jmp short 0xb456
        popf
        call 0xd1f7:0x12f
        mov si,0x1aa1
        jmp short 0xb469
        mov si,0x1d91
        mov ax,0x500
        call 0x9828
        call 0x989e
        pop es
        pop bp
        ret
        mov bx,[cs:0x1d36]
        cmp bx,byte +0x4
        db 0x73,0x09
        shl bx,1
        mov ax,[cs:bx+0x1d26]
        jmp short 0xb4f6
        cmp bx,byte +0x6
        db 0x72,0x57
        cmp bx,byte +0x26
        db 0x73,0x16
        mov cx,bx
        sub cx,byte +0x6
        and cx,byte +0xf
        mov ax,0x1
        shl ax,cl
        cmp bx,byte +0x16
        db 0x72,0x52
        not ax
        jmp short 0xb4f6
        mov ax,di
        shr ax,1
        add ax,[cs:0x1d30]
        cmp bx,byte +0x28
        db 0x75,0x0B
        cmp word [cs:0x1d38],byte +0x0
        db 0x74,0x03
        xor ax,0x1000
        xor ax,[cs:0x1d32]
        xor ax,[cs:0x1d48]
        cmp bx,byte +0x27
        db 0x75,0x03
        xor ax,0xa55a
        mov cx,0x6255
        mul cx
        add ax,0x3619
        mov dx,ax
        ror dx,byte 0x7
        xor ax,dx
        jmp short 0xb4f6
        mov ax,[cs:0x1d32]
        cmp bx,byte +0x5
        db 0x74,0x09
        mov ax,di
        shr ax,1
        add ax,[cs:0x1d30]
        cmp word [cs:0x1d38],byte +0x2
        db 0x75,0x02
        not ax
        ret
        xor di,di
        cmp word [cs:0x1d36],byte +0x26
        db 0x73,0x1B
        cmp word [cs:0x1d36],byte +0x4
        db 0x74,0x13
        call 0xb475
        cmp word [cs:0x1d38],byte +0x0
        db 0x74,0x02
        not ax
        mov cx,0x1000
        rep stosw
        ret
        call 0xb475
        cmp word [cs:0x1d38],byte +0x0
        db 0x74,0x02
        not ax
        stosw
        cmp di,0x2000
        db 0x72,0xEC
        ret
        xor di,di
        cmp word [cs:0x1d36],byte +0x26
        db 0x73,0x17
        cmp word [cs:0x1d36],byte +0x4
        db 0x74,0x0F
        call 0xb475
        mov cx,0x1000
        repe scasw
        db 0x74,0x16
        sub di,byte +0x2
        stc
        ret
        call 0xb475
        cmp ax,[es:di]
        db 0x75,0x0B
        add di,byte +0x2
        cmp di,0x2000
        db 0x72,0xEF
        clc
        ret
        stc
        ret
        pusha
        push es
        call 0x9808
        mov si,0x1d4c
        mov ax,0x100
        call 0x9828
        mov si,0x1e07
        mov ax,0x200
        call 0x9828
        mov ax,[cs:0x1d36]
        inc ax
        call 0x983a
        mov si,0x1e11
        mov ax,0x300
        call 0x9828
        mov ax,[cs:0x1d38]
        call 0x983a
        mov si,0x1e1f
        mov ax,0x400
        call 0x9828
        mov ax,[cs:0x1d32]
        cmp word [cs:0x1d38],byte +0x2
        db 0x72,0x17
        mov dx,[cs:0x1d34]
        xor bx,bx
        sub bx,[cs:0x1d30]
        sbb dx,ax
        sub bx,0x1000
        sbb dx,byte +0x0
        mov ax,dx
        shr ax,byte 0x3
        call 0x983a
        mov si,0x1eb2
        mov ax,0x700
        call 0x9828
        mov si,0x1ed8
        mov ax,0x500
        call 0x9828
        mov ax,[cs:0x1d48]
        call 0x983a
        mov si,0x3604
        call 0x982b
        mov ax,[cs:0x1d3a]
        call 0x983a
        mov si,0x1f13
        mov ax,0x600
        call 0x9828
        pop es
        popa
        ret
        and [bx],ch
        and [bx+si],al
        mov word [cs:0x1d30],0x0
        mov word [cs:0x1d32],0x0
        mov word [cs:0x1d38],0x1
        call 0xa570
        db 0x73,0x03
        jmp 0xb6a6
        add word [cs:0x1d2e],0x200
        xor word [cs:0x1d30],0x1000
        call 0xa570
        db 0x72,0x24
        sub word [cs:0x1d2e],0x200
        mov word [cs:0x1d38],0x0
        call 0xa570
        db 0x72,0x5B
        add word [cs:0x1d2e],0x200
        xor word [cs:0x1d30],0x1000
        call 0xa570
        pushf
        sub word [cs:0x1d2e],0x200
        popf
        db 0x72,0x3F
        add word [cs:0x1d30],0x2000
        adc word [cs:0x1d32],byte +0x0
        push es
        push ds
        pop es
        mov bx,0x12bc
        call 0xfb00:0x725
        pop es
        db 0x78,0x0E
        cmp cl,0x75
        db 0x75,0x09
        mov word [cs:0x1d3a],0x2
        clc
        ret
        mov ax,[cs:0x1d32]
        cmp ax,[cs:0x1d34]
        db 0x73,0x03
        jmp 0xb616
        mov word [cs:0x1d38],0x0
        clc
        ret
