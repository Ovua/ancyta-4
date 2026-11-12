idle:   cmp byte [0xA7AE],0
        jne .x
        cmp byte [0xA7AF],0
.x:     ret

iptr:   xor bh,bh
        push ax
        mov ax,bx
        shl bx,2
        add bx,ax
        add bx,ITEMS
        pop ax
        ret

songc:  mov al,[cs:song]
        add al,80h
        ret

seqcl:  push bx
        xor ah,ah
        mov bx,ax
        shl bx,1
        mov ax,[cs:CLEN+bx]
        pop bx
        ret

itlen:  push dx
        mov al,[cs:bx+1]
        call seqcl
        xor dx,dx
        mov dl,[cs:bx+4]
        mul dx
        or dx,dx
        jz .x
        mov ax,0FFFFh
.x:     pop dx
        ret

itend:  call itlen
        or ax,ax
        jz .x
        add ax,[cs:bx+2]
        jnc .d
        mov ax,0FFFFh
        ret
.d:     dec ax
.x:     ret

calcl:  push si
        push di
        push cx
        push dx
        push es
        push cs
        pop es
        cld
        mov si,seqlen
        mov di,CLEN
        mov cx,98
        cs rep movsw
        mov di,HASC
        mov cx,98
        xor al,al
        rep stosb
        xor si,si
.h:     mov bx,si
        call iptr
        mov al,[cs:bx]
        or al,al
        jz .hn
        test al,80h
        jnz .hn
        xor ah,ah
        mov di,ax
        mov byte [cs:HASC+di],1
.hn:    inc si
        cmp si,MAXI
        jb .h
        mov byte [cs:deepf],0
        mov cx,MAXDEP+2
.p:     xor dx,dx
        xor si,si
.i:     mov bx,si
        call iptr
        mov al,[cs:bx]
        or al,al
        jz .in
        test al,80h
        jnz .in
        call itend
        or ax,ax
        jz .in
        cmp ax,9999
        jbe .i1
        mov ax,9999
.i1:    xor di,di
        mov dl,[cs:bx]
        mov di,dx
        and di,0FFh
        shl di,1
        cmp ax,[cs:CLEN+di]
        jbe .i2
        mov [cs:CLEN+di],ax
        mov dh,1
.i2:    xor dl,dl
.in:    inc si
        cmp si,MAXI
        jb .i
        or dh,dh
        jz .done
        loop .p
        mov byte [cs:deepf],1
.done:  call songc
        call contlen
        mov byte [cs:sempty],0
        or ax,ax
        jnz .x
        mov byte [cs:sempty],1
.x:     pop es
        pop dx
        pop cx
        pop di
        pop si
        ret

contlen:
        test al,80h
        jnz .s
        jmp seqcl
.s:     push bx
        push si
        push dx
        mov dl,al
        xor dh,dh
        push di
        xor di,di
        xor si,si
.l:     mov bx,si
        call iptr
        cmp [cs:bx],dl
        jne .n
        call itend
        cmp ax,di
        jbe .n
        mov di,ax
.n:     inc si
        cmp si,MAXI
        jb .l
        mov ax,di
        pop di
        pop dx
        pop si
        pop bx
        ret

contains:
        push bx
        push cx
        push si
        mov cl,MAXDEP+2
        call .r
        pop si
        pop cx
        pop bx
        ret
.r:     cmp al,ah
        je .yes
        or cl,cl
        jz .yes
        dec cl
        xor si,si
.l:     mov bx,si
        call iptr
        cmp [cs:bx],al
        jne .n
        push ax
        push si
        mov al,[cs:bx+1]
        call .r
        pop si
        pop ax
        jc .yes1
.n:     inc si
        cmp si,MAXI
        jb .l
        inc cl
        clc
        ret
.yes1:  inc cl
.yes:   stc
        ret

expand: push bp
        mov bp,sp
        sub sp,10
        push bx
        push cx
        push si
        push di
        mov [bp-2],al
        mov [bp-1],ah
        mov [bp-4],dx
        xor si,si
