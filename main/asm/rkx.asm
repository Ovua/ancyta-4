        bits 16
        cpu 186
        org 0
        db 'RKX01',0
        jmp near getkey
        jmp near othlbl
        jmp near ancyta
        jmp near mainsk
        jmp near solosk
        jmp near mainkey
        jmp near poll
        jmp near ttlrr
        jmp near ttln
        jmp near trkbn
        jmp near nowbn
        jmp near cxy1
        jmp near cxy2
        jmp near rabn1
        jmp near rabn2
        jmp near pttl
        jmp near papshow
        jmp near ppedit
        jmp near mixbar
        jmp near efxsk
        jmp near efxkey
        jmp near mixkey
        jmp near fl1
        jmp near fl2
        jmp near fltsk
        jmp near gkret
        jmp near mixbar2
        jmp near rnone
        jmp near stkey

PAR     equ 0x8630
NSC     equ 32
K_PS    equ 0x4C
K_F1    equ 0x78
K_F2    equ 0x79
K_F3    equ 0x7A
K_F4    equ 0x75

getkey:
        call fxsync
        mov cl,[0xD6AB]
        or cl,cl
        jnz .k

        cmp byte [cs:kqn],0
        je .r
        push bx
        mov bl,[cs:kqi]
        mov bh,0
        mov cl,[cs:kq+bx]
        inc byte [cs:kqi]
        dec byte [cs:kqn]
        mov [0xD6AB],cl
        pop bx
.k:     or cl,cl
.r:     retf

gkret:  call navfix
        cmp cl,0x48
        jne .g
        cmp byte [0xD7CB],0x53
        jne .g
        pusha
        push es
        mov si,bp
        mov cx,5
.w:     cmp word [ss:si+4],0xCC81
        jne .w1
        cmp word [ss:si+2],0x0185
        je .w2
.w1:    mov si,[ss:si]
        loop .w
        pop es
        popa
        jmp short .g
.w2:
        push 1
        push word [0xFA65]
        push 0x0100
        call 0xCC81:0x07E1
        add sp,6
        pop es
        popa
        mov byte [cs:reloc],1
.g:     mov al,cl
        xor ah,ah
        les bx,[bp+6]
        retf

navfix: cmp byte [cs:navpg],0
        je .r0
        push ax
        mov al,[0x7D79]
        cmp cl,0x21
        jne .up
        or al,al
        jnz .d1
        mov ah,3
        jmp short .left
.d1:    cmp al,1
        jne .d2
        mov ah,2
        jmp short .left
.d2:    mov ah,5
        cmp byte [cs:navpg],1
        je .d3
        mov ah,8
        cmp al,ah
        jb .e
        cmp al,9
        ja .e
        jmp short .d4
.d3:    cmp al,ah
        jb .e
        add ah,2
        cmp al,ah
        ja .e
.d4:
        mov ah,2
        jmp short .left
.up:    cmp cl,0x5E
        jne .e
        cmp al,2
        jb .u1
        cmp al,4
        ja .e
        mov ah,1
        jmp short .left
.u1:    cmp al,1
        jne .e
        mov ah,6
        cmp byte [cs:navpg],1
        je .left
        mov ah,9
.left:  mov [0x7D79],ah
        mov cl,0x3C
.e:     pop ax
.r0:    ret

fl1:    mov byte [cs:navpg],1
.l:     push 0x82
        call 0xB060:0x035D
        add sp,2
        cmp ax,0x79
        jne .r
        call freset
        jmp short .l
.r:     mov byte [cs:navpg],0
        retf
fl2:    mov byte [cs:navpg],2
        push 0x82
        call 0xB060:0x035D
        add sp,2
        mov byte [cs:navpg],0
        retf

freset: push si
        push di
        push es
        mov ax,0x11DF
        mov es,ax
        mov cl,[es:0x12]
        sub cl,98
        xor si,si
.p:     mov al,[cs:frel+si]
        cbw
        mov di,ax
        sub di,0x30A
        mov dl,[cs:fdefv+si]
        mov ch,1
        or cl,cl
        jg .g
        les bx,[0xE5F9]
        mov al,[bp-3]
        mov ah,0x18
        mul ah
        add bx,ax
        add bx,di
        mov [es:bx],dl
        jmp short .n
.g:     push cx
        call wgroup
        pop cx
.n:     mov al,[cs:fdefv+si]
        push di
        mov bl,[cs:floc+si]
        mov bh,0
        mov di,bp
        sub di,bx
        mov [ss:di],al
        pop di
        inc si
        cmp si,6
        jb .p
        mov si,2
.f:     push si
        call 0xB060:0x0AD9
        add sp,2
        inc si
        cmp si,8
        jb .f
        pop es
        pop di
        pop si
        ret

frel:   db 0x0E, 0x16, 0x0F, 0x10, 0x11, 0x12
fdefv:  db 100, 0, 0, 0, 0, 0
floc:   db 4, 5, 6, 7, 8, 9

fltsk:  push si
        mov si,sk_flt
        call skline
        pop si
        retf

