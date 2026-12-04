        bits 16
        cpu 186
        org 0x3FAE
W_KIP   equ 0x37EA
W_HSEL  equ 0x37EE
W_SVF   equ 0x37EF
W_SVG   equ 0x37F1
NTGT    equ 0x3006
NCALL_  equ 0x3008
T_DRAW  equ 0x0426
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

hk2:    mov word [cs:W_KIP],T_DRAW
        mov al,[cs:W_HSEL]
        cbw
        cmp al,1
        ja .x
        inc ax
        push word [bp-0x18]
        mov [bp-0x18],ax
        mov word [cs:NTGT],0x0759

        call NCALL_
        pop word [bp-0x18]
.x:     ret
