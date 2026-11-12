        bits 16
        cpu 186
        org 0
%macro FCALL 2
        call %1:%2
%endmacro
entry:  jmp near song_page
        jmp near undo_norm
        jmp near undo_take
        jmp near undo_pos
        jmp near undo_find
        jmp near undo_valid
        db 'RKSONG01'

song_page:
        push bp
        mov bp,sp
        sub sp,24
        push si
        push di
        FCALL 0xB060,0x000D
        call cls
        xor ax,ax
        call gotorow
        push cs
        push word t_title
        FCALL 0xEBFF,0x0000
        add sp,4
        xor si,si
.l:     mov ax,si
        inc ax
        call gotorow
        mov ax,si
        call prnum2
        push cs
        push word t_sp
        call prcs
        push ss
        lea ax,[bp-24]
        push ax
        push word -1
        push si
        FCALL 0xE4D6,0x000D
        add sp,8
        mov byte [bp-24+16],0
        push ss
        lea ax,[bp-24]
        push ax
        FCALL 0xB1B1,0x005B
        add sp,4
        inc si
        cmp si,6
        jb .l
        mov ax,7
        call gotorow
        push cs
        push word t_foot
        call prcs
.k:     push byte 4
        FCALL 0xB060,0x035D
        add sp,2
        test ax,ax
        jz .k
        cmp ax,0x47
        je .k
        cmp ax,0x50
        je .k
        cmp ax,0x75
        je .k
        cmp ax,0x78
        jb .x
        cmp ax,0x7A
        jbe .k
.x:     pop di
        pop si
        mov sp,bp
        pop bp
        retf

gotorow:
        push byte 0
        push ax
        FCALL 0xB1B1,0x0026
        add sp,4
        ret
prcs:
        push bp
        mov bp,sp
        push word [bp+6]
        push word [bp+4]
        FCALL 0xB1B1,0x005B
        add sp,4
        pop bp
        ret 4
cls:    push si
        xor si,si
.c:     mov ax,si
        call gotorow
        push byte 40
        push byte ' '
        FCALL 0xB1B1,0x0097
        add sp,4
        inc si
        cmp si,8
        jb .c
        pop si
        ret
prnum2:
        push bp
        mov bp,sp
        sub sp,4
        mov bl,10
        div bl
        add ax,0x3030
        mov [bp-4],ax
        mov byte [bp-2],0
        push ss
        lea ax,[bp-4]
        push ax
        FCALL 0xB1B1,0x005B
        add sp,4
        mov sp,bp
        pop bp
        ret

t_title: db 'SONG - TAPPA 1',0
t_sp:    db '  ',0
t_foot:  db 'PROVA: MAIN o altri modi per uscire',0

%include "undo_fix.inc"