skline: push di
        push es
        push cs
        pop es
        mov di,skbuf
        mov cx,40
        mov al,' '
        rep stosb
        mov byte [cs:skbuf+40],0
        mov word [cs:skend],skbuf
        mov byte [cs:skgap],0
        xor bx,bx
        mov dx,-1
.t:     push si
        mov si,[cs:si+bx]
        or si,si
        jz .t3
.t1:    cmp byte [cs:si],0
        je .t2
        inc si
        inc dx
        jmp short .t1
.t2:    inc dx
.t3:    pop si
        add bx,2
        cmp bx,8
        jb .t
        cmp dx,40
        jg .t4
        mov byte [cs:skgap],1
.t4:    xor bx,bx
.k:     push si
        mov si,[cs:si+bx]
        or si,si
        jz .n
        push si
        xor cx,cx
.len:   cmp byte [cs:si],0
        je .l2
        inc si
        inc cx
        jmp short .len
.l2:    pop si
        mov al,[cs:skc+bx]
        mov ah,0
        mov dx,cx
        shr dx,1
        sub ax,dx
        jns .c1
        xor ax,ax
.c1:    mov dx,40
        sub dx,cx
        cmp ax,dx
        jbe .c2
        mov ax,dx
.c2:    mov di,skbuf
        add di,ax
        mov dx,[cs:skend]
        cmp dx,skbuf
        je .c5
        add dl,[cs:skgap]
        adc dh,0
.c5:    cmp di,dx
        jae .c6
        mov di,dx
.c6:    mov dx,skbuf+40
        sub dx,cx
        cmp di,dx
        jbe .c7
        mov di,dx
.c7:    cmp di,[cs:skend]
        jae .c3
        mov di,[cs:skend]
.c3:    mov dx,skbuf+40
        sub dx,di
        cmp cx,dx
        jbe .c4
        mov cx,dx
.c4:    rep cs movsb
        mov [cs:skend],di
.n:     pop si
        add bx,2
        cmp bx,8
        jb .k
        push cs
        push skbuf
        call 0xB1B1:0x005B
        add sp,4
        pop es
        pop di
        ret
skend:  dw 0
skgap:  db 0
skc:    dw 5, 15, 25, 35
skp:    dw 0,0,0,0
sk_oth: dw k_ip, k_r16, k_inf, k_anc
sk_efx: dw 0, k_tmp, 0, 0
sk_anc: dw k_ext, 0, 0, 0
sk_fx:  dw k_bck, k_apl, 0, 0
sk_flt: dw k_ply, k_rst, 0, 0
k_ip:   db '<Init PAR>',0
k_r16:  db '<Rec 16 Chs>',0
k_inf:  db '<Info>',0
k_anc:  db '<Ancyta>',0
k_fx:   db '<FX=   >',0
k_tmp:  db '<Tempo>',0
k_ext:  db '<Extra>',0
k_bck:  db '<Back>',0
k_apl:  db '<Apply>',0
k_ply:  db '<Play>',0
k_rst:  db '<Reset>',0
skbuf:  times 41 db 0

poll:   call fxsync
        cmp byte [0xD6AB],0
        jne .r
        cmp byte [cs:kqn],0
        je .r
        push ax
        push bx
        mov bl,[cs:kqi]
        mov bh,0
        mov al,[cs:kq+bx]
        inc byte [cs:kqi]
        dec byte [cs:kqn]
        mov [0xD6AB],al
        pop bx
        pop ax
        cmp byte [0xD6AB],0
.r:     retf

othlbl:
        push si
        mov si,sk_oth
        call skline
        pop si
        retf

unpack:
        mov al,[PAR]
        mov ah,al
        and al,1
        mov [cs:v_sc],al
        shr ah,1
        and ah,1
        mov [cs:v_ms],ah
        xor bx,bx
.u:     push bx
        shr bx,1
        mov al,[PAR+1+bx]
        pop bx
        test bl,1
        jz .lo
        shr al,4
.lo:    and al,15
        mov cl,bl
        add cl,4
        mov ah,[PAR]
        shr ah,cl
        and ah,1
        shl ah,4
        or al,ah
        add al,[cs:fdef+bx]
        and al,NSC-1
        mov [cs:v_f+bx],al
        inc bx
        cmp bx,4
        jb .u
        ret

pack:
        mov al,[PAR]
        and al,0x0C
        or al,[cs:v_sc]
        mov ah,[cs:v_ms]
        shl ah,1
        or al,ah
        xor bx,bx
.p:     mov ah,[cs:v_f+bx]
        sub ah,[cs:fdef+bx]
        and ah,NSC-1
        test ah,16
        jz .p1
        mov cl,bl
        add cl,4
        mov ch,1
        shl ch,cl
        or al,ch
.p1:    inc bx
        cmp bx,4
        jb .p
        mov [PAR],al
        xor bx,bx
