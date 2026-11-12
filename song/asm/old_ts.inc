ts_w:   dd 0
ts_r:   dd 0
ts_p1:  dd 0
ts_p0:  dd 0
ts_cnt: dd 0
ts_ld:  mov ax,[bx]
        mov dx,[bx+2]
        jmp u_lin

ts_nrm: cmp ax,[cs:ts_w]
        jne .p
        cmp dx,[cs:ts_w+2]
        jne .p
        mov ax,[cs:ts_r]
        mov dx,[cs:ts_r+2]
.p:     cmp ax,[cs:ts_p1]
        jne .x
        cmp dx,[cs:ts_p1+2]
        jne .x
        mov ax,[cs:ts_p0]
        mov dx,[cs:ts_p0+2]
.x:     ret

ts_rd:  push es
        push di
        call u_ptr
        mov bl,[es:di]
        pop di
        pop es
        ret
ts_nx:  add ax,1
        adc dx,0
        jmp ts_nrm

tsscan: push si
        push di
        push bx
        push cx
        push es
        push cs
        pop es
        mov di,TMPTS
        push cx
        inc cx
        xor ax,ax
        cld
        rep stosw
        pop cx
        mov [cs:ts_cnt],cx
        mov bx,0x921E
        call ts_ld
        mov [cs:ts_w],ax
        mov [cs:ts_w+2],dx
        mov bx,0x921A
        call ts_ld
        mov [cs:ts_r],ax
        mov [cs:ts_r+2],dx
        mov bx,0x920E
        call ts_ld
        mov [cs:ts_p1],ax
        mov [cs:ts_p1+2],dx
        mov bx,0x9212
        call ts_ld
        mov [cs:ts_p0],ax
        mov [cs:ts_p0+2],dx
        mov bx,0x9216
        call ts_ld
        call ts_nrm
        call ts_rd
        cmp bl,0xFF
        jne .ev
        call ts_nx
.ev:    xor si,si
.l:     dec si
        jz .fill
        call ts_rd
        cmp bl,0xFF
        je .fill
        cmp bl,0x80
        jb .fill
        mov bh,bl
        call ts_nx
        and bh,0xF8
        cmp bh,0xA8
        jne .skip

        call ts_rd
        mov cl,bl
        call ts_nx
        call ts_rd
        mov ch,bl
        call ts_nx
        call ts_rd
        mov [cs:ts_num],bl
        call ts_nx
        call ts_rd
        mov [cs:ts_den],bl
        call ts_nx

        xor bh,bh
        mov bl,ch
        shl bx,7
        or bl,cl
        or bx,bx
        jz .l
        cmp bx,[cs:ts_cnt]
        ja .l
        cmp byte [cs:ts_num],0
        je .l
        cmp byte [cs:ts_den],0
        je .l
        shl bx,1
        push ax
        mov al,[cs:ts_num]
        mov ah,[cs:ts_den]
        mov [cs:TMPTS+bx],ax
        pop ax
        jmp .l
.skip:  call ts_rd
        cmp bl,0x80
        jae .l
        call ts_nx
        jmp short .skip
.fill:
        mov cx,[cs:ts_cnt]
        mov ax,0x0404
        mov bx,2
.f:     jcxz .x
        cmp word [cs:TMPTS+bx],0
        jne .f1
        mov [cs:TMPTS+bx],ax
.f1:    mov ax,[cs:TMPTS+bx]
        add bx,2
        loop .f
.x:     pop es
        pop cx
        pop bx
        pop di
        pop si
        ret
ts_num: db 0
ts_den: db 0

mkts_L: dw 0
mkts:   push si
        push di
        push bx
        push cx
        push dx
        push es
        cmp ax,MAXBAR
        jbe .l0
        mov ax,MAXBAR
.l0:    mov [cs:mkts_L],ax
        push cs
        pop es
        cld
        mov di,OWN
        mov cx,1000
        mov al,0FFh
        rep stosb
        mov di,TSA
        mov cx,1000
        xor ax,ax
        rep stosw

        xor si,si
.o:     cmp si,[cs:nflat]
        jae .od
        mov bx,si
        shl bx,2
        add bx,flat
        xor ax,ax
        mov al,[cs:bx]
        mov di,ax
        shl di,1
        mov ax,[cs:seqlen+di]
        xor dx,dx
        mov dl,[cs:bx+1]
        mul dx
        or dx,dx
        jz .o0
        mov ax,0FFFFh
.o0:    mov cx,ax
        mov di,[cs:bx+2]
.ob:    jcxz .on
        cmp di,[cs:mkts_L]
        ja .on
        mov al,[cs:OWN+di]
        cmp al,0FFh
        je .set
        push bx
        xor ah,ah
        mov bx,ax
        shl bx,2
        mov ax,[cs:flat+bx+2]
        pop bx
        cmp ax,[cs:bx+2]
        jbe .nx
