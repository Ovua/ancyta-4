dirty:  mov byte [cs:stale],1
        mov byte [cs:sdirty],1
        call calcl
        call buildrows
        ret
sdirty: db 0

flushsave:
        cmp byte [cs:sdirty],0
        jne .s
        cmp byte [cs:pend],0
        je .x
.s:     call idle
        jne .p
        mov byte [cs:sdirty],0
        call save
        ret
.p:     mov byte [cs:pend],1
        mov byte [cs:sdirty],0
.x:     ret

freeit: push si
        xor si,si
.l:     mov bx,si
        call iptr
        cmp byte [cs:bx],0
        je .ok
        inc si
        cmp si,MAXI
        jb .l
        pop si
        stc
        ret
.ok:    mov ax,si
        mov [cs:fidx],al
        pop si
        clc
        ret
fidx:   db 0

seqok:  push ax
        mov ah,[cs:cur]
        test ah,80h
        jnz .y
        call contains
        pop ax
        ret
.y:     pop ax
        clc
        ret

k_add:  mov al,[cs:sel]
        mov [cs:addprev],al
        call freeit
        jnc .f
        mov word [cs:msgp],m_full
        ret
.f:     mov di,bx
        call selok
        jz .new
        mov al,[cs:bx]
        mov [cs:di],al
        mov al,[cs:bx+1]
        mov [cs:di+1],al
        mov al,[cs:bx+4]
        mov [cs:di+4],al
        call itend
        inc ax
        jmp short .bar
.new:   mov cx,1
.s:     mov al,cl
        call seqok
        jc .sn
        xor bx,bx
        mov bl,cl
        shl bx,4
        cmp byte [cs:NAMES+bx],' '
        jne .sf
.sn:    inc cx
        cmp cx,MAXS
        jbe .s
        mov word [cs:msgp],m_nos
        ret
.sf:    call contend
        inc ax
        mov dl,[cs:cur]
        mov [cs:di],dl
        mov [cs:di+1],cl
        mov byte [cs:di+4],1
.bar:   cmp ax,MAXBAR
        jbe .b
        mov ax,MAXBAR
.b:     mov [cs:di+2],ax
        mov al,[cs:fidx]
        mov [cs:sel],al
        mov [cs:addnew],al
        mov byte [cs:emode],1
        mov byte [cs:efld],0
        mov byte [cs:edig],0
        mov al,[cs:di+1]
        call lenif
        call dirty
        call fixview
        ret
addnew:  db 0FFh
addprev: db 0FFh

edback: mov byte [cs:emode],0
        mov al,[cs:addnew]
        mov byte [cs:addnew],0FFh
        cmp al,0FFh
        je .x
        cmp al,[cs:sel]
        jne .x
        mov bl,al
        call iptr
        mov byte [cs:bx],0
        mov al,[cs:addprev]
        mov [cs:sel],al
        call dirty
        call selok
        jnz .v
        call selfirst
.v:     call fixview
.x:     ret

seqrec: push ax
        push bx
        xor ah,ah
        mov bx,ax
        cmp byte [cs:HASC+bx],0
        jne .y
        shl bx,1
        cmp word [cs:seqlen+bx],0
        jne .y
        shl bx,3
        cmp byte [cs:NAMES+bx],' '
        jne .y
        cmp al,al
        pop bx
        pop ax
        ret
.y:     test sp,sp
        pop bx
        pop ax
        ret

contend:
        push bx
        push si
        push di
        xor di,di
        xor si,si
.l:     mov bx,si
        call iptr
        mov al,[cs:bx]
        or al,al
        jz .n
        cmp al,[cs:cur]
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
        pop si
        pop bx
        ret

lenif:  push ax
        call idle
        pop ax
        jne .x
        push ax
        call len1
        pop ax
.x:     ret

k_rem:  call selok
        jz .x
        mov al,[cs:sel]
        mov [cs:rorig],al
        push bx
        mov al,1
        call rowmove
        mov al,[cs:sel]
        cmp al,[cs:rorig]
        jne .c
        mov al,-1
        call rowmove
        mov al,[cs:sel]
        cmp al,[cs:rorig]
        jne .c
        mov byte [cs:sel],0FFh
.c:     pop bx
        mov byte [cs:bx],0
.d:     call dirty
        call selok
        jnz .v
        call selfirst
.v:     call fixview
.x:     ret

rorig:  db 0

k_open: call selok
        jz .x
        mov cl,[cs:nstk]
        cmp cl,MAXDEP
        jb .ok
        mov word [cs:msgp],m_deep
        ret
