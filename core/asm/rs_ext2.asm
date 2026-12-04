bits 16
cpu 386
org 0x2AD20
        jmp 0xad41
        jmp 0xad77
        jmp 0xadd1
        jmp 0xadd8
        jmp 0xade3
        jmp 0xae3d
        jmp 0xae3e
        jmp 0xae5c
        jmp 0xae61
        jmp 0xaeb3
        jmp 0xaf2e
        pushf
        pusha
        push ds
        push es
        mov ax,0x8010
        mov ds,ax
        cld
        mov ax,0x6ff8
        mov es,ax
        test byte [es:0x4],0x80
        db 0x74,0x08
        mov si,0x1e38
        call 0xade4
        jmp short 0xad65
        call 0x7000:0x29c9
        mov byte [cs:0x1e35],0x1
        mov ax,[0xd69f]
        mov [cs:0x1e36],ax
        pop es
        pop ds
        popa
        popf
        retf
        pushf
        pusha
        push ds
        push es
        mov ax,0x8010
        mov ds,ax
        cld
        mov ax,0x6df
        mov es,ax
        cmp byte [es:0x4],0x1
        db 0x75,0x11
        mov al,[0xa7af]
        and al,0x3f
        cmp al,0x4
        db 0x74,0x08
        cmp al,0x10
        db 0x74,0x04
        mov [es:0x3],al
        cmp byte [cs:0x1e35],0x0
        db 0x74,0x25
        mov ax,[0xd69f]
        sub ax,[cs:0x1e36]
        cmp ax,byte +0x28
        db 0x72,0x18
        mov byte [cs:0x1e35],0x0
        mov ax,0x6ff8
        mov es,ax
        test byte [es:0x4],0x80
        db 0x74,0x05
        xor si,si
        call 0xade4
        pop es
        pop ds
        popa
        popf
        retf
        mov byte [cs:0x1e35],0x0
        retf
        push ax
        push bx
        mov bl,[0xa7af]
        jmp 0xdca2:0x3e8
        retf
        push bp
        mov bp,sp
        sub sp,byte +0x4
        push ss
        lea ax,[bp-0x2]
        push ax
        push ss
        lea ax,[bp-0x1]
        push ax
        call 0xb1b1:0x81
        add sp,byte +0x8
        or si,si
        db 0x74,0x18
        push byte +0x23
        push byte +0x0
        call 0xb1b1:0x26
        add sp,byte +0x4
        push cs
        push si
        call 0xb1b1:0x5b
        add sp,byte +0x4
        jmp short 0xae1d
        call 0xc303:0x10a3
        xor ax,ax
        mov al,[ss:bp-0x2]
        push ax
        mov al,[ss:bp-0x1]
        push ax
        call 0xb1b1:0x26
        add sp,byte +0x4
        mov sp,bp
        pop bp
        ret
        add [bx+si],al
        add [di+0x4e],dl
        inc sp
        dec di
        add bl,cl
        push bx
        push es
        shl bx,1
        mov ax,0x6dd4
        mov es,ax
        mov ax,[es:bx+0x18c0]
        or ax,ax
        db 0x75,0x09
        mov ax,0x6df
        mov es,ax
        mov ax,[es:0x0]
        pop es
        pop bx
        retf
        jmp 0x7000:0x29c3
        pushf
        pusha
        push ds
        push es
        mov ax,0x8010
        mov ds,ax
        cld
        mov ax,0x6ff8
        mov es,ax
        cmp byte [es:0x3a],0x90
        db 0x74,0x23
        cmp byte [es:0x3a],0x80
        db 0x75,0x2E
        mov al,[0x8c8c]
        cmp al,[cs:0x1f33]
        db 0x75,0x11
        mov ax,0x6dd4
        mov es,ax
        mov word [es:0x3e],0x1
        call 0xaed2
        jmp short 0xaeae
        mov al,[0x8c8c]
        mov [cs:0x1f33],al
        mov ax,0x6dd4
        mov es,ax
        mov word [es:0x3e],0x0
        pop es
        pop ds
        popa
        popf
        retf
        pushf
        pusha
        push ds
        push es
        mov ax,0x8010
        mov ds,ax
        cld
        mov ax,0x6dd4
        mov es,ax
        cmp word [es:0x3e],byte +0x0
        db 0x74,0x03
        call 0xaed2
        pop es
        pop ds
        popa
        popf
        retf
        mov ax,0x6df
        mov es,ax
        cmp byte [es:0x4],0x1
        db 0x75,0x4E
        push es
        mov ax,0x6ff8
        mov es,ax
        xor bx,bx
        mov bl,[es:0x3c]
        pop es
        cmp bx,0x80
        db 0x73,0x2E
        call 0x7df:0x1d32
        cmp ax,[es:0x0]
        db 0x75,0x22
        mov byte [es:0x5],0x0
        call 0x6df:0x140
        cmp byte [es:0x5],0x0
        db 0x74,0x1B
        mov ax,0x6dd4
        mov es,ax
        cmp word [es:0x26],byte +0x0
        db 0x75,0x0E
        jmp short 0xaf26
        mov ax,0x6dd4
        mov es,ax
        mov word [es:0x3e],0x0
        ret
        jmp 0x7000:0x29c6
