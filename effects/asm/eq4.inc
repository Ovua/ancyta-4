NB      equ 4
%macro MUL32 1
        mov cx,ax
        and cx,0x7FFF
        shl ax,1
        rcl dx,1
        mov ax,dx
        imul bx
%rep 15-%1
        shl ax,1
        rcl dx,1
%endrep
        mov [cs:m_t0],ax
        mov [cs:m_t1],dx
        mov ax,cx
        imul bx
        mov cx,dx
        sar cx,%1
        shl dx,16-%1
        shr ax,%1
        or ax,dx
        mov dx,cx
        add ax,[cs:m_t0]
        adc dx,[cs:m_t1]
%endmacro
%macro SAR32 1
        shr ax,%1
        mov cx,dx
        shl cx,16-%1
        or ax,cx
        sar dx,%1
%endmacro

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

TWAIT   equ 20
apv:    db 0
tmk:    dw 0
DEFB:   dw 1,1,21,0,4, 1,2,45,0,6, 1,2,77,0,6, 1,4,97,0,4, 0
eqpage: mov word [cs:msg],0
        mov word [cs:pct],-1
        mov byte [cs:dirty],1
        mov byte [cs:apv],0
        cmp word [bp-0x14],0
        jne .s
        MSG s_nos
        jmp short .stop
.s:     call dspon
        jz .d
        MSG s_busy
        jmp short .stop
.d:     call hsopen
        jnc .fd
        push ds
        push es
        push cs
        pop ds
        push cs
        pop es
        mov si,DEFB
        mov di,bands
        mov cx,NB*5+1
        cld
        rep movsw
        pop es
        pop ds
        call pput
        call hnew
        jnc .nw
        call dspoff
        MSG s_err
.stop:  call eqdraw
.sk:    call getkey
        jz .sk
        ret
.fd:    call pget
.nw:    call dspoff
        mov word [cs:msg],0
.loop:  call eqdraw
.key:   call getkey
        jnz .kk
        cmp byte [cs:apv],0
        je .key
        mov ax,[0xD69F]
        sub ax,[cs:tmk]
        cmp ax,TWAIT
        jb .key
        mov byte [cs:apv],0
        call 0xCFC6:0x0D93
        call preview
        call eqdraw
        jmp .key
.kk:    cmp al,0x75
        jne .k1
        call 0xCFC6:0x0D93
        call freetmp
        call eqapply
        ret
.k1:    mov word [cs:msg],0
        cmp al,0x7A
        jne .k2
        call 0xCFC6:0x0D75
        or ax,ax
        jz .pl
        call 0xCFC6:0x0D93
        jmp .loop
.pl:    call preview
        jmp .loop
.k2:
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
        mov byte [cs:apv],1
        mov ax,[0xD69F]
        mov [cs:tmk],ax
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
        pop dx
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
SKT:    dw l_no,k2buf,s_k3,s_k4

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
        imul bx,bx,240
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
        shr si,1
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
.b1:    shr si,1
        mov al,[cs:bx+si]
        xor ah,ah
        imul word [cs:di+6]
        sar ax,4
        jmp short .add
.notch: mov si,dx
        or si,si
        jns .n1
        neg si
.n1:    shr si,1
        mov al,[cs:bx+si+60]
        cbw
        shl ax,2
        jmp short .add
.lc:    neg dx
.hc:    mov si,dx
        add si,119
        shr si,1
        mov al,[cs:bx+si+120]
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

bf:     dw 0
bq:     dw 0
bA:     dw 0
bK:     dw 0
bos:    dw 0
bout:   dw 0
bvin:   dw 0
dvl:    dw 0
dvh:    dw 0
Xl:     dw 0
Xh:     dw 0
qbl:    dw 0
qbh:    dw 0
hpl:    dw 0
hph:    dw 0
m_t0:   dw 0
m_t1:   dw 0
est:    times 2*NB*5 dw 0
OUTR:   dw o_lcut,o_lsh,o_bell,o_notch,o_hsh,o_hcut

eqinit: push es
        push cs
        pop es
        mov di,est
        mov cx,2*NB*5
        xor ax,ax
        cld
        rep stosw
        pop es
        ret

eqrun:  push cx
        xor si,si
        mov di,est
        call eqch
        pop cx
        cmp byte [cs:ost],0
        je .x
        mov si,0x200
        mov di,est+NB*10
        call eqch
.x:     ret
eqch:   push ds
        mov ax,IOS
        mov ds,ax
        xor bx,bx
.b:     push bx
        push cx
        push si
        push di
        call badr
        cmp word [cs:si],0
        je .nx
        mov ax,[cs:si+2]
        cmp ax,1
        je .g
        cmp ax,2
        je .g
        cmp ax,4
        jne .ok
