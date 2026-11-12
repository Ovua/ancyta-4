nowbar: mov ax,[0x9240]
        test byte [0xA7AF],0x15
        jz .t
        mov ax,[0x8A05]
.t:     or ax,ax
        jnz .x
        inc ax
.x:     ret
lastnow: dw 0
active:  db 0
inkey:   db 0

songon: cmp byte [cs:active],0
        je .n
        cmp byte [0xD7CB],0x47
        jne .n
        mov byte [cs:recrej],1
        stc
        ret
.n:     clc
        ret
rec_arm:
        call songon
        jc .no
        test byte [0xA7AD],0xFF
        retf
.no:    or sp,sp
        retf
rec_pb3:
        call songon
        jc .no
        cmp byte [0xA7B3],0
        retf
.no:    cmp sp,sp
        retf
rec_pb1:
        call songon
        jc .no
        cmp byte [0xA7B1],0
        retf
.no:    cmp sp,sp
        retf
recrej: db 0

stop_hook:
        mov byte [0xA761],0
        xor al,al
        cmp byte [0xD7CB],0x47
        jne .x
        cmp byte [cs:active],0
        je .x
        mov al,0x50
.x:     retf

play_gate:
        cmp byte [cs:active],0
        je .orig
        cmp byte [0xD7CB],0x47
        jne .orig
        cmp al,0x59
        je .p
        cmp al,0x5A
        jne .orig
.p:     cmp byte [cs:stale],0
        jne .req
        cmp byte [cs:sempty],0
        jne .req
        cmp byte [0x8C8C],T_SEQ
        jne .req
        cmp al,0x59
        jne .orig
        push ax
        mov ax,[0x9240]
        cmp ax,[0x9238]
        pop ax
        jbe .orig
        mov al,0x5A
.orig:  cmp byte [0x9757],0
        retf
.req:   mov byte [cs:playreq],1
        push ax
        push bx
        push cx
        mov cl,0x7E
        mov bx,0x12BC
        OS 0xDA09,0x0000
        pop cx
        pop bx
        pop ax
        or sp,sp
        retf

now_hook:
        pusha
        push es
        cmp byte [0xD7CB],0x47
        jne .x
        cmp byte [cs:active],0
        je .x
        cmp byte [cs:inkey],0
        je .x
        cmp byte [cs:gmode],0
        je .x
        call songc
        cmp al,[cs:cur]
        jne .x
        call nowbar
        cmp ax,[cs:lastnow]
        je .x
        call nowview
        call drawpage
.x:     pop es
        popa
        retf
