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

d_g     equ 0x0400
d_k     equ 0x0402
d_c     equ 0x0404
d_pg    equ 0x0406
d_ps    equ 0x0408
d_pn    equ 0x040A
d_mc    equ 0x040C
d_ty    equ 0x040E
d_rs    equ 0x0410
d_rm    equ 0x0412
d_mx    equ 0x0414
d_n     equ 0x0416
d_cl    equ 0x042E
d_bp    equ 0x0418
d_t     equ 0x041A
d_v0    equ 0x041E
d_v1    equ 0x0422
d_s1    equ 0x0426
d_s2    equ 0x042A
DSEG    equ 0x0DDF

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
        mov word [0x0694],0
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
        push si
        mov di,0x0800
        call [cs:chf]
        cmp word [bp-0x1C],0
        je .m
        pop si
        push si
        add si,0x0800
        mov di,0x0840
        call [cs:chf]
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
.nc:    pop di
        pop dx
        pop cx
        pop bx
        pop ax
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
