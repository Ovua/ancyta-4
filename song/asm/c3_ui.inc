X0      equ 30
NVR     equ 3
RY0     equ 18
RYS     equ 12
BY      equ 54

s_song:  db 'SONG',0
s_sep:   db ' > ',0
s_dots:  db '.. > ',0
s_seqt:  db 'SEQ',0
s_bpm:   db ' BPM',0
s_lpon:  db 'LOOP:ON',0
s_lpoff: db 'LOOP:--',0
s_x:     db ' x',0
s_gt:    db ' >',0
s_k1:    db 'ADD',0
s_k2:    db 'REMOVE',0
s_k3:    db 'OPEN',0
s_k4:    db 'BACK',0
s_noblk: db 'EMPTY: ADD INSERTS A SEQ',0
s_seqc:  db 'SEQ:',0
s_barc:  db 'B:',0
s_repc:  db 'R:',0
s_ok:    db 'OK',0
s_hname: db 'ENTER: EDIT NAME',0
s_ename: db 'NAME: < > WHEEL',0
lbl:     times 24 db 0

fillnames:
        push si
        push di
        mov si,1
.l:     mov ax,si
        call fill1
        inc si
        cmp si,MAXS
        jbe .l
        pop di
        pop si
        ret

fill1:  push si
        push di
        push es
        xor ah,ah
        push ax
        mov dl,0FFh
        call seqname
        pop ax
        shl ax,4
        add ax,NAMES
        mov di,ax
        push cs
        pop es
        cld
        mov si,s_unused
        call cmpbuf
        jne .cp
        mov cx,16
        mov al,' '
        rep stosb
        jmp short .x
.cp:    mov si,buf
        mov cx,16
        cs rep movsb
.x:     pop es
        pop di
        pop si
        ret

mkname: push si
        push di
        push cx
        xor ah,ah
        push ax
        mov si,ax
        shl si,4
        add si,NAMES
        mov di,lbl
        mov cx,16
.c:     mov al,[cs:si]
        mov [cs:di],al
        inc si
        inc di
        loop .c
        mov byte [cs:di],0
.t:     cmp di,lbl
        je .e
        cmp byte [cs:di-1],' '
        jne .ok
        dec di
        mov byte [cs:di],0
        jmp short .t
.e:     pop ax
        push ax
        mov word [cs:lbl],'SE'
        mov byte [cs:lbl+2],'Q'
        mov cl,2
        call fmtn
        mov al,[cs:si]
        mov [cs:lbl+3],al
        mov al,[cs:si+1]
        mov [cs:lbl+4],al
        mov byte [cs:lbl+5],0
.ok:    pop ax
        pop cx
        pop di
        pop si
        ret

lcat:   push di
        mov di,lbl
.f:     cmp byte [cs:di],0
        je .c
        inc di
        jmp short .f
.c:     cmp di,lbl+22
        jae .x
        mov al,[cs:si]
        mov [cs:di],al
        or al,al
        jz .x
        inc si
        inc di
        jmp short .c
.x:     mov byte [cs:lbl+22],0
        pop di
        ret

drawpage:
        push si
        push di
        call fbclr
        call dtitle
        call druler
        call drows
        call dbottom
        call gon
        pop di
        pop si
        ret

dtitle: xor cx,cx
        xor dx,dx
        mov bx,240
        mov si,s_song
        call gtext
        xor ax,ax
        mov al,[cs:song]
        mov cl,2
        call fmtn
        mov cx,24
        call gtext
        call songc
        cmp al,[cs:cur]
        jne .in

        xor ax,ax
        mov al,[cs:song]
        dec ax
        mov si,NAMEL
        mul si
        add ax,SNAMES
        mov si,ax
        mov di,lbl
        mov cx,NAMEL
.nc:    mov al,[cs:si]
        mov [cs:di],al
        inc si
        inc di
        loop .nc
        mov byte [cs:di],0
        mov si,lbl
        mov cx,42
        mov bx,240
        call gtext

        xor bx,bx
        mov bl,[cs:song]
        mov si,s_lpoff
        cmp byte [cs:SLOOP+bx-1],0
        je .lp
        mov si,s_lpon
.lp:    mov cx,132
        mov bx,240
        call gtext
        jmp short .bpm
.in:
        mov cx,36
        mov bx,240
        mov si,s_sep
        cmp byte [cs:nstk],1
        jbe .p1
        mov si,s_sep
        call gtext
        mov si,s_dots
