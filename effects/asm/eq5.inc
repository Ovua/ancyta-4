NB      equ 4

bands:  dw 1,1,21,0,4
        dw 1,2,45,0,6
        dw 1,2,77,0,6
        dw 1,4,97,0,4
eqout:  dw 0
ebd:    dw 0
efld:   dw 0
EMIN:   dw 0,0,-12,0,0
EMAX:   dw 5,108,12,16,1
t_typ:  db 'LO CUT',0,0,0,'LO SHELF',0,'BELL',0,0,0,0,0,'NOTCH',0,0,0,0
        db 'HI SHELF',0,'HI CUT',0,0,0
s_on:   db 'ON',0
s_off:  db 'OFF',0
s_dash: db '--',0
s_outg: db 'OUTPUT GAIN',0
s_db:   db 'dB',0
k2buf:  db 'OUT '
k2v:    times 8 db 0
tbuf:   times 12 db 0
EFX:    dw 12,66,114,150,186
EFW:    dw 50,44,32,32,20

badr:   mov si,bx
        imul si,si,10
        add si,bands
        ret

eqpage: mov word [cs:msg],0
        mov word [cs:pct],-1
        mov byte [cs:dirty],1
        cmp word [bp-0x14],0
        jne .loop
        MSG s_nos
        call eqdraw
.sk:    call getkey
        jz .sk
        ret
.loop:  call eqdraw
.key:   call getkey
        jz .key
        cmp al,0x75
        jne .k1
        call 0xCFC6:0x0D93
        call freetmp
        ret
.k1:    mov word [cs:msg],0
        cmp al,0x80
        jb .k1p
        cmp al,0xBF
        jbe .pd
        cmp al,0xF3
        jne .k1p
.pd:    call 0xCFC6:0x0D93
        jmp short .pl
.k1p:   cmp al,0x7A
        jne .k2
        call 0xCFC6:0x0D75
        or ax,ax
        jz .pl
        call 0xCFC6:0x0D93
        jmp .loop
.pl:    call preview
        jmp .loop
.k2:    cmp al,0x78
        jne .k2b
        call process
        jmp .loop
.k2b:   cmp al,0x79
        jne .k3
        call fxkeep
        jc .kx
        jmp .loop
.kx:    ret
.k3:    cmp al,0x31
        jb .k4
        cmp al,0x35
        ja .k4
        sub al,0x31
        xor ah,ah
        mov [cs:ebd],ax
        jmp .loop
.k4:    mov bx,[cs:ebd]
        cmp al,0x5E
        jne .k5
        dec bx
        jns .bs
        mov bx,NB-1
        jmp short .bs
.k5:    cmp al,0x21
        jne .k6
        inc bx
        cmp bx,NB
        jb .bs
        xor bx,bx
.bs:    cmp bx,NB
        jb .b1
        xor bx,bx
.b1:    mov [cs:ebd],bx
        jmp .loop
.k6:    cmp al,0x3C
        jne .k7
        cmp bx,NB
        jae .tb
        cmp word [cs:efld],0
        je .key
        dec word [cs:efld]
        jmp .loop
.k7:    cmp al,0x3E
        jne .k8
        cmp bx,NB
        jae .tb
        cmp word [cs:efld],4
        je .key
        inc word [cs:efld]
        jmp .loop
.tb:    mov word [cs:ebd],0
        jmp .loop
.k8:    mov cx,1
        cmp al,0xF1
        je .chg
        cmp al,0x2B
        je .chg
        mov cx,-1
        cmp al,0xF2
        je .chg
        cmp al,0x2D
        je .chg
        jmp .key
.chg:   cmp bx,NB
        jb .cb
        mov ax,[cs:eqout]
        add ax,cx
        cmp ax,-12
        jl .key
        cmp ax,6
        jg .key
        mov [cs:eqout],ax
        jmp short .chd