.l:     mov bx,si
        call iptr
        mov al,[cs:bx]
        or al,al
        jz .n
        cmp al,[bp-2]
        jne .n
        mov ax,[cs:bx+2]
        add ax,[bp-4]
        dec ax
        mov [bp-6],ax
        xor ax,ax
        mov al,[cs:bx+1]
        mov di,ax
        cmp byte [cs:HASC+di],0
        jne .cont

        shl di,1
        cmp word [cs:seqlen+di],0
        je .n
        mov cl,[cs:bx+4]
        mov dx,[bp-6]
        call addflat
        jc .err
        jmp short .n
.cont:  cmp byte [bp-1],0
        jne .c0
        mov byte [cs:experr],2
        jmp .err
.c0:    mov ax,di
        call seqcl
        or ax,ax
        jz .n
        mov [bp-8],ax
        xor cx,cx
        mov cl,[cs:bx+4]
        mov dx,[bp-6]
.r:     push cx
        push dx
        push bx
        mov ax,di
        mov ah,[bp-1]
        dec ah
        call expand
        pop bx
        pop dx
        pop cx
        jc .err
        push di
        shl di,1
        cmp word [cs:seqlen+di],0
        pop di
        je .r1
        push cx
        mov ax,di
        mov cl,1
        call addflat
        pop cx
        jc .err
.r1:    add dx,[bp-8]
        loop .r
.n:     inc si
        cmp si,MAXI
        jb .l
        clc
        jmp short .x
.err:   stc
.x:     pop di
        pop si
        pop cx
        pop bx
        mov sp,bp
        pop bp
        ret

addflat:
        push bx
        mov bx,[cs:nflat]
        cmp bx,MAXF
        jb .ok
        mov byte [cs:experr],1
        pop bx
        stc
        ret
.ok:    shl bx,2
        add bx,flat
        mov [cs:bx],al
        mov [cs:bx+1],cl
        mov [cs:bx+2],dx
        inc word [cs:nflat]
        pop bx
        clc
        ret

lens:   push si
        push di
        mov di,1
.l:     mov bx,di
        shl bx,1
        mov word [cs:seqlen+bx],0
        xor si,si
.f:     mov bx,si
        call iptr
        mov al,[cs:bx]
        or al,al
        jz .nf
        xor ah,ah
        cmp ax,di
        je .use
        mov al,[cs:bx+1]
        cmp ax,di
        je .use
.nf:    inc si
        cmp si,MAXI
        jb .f
        jmp short .n
.use:   mov ax,di
        call len1
.n:     inc di
        cmp di,MAXS
        jbe .l
        pop di
        pop si
        ret

songlen:
        call calcl
        call songc
        call contlen
        cmp byte [cs:deepf],0
        jne .l
        cmp ax,MAXBAR
        ja .l
        clc
        ret
.l:     stc
        ret

buildrows:
        push si
        push di
        xor di,di
        mov cx,1
.s:     xor si,si
.f:     mov bx,si
        call iptr
        mov al,[cs:bx]
        cmp al,[cs:cur]
        jne .n
        or al,al
        jz .n
        cmp [cs:bx+1],cl
        jne .n
        mov [cs:ROWS+di],cl
        inc di
        jmp short .ns
.n:     inc si
        cmp si,MAXI
        jb .f
.ns:    inc cx
        cmp cx,MAXS
        jbe .s
        mov ax,di
        mov [cs:nrows],al
        pop di
        pop si
        ret

rowof:  push cx
        push si
        xor si,si
        xor ch,ch
        mov cl,[cs:nrows]
        jcxz .no
.l:     cmp [cs:ROWS+si],al
        je .y
        inc si
        loop .l
.no:    mov al,0FFh
        jmp short .x
.y:     mov ax,si
.x:     pop si
        pop cx
        ret

selok:  push ax
        cmp byte [cs:sel],0FFh
        je .no
        mov bl,[cs:sel]
        call iptr
        mov al,[cs:bx]
        or al,al
        jz .no
        cmp al,[cs:cur]
        jne .no
        test sp,sp
        pop ax
        ret
.no:    cmp al,al
        pop ax
        ret