.q:     mov al,[cs:v_f+bx]
        sub al,[cs:fdef+bx]
        and al,15
        mov ah,[cs:v_f+bx+1]
        sub ah,[cs:fdef+bx+1]
        and ah,15
        shl ah,4
        or al,ah
        push bx
        shr bx,1
        mov [PAR+1+bx],al
        pop bx
        add bx,2
        cmp bx,4
        jb .q
        ret

ancyta:
        push si
        push di
        call unpack
.draw:  push cs
        push s_ttl
        call 0xB509:0x2289
        add sp,4
        push 0
        push 1
        call 0xB1B1:0x0026
        add sp,4
        push 8
        push cs
        push t_ms
        push cs
        push v_ms
        push cs
        push l_ms
        call 0xB354:0x01C6
        add sp,14
        push 0
        push 2
        call 0xB1B1:0x0026
        add sp,4
        push 3
        push cs
        push t_off
        push cs
        push v_sc
        push cs
        push l_sc
        call 0xB354:0x01C6
        add sp,14
        xor si,si
.fk:    mov ax,si
        shr ax,1
        add ax,3
        mov bx,si
        and bx,1
        imul bx,bx,20
        push bx
        push ax
        call 0xB1B1:0x0026
        add sp,4
        push 10
        push cs
        push t_sc
        push cs
        lea ax,[v_f+si]
        push ax
        push cs
        mov ax,si
        imul ax,ax,4
        add ax,l_f1
        push ax
        call 0xB354:0x01C6
        add sp,14
        inc si
        cmp si,4
        jb .fk
        push 0
        push 5
        call 0xB1B1:0x0026
        add sp,4
        push cs
        push s_hint
        call 0xB1B1:0x005B
        add sp,4
        push 0
        push 6
        call 0xB1B1:0x0026
        add sp,4
        call 0xB77C:0x20C5
        push 0
        push 7
        call 0xB1B1:0x0026
        add sp,4
        push si
        mov si,sk_anc
        call skline
        pop si
.loop:  push 1
        call 0xB060:0x035D
        add sp,2
        or ax,ax
        jnz .key
        call pack
        jmp short .loop
.key:   cmp ax,K_F1
        jne .k2
        call 0xC84C:0x02A7
        jmp short .ret
.k2:    call okkey
        jnz .loop
.ret:   pop di
        pop si
        retf

mainsk:
        test byte [PAR],1
        jnz .sc
        push ds
        push 0x4DD2
        call 0xB1B1:0x005B
        add sp,4
        retf
.sc:    push si
        call unpack
        xor si,si
.l:     mov bl,[cs:v_f+si]
        mov bh,0
        shl bx,1
        mov ax,[cs:t_labp+bx]
        mov bx,si
        shl bx,1
        mov [cs:skp+bx],ax
        inc si
        cmp si,4
        jb .l
        mov si,skp
        call skline
        pop si
        retf

solosk:
        test byte [PAR],1
        jz .orig
        add sp,4
        retf
.orig:  pop word [cs:sret]
        pop word [cs:sret+2]
        push 0x12
        push 7
        call 0xB1B1:0x0026
        push word [cs:sret+2]
        push word [cs:sret]
        retf

mainkey:
        test byte [PAR],1
        jz .orig
        xor bx,bx
.f:     mov al,[cs:fkeys+bx]
        mov ah,0
        cmp ax,si
        je .hit
        inc bx
        cmp bx,4
        jb .f
        jmp short .orig
.hit:   push bx
        call unpack
        pop bx
        mov bl,[cs:v_f+bx]
        mov bh,0
        cmp bl,NSC-1
        je .orig
        shl bx,3
        add bx,seq0
        mov al,[cs:bx]
        mov ah,0
        mov si,ax
        push di
        xor di,di
        cmp al,K_PS
        jne .qc
        cmp byte [cs:bx+1],'6'
        jne .qc
        call nsnd
        jnz .qc
        mov byte [cs:kq],'6'
        inc di
        jmp short .qd
.qc:    mov al,[cs:bx+di+1]
        or al,al
        jz .qd
        mov [cs:kq+di],al
        inc di
        cmp di,7
        jb .qc
.qd:    mov byte [cs:kqi],0
        mov ax,di
        mov [cs:kqn],al
        pop di
.orig:  mov bx,si
        cmp bx,0x65
        retf

nsnd:   push es
        push bx
        push cx
        mov ax,0xA2AE
        mov es,ax
        mov bx,0x4800
        mov cx,128
.n:     cmp byte [es:bx],0
        jne .y
        add bx,0x24
        loop .n
        xor ax,ax
        jmp short .e
.y:     or ax,1
.e:     pop cx
        pop bx
        pop es
        ret

ttlrr:  test byte [PAR],2
        jz .o
        push cs
        push s_rr
        call 0xB1B1:0x005B
        jmp short .r
.o:     push ds
        push 0x4E9A
        call 0xEBFF:0x0000
.r:     add sp,4
        jmp short keep2
ttln:   test byte [PAR],2
        jz .o
        push cs
        push s_dash
        call 0xB1B1:0x005B
        jmp short .r
