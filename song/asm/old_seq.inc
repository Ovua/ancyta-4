loadseq:
        push bx
        push cx
        push dx
        xor ah,ah
        push ax
        push ds
        push word 0x9208
        OS 0xDF4F,0x0009
        add sp,4
        pop ax
        push ax
        push byte 0
        push ax
        push ds
        push word 0x9208
        OS 0xE521,0x0006
        add sp,8
        pop ax
        xor ax,ax
        cmp byte [0x9208],0
        jl .x
        mov ax,[0x9238]
.x:     pop dx
        pop cx
        pop bx
        ret

selseq: xor ah,ah
        mov [0x8C8C],al
        push byte 1
        push ax
        push ds
        push word 0x9208
        OS 0xE521,0x0006
        add sp,8
        OS 0xDE32,0x000F
        ret

seqname:
        xor ah,ah
        mov cx,ax
        push cs
        push word buf
        mov al,dl
        cbw
        push ax
        push cx
        OS 0xE4D6,0x000D
        add sp,8
        mov byte [cs:buf+16],0
        ret

cmpbuf: push cx
        push di
        push es
        push cs
        pop es
        mov di,buf
        mov cx,16
        cld
        cs repe cmpsb
        pop es
        pop di
        pop cx
        ret

ownseq: push si
        mov dl,0FFh
        call seqname
        pop si
        push si
        call cmpbuf
        je .ok
        mov si,s_unused
        call cmpbuf
        je .ok
        pop si
        stc
        ret
.ok:    pop si
        clc
        ret
s_unused: db '(unused)        '

len1:   push bx
        push cx
        push si
        xor ah,ah
        mov si,ax
        shl si,1
        call loadseq
        mov [cs:seqlen+si],ax
        mov word [cs:seqts+si],0
        or ax,ax
        jz .x
        mov cx,ax
        call tsscan
        mov ax,[cs:TMPTS+2]
        mov bx,2
.c:     cmp [cs:TMPTS+bx],ax
        jne .x
        add bx,2
        loop .c
        mov [cs:seqts+si],ax
.x:     pop si
        pop cx
        pop bx
        ret

gettsof:
        push bx
        push di
        push es
        mov bx,si
        shl bx,1
        mov cx,[cs:seqlen+bx]
        mov ax,[cs:seqts+bx]
        or ax,ax
        jz .ld
        push cx
        push cs
        pop es
        mov di,TMPTS+2
        cld
        rep stosw
        pop cx
        jmp short .x
.ld:    mov ax,si
        call loadseq
        call tsscan
.x:     pop es
        pop di
        pop bx
        ret
