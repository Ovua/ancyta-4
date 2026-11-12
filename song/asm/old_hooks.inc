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