.o:     push ds
        push 0x4EB5
        call 0xEBFF:0x0000
.r:     add sp,4
        jmp short keep2
trkbn:  test byte [PAR],2
        jz .o
        push cs
        push s_dash
        call 0xB1B1:0x005B
        jmp short .r
.o:     push ds
        push 0x4D9F
        call 0xEBFF:0x0000
.r:     add sp,4
        jmp short keep2
nowbn:  test byte [PAR],2
        jz .o
        cmp byte [0xD7CB],0x4D
        jne .o
        push cs
        push s_now
        jmp short .r
.o:     push ds
        push 0x4E36
.r:     call 0xB1B1:0x005B
        add sp,4

keep2:  pop word [cs:sret]
        pop word [cs:sret+2]
        push ax
        push ax
        push word [cs:sret+2]
        push word [cs:sret]
        retf

cxy1:   mov al,10
        mov ah,4
        jmp short cxy
cxy2:   mov al,0x15
        mov ah,29
cxy:    pop word [cs:sret]
        pop word [cs:sret+2]
        test byte [PAR],2
        jz .c
        cmp byte [0xD7CB],0x4D
        jne .c
        mov al,ah
.c:     cbw
        push ax
        push 6
        call 0xB1B1:0x0026
        push word [cs:sret+2]
        push word [cs:sret]
        retf

rabn1:  mov si,0x39BF
        test byte [PAR],2
        jz rab
        push cs
        push s_ra1
        jmp short rabp
rabn2:  mov si,0x39DE
        test byte [PAR],2
        jz rab
        push cs
        push s_ra2
rabp:   call 0xB1B1:0x005B
        add sp,4
        jmp short rabe
rab:    push 0x7000
        push si
        call 0xB1B1:0x005B
        add sp,4
rabe:   push ax
        mov ax,0x6FF8
        mov es,ax
        pop ax
        retf

pttl:   mov al,[0xE60E]
        inc al
        mov [bp-2],al
        push 8
        push 0x18
        push 1
        push 2
        push ss
        lea ax,[bp-2]
        push ax
        push cs
        push s_ppt
        call 0xB354:0x03B1
        add sp,16
        mov al,[0xD6AD]
        mov [bp-3],al
        mov [cs:apv2],al
        push 29
        push 0
        call 0xB1B1:0x0026
        add sp,4
        push cs
        push s_ppe
        call 0xB1B1:0x005B
        add sp,4
        push 0
        push 5
        call 0xB1B1:0x0026
        add sp,4
        push 0x18
        push 104
        push 35
        push 2
        push cs
        push apv2
        push cs
        push s_apl
        call 0xB354:0x03B1
        add sp,16
        call apsh2
        retf
papshow:
        call apsh2
        retf
apsh2:  mov al,[cs:apv2]
        cmp al,98
        ja .txt
        mov [bp-3],al
        push 11
        push 5
        cbw
        push ax
        call 0xB77C:0x1FDB
        add sp,6
        push 15
        push 5
        call 0xB1B1:0x0026
        add sp,4
        push cs
        push s_sp2
        jmp short .pr
.txt:   cmp al,102
        ja .t2
        push ax
        sub al,99
        shl al,4
        cbw
        push ax
        call 0xD9F2:0x000C
        add sp,2
        cmp ax,35
        jb .t1
        cmp ax,98
        ja .t1
        mov [bp-3],al
.t1:    pop ax
.t2:    push ax
        push 9
        push 5
        call 0xB1B1:0x0026
        add sp,4
        pop ax
        sub al,99
        mov ah,9
        mul ah
        add ax,s_tx
        push cs
        push ax
.pr:    call 0xB1B1:0x005B
        add sp,4
        ret

ppedit: add sp,4
        push bx
        cmp bx,4
        jb .go
        cmp bx,18
        ja .go
        mov cl,[cs:apv2]
        sub cl,98
        jbe .go
        push si
        push di
        mov si,bx
        sub si,4
        shl si,1
        mov al,[cs:ppf+si+1]
        cbw
        mov di,bp
        sub di,ax
        mov dx,[ss:di]
        mov ch,[cs:ppf+si+2]
        mov al,[cs:ppf+si]
        cbw
        mov di,ax
        sub di,0x30A
        call wgroup
        pop di
        pop si
        pop bx
        push 0xC887
        push 0x0E97
        retf
.go:    pop bx
        push 0xC887
        mov ax,0xC887
        mov es,ax
        push word [es:bx+0x0EDB]
        retf

wgroup: cmp cl,6
        je .allp
        les bx,[0xE5F9]
        cmp cl,5
        jne .bank
        call w64
        ret
.bank:  push si
        mov al,cl
        dec al
        shl al,4
        cbw
        mov si,ax
.bk:    push cx
        push dx
        push es
        push bx
        push si
        call 0xD9F2:0x000C
        add sp,2
        pop bx
        pop es
        pop dx
        pop cx
        cmp ax,35
        jb .bn
        cmp ax,98
        ja .bn
        imul ax,ax,0x18
        add ax,di
        push bx
        add bx,ax
        call wone
        pop bx
