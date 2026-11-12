NTRK    equ 99
savok:  db 0
blen_:  dw 0

mkblob: push si
        push di
        push es
        push cs
        pop es
        cld
        mov word [cs:blob],'RS'
        mov byte [cs:blob+2],2
        mov si,SNAMES
        mov di,blob+4
        mov cx,MAXSONG*NAMEL+MAXSONG
        cs rep movsb
        xor si,si
        xor dx,dx
.l:     mov bx,si
        call iptr
        cmp byte [cs:bx],0
        je .n
        push si
        mov si,bx
        mov cx,ISZ
        cs rep movsb
        pop si
        inc dx
.n:     inc si
        cmp si,MAXI
        jb .l
        mov [cs:blob+3],dl
        xor ax,ax
        mov si,blob
.s:     xor bx,bx
        mov bl,[cs:si]
        add ax,bx
        inc si
        cmp si,di
        jb .s
        mov [cs:di],ax
        add di,2
        mov cx,di
        sub cx,blob
        pop es
        pop di
        pop si
        ret

mk99:   mov si,s_ddata
        mov al,D_SEQ
        call ownseq
        jc .x
        mov dl,0FFh
        mov al,D_SEQ
        call seqname
        mov si,s_unused
        call cmpbuf
        jne .ok
        push word [0x846D]
        mov word [0x846D],1
        push byte D_SEQ
        OS 0xE0AA,0x000A
        add sp,2
        pop word [0x846D]
        push cs
        push word s_ddata
        push byte -1
        push byte D_SEQ
        OS 0xE582,0x0000
        add sp,8
        mov byte [cs:savok],0
.ok:    clc
.x:     ret

save:   push si
        push di
        call idle
        je .go
        mov byte [cs:pend],1
        jmp .x
.go:    mov byte [cs:pend],0
        mov al,[0x8C8C]
        mov [cs:svcur],al
        mov byte [cs:svw],0
        call mk99
        jnc .w
        mov word [cs:msgp],m_t99
        jmp .r
.w:     call mkblob
        mov [cs:blen_],cx
        call enc

        mov ax,[cs:blen_]
        add ax,2
        xor dx,dx
        mov bx,3
        div bx
        shl ax,2
        add ax,15
        shr ax,4
        mov [cs:ntw],ax
        xor di,di
.t:     cmp di,[cs:ntw]
        jae .r
        mov si,di
        shl si,4
        cmp byte [cs:savok],0
        je .wr
        push si
        push di
        push es
        push cs
        pop es
        lea di,[si+SAVED]
        add si,CBUF
        mov cx,16
        cld
        cs repe cmpsb
        pop es
        pop di
        pop si
        je .nx
.wr:    mov byte [cs:svw],1
        add si,CBUF
        mov al,[cs:si+16]
        push ax
        mov byte [cs:si+16],0
        push cs
        push si
        lea ax,[di+1]
        push ax
        push byte D_SEQ
        OS 0xE4FA,0x000C
        add sp,8
        pop ax
        mov si,di
        shl si,4
        add si,CBUF
        mov [cs:si+16],al

        push di
        push es
        push cs
        pop es
        mov di,si
        add di,SAVED-CBUF
        mov cx,16
        cld
        cs rep movsb
        pop es
        pop di
.nx:    inc di
        jmp short .t
.r:     cmp byte [cs:svw],0
        je .x0
        mov byte [cs:savok],1
.x0:    mov al,[cs:svcur]
        cmp byte [cs:svw],0
        jne .sel
        cmp al,[0x8C8C]
        je .x
.sel:   call selseq
.x:     pop di
        pop si
        ret
svcur:  db 0
svw:    db 0
ntw:    dw 0

clrall: push di
        push es
        push cs
        pop es
        cld
        mov di,ITEMS
        mov cx,MAXI*ISZ
        xor al,al
        rep stosb
        mov di,SNAMES
        mov cx,MAXSONG*NAMEL
        mov al,' '
        rep stosb
        mov di,SLOOP
        mov cx,MAXSONG
        xor al,al
        rep stosb
        pop es
        pop di
        ret

load:   push si
        push di
        mov byte [cs:loaded],1
        call clrall
        mov byte [cs:savok],0
        mov al,D_SEQ
        mov dl,0FFh
        call seqname
        mov si,s_ddata
        call cmpbuf
        je .rd
        jmp .x
.rd:
        mov word [cs:ntw],NTRK
        xor di,di
.t:     cmp di,[cs:ntw]
        jae .dec
        mov al,D_SEQ
        lea dx,[di+1]
        call seqname
        mov si,buf
        mov bx,di
        shl bx,4
        push di
        push es
        push cs
        pop es
        lea di,[bx+CBUF]
        mov cx,16
        cld
        cs rep movsb
        lea si,[bx+CBUF]
        lea di,[bx+SAVED]
        mov cx,16
        cs rep movsb
        pop es
        pop di
        inc di
        cmp di,1
        jne .t

        call dec6
        cmp word [cs:blob],'RS'
        jne .x
        cmp byte [cs:blob+2],2
        jne .x
        xor ax,ax
        mov al,[cs:blob+3]
        cmp ax,MAXI
        ja .x
        mov dx,ISZ
        mul dx
        add ax,4+MAXSONG*NAMEL+MAXSONG+2
        mov [cs:blen_],ax
        add ax,2
        xor dx,dx
        mov bx,3
        div bx
        shl ax,2
        add ax,15
        shr ax,4
        mov [cs:ntw],ax
        jmp .t
.dec:   call dec6

        mov bx,[cs:blen_]
        sub bx,2
        xor ax,ax
        xor si,si
.s:     cmp si,bx
        jae .sc
        xor dx,dx
        mov dl,[cs:blob+si]
        add ax,dx
        inc si
        jmp short .s
.sc:    cmp ax,[cs:blob+bx]
        jne .x

        push es
        push cs
        pop es
        cld
        mov si,blob+4
        mov di,SNAMES
        mov cx,MAXSONG*NAMEL+MAXSONG
        cs rep movsb
        xor ax,ax
        mov al,[cs:blob+3]
        mov dx,ISZ
        mul dx
        mov cx,ax
        mov di,ITEMS
        cs rep movsb
        pop es
        mov byte [cs:savok],1
        call sanity
.x:     pop di
        pop si
        ret

sanity: xor si,si
.l:     mov bx,si
        call iptr
        mov al,[cs:bx]
        or al,al
        jz .n
        test al,80h
        jnz .sg
        cmp al,MAXS
        ja .k
        cmp al,[cs:bx+1]
        je .k
        jmp short .c
.sg:    and al,7Fh
        jz .k
        cmp al,MAXSONG
        ja .k
.c:     mov al,[cs:bx+1]
        or al,al
        jz .k
        cmp al,MAXS
        ja .k
        mov ax,[cs:bx+2]
        or ax,ax
        jz .k
        cmp ax,MAXBAR
        ja .k
        mov al,[cs:bx+4]
        or al,al
        jz .k
        cmp al,99
        ja .k
        jmp short .n
.k:     mov byte [cs:bx],0
.n:     inc si
        cmp si,MAXI
        jb .l
        mov si,SNAMES
        mov cx,MAXSONG*NAMEL
.nm:    mov al,[cs:si]
        cmp al,' '
        jb .nb
        cmp al,'_'
        jbe .nk
.nb:    mov byte [cs:si],' '
.nk:    inc si
        loop .nm
        mov si,SLOOP
        mov cx,MAXSONG
.lp:    and byte [cs:si],1
        inc si
        loop .lp
        ret
