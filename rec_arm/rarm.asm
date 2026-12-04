        bits 16
        cpu 186
        org 0x2088
rarm:   push es
        pusha
        call chk
        jz .ok
        cmp byte [0x974F],0
        jne .no
        cmp byte [0xA7AF],0
        jne .no
        cmp byte [0x9208],0xFF
        je .no
        mov byte [0xF7EF],1
        or byte [0x9209],1
        mov ax,[0x920A]
        or ax,[0x920C]
        jz .h
        les bx,[0x920A]
        mov al,[0x9209]
        and al,0x0D
        mov [es:bx+0x1A],al
.h:     push 0
        mov al,[0x8C8C]
        cbw
        push ax
        push ds
        push 0x9208
        call 0xE521:0x0006
        add sp,8
        mov word [0xF7ED],1
        mov word [0x923A],1
        test byte [0x9209],2
        jz .e5
        push 1
        push 0
        call 0xE56F:0x0075
        add sp,4
        mov [0x9224],dx
        mov [0x9222],ax
        push word [0x923A]
        push ds
        push 0x9208
        call 0xE71E:0x0001
        add sp,6
        mov [0x9228],dx
        mov [0x9226],ax
        jmp short .tm
.e5:    push ds
        push 0x9208
        call 0xE5AF:0x0001
        add sp,4
.tm:    mov word [0x8A1B],0x1000
        cmp byte [0x8C75],0
        jz .t5
        xor cx,cx
        mov si,0x8A1D
        mov al,[0x8C75]
        mov ah,0
        mov di,ax
        jmp short .t3
.t1:    mov ax,[si+2]
        mov dx,[si]
        cmp ax,[0x9228]
        jb .t2
        ja .t4
        cmp dx,[0x9226]
        jna .t2
        jmp short .t4
.t2:    add si,6
        inc cx
.t3:    cmp di,cx
        jg .t1
.t4:    or cx,cx
        jz .t5
        mov ax,cx
        mov dx,6
        imul dx
        mov dx,0x8A17+4
        add ax,dx
        mov bx,ax
        mov ax,[bx]
        mov [0x8A1B],ax
.t5:    push ds
        push 0xD7E0
        push word [0x9234]
        push word [0x9232]
        call 0xEB82:0x0000
        add sp,8
        call chk
        jz .ok
.no:    popa
        pop es
        mov al,5
        or al,al
        retf
.ok:    popa
        pop es
        cmp al,al
        retf

chk:    test byte [0x9209],1
        jz .b
        cmp byte [0x923A],1
        jne .b
        mov ax,[0x9226]
        or ax,[0x9228]
        ret
.b:     mov al,1
        or al,al
        ret