.p1:    call gtext
        mov si,s_seqt
        call gtext
        xor ax,ax
        mov al,[cs:cur]
        push cx
        mov cl,2
        call fmtn
        pop cx
        call gtext
        add cx,6
        mov al,[cs:cur]
        push cx
        call mkname
        pop cx
        cmp word [cs:lbl],'SE'
        jne .nm
        cmp byte [cs:lbl+2],'Q'
        jne .nm
        cmp byte [cs:lbl+5],0
        je .bpm
.nm:    mov si,lbl
        mov bx,180
        call gtext
.bpm:
        mov ax,[0x8C85]
        xor dx,dx
        mov bx,10
        div bx
        push dx
        mov cl,3
        call fmtn
        cmp byte [cs:si],'0'
        jne .b1
        inc si
        cmp byte [cs:si],'0'
        jne .b1
        inc si
.b1:    mov di,lbl
.b2:    mov al,[cs:si]
        mov [cs:di],al
        inc si
        inc di
        or al,al
        jnz .b2
        dec di
        mov byte [cs:di],'.'
        pop ax
        add al,'0'
        mov [cs:di+1],al
        mov byte [cs:di+2],0
        mov si,s_bpm
        call lcat

        mov si,lbl
        xor cx,cx
.b3:    cmp byte [cs:si],0
        je .b4
        inc si
        add cx,6
        jmp short .b3
.b4:    mov ax,240
        sub ax,cx
        inc ax
        mov cx,ax
        xor dx,dx
        mov bx,240
        mov si,lbl
        call gtext

        xor cx,cx
        mov bx,239
        mov dx,8
        call hline

        mov al,[cs:tsel]
        or al,al
        jz .x
        mov word [cs:gy1],0
        mov word [cs:gy2],7
        cmp al,1
        jne .t2
        mov word [cs:gx1],23
        mov word [cs:gx2],35
        jmp short .tx
.t2:    cmp al,14
        jne .t3
        mov word [cs:gx1],161
        mov word [cs:gx2],173
        jmp short .tx
.t3:    cmp byte [cs:nmode],0
        jne .t4
        mov word [cs:gx1],41
        mov word [cs:gx2],41+NAMEL*6
        jmp short .tx
.t4:    xor ah,ah
        sub ax,2
        imul ax,ax,6
        add ax,41
        mov [cs:gx1],ax
        add ax,6
        mov [cs:gx2],ax
.tx:    call xorrect
.x:     ret

druler: xor cx,cx
        mov dx,10
        mov bx,X0
        mov si,s_seqt
        call gtext
        mov ax,[cs:vbar]
        mov [cs:rb],ax
        mov cx,X0
.l:     cmp cx,240-18
        ja .now
        mov ax,[cs:rb]
        cmp ax,MAXBAR
        ja .now
        push cx
        mov cl,3
        call fmtn
        pop cx
        push cx
        inc cx
        mov dx,10
        mov bx,240
        call gtext
        pop cx
        add cx,[cs:bpb]
        inc word [cs:rb]
        jmp short .l
.now:
        call songc
        cmp al,[cs:cur]
        jne .x
        call nowbar
        mov [cs:lastnow],ax
        sub ax,[cs:vbar]
        jb .x
        mul word [cs:bpb]
        add ax,X0
        cmp ax,240-20
        ja .x
        mov [cs:gx1],ax
        add ax,19
        mov [cs:gx2],ax
        mov word [cs:gy1],9
        mov word [cs:gy2],17
        call xorrect
.x:     ret
rb:     dw 0

drows:  cmp byte [cs:nrows],0
        jne .r
        mov cx,X0+4
        mov dx,RY0+2
        mov bx,240
        mov si,s_noblk
        jmp gtext
.r:     xor di,di
.rl:    cmp di,NVR
        jae .ind
        xor ax,ax
        mov al,[cs:vrow]
        add ax,di
        cmp al,[cs:nrows]
        jae .ind
        mov si,ax
        mov al,[cs:ROWS+si]
        mov [cs:rseq],al
        mov ax,di
        imul ax,ax,RYS
        add ax,RY0
        mov [cs:rtop],ax

        xor ax,ax
        mov al,[cs:rseq]
        mov cl,2
        call fmtn
        xor cx,cx
        mov dx,[cs:rtop]
        add dx,2
        mov bx,X0
        call gtext

        mov cx,X0
.dl:    cmp cx,239
        ja .de
        mov dx,[cs:rtop]
        mov bx,dx
        add bx,10
        call vdot
        add cx,[cs:bpb]
        jmp short .dl
