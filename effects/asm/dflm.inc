%include "dflv.inc"

dfl:    push bp
        mov bp,sp
        mov bx,[bp+4]
        pop bp
        push ax
        push bx
        push cx
        push dx
        push di
        push es
        mov ax,DSEG
        mov es,ax
        mov ax,[0x0610]
        mov [es:d_g],ax
        mov ax,[0x069A]
        mov [es:d_k],ax
        mov ax,[0x0612]
        mov [es:d_c],ax
        mov ax,[0x069C]
        mov [es:d_pg],ax
        mov ax,[0x069E]
        mov [es:d_ps],ax
        mov ax,[0x06A0]
        mov [es:d_pn],ax
        mov ax,[0x058A]
        mov [es:d_mc],ax
        mov ax,[0x068E]
        mov [es:d_n],ax
        mov ax,[bp-0x25E]
        mov [es:d_ty],ax
        mov ax,[bp-0x22A]
        mov [es:d_mx],ax
        mov ax,[bp-0x270]
        mov [es:d_rs],ax
        or ax,ax
        jz .nr
        push ds
        mov ds,bx
        mov bx,ax
        shl bx,1
        mov ax,[bx+0x21F8]
        pop ds
        mov [es:d_rm],ax
.nr:    mov byte [es:d_cl],0
        pop es
        call fsel
        cmp byte [cs:dfok],0
        jne .f
        pop di
        pop dx
        pop cx
        pop bx
        pop ax
        mov ax,[0x068E]
        mov [0x0694],ax
        retf
.f:     push si
        mov di,0x0800
        call fchn
        cmp word [bp-0x1C],0
        je .m
        pop si
        push si
        add si,0x0800
        mov di,0x0840
        call fchn
.m:     pop si
        push ds
        mov ax,DSEG
        mov ds,ax
        mov ax,[d_n]
        shl ax,1
        add si,ax
        cmp byte [d_cl],0
        pop ds
        je .nc
        mov word [bp-0x25A],1
.nc:    mov word [0x0694],0
        pop di
        pop dx
        pop cx
        pop bx
        pop ax
        push bp
        mov bp,sp
        mov word [bp+2],0x136C
        pop bp
        retf
