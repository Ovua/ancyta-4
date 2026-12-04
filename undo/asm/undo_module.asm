bits 16
cpu 386
org 0x28000
        add [bx+si],ax
        add [bx+si],al
        add [bx+si-0x6f70],dl
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        jmp 0x832d
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        jmp 0x83b2
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        jmp 0x845a
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        jmp 0x84dd
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        jmp 0x8539
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        jmp 0x85a3
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        jmp 0x8663
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        jmp 0x8163
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        jmp 0x8179
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        jmp 0x8293
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        jmp 0x81a0
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        jmp 0x874b
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        jmp 0x8598
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        jmp 0x82f5
        pushf
        pusha
        push ds
        push es
        mov di,ax
        mov dx,0x0
        call 0x81b1
        pop es
        pop ds
        popa
        popf
        call 0x7df:0x1d23
        retf
        pushf
        pusha
        push ds
        push es
        mov di,ax
        mov dx,0x1
        call 0x81b1
        pop es
        pop ds
        popa
        popf
        call 0x7df:0x1d26
        retf
        pushf
        pusha
        push ds
        push es
        mov di,ax
        mov dx,0x2
        call 0x81b1
        pop es
        pop ds
        popa
        popf
        retf
        pushf
        pusha
        push ds
        push es
        mov di,ax
        mov dx,0x3
        call 0x81b1
        pop es
        pop ds
        popa
        popf
        retf
        mov cx,ss
        mov bx,sp
        pushf
        pop si
        cli
        mov ax,0x6dd4
        mov ss,ax
        mov sp,0x2000
        push cx
        push bx
        push si
        popf
        cld
        xor bp,bp
        mov ax,0x8010
        mov ds,ax
        cmp dx,byte +0x1
        db 0x75,0x03
        jmp 0x825b
        cmp dx,byte +0x3
        db 0x75,0x13
        cmp byte [cs:0x4],0x1
        db 0x75,0x24
        cmp word [bp+0x8],byte +0x1
        db 0x75,0x03
        jmp 0x828b
        jmp short 0x8205
        cmp byte [cs:0x4],0x0
        db 0x75,0x03
        jmp 0x8286
        cmp word [bp+0x8],byte +0x1
        db 0x74,0x40
        cmp dx,byte +0x2
        db 0x75,0x03
        jmp 0x8286
        mov word [bp+0x8],0x0
        push ss
        pop es
        push di
        xor di,di
        xor ax,ax
        mov cx,0xd20
        cld
        rep stosw
        mov di,0x19c0
        mov cx,0x80
        mov al,0xff
        rep stosb
        pop di
        mov word [cs:0x0],0x1
        mov word [bp+0x34],0x1
        mov byte [cs:0x4],0x1
        mov word [bp+0x8],0x1
        mov byte [bp+0x3c],0x1
        call 0x9df:0x6
        db 0x74,0x19
        nop
        push cx
        call 0x89e6
        pop cx
        mov ax,[bp+0x22]
        cmp ax,[bp+0x24]
        db 0x74,0x04
        loop 0x8245
        jmp short 0x828b
        call 0x8d57
        jmp short 0x828b
        jmp short 0x828b
        mov ax,[cs:0x0]
        mov [bp+0x36],ax
        mov word [bp+0x4],0x0
        xor ax,ax
        mov al,[0x8c8c]
        cmp ax,[bp+0x38]
        db 0x74,0x08
        mov word [bp+0x28],0x0
        mov [bp+0x38],ax
        cmp word [bp+0x28],byte +0x40
        db 0x73,0x0A
        inc word [bp+0x28]
        jmp short 0x828b
        mov word [bp+0x4],0x1
        cli
        pop bx
        pop cx
        mov ss,cx
        mov sp,bx
        ret
        cmp word [ss:bp+0x4],0xc303
        db 0x74,0x08
        cmp word [ss:bp+0x4],0xcc81
        db 0x75,0x41
        cmp byte [ss:bp-0x1],0x48
        db 0x75,0x46
        push ax
        xor ax,ax
        mov al,[ss:bp-0x1]
        call 0x6df:0x18f
        call 0x6df:0x100
        push es
        mov ax,0x6dd4
        mov es,ax
        cmp word [es:0x4],byte +0x0
        pop es
        pop ax
        db 0x75,0x19
        call 0x7df:0x1d20
        xor si,si
        cmp word [ss:bp+0x4],0xcc81
        db 0x74,0x05
        jmp 0xb060:0x6ad
        jmp 0xb060:0x6f5
        cmp byte [ss:bp-0x1],0x48
        db 0x75,0x05
        jmp 0xb060:0x428
        jmp 0xb060:0x459
        pushf
        push ax
        push es
        cmp byte [cs:0x4],0x0
        db 0x74,0x20
        call 0x7df:0x1d2c
        mov ax,0x6dd4
        mov es,ax
        mov al,[bx-0x5eac]
        mov [es:bx+0x19c0],al
        push bx
        shl bx,1
        mov ax,[cs:0x0]
        mov [es:bx+0x18c0],ax
        pop bx
        pop es
        pop ax
        popf
        mov byte [bx-0x5eac],0xff
        jmp 0xdbe6:0x57
        pushf
        pusha
        push ds
        push es
        mov si,bp
        sub sp,byte +0x10
        mov bp,sp
        push es
        push ss
        pop es
        mov di,bp
        xor ax,ax
        mov cx,0x8
        cld
        rep stosw
        pop es
        mov word [bp+0x0],0x1
        mov al,[0x8c8c]
        mov [bp+0x1],al
        mov [bp+0x2],bl
        mov ax,0x6dd4
        mov es,ax
        mov al,[es:bx+0x19c0]
        mov [bp+0x3],al
        mov ax,[0x921e]
        mov [bp+0x4],ax
        mov ax,[0x9220]
        mov [bp+0x6],ax
        mov al,[bx-0x5e2c]
        and al,0x7
        or al,0x98
        mov [bp+0x8],al
        mov al,[0x8c88]
        mov [bp+0x9],al
        mov [bp+0xa],bl
        mov al,[bx-0x592c]
        mov [bp+0xb],al
        mov al,[bx-0x5aac]
        mov [bp+0xc],al
        mov word [bp+0xd],0x17
        call 0x7df:0x1d32
        push ax
        call 0x86d5
        add sp,byte +0x2
        add sp,byte +0x10
        pop es
        pop ds
        popa
        popf
        mov al,[bx-0x5e2c]
        and al,0x7
        jmp 0xdbe6:0x84
        pushf
        cli
        push ax
        push bx
        push es
        cmp byte [0xa75d],0x0
        db 0x75,0x1F
        cmp byte [0x9208],0x0
        db 0x75,0x18
        mov al,[0xe75e]
        and al,0xf8
        cmp al,0x98
        db 0x75,0x0F
        les bx,[0x76f8]
        cmp byte [es:bx],0x88
        db 0x75,0x05
        pop es
        pop bx
        pop ax
        popf
        retf
        pop es
        pop bx
        pop ax
        cmp byte [0xa75d],0x0
        call 0xdc85:0x9
        cmp byte [0xa75d],0x0
        db 0x75,0x67
        cmp byte [0x9208],0x0
        db 0x75,0x60
        pushf
        pusha
        push ds
        push es
        mov si,bp
        sub sp,byte +0x10
        mov bp,sp
        push es
        push ss
        pop es
        mov di,bp
        xor ax,ax
        mov cx,0x8
        cld
        rep stosw
        pop es
        mov word [bp+0x0],0x2
        mov al,[0x8c8c]
        mov [bp+0x1],al
        mov al,[0xe760]
        mov [bp+0x2],al
        mov ax,[0x76f8]
        mov [bp+0x4],ax
        mov ax,[0x76fa]
        mov [bp+0x6],ax
        mov ax,[0xe75e]
        mov [bp+0x8],ax
        mov ax,[0xe760]
        mov [bp+0xa],ax
        mov ax,[0xe762]
        mov [bp+0xc],ax
        mov al,[0xe764]
        mov [bp+0xe],al
        push word [cs:0x0]
        call 0x86d5
        add sp,byte +0x2
        add sp,byte +0x10
        pop es
        pop ds
        popa
        popf
        popf
        retf
        pushf
        pusha
        push ds
        push es
        mov si,bp
        sub sp,byte +0x10
        mov bp,sp
        push es
        push ss
        pop es
        mov di,bp
        xor ax,ax
        mov cx,0x8
        cld
        rep stosw
        pop es
        mov word [bp+0x0],0x3
        mov al,[0x8c8c]
        mov [bp+0x1],al
        mov bx,[ss:si+0x6]
        mov [bp+0x2],bl
        shl bx,byte 0x2
        mov ax,[bx-0x5dac]
        mov [bp+0x4],ax
        mov ax,[bx-0x5daa]
        mov [bp+0x6],ax
        les di,[bp+0x4]
        mov al,[es:di]
        mov [bp+0x8],al
        mov ax,[ss:si+0xa]
        or ax,ax
        db 0x75,0x01
        inc ax
        mov dl,al
        and dl,0x7f
        mov [bp+0x9],dl
        shl ax,1
        and ah,0x7f
        mov [bp+0xa],ah
        xor bx,bx
        mov bl,[bp+0x2]
        call 0x7df:0x1d32
        push ax
        call 0x86d5
        add sp,byte +0x2
        add sp,byte +0x10
        pop es
        pop ds
        popa
        popf
        pop word [0x9220]
        pop word [0x921e]
        jmp 0xda3d:0x60
        pushf
        pusha
        push ds
        push es
        mov si,bp
        sub sp,byte +0x10
        mov bp,sp
        push es
        push ss
        pop es
        mov di,bp
        xor ax,ax
        mov cx,0x8
        cld
        rep stosw
        pop es
        mov word [bp+0x0],0x4
        mov al,[0x8c8c]
        mov [bp+0x1],al
        mov ax,[bp+0x20]
        mov [bp+0x2],al
        mov ax,dx
        shr ax,1
        and al,0x7f
        mov [bp+0x9],al
        mov al,dh
        and al,0x7f
        mov [bp+0xa],al
        xor bx,bx
        mov bl,[bp+0x2]
        call 0x7df:0x1d32
        push ax
        call 0x86d5
        add sp,byte +0x2
        add sp,byte +0x10
        pop es
        pop ds
        popa
        popf
        mov byte [0x98e2],0x1
        jmp 0xdbe6:0x1f2
        pushf
        cli
        cmp byte [bx-0x5eac],0xff
        db 0x75,0x06
        popf
        jmp 0xdbe6:0x2c
        pushf
        pusha
        push ds
        push es
        mov si,bp
        sub sp,byte +0x10
        mov bp,sp
        push es
        push ss
        pop es
        mov di,bp
        xor ax,ax
        mov cx,0x8
        cld
        rep stosw
        pop es
        mov word [bp+0x0],0x5
        mov al,[0x8c8c]
        mov [bp+0x1],al
        mov [bp+0x2],bl
        mov ax,[0x921e]
        mov [bp+0x4],ax
        mov ax,[0x9220]
        mov [bp+0x6],ax
        push word [cs:0x0]
        call 0x86d5
        add sp,byte +0x2
        add sp,byte +0x10
        pop es
        pop ds
        popa
        popf
        mov al,[bx-0x60ac]
        and al,0x7
        jmp 0xdbe6:0x185
        mov byte [0x98e2],0x1
        popf
        jmp 0xdbe6:0x1cb
        pushf
        cmp di,byte +0x1
        db 0x74,0x03
        jmp 0x865d
        cmp si,0xe75e
        db 0x74,0x03
        jmp 0x865d
        cmp byte [si],0x98
        db 0x73,0x03
        jmp 0x865d
        cmp byte [si],0x9f
        db 0x76,0x03
        jmp 0x865d
        popf
        push bp
        mov bp,sp
        cmp word [ss:bp+0xc],byte +0x7
        db 0x74,0x03
        jmp 0x8657
        pushf
        cli
        push ax
        push bx
        push es
        les bx,[0x76f8]
        cmp byte [es:bx],0x88
        pop es
        pop bx
        pop ax
        db 0x74,0x6D
        pushf
        pusha
        push ds
        push es
        mov si,bp
        sub sp,byte +0x10
        mov bp,sp
        push es
        push ss
        pop es
        mov di,bp
        xor ax,ax
        mov cx,0x8
        cld
        rep stosw
        pop es
        mov word [bp+0x0],0x6
        mov al,[0x8c8c]
        mov [bp+0x1],al
        mov ax,[0x921e]
        mov [bp+0x4],ax
        mov ax,[0x9220]
        mov [bp+0x6],ax
        mov ax,[0x76f8]
        mov [bp+0x8],ax
        mov ax,[0x76fa]
        mov [bp+0xa],ax
        push word [ss:si+0xc]
        push word [ss:si+0xa]
        push word [ss:si+0x8]
        push word [ss:si+0x6]
        call 0xdde9:0x6
        add sp,byte +0x8
        mov [ss:bp+0x22],ax
        push word [cs:0x0]
        call 0x86d5
        add sp,byte +0x2
        add sp,byte +0x10
        pop es
        pop ds
        popa
        popf
        popf
        pop bp
        retf
        xor ax,ax
        popf
        pop bp
        retf
        pop bp
        jmp 0xdde9:0x6
        popf
        jmp 0xdde9:0x6
        push bp
        mov bp,sp
        sub sp,byte +0x4
        call 0x7000:0x29c0
        db 0x72,0x60
        pushf
        pusha
        push ds
        push es
        mov si,bp
        sub sp,byte +0x10
        mov bp,sp
        push es
        push ss
        pop es
        mov di,bp
        xor ax,ax
        mov cx,0x8
        cld
        rep stosw
        pop es
        mov word [bp+0x0],0x7
        mov al,[0x8c8c]
        mov [bp+0x1],al
        mov ax,[ss:si+0x6]
        mov [bp+0x4],ax
        mov ax,[ss:si+0x8]
        mov [bp+0x6],ax
        mov ax,[ss:si+0xa]
        mov [bp+0x8],ax
        mov ax,[ss:si+0xc]
        mov [bp+0xa],ax
        mov ax,[ss:si+0xe]
        mov [bp+0xc],ax
        mov ax,[ss:si+0x10]
        mov [bp+0xe],ax
        push word [cs:0x0]
        call 0x86d5
        add sp,byte +0x2
        add sp,byte +0x10
        pop es
        pop ds
        popa
        popf
        jmp 0xd967:0x7
        pusha
        push ds
        push es
        mov ax,0x6dd4
        mov es,ax
        cmp byte [cs:0x4],0x0
        db 0x74,0x62
        xor di,di
        cmp word [es:di+0x8],byte +0x1
        db 0x75,0x59
        mov ax,0x1
        xchg ax,[es:di+0x32]
        or ax,ax
        db 0x75,0x48
        mov bx,[es:di+0x22]
        push di
        mov di,bx
        shl di,1
        mov si,sp
        mov ax,[ss:si+0x18]
        mov [es:di+0x1840],ax
        pop di
        mov dx,bx
        inc dx
        and dx,byte +0x3f
        cmp dx,[es:di+0x24]
        db 0x74,0x21
        push di
        shl bx,byte 0x4
        add di,bx
        add di,0x1440
        mov si,bp
        push ss
        pop ds
        mov cx,0x8
        cld
        rep movsw
        pop di
        mov [es:di+0x22],dx
        mov word [es:di+0x32],0x0
        jmp short 0x8747
        mov word [es:di+0x32],0x0
        mov word [es:di+0x26],0x1
        pop es
        pop ds
        popa
        ret
        pushf
        pusha
        push ds
        push es
        cmp byte [cs:0x4],0x0
        db 0x75,0x03
        jmp 0x88fe
        mov ax,0x8010
        mov ds,ax
        mov ax,0x6ff8
        mov es,ax
        cmp byte [es:0x3a],0x80
        db 0x74,0x03
        jmp 0x88fe
        xor bx,bx
        mov bl,[es:0x3c]
        cmp bx,0x80
        db 0x72,0x03
        jmp 0x88fe
        mov di,bx
        call 0x7df:0x1d32
        cmp ax,[cs:0x0]
        db 0x74,0x03
        jmp 0x88fe
        mov al,[bx-0x592c]
        cmp al,0xfd
        db 0x73,0x03
        jmp 0x88fe
        cmp al,0xfe
        db 0x75,0x03
        jmp 0x88fe
        shl bx,byte 0x2
        mov ax,[bx-0x5dac]
        mov dx,[bx-0x5daa]
        call 0x891d
        sub ax,byte +0x4
        sbb dx,byte +0x0
        push ax
        push dx
        mov ax,[0x9212]
        mov dx,[0x9214]
        call 0x891d
        mov bx,ax
        mov cx,dx
        pop dx
        pop ax
        cmp dx,cx
        db 0x73,0x03
        jmp 0x88fe
        db 0x77,0x07
        cmp ax,bx
        db 0x73,0x03
        jmp 0x88fe
        push ax
        push dx
        mov ax,[0x920e]
        mov dx,[0x9210]
        call 0x891d
        mov bx,ax
        mov cx,dx
        pop dx
        pop ax
        add ax,byte +0x7
        adc dx,byte +0x0
        cmp dx,cx
        db 0x76,0x03
        jmp 0x88fe
        db 0x72,0x07
        cmp ax,bx
        db 0x76,0x03
        jmp 0x88fe
        sub ax,byte +0x7
        sbb dx,byte +0x0
        cmp dx,byte +0x8
        db 0x72,0x03
        jmp 0x88fe
        cmp ax,byte -0x7
        db 0x76,0x03
        jmp 0x88fe
        mov si,ax
        shl dx,byte 0xc
        mov es,dx
        mov al,[es:si]
        and al,0xf8
        cmp al,0x98
        db 0x74,0x03
        jmp 0x88fe
        mov ax,di
        cmp al,[es:si+0x2]
        db 0x74,0x03
        jmp 0x88fe
        push es
        mov ax,0x6ff8
        mov es,ax
        mov bl,[es:0x3b]
        pop es
        cmp bl,[es:si+0x1]
        db 0x74,0x03
        jmp 0x88fe
        pushf
        pusha
        push ds
        push es
        mov si,bp
        sub sp,byte +0x10
        mov bp,sp
        push es
        push ss
        pop es
        mov di,bp
        xor ax,ax
        mov cx,0x8
        cld
        rep stosw
        pop es
        mov word [bp+0x0],0x8
        mov al,[0x8c8c]
        mov [bp+0x1],al
        mov si,[ss:bp+0x16]
        mov [bp+0x4],si
        mov ax,es
        mov [bp+0x6],ax
        mov ax,[es:si]
        mov [bp+0x8],ax
        mov ax,[es:si+0x2]
        mov [bp+0xa],ax
        mov [bp+0x2],al
        mov ax,[es:si+0x4]
        mov [bp+0xc],ax
        mov al,[es:si+0x6]
        mov [bp+0xe],al
        push word [cs:0x0]
        call 0x86d5
        add sp,byte +0x2
        add sp,byte +0x10
        pop es
        pop ds
        popa
        popf
        pushf
        pusha
        push ds
        push es
        mov si,bp
        sub sp,byte +0x10
        mov bp,sp
        push es
        push ss
        pop es
        mov di,bp
        xor ax,ax
        mov cx,0x8
        cld
        rep stosw
        pop es
        mov word [bp+0x0],0x3
        mov al,[0x8c8c]
        mov [bp+0x1],al
        mov si,[ss:bp+0x16]
        mov al,[es:si+0x2]
        mov [bp+0x2],al
        mov al,[es:si+0x4]
        mov [bp+0x8],al
        mov ax,[es:si+0x5]
        mov [bp+0x9],ax
        push word [cs:0x0]
        call 0x86d5
        add sp,byte +0x2
        add sp,byte +0x10
        pop es
        pop ds
        popa
        popf
        mov byte [cs:0x5],0x1
        pop es
        pop ds
        popa
        popf
        retf
        push es
        push ss
        pop es
        lea di,[bp+0x40]
        xor ax,ax
        mov cx,0xa00
        cld
        rep stosw
        mov word [bp+0x2e],0x0
        mov word [bp+0x28],0x0
        pop es
        ret
        push bx
        push cx
        mov bx,dx
        mov cl,0xc
        shr dx,cl
        shl bx,byte 0x4
        add ax,bx
        adc dx,byte +0x0
        pop cx
        pop bx
        ret
        push si
        push cx
        lea di,[bp+0x40]
        mov cx,0x40
        cmp byte [ss:di],0x0
        db 0x74,0x18
        lea si,[di+0x8]
        push cx
        mov cx,0x4
        cmp [ss:si],ax
        db 0x75,0x06
        cmp [ss:si+0x2],dx
        db 0x74,0x0F
        add si,byte +0x4
        loop 0x8945
        pop cx
        add di,byte +0x30
        loop 0x8938
        xor di,di
        jmp short 0x8960
        pop cx
        pop cx
        pop si
        ret
        push cx
        lea di,[bp+0x40]
        mov cx,0x40
        cmp byte [ss:di],0x0
        db 0x74,0x06
        cmp [ss:di+0x4],ax
        db 0x74,0x07
        add di,byte +0x30
        loop 0x896a
        xor di,di
        pop cx
        ret
        push bx
        push cx
        push si
        lea si,[di+0x8]
        mov cx,0x4
        cmp [ss:si],ax
        db 0x75,0x06
        cmp [ss:si+0x2],dx
        db 0x74,0x1F
        add si,byte +0x4
        loop 0x8988
        xor bx,bx
        mov bl,[ss:di+0x27]
        inc byte [ss:di+0x27]
        and byte [ss:di+0x27],0x3
        shl bx,byte 0x2
        mov [ss:bx+di+0x8],ax
        mov [ss:bx+di+0xa],dx
        pop si
        pop cx
        pop bx
        ret
        push di
        push cx
        lea di,[bp+0x48]
        mov cx,0x40
        push cx
        mov cx,0x4
        cmp [ss:di],ax
        db 0x75,0x11
        cmp [ss:di+0x2],dx
        db 0x75,0x0B
        mov word [ss:di],0x0
        mov word [ss:di+0x2],0x0
        add di,byte +0x4
        loop 0x89c2
        add di,byte +0x20
        pop cx
        loop 0x89be
        pop cx
        pop di
        ret
        call 0x7df:0x1d2f
        mov ax,0x8010
        mov ds,ax
        cmp word [bp+0x26],byte +0x0
        db 0x74,0x13
        call 0x8903
        mov ax,[bp+0x22]
        mov [bp+0x24],ax
        mov word [bp+0x26],0x0
        mov word [bp+0x2a],0x3
        xor ax,ax
        mov al,[0x8c8c]
        cmp [bp+0x30],ax
        db 0x74,0x17
        push ax
        mov cx,[bp+0x28]
        cmp ax,[bp+0x38]
        db 0x74,0x02
        xor cx,cx
        push cx
        call 0x8903
        pop cx
        pop ax
        mov [bp+0x28],cx
        mov [bp+0x30],ax
        mov bx,[bp+0x24]
        cmp bx,[bp+0x22]
        db 0x74,0x60
        push bx
        shl bx,1
        mov dx,[ss:bx+0x1840]
        pop bx
        shl bx,byte 0x4
        lea si,[bp+0x1440]
        add si,bx
        mov al,[ss:si+0x1]
        cmp al,[0x8c8c]
        db 0x75,0x3D
        cmp dx,[bp+0x34]
        db 0x75,0x40
        mov al,[ss:si]
        cmp al,0x8
        db 0x75,0x03
        jmp 0x8fab
        cmp al,0x1
        db 0x75,0x03
        jmp 0x8b01
        cmp al,0x2
        db 0x74,0x4E
        cmp al,0x3
        db 0x75,0x03
        jmp 0x8bd5
        cmp al,0x4
        db 0x75,0x03
        jmp 0x8be9
        cmp al,0x5
        db 0x75,0x03
        jmp 0x8c1c
        cmp al,0x6
        db 0x75,0x03
        jmp 0x8c51
        cmp al,0x7
        db 0x75,0x03
        jmp 0x8c7a
        inc word [bp+0x24]
        and word [bp+0x24],byte +0x3f
        ret
        cmp dx,[cs:0x0]
        db 0x75,0x07
        call 0x7df:0x1d2f
        jmp short 0x8a2a
        cmp byte [ss:si],0x2
        db 0x75,0xE4
        mov ax,[ss:si+0x4]
        mov dx,[ss:si+0x6]
        call 0x891d
        xor cx,cx
        jmp short 0x8ace
        mov ax,[ss:si+0x4]
        mov dx,[ss:si+0x6]
        call 0x891d
        call 0x8930
        xor cx,cx
        or di,di
        db 0x74,0x04
        mov cx,[ss:di+0x4]
        xor bx,bx
        mov bl,[ss:si+0x2]
        imul bx,bx,byte +0xe
        add bx,bp
        add bx,0xc40
        mov [ss:bx],cx
        mov [ss:bx+0x2],ax
        mov [ss:bx+0x4],dx
        push si
        push es
        push ss
        pop es
        lea di,[bx+0x6]
        add si,byte +0x8
        mov cx,0x7
        db 0x36,0xF3,0xA4
        pop es
        pop si
        mov byte [ss:bx+0xd],0x1
        jmp short 0x8a8b
        mov ax,[ss:si+0x4]
        mov dx,[ss:si+0x6]
        call 0x891d
        call 0x89b6
        mov bx,[bp+0x2e]
        imul bx,bx,byte +0x30
        lea di,[bp+0x40]
        add di,bx
        push di
        push ax
        push dx
        push es
        push ss
        pop es
        xor ax,ax
        mov cx,0x18
        rep stosw
        pop es
        pop dx
        pop ax
        pop di
        mov byte [ss:di],0x1
        mov cl,[ss:si+0x1]
        mov [ss:di+0x1],cl
        mov cl,[ss:si+0x2]
        mov [ss:di+0x2],cl
        mov cl,[ss:si+0x9]
        mov [ss:di+0x3],cl
        inc word [bp+0x20]
        db 0x75,0x09
        call 0x8903
        inc word [bp+0x20]
        jmp 0x8a8b
        mov cx,[bp+0x20]
        mov [ss:di+0x4],cx
        xor bx,bx
        mov bl,[ss:si+0x2]
        shl bx,1
        add bx,bp
        mov [ss:bx+0x1340],cx
        call 0x897f
        push di
        push si
        push es
        push ss
        pop es
        add di,byte +0x18
        add si,byte +0x8
        mov cx,0x7
        db 0x36,0xF3,0xA4
        pop es
        pop si
        pop di
        xor bx,bx
        mov bl,[ss:si+0x2]
        imul bx,bx,byte +0xe
        add bx,bp
        add bx,0xc40
        cmp byte [ss:si+0x3],0xff
        db 0x75,0x07
        mov byte [ss:bx+0xd],0x0
        jmp short 0x8bcb
        cmp byte [ss:bx+0xd],0x0
        db 0x74,0x25
        mov ax,[ss:bx]
        mov [ss:di+0x6],ax
        mov byte [ss:di+0x26],0x1
        push si
        push di
        push es
        push ss
        pop es
        lea si,[bx+0x6]
        add di,byte +0x1f
        mov cx,0x7
        db 0x36,0xF3,0xA4
        pop es
        pop di
        pop si
        mov byte [ss:bx+0xd],0x0
        call 0x9df:0x9
        nop
        nop
        jmp 0x8a8b
        call 0x8c09
        or di,di
        db 0x75,0x03
        jmp 0x8a8b
        mov al,[ss:si+0x8]
        mov [ss:di+0x1c],al
        jmp short 0x8bf3
        call 0x8c09
        or di,di
        db 0x75,0x03
        jmp 0x8a8b
        mov ax,[ss:si+0x9]
        mov [ss:di+0x1d],ax
        mov byte [ss:di],0x2
        mov word [ss:bx+0x1340],0x0
        jmp 0x8a8b
        xor bx,bx
        mov bl,[ss:si+0x2]
        shl bx,1
        add bx,bp
        mov ax,[ss:bx+0x1340]
        call 0x8963
        ret
        xor bx,bx
        mov bl,[ss:si+0x2]
        imul bx,bx,byte +0xe
        add bx,bp
        add bx,0xc40
        mov ax,[ss:bx]
        mov byte [ss:bx+0xd],0x0
        call 0x8963
        or di,di
        db 0x75,0x03
        jmp 0x8a8b
        mov ax,[ss:si+0x4]
        mov dx,[ss:si+0x6]
        call 0x891d
        call 0x89b6
        call 0x897f
        jmp 0x8a8b
        mov ax,[ss:si+0x8]
        mov dx,[ss:si+0xa]
        call 0x891d
        call 0x8930
        or di,di
        db 0x75,0x03
        jmp 0x8a8b
        mov ax,[ss:si+0x4]
        mov dx,[ss:si+0x6]
        call 0x891d
        call 0x89b6
        call 0x897f
        jmp 0x8a8b
        call 0x9df:0x3
        inc byte [bp+di+0x10ec]
        mov bx,sp
        mov ax,[ss:si+0x4]
        mov dx,[ss:si+0x6]
        call 0x891d
        mov [ss:bx],ax
        mov [ss:bx+0x2],dx
        mov ax,[ss:si+0x8]
        mov dx,[ss:si+0xa]
        call 0x891d
        mov [ss:bx+0x4],ax
        mov [ss:bx+0x6],dx
        mov ax,[ss:si+0xc]
        mov dx,[ss:si+0xe]
        mov [ss:bx+0x8],ax
        mov [ss:bx+0xa],dx
        lea di,[bp+0x48]
        mov cx,0x40
        push cx
        mov cx,0x4
        mov ax,[ss:di]
        mov dx,[ss:di+0x2]
        or ax,dx
        db 0x74,0x71
        mov ax,[ss:di]
        sub ax,[ss:bx]
        sbb dx,[ss:bx+0x2]
        db 0x72,0x3B
        cmp dx,[ss:bx+0xa]
        db 0x77,0x35
        db 0x72,0x06
        cmp ax,[ss:bx+0x8]
        db 0x73,0x2D
        push ax
        push dx
        add ax,byte +0x7
        adc dx,byte +0x0
        cmp dx,[ss:bx+0xa]
        db 0x77,0x1B
        db 0x72,0x06
        cmp ax,[ss:bx+0x8]
        db 0x77,0x13
        pop dx
        pop ax
        add ax,[ss:bx+0x4]
        adc dx,[ss:bx+0x6]
        mov [ss:di],ax
        mov [ss:di+0x2],dx
        jmp short 0x8d40
        pop dx
        pop ax
        jmp short 0x8d35
        mov ax,[ss:di]
        mov dx,[ss:di+0x2]
        sub ax,[ss:bx+0x4]
        sbb dx,[ss:bx+0x6]
        db 0x72,0x19
        cmp dx,[ss:bx+0xa]
        db 0x77,0x13
        db 0x72,0x06
        cmp ax,[ss:bx+0x8]
        db 0x73,0x0B
        mov word [ss:di],0x0
        mov word [ss:di+0x2],0x0
        add di,byte +0x4
        dec cx
        db 0x74,0x03
        jmp 0x8cc4
        add di,byte +0x20
        pop cx
        dec cx
        db 0x74,0x03
        jmp 0x8cc0
        add sp,byte +0x10
        ret
        cmp word [bp+0x28],byte +0x0
        db 0x75,0x03
        jmp 0x8ea6
        mov ax,[cs:0x0]
        cmp ax,[bp+0x34]
        db 0x74,0x03
        jmp 0x8ea6
        mov ax,[bp+0x22]
        cmp ax,[bp+0x24]
        db 0x74,0x03
        jmp 0x8ea6
        cmp word [bp+0x26],byte +0x0
        db 0x74,0x03
        jmp 0x8ea6
        inc word [0x9757]
        mov ax,[bp+0x22]
        cmp ax,[bp+0x24]
        db 0x74,0x03
        jmp 0x8ea2
        mov si,0xa6d4
        mov cx,0x80
        cmp byte [si],0x80
        db 0x73,0x03
        jmp 0x8ea2
        inc si
        loop 0x8d95
        xor dx,dx
        xor bx,bx
        lea di,[bp+0x40]
        mov cx,0x40
        cmp byte [ss:di],0x0
        db 0x74,0x0C
        mov ax,[ss:di+0x4]
        cmp ax,dx
        db 0x76,0x04
        mov dx,ax
        mov bx,di
        add di,byte +0x30
        loop 0x8daa
        or bx,bx
        db 0x75,0x03
        jmp 0x8e8f
        cmp byte [ss:bx],0x2
        db 0x74,0x03
        jmp 0x8ea2
        mov di,bx
        xor cx,cx
        xor dx,dx
        push di
        lea si,[di+0x8]
        mov cx,0x4
        push cx
        push si
        call 0x8ea7
        pop si
        pop cx
        db 0x72,0x03
        inc dx
        jmp short 0x8df5
        mov word [ss:si],0x0
        mov word [ss:si+0x2],0x0
        add si,byte +0x4
        loop 0x8dde
        pop di
        call 0x9df:0xc
        nop
        nop
        push di
        lea si,[di+0x8]
        mov cx,0x4
        mov ax,[ss:si]
        mov dx,[ss:si+0x2]
        or ax,dx
        db 0x74,0x32
        push si
        push cx
        push di
        mov ax,[ss:si+0x2]
        shl ax,byte 0xc
        mov es,ax
        mov ax,[ss:si]
        mov si,di
        mov di,ax
        cmp byte [ss:si+0x26],0x0
        db 0x74,0x0B
        add si,byte +0x1f
        mov cx,0x7
        db 0x36,0xF3,0xA4
        jmp short 0x8e43
        mov al,0x88
        stosb
        xor ax,ax
        mov cx,0x6
        rep stosb
        pop di
        pop cx
        pop si
        add si,byte +0x4
        loop 0x8e09
        pop di
        call 0x8f23
        mov ax,[ss:di+0x6]
        mov bx,di
        or ax,ax
        db 0x74,0x24
        call 0x8963
        or di,di
        db 0x74,0x1D
        push si
        lea si,[bx+0x8]
        mov cx,0x4
        mov ax,[ss:si]
        mov dx,[ss:si+0x2]
        push ax
        or ax,dx
        pop ax
        db 0x74,0x03
        call 0x897f
        add si,byte +0x4
        loop 0x8e67
        pop si
        mov byte [ss:bx],0x0
        mov word [bp+0x2a],0x1
        jmp short 0x8e94
        mov byte [ss:di],0x0
        jmp 0x8da0
        mov word [bp+0x2a],0x2
        dec word [bp+0x28]
        mov ax,[0xd69f]
        mov [bp+0x2c],ax
        mov word [bp+0xa],0x0
        dec word [0x9757]
        ret
        push ax
        push bx
        push cx
        push dx
        push si
        push di
        push es
        mov ax,[ss:si]
        mov dx,[ss:si+0x2]
        call 0x9df:0xf
        db 0x72,0x5E
        nop
        nop
        nop
        push ax
        push dx
        mov ax,[0x9212]
        mov dx,[0x9214]
        call 0x891d
        mov bx,ax
        mov cx,dx
        pop dx
        pop ax
        cmp dx,cx
        db 0x72,0x45
        db 0x77,0x04
        cmp ax,bx
        db 0x72,0x3F
        push ax
        push dx
        mov ax,[0x920e]
        mov dx,[0x9210]
        call 0x891d
        mov bx,ax
        mov cx,dx
        pop dx
        pop ax
        add ax,byte +0x7
        adc dx,byte +0x0
        cmp dx,cx
        db 0x77,0x23
        db 0x72,0x04
        cmp ax,bx
        db 0x77,0x1D
        mov ax,[ss:si+0x2]
        shl ax,byte 0xc
        mov es,ax
        mov ax,[ss:si]
        lea si,[di+0x18]
        mov di,ax
        mov cx,0x4
        cld
        db 0x36,0xF3,0xA6
        db 0x75,0x03
        clc
        jmp short 0x8f1b
        stc
        pop es
        pop di
        pop si
        pop dx
        pop cx
        pop bx
        pop ax
        ret
        push ax
        push bx
        push cx
        push si
        push di
        push es
        xor bx,bx
        mov bl,[ss:di+0x2]
        mov si,bx
        imul si,si,byte +0xe
        add si,bp
        add si,0xc40
        cmp byte [ss:si+0xd],0x0
        db 0x74,0x63
        mov ax,[ss:si]
        cmp ax,[ss:di+0x4]
        db 0x75,0x5A
        cmp byte [ss:di+0x26],0x0
        db 0x75,0x18
        mov byte [ss:si+0xd],0x0
        mov byte [bx-0x5eac],0xff
        cmp byte [bx-0x592c],0xfd
        db 0x75,0x42
        mov byte [bx-0x592c],0xff
        jmp short 0x8fa4
        mov al,[ss:di+0x1f]
        and al,0x7
        mov [bx-0x60ac],al
        mov al,[ss:di+0x22]
        mov [bx-0x5eac],al
        mov al,[ss:di+0x23]
        mov [bx-0x5f2c],al
        shl bx,1
        mov ax,[ss:di+0x24]
        mov [bx-0x602c],ax
        mov ax,[ss:di+0x6]
        mov [ss:si],ax
        push ss
        pop es
        xchg si,di
        add di,byte +0x6
        add si,byte +0x1f
        mov cx,0x7
        db 0x36,0xF3,0xA4
        pop es
        pop di
        pop si
        pop cx
        pop bx
        pop ax
        ret
        mov ax,[ss:si+0x4]
        mov dx,[ss:si+0x6]
        call 0x891d
        call 0x8930
        or di,di
        db 0x74,0x2E
        push si
        push di
        push cx
        push es
        push ss
        pop es
        add si,byte +0x8
        add di,byte +0x18
        mov cx,0x5
        db 0x36,0xF3,0xA6
        pop es
        pop cx
        pop di
        pop si
        db 0x75,0x16
        xor bx,bx
        mov bl,[ss:si+0x2]
        shl bx,1
        add bx,bp
        mov ax,[ss:di+0x4]
        mov [ss:bx+0x1340],ax
        jmp 0x8a8b
        mov byte [ss:si+0x3],0xff
        jmp 0x8b01