.cb:    call badr
        mov bx,[cs:efld]
        cmp bx,2
        jne .c1
        mov ax,[cs:si+2]
        cmp ax,1
        je .c1
        cmp ax,2
        je .c1
        cmp ax,4
        jne .key
.c1:    shl bx,1
        mov di,bx
        cmp di,8
        jne .c2
        mov di,-2
.c2:    add si,di
        mov ax,[cs:si+2]
        add ax,cx
        cmp ax,[cs:EMIN+bx]
        jl .key
        cmp ax,[cs:EMAX+bx]
        jg .key
        mov [cs:si+2],ax
.chd:   mov byte [cs:dirty],1
        call tsdirty
        jmp .loop

gtxt:   push ax
        push cx
        mov cl,1
        call num
        push di
        push si
        mov di,tbuf
.c:     mov al,[cs:si]
        or al,al
        jz .d
        mov [cs:di],al
        inc si
        inc di
        jmp short .c
.d:     mov word [cs:di],'dB'
        mov byte [cs:di+2],0
        pop si
        pop di
        mov si,tbuf
        pop cx
        pop ax
        ret

F12:    dw 1920,2034,2155,2283,2419,2563,2715,2877,3048,3229,3421,3624
ftxt:   push ax
        push bx
        push cx
        push dx
        push di
        mov bl,12
        div bl
        mov cl,al
        mov bl,ah
        xor bh,bh
        shl bx,1
        mov ax,[cs:F12+bx]
        sub cl,6
        jb .rr
        shl ax,cl
        jmp short .hz
.rr:    neg cl
        mov dx,1
        dec cl
        shl dx,cl
        inc cl
        add ax,dx
        shr ax,cl
.hz:
        mov di,tbuf
        cmp ax,1000
        jae .k
        call .dec
        mov word [cs:di],'Hz'
        mov byte [cs:di+2],0
        jmp short .x
.k:     add ax,50
        xor dx,dx
        mov bx,100
        div bx
        xor dx,dx
        mov bx,10
        div bx
        push dx
        call .dec
        mov byte [cs:di],'.'
        pop ax
        add al,'0'
        mov [cs:di+1],al
        mov word [cs:di+2],'kH'
        mov word [cs:di+4],'z'
        jmp short .x
.dec:   push si
        xor cl,cl
        call num
.dc:    mov al,[cs:si]
        or al,al
        jz .de
        mov [cs:di],al
        inc si
        inc di
        jmp short .dc
.de:    pop si
        ret
.x:     mov si,tbuf
        pop di
        pop dx
        pop cx
        pop bx
        pop ax
        ret

qtxt:   push ax
        push bx
        push dx
        mov bx,ax
        mov al,[cs:QX+bx]
        xor ah,ah
        mov bl,10
        div bl
        mov si,tbuf
        mov byte [cs:si],'Q'
        inc si
        cmp al,10
        jb .o
        mov word [cs:si],'10'
        add si,2
        jmp short .e
.o:     add al,'0'
        mov [cs:si],al
        mov byte [cs:si+1],'.'
        add ah,'0'
        mov [cs:si+2],ah
        add si,3
.e:     mov byte [cs:si],0
        mov si,tbuf
        pop dx
        pop bx
        pop ax
        ret

rop:    db 0
rect:   pusha
.r:     push cx
        push bx
.p:     push cx
        mov cl,bl
        and cl,7
        mov ch,1
        shl ch,cl
        cmp dx,64
        jae .n
        cmp bx,240
        jae .n
        mov si,dx
        imul si,si,30
        mov di,bx
        shr di,3
        add si,di
        cmp byte [cs:rop],0
        je .c
        xor [ss:bp+si-0xC80],ch
        jmp short .n
.c:     not ch
        and [ss:bp+si-0xC80],ch
.n:     inc bx
        pop cx
        loop .p
        pop bx
        pop cx
        inc dx
        dec ax
        jnz .r
        popa
        ret