.de:    mov cx,239
        mov dx,[cs:rtop]
        mov bx,dx
        add bx,10
        call vdot

        xor si,si
.bl:    mov bx,si
        call iptr
        mov al,[cs:bx]
        or al,al
        jz .bn
        cmp al,[cs:cur]
        jne .bn
        mov al,[cs:bx+1]
        cmp al,[cs:rseq]
        jne .bn
        call dblock
.bn:    inc si
        cmp si,MAXI
        jb .bl
        inc di
        jmp .rl
.ind:
        cmp byte [cs:vrow],0
        je .i2
        mov cx,18
        mov dx,RY0+2
        mov al,'^'
        call gchar
.i2:    mov al,[cs:vrow]
        add al,NVR
        cmp al,[cs:nrows]
        jae .x
        mov cx,18
        mov dx,RY0+(NVR-1)*RYS+2
        mov al,'v'
        call gchar
.x:     ret
rseq:   db 0
rtop:   dw 0

dblock: push si
        push di
        mov [cs:bidx],si
        call itlen
        or ax,ax
        jnz .l1
        inc ax
.l1:    mul word [cs:bpb]
        or dx,dx
        jz .l2
        mov ax,0FFFFh
.l2:    mov [cs:blw],ax
        mov ax,[cs:bx+2]
        sub ax,[cs:vbar]
        imul word [cs:bpb]

        add ax,X0
        adc dx,0
        mov [cs:bxs],ax
        mov [cs:bxs+2],dx

        add ax,[cs:blw]
        adc dx,0
        sub ax,1
        sbb dx,0

        or dx,dx
        js .x
        jnz .e1
        cmp ax,X0
        jb .x
        cmp ax,239
        jbe .e2
.e1:    mov ax,239
.e2:    mov [cs:gx2],ax

        mov ax,[cs:bxs]
        mov dx,[cs:bxs+2]
        or dx,dx
        js .s1
        jnz .x
        cmp ax,239
        ja .x
        cmp ax,X0
        jae .s2
.s1:    mov ax,X0
.s2:    mov [cs:gx1],ax
        mov ax,[cs:rtop]
        mov [cs:gy1],ax
        add ax,10
        mov [cs:gy2],ax
        call clrrect
        call frame

        mov al,[cs:bx+1]
        push bx
        call mkname
        pop bx
        cmp byte [cs:bx+4],1
        jbe .nr
        mov si,s_x
        call lcat
        xor ax,ax
        mov al,[cs:bx+4]
        push bx
        mov cl,2
        call fmtn
        cmp byte [cs:si],'0'
        jne .r1
        inc si
.r1:    call lcat
        pop bx
.nr:    xor ax,ax
        mov al,[cs:bx+1]
        mov di,ax
        cmp byte [cs:HASC+di],0
        je .nt
        mov si,s_gt
        call lcat
.nt:    mov cx,[cs:gx1]
        add cx,3
        mov dx,[cs:rtop]
        add dx,2
        push bx
        mov bx,[cs:gx2]
        mov si,lbl
        call gtext
        pop bx

        cmp byte [cs:tsel],0
        jne .x
        mov ax,[cs:bidx]
        cmp al,[cs:sel]
        jne .x
        call xorrect
.x:     pop di
        pop si
        ret
bidx:   dw 0
blw:    dw 0
bxs:    dd 0

dbottom:
        mov word [cs:gy1],BY
        mov word [cs:gy2],63
        mov si,[cs:msgp]
        or si,si
        jnz .msg
        cmp byte [cs:emode],0
        jne .ed
        cmp byte [cs:nmode],0
        jne .nm
        mov al,[cs:tsel]
        cmp al,2
        jb .keys
        cmp al,13
        ja .keys
        mov si,s_hname
        jmp .msg
.nm:
        mov word [cs:gx1],120
        mov word [cs:gx2],178
        mov si,s_ok
        call .key
        mov word [cs:gx1],180
        mov word [cs:gx2],239
        mov si,s_k4
        call .key
        mov word [cs:gx1],0
        mov word [cs:gx2],118
        call frame
        mov cx,3
        mov dx,BY+2
        mov bx,118
        mov si,s_ename
        jmp gtext
