        bits 16
        cpu 186
ASGP    equ 0x2081
AHIT    equ 0x2082
RETF_   equ 0x09E7
        org 0x2242

asgo:   mov word [cs:ASGP],1
        jmp 0xF080:0xC286

phit:   mov [0xD6AD],al
        mov byte [cs:AHIT],1
        mov bx,0x12BC
        retf

akey:   cmp byte [cs:ASGP],0
        je .j
        pusha
        push es
        cmp byte [0xD6AB],0
        jne .k
        cmp byte [cs:AHIT],0
        je .n
        mov al,[0xD6AD]
        sub al,35
        cmp al,64
        jae .k
        mov ah,24
        mul ah
        les bx,[0xE5F9]
        add bx,ax
        mov al,[0xE40A]
        cmp [es:bx+0x3E],al
        je .p
        mov [es:bx+0x3E],al
        mov byte [es:bx+0x3E+0x0C],0
.p:     cbw
        push ax
        call 0xCFC6:0x0CE9
        pop ax
.k:     mov byte [cs:ASGP],0
        push cs
        push word .n
        push word RETF_
        jmp 0xF080:0x163F
.n:     pop es
        popa
.j:     jmp near 0x03BD

ttl:    mov si,0xEDF4
        cmp byte [cs:ASGP],0
        jne .m
        push cs
        push word .e
        push word RETF_
        jmp 0xF080:0x15B8
.m:     mov si,s_hit
.c:     mov al,[cs:si]
        inc si
        or al,al
        jz .e
        push cs
        push word .r
        push word RETF_
        jmp 0xF080:0x15B2
.r:     add bx,6
        jmp short .c
.e:     retf
s_hit:  db 'HIT A PAD TO ASSIGN',0