.bn:    inc si
        test si,15
        jnz .bk
        pop si
        ret
.allp:  push si
        xor si,si
.pl:    push cx
        push dx
        push si
        call 0xDA04:0x002B
        add sp,2
        mov bx,ax
        mov es,dx
        or ax,dx
        pop dx
        pop cx
        jz .e
        call w64
        inc si
        cmp si,24
        jb .pl
.e:     pop si
        ret
w64:    push bx
        push cx
        add bx,di
        add bx,35*0x18
        mov ah,64
.l:     call wone
        add bx,0x18
        dec ah
        jnz .l
        pop cx
        pop bx
        ret
wone:   cmp ch,2
        je .w
        mov [es:bx],dl
        ret
.w:     mov [es:bx],dx
        ret

mixbar: dec word [0xF816]
        push si
        mov si,mbar
        jmp short mixb
mixbar2:dec word [0xF816]
        push si
        mov si,mbar2
mixb:   push di
        push cx
        push es
        push ds
        pop es
        mov di,0x1591+55*30
        mov cx,9*30/2
        rep cs movsw
        pop es
        pop cx
        pop di
        pop si
        retf

P_DL    equ 0x8633
P_SY    equ 0x8635

fxsync: test byte [P_SY],0x10
        jz .r0
        push ax
        push bx
        push cx
        push dx
        push si
        push di
        push es
        call tempo
        mov si,ax
        call 0xC4C8:0x1D83
        cmp si,[cs:ltmp]
        jne .ch
        cmp ax,[cs:lptr]
        jne .ch
        cmp dx,[cs:lptr+2]
        je .r
.ch:    mov [cs:ltmp],si
        mov [cs:lptr],ax
        mov [cs:lptr+2],dx
        call dtimes
.r:     pop es
        pop di
        pop si
        pop dx
        pop cx
        pop bx
        pop ax
.r0:    ret

tempo:  mov ax,[0xD7FD]
        mul word [0xD83E]
        shl ax,1
        rcl dx,1
        shl ax,1
        rcl dx,1
        shl ax,1
        rcl dx,1
        shl ax,1
        rcl dx,1
        shl ax,1
        adc dx,0
        cmp dx,3000
        jbe .a
        mov dx,3000
.a:     cmp dx,300
        jae .b
        mov dx,300
.b:     mov ax,dx
        ret

dtimes: mov es,dx
        mov di,ax
        xor bx,bx
        xor cx,cx
.d:     call dnote
        or al,al
        jz .n
        push bx
        mov bl,al
        mov bh,0
        mov ax,[cs:nfac+bx]
        mov ah,0
        pop bx
        push dx
        mov dx,12500
        mul dx
        div si
        pop dx
        cmp ax,1486
        jbe .c1
        mov ax,1486
.c1:    or ax,ax
        jnz .c2
        inc ax
.c2:    push bx
        shl bx,1
        cmp [es:di+8+bx],ax
        je .s
        mov [es:di+8+bx],ax
        mov cl,1
.s:     pop bx
.n:     inc bx
        cmp bx,3
        jb .d
        or cl,cl
        jz .e
        cmp byte [es:di],0
        je .e
        push es
        push di
        call 0xC4C8:0x1C57
        add sp,4
.e:     ret

dnote:  cmp bx,2
        je .3
        mov al,[P_DL]
        or bx,bx
        jz .l
        shr al,4
.l:     and al,15
        ret
.3:     mov al,[P_SY]
        and al,15
        ret

efxsk:  push si
        mov si,sk_efx
        call skline
        pop si
        push 0
        push 7
        call 0xB1B1:0x0026
        add sp,4
        push cs
        push k_fx
        call 0xB1B1:0x005B
        add sp,4
        retf

efxkey: cmp ax,0x78
        je .f1
        cmp ax,0x79
        jne .x
        mov byte [cs:fxret],'5'
        call fxpage
        mov dl,al
.x:     add sp,4
        push 0xC4C8
        push 0x1FA2
.f1:    retf

mixkey: cmp ax,0x78
        jne .n
        mov ax,0x0172
        jmp short .j
.n:     cmp ax,0x79
        je .fx
        mov ax,0x03A9
.j:     add sp,4
        push 0xC4C8
        push ax
        retf
.fx:    call 0xC4C8:0x0409
        mov byte [cs:fxret],'1'
        call fxpage
        mov ah,0
        mov [bp-6],ax
        mov word [bp-8],1
        mov ax,0x03C9
        jmp short .j

fxpage: push si
        push di
.draw:  mov al,[P_SY]
        shr al,4
        and al,1
        mov [cs:v_sy],al
        xor bx,bx
.u:     call dnote
        mov [cs:v_dl+bx],al
        inc bx
        cmp bx,3
        jb .u
        push cs
        push s_fxt
        call 0xB509:0x2289
        add sp,4
        push 0
        push 1
        call 0xB1B1:0x0026
        add sp,4
        push 3
        push cs
        push t_off
        push cs
        push v_sy
        push cs
        push l_sy
        call 0xB354:0x01C6
        add sp,14
        xor si,si