.ok:    xor ch,ch
        mov si,cx
        mov dl,[cs:cur]
        mov [cs:stk+si],dl
        inc byte [cs:nstk]
        mov al,[cs:bx+1]
        mov [cs:cur],al
        call enterc
.x:     ret

enterc: mov byte [cs:nmode],0
        mov word [cs:vbar],1
        mov byte [cs:vrow],0
        mov byte [cs:emode],0
        mov byte [cs:tsel],0
        call buildrows
        call selfirst
        call fixview
        ret

k_back: cmp byte [cs:nstk],0
        je .x
        dec byte [cs:nstk]
        mov dl,[cs:cur]
        mov [cs:left_],dl
        xor bx,bx
        mov bl,[cs:nstk]
        mov al,[cs:stk+bx]
        mov [cs:cur],al
        call enterc

        xor si,si
.f:     mov bx,si
        call iptr
        mov al,[cs:bx]
        cmp al,[cs:cur]
        jne .n
        mov al,[cs:left_]
        cmp [cs:bx+1],al
        jne .n
        mov ax,si
        mov [cs:sel],al
        call fixview
        ret
.n:     inc si
        cmp si,MAXI
        jb .f
.x:     ret

left_:  db 0
nmode:  db 0

selfirst:
        mov byte [cs:sel],0FFh
        cmp byte [cs:nrows],0
        je .x
        mov al,[cs:ROWS]
        mov dx,0
        call nearest
.x:     ret

nearest:
        push si
        push di
        mov [cs:nseq],al
        mov word [cs:nbest],0FFFFh
        xor si,si
.l:     mov bx,si
        call iptr
        mov al,[cs:bx]
        cmp al,[cs:cur]
        jne .n
        or al,al
        jz .n
        mov al,[cs:bx+1]
        cmp al,[cs:nseq]
        jne .n

        mov ax,[cs:bx+2]
        cmp dx,ax
        jb .bef
        push ax
        call itend
        mov di,ax
        pop ax
        cmp dx,di
        jbe .in
        mov ax,dx
        sub ax,di
        jmp short .cmp
.in:    xor ax,ax
        jmp short .cmp
.bef:   sub ax,dx
.cmp:   cmp ax,[cs:nbest]
        jae .n
        mov [cs:nbest],ax
        mov ax,si
        mov [cs:sel],al
.n:     inc si
        cmp si,MAXI
        jb .l
        pop di
        pop si
        ret
nseq:   db 0
nbest:  dw 0

rowmove:
        push si
        push di
        mov [cs:rdir],al
        call selok
        jz .x
        mov dl,[cs:bx+1]
        mov cx,[cs:bx+2]
        mov dh,[cs:sel]
        mov byte [cs:rbest],0FFh
        xor si,si
.l:     mov bx,si
        call iptr
        mov al,[cs:bx]
        cmp al,[cs:cur]
        jne .n
        cmp [cs:bx+1],dl
        jne .n
        mov ax,si
        cmp al,dh
        je .n

        mov ax,[cs:bx+2]
        cmp byte [cs:rdir],1
        jne .back

        cmp ax,cx
        jb .n
        ja .c1
        mov di,si
        mov ax,di
        cmp al,dh
        jb .n
.c1:    call .better
        jmp short .n
.back:  cmp ax,cx
        ja .n
        jb .c2
        mov di,si
        mov ax,di
        cmp al,dh
        ja .n
.c2:    call .better
.n:     inc si
        cmp si,MAXI
        jb .l
        mov al,[cs:rbest]
        cmp al,0FFh
        je .x
        mov [cs:sel],al
.x:     pop di
        pop si
        ret
.better:
        mov al,[cs:rbest]
        cmp al,0FFh
        je .take
        push bx
        mov bl,al
        call iptr
        mov ax,[cs:bx+2]
        pop bx
        cmp byte [cs:rdir],1
        jne .bb
        cmp [cs:bx+2],ax
        jb .take
        ret
.bb:    cmp [cs:bx+2],ax
        ja .take
        ret
.take:  mov ax,si
        mov [cs:rbest],al
        ret
rdir:   db 0
rbest:  db 0

rowstep:
        call selok
        jz .x
        mov dx,[cs:bx+2]
        mov cl,al
        mov al,[cs:bx+1]
        call rowof
        add al,cl
        js .top
        cmp al,[cs:nrows]
        jae .x
        xor ah,ah
        mov si,ax
        mov al,[cs:ROWS+si]
        call nearest
        ret
