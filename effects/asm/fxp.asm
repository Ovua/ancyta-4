        bits 16
        cpu 186
        org 0
        jmp near dfl
        db 0
pv_c:   db 0
pv_k:   db 0
pv_s:   dw -1
pv_b:   dw 0
        jmp near vwrap
        db 0
        jmp near procw
        db 0

%include "dflm.inc"

%macro FCDC 1
        mov cx,dx
        mul bx
        shl ax,1
        adc dx,0
        mov si,dx
        mov ax,cx
        imul bx
%1:     db 0x89,0xC9
        add ax,si
        adc dx,0
%endmacro

dfok:   db 0

fsel:   mov byte [cs:dfok],0
        cmp word [cs:d_k],0
        jne .x
        mov word [cs:f_jo],0x748D
        mov byte [cs:f_jo+2],0
        cmp word [cs:d_ty],0
        jne .o
        cmp word [cs:d_mx],100
        je .o2
.o:     mov byte [cs:f_jo],0xE9
        mov word [cs:f_jo+1],fout-(f_jo+3)
.o2:
        mov ax,[cs:d_g]
        mov [cs:p_g1+1],ax
        mov [cs:p_g2+1],ax
        mov bx,f_g1
        call fslot
        mov bx,f_g2
        call fslot
        mov ax,[cs:d_c]
        mov [cs:p_c+1],ax
        mov bx,f_c
        call fslot
        mov byte [cs:dfok],1
.x:     ret
fslot:  mov word [cs:bx],0xC989
        test ah,0x80
        jz .p
        mov word [cs:bx],0xCA01
.p:     ret

fchn:   push ds
        push di
        mov ax,[di]
        mov [cs:d_s1],ax
        mov ax,[di+2]
        mov [cs:d_s1+2],ax
        mov ax,[di+4]
        mov [cs:d_s2],ax
        mov ax,[di+6]
        mov [cs:d_s2+2],ax
        push cs
        pop ds
        mov [d_bp],bp
        mov di,si
        mov bp,[d_n]
fch_s:     mov ax,[es:di]
        cwd
        mov dl,ah
        mov ah,al
        xor al,al
        sub ax,[d_s2]
        sbb dx,[d_s2+2]
p_g1:   mov bx,0
        FCDC f_g1
        add ax,[d_s1]
        adc dx,[d_s1+2]
p_c:    mov bx,0
        FCDC f_c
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
p_g2:   mov bx,0
        FCDC f_g2
        mov bx,ax
        mov cx,dx
        add ax,[d_s2]
        adc dx,[d_s2+2]
        shl bx,1
        rcl cx,1
        add [d_s2],bx
        adc [d_s2+2],cx
f_jo:   jmp near fout
fround: add ax,0x80
        adc dx,0
        mov al,ah
        mov ah,dl
        sar dx,8
        mov cx,ax
        sar cx,15
        cmp cx,dx
        jne fch_cl
fch_st:    stosw
        dec bp
        jnz fch_s
        mov bp,[d_bp]
        pop di
        pop ds
        mov ax,[cs:d_s1]
        mov [di],ax
        mov ax,[cs:d_s1+2]
        mov [di+2],ax
        mov ax,[cs:d_s2]
        mov [di+4],ax
        mov ax,[cs:d_s2+2]
        mov [di+6],ax
        ret

fout:   push ax
        push dx
        mov ax,[d_v1]
        mov dx,[d_v1+2]
        cmp word [d_rs],0
        je .r0
        mov bx,[d_rm]
        call cdc2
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
        call cdc2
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
.pp:    call v0add
        jmp short .mix
.t1:    neg ax
        adc dx,0
        neg dx
        pop cx
        pop bx
        sub ax,bx
        sbb dx,cx
        call v0add
.mix:   cmp word [d_mx],100
        jne .m
        jmp fround
.m:     call v0sub
        mov bx,[d_mc]
        call cdc2
        call v0add
        jmp fround

v0add:  call v0
        add ax,bx
        adc dx,cx
        ret
v0sub:  call v0
        sub ax,bx
        sbb dx,cx
        ret
v0:     mov bx,[es:di]
        mov cx,bx
        sar cx,15
        mov cl,bh
        mov bh,bl
        xor bl,bl
        ret

cdc2:   mov cx,dx
        mul bx
        shl ax,1
        adc dx,0
        mov si,dx
        mov ax,cx
        mul bx
        sar cx,15
        and cx,bx
        sub dx,cx
        add ax,si
        adc dx,0
        ret
fch_cl:    mov byte [d_cl],1
        mov ax,0x7FFF
        or dx,dx
        js .ng
        jmp fch_st
.ng:
        inc ax
        jmp fch_st

PVNLO   equ 0xB110
PVNHI   equ 0x0002

vwrap:  call 0x7000:0x0036
        mov byte [cs:pv_k],0
        cmp byte [cs:pv_c],0
        je .x
        or ax,ax
        jnz .x
        cmp word [bp-0x310],PVNHI
        jb .x
        ja .c
        cmp word [bp-0x312],PVNLO
        jbe .x
.c:     mov word [bp-0x312],PVNLO
        mov word [bp-0x310],PVNHI
        mov byte [cs:pv_k],1
.x:     retf

procw:  cmp byte [cs:pv_c],0
        jne .g
        push ax
        mov ax,[bp-0x31a]
        cmp ax,-1
        je .p
        cmp ax,[cs:pv_s]
        jne .p
        cmp bp,[cs:pv_b]
        jne .p
        pusha
        push es
        xor ax,ax
        push ax
        push ax
        push word [bp-0x31a]
        call 0xD0C0:0x0B19
        add sp,6
        pop es
        popa
        mov word [bp-0x31a],-1
        mov word [cs:pv_s],-1
.p:     pop ax
.g:     push word [bp-0x1C]
        push bx
        push cx
        jmp 0xB99A:0x0065
