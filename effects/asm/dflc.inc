%macro CDC 0
        mov cx,dx
        mul bx
        add ax,0x8000
        adc dx,0
        mov bp,dx
        mov ax,cx
        mul bx
        sar cx,15
        and cx,bx
        sub dx,cx
        add ax,bp
        adc dx,0
%endmacro

%macro GMUL 0
        mov [d_t],ax
        mov [d_t+2],dx
        mov bx,[d_g]
        CDC
        cmp word [d_k],0
        je %%x
        add ax,[d_t]
        adc dx,[d_t+2]
        cmp word [d_k],1
        je %%x
        add ax,[d_t]
        adc dx,[d_t+2]
%%x:
%endmacro

%include "dflv.inc"

dchf:   call dch
        retf

cdcs:   CDC
        ret

dch:    push ds
        push di
        push es
        mov ax,DSEG
        mov es,ax
        mov ax,[di]
        mov [es:d_s1],ax
        mov ax,[di+2]
        mov [es:d_s1+2],ax
        mov ax,[di+4]
        mov [es:d_s2],ax
        mov ax,[di+6]
        mov [es:d_s2+2],ax
        pop es
        mov ax,DSEG
        mov ds,ax
        mov [d_bp],bp
        mov di,[d_n]
.s:     mov ax,[es:si]
        cwd
        mov dl,ah
        mov ah,al
        xor al,al
        mov [d_v0],ax
        mov [d_v0+2],dx
        sub ax,[d_s2]
        sbb dx,[d_s2+2]
        GMUL
        add ax,[d_s1]
        adc dx,[d_s1+2]
        mov bx,[d_c]
        CDC
        mov [d_v1],ax
        mov [d_v1+2],dx
        mov bx,ax
        mov cx,dx
        shl bx,1
        rcl cx,1
        sub bx,[d_s1]
        sbb cx,[d_s1+2]
        mov [d_s1],bx
        mov [d_s1+2],cx
        GMUL
        mov bx,ax
        mov cx,dx
        add ax,[d_s2]
        adc dx,[d_s2+2]
        shl bx,1
        rcl cx,1
        add [d_s2],bx
        adc [d_s2+2],cx
        cmp word [d_ty],0
        je .mix
        push ax
        push dx
        mov ax,[d_v1]
        mov dx,[d_v1+2]
        cmp word [d_rs],0
        je .r0
        mov bx,[d_rm]
        call cdcs
.r0:    shl ax,1
        rcl dx,1
        cmp word [d_ty],2
        jne .t3
        add sp,4
        jmp short .mix
.t3:    cmp word [d_ty],3
        jne .t1
        add sp,4
        mov bx,[d_pg]
        call cdcs
        mov cx,[d_ps]
        jcxz .ps
.sh:    shl ax,1
        rcl dx,1
        loop .sh
.ps:    cmp word [d_pn],0
        je .pp
        neg ax
        adc dx,0
        neg dx
.pp:    add ax,[d_v0]
        adc dx,[d_v0+2]
        jmp short .mix
.t1:    mov bx,[d_v0]
        mov cx,[d_v0+2]
        sub bx,ax
        sbb cx,dx
        pop dx
        pop ax
        sub bx,ax
        sbb cx,dx
        mov ax,bx
        mov dx,cx
.mix:   cmp word [d_mx],100
        je .rd
        sub ax,[d_v0]
        sbb dx,[d_v0+2]
        mov bx,[d_mc]
        call cdcs
        add ax,[d_v0]
        adc dx,[d_v0+2]
.rd:    add ax,0x80
        adc dx,0
        mov al,ah
        mov ah,dl
        sar dx,8
        or dx,dx
        js .ng
        jnz .hi
        cmp ax,0x7FFF
        jna .st
.hi:    mov ax,0x7FFF
        mov byte [d_cl],1
        jmp short .st
.ng:    cmp dx,-1
        jne .lo
        cmp ax,0x8000
        jnb .st
.lo:    mov ax,0x8000
        mov byte [d_cl],1
.st:    mov [es:si],ax
        add si,2
        dec di
        jz .e
        jmp .s
.e:     mov bp,[d_bp]
        mov ax,ds
        pop di
        pop ds
        push es
        mov es,ax
        mov ax,[es:d_s1]
        mov [di],ax
        mov ax,[es:d_s1+2]
        mov [di+2],ax
        mov ax,[es:d_s2]
        mov [di+4],ax
        mov ax,[es:d_s2+2]
        mov [di+6],ax
        pop es
        ret
