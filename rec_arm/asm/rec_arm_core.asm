bits 16
cpu 386
org 0x2E990
        jmp 0xeb86
        jmp 0xe9dd
        jmp 0xea7e
        jmp 0xeaef
        jmp 0xea9d
        jmp 0xeb14
        jmp 0xeb50
        jmp 0xe9dc
        jmp 0xeabd
        jmp 0xeeb9
        jmp 0xfa2b
        jmp 0xfcd0
        jmp 0xe9dc
        jmp 0xe9dc
        jmp 0xfd2a
        jmp 0xfd0a
        jmp 0xfd6d
        jmp 0xfdb2
        jmp 0xfdc7
        jmp 0xfde7
        push dx
        dec si
        dec bx
        sub ax,0x4552
        inc bx
        inc cx
        push dx
        dec bp
        sub ax,0x534e
        xor bh,[bx+si]
        add bl,cl
        call 0x6df:0x130
        cmp byte [0x8634],0x0
        db 0x75,0x06
        call 0xc303:0xfd2
        retf
        pusha
        push es
        call 0xfcf7
        cld
        cmp byte [es:0x0],0x0
        db 0x75,0x2E
        test byte [es:0x3f],0x31
        db 0x75,0x26
        cmp byte [es:0x4],0x88
        db 0x74,0x18
        mov bl,[es:0x2]
        xor di,di
        xor ax,ax
        mov cx,0x20
        rep stosw
        and bl,0x3f
        mov [es:0x2],bl
        jmp short 0xea2b
        and byte [es:0x4],0x8
        mov byte [es:0x3],0x0
        call 0xf81d
        mov ax,0x300
        call 0xf99b
        call 0x6c00:0x61b
        nop
        mov ax,0x30d
        call 0xf99b
        push byte +0x7
        push cs
        push word 0x39e3
        push es
        push byte +0x3
        push cs
        push word 0x39d5
        call 0xb354:0x1c6
        call 0xfcf1
        add sp,byte +0xe
        mov ax,0x31c
        call 0xf99b
        call 0x6c00:0x61e
        nop
        and byte [es:0x4],0xfb
        or byte [es:0x4],0x80
        pop es
        popa
        call 0xc303:0xfd2
        retf
        mov al,[0x7d79]
        cbw
        mov di,ax
        cmp al,0x13
        db 0x74,0x05
        jmp 0xc303:0x2e7
        pusha
        push es
        call 0xfcf7
        cld
        call 0xf101
        pop es
        popa
        jmp 0xc303:0x91b
        pusha
        push es
        call 0x7df:0x1d3b
        call 0x6df:0x100
        call 0xfcf7
        cld
        call 0xf3b1
        call 0xf924
        pop es
        popa
        mov al,[0x9208]
        cbw
        cmp ax,[bp-0x4]
        retf
        push bp
        mov bp,sp
        push word [bp+0x6]
        call 0xde5c:0xe
        add sp,byte +0x2
        push ax
        pusha
        push es
        call 0xfcf7
        cld
        test byte [es:0x4],0x80
        db 0x74,0x0B
        call 0xf3b1
        call 0x7df:0x1d3b
        call 0xf924
        call 0x6df:0x100
        pop es
        popa
        pop ax
        pop bp
        retf
        mov ax,si
        pop di
        pop si
        leave
        pusha
        push es
        call 0xfcf7
        cld
        mov byte [es:0x6],0x0
        call 0xf6a9
        call 0xf028
        call 0x6df:0x110
        and byte [es:0x4],0x1
        pop es
        popa
        retf
        mov bx,[bp-0x2]
        push ds
        push ax
        mov ax,0x6ff8
        mov ds,ax
        test byte [0x4],0x1
        pop ax
        pop ds
        db 0x74,0x14
        cmp bl,0x0
        db 0x74,0x13
        cmp bl,0x3
        db 0x74,0x0E
        cmp bl,0x10
        db 0x74,0x09
        cmp bl,0x1f
        db 0x74,0x04
        add bx,byte +0x20
        retf
        shl bx,1
        mov si,bx
        mov word [bp+si-0x48],0x0
        add sp,byte +0x4
        jmp 0xcf37:0x16e
        push bp
        mov bp,sp
        push ds
        push ax
        mov ax,0x6ff8
        mov ds,ax
        test byte [0x4],0x1
        db 0x74,0x17
        mov ax,[bp+0x6]
        cmp ax,byte +0x0
        db 0x74,0x19
        cmp ax,byte +0x3
        db 0x74,0x14
        cmp ax,byte +0x10
        db 0x74,0x0F
        cmp ax,byte +0x1f
        db 0x74,0x0A
        pop ax
        pop ds
        mov dx,0x1
        jmp 0xd21f:0xe
        pop ax
        pop ds
        pop bp
        retf
        mov al,[bp+0x6]
        mov [0xa7ae],al
        pusha
        push es
        push ds
        mov ax,0x8010
        mov ds,ax
        nop
        call 0xfcf7
        test byte [es:0x3f],0x1
        db 0x74,0x6C
        test byte [es:0x3f],0x4
        db 0x75,0x03
        call 0xee7f
        inc word [es:0x32]
        mov ax,[es:0x32]
        test byte [es:0x39],0x4
        db 0x75,0x20
        cmp byte [es:0x0],0x3
        db 0x75,0x18
        cmp ax,[es:0x34]
        db 0x72,0x11
        inc byte [0x9757]
        mov byte [0xd0ac],0x1
        or byte [es:0x39],0x4
        jmp short 0xec0c
        cmp ax,[es:0x28]
        db 0x72,0x29
        call 0xf04c
        call 0xefc6
        cmp [es:0x32],ax
        db 0x76,0x1C
        call 0xefe7
        and byte [es:0x3f],0xfc
        test byte [es:0x3f],0x10
        db 0x74,0x0B
        or byte [es:0x3f],0x20
        mov byte [0xd6ab],0x50
        mov al,[es:0x0]
        cmp al,0x2
        db 0x74,0x46
        cmp al,0x1
        db 0x74,0x2F
        cmp al,0x3
        db 0x74,0x03
        jmp 0xeda1
        cmp byte [0x5640],0x3
        db 0x75,0x03
        jmp 0xed9c
        cmp byte [0x5640],0x2
        db 0x74,0x03
        jmp 0xeda1
        mov ax,[0x85aa]
        mov dx,0xa
        imul dx
        cmp ax,[0xd69f]
        db 0x76,0x03
        jmp 0xeda1
        jmp 0xed9c
        mov ax,[0xd69f]
        sub ax,[es:0x22]
        cmp ax,byte +0x64
        db 0x73,0x03
        jmp 0xeda1
        jmp 0xed9c
        test byte [es:0x4],0x10
        db 0x74,0x03
        jmp 0xed9c
        test byte [es:0x3f],0x1
        db 0x74,0x03
        jmp 0xeda1
        test byte [es:0x39],0x2
        db 0x74,0x03
        jmp 0xed9c
        call 0xf064
        db 0x75,0x60
        call 0xf06e
        db 0x75,0x5B
        cmp byte [0xa75d],0x0
        db 0x75,0x54
        cmp byte [0x9208],0x0
        db 0x75,0x4D
        cmp word [0x98e5],byte +0x0
        db 0x75,0x07
        cmp word [0x98e3],byte +0x20
        db 0x72,0x3F
        call 0xf089
        jcxz 0xece0
        call 0xf0a0
        mov di,ax
        mov dx,[0xd69f]
        test byte [es:0x4],0x2
        db 0x74,0x11
        mov ax,dx
        sub ax,[es:0x36]
        cmp ax,byte +0x5
        db 0x77,0x05
        call 0xeda5
        db 0x74,0x21
        or byte [es:0x4],0x2
        mov [es:0x32],di
        mov [es:0x34],di
        mov [es:0x36],dx
        jmp 0xeda1
        and byte [es:0x4],0xfd
        jmp 0xeda1
        push cx
        call 0xf492
        pop cx
        db 0x73,0x15
        mov byte [es:0x6],0x6
        and byte [es:0x4],0xfd
        or byte [es:0x39],0x2
        jmp 0xed9c
        mov [es:0x28],cx
        mov word [es:0x32],0x0
        call 0xee3d
        push ax
        mov al,0x90
        call 0xedef
        or byte [es:0x39],0x1
        mov ax,[es:0x34]
        mov [es:0x24],ax
        mov ax,[es:0x36]
        mov [es:0x26],ax
        pop ax
        mov [es:0x36],ax
        mov bl,0x1
        mov dx,ax
        test dx,dx
        db 0x79,0x02
        neg dx
        mov ax,cx
        shr ax,byte 0x2
        cmp dx,ax
        db 0x73,0x0D
        or bl,0x2
        test byte [es:0x37],0x80
        db 0x74,0x02
        sub cx,dx
        mov [es:0x3f],bl
        push ds
        mov ax,0x6fd4
        mov ds,ax
        mov word [0x140],0x0
        pop ds
        push cx
        call 0xf0c1
        call 0xfcf1
        pop cx
        xor dx,dx
        mov bx,0x7d
        div bx
        add ax,byte +0x2
        mov bx,cx
        shr bx,1
        cmp ax,bx
        db 0x72,0x05
        mov ax,0xffff
        jmp short 0xed8c
        mov bx,cx
        sub bx,ax
        mov ax,bx
        mov [es:0x34],ax
        and byte [es:0x4],0xfd
        or byte [es:0x4],0x10
        mov byte [0xd6ab],0x50
        pop ds
        pop es
        popa
        retf
        push bx
        push cx
        push dx
        push si
        mov al,[0x85a8]
        cbw
        mov dx,0x147
        imul dx
        mov cx,ax
        mov si,[es:0x32]
        push es
        mov ax,0xa2ae
        mov es,ax
        cmp si,di
        db 0x74,0x24
        cmp si,0x2400
        db 0x72,0x06
        xor si,si
        cmp si,di
        db 0x74,0x18
        mov bx,si
        shl bx,1
        mov ax,[es:bx]
        cwd
        xor ax,dx
        sub ax,dx
        cmp cx,ax
        db 0x7E,0x03
        inc si
        jmp short 0xedbf
        pop es
        xor ax,ax
        jmp short 0xedea
        pop es
        or al,0x1
        pop si
        pop dx
        pop cx
        pop bx
        ret
        pusha
        mov [es:0x3a],al
        mov al,[0x8c88]
        mov [es:0x3b],al
        push es
        mov al,[es:0x2]
        xor ah,ah
        push ax
        call 0xd9f2:0xc
        add sp,byte +0x2
        pop es
        mov [es:0x3c],al
        mov word [es:0x3d],0x407f
        cmp byte [es:0x3a],0x90
        db 0x74,0x07
        mov word [es:0x3d],0x40
        push byte +0x0
        push es
        push byte +0x3a
        call 0xdd46:0xb
        add sp,byte +0x6
        call 0x7df:0x1d38
        call 0xfcf1
        popa
        ret
        push bx
        push cx
        xor ax,ax
        mov bx,[0x89fd]
        test bx,bx
        db 0x74,0x33
        mov cx,[0x89f9]
        cmp bx,cx
        db 0x74,0x2B
        cmp byte [0x89f7],0x1
        db 0x74,0x18
        cmp byte [0x89f7],0x0
        db 0x75,0x1D
        cmp bx,cx
        db 0x72,0x07
        mov al,[0x89f5]
        sub ax,bx
        jmp short 0xee7c
        mov ax,cx
        sub ax,bx
        jmp short 0xee7c
        cmp bx,cx
        db 0x72,0x06
        mov ax,cx
        sub ax,bx
        jmp short 0xee7c
        sub ax,bx
        pop cx
        pop bx
        ret
        push ax
        push bx
        push dx
        mov bl,[es:0x3c]
        xor bh,bh
        cmp byte [bx-0x592c],0xfe
        db 0x75,0x25
        shl bx,byte 0x2
        mov ax,[bx-0x5daa]
        mov dx,ax
        shl ax,byte 0x4
        shr dx,byte 0xc
        add ax,[bx-0x5dac]
        adc dx,byte +0x0
        mov [es:0x22],ax
        mov [es:0x5],dl
        or byte [es:0x3f],0x4
        pop dx
        pop bx
        pop ax
        ret
        push ax
        push es
        call 0xfcf7
        cmp di,0x9208
        db 0x75,0x24
        test byte [es:0x3f],0x2
        db 0x74,0x19
        mov al,[0xe760]
        cmp al,[es:0x3c]
        db 0x75,0x0F
        mov al,[0xe75f]
        cmp al,[es:0x3b]
        db 0x75,0x05
        call 0xef02
        db 0x72,0x16
        clc
        db 0x72,0x13
        pop es
        pop ax
        cmp byte [0xa7b4],0x0
        db 0x74,0x05
        jmp 0xdcf0:0x3a3
        jmp 0xdcf0:0x3cf
        pop es
        pop ax
        jmp 0xdcf0:0xc
        push bx
        push dx
        push si
        test byte [es:0x3f],0x4
        db 0x74,0x26
        mov ax,[0x76fa]
        mov dx,ax
        shl ax,byte 0x4
        shr dx,byte 0xc
        add ax,[0x76f8]
        adc dx,byte +0x0
        add ax,byte +0x4
        adc dx,byte +0x0
        cmp ax,[es:0x22]
        db 0x75,0x07
        cmp dl,[es:0x5]
        db 0x74,0x19
        test byte [es:0x3f],0x8
        db 0x75,0x31
        mov bx,[es:0x28]
        add bx,[es:0x36]
        cmp bx,[es:0x32]
        db 0x75,0x20
        or byte [es:0x3f],0x8
        mov bx,[0x9240]
        mov dx,[0x923c]
        inc bx
        push ds
        mov ax,0x6fd4
        mov ds,ax
        mov [0x140],bx
        mov [0x142],dx
        pop ds
        jmp short 0xefc1
        test byte [es:0x3f],0x40
        db 0x75,0x4D
        cmp byte [es:0x2],0x40
        db 0x73,0x45
        cmp byte [0xe761],0x7f
        db 0x75,0x3E
        cmp byte [0xe762],0x40
        db 0x75,0x37
        mov bx,[0x9240]
        inc bx
        mov dx,[0x923c]
        mov al,0x5
        mul byte [es:0x2]
        mov si,ax
        mov ah,[0xe75f]
        push ds
        push ax
        mov ax,0x6fd4
        mov ds,ax
        pop ax
        cmp [si],bx
        db 0x75,0x14
        cmp [si+0x2],dx
        db 0x75,0x0F
        cmp [si+0x4],ah
        db 0x75,0x0A
        pop ds
        or byte [es:0x3f],0x40
        stc
        jmp short 0xefc2
        pop ds
        clc
        pop si
        pop dx
        pop bx
        ret
        mov ax,[es:0x28]
        test byte [es:0x3f],0x2
        db 0x74,0x0F
        add ax,[es:0x36]
        mov dx,[es:0x28]
        dec dx
        cmp ax,dx
        db 0x7D,0x05
        mov ax,[es:0x28]
        dec ax
        ret
        push ax
        push bx
        push cx
        push dx
        push ds
        cmp byte [es:0x2],0x40
        db 0x73,0x2E
        mov al,0x5
        mul byte [es:0x2]
        mov bx,ax
        mov cl,[es:0x3b]
        mov ax,0x6fd4
        mov ds,ax
        xor ax,ax
        xor dx,dx
        test byte [es:0x3f],0x8
        db 0x74,0x07
        mov ax,[0x140]
        mov dx,[0x142]
        mov [bx],ax
        mov [bx+0x2],dx
        mov [bx+0x4],cl
        pop ds
        pop dx
        pop cx
        pop bx
        pop ax
        ret
        pushf
        cli
        test byte [es:0x3f],0x31
        db 0x74,0x18
        test byte [es:0x3f],0x1
        db 0x74,0x03
        call 0xefe7
        and byte [es:0x3f],0xcc
        popf
        call 0xf04c
        jmp 0xf5c4
        popf
        ret
        pushf
        cli
        test byte [es:0x39],0x1
        db 0x74,0x0C
        and byte [es:0x39],0xfe
        popf
        mov al,0x80
        jmp 0xedef
        popf
        ret
        mov al,[0xa7ae]
        cmp al,0x8
        db 0x74,0x02
        cmp al,0xa
        ret
        test byte [0x9209],0x1
        db 0x74,0x0F
        cmp byte [0x923a],0x1
        db 0x75,0x08
        mov ax,[0x9226]
        or ax,[0x9228]
        ret
        mov al,0x1
        or al,al
        ret
        mov ax,[0x922a]
        mov dx,[0x922c]
        sub ax,[0x9226]
        sbb dx,[0x9228]
        db 0x75,0x03
        mov cx,ax
        ret
        xor cx,cx
        ret
        push dx
        pushf
        cli
        mov dx,0xc001
        mov al,0x2
        out dx,al
        mov dx,0xc002
        in ax,dx
        popf
        and ax,byte -0x2
        mov dx,0x2400
        sub dx,ax
        mov ax,dx
        cmp ax,0x2400
        db 0x72,0x02
        xor ax,ax
        pop dx
        ret
        push word [0xd7fd]
        call 0xdc08:0xe
        add sp,byte +0x2
        ret
        push si
        push di
        mov ax,cx
        mov si,0x34a9
        mul si
        mov di,ax
        mov si,dx
        mov ax,cx
        xor dx,dx
        shl ax,1
        rcl dx,1
        shl ax,1
        rcl dx,1
        add si,ax
        adc dx,byte +0x0
        mov ax,dx
        xor dx,dx
        div bx
        mov ax,si
        div bx
        mov si,ax
        mov ax,di
        div bx
        mov dx,si
        pop di
        pop si
        ret
        cmp byte [es:0x0],0x6
        db 0x75,0x03
        jmp 0xf1ac
        mov al,[es:0x3]
        cmp byte [es:0x0],0x0
        db 0x75,0x4B
        test al,al
        db 0x75,0x0F
        mov byte [es:0x6],0x0
        and byte [es:0x4],0xf7
        jmp 0xf1ac
        test byte [es:0x3f],0x31
        db 0x74,0x08
        mov byte [es:0x3],0x0
        jmp short 0xf1ac
        test byte [es:0x4],0x8
        db 0x74,0x0D
        cmp byte [es:0x2],0x3f
        db 0x73,0x05
        inc byte [es:0x2]
        and byte [es:0x4],0xf7
        call 0xf1c3
        db 0x73,0x51
        mov byte [es:0x3],0x0
        jmp short 0xf1ac
        mov byte [es:0x3],0x1
        cmp byte [es:0x0],0x3
        db 0x74,0x2E
        test byte [es:0x4],0x10
        db 0x75,0x26
        test al,al
        db 0x74,0x13
        cmp al,0x2
        db 0x75,0x2B
        cmp byte [es:0x2],0x3f
        db 0x73,0x23
        inc byte [es:0x2]
        jmp short 0xf1ac
        cmp byte [es:0x2],0x0
        db 0x74,0x0B
        dec byte [es:0x2]
        jmp short 0xf1ac
        test al,al
        db 0x75,0x09
        mov byte [es:0x6],0x0
        call 0xf6a9
        call 0xf81d
        and byte [es:0x4],0xfb
        push byte +0x13
        call 0xb060:0xad9
        call 0xfcf1
        add sp,byte +0x2
        ret
        mov byte [es:0x6],0x0
        cmp byte [0x85a5],0x0
        db 0x74,0x05
        mov al,0x3
        jmp 0xf386
        and byte [es:0x2],0x3f
        call 0x15df:0x2088
        db 0x74,0x03
        jmp 0xf386
        and byte [es:0x4],0xad
        mov byte [es:0x39],0x0
        mov byte [es:0x3f],0x0
        mov byte [es:0x0],0x6
        call 0xf81d
        push byte +0x13
        call 0xb060:0xad9
        call 0xfcf1
        add sp,byte +0x2
        push bp
        mov bp,sp
        sub sp,byte +0x10
        push si
        push di
        mov byte [0x85a7],0x1
        mov al,[0x85a5]
        mov [0x563e],al
        inc byte [0x9757]
        call 0xf8aa
        call 0xcfc6:0xd93
        mov ax,0x700
        call 0xf99b
        push ds
        push word 0x567e
        call 0xb1b1:0x5b
        add sp,byte +0x4
        push byte -0x1
        push byte -0x1
        push byte +0x0
        call 0xd0c0:0x3a3
        add sp,byte +0x6
        call 0xf7c4
        call 0xd0c0:0x236
        mov [bp-0x2],dx
        mov [bp-0x4],ax
        cmp word [bp-0x2],byte +0x0
        db 0x7F,0x0E
        db 0x7C,0x07
        cmp word [bp-0x4],0x4020
        db 0x73,0x05
        mov al,0x2
        jmp 0xf377
        mov si,0x1
        mov cx,si
        call 0xf38c
        push byte +0x0
        push word [bp-0x2]
        push word [bp-0x4]
        push ds
        push word 0xf847
        call 0xd0c0:0x611
        add sp,byte +0xa
        cmp ax,byte -0x1
        db 0x75,0x0B
        inc si
        cmp si,byte +0x64
        db 0x72,0xDC
        mov al,0x4
        jmp 0xf377
        mov [0x563d],al
        cmp byte [0x563d],0x0
        db 0x7D,0x0E
        cmp al,0xfd
        mov al,0x4
        db 0x75,0x03
        jmp 0xf377
        mov al,0x2
        jmp 0xf377
        push es
        call 0xfcf1
        or byte [es:0x39],0x8
        pop es
        jmp 0xc6c2:0xbf
        call 0xfcf7
        and byte [es:0x39],0xf7
        mov ax,[bp-0x6]
        mov [es:0x18],ax
        mov ax,[bp-0x8]
        mov [es:0x1a],ax
        mov ax,[bp-0xa]
        mov [es:0x1c],ax
        mov ax,[bp-0xc]
        mov [es:0x1e],ax
        push byte +0x0
        push word 0x113a
        push word [0xf82e]
        push word [0xf82c]
        call 0xf800:0x20fa
        db 0x8B,0xF0
        mov al,[0x563f]
        cbw
        db 0x0B,0xC0
        db 0x75,0x09
        mov dx,0x2
        db 0x8B,0xC6
        imul dx
        db 0x8B,0xF0
        cmp si,[0x85aa]
        db 0x76,0x05
        mov ax,[0x85aa]
        jmp short 0xf319
        db 0x8B,0xC6
        mov [0x85aa],ax
        mov byte [0xf844],0xff
        mov al,[0x85a7]
        cbw
        push ax
        mov al,[0x85a6]
        cbw
        push ax
        mov al,[0x85a5]
        cbw
        push ax
        call 0xc6c2:0x182d
        add sp,byte +0x6
        call 0xf901
        mov byte [0x5640],0x0
        call 0xfcf7
        or byte [es:0x4],0x1
        mov ax,[0xd69f]
        mov [es:0x20],ax
        mov [es:0x22],ax
        mov byte [es:0x0],0x1
        pop di
        pop si
        leave
        call 0xf089
        jcxz 0xf372
        call 0xf492
        db 0x73,0x0B
        mov byte [es:0x6],0x6
        call 0xf6a9
        stc
        ret
        call 0xf918
        clc
        ret
        call 0xf901
        pop di
        pop si
        leave
        call 0xfcf1
        mov byte [es:0x0],0x0
        mov [es:0x6],al
        stc
        ret
        push es
        push di
        push cx
        push ds
        pop es
        mov di,0xf847
        mov ax,0x494c
        stosw
        mov ax,0x4556
        stosw
        mov ax,cx
        aam
        add ax,0x3030
        xchg al,ah
        stosw
        xor ax,ax
        mov cx,0x5
        rep stosw
        pop cx
        pop di
        pop es
        ret
        test byte [es:0x3f],0x20
        db 0x74,0x0C
        pushf
        cli
        and byte [es:0x3f],0xcf
        popf
        call 0xf5c4
        test byte [es:0x39],0x2
        db 0x74,0x09
        and byte [es:0x39],0xfd
        jmp 0xf6a9
        mov al,[es:0x0]
        cmp al,0x1
        db 0x74,0x09
        cmp al,0x2
        db 0x74,0x05
        cmp al,0x3
        db 0x74,0x01
        ret
        mov ax,[0xd69f]
        cmp ax,[es:0x20]
        db 0x75,0x03
        jmp 0xf491
        mov [es:0x20],ax
        cmp byte [es:0x0],0x3
        db 0x75,0x27
        cmp byte [0x5640],0x2
        db 0x75,0x20
        mov ax,[0x85aa]
        mov dx,0xa
        imul dx
        cmp ax,[0xd69f]
        db 0x77,0x12
        mov al,[0xd6a8]
        push ax
        mov byte [0xd6a8],0x1
        call 0xc6c2:0x1362
        pop ax
        mov [0xd6a8],al
        call 0xfcf1
        cmp byte [es:0x0],0x1
        db 0x75,0x28
        mov ax,[0xd69f]
        sub ax,[es:0x22]
        cmp ax,byte +0x64
        db 0x72,0x52
        push es
        push ds
        pop es
        xor ax,ax
        mov di,0xfa5b
        stosw
        stosw
        stosb
        mov di,0xfa56
        stosw
        stosw
        stosb
        pop es
        mov byte [es:0x0],0x2
        jmp 0xf918
        cmp byte [es:0x0],0x2
        db 0x75,0x0A
        test byte [es:0x4],0x10
        db 0x74,0x27
        jmp short 0xf4e8
        cmp byte [0x5640],0x3
        db 0x75,0x03
        jmp 0xf5ee
        cmp byte [0x5640],0x2
        db 0x75,0x14
        cmp byte [es:0x0],0x3
        db 0x74,0x0C
        mov byte [es:0x0],0x3
        call 0xf7c4
        call 0xf918
        ret
        jcxz 0xf4e6
        push cx
        call 0xf0c1
        call 0xfcf1
        pop cx
        test ax,ax
        db 0x74,0x46
        mov bx,ax
        call 0xf0ce
        mov [es:0x2a],ax
        mov [es:0x2c],dx
        cmp dx,0x113a
        db 0x73,0x32
        mov bx,0x113a
        div bx
        test dx,dx
        db 0x74,0x01
        inc ax
        mov cx,ax
        push cx
        push byte +0x0
        push word 0x113a
        push word [0xf82e]
        push word [0xf82c]
        call 0xf800:0x20fa
        call 0xfcf1
        pop cx
        cmp byte [0x563f],0x0
        db 0x75,0x02
        shl ax,1
        cmp cx,ax
        db 0x77,0x02
        clc
        ret
        stc
        ret
        and byte [es:0x4],0xef
        mov ax,[0xd69f]
        sub ax,[es:0x26]
        cmp ax,byte +0x8
        db 0x76,0x03
        jmp 0xf58f
        mov cx,[es:0x28]
        call 0xf492
        db 0x73,0x03
        jmp 0xf59e
        inc byte [0x9757]
        push cx
        mov cl,0x3
        call 0xf8ac
        pop cx
        mov ax,[0xd69f]
        sub ax,[es:0x26]
        cmp ax,byte +0x8
        db 0x77,0x75
        mov al,[0x85a9]
        mov [es:0x30],al
        mov ax,[0x85aa]
        mov [es:0x2e],ax
        or byte [es:0x4],0x20
        mov byte [0x85a9],0x0
        mov [0x85aa],cx
        pushf
        cli
        call 0xf0a0
        mov [0x5641],ax
        push ax
        call 0xd90c:0x1ad
        pop cx
        popf
        push dx
        push ax
        push cx
        push word [es:0x24]
        call 0xc6c2:0xd24
        add sp,byte +0x8
        dec byte [0x9757]
        call 0xfcf1
        mov al,[es:0x2]
        call 0xf7e1
        push es
        mov es,dx
        mov al,[es:bx]
        mov byte [es:bx],0xff
        pop es
        mov [es:0x38],al
        or byte [es:0x4],0x40
        mov byte [es:0x0],0x3
        call 0xf7c4
        jmp 0xf918
        mov byte [es:0x6],0x7
        jmp 0xf6a9
        dec byte [0x9757]
        jmp short 0xf58f
        mov byte [es:0x6],0x6
        jmp 0xf6a9
        test byte [es:0x4],0x20
        db 0x74,0x14
        mov al,[es:0x30]
        mov [0x85a9],al
        mov ax,[es:0x2e]
        mov [0x85aa],ax
        and byte [es:0x4],0xdf
        ret
        pushf
        cli
        mov al,[0xa7af]
        and al,0x3f
        cmp al,0x10
        db 0x74,0x04
        cmp al,0x4
        db 0x75,0x19
        mov byte [0xa7af],0x1
        mov byte [0xa7b0],0x6
        popf
        call 0xdca2:0x371
        call 0x7df:0x1d35
        call 0xfcf1
        ret
        popf
        ret
        mov byte [es:0x0],0x6
        call 0xf81d
        push byte +0x13
        call 0xb060:0xad9
        add sp,byte +0x2
        inc byte [0x9757]
        call 0xf8aa
        mov byte [0xd0ac],0x0
        call 0xd90c:0x16c
        mov byte [0xf844],0xff
        call 0xc6c2:0xbc5
        call 0xd20a:0x8
        call 0xfcf1
        mov ax,[es:0x2a]
        mov dx,[es:0x2c]
        sub ax,byte +0x1
        sbb dx,byte +0x0
        les bx,[0xf83c]
        mov [es:bx+0x18],ax
        mov [es:bx+0x1a],dx
        call 0xd0c0:0x86f
        mov byte [0x5640],0x4
        call 0xfcf1
        call 0xf721
        call 0xf901
        mov al,[es:0x2]
        call 0xf7e1
        mov cl,[0x563d]
        push es
        mov es,dx
        mov [es:bx],cl
        mov byte [es:bx+0x6],0x0
        pop es
        and byte [es:0x4],0xbf
        or byte [es:0x4],0x8
        mov byte [es:0x3],0x0
        mov byte [es:0x0],0x0
        call 0xf5a7
        pushf
        cli
        test byte [es:0x3f],0x1
        db 0x74,0x09
        or byte [es:0x3f],0x10
        popf
        jmp short 0xf69e
        popf
        call 0xf04c
        call 0xf5c4
        call 0x7df:0x1d38
        call 0xf8ec
        jmp 0xf918
        mov al,[es:0x0]
        cmp al,0x1
        db 0x74,0x09
        cmp al,0x2
        db 0x74,0x05
        cmp al,0x3
        db 0x74,0x01
        ret
        mov byte [es:0x0],0x6
        and byte [es:0x4],0xef
        mov byte [0x5640],0x0
        and byte [es:0x3f],0x0
        inc byte [0x9757]
        call 0xf8aa
        call 0xf04c
        call 0xf721
        call 0xf901
        call 0xf8ec
        call 0xf6f9
        mov byte [es:0x0],0x0
        mov byte [es:0x3],0x0
        call 0xf5a7
        jmp 0xf918
        test byte [es:0x4],0x40
        db 0x74,0x1F
        and byte [es:0x4],0xbf
        mov al,[es:0x2]
        call 0xf7e1
        mov cl,[es:0x38]
        push es
        mov es,dx
        cmp byte [es:bx],0xff
        db 0x75,0x03
        mov [es:bx],cl
        pop es
        ret
        mov byte [0xd0ac],0x0
        mov al,[0x85a7]
        cbw
        push ax
        mov al,[0x85a6]
        cbw
        push ax
        push byte +0x0
        call 0xc6c2:0x182d
        add sp,byte +0x6
        call 0xd90c:0x16c
        cmp byte [0x5640],0x4
        db 0x74,0x3B
        call 0xfcf1
        mov ax,[es:0x18]
        mov dx,[es:0x1a]
        mov cx,[es:0x1c]
        mov si,[es:0x1e]
        les bx,[0xf83c]
        mov [es:bx+0x22],ax
        mov [es:bx+0x20],dx
        mov [es:bx+0x1e],cx
        mov [es:bx+0x1c],si
        push byte +0x1
        push byte +0x0
        mov al,[0x563d]
        cbw
        push ax
        call 0xd0c0:0xb19
        add sp,byte +0x6
        call 0xd6cc:0x55
        xor di,di
        push di
        call 0xd1f7:0xee
        add sp,byte +0x2
        inc di
        cmp di,byte +0x20
        db 0x7C,0xF1
        call 0xf7a5
        call 0xfcf1
        and byte [es:0x4],0xfe
        jmp short 0xf7c4
        push ds
        mov ax,0x6ff4
        mov ds,ax
        mov dx,[0x0]
        pop ds
        xor cx,cx
        mov al,cl
        xor ah,ah
        shr dx,1
        adc ah,0x0
        int 0x46
        inc cx
        cmp cx,byte +0x10
        db 0x72,0xEF
        ret
        push si
        mov ax,0x700
        call 0xf99b
        call 0x15df:0xf
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        call 0xc303:0xf62
        call 0xfcf1
        pop si
        ret
        push es
        push cx
        xor ah,ah
        push ax
        call 0xd9f2:0xc
        add sp,byte +0x2
        xor ah,ah
        mov cx,0x18
        mul cx
        les bx,[0xe5f9]
        add bx,ax
        sub bx,0x30a
        mov dx,es
        pop cx
        pop es
        ret
        push ax
        mov ah,al
        shr al,byte 0x4
        add al,0x41
        stosb
        mov al,ah
        and al,0xf
        inc al
        aam
        add ax,0x3030
        xchg al,ah
        stosw
        pop ax
        ret
        push si
        push di
        push cx
        cld
        mov di,0x8
        mov al,[es:0x6]
        test al,al
        db 0x74,0x11
        cmp al,0x7
        db 0x77,0x26
        dec al
        mov ah,0x7
        mul ah
        mov si,0x39fa
        add si,ax
        jmp short 0xf859
        test byte [es:0x4],0x8
        db 0x74,0x11
        mov al,[es:0x2]
        call 0xf804
        mov ax,0x4f20
        stosw
        mov ax,0x204b
        stosw
        jmp short 0xf863
        mov si,0x39f3
        mov cx,0x7
        mov al,[cs:si]
        stosb
        inc si
        loop 0xf85c
        mov byte [es:0xf],0x0
        mov di,0x10
        mov al,[es:0x2]
        call 0xf804
        mov al,0x20
        stosb
        mov al,[es:0x0]
        mov si,0x3d61
        cmp al,0x2
        db 0x74,0x15
        mov si,0x3d64
        cmp al,0x3
        db 0x74,0x0E
        mov si,0x3d67
        cmp al,0x1
        db 0x74,0x07
        cmp al,0x6
        db 0x74,0x03
        mov si,0x3d6a
        mov cx,0x3
        mov al,[cs:si]
        stosb
        inc si
        loop 0xf899
        mov byte [es:0x17],0x0
        pop cx
        pop di
        pop si
        ret
        mov cl,0xa
        pushf
        sti
        push dx
        mov dx,[0xd69f]
        mov ax,[0xd69f]
        sub ax,dx
        db 0x74,0xF9
        push ax
        call 0xf8ce
        pop ax
        db 0x74,0x08
        cmp al,cl
        db 0x72,0xEE
        mov al,0x1
        jmp short 0xf8cb
        xor al,al
        pop dx
        popf
        ret
        push ds
        push ax
        push bx
        mov ax,0xa850
        mov ds,ax
        cmp word [0x6],byte -0x1
        db 0x74,0x0B
        mov bl,[0x8]
        call 0xfb00:0x552
        cmp al,bl
        pop bx
        pop ax
        pop ds
        ret
        call 0xfcf1
        test byte [es:0x39],0x4
        db 0x74,0x09
        and byte [es:0x39],0xfb
        call 0xf901
        ret
        pushf
        cli
        dec byte [0x9757]
        db 0x75,0x0D
        cmp word [0xffa6],byte +0x1
        db 0x76,0x06
        mov word [0xffa6],0x1
        popf
        ret
        or byte [es:0x4],0x4
        mov byte [0xd6ab],0x50
        ret
        test byte [es:0x4],0x80
        db 0x74,0x6E
        test byte [es:0x4],0x4
        db 0x74,0x66
        cmp byte [0xd6a8],0x0
        db 0x75,0x5F
        and byte [es:0x4],0xfb
        cmp byte [es:0x0],0x0
        db 0x75,0x06
        mov byte [es:0x3],0x0
        call 0xf81d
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
        call 0xfcf1
        add sp,byte +0x8
        mov ax,0x315
        call 0xf99b
        mov ax,0x8
        cmp byte [es:0x3],0x0
        db 0x74,0x03
        mov ax,0x10
        push es
        push ax
        call 0xb1b1:0x5b
        call 0xfcf1
        add sp,byte +0x4
        mov ah,[bp-0x2]
        mov al,[bp-0x1]
        call 0xf99b
        mov sp,bp
        pop bp
        ret
        push ax
        xor dx,dx
        mov dl,al
        push dx
        mov dl,ah
        push dx
        call 0xb1b1:0x26
        call 0xfcf1
        add sp,byte +0x4
        pop ax
        ret
        push cs
        push si
        call 0xb1b1:0x5b
        call 0xfcf1
        add sp,byte +0x4
        ret
        cmp ax,0x3d3d
        cmp ax,0x5420
        db 0x72,0x61
        arpl [bp+di+0x20],bp
        inc sp
        popa
        db 0x74,0x61
        and [di],bh
        cmp ax,0x3d3d
        and [bx+si],al
        push dx
        inc bp
        inc bx
        and [bx+di+0x52],al
        dec bp
        cmp al,[bx+si]
        and [di],bh
        cmp ax,0x3d
        or [bx+si],al
        clc
        outsw
        adc [bx+si],al
        clc
        outsw
        adc [bx+si],al
        clc
        outsw
        add [bx+si],al
        add [bx+si],al
        dec di
        inc si
        inc si
        and [bx+si],ah
        and [bx+si],ah
        dec si
        dec di
        and [bx+si+0x41],dl
        inc sp
        and [bp+0x4f],cl
        and [di+0x45],cl
        dec bp
        and [si+0x49],al
        inc di
        dec cx
        push sp
        inc cx
        dec sp
        dec si
        dec di
        and [bp+di+0x4c],dl
        dec di
        push sp
        dec sp
        dec di
        dec di
        push ax
        aas
        and [bx+si],ah
        push sp
        dec di
        dec di
        and [si+0x4e],cl
        inc di
        dec bp
        dec cx
        push bx
        push bx
        inc bp
        inc sp
        and [bx+si+0x6],ah
        mov ax,0x1486
        call 0xfcfd
        cmp word [bp-0x4e],byte +0x0
        db 0x75,0x08
        call 0xfa4a
        db 0x73,0x03
        call 0xfb3c
        mov ax,0x163f
        call 0xfcfd
        pop es
        popa
        retf
        push cx
        push si
        xor si,si
        cmp si,[bp-0x14]
        db 0x73,0x12
        cmp si,byte +0x40
        db 0x73,0x0D
        mov al,[ss:bp+si-0x100]
        call 0xfa6c
        db 0x72,0x06
        inc si
        jmp short 0xfa4e
        clc
        jmp short 0xfa69
        stc
        pop si
        pop cx
        ret
        push ax
        push bx
        push cx
        push dx
        push si
        push di
        push ds
        push es
        xor ah,ah
        mov bx,0x24
        mul bx
        add ax,0x4800
        mov si,ax
        mov ax,0xa2ae
        mov ds,ax
        cmp byte [si],0x0
        db 0x75,0x03
        jmp 0xfb32
        mov ax,[si+0x1c]
        mov dx,[si+0x1e]
        mov cx,ax
        or cx,dx
        db 0x75,0x03
        jmp 0xfb32
        cmp dx,0x100
        db 0x72,0x03
        jmp 0xfb32
        cmp word [si+0x22],0x100
        db 0x72,0x03
        jmp 0xfb32
        mov ax,0x7800
        mov es,ax
        mov di,0x40
        mov cx,0x40
        mov ax,[es:di]
        cmp ax,byte -0x1
        db 0x74,0x67
        and ax,0x7fff
        cmp ax,si
        db 0x75,0x60
        push cx
        push si
        push di
        add di,byte +0x2
        mov cx,0x8
        cld
        repe cmpsw
        pop di
        pop si
        pop cx
        db 0x75,0x4F
        mov ax,[si+0x1c]
        cmp ax,[es:di+0x12]
        db 0x75,0x46
        cmp ax,[es:di+0x20]
        db 0x75,0x40
        mov ax,[si+0x1e]
        cmp ax,[es:di+0x14]
        db 0x75,0x37
        cmp ax,[es:di+0x22]
        db 0x75,0x31
        mov ax,[si+0x20]
        cmp ax,[es:di+0x16]
        db 0x75,0x28
        mov ax,[si+0x22]
        cmp ax,[es:di+0x18]
        db 0x75,0x1F
        xor ax,ax
        cmp byte [si+0x13],0x0
        db 0x74,0x01
        inc ax
        cmp ax,[es:di+0x1a]
        db 0x75,0x10
        cmp word [es:di+0x1c],byte +0x0
        db 0x75,0x09
        cmp word [es:di+0x1e],byte +0x0
        db 0x75,0x02
        jmp short 0xfb32
        add di,0x1fc
        loop 0xfaba
        stc
        jmp short 0xfb33
        clc
        pop es
        pop ds
        pop di
        pop si
        pop dx
        pop cx
        pop bx
        pop ax
        ret
        push word [bp-0x12]
        push word [bp-0x56]
        mov word [bp-0x56],0x0
        inc byte [0x9757]
        call 0xcfc6:0xd93
        xor si,si
        cmp si,[bp-0x14]
        db 0x73,0x44
        cmp si,byte +0x40
        db 0x73,0x3F
        mov al,[ss:bp+si-0x100]
        call 0xfa6c
        db 0x73,0x32
        push si
        call 0xfc2c
        mov [bp-0x12],si
        mov ax,0x9e8
        call 0xfcfd
        cmp word [bp-0x1a],byte +0x0
        db 0x75,0x0F
        cmp word [bp-0x6c],byte +0x0
        db 0x74,0x09
        mov ax,0x163f
        call 0xfcfd
        call 0xfbc2
        call 0xfc77
        pop si
        cmp word [bp-0x4e],byte +0x0
        db 0x75,0x09
        cmp word [bp-0x50],byte +0x0
        db 0x75,0x03
        inc si
        jmp short 0xfb52
        pushf
        cli
        dec byte [0x9757]
        db 0x75,0x06
        mov word [0xffa6],0x1
        popf
        pop word [bp-0x56]
        pop word [bp-0x12]
        mov word [bp-0x50],0x0
        mov ax,0x9e8
        call 0xfcfd
        mov ax,0x1dee
        call 0xfcfd
        ret
        mov cx,0x14
        push cx
        call 0xd1f7:0x126
        pop cx
        or ax,ax
        db 0x75,0x51
        push cx
        call 0xcfc6:0xd75
        pop cx
        or ax,ax
        db 0x74,0x0D
        push cx
        call 0xd1f7:0x12f
        call 0xfc22
        pop cx
        loop 0xfbc5
        ret
        mov ax,0xe70b
        call 0xfcfd
        cmp word [bp-0x50],byte +0x0
        db 0x75,0x1E
        cmp word [bp-0x4e],byte +0x0
        db 0x75,0x18
        cmp word [bp-0x1e],0xec
        db 0x75,0x11
        mov ax,0xd70
        call 0xfcfd
        mov word [bp-0x6c],0x0
        mov word [bp-0x116],0x0
        mov word [bp-0x56],0x0
        call 0xd1f7:0xe3
        call 0xd1f7:0x12f
        ret
        mov ax,[0xd69f]
        cmp ax,[0xd69f]
        db 0x74,0xFA
        ret
        push ax
        push bx
        push cx
        push si
        push di
        push ds
        push es
        mov cl,al
        mov ax,0x6fd4
        mov es,ax
        mov [es:0x150],cl
        xor ch,ch
        mov bx,cx
        shr bx,byte 0x3
        mov ax,0x7800
        mov ds,ax
        mov al,[bx+0x7fec]
        mov [es:0x151],al
        mov al,cl
        xor ah,ah
        mov bx,0x24
        mul bx
        add ax,0x4812
        mov si,ax
        mov ax,0xa2ae
        mov ds,ax
        mov di,0x152
        mov cx,0xa
        cld
        rep movsb
        pop es
        pop ds
        pop di
        pop si
        pop cx
        pop bx
        pop ax
        ret
        push ax
        push bx
        push cx
        push si
        push di
        push ds
        push es
        mov ax,0x6fd4
        mov ds,ax
        mov cl,[0x150]
        xor ch,ch
        mov bx,cx
        shr bx,byte 0x3
        mov al,0x1
        and cl,0x7
        shl al,cl
        test [0x151],al
        db 0x75,0x2D
        mov ax,0x7800
        mov es,ax
        mov al,[0x151]
        mov [es:bx+0x7fec],al
        mov al,[0x150]
        xor ah,ah
        mov bx,0x24
        mul bx
        add ax,0x4812
        mov di,ax
        mov ax,0xa2ae
        mov es,ax
        mov si,0x152
        mov cx,0xa
        cld
        pushf
        cli
        rep movsb
        popf
        pop es
        pop ds
        pop di
        pop si
        pop cx
        pop bx
        pop ax
        ret
        mov al,[es:bx+0x12]
        cbw
        cmp word [bp-0x118],byte +0x1
        db 0x75,0x14
        add ax,[bp-0x12c]
        cmp ax,byte +0x78
        db 0x7E,0x03
        mov ax,0x78
        cmp ax,byte -0x78
        db 0x7D,0x03
        mov ax,0xff88
        retf
        push ax
        call 0xfcf7
        pop ax
        ret
        mov ax,0x6ff8
        mov es,ax
        ret
        push cs
        push word 0x3d09
        push word 0xe6e6
        push word 0xf080
        push ax
        retf
        ret
        push ax
        push es
        call 0xfcf7
        test byte [es:0x39],0x8
        pop es
        pop ax
        db 0x74,0x03
        jmp 0xf2c2
        push byte +0x0
        push byte +0x1
        call 0xb1b1:0x26
        jmp 0xc6c2:0x29e
        mov ax,0x716
        call 0xf99b
        push byte +0x3
        push ds
        push byte +0x20
        push ds
        push word 0x8634
        push cs
        push word 0x3d52
        call 0xb354:0x1c6
        add sp,byte +0xe
        push byte +0x0
        push byte +0x7
        call 0xb1b1:0x26
        add sp,byte +0x4
        retf
        dec sp
        imul si,[bp+0x65],word 0x7320
        popa
        insw
        db 0x70,0x6C
        imul bp,[bp+0x67],word 0x3a
        push dx
        inc sp
        pop cx
        push dx
        inc bp
        inc bx
        db 0x2E,0x2E,0x2E,0x20,0x20
        and [bx+si+0x36],ah
        cmp word [bp+0x10],byte +0x0
        db 0x75,0x3A
        cmp word [ss:bp+0xe],byte +0x0
        db 0x74,0x30
        mov si,0x6
        mov cx,0x2
        mov ax,[ss:bp+si]
        mov dx,[ss:bp+si+0x2]
        mov bx,dx
        shr dx,byte 0xc
        shl bx,byte 0x4
        add ax,bx
        adc dx,byte +0x0
        cmp dx,byte +0x8
        db 0x72,0x14
        add ax,[ss:bp+0xe]
        adc dx,byte +0x0
        cmp dx,byte +0x10
        db 0x73,0x08
        add si,byte +0x4
        loop 0xfd82
        popa
        stc
        retf
        popa
        clc
        retf
        pushf
        push ax
        push es
        mov ax,0x6df
        mov es,ax
        mov al,[0xa7af]
        and al,0x3f
        mov [es:0x3],al
        pop es
        pop ax
        popf
        retf
        push bp
        mov bp,sp
        pushf
        pusha
        push ds
        push es
        mov ax,0x8010
        mov ds,ax
        call 0x6df:0x100
        call 0x7000:0x29c9
        pop es
        pop ds
        popa
        popf
        pop bp
        jmp 0xb060:0x35d
        pushf
        pusha
        push ds
        push es
        push bp
        mov bp,sp
        sub sp,byte +0xe
        cld
        mov ax,0x8010
        mov ds,ax
        push ss
        lea ax,[bp-0x2]
        push ax
        push ss
        lea ax,[bp-0x1]
        push ax
        call 0xb1b1:0x81
        add sp,byte +0x8
        mov ax,0x6dd4
        mov es,ax
        xor ax,ax
        mov si,0x40
        mov cx,0x40
        cmp byte [es:si],0x0
        db 0x74,0x01
        inc ax
        add si,byte +0x30
        loop 0xfe16
        lea di,[bp-0x4]
        mov byte [ss:di+0x1],0x0
        mov bx,0xa
        mov cx,0x5
        xor dx,dx
        div bx
        add dl,0x30
        mov [ss:di],dl
        dec di
        loop 0xfe30
        mov word [ss:bp-0xd],0x4e55
        mov word [ss:bp-0xb],0x4f44
        mov byte [ss:bp-0x9],0x3a
        push byte +0x1e
        push byte +0x0
        call 0xb1b1:0x26
        add sp,byte +0x4
        push ss
        lea ax,[bp-0xd]
        push ax
        call 0xb1b1:0x5b
        add sp,byte +0x4
        xor ax,ax
        mov al,[ss:bp-0x2]
        push ax
        mov al,[ss:bp-0x1]
        push ax
        call 0xb1b1:0x26
        add sp,byte +0x4
        mov sp,bp
        pop bp
        pop es
        pop ds
        popa
        popf
        retf
        call [bx+0xa]
        o32 or dh,[bx+di+0xa]
        db 0x7D,0x0A
        mov [bp+si],cx
        xchg ax,bp
        or ah,[bp+si-0x69f6]
        ds lahf
        cmp [ds:0x4552],ch
        push si
        inc bp
        push dx
        inc dx
        add [bx+di],bh
        cs inc bp
        push cx
        db 0x00