Y0      equ 31
YT      equ 9
YB      equ 53
ys:     times 120 db 0
eqdraw: call 0xF080:0xE6E3

        mov dx,Y0
        mov di,2
        call .hl
        mov dx,Y0-10
        mov di,6
        call .hl
        mov dx,Y0+10
        call .hl
        mov dx,Y0-21
        call .hl
        mov dx,Y0+21
        call .hl

        mov bx,56
        mov si,s_100
        call .vl
        mov bx,134
        mov si,s_1k
        call .vl
        mov bx,214
        mov si,s_10k
        call .vl

        xor si,si
.pt:    call edb
        imul ax,ax,7
        sar ax,6
        neg ax
        add ax,Y0
        cmp ax,YT
        jge .c1
        mov ax,YT
.c1:    cmp ax,YB
        jle .c2
        mov ax,YB
.c2:    mov [cs:ys+si],al
        mov bx,si
        shl bx,1
        mov dx,ax
        or si,si
        jz .d
        mov cl,[cs:ys+si-1]
        xor ch,ch
.v:     call pset
        cmp dx,cx
        je .d
        jl .up
        dec dx
        jmp short .v
.up:    inc dx
        jmp short .v
.d:     mov dx,ax
        call pset
        inc bx
        call pset
        inc si
        cmp si,120
        jb .pt

        xor bx,bx
.nd:    cmp bx,[cs:ebd]
        je .nn
        call node
.nn:    inc bx
        cmp bx,NB
        jb .nd
        mov bx,[cs:ebd]
        cmp bx,NB
        jae .tl
        call node
.tl:
        mov si,s_eq
        cmp word [cs:msg],0
        je .bl
        xor bx,bx
        xor dx,dx
        call txt
        mov bx,30
        mov si,[cs:msg]
        call txt
        mov ax,[cs:pct]
        or ax,ax
        js .sk
        xor cl,cl
        call num
        call txt
        mov al,'%'
        call 0xF080:0xE6E7
        jmp .sk
.bl:    mov bx,[cs:ebd]
        cmp bx,NB
        jb .b
        xor bx,bx
        xor dx,dx
        mov si,s_outg
        call txt
        mov bx,84
        mov ax,[cs:eqout]
        call gtxt
        call txt
        mov bx,83
        mov cx,32
        jmp .iv
.b:     call badr
        mov di,si
        xor dx,dx
        mov al,bl
        add al,'1'
        xor bx,bx
        call 0xF080:0xE6E7
        mov ax,[cs:di+2]
        imul si,ax,9
        add si,t_typ
        mov bx,[cs:EFX]
        call txt
        mov ax,[cs:di+4]
        call ftxt
        mov bx,[cs:EFX+2]
        call txt
        mov si,s_dash
        mov ax,[cs:di+2]
        cmp ax,1
        je .g
        cmp ax,2
        je .g
        cmp ax,4
        jne .g1
.g:     mov ax,[cs:di+6]
        call gtxt
.g1:    mov bx,[cs:EFX+4]
        call txt
        mov ax,[cs:di+8]
        call qtxt
        mov bx,[cs:EFX+6]
        call txt
        mov si,s_on
        cmp word [cs:di],0
        jne .o
        mov si,s_off
.o:     mov bx,[cs:EFX+8]
        call txt
        mov si,[cs:efld]
        shl si,1
        mov bx,[cs:EFX+si]
        dec bx
        mov cx,[cs:EFW+si]
.iv:    xor dx,dx
        mov ax,8
        mov byte [cs:rop],1
        call rect
.sk:
        mov ax,[cs:eqout]
        call gtxt
        push ds
        push es
        push cs
        pop es
        push cs
        pop ds
        mov di,k2v
        mov cx,8
        cld
        rep movsb
        pop es
        pop ds
        xor bx,bx
