        bits 16
        cpu 186
        org 0x2BC0
led46:  push ds
        push bx
        push cx
        cmp al,0x10
        jae .x
        mov bx,0x6FF4
        mov ds,bx
        mov cl,al
        mov bx,1
        shl bx,cl
        test ah,ah
        jz .off
        or [0],bx
        jmp short .x
.off:   not bx
        and [0],bx
.x:     pop cx
        pop bx
        pop ds
        push cx
        mov cx,ax
        call 0x18DE
        pop cx
        iret
