        bits 16
        cpu 186
%include "ud_common.inc"
        org FD_OFF
u_note:
        pusha
        push es
        les bx,[bp+6]
        mov al,[es:bx]
        and al,0xF0
        cmp al,0x90
        jne .x
        cmp byte [es:bx+3],0
        je .x
        mov dx,[es:bx+1]
        mov ax,UDSEG
        mov es,ax
        pushf
        cli
        mov al,[es:D_NPEND]
        cmp al,PEND_MAX
        jae .f
        xor ah,ah
        shl ax,2
        mov di,ax
        mov [es:di+D_PEND],dh
        mov [es:di+D_PEND+1],dl
        mov byte [es:di+D_PEND+2],0
        inc byte [es:D_NPEND]
.f:     popf
.x:     pop es
        popa
        retf