.s1:    push bx
        mov dx,0x37
        mov cx,60
        mov di,9
        call 0xF080:0xE6EF
        push dx
        mov ax,bx
        xor dx,dx
        mov si,30
        div si
        mov si,ax
        mov si,[cs:SKT+si]
        cmp si,k2buf
        jne .s2
        cmp word [cs:tslot],-1
        je .s2
        mov si,s_k2k
.s2:    pop dx
        add bx,3
        inc dx
        call txt
        pop bx
        add bx,60
        cmp bx,240
        jb .s1
        cmp word [cs:ebd],NB
        jb .f
        mov bx,61
        mov dx,0x38
        mov cx,58
        mov ax,7
        mov byte [cs:rop],1
        call rect
.f:     call 0xF080:0xE6F3
        ret

.hl:    xor bx,bx
.h:     call pset
        add bx,di
        cmp bx,240
        jb .h
        ret

.vl:    mov dx,YT
.vv:    call pset
        add dx,3
        cmp dx,YB
        jbe .vv
        add bx,2
        mov dx,46
        call txt
        ret
s_100:  db '100',0
s_1k:   db '1k',0
s_10k:  db '10k',0
s_k1:   db 'PROCESS',0
s_k3:   db 'PLAY/STOP',0
s_k4:   db 'BACK',0
s_k2k:  db 'KEEP',0
SKT:    dw s_k1,k2buf,s_k3,s_k4

nbx:    dw 0
node:   pusha
        mov [cs:nbx],bx
        call badr
        mov di,si
        mov si,[cs:di+4]
        mov al,[cs:FPOS+si]
        xor ah,ah
        mov si,ax
        shl ax,1
        sub ax,4
        jns .x1
        xor ax,ax
.x1:    cmp ax,240-9
        jle .x2
        mov ax,240-9
.x2:    mov bx,ax
        mov dl,[cs:ys+si]
        xor dh,dh
        sub dx,5
        cmp dx,YT
        jge .y1
        mov dx,YT
.y1:    cmp dx,YB-9
        jle .y2
        mov dx,YB-9
.y2:    mov byte [cs:rop],0
        mov cx,9
        mov ax,10
        call rect
        push bx
        push dx
        add bx,2
        inc dx
        mov al,[cs:nbx]
        add al,'1'
        call 0xF080:0xE6E7
        pop dx
        pop bx
        cmp word [cs:di],0
        je .x
        mov ax,[cs:nbx]
        cmp ax,[cs:ebd]
        jne .ol
        mov byte [cs:rop],1
        mov cx,9
        mov ax,10
        call rect
        jmp short .x
.ol:    mov cx,9
        mov di,10
        call 0xF080:0xE6EF
.x:     popa
        ret

edb:    push bx
        push cx
        push dx
        push di
        push si
        mov [cs:ep],si
        mov ax,[cs:eqout]
        shl ax,4
        mov [cs:esum],ax
        xor bx,bx
.b:     push bx
        call badr
        cmp word [cs:si],0
        je .nx
        mov di,si
        mov bx,[cs:di+4]
        mov al,[cs:FPOS+bx]
        xor ah,ah
        mov dx,[cs:ep]
        sub dx,ax
        mov bx,[cs:di+8]
        mov bl,[cs:QG+bx]
        xor bh,bh
        imul bx,bx,120
        add bx,BL0
        mov ax,[cs:di+2]
        cmp ax,2
        je .bell
        cmp ax,3
        je .notch
        cmp ax,0
        je .lc
        cmp ax,5
        je .hc
        cmp ax,4
        je .hs
        mov si,dx
.sh:    add si,119
        shr si,2
        mov al,[cs:SHF+si]
        xor ah,ah
        imul word [cs:di+6]
        sar ax,4
        jmp short .add
.hs:    mov si,dx
        neg si
        jmp short .sh
.bell:  mov si,dx
        or si,si
        jns .b1
        neg si
