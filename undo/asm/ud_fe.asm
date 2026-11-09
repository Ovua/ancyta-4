        bits 16
        cpu 186
%include "ud_common.inc"
        org FE_OFF
pend_rm:
        push cx
        push si
        push di
        push ds
        push es
        pop ds
        mov al,[es:D_NPEND]
        xor ah,ah
        shl ax,2
        mov cx,ax
        sub cx,si
        sub cx,4
        lea di,[si+D_PEND]
        lea si,[di+4]
        cld
        rep movsb
        pop ds
        pop di
        pop si
        pop cx
        dec byte [es:D_NPEND]
        retf
