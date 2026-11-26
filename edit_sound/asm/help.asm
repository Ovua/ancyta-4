        bits 16
        cpu 186
        org 0x3FAE
W_HSEL  equ 0x37EE
W_SVF   equ 0x37EF
W_SVG   equ 0x37F1
hk:     mov ax,[bp-0x18]
        cmp ax,1
        je .k
        cmp ax,2
        je .k
        mov [cs:W_SVF],ax
        mov ax,[bp-0x70]
        mov [cs:W_SVG],ax
        mov word [bp-0x18],0
.k:     mov byte [cs:W_HSEL],3
        ret