.top:   call songc
        cmp al,[cs:cur]
        jne .x
        mov byte [cs:tsel],1
.x:     ret

setsong:
        mov [cs:song],al
        call songc
        mov [cs:cur],al
        mov byte [cs:nstk],0
        mov byte [cs:stale],1
        call calcl
        call enterc
        mov byte [cs:tsel],1
        mov byte [cs:nmode],0
        ret

s_chars: db ' ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789-#',0
NCH     equ 38

nxchar: push si
        mov si,s_chars
        xor cx,cx
.f:     cmp byte [cs:si],0
        je .nf
        cmp [cs:si],al
        je .ok
        inc si
        inc cx
        jmp short .f
.nf:    xor cx,cx
.ok:    mov al,dl
        cbw
        add cx,ax
        jns .p
        mov cx,NCH-1
.p:     cmp cx,NCH
        jb .q
        xor cx,cx
.q:     mov si,cx
        mov al,[cs:s_chars+si]
        pop si
        ret

k_inc:  cmp byte [cs:emode],0
        je .t
        jmp edinc
.t:     mov al,[cs:tsel]
        or al,al
        jz .blk
        cmp al,1
        jne .nm
        mov al,[cs:song]
        add al,dl
        jz .x
        cmp al,MAXSONG
        ja .x
        call flushsave
        call setsong
        ret
.nm:    cmp al,14
        je .lp
        cmp byte [cs:nmode],0
        je .x
        xor ah,ah
        sub ax,2
        mov si,ax
        xor ax,ax
        mov al,[cs:song]
        dec ax
        mov cx,NAMEL
        push dx
        mul cx
        pop dx
        add si,ax
        add si,SNAMES
        mov al,[cs:si]
        call nxchar
        mov [cs:si],al
        mov byte [cs:sdirty],1
        ret
.lp:    xor bx,bx
        mov bl,[cs:song]
        xor byte [cs:SLOOP+bx-1],1
        mov byte [cs:sdirty],1
        call setloop
        ret
.blk:   call selok
        jz .x
        mov ax,[cs:bx+2]
        mov cl,dl
        mov ch,0
        cmp cl,1
        je .up
        cmp ax,1
        jbe .x
        dec ax
        jmp short .st
.up:    cmp ax,MAXBAR
        jae .x
        inc ax
.st:    mov [cs:bx+2],ax
        call dirty
        call fixview
.x:     ret

setloop:
        cmp byte [0x8C8C],T_SEQ
        jne .x
        cmp byte [0x9208],0
        jl .x
        xor bx,bx
        mov bl,[cs:song]
        and byte [0x9209],0FEh
        cmp byte [cs:SLOOP+bx-1],0
        je .x
        or byte [0x9209],1
        mov word [0x923A],1
.x:     ret

edinc:  call selok
        jz .x
        cmp byte [cs:efld],0
        jne .b

        mov al,[cs:bx+1]
.s:     add al,dl
        jz .x
        cmp al,MAXS
        ja .x
        call seqok
        jc .s
        call seqrec
        jz .s
        jmp edseq
.b:     cmp byte [cs:efld],1
        jne .r
        mov ax,[cs:bx+2]
        inc ax
        cmp dl,1
        je .b1
        sub ax,2
.b1:    or ax,ax
        jz .x
        cmp ax,MAXBAR
        ja .x
        mov [cs:bx+2],ax
        jmp short .ch
.r:     mov al,[cs:bx+4]
        add al,dl
        jz .x
        cmp al,99
        ja .x
        mov [cs:bx+4],al
.ch:    call dirty
        call fixview
.x:     ret

edseq:  mov [cs:bx+1],al
        push ax
        call lenif
        pop ax
        call fill1
        call dirty
        call fixview
        ret

eddig:  xor ah,ah
        mov cx,ax
        call selok
        jz .x
        cmp byte [cs:edig],0
        jne .acc
        mov ax,cx
        jmp short .v
.acc:   push cx
        mov ax,[cs:edval]
        mov cx,10
        mul cx
        pop cx
        add ax,cx
.v:     inc byte [cs:edig]
        mov [cs:edval],ax
        mov dl,[cs:efld]
        cmp dl,0
        jne .b
        cmp ax,1
        jb .x
        cmp ax,MAXS
        ja .reset
        call seqok
        jnc .s
        mov word [cs:msgp],m_cyc
        jmp short .reset