.b1:    shr si,2
        mov al,[cs:bx+si]
        xor ah,ah
        imul word [cs:di+6]
        sar ax,4
        jmp short .add
.notch: mov si,dx
        or si,si
        jns .n1
        neg si
.n1:    shr si,2
        mov al,[cs:bx+si+30]
        cbw
        shl ax,2
        jmp short .add
.lc:    neg dx
.hc:    mov si,dx
        add si,119
        shr si,2
        mov al,[cs:bx+si+60]
        cbw
        shl ax,2
.add:   add [cs:esum],ax
.nx:    pop bx
        inc bx
        cmp bx,NB
        jb .b
        mov ax,[cs:esum]
        pop si
        pop di
        pop dx
        pop cx
        pop bx
        ret
ep:     dw 0
esum:   dw 0

%macro MQ 1
        mov cx,dx
        mul word [si+%1]
        add ax,0x8000
        adc dx,0
        mov bx,dx
        mov ax,cx
        imul word [si+%1]
        add ax,bx
        adc dx,0
%endmacro
%macro SHLN 1
        shl dx,%1
        mov bx,ax
        shr bx,16-%1
        or dx,bx
        shl ax,%1
%endmacro

R_G     equ 8
R_A1    equ 10
R_C1    equ 12
R_C2    equ 14
R_AA    equ 16
R_CORE  equ 18
R_OUT   equ 20
R_V1    equ 22
RSZ     equ 32
VMAX    equ 0x200
erec:   times (2*NB+2)*RSZ db 0
erR:    dw 0
eofs:   dw 0
ecnt:   dw 0
ech0:   dw 0
egain:  dw 4096
ev2:    dw 0,0

%macro CORE 1
        lea ax,[bp+VMAX]
        cmp ax,2*VMAX-1
        jbe %%in
        or bp,bp
        js %%ng
        mov bp,VMAX-1
        mov di,0xFFFF
        jmp short %%in
%%ng:   mov bp,-VMAX
        xor di,di
%%in:   mov ax,di
        mov dx,bp
        sub ax,[si+4]
        sbb dx,[si+6]
        MQ R_G
%if %1
        SHLN %1
%endif
        add ax,[si]
        adc dx,[si+2]
        MQ R_A1
        shl ax,1
        rcl dx,1
        mov [si+R_V1],ax
        mov [si+R_V1+2],dx
        mov bx,ax
        mov cx,dx
        shl bx,1
        rcl cx,1
        sub bx,[si]
        sbb cx,[si+2]
        mov [si],bx
        mov [si+2],cx
        MQ R_G
%if %1
        SHLN %1
%endif
        add ax,[si+4]
        adc dx,[si+6]
        mov bx,ax
        mov cx,dx
        shl bx,1
        rcl cx,1
        sub bx,[si+4]
        sbb cx,[si+6]
        mov [si+4],bx
        mov [si+6],cx
        jmp [si+R_OUT]
%endmacro
core0:  CORE 0
core3:  CORE 3

%macro OUTP 3
%if %1
        MQ R_C2
        mov [ev2],ax
        mov [ev2+2],dx
%endif
        mov ax,[si+R_V1]
        mov dx,[si+R_V1+2]
        MQ R_C1
%if %1
        add ax,[ev2]
        adc dx,[ev2+2]
%endif
        SHLN 4
%if %2
        sub di,ax
        sbb bp,dx
%else
        add di,ax
        adc bp,dx
%endif
%if %3
        mov ax,di
        mov dx,bp
        MQ R_AA
        SHLN 4
        mov di,ax
        mov bp,dx
%endif
        add si,RSZ
        jmp [si+R_CORE]
%endmacro
o_hc:   mov di,ax
        mov bp,dx
        add si,RSZ
        jmp [si+R_CORE]
