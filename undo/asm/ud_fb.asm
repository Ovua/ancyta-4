        bits 16
        cpu 186
%include "ud_common.inc"
        org FB_OFF
u_tick:
        pusha
        push es
        mov ax,UDSEG
        mov es,ax
        xor di,di
        mov ax,[0x9240]
        mov dx,[0x923E]
        cmp ax,[es:di+D_LBAR]
        jb .wr
        ja .nw
        cmp dx,[es:di+D_LBT]
        jae .nw
.wr:    mov byte [es:di+D_NEWP],1
.nw:    mov [es:di+D_LBAR],ax
        mov [es:di+D_LBT],dx
        cmp byte [es:di+D_GPREV],0
        je .ng
        mov [es:di+D_GBAR],ax
        mov [es:di+D_GBT],dx
.ng:    mov al,[0x89F4]
        mov [es:di+D_GPREV],al
        mov al,[0xA7AE]
        cmp al,8
        je .rec
        cmp al,0x0A
        je .rec
        mov byte [es:di+D_NEWP],1
        mov byte [es:di+D_NPEND],0
        jmp short .x
.rec:   xor si,si
.p:     mov al,[es:di+D_NPEND]
        xor ah,ah
        shl ax,2
        cmp si,ax
        jae .x
        mov bl,[es:si+D_PEND]
        xor bh,bh
        mov al,[0xA6D4+bx]
        cmp byte [es:si+D_PEND+2],0
        jne .ar
        test al,al
        jle .rm
        mov byte [es:si+D_PEND+2],1
        jmp short .nx
.ar:    test al,al
        jg .nx
        cmp al,0xFE
        jb .rm
        call U_LOGADD
.rm:    call U_PENDRM
        jmp short .p
.nx:    add si,4
        jmp short .p
.x:     pop es
        popa
        retf
