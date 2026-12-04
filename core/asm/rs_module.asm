bits 16
cpu 386
org 0x29000
        jmp 0x9021
        jmp 0x904f
        jmp 0x90c5
        jmp 0x96e2
        jmp 0x95a0
        jmp 0x95ce
        jmp 0x95ed
        jmp 0x958c
        jmp 0x96c7
        jmp 0x96cc
        jmp 0x96cd
        call 0xe704:0x81
        push es
        mov ax,0x7800
        mov es,ax
        mov byte [es:0x8],0x2
        pop es
        call 0xf080:0x0
        push es
        mov dx,0x7800
        mov es,dx
        mov byte [es:0x8],0x0
        pop es
        cmp ax,byte +0x75
        db 0x75,0x02
        xor ax,ax
        mov dl,al
        retf
        push ax
        push es
        mov ax,0x7800
        mov es,ax
        cmp byte [es:0x8],0x2
        pop es
        pop ax
        db 0x74,0x05
        jmp 0x7df:0x9cf
        call 0x7df:0x9ed
        xor ax,ax
        call 0xb99a:0x7
        push es
        mov ax,0x7800
        mov es,ax
        xor ax,ax
        mov al,[es:0xb]
        mov [bp-0x320],ax
        mov [bp-0x31e],ax
        pop es
        mov word [bp-0x118],0x6
        mov word [bp-0x274],0x8
        mov word [bp-0x31c],0x1
        mov word [bp-0x25e],0xac44
        mov word [bp-0x264],0x2
        mov word [bp-0x272],0x1
        mov word [bp-0x270],0xffff
        mov word [bp-0x266],0x1
        mov word [bp-0x26c],0x0
        mov word [bp-0x26a],0x0
        jmp 0x96e2
        cmp word [bp-0x274],byte +0x8
        db 0x74,0x05
        jmp 0x7400:0xa
        cmp al,0x75
        db 0x75,0x03
        jmp 0x935a
        cmp al,0x79
        db 0x75,0x03
        jmp 0x934c
        cmp al,0x78
        db 0x75,0x03
        jmp 0x9317
        cmp al,0x7a
        db 0x75,0x03
        jmp 0x933d
        cmp al,0x80
        db 0x72,0x0F
        cmp al,0xbf
        db 0x77,0x0B
        call 0x953a
        db 0x73,0x03
        jmp 0x936e
        jmp 0x9332
        cmp al,0x44
        db 0x75,0x03
        jmp 0x9332
        cmp al,0x2e
        db 0x75,0x03
        jmp 0x91d6
        cmp al,0xd
        db 0x75,0x03
        jmp 0x91e3
        cmp al,0x3c
        db 0x75,0x03
        jmp 0x91e9
        cmp al,0x5e
        db 0x75,0x03
        jmp 0x9205
        cmp al,0x3e
        db 0x75,0x03
        jmp 0x91f7
        cmp al,0x21
        db 0x75,0x03
        jmp 0x9213
        mov di,0x1
        cmp al,0x2b
        db 0x75,0x03
        jmp 0x9264
        cmp al,0x1c
        db 0x75,0x03
        jmp 0x9264
        cmp al,0xf1
        db 0x75,0x03
        jmp 0x9228
        mov di,0xffff
        cmp al,0x2d
        db 0x75,0x03
        jmp 0x9264
        cmp al,0x1d
        db 0x75,0x03
        jmp 0x9264
        cmp al,0xf2
        db 0x75,0x03
        jmp 0x9228
        cmp al,0x30
        db 0x73,0x03
        jmp 0x9365
        cmp al,0x39
        db 0x76,0x03
        jmp 0x9365
        cmp word [bp-0x31c],byte +0x0
        db 0x75,0x03
        jmp 0x936e
        cmp word [bp-0x31c],byte +0x3
        db 0x74,0x45
        cmp word [bp-0x31c],byte +0x4
        db 0x75,0x03
        jmp 0x936e
        sub al,0x30
        xor ah,ah
        mov bx,ax
        xor ax,ax
        cmp word [bp-0x2da],byte +0x0
        db 0x74,0x0E
        cmp word [bp-0x2da],byte +0x5
        db 0x72,0x03
        jmp 0x936e
        mov ax,[bp-0x2d8]
        mov cx,0xa
        mul cx
        or dx,dx
        db 0x74,0x03
        jmp 0x936e
        add ax,bx
        db 0x73,0x03
        jmp 0x936e
        mov [bp-0x2d8],ax
        inc word [bp-0x2da]
        jmp 0x9371
        sub al,0x31
        cmp al,0x2
        db 0x76,0x03
        jmp 0x936e
        xor ah,ah
        call 0x93ed
        jmp 0x9312
        cmp word [bp-0x2da],byte +0x0
        db 0x74,0x03
        jmp 0x9371
        jmp 0x9332
        call 0x9375
        jmp 0x9371
        call 0x9375
        mov bx,[bp-0x31c]
        mov al,[cs:bx+0x404]
        jmp short 0x921f
        call 0x9375
        mov bx,[bp-0x31c]
        mov al,[cs:bx+0x409]
        jmp short 0x921f
        call 0x9375
        mov bx,[bp-0x31c]
        mov al,[cs:bx+0x40e]
        jmp short 0x921f
        call 0x9375
        mov bx,[bp-0x31c]
        mov al,[cs:bx+0x413]
        xor ah,ah
        mov [bp-0x31c],ax
        jmp 0x9371
        mov ax,[0xd69f]
        sub ax,[bp-0x26c]
        mov cx,[0xd69a]
        cmp cx,byte +0x1
        db 0x73,0x03
        mov cx,0x1
        cmp word [bp-0x31c],byte +0x1
        db 0x75,0x0C
        cmp ax,byte +0x14
        db 0x73,0x07
        mov ax,0x64
        mul cx
        mov cx,ax
        cmp cx,0x3e8
        db 0x76,0x03
        mov cx,0x3e8
        mov ax,di
        imul cx
        mov di,ax
        mov ax,[0xd69f]
        mov [bp-0x26c],ax
        call 0x9375
        cmp word [bp-0x31c],byte +0x0
        db 0x75,0x03
        jmp 0x9303
        cmp word [bp-0x31c],byte +0x2
        db 0x74,0x2A
        cmp word [bp-0x31c],byte +0x3
        db 0x74,0x3E
        cmp word [bp-0x31c],byte +0x4
        db 0x74,0x67
        mov ax,[bp-0x25e]
        add ax,di
        cmp ax,0x2710
        db 0x73,0x03
        mov ax,0x2710
        cmp ax,0xac44
        db 0x76,0x03
        mov ax,0xac44
        mov [bp-0x25e],ax
        jmp short 0x9312
        mov ax,[bp-0x264]
        add ax,di
        cmp ax,byte +0x0
        db 0x7D,0x02
        xor ax,ax
        cmp ax,byte +0x2
        db 0x7E,0x03
        mov ax,0x2
        mov [bp-0x264],ax
        jmp short 0x9312
        call 0x93ba
        cmp ax,byte +0x3
        db 0x75,0x0E
        cmp di,byte +0x0
        db 0x7C,0x04
        xor ax,ax
        jmp short 0x92e8
        mov ax,0x2
        jmp short 0x92e8
        cmp di,byte +0x0
        db 0x7C,0x0A
        inc ax
        cmp ax,byte +0x3
        db 0x72,0x0A
        xor ax,ax
        jmp short 0x92e8
        dec ax
        db 0x79,0x03
        mov ax,0x2
        call 0x93ed
        jmp short 0x9312
        call 0x93ba
        cmp ax,byte +0x3
        db 0x74,0x7C
        xor ax,ax
        cmp di,byte +0x0
        db 0x7C,0x01
        inc ax
        mov [bp-0x26a],ax
        jmp short 0x9312
        call 0x6c00:0x64e
        cmp ax,[bp-0x14]
        db 0x73,0x64
        call 0x9501
        jmp short 0x9371
        call 0x9424
        jmp short 0x9371
        call 0x9375
        mov word [bp-0x2dc],0x0
        mov word [bp-0x272],0x1
        call 0x948a
        mov ax,[bp-0x2dc]
        or ax,ax
        db 0x74,0x40
        retf
        call 0x9375
        call 0x943f
        call 0x94a7
        jmp short 0x9371
        call 0x9375
        call 0x943f
        or ax,ax
        db 0x75,0x2A
        call 0x94a7
        jmp short 0x9371
        call 0x9375
        call 0x943f
        mov ax,0x79
        jmp 0x7400:0xa
        call 0x946e
        or ax,ax
        db 0x75,0x10
        mov ax,0x75
        retf
        cmp al,0x41
        db 0x72,0x05
        cmp al,0x4f
        db 0x77,0x01
        retf
        xor ax,ax
        retf
        mov ax,0x1
        retf
        cmp word [bp-0x2da],byte +0x0
        db 0x74,0x3D
        mov ax,[bp-0x2d8]
        cmp word [bp-0x31c],byte +0x1
        db 0x75,0x16
        cmp ax,0x2710
        db 0x73,0x03
        mov ax,0x2710
        cmp ax,0xac44
        db 0x76,0x03
        mov ax,0xac44
        mov [bp-0x25e],ax
        jmp short 0x93b0
        mov bx,0x0
        cmp ax,byte +0x8
        db 0x76,0x07
        inc bx
        cmp ax,byte +0xc
        db 0x76,0x01
        inc bx
        mov [bp-0x264],bx
        mov word [bp-0x2da],0x0
        call 0x9424
        ret
        xor ax,ax
        cmp word [bp-0x25e],0xac44
        db 0x75,0x07
        cmp word [bp-0x264],byte +0x2
        db 0x74,0x21
        inc ax
        cmp word [bp-0x25e],0x9bdc
        db 0x75,0x07
        cmp word [bp-0x264],byte +0x1
        db 0x74,0x11
        inc ax
        cmp word [bp-0x25e],0x65b8
        db 0x75,0x07
        cmp word [bp-0x264],byte +0x1
        db 0x74,0x01
        inc ax
        ret
        mov bx,ax
        shl bx,1
        mov ax,[cs:bx+0x418]
        mov [bp-0x25e],ax
        mov ax,[cs:bx+0x41e]
        mov [bp-0x264],ax
        ret
        add [si],al
        add [bx+si],ax
        add ax,[bp+di]
        add al,[bp+si]
        add al,0x1
        add [si],al
        add al,0x0
        add ax,[bp+di]
        add [bp+si],ax
        add al,0x1
        inc sp
        lodsb
        fcomp qword [bp+di+0x65b8]
        add al,[bx+si]
        add [bx+si],ax
        add [bx+si],ax
        call 0x93ba
        cmp ax,byte +0x3
        db 0x75,0x06
        mov word [bp-0x26a],0x0
        mov word [bp-0x266],0x1
        mov word [bp-0x2c4],0x0
        ret
        cmp word [bp-0x270],byte -0x1
        db 0x74,0x1F
        call 0xcfc6:0xd75
        or ax,ax
        db 0x74,0x16
        push word [bp-0x270]
        call 0xd09f:0x3
        add sp,byte +0x2
        mov word [bp-0x270],0xffff
        mov ax,0x1
        ret
        mov word [bp-0x270],0xffff
        xor ax,ax
        ret
        call 0x943f
        call 0xcfc6:0xd75
        or ax,ax
        db 0x75,0x06
        call 0x7400:0x10
        ret
        mov word [bp-0x2c4],0xfffb
        mov ax,0xfffb
        ret
        call 0x946e
        or ax,ax
        db 0x75,0x15
        mov word [bp-0x2d6],0x0
        mov word [bp-0x266],0x1
        call 0xb99a:0x13
        mov [bp-0x2c4],ax
        ret
        cmp byte [0xa7ae],0x0
        db 0x75,0x4C
        test byte [0xa7af],0x3f
        db 0x75,0x45
        call 0xcfc6:0xd75
        or ax,ax
        db 0x75,0x3C
        cmp word [bp-0x31a],byte -0x1
        db 0x74,0x0D
        cmp word [bp-0x2de],byte +0x0
        db 0x75,0x2D
        mov ax,[bp-0x31a]
        jmp short 0x94ec
        cmp word [bp-0x14],byte +0x0
        db 0x74,0x21
        cmp word [bp-0x1a],byte +0x0
        db 0x75,0x1B
        mov ax,[bp-0x2d4]
        sub ax,0x4800
        xor dx,dx
        mov cx,0x24
        div cx
        mov [bp-0x270],ax
        push ax
        call 0xcfc6:0xce9
        add sp,byte +0x2
        ret
        mov word [bp-0x2c4],0xfffb
        ret
        cmp ax,[bp-0x12]
        db 0x75,0x03
        xor ax,ax
        ret
        push ax
        call 0x946e
        pop bx
        or ax,ax
        db 0x75,0x27
        mov [bp-0x12],bx
        call 0xf080:0xe6ff
        mov ax,[bp-0x16]
        mov [bp-0x2d4],ax
        mov ax,0x7800
        mov es,ax
        xor ax,ax
        mov al,[es:0xb]
        mov [bp-0x320],ax
        mov [bp-0x31e],ax
        call 0x9424
        xor ax,ax
        ret
        push es
        and ax,byte +0x3f
        push ax
        call 0xd9f2:0xc
        add sp,byte +0x2
        cmp ax,byte +0x23
        db 0x72,0x3D
        cmp ax,byte +0x62
        db 0x77,0x38
        mov bx,0x18
        mul bx
        les bx,[0xe5f9]
        add bx,ax
        sub bx,0x30a
        xor ax,ax
        mov al,[es:bx]
        cmp ax,0x80
        db 0x73,0x1F
        xor si,si
        cmp si,[bp-0x14]
        db 0x73,0x18
        cmp al,[ss:bp+si-0x100]
        db 0x74,0x03
        inc si
        jmp short 0x956c
        pop es
        mov ax,si
        call 0x9501
        or ax,ax
        db 0x75,0x02
        clc
        ret
        stc
        ret
        pop es
        stc
        ret
        cmp word [bp-0x118],byte +0x6
        db 0x75,0x08
        cmp word [bp-0x274],byte +0x8
        db 0x75,0x01
        retf
        jmp 0x7df:0x9de
        cmp word [bp-0x25e],0x2710
        db 0x72,0x22
        cmp word [bp-0x25e],0xac44
        db 0x77,0x1A
        cmp word [bp-0x264],byte +0x2
        db 0x77,0x13
        mov ax,[bp-0x316]
        mov dx,[bp-0x314]
        mov [bp-0x312],ax
        mov [bp-0x310],dx
        xor ax,ax
        retf
        mov ax,0x1
        retf
        mov ax,0xac44
        sub ax,[bp-0x25e]
        mov [0x580],ax
        mov [0x582],ax
        mov word [0x584],0x0
        mov word [0x586],0x0
        call 0x7df:0x1b00
        retf
        call 0x7df:0x1b03
        cmp word [bp-0x25e],0xac44
        db 0x75,0x0A
        cmp word [bp-0x264],byte +0x2
        db 0x75,0x03
        jmp 0x96c6
        push ax
        push bx
        push cx
        push dx
        push si
        push di
        push ds
        push es
        mov ax,0xa2ae
        mov ds,ax
        mov ax,0x5000
        mov es,ax
        xor di,di
        xor si,si
        mov bx,[bp-0x25e]
        mov dx,[es:di+0x580]
        mov ax,[es:di+0x584]
        mov cx,[bp-0x2e0]
        cmp word [bp-0x264],byte +0x2
        db 0x74,0x55
        cmp word [bp-0x264],byte +0x1
        db 0x74,0x27
        add dx,bx
        db 0x72,0x06
        cmp dx,0xac44
        db 0x72,0x14
        sub dx,0xac44
        mov ax,[si]
        cmp ax,0x7f00
        db 0x7E,0x03
        mov ax,0x7f00
        add ax,0x80
        and ax,0xff00
        mov [si],ax
        add si,byte +0x2
        loop 0x963a
        jmp short 0x96a1
        add dx,bx
        db 0x72,0x06
        cmp dx,0xac44
        db 0x72,0x14
        sub dx,0xac44
        mov ax,[si]
        cmp ax,0x7ff0
        db 0x7E,0x03
        mov ax,0x7ff0
        add ax,byte +0x8
        and ax,byte -0x10
        mov [si],ax
        add si,byte +0x2
        loop 0x9661
        jmp short 0x96a1
        add dx,bx
        db 0x72,0x06
        cmp dx,0xac44
        db 0x72,0x06
        sub dx,0xac44
        mov ax,[si]
        mov [si],ax
        add si,byte +0x2
        loop 0x9688
        jmp short 0x96a1
        mov [es:di+0x584],ax
        mov [es:di+0x580],dx
        or di,di
        db 0x75,0x0F
        cmp word [bp-0x1c],byte +0x0
        db 0x74,0x09
        mov di,0x2
        mov si,0x800
        jmp 0x961e
        pop es
        pop ds
        pop di
        pop si
        pop dx
        pop cx
        pop bx
        pop ax
        retf
        jmp 0xf080:0xf339
        retf
        cmp word [bp-0x118],byte +0x6
        db 0x75,0x0D
        cmp word [bp-0x274],byte +0x8
        db 0x75,0x06
        mov word [bp-0x270],0xffff
        retf
        cmp word [bp-0x274],byte +0x8
        db 0x74,0x05
        jmp 0x7400:0xd
        push ax
        push bx
        push cx
        push dx
        push si
        push di
        push ds
        push es
        call 0xf080:0xe6e3
        mov bx,0x4
        xor dx,dx
        mov si,0x8fa
        call 0x98b4
        mov bx,0x8e
        mov si,0x905
        cmp word [bp-0x31a],byte -0x1
        db 0x74,0x14
        cmp word [bp-0x2de],byte +0x0
        db 0x75,0x0D
        mov si,0x913
        cmp word [bp-0x266],byte +0x0
        db 0x74,0x03
        mov si,0x919
        cmp word [bp-0x2c4],byte +0x0
        db 0x74,0x0D
        call 0x9b89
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
        call 0x98b4
        mov bx,0x4
        mov dx,0xb
        mov si,0x937
        call 0x98b4
        mov bx,0x3a
        mov si,0x93d
        cmp word [bp-0x14],byte +0x0
        db 0x74,0x26
        cmp word [bp-0x1a],byte +0x0
        db 0x75,0x20
        mov ax,0xa2ae
        mov es,ax
        mov si,[bp-0x2d4]
        mov cx,0x10
        mov al,[es:si]
        or al,al
        db 0x74,0x10
        call 0xf080:0xe6e7
        inc si
        add bx,byte +0x6
        loop 0x9768
        jmp short 0x977f
        call 0x98b4
        mov bx,0x4
        mov dx,0x16
        mov si,0x953
        call 0x98b4
        mov bx,0x3a
        call 0x93ba
        shl ax,1
        mov si,ax
        mov si,[cs:si+0x97e]
        call 0x98b4
        mov bx,0xbe
        mov si,0x9a1
        call 0x98b4
        mov bx,0x4
        mov dx,0x21
        mov si,0x95a
        call 0x98b4
        mov bx,0x3a
        mov si,0x95f
        cmp word [bp-0x26a],byte +0x0
        db 0x74,0x03
        mov si,0x96c
        call 0x98b4
        mov bx,0xc4
        mov si,0x97a
        call 0x98b4
        mov bx,0x4
        mov dx,0x2c
        mov si,0x946
        call 0x98b4
        mov bx,0x3a
        mov ax,[bp-0x25e]
        cmp word [bp-0x31c],byte +0x1
        db 0x75,0x0B
        cmp word [bp-0x2da],byte +0x0
        db 0x74,0x04
        mov ax,[bp-0x2d8]
        call 0x98c7
        add bx,byte +0x6
        mov si,0x94b
        call 0x98b4
        mov bx,0x97
        mov si,0x94e
        call 0x98b4
        mov bx,0xbb
        mov ax,[bp-0x264]
        shl ax,1
        mov si,ax
        mov ax,[cs:si+0x8f4]
        cmp word [bp-0x31c],byte +0x2
        db 0x75,0x0B
        cmp word [bp-0x2da],byte +0x0
        db 0x74,0x04
        mov ax,[bp-0x2d8]
        call 0x98c7
        mov ax,[bp-0x31c]
        mov bx,0x38
        mov cx,0x66
        mov dx,0x9
        or ax,ax
        db 0x74,0x21
        mov dx,0x14
        cmp ax,byte +0x3
        db 0x74,0x19
        mov dx,0x1f
        cmp ax,byte +0x4
        db 0x74,0x11
        mov dx,0x2a
        mov cx,0x4e
        cmp ax,byte +0x1
        db 0x74,0x06
        mov bx,0xb9
        mov cx,0x20
        mov di,0xb
        call 0xf080:0xe6ef
        xor bx,bx
        mov si,0x9b3
        mov dx,0x37
        mov cx,0x3c
        mov di,0x9
        call 0xf080:0xe6ef
        push bx
        add bx,byte +0x3
        mov dx,0x38
        cmp bx,byte +0x3f
        db 0x75,0x13
        cmp word [bp-0x31a],byte -0x1
        db 0x74,0x07
        cmp word [bp-0x2de],byte +0x0
        db 0x74,0x05
        add si,byte +0x5
        jmp short 0x989c
        call 0x98b4
        pop bx
        add bx,byte +0x3c
        cmp bx,0xf0
        db 0x72,0xC6
        call 0xf080:0xe6f3
        pop es
        pop ds
        pop di
        pop si
        pop dx
        pop cx
        pop bx
        pop ax
        retf
        mov al,[cs:si]
        inc si
        or al,al
        db 0x74,0x0A
        call 0xf080:0xe6e7
        add bx,byte +0x6
        jmp short 0x98b4
        ret
        push cx
        push dx
        push si
        push di
        mov di,dx
        xor cx,cx
        mov si,0xa
        xor dx,dx
        div si
        push dx
        inc cx
        or ax,ax
        db 0x75,0xF6
        pop ax
        mov dx,di
        add al,0x30
        call 0xf080:0xe6e7
        add bx,byte +0x6
        dec cx
        db 0x74,0x03
        pop ax
        jmp short 0x98df
        pop di
        pop si
        pop dx
        pop cx
        ret
        db 0x08,0x00,0x0C,0x00,0x10,0x00
        db 'RESAMPLING',0
        db 'PRESS PROCESS',0
        db 'READY',0
        db 'CHANGES PENDING',0
        db 'NOT PROCESSED',0
        db 'SOUND',0
        db 'NO SOUND',0
        db 'RATE',0
        db 'Hz',0
        db 'BITS',0
        db 'PRESET',0
        db 'MODE',0
        db 'SETTING ONLY',0
        db 'HIGH FIDELITY',0
        db '+/-',0
        db 0x86,0x09,0x8E,0x09,0x93,0x09,0x9A,0x09
        db 'MPC3000',0
        db 'S950',0
        db 'SP1200',0
        db 'CUSTOM',0
        db '1/2/3',0
        db 'WAIT / STOP',0
        db 'PROCESS',0
        db 'KEEP',0
        db 'PLAY/STOP',0
        db 'BACK',0
        push cs
        push word 0x9dd
        push word 0xe6e6
        push word 0xf080
        push word 0x163f
        retf
        retf
        push cs
        push word 0x9ec
        push word 0xe6e6
        push word 0xf080
        push word 0xb656
        retf
        retf
        push cs
        push word 0x9fb
        push word 0xe6e6
        push word 0xf080
        push word 0xb5a4
        retf
        retf
        push ax
        push es
        mov ax,0x7800
        mov es,ax
        cmp byte [es:0x8],0x2
        pop es
        pop ax
        db 0x75,0x1F
        cmp word [bp-0x118],byte +0x6
        db 0x75,0x0E
        cmp word [bp-0x274],byte +0x8
        db 0x75,0x07
        call 0x7df:0x9
        jmp short 0x9a27
        call 0x7df:0x3
        jmp 0xf080:0xb5b3
        cmp word [bp-0x118],byte +0x6
        jmp 0xf080:0x1644
        cmp word [bp-0x274],byte +0x8
        db 0x75,0x03
        jmp 0x95a0
        push ax
        push bx
        push cx
        push dx
        push si
        jmp 0x7000:0xaff
        cmp word [bp-0x274],byte +0x8
        db 0x75,0x02
        jmp short 0x9a77
        push ds
        push es
        mov ax,[bp-0x316]
        jmp 0x7000:0xb88
        cmp word [bp-0x274],byte +0x8
        db 0x75,0x07
        mov word [ss:di+0x1],0x5352
        retf
        mov word [ss:di+0x1],0x4c46
        jmp 0x7000:0x45
        push ds
        push es
        mov ax,[bp-0x316]
        mov dx,[bp-0x314]
        mov [bp-0x2ba],ax
        mov [bp-0x2b8],dx
        xor ax,ax
        mov [bp-0x308],ax
        mov [bp-0x306],ax
        mov [bp-0x2a4],ax
        mov [bp-0x2a2],ax
        mov [bp-0x288],ax
        mov [bp-0x25a],ax
        mov ax,0x5000
        mov ds,ax
        mov es,ax
        mov di,0x580
        mov cx,0x180
        xor ax,ax
        rep stosw
        call 0x7df:0xf
        mov ax,[bp-0x312]
        mov dx,[bp-0x310]
        sub ax,[bp-0x308]
        sbb dx,[bp-0x306]
        mov bx,ax
        or bx,dx
        db 0x75,0x03
        jmp 0x9b5f
        mov bx,0x400
        or dx,dx
        db 0x75,0x06
        cmp ax,bx
        db 0x73,0x02
        mov bx,ax
        mov [bp-0x2e0],bx
        mov word [bp-0x2e2],0x0
        mov ax,[bp-0x308]
        mov dx,[bp-0x306]
        mov cx,[bp-0x2e0]
        xor di,di
        cmp word [bp-0x2e2],byte +0x0
        db 0x74,0x03
        mov di,0x800
        call 0x9b62
        inc word [bp-0x2e2]
        mov ax,[bp-0x2e2]
        cmp ax,[bp-0x1c]
        db 0x76,0xD8
        call 0x7df:0x12
        mov word [bp-0x2e2],0x0
        mov cx,[bp-0x2e0]
        xor di,di
        cmp word [bp-0x2e2],byte +0x0
        db 0x74,0x03
        mov di,0x800
        call 0x9b71
        inc word [bp-0x2e2]
        mov ax,[bp-0x2e2]
        cmp ax,[bp-0x1c]
        db 0x76,0xE0
        mov ax,[bp-0x2e0]
        add [bp-0x308],ax
        adc word [bp-0x306],byte +0x0
        push ds
        mov ax,0x8010
        mov ds,ax
        call 0x7400:0x1724
        pop ds
        cmp word [bp-0x2de],byte +0x0
        db 0x75,0x03
        jmp 0x9ab9
        pop es
        pop ds
        retf
        push ds
        push ax
        mov ax,0x8010
        mov ds,ax
        pop ax
        call 0x7400:0x171c
        pop ds
        ret
        push ds
        mov ax,0x8010
        mov ds,ax
        call 0x7400:0x1720
        pop ds
        ret