.s:     jmp edseq
.b:     cmp dl,1
        jne .r
        or ax,ax
        jz .x
        cmp ax,MAXBAR
        ja .reset
        mov [cs:bx+2],ax
        jmp short .ch
.r:     or ax,ax
        jz .x
        cmp ax,99
        ja .reset
        mov [cs:bx+4],al
.ch:    call dirty
        call fixview
.x:     ret
.reset: mov byte [cs:edig],0
        ret
edval:  dw 0

doplay: mov byte [cs:playreq],0
        call flushsave
        call calcl
        cmp byte [cs:sempty],0
        je .m
        mov word [cs:msgp],m_empty
        ret
.m:     cmp byte [cs:stale],0
        jne .r
        cmp byte [0x8C8C],T_SEQ
        je .go
.r:     mov word [cs:msgp],m_mkr
        call drawpage
        mov word [cs:msgp],0
        call render
        jc .x
        call fillnames
.go:    call setloop
        cli
        mov al,0x5A
        OS 0xDCA2,0x0004
        sti
.x:     ret

exitk:  db 0x41,0x42,0x43,0x45,0x46,0x4A,0x4B,0x4C,0x4F,0x52,0x53,0x55
        db 0x61,0x62,0x63,0x64,0x69,0x6B,0x6C,0x73,0x74,0x2F,0
pagek:  db 0x2B,0x2D,'0123456789',0x0D,0x3C,0x3E,0x5E,0x21,0x78,0x79,0x7A,0x75,0

song_page:
        push bp
        mov bp,sp
        push si
        push di
        mov al,[0x8C8C]
        cmp al,T_SEQ
        jne .ps
        cmp byte [cs:prevseq],0
        jne .ps1
.ps:    mov [cs:prevseq],al
.ps1:   mov byte [cs:active],1
        mov byte [cs:emode],0
        mov byte [cs:tsel],0
        mov word [cs:msgp],0
        mov byte [cs:playreq],0
        mov byte [cs:stale],1
        cmp byte [cs:pend],0
        jne .nold
        call load
.nold:  cmp byte [cs:song],1
        jb .s0
        cmp byte [cs:song],MAXSONG
        jbe .s1
.s0:    mov byte [cs:song],1
.s1:    call songc
        mov [cs:cur],al
        mov byte [cs:nstk],0
        call idle
        jne .np
        call flushsave
        call lens
.np:    call fillnames
        call calcl
        call enterc
        call drawpage
.k:     cmp byte [cs:recrej],0
        je .k1
        mov byte [cs:recrej],0
        mov word [cs:msgp],m_rec
        call drawpage
.k1:    cmp byte [cs:playreq],0
        je .k2
        call doplay
        call drawpage
.k2:    mov byte [cs:inkey],1
        push byte 0
        OS 0xBDE3,0x000E
        add sp,2
        mov byte [cs:inkey],0
        xor ah,ah
        or al,al
        jz .k

        cmp al,0x7E
        jne .e00
        cmp byte [cs:playreq],0
        je .k
        call doplay
        jmp .redraw
.e00:   cmp al,0x50
        jne .e1
        cmp byte [cs:playreq],0
        je .e0
        call doplay
        jmp .redraw
.e0:    call flushsave
        call nowview
        jmp .redraw
.e1:    cmp al,0x4D
        jne .e2
        cmp byte [0xA7AE],0
        jne .exit
        mov dl,[0xA7AF]
        test dl,0x1E
        jz .e1p
        OS 0xE704,0x0007
        mov word [cs:msgp],m_rec
        jmp .redraw
.e1p:   test dl,0x01
        jnz .k
        jmp .exit
.e2:

        push si
        mov si,exitk
.e3:    cmp byte [cs:si],0
        je .e4
        cmp al,[cs:si]
        je .e5
        inc si
        jmp short .e3
.e5:    pop si
        jmp .exit
.e4:    pop si

        push si
        mov si,pagek
.e6:    cmp byte [cs:si],0
        je .e7
        cmp al,[cs:si]
        je .e8
        inc si
        jmp short .e6
.e7:    pop si
        jmp .k
.e8:    pop si
.ed:
        mov word [cs:msgp],0
        cmp al,0x2B
        jne .m1
        mov dl,1
        call k_inc
        jmp .redraw
.m1:    cmp al,0x2D
        jne .m2
        mov dl,-1
        call k_inc
        jmp .redraw
.m2:    cmp al,'0'
        jb .m3
        cmp al,'9'
        ja .m3
        cmp byte [cs:emode],0
        je .k
        sub al,'0'
        call eddig
        jmp .redraw