o_1a:   OUTP 0,0,0
o_1s:   OUTP 0,1,0
o_2a:   OUTP 1,0,0
o_2s:   OUTP 1,1,0
o_2aa:  OUTP 1,0,1
o_2sa:  OUTP 1,1,1

eqch:   mov [ecnt],cx
        mov [ech0],si
e_smp:  mov bx,[eofs]
        mov ax,[es:bx]
        mov di,ax
        shl di,6
        sar ax,10
        mov bp,ax
        mov si,[ech0]
        jmp [si+R_CORE]
e_endg: mov ax,di
        mov dx,bp
        mov si,egain-R_C1
        MQ R_C1
        SHLN 4
        mov di,ax
        mov bp,dx
e_end:  mov ax,di
        shr ax,6
        mov dx,bp
        shl dx,10
        or ax,dx
        lea dx,[bp+32]
        cmp dx,63
        jbe .w
        mov ax,0x7FFF
        or bp,bp
        jns .w
        mov ax,0x8000
.w:     mov bx,[eofs]
        mov [es:bx+0x400],ax
        add word [eofs],2
        dec word [ecnt]
        jnz e_smp
        ret

eqrun:  push ds
        push es
        push bp
        push cx
        mov ax,IOS
        mov es,ax
        push cs
        pop ds
        mov word [eofs],0
        mov si,erec
        call eqch
        pop cx
        cmp byte [ost],0
        je .x
        mov word [eofs],0x200
        mov si,[erR]
        call eqch
.x:     pop bp
        pop es
        pop ds
        ret

eqinit: pusha
        push es
        push ds
        push cs
        pop ds
        push cs
        pop es
        mov di,erec
        mov cx,(2*NB+2)*RSZ/2
        xor ax,ax
        cld
        rep stosw
        mov bx,[eqout]
        add bx,12
        shl bx,1
        mov ax,[OT+bx]
        mov [egain],ax
        mov di,erec
        xor bx,bx
.b:     push bx
        call badr
        cmp word [si],0
        je .nx
        mov ax,[si+2]
        cmp ax,1
        je .g
        cmp ax,2
        je .g
        cmp ax,4
        jne .ok
.g:     cmp word [si+6],0
        je .nx
.ok:    call coef
        add di,RSZ
.nx:    pop bx
        inc bx
        cmp bx,NB
        jb .b
        mov word [di+R_CORE],e_end
        cmp word [egain],4096
        je .e
        mov word [di+R_CORE],e_endg
.e:     lea ax,[di+RSZ]
        mov [erR],ax
        mov cx,ax
        sub cx,erec
        shr cx,1
        mov si,erec
        mov di,ax
        rep movsw
        pop ds
        pop es
        popa
        ret

cK:     dw 0
cG:     dw 0,0
cgi:    dw 0
cqi:    dw 0

coef:   mov bx,[si+6]
        add bx,12
        shl bx,1
        mov [cgi],bx
        mov bx,[si+8]
        shl bx,1
        mov [cqi],bx
        mov bx,[si+4]
        shl bx,1
        mov ax,[GTAN+bx]
        xor dx,dx
        cmp word [si+4],KH
        jb .g1
        shl ax,1
        rcl dx,1
        shl ax,1
        rcl dx,1
.g1:    mov bx,[cgi]
        mov cx,[ISQ+bx]
        cmp word [si+2],1
        je .gs
        mov cx,[SQ+bx]
        cmp word [si+2],4
        jne .g2
.gs:    call mu14
.g2:    mov [cG],ax
        mov [cG+2],dx
        mov bx,[cqi]
        mov ax,[QK+bx]
        cmp word [si+2],2
        jne .k1
        mov bx,[cgi]
        mul word [IA+bx]
        shr ax,13
        shl dx,3
        or ax,dx
.k1:    mov [cK],ax
        mov dx,ax
        shr dx,12
        shl ax,4
        add ax,[cG]
        adc dx,[cG+2]
        call mg16
        call rcp
        mov [di+R_A1],ax
        mov ax,[cG]
        mov dx,[cG+2]
        mov word [di+R_CORE],core0
        or dx,dx
        jnz .h
        test ax,0x8000
        jz .g3
