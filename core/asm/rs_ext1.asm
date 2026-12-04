bits 16
cpu 386
org 0x2AB00
        jmp 0xab06
        jmp 0xab73
        pushf
        push ax
        push bx
        push cx
        push dx
        push si
        push di
        push bp
        push ds
        push es
        mov ax,0x5000
        mov es,ax
        mov di,0x590
        xor ax,ax
        mov cx,0x38
        cld
        rep stosw
        cmp word [bp-0x26a],byte +0x1
        db 0x75,0x41
        cmp word [bp-0x264],byte +0x1
        db 0x75,0x3A
        mov ax,[bp-0x25e]
        cmp ax,0x9bdc
        db 0x74,0x1C
        cmp ax,0x65b8
        db 0x75,0x2C
        mov word [es:0x5d0],0x1cd9
        mov word [es:0x5d2],0x4
        mov word [es:0x5de],0x2
        jmp short 0xab68
        mov word [es:0x5d0],0x1cbb
        mov word [es:0x5d2],0x3
        mov word [es:0x5de],0x2
        pop es
        pop ds
        pop bp
        pop di
        pop si
        pop dx
        pop cx
        pop bx
        pop ax
        popf
        retf
        pushf
        push ax
        push bx
        push cx
        push dx
        push si
        push di
        push bp
        push ds
        push es
        mov ax,0x5000
        mov ds,ax
        cmp word [0x5d2],byte +0x0
        db 0x75,0x03
        jmp 0xacb0
        mov ax,[ss:bp-0x1c]
        mov [0x5d4],ax
        mov ax,[ss:bp-0x2e0]
        or ax,ax
        db 0x75,0x03
        jmp 0xacb0
        cmp ax,0x400
        db 0x76,0x03
        jmp 0xacb0
        shl ax,1
        mov [0x5d6],ax
        mov word [0x5d8],0x590
        mov ax,0xa2ae
        mov es,ax
        xor di,di
        mov ax,[es:di]
        mov cx,[0x5de]
        sar ax,cl
        mov si,[0x5d8]
        mov bx,[0x5d0]
        mov dx,[0x5d2]
        mov [0x5dc],dx
        mov [0x5da],ax
        imul word [cs:bx]
        mov cx,ax
        mov bp,dx
        mov ax,[si]
        imul word [cs:bx+0x2]
        add cx,ax
        adc bp,dx
        mov ax,[si+0x4]
        imul word [cs:bx+0x6]
        add cx,ax
        adc bp,dx
        cmp word [0x5dc],byte +0x4
        db 0x74,0x16
        mov ax,[si+0x2]
        imul word [cs:bx+0x4]
        add cx,ax
        adc bp,dx
        mov ax,[si+0x6]
        imul word [cs:bx+0x8]
        add cx,ax
        adc bp,dx
        or bp,bp
        db 0x79,0x07
        add cx,0x3fff
        adc bp,byte +0x0
        cmp bp,0x1fff
        db 0x7F,0x16
        cmp bp,0xe000
        db 0x7C,0x15
        mov ax,cx
        mov dx,bp
        mov cl,0xe
        shr ax,cl
        mov cl,0x2
        shl dx,cl
        or ax,dx
        jmp short 0xac3d
        mov ax,0x7fff
        jmp short 0xac3d
        mov ax,0x8000
        mov dx,[si]
        mov [si+0x2],dx
        mov dx,[0x5da]
        mov [si],dx
        mov dx,[si+0x4]
        mov [si+0x6],dx
        mov [si+0x4],ax
        add si,byte +0x8
        add bx,byte +0xa
        dec word [0x5dc]
        db 0x74,0x03
        jmp 0xabd2
        mov cx,[0x5de]
        mov dx,0x7fff
        sar dx,cl
        cmp ax,dx
        db 0x7F,0x0B
        inc dx
        neg dx
        cmp ax,dx
        db 0x7C,0x09
        shl ax,cl
        jmp short 0xac80
        mov ax,0x7fff
        jmp short 0xac80
        mov ax,0x8000
        mov [es:di],ax
        add di,byte +0x2
        cmp di,[0x5d6]
        db 0x73,0x03
        jmp 0xabb9
        cmp word [0x5d8],0x590
        db 0x75,0x19
        cmp word [0x5d4],byte +0x0
        db 0x74,0x12
        add word [0x5d6],0x800
        mov word [0x5d8],0x5b0
        mov di,0x800
        jmp 0xabb9
        pop es
        pop ds
        pop bp
        pop di
        pop si
        pop dx
        pop cx
        pop bx
        pop ax
        popf
        retf
        push si
        push ds
        lodsw
        cmp al,0x56
        push ds
        pop cx
        ror byte [bp-0xa],1
        cmp ah,[bp+si]
        db 0x75,0x44
        cmp ah,[bp+si]
        cmp al,0xca
        db 0xda
        in al,dx
        add [si],bp
        add bl,[bx+si+0x1]
        sub al,0xe2
        mov dx,0xd51b
        out 0x10,al
        out 0x10,al
        add [bx+si],al
        xor al,0x1e
        add [bx+si],al
        xchg ax,dx
        adc [bp+di-0x70f2],cl
        adc bh,cl
        sub ax,[di-0x4c1c]
        and bx,[di]
        push ss
        mov dh,0x23
        xchg ax,si
        adc bx,sp
        shl byte [di+0x1431],1
        adc [bx+di+0x431],ch
        db 0x08
        cwd
        db 0xc4