.m3:    mov byte [cs:edig],0
        push ax
        call flushsave
        pop ax
        cmp al,0x0D
        jne .m4
        cmp byte [cs:tsel],0
        je .m3e
        cmp byte [cs:tsel],2
        jb .redraw
        cmp byte [cs:tsel],13
        ja .redraw
        xor byte [cs:nmode],1
        mov byte [cs:tsel],2
        jmp .redraw
.m3e:
        cmp byte [cs:emode],0
        jne .m3c
        call selok
        jz .redraw
        mov byte [cs:emode],1
        mov byte [cs:efld],0
        jmp .redraw
.m3c:   mov byte [cs:emode],0
        mov byte [cs:addnew],0FFh
        jmp .redraw
.m4:    cmp al,0x3C
        jne .m5
        mov dl,-1
        jmp .lr
.m5:    cmp al,0x3E
        jne .m6
        mov dl,1
.lr:    cmp byte [cs:emode],0
        je .lr1
        mov al,[cs:efld]
        add al,dl
        js .redraw
        cmp al,2
        ja .redraw
        mov [cs:efld],al
        jmp .redraw
.lr1:   cmp byte [cs:tsel],0
        je .lr2
        mov al,[cs:tsel]
        cmp byte [cs:nmode],0
        je .tf
        add al,dl
        cmp al,2
        jb .redraw
        cmp al,13
        ja .redraw
        mov [cs:tsel],al
        jmp .redraw
.tf:
        cmp al,1
        jne .tf2
        cmp dl,1
        jne .redraw
        mov byte [cs:tsel],2
        jmp .redraw
.tf2:   cmp al,14
        je .tf3
        mov byte [cs:tsel],1
        cmp dl,1
        jne .redraw
        mov byte [cs:tsel],14
        jmp .redraw
.tf3:   cmp dl,1
        je .redraw
        mov byte [cs:tsel],2
        jmp .redraw
.lr2:   call selok
        jnz .lr3
        call selfirst
        call fixview
        jmp .redraw
.lr3:   mov al,dl
        call rowmove
        call fixview
        jmp .redraw
.m6:    cmp byte [cs:nmode],0
        je .m6n
        mov byte [cs:nmode],0
        mov byte [cs:tsel],2
        cmp al,0x7A
        je .redraw
        cmp al,0x75
        je .redraw
.m6n:   cmp al,0x7A
        jne .m6o
        cmp byte [cs:emode],0
        je .m6o
        mov byte [cs:emode],0
        mov byte [cs:addnew],0FFh
        jmp .redraw
.m6o:   cmp al,0x75
        jne .m6a
        cmp byte [cs:emode],0
        je .m6a
        call edback
        jmp .redraw
.m6a:   mov byte [cs:emode],0
        mov byte [cs:addnew],0FFh
        cmp al,0x5E
        jne .m7
        cmp byte [cs:tsel],0
        jne .redraw
        call selok
        jnz .up
        call songc
        cmp al,[cs:cur]
        jne .redraw
        mov byte [cs:tsel],1
        jmp .redraw
.up:    mov al,-1
        call rowstep
        call fixview
        jmp .redraw
.m7:    cmp al,0x21
        jne .m8
        cmp byte [cs:tsel],0
        je .dn
        mov byte [cs:tsel],0
        call selok
        jnz .redraw
        call selfirst
        call fixview
        jmp .redraw
.dn:    call selok
        jnz .dn1
        call selfirst
        call fixview
        jmp .redraw
.dn1:   mov al,1
        call rowstep
        call fixview
        jmp .redraw
.m8:    cmp al,0x78
        jne .m9
        mov byte [cs:tsel],0
        call k_add
        jmp .redraw
.m9:    cmp al,0x79
        jne .m10
        cmp byte [cs:tsel],0
        jne .redraw
        call k_rem
        call flushsave
        jmp .redraw
.m10:   cmp al,0x7A
        jne .m11
        cmp byte [cs:tsel],0
        jne .redraw
        call k_open
        jmp .redraw
.m11:   cmp al,0x75
        jne .k
        mov byte [cs:tsel],0
        call k_back
        jmp .redraw
.redraw:
        call drawpage
        jmp .k
.exit:
        push ax
        call flushsave
        call goff
        call idle
        jne .e9
        mov al,[cs:prevseq]
        cmp al,[0x8C8C]
        je .e9
        call selseq
.e9:    pop ax
        mov byte [cs:active],0
        pop di
        pop si
        mov sp,bp
        pop bp
        retf
