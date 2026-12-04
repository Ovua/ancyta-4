bits 16
cpu 386
org 0x96F4
        cmp ax,byte +0x79
        db 0x74,0x0D
        cmp ax,byte +0x78
        db 0x75,0x01
        retf
        pop bx
        pop dx
        push dx
        push word 0x5a6
        retf
        nop
        nop
        nop
        pop ax
        pop dx
        push dx
        push word 0x4bb
        retf
        pusha
        push ds
        push es
        cld
        call 0x9808
        cmp byte [0xa7ae],0x0
        db 0x74,0x03
        jmp 0x97b5
        cmp byte [0xa7af],0x0
        db 0x74,0x03
        jmp 0x97b5
        mov ax,0x6ff8
        mov es,ax
        cmp byte [es:0x0],0x0
        db 0x75,0x7D
        call 0x9808
        mov si,0x18d0
        mov ax,0x100
        call 0x9828
        mov ax,[0xfacc]
        shl ax,1
        call 0x983a
        mov si,0x18f8
        call 0x982b
        mov si,0x18e6
        mov ax,0x200
        call 0x9828
        call 0xd0c0:0x236
        mov cx,0x9
        shr dx,1
        rcr ax,1
        loop 0x9763
        call 0x983a
        mov si,0x18fd
        call 0x982b
        mov si,0x1902
        mov ax,0x300
        call 0x9828
        mov si,0x1922
        mov ax,0x400
        call 0x9828
        mov si,0x1940
        mov ax,0x500
        call 0x9828
        mov si,0x1951
        mov ax,0x700
        call 0x9828
        call 0x9881
        cmp al,0x31
        db 0x74,0x26
        cmp al,0x32
        db 0x74,0x28
        cmp al,0x33
        db 0x74,0x2A
        cmp al,0x34
        db 0x74,0x2C
        cmp al,0x35
        db 0x74,0x2E
        cmp al,0x75
        db 0x75,0xE5
        pop es
        pop ds
        popa
        ret
        mov si,0x1976
        mov ax,0x200
        call 0x9828
        call 0x989e
        jmp short 0x97b1
        call 0xa300
        jmp 0x9738
        call 0xb0e8
        jmp 0x9738
        call 0xaf80
        jmp 0x9738
        call 0xafed
        jmp 0x9738
        call 0x9808
        mov si,0x199d
        mov ax,0x100
        call 0x9828
        mov si,0x19aa
        mov ax,0x200
        call 0x9828
        mov si,0x19d0
        mov ax,0x300
        call 0x9828
        mov si,0x19e9
        mov ax,0x500
        call 0x9828
        call 0x989e
        jmp 0x9738
        push cs
        push word 0x18bc
        call 0xb509:0x2289
        add sp,byte +0x4
        ret
        pusha
        xor bx,bx
        mov bl,al
        push bx
        mov bl,ah
        push bx
        call 0xb1b1:0x26
        add sp,byte +0x4
        popa
        ret
        call 0x9815
        pusha
        push es
        push cs
        push si
        call 0xb1b1:0x5b
        add sp,byte +0x4
        pop es
        popa
        ret
        pusha
        mov di,0x1d09
        mov byte [cs:di],0x0
        mov bx,0xa
        xor dx,dx
        div bx
        add dl,0x30
        dec di
        mov [cs:di],dl
        or ax,ax
        db 0x75,0xF1
        mov si,di
        call 0x982b
        popa
        ret
        pusha
        mov di,0x1d04
        mov cx,0x4
        rol ax,byte 0x4
        mov bl,al
        and bx,byte +0xf
        mov dl,[cs:bx+0x1cf4]
        mov [cs:di],dl
        inc di
        loop 0x9862
        mov byte [cs:di],0x0
        mov si,0x1d04
        call 0x982b
        popa
        ret
        push ds
        push word 0xd69a
        call 0xd6e0:0x1b
        add sp,byte +0x4
        or ax,ax
        db 0x75,0x0C
        push byte +0x1
        call 0xb060:0x0
        add sp,byte +0x2
        jmp short 0x9881
        ret
        mov si,0x1951
        mov ax,0x700
        call 0x9828
        call 0x9881
        cmp al,0x75
        db 0x75,0xF9
        ret
        db '<Diagnostic>',0
        db 'HARDWARE DIAGNOSTIC',0
        db 'SAMPLE RAM DETECTED: ',0
        db 'SAMPLE RAM FREE: ',0
        db ' MiB',0
        db ' KiB',0
        db '1 CPU RAM TEST     2 SAMPLE RAM',0
        db '3 KEYS / PADS      4 LED TEST',0
        db '5 CPU CLOCK INFO',0
        db '                              <Back>',0
        db 'STOP PLAY/REC AND DISARM REC ARM FIRST',0
        db 'CPU: NEC V53',0
        db 'NOMINAL CLOCK: 16 MHz (SPECIFICATION)',0
        db 'ACTUAL MHz: NOT MEASURED',0
        db 'Needs an independent clock reference.',0
        db 'RUNNING - PLEASE WAIT',0
        db 'PASS - TESTED RANGE ONLY',0
        db 'FAIL - MISMATCH DETECTED',0
        db 'CPU RAM: FREE AREA ONLY',0
        db 'TEST SIZE: ',0
        db 'Sample RAM / occupied RAM NOT TESTED.',0
        db 'NOT RUN: MEMORY BUSY / BOUNDS INVALID',0
        db 'FAIL ADDRESS SEG:OFF ',0
        db 'MARCH C- + 39 FULL-RANGE PATTERNS',0
        db 'KEY/PAD INPUT - RAW EVENTS',0
        db 'LAST CODE (HEX): ',0
        db 'PAD SEEN MASK (HEX): ',0
        db 'Events received; no automatic PASS.',0
        db 'Pad pressure/velocity not measured.',0
        db 'LED TEST - VISUAL CONFIRMATION',0
        db 'LED OUTPUT ID: ',0
        db 'Only this LED should be illuminated.',0
        db '<Yes>     <Fault>    <Skip>     <Back>',0
        db 'CONFIRMED MASK: ',0
        db 'FAULT MASK:     ',0
        db 'Result confirmed by user, not sensed.',0
        db 0x6D,0x1C,0x77,0x1C,0x81,0x1C,0x8B,0x1C,0x98,0x1C,0xA1,0x1C,0xAC,0x1C,0xB0,0x1C
        db 0xB8,0x1C,0xBD,0x1C,0xC4,0x1C,0xCB,0x1C,0xD2,0x1C,0xD9,0x1C,0xE4,0x1C,0xEE,0x1C
        db 'EDIT LOOP',0
        db 'SIMUL SEQ',0
        db 'TRANSPOSE',0
        db 'WAIT FOR KEY',0
        db 'COUNT IN',0
        db 'AUTO PUNCH',0
        db 'REC',0
        db 'OVERDUB',0
        db 'PLAY',0
        db 'BANK A',0
        db 'BANK B',0
        db 'BANK C',0
        db 'BANK D',0
        db 'FULL LEVEL',0
        db '16 LEVELS',0
        db 'AFTER',0
        db '0123456789ABCDEF'
