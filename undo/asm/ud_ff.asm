        bits 16
        cpu 186
%include "ud_common.inc"
        org FF_OFF
u_drop:
        pusha
        push es
        mov ax,UDSEG
        mov es,ax
        mov cl,[es:D_NDEL]
        xor ch,ch
        jcxz .k
        mov bx,[0x9240]
        mov dx,[0x923E]
        mov ax,[0xE75F]
        xchg al,ah
        mov si,D_DEL
.l:     cmp [es:si],bx
        jne .nx
        cmp [es:si+2],dx
        jne .nx
        cmp [es:si+4],ax
        jne .nx
        call U_DELRM
        stc
        jmp short .x
.nx:    add si,6
        loop .l
.k:     clc
.x:     pop es
        popa
        retf
