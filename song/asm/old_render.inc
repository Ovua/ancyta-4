filt:   times 64 db 0
render: push bp
        mov bp,sp
        sub sp,12

        push si
        push di
        mov byte [cs:stale],0
        mov si,s_dplay
        mov al,T_SEQ
        call ownseq
        jnc .own
        mov word [cs:msgp],m_t98
        jmp .fail
.own:   call lens
        call songlen
        jnc .lenok
        mov word [cs:msgp],m_long
        cmp byte [cs:deepf],0
        je .fl
        mov word [cs:msgp],m_deep
.fl:
        jmp .fail
.lenok: mov [bp-2],ax
        mov word [cs:nflat],0
        call songc
        mov ah,MAXDEP
        mov dx,1
        mov byte [cs:experr],0
        call expand
        jnc .exok
        mov word [cs:msgp],m_many
        cmp byte [cs:experr],2
        jne .fx
        mov word [cs:msgp],m_deep
.fx:    jmp .fail
.exok:  mov ax,[bp-2]
        call mkts

        push ds
        push word 0x9208
        OS 0xDF4F,0x0009
        add sp,4
        push byte T_SEQ
        OS 0xE12D,0x0009
        add sp,2
        cmp word [cs:nflat],0
        jne .some
        jmp .empty
.some:
        mov si,flat
        mov cx,[cs:nflat]
        mov di,si
.mn:    mov ax,[cs:si+2]
        cmp ax,[cs:di+2]
        jae .mn2
        mov di,si
.mn2:   add si,4
        loop .mn
        xor ax,ax
        mov al,[cs:di]
        mov [bp-4],ax

        push byte T_SEQ
        push ax
        OS 0xE08C,0x0001
        add sp,4
        or ax,ax
        jz .cp
        jmp .rerr
.cp:    mov al,T_SEQ
        call loadseq
        or ax,ax
        jnz .ld
        jmp .rerr
.ld:    mov [bp-6],ax

        mov dx,[bp-2]
.ru:    or dx,dx
        jz .rud
        mov bx,dx
        shl bx,1
        mov ax,[cs:TSA+bx]
        mov cx,dx
.ru1:   cmp cx,1
        jbe .ru2
        mov bx,cx
        dec bx
        shl bx,1
        cmp [cs:TSA+bx],ax
        jne .ru2
        dec cx
        jmp short .ru1
.ru2:   push cx
        push dx
        mov bl,ah
        xor bh,bh
        push bx
        xor ah,ah
        push ax
        push byte 1
        sub dx,cx
        inc dx
        push dx
        OS 0xE2F9,0x000A
        add sp,8
        mov [bp-12],ax
        push byte 1
        push ds
        push word 0x9208
        OS 0xDE36,0x000C
        add sp,6
        pop dx
        pop cx
        cmp word [bp-12],0
        jge .ru3
        jmp .rerr
.ru3:   mov dx,cx
        dec dx
        jmp short .ru
.rud:

        mov ax,[bp-2]
        mov bx,ax
        add bx,[bp-6]
        inc bx
        inc ax
        push bx
        push ax
        OS 0xE122,0x0007
        add sp,4
        mov al,T_SEQ
        call loadseq
        cmp ax,[bp-2]
        je .bars
        jmp .rerr
.bars:
        mov si,flat
        mov cx,[cs:nflat]
.cv:    push cx
        push si
        mov al,[cs:si+1]
        xor ah,ah
        mov dx,[cs:si+2]
        mov bx,si
        sub bx,flat
        shr bx,2
        cmp byte [cs:FAL+bx],0
        je .cvr
        call cpyev
        jc .cverr
        jmp short .cvn
.cvr:   mov cx,ax
.cvr1:  push cx
        push dx
        mov ax,1
        call cpyev
        pop dx
        pop cx
        jc .cverr
        xor bx,bx
        mov bl,[cs:si]
        shl bx,1
        add dx,[cs:seqlen+bx]
        loop .cvr1
.cvn:
        pop si
        pop cx
        add si,4
        loop .cv

        mov al,T_SEQ
        call selseq
        push cs
        push word s_dplay
        push byte -1
        push byte T_SEQ
        OS 0xE582,0x0000
        add sp,8
        call setloop
        clc
        jmp short .x
.cverr: pop si
        pop cx
.rerr:  mov word [cs:msgp],m_rerr
.fail:  mov byte [cs:stale],1
        mov al,[cs:prevseq]
        call selseq
        stc
        jmp short .x
.empty: mov al,[cs:prevseq]
        call selseq
        clc
.x:     pop di
        pop si
        mov sp,bp
        pop bp
        ret
