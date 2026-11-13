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
        jnz .r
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
        or cl,cl
.r:     retf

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
        push cs
        push s_oth
        call 0xB1B1:0x005B
        add sp,4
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
        push cs
        push s_ask
        call 0xB1B1:0x005B
        add sp,4
.loop:  push 1
        call 0xB060:0x035D
        add sp,2
        or ax,ax
        jnz .key
        call pack
        jmp short .loop
.key:   cmp ax,K_F1
        jne .ret
        call 0xC84C:0x02A7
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
.sc:    call unpack
        xor si,si
.l:     mov bl,[cs:v_f+si]
        mov bh,0
        imul bx,bx,11
        add bx,t_lab
        push cs
        push bx
        call 0xB1B1:0x005B
        add sp,4
        inc si
        cmp si,4
        jb .l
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
        push di
        push cx
        push es
        push ds
        pop es
        mov di,0x1591+55*30
        mov si,mbar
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

efxsk:  push cs
        push s_efx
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
        push cs
        push s_fxk
        call 0xB1B1:0x005B
        add sp,4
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
        jne .ret
        mov al,[cs:fxret]
        mov [cs:kq],al
        mov byte [cs:kqn],1
        mov byte [cs:kqi],0
        mov ax,0x4A
.ret:   pop di
        pop si
        ret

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

t_lab:  db '<MuteGrp> ',0
        db '<Assign>  ',0
        db '<Envelope>',0
        db '<Filter>  ',0
        db '<Sample>  ',0
        db '<EditSnd> ',0
        db '<Chop>    ',0
        db '<ChManual>',0
        db '<ChTrans> ',0
        db '<LazyChop>',0
        db '<BpmChop> ',0
        db '<Regions> ',0
        db '<Effects> ',0
        db '<TimeStr> ',0
        db '<Reverb>  ',0
        db '<EQ>      ',0
        db '<D-Filter>',0
        db '<Compress>',0
        db '<Mixer>   ',0
        db '<Faders>  ',0
        db '<FX Tempo>',0
        db '<Song>    ',0
        db '<StepEdit>',0
        db '<SeqEdit> ',0
        db '<TimCorr> ',0
        db '<Locate>  ',0
        db '<Erase>   ',0
        db '<Loop>    ',0
        db '<Disk>    ',0
        db '<Tempo>   ',0
        db '<Other>   ',0
        db '          ',0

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
s_oth:  db '<Init PAR><Rec 16 Chs> <Info>   <Ancyta>',0
s_ttl:  db 'Ancyta',0
l_ms:   db 'MAIN screen:',0
l_sc:   db 'Shortcuts on MAIN F1-F4:',0
l_f1:   db 'F1:',0
l_f2:   db 'F2:',0
l_f3:   db 'F3:',0
l_f4:   db 'F4:',0
s_hint: db '(NONE = the original soft key)',0
s_ask:  db '<Extra>',0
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
s_efx:  db '<FX=   > <Tempo>                        ',0
s_fxt:  db 'Delay tempo / presets',0
l_sy:   db 'Delay times from the tempo:',0
l_d1:   db 'D1:',0
l_d2:   db 'D2:',0
l_d3:   db 'D3:',0
s_fxh:  db '(OFF = the time in ms, Effects page)',0
l_pr:   db 'Preset:',0
s_fxk:  db '<Back>    <Apply>',0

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
