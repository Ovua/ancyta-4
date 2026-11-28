        bits 16
        cpu 186
%include 'dsk.inc'
        org 0x1F3A

dpvdl:  cmp byte [cs:dpv],0
        je .x
        mov byte [cs:dpv],0
        pusha
        push es
        call 0xCFC6:0x0D93
        xor ax,ax
        push ax
        push ax
        push word [cs:dpvs]
        call 0xD0C0:0x0B19
        add sp,6
        pop es
        popa
.x:     ret

ldsk:   call 0xB77C:0x20C5
        push ds
        push word 0x244F
        cmp byte [0x7CBC],0
        jne .p
        add sp,4
        push VSEG
        push word s_ldk
.p:     call 0xB1B1:0x005B
        add sp,4
        retf

ldkey:  mov ax,si
        cmp ax,0x78
        jne .k
        add sp,2
        push 0x074B
        retf
.k:     cmp ax,0x75
        jne .x
        cmp byte [0x7CBC],0
        jne .x
        cmp word [bp-2],0
        je .x
        cmp di,1
        jne .x
        pusha
        push es
        call DPREV
        pop es
        popa
        xor si,si
        add sp,2
        push 0x07C8
.x:     retf

ldpage: push bp
        mov bp,sp
        push word [bp+8]
        push word [bp+6]
        call 0xB509:0x0429
        add sp,4
        cmp byte [cs:dpv],0
        je .x
        cmp ax,-2
        jne .d
        push ds
        push si
        push di
        lds si,[bp+6]
        push VSEG
        pop es
        mov di,dpvf
        mov cx,20
        cld
        repe cmpsb
        pop di
        pop si
        pop ds
        jne .d
        mov byte [cs:dpv],0
        xor ax,ax
        jmp short .x
.d:     call DPVDEL
.x:     pop bp
        retf