.g:     cmp word [cs:si+6],0
        je .nx
.ok:    mov bx,ax
        shl bx,1
        mov ax,[cs:OUTR+bx]
        mov [cs:bout],ax
        mov bx,[cs:si+4]
        mov al,[cs:si+8]
        mov di,24
        xor cl,cl
        cmp bx,82
        jb .os
        cmp al,[cs:M1+bx-82]
        jae .os
        mov di,12
        inc cl
        cmp bx,94
        jb .os
        cmp al,[cs:M2+bx-94]
        jae .os
        xor di,di
        inc cl
.os:    mov ax,1
        shl ax,cl
        mov [cs:bos],ax
        mov ax,256
        shr ax,cl
        mov [cs:bK],ax
        add bx,di
        shl bx,1
        mov ax,[cs:FQX+bx]
        mov [cs:bf],ax
        mov bx,[cs:si+8]
        shl bx,1
        mov ax,[cs:QQ+bx]
        mov [cs:bq],ax
        mov bx,[cs:si+6]
        add bx,12
        shl bx,1
        mov ax,[cs:GT+bx]
        mov [cs:bA],ax
        pop di
        pop si
        pop cx
        push cx
        push si
        push di
        call bandblk
.nx:    pop di
        pop si
        pop cx
        pop bx
        add di,10
        inc bx
        cmp bx,NB
        jb .b
        mov bx,[cs:eqout]
        add bx,12
        shl bx,1
        mov bx,[cs:OT+bx]
.o:     mov ax,[si]
        cmp bx,4096
        je .w
        imul bx
        push cx
        SAR32 12
        pop cx
        call sat32
.w:     mov [si+0x400],ax
        add si,2
        loop .o
        pop ds
        ret

bandblk:
.s:     push cx
        mov ax,[si]
        mov [cs:bvin],ax
        imul word [cs:bK]
        mov [cs:dvl],ax
        mov [cs:dvh],dx
        mov ax,[cs:di+8]
        imul word [cs:bK]
        sub [cs:dvl],ax
        sbb [cs:dvh],dx
        mov ax,[cs:di+8]
        mov bx,256
        imul bx
        mov [cs:Xl],ax
        mov [cs:Xh],dx
        mov cx,[cs:bos]
.it:    push cx
        mov ax,[cs:dvl]
        add [cs:Xl],ax
        mov ax,[cs:dvh]
        adc [cs:Xh],ax
        mov ax,[cs:di+4]
        mov dx,[cs:di+6]
        mov bx,[cs:bf]
        MUL32 14
        add [cs:di],ax
        adc [cs:di+2],dx
        mov ax,[cs:di+4]
        mov dx,[cs:di+6]
        mov bx,[cs:bq]
        MUL32 13
        mov [cs:qbl],ax
        mov [cs:qbh],dx
        mov ax,[cs:Xl]
        mov dx,[cs:Xh]
        sub ax,[cs:di]
        sbb dx,[cs:di+2]
        sub ax,[cs:qbl]
        sbb dx,[cs:qbh]
        mov [cs:hpl],ax
        mov [cs:hph],dx
        mov bx,[cs:bf]
        MUL32 14
        add [cs:di+4],ax
        adc [cs:di+6],dx
        pop cx
        dec cx
        jz .ie
        jmp .it
.ie:
        call [cs:bout]
        mov al,ah
        mov ah,dl
        mov dl,dh
        mov dh,0
        test dl,0x80
        jz .p
        mov dh,0xFF
.p:     call sat32
        mov [si],ax
        mov ax,[cs:bvin]
        mov [cs:di+8],ax
        add si,2
        pop cx
        dec cx
        jz .x
        jmp .s
.x:     ret
o_bell: mov ax,[cs:qbl]
        mov dx,[cs:qbh]
.a:     mov bx,[cs:bA]
        MUL32 12
        add ax,[cs:Xl]
        adc dx,[cs:Xh]
        ret
o_lsh:  mov ax,[cs:di]
        mov dx,[cs:di+2]
        jmp short o_bell.a
o_hsh:  mov ax,[cs:hpl]
        mov dx,[cs:hph]
        jmp short o_bell.a
o_notch: mov ax,[cs:di]
        mov dx,[cs:di+2]
        add ax,[cs:hpl]
        adc dx,[cs:hph]
        ret
o_lcut: mov ax,[cs:hpl]
        mov dx,[cs:hph]
        ret
o_hcut: mov ax,[cs:di]
        mov dx,[cs:di+2]
        ret