.set:   mov ax,si
        mov [cs:OWN+di],al
.nx:    inc di
        dec cx
        jmp short .ob
.on:    inc si
        jmp short .o
.od:
        mov si,1
.s:
        mov di,1
.s1:    cmp di,[cs:mkts_L]
        ja .sn
        call ownseqof
        xor ah,ah
        cmp ax,si
        je .sl
        inc di
        jmp short .s1
.sl:    call gettsof
        mov di,1
.s2:    cmp di,[cs:mkts_L]
        ja .sn
        call ownseqof
        xor ah,ah
        cmp ax,si
        jne .s3

        xor bx,bx
        mov bl,[cs:OWN+di]
        shl bx,2
        mov ax,di
        sub ax,[cs:flat+bx+2]
        xor dx,dx
        div cx
        mov bx,dx
        inc bx
        shl bx,1
        mov ax,[cs:TMPTS+bx]
        mov bx,di
        shl bx,1
        mov [cs:TSA+bx],ax
.s3:    inc di
        jmp short .s2
.sn:    inc si
        cmp si,MAXS
        jbe .s

        mov ax,0x0404
        mov bx,2
        mov cx,[cs:mkts_L]
        jcxz .hx
.g:     cmp word [cs:TSA+bx],0
        je .g1
        mov ax,[cs:TSA+bx]
        jmp short .g2
.g1:    add bx,2
        loop .g
.g2:    mov bx,2
        mov cx,[cs:mkts_L]
.h:     cmp word [cs:TSA+bx],0
        jne .h1
        mov [cs:TSA+bx],ax
.h1:    mov ax,[cs:TSA+bx]
        add bx,2
        loop .h
.hx:

        push cs
        pop es
        cld
        mov di,FAL
        mov cx,MAXF
        xor al,al
        rep stosb
        mov si,1
.a:     xor di,di
.a1:    cmp di,[cs:nflat]
        jae .an
        mov bx,di
        shl bx,2
        xor ax,ax
        mov al,[cs:flat+bx]
        cmp ax,si
        je .al
        inc di
        jmp short .a1
.al:    call gettsof
.a2:    cmp di,[cs:nflat]
        jae .an
        mov bx,di
        shl bx,2
        xor ax,ax
        mov al,[cs:flat+bx]
        cmp ax,si
        jne .a5
        call aligned
        mov [cs:FAL+di],al
.a5:    inc di
        jmp short .a2
.an:    inc si
        cmp si,MAXS
        jbe .a
        pop es
        pop dx
        pop cx
        pop bx
        pop di
        pop si
        ret

aligned:
        push bx
        push cx
        push dx
        push si
        push di
        mov si,cx
        mov bx,di
        shl bx,2
        mov di,[cs:flat+bx+2]
        xor ax,ax
        mov al,[cs:flat+bx+1]
        mul si
        mov cx,ax
        mov bx,1
.l:     jcxz .ok
        cmp di,[cs:mkts_L]
        ja .ok
        push bx
        shl bx,1
        mov ax,[cs:TMPTS+bx]
        mov bx,di
        shl bx,1
        cmp ax,[cs:TSA+bx]
        pop bx
        jne .no
        inc di
        inc bx
        cmp bx,si
        jbe .n
        mov bx,1
.n:     dec cx
        jmp short .l
.ok:    mov al,1
        jmp short .x
.no:    xor al,al
.x:     pop di
        pop si
        pop dx
        pop cx
        pop bx
        ret

ownseqof:
        push bx
        xor bx,bx
        mov bl,[cs:OWN+di]
        xor al,al
        cmp bl,0FFh
        je .x
        shl bx,2
        mov al,[cs:flat+bx]
.x:     pop bx
        ret

cpyev:  push ax
        push bx
        mov al,[cs:si]
        mov [0x9658],al
        mov byte [0x9657],0
        mov word [0x966D],1
        mov word [0x966B],0x0100
        xor ah,ah
        mov bx,ax
        shl bx,1
        mov ax,[cs:seqlen+bx]
        inc ax
        mov [0x9669],ax
        mov word [0x9667],0x0100
        mov byte [0x9656],T_SEQ
        mov byte [0x9655],0
        mov byte [0x85B6],1
        pop bx
        pop ax
        mov [0x9653],ax
        mov [0x9665],dx
        mov word [0x9663],0x0100
        OS 0xE3ED,0x06F6
        cmp ax,-3
        je .c2
        or ax,ax
        jl .e
.c2:    push cs
        push word filt
        push byte 1
        OS 0xE3ED,0x000A
        add sp,6
        or ax,ax
        jl .e
        clc
        ret
.e:     stc
        ret