.fd:    mov ax,si
        imul ax,ax,13
        push ax
        push 2
        call 0xB1B1:0x0026
        add sp,4
        push 5
        push cs
        push t_nt
        push cs
        lea ax,[v_dl+si]
        push ax
        push cs
        mov ax,si
        imul ax,ax,4
        add ax,l_d1
        push ax
        call 0xB354:0x01C6
        add sp,14
        inc si
        cmp si,3
        jb .fd
        push 0
        push 3
        call 0xB1B1:0x0026
        add sp,4
        push cs
        push s_fxh
        call 0xB1B1:0x005B
        add sp,4
        push 0
        push 5
        call 0xB1B1:0x0026
        add sp,4
        push 9
        push cs
        push t_pr
        push cs
        push v_pr
        push cs
        push l_pr
        call 0xB354:0x01C6
        add sp,14
        push 0
        push 6
        call 0xB1B1:0x0026
        add sp,4
        call 0xB77C:0x20C5
        push 0
        push 7
        call 0xB1B1:0x0026
        add sp,4
        push si
        mov si,sk_fx
        call skline
        pop si
.loop:  push 2
        call 0xB060:0x035D
        add sp,2
        or ax,ax
        jnz .key
        call fxsave
        jmp short .loop
.key:   cmp ax,0x79
        jne .k1
        call preset
        jmp .draw
.k1:    cmp ax,0x78
        jne .k2
        mov al,[cs:fxret]
        mov [cs:kq],al
        mov byte [cs:kqn],1
        mov byte [cs:kqi],0
        mov ax,0x4A
        jmp short .ret
.k2:    call okkey
        jnz .loop
.ret:   pop di
        pop si
        ret

reloc:  db 0
rnone:  retf

stkey:  cmp byte [cs:reloc],0
        je .k
        mov byte [cs:reloc],0
        mov ax,0x53
.k:     mov [bp-2],ax
        or ax,ax
        retf

okkey:  push di
        push cx
        push es
        push cs
        pop es
        mov di,t_okk
        mov cx,t_okkn
        cld
        repne scasb
        pop es
        pop cx
        pop di
        jne .x
        or ah,ah
.x:     ret
t_okk:  db 0x01,0x20,0x2F,0x41,0x42,0x45,0x46,0x47,0x4A,0x4B,0x4C,0x4D,0x4F
        db 0x52,0x53,0x55,0x62,0x69,0x6C,0x73,0x74
t_okkn  equ $-t_okk

fxsave: mov al,[cs:v_dl+1]
        shl al,4
        or al,[cs:v_dl]
        mov [P_DL],al
        mov al,[P_SY]
        and al,0xE0
        or al,[cs:v_dl+2]
        cmp byte [cs:v_sy],0
        je .s
        or al,0x10
.s:     mov [P_SY],al
        mov word [cs:ltmp],0
        ret

preset: push es
        call 0xC4C8:0x1D83
        mov es,dx
        mov di,ax
        mov bl,[cs:v_pr]
        mov bh,0
        imul si,bx,24
        add si,prs
        xor bx,bx
        mov byte [cs:v_sy],0
.p:     mov al,[cs:si]
        mov [es:di+2+bx],al
        mov al,[cs:si+1]
        mov [es:di+5+bx],al
        mov ax,[cs:si+2]
        push bx
        shl bx,1
        mov [es:di+8+bx],ax
        pop bx
        mov al,[cs:si+4]
        mov [es:di+0x14+bx],al
        mov al,[cs:si+5]
        mov [cs:v_dl+bx],al
        or al,al
        jz .q
        mov byte [cs:v_sy],1
.q:     add si,8
        inc bx
        cmp bx,3
        jb .p
        cmp byte [cs:v_pr],0
        je .off
        mov byte [es:di],1
        push es
        push di
        call 0xC4C8:0x1C57
        add sp,4
        jmp short .sv
.off:   mov byte [es:di],0
        push es
        push di
        call 0xC4C8:0x1C57
        add sp,4
.sv:    pop es
        call fxsave
        ret

fkeys:  db K_F1,K_F2,K_F3,K_F4
fdef:   db 0,6,1,28
sret:   dw 0,0
kq:     times 8 db 0
kqn:    db 0
kqi:    db 0
v_sc:   db 0
v_ms:   db 0
apv2:   db 35
v_sy:   db 0
v_dl:   db 0,0,0
v_pr:   db 1
fxret:  db '5'
navpg:  db 0
ltmp:   dw 0
lptr:   dw 0,0
v_f:    db 0,0,0,0