.keys:
        mov word [cs:gx1],0
        mov word [cs:gx2],58
        mov si,s_k1
        call .key
        mov word [cs:gx1],60
        mov word [cs:gx2],118
        mov si,s_k2
        call .key
        mov word [cs:gx1],120
        mov word [cs:gx2],178
        mov si,s_k3
        call .key
        mov word [cs:gx1],180
        mov word [cs:gx2],239
        mov si,s_k4
.key:   call frame

        xor cx,cx
        push si
.kl:    cmp byte [cs:si],0
        je .kc
        inc si
        add cx,6
        jmp short .kl
.kc:    pop si
        mov ax,[cs:gx2]
        sub ax,[cs:gx1]
        sub ax,cx
        inc ax
        shr ax,1
        add ax,[cs:gx1]
        mov cx,ax
        mov dx,BY+2
        mov bx,[cs:gx2]
        jmp gtext
.msg:   mov word [cs:gx1],0
        mov word [cs:gx2],239
        call frame
        mov cx,3
        mov dx,BY+2
        mov bx,238
        jmp gtext
.ed:
        mov word [cs:gx1],120
        mov word [cs:gx2],178
        mov si,s_ok
        call .key
        mov word [cs:gx1],180
        mov word [cs:gx2],239
        mov si,s_k4
        call .key
        mov word [cs:gx1],0
        mov word [cs:gx2],118
        call frame
        call selok
        jz .x
        mov [cs:ebx_],bx
        mov cx,3
        mov dx,BY+2
        mov bx,118
        mov si,s_seqc
        call gtext
        mov bx,[cs:ebx_]
        xor ax,ax
        mov al,[cs:bx+1]
        push cx
        mov cl,2
        call fmtn
        pop cx
        mov bx,118
        call gtext
        add cx,6
        mov si,s_barc
        call gtext
        mov bx,[cs:ebx_]
        mov ax,[cs:bx+2]
        push cx
        mov cl,3
        call fmtn
        pop cx
        mov bx,118
        call gtext
        add cx,6
        mov si,s_repc
        call gtext
        mov bx,[cs:ebx_]
        xor ax,ax
        mov al,[cs:bx+4]
        push cx
        mov cl,2
        call fmtn
        pop cx
        mov bx,118
        call gtext

        mov ax,3+6*4
        mov cx,12
        cmp byte [cs:efld],0
        je .ef
        mov ax,3+6*9
        mov cx,18
        cmp byte [cs:efld],1
        je .ef
        mov ax,3+6*15
        mov cx,12
.ef:    dec ax
        mov [cs:gx1],ax
        add ax,cx
        mov [cs:gx2],ax
        mov word [cs:gy1],BY+1
        mov word [cs:gy2],62
        call xorrect
.x:     ret
ebx_:   dw 0

nvis:   push dx
        mov ax,240-X0
        xor dx,dx
        div word [cs:bpb]
        pop dx
        ret
fixview:
        mov al,[cs:cur]
        call contlen
        mov word [cs:bpb],52
        cmp ax,4
        jbe .z
        mov word [cs:bpb],26
.z:     push ax
        call nvis
        pop dx
        cmp dx,ax
        ja .big
        mov word [cs:vbar],1
        jmp short .rows
.big:   mov [cs:nv_],ax
        call selok
        jz .rows
        mov dx,[cs:bx+2]
        cmp dx,[cs:vbar]
        jb .set
        mov cx,[cs:vbar]
        add cx,[cs:nv_]
        cmp dx,cx
        jb .rows
        sub dx,[cs:nv_]
        inc dx
.set:   mov [cs:vbar],dx
.rows:
        mov al,[cs:nrows]
        sub al,NVR
        jae .r0
        xor al,al
.r0:    cmp [cs:vrow],al
        jbe .r1
        mov [cs:vrow],al
.r1:    call selok
        jz .x
        mov al,[cs:bx+1]
        call rowof
        cmp al,0FFh
        je .x
        cmp al,[cs:vrow]
        jae .r2
        mov [cs:vrow],al
        jmp short .x
.r2:    mov ah,[cs:vrow]
        add ah,NVR
        cmp al,ah
        jb .x
        sub al,NVR-1
        mov [cs:vrow],al
.x:     ret

nv_:    dw 0

nowview:
        call songc
        cmp al,[cs:cur]
        jne .no
        call nowbar
        cmp ax,[cs:vbar]
        jb .mv
        push ax
        call nvis
        add ax,[cs:vbar]
        mov dx,ax
        pop ax
        cmp ax,dx
        jb .no
.mv:    mov [cs:vbar],ax
        stc
        ret
.no:    clc
        ret