.h:     mov cx,3
.h1:    shr dx,1
        rcr ax,1
        loop .h1
        mov word [di+R_CORE],core3
.g3:    mov [di+R_G],ax
        mov bx,[si+2]
        shl bx,1
        jmp [CTT+bx]
.bell:  mov bx,[cgi]
        mov ax,[BM+bx]
        call qk12
        mov [di+R_C1],ax
        mov ax,o_1a
        cmp word [si+6],0
        jge .o
        mov ax,o_1s
        jmp short .o
.notch: mov ax,[cK]
        mov [di+R_C1],ax
        mov ax,o_1s
        jmp short .o
.lcut:  mov ax,[cK]
        mov [di+R_C1],ax
        mov word [di+R_C2],4096
        mov ax,o_2s
        jmp short .o
.hcut:  mov ax,o_hc
        jmp short .o
.lsh:   mov bx,[cgi]
        mov ax,[A1T+bx]
        call qk12
        mov [di+R_C1],ax
        mov ax,[A2T+bx]
        mov [di+R_C2],ax
        mov ax,o_2a
        cmp word [si+6],0
        jge .o
        mov ax,o_2s
        jmp short .o
.hsh:   mov bx,[cgi]
        mov ax,[IA1+bx]
        call qk12
        mov [di+R_C1],ax
        mov ax,[IA2+bx]
        mov [di+R_C2],ax
        mov ax,[AA+bx]
        mov [di+R_AA],ax
        mov ax,o_2sa
        cmp word [si+6],0
        jg .o
        mov ax,o_2aa
.o:     mov [di+R_OUT],ax
        ret
CTT:    dw coef.lcut,coef.lsh,coef.bell,coef.notch,coef.hsh,coef.hcut

qk12:   push bx
        push dx
        mov bx,[cqi]
        mul word [QK+bx]
        shr ax,12
        shl dx,4
        or ax,dx
        pop dx
        pop bx
        ret

mu14:   push bx
        push si
        mov bx,dx
        mul cx
        mov si,ax
        push dx
        mov ax,bx
        mul cx
        pop bx
        add bx,ax
        adc dx,0
        mov ax,si
        mov cx,14
.s:     shr dx,1
        rcr bx,1
        rcr ax,1
        loop .s
        mov dx,bx
        pop si
        pop bx
        ret

mg16:   push bx
        push cx
        push si
        push di
        mov si,ax
        mov cx,dx
        mov ax,[cG]
        mul si
        add ax,0x8000
        adc dx,0
        mov bx,dx
        xor di,di
        mov ax,[cG]
        mul cx
        add bx,ax
        adc di,dx
        mov ax,[cG+2]
        mul si
        add bx,ax
        adc di,dx
        mov ax,[cG+2]
        mul cx
        add di,ax
        mov ax,bx
        mov dx,di
        pop di
        pop si
        pop cx
        pop bx
        ret

rcp:    push bx
        push cx
        push si
        push di
        mov bx,ax
        mov cx,dx
        inc cx
        mov ax,0x7FFF
        cmp cx,1
        jne .d
        or bx,bx
        jz .x
.d:     mov ax,0x8000
        xor dx,dx
        xor si,si
        mov di,17
.l:     shl si,1
        shl ax,1
        rcl dx,1
        cmp dx,cx
        jb .n
        ja .y
        cmp ax,bx
        jb .n
.y:     sub ax,bx
        sbb dx,cx
        or si,1
.n:     dec di
        jnz .l
        mov ax,si
        add ax,1
        rcr ax,1
        cmp ax,0x7FFF
        jbe .x
        mov ax,0x7FFF
.x:     pop di
        pop si
        pop cx
        pop bx
        ret