seq0:     db 0x4C,0x32,0x79,0x00,0x00,0x00,0x00,0x00
        db 0x4C,0x31,0x00,0x00,0x00,0x00,0x00,0x00
        db 0x4C,0x32,0x00,0x00,0x00,0x00,0x00,0x00
        db 0x4C,0x33,0x00,0x00,0x00,0x00,0x00,0x00
        db 0x4C,0x35,0x00,0x00,0x00,0x00,0x00,0x00
        db 0x4C,0x36,0x00,0x00,0x00,0x00,0x00,0x00
        db 0x4C,0x36,0x75,0x33,0x00,0x00,0x00,0x00
        db 0x4C,0x36,0x75,0x33,0x31,0x00,0x00,0x00
        db 0x4C,0x36,0x75,0x33,0x32,0x00,0x00,0x00
        db 0x4C,0x36,0x75,0x33,0x33,0x00,0x00,0x00
        db 0x4C,0x36,0x75,0x33,0x34,0x00,0x00,0x00
        db 0x4C,0x36,0x75,0x33,0x35,0x00,0x00,0x00
        db 0x4C,0x36,0x75,0x34,0x00,0x00,0x00,0x00
        db 0x4C,0x36,0x75,0x34,0x31,0x00,0x00,0x00
        db 0x4C,0x36,0x75,0x34,0x38,0x00,0x00,0x00
        db 0x4C,0x36,0x75,0x34,0x39,0x00,0x00,0x00
        db 0x4C,0x36,0x75,0x34,0x37,0x00,0x00,0x00
        db 0x4C,0x36,0x75,0x34,0x36,0x00,0x00,0x00
        db 0x4A,0x00,0x00,0x00,0x00,0x00,0x00,0x00
        db 0x4A,0x31,0x00,0x00,0x00,0x00,0x00,0x00
        db 0x4A,0x35,0x79,0x00,0x00,0x00,0x00,0x00
        db 0x47,0x00,0x00,0x00,0x00,0x00,0x00,0x00
        db 0x53,0x00,0x00,0x00,0x00,0x00,0x00,0x00
        db 0x55,0x00,0x00,0x00,0x00,0x00,0x00,0x00
        db 0x52,0x00,0x00,0x00,0x00,0x00,0x00,0x00
        db 0x2F,0x00,0x00,0x00,0x00,0x00,0x00,0x00
        db 0x45,0x00,0x00,0x00,0x00,0x00,0x00,0x00
        db 0x6C,0x00,0x00,0x00,0x00,0x00,0x00,0x00
        db 0x46,0x00,0x00,0x00,0x00,0x00,0x00,0x00
        db 0x4B,0x00,0x00,0x00,0x00,0x00,0x00,0x00
        db 0x4F,0x00,0x00,0x00,0x00,0x00,0x00,0x00
        db 0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00

t_labp: dw l0
        dw l1
        dw l2
        dw l3
        dw l4
        dw l5
        dw l6
        dw l7
        dw l8
        dw l9
        dw l10
        dw l11
        dw l12
        dw l13
        dw l14
        dw l15
        dw l16
        dw l17
        dw l18
        dw l19
        dw l20
        dw l21
        dw l22
        dw l23
        dw l24
        dw l25
        dw l26
        dw l27
        dw l28
        dw l29
        dw l30
        dw l31
l0:    db '<MuteGrp>',0
l1:    db '<Assign>',0
l2:    db '<Envelope>',0
l3:    db '<Filter>',0
l4:    db '<Sample>',0
l5:    db '<EditSnd>',0
l6:    db '<Chop>',0
l7:    db '<ChManual>',0
l8:    db '<ChTrans>',0
l9:    db '<LazyChop>',0
l10:   db '<BpmChop>',0
l11:   db '<Regions>',0
l12:   db '<Effects>',0
l13:   db '<TimeStr>',0
l14:   db '<Reverb>',0
l15:   db '<EQ>',0
l16:   db '<D-Filter>',0
l17:   db '<Compress>',0
l18:   db '<Mixer>',0
l19:   db '<Faders>',0
l20:   db '<FX Tempo>',0
l21:   db '<Song>',0
l22:   db '<StepEdit>',0
l23:   db '<SeqEdit>',0
l24:   db '<TimCorr>',0
l25:   db '<Locate>',0
l26:   db '<Erase>',0
l27:   db '<Loop>',0
l28:   db '<Disk>',0
l29:   db '<Tempo>',0
l30:   db '<Other>',0
l31:   db '',0

%macro FP 1
        dw %1, 0x15DF
%endmacro
t_ms:   FP c_org
        FP c_cln
        dd 0
c_org:  db 'ORIGINAL',0
c_cln:  db 'CLEAN',0
t_off:  FP c_off
        FP c_on
        dd 0
t_sc:   FP c0
        FP c1
        FP c2
        FP c3
        FP c4
        FP c5
        FP c6
        FP c7
        FP c8
        FP c9
        FP c10
        FP c11
        FP c12
        FP c13
        FP c14
        FP c15
        FP c16
        FP c17
        FP c18
        FP c19
        FP c20
        FP c21
        FP c22
        FP c23
        FP c24
        FP c25
        FP c26
        FP c27
        FP c28
        FP c29
        FP c30
        FP c31
        dd 0
c_off:  db 'OFF',0
c_on:   db 'ON',0
c0:    db 'MUTE GRP',0
c1:    db 'ASSIGN',0
c2:    db 'ENVELOPE',0
c3:    db 'FILTER',0
c4:    db 'SAMPLE',0
c5:    db 'EDIT SND',0
c6:    db 'CHOP',0
c7:    db 'CH MANUAL',0
c8:    db 'CH TRANS',0
c9:    db 'LAZY CHOP',0
c10:   db 'BPM CHOP',0
c11:   db 'REGIONS',0
c12:   db 'EFFECTS',0
c13:   db 'TIME STRCH',0
c14:   db 'REVERB',0
c15:   db 'EQ',0
c16:   db 'D-FILTER',0
c17:   db 'COMPRESSOR',0
c18:   db 'MIXER',0
c19:   db 'FADERS',0
c20:   db 'FX TEMPO',0
c21:   db 'SONG',0
c22:   db 'STEP EDIT',0
c23:   db 'SEQ EDIT',0
c24:   db 'TIMING COR',0
c25:   db 'LOCATE',0
c26:   db 'ERASE',0
c27:   db 'LOOP',0
c28:   db 'DISK',0
c29:   db 'TEMPO',0
c30:   db 'OTHER',0
c31:   db 'NONE',0
s_ttl:  db 'Ancyta',0
l_ms:   db 'MAIN screen:',0
l_sc:   db 'Shortcuts on MAIN F1-F4:',0
l_f1:   db 'F1:',0
l_f2:   db 'F2:',0
l_f3:   db 'F3:',0
l_f4:   db 'F4:',0
s_hint: db '(NONE = the original soft key)',0
s_dash: times 40 db '-'
        db 0
s_rr:   db '------------- Record ready -------------',0
s_now:  db 'Now:001.01.00                00:00:00:00',0
s_ra1:  db '-------------------- ',0
s_ra2:  db ' ---',0
s_ppt:  db '========== Pad params (Pgm:',0
s_ppe:  db ') =========',0
s_apl:  db 'Apply to:',0
s_sp2:  db '  ',0
s_tx:   db 'BANK A  ',0,'BANK B  ',0,'BANK C  ',0,'BANK D  ',0,'ALL PADS',0,'ALL PGMS',0
s_fxt:  db 'Delay tempo / presets',0
l_sy:   db 'Delay times from the tempo:',0
l_d1:   db 'D1:',0
l_d2:   db 'D2:',0
l_d3:   db 'D3:',0
s_fxh:  db '(OFF = the time in ms, Effects page)',0
l_pr:   db 'Preset:',0

nfac:   db 0, 6, 8, 12, 16, 18, 24, 32, 36, 48, 72, 96, 144, 192
t_nt:   FP n0
        FP n1
        FP n2
        FP n3
        FP n4
        FP n5
        FP n6
        FP n7
        FP n8
        FP n9
        FP n10
        FP n11
        FP n12
        FP n13
        dd 0
n0:     db 'OFF',0
n1:     db '1/32',0
n2:     db '1/16T',0
n3:     db '1/16',0
n4:     db '1/8T',0
n5:     db '1/16.',0
n6:     db '1/8',0
n7:     db '1/4T',0
n8:     db '1/8.',0
n9:     db '1/4',0
n10:    db '1/4.',0
n11:    db '1/2',0
n12:    db '1/2.',0
n13:    db '1/1',0
t_pr:   FP r0
        FP r1
        FP r2
        FP r3
        FP r4
        FP r5
        FP r6
        dd 0
r0:     db 'FX OFF',0
r1:     db 'SLAP',0
r2:     db 'ECHO 1/4',0
r3:     db 'DOTTED',0
r4:     db 'PING-PONG',0
r5:     db 'ROOM',0
r6:     db 'DOUBLER',0

%macro DL 5
        db %1, %2
        dw %3
        db %4, %5, 0, 0
%endmacro
prs:    DL 0,50,333,0,0
        DL 0,50,666,0,0
        DL 0,50,999,0,0
        DL 60,50,90,0,0
        DL 0,50,666,0,0
        DL 0,50,999,0,0
        DL 50,50,500,40,9
        DL 0,50,666,0,0
        DL 0,50,999,0,0
        DL 50,50,375,35,8
        DL 0,50,666,0,0
        DL 0,50,999,0,0
        DL 55,20,250,0,6
        DL 45,80,500,0,9
        DL 35,20,750,0,10
        DL 35,30,23,20,0
        DL 35,70,37,20,0
        DL 30,50,53,15,0
        DL 70,100,15,0,0
        DL 60,0,27,0,0
        DL 0,50,999,0,0

ppf:    db 0x0B,4,1,0, 0x14,5,1,0, 0x09,0x0E,2,0, 0x0C,6,1,0
        db 0x15,7,1,0, 0x06,8,1,0, 0x0D,9,1,0, 0x13,0x0A,1,0
mbar:   incbin 'mbar.bin'
mbar2:  incbin 'mbar2.bin'

        times 0x3800-($-$$) db 0
twin:   incbin 'winh.bin'
