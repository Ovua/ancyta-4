T74     equ 0x7400
G74     equ 0x0083
SB      equ 0xA2AE
B_SR    equ 0x0000
B_REF   equ 0x1000
B_FL    equ 0x1800
B_FR    equ 0x2800
B_PL    equ 0x3800
B_PR    equ 0x4000

MAXON   equ 255
ASEG    equ 0x15DF
AOFF    equ 0x3C00
XF      equ 32
TA      equ 377
TP      equ 64

WSEG    equ 0x15DF
WOFF    equ 0x3800

t74:    dw 0
n74:    push cs
        push word .bk
        push word G74
        push word T74
        push word [cs:t74]
        retf
.bk:    ret
%macro C74 1
        mov word [cs:t74],%1
        call n74
%endmacro
%macro ERR 1
        mov ax,%1
        jmp .err
%endmacro

tsproc: cmp word [bp-0x274],2
        jb .ts
        jmp 0x7400:0x0013
.ts:    push bx
        push cx
        push dx
        push si
        push di
        push es
        cld
        mov word [bp-0x2de],0
        mov word [bp-0x2dc],0
        cmp word [bp-0x14],0
        jne .a1
        ERR 0xFFFC
.a1:    cmp word [bp-0x1a],0
        je .a2
        ERR 0xFFFC
.a2:    cmp word [bp-0x31a],-1
        je .a3
        xor ax,ax
        jmp .ret
.a3:    mov ax,[bp-0x320]
        mov bx,[bp-0x31e]
        cmp ax,40
        jb .bpm
        cmp ax,240
        ja .bpm
        cmp bx,40
        jb .bpm
        cmp bx,240
        ja .bpm
        mov cx,ax
        shl cx,1
        cmp bx,cx
        ja .rng
        shl bx,1
        cmp ax,bx
        jbe .a4
.rng:   ERR 0xFFFD
.bpm:   ERR 0xFFFE
.a4:    mov ax,[bp-0x2e]
        mov dx,[bp-0x2c]
        sub ax,[bp-0x2a]
        sbb dx,[bp-0x28]
        jnc .a5
.e4:    ERR 0xFFFC
.a5:    mov bx,ax
        or bx,dx
        jz .e4
        mov [bp-0x316],ax
        mov [bp-0x314],dx
        call rsinit
        C74 0x0033
        jnc .a6
        ERR 0xFFFA
.a6:    mov bx,ax
        or bx,dx
        jz .e4
        mov [bp-0x312],ax
        mov [bp-0x310],dx
        or dx,dx
        jnz .a7
        cmp ax,0x1B9
        jae .a7
        mov ax,0x1B9
.a7:    mov [bp-0x30e],ax
        mov [bp-0x30c],dx
        call busy
        jnz .eb
        call 0xCFC6:0x0D93
        call 0xD1F7:0x0126
        or ax,ax
        jnz .eb
        mov word [bp-0x318],1
        inc byte [0x9757]
        call busy2
        jnz .eb
        call 0xD0C0:0x086F
        call 0xD0C0:0x084D
        or ax,ax
        jnz .a8
        ERR 0xFFF9
.eb:    ERR 0xFFFB
.a8:    call 0xD0C0:0x0236
        mov bx,[bp-0x30e]
        mov cx,[bp-0x30c]
        cmp word [bp-0x1c],0
        je .a9
        shl bx,1
        rcl cx,1
        jc .em
.a9:    cmp dx,cx
        jb .em
        ja .a10
        cmp ax,bx
        jb .em
.a10:   push ss
        pop es
        lea di,[bp-0x19c]
        mov si,[bp-0x2d4]
        mov ax,'TS'
        call KSEG:0x0648
        jnc .a11
        ERR 0xFFF8
.em:    ERR 0xFFFA
.a11:   push word [bp-0x1c]
        push word [bp-0x30c]
        push word [bp-0x30e]
        push ss
        lea ax,[bp-0x19c]
        push ax
        call 0xD0C0:0x0611
        add sp,10
        or ax,ax
        jns .a12
        ERR 0xFFFA
.a12:   mov [bp-0x31a],ax
        mov cx,0x24
        mul cx
        add ax,0x4800
        mov [bp-0x30a],ax
        mov word [bp-0x120],0xFFFF
        mov word [bp-0x13a],0
        call 0xF080:0xF339
        call 0x7400:0x3800
        call 0x7400:0x2800
        call engine
        cmp word [bp-0x2de],0
        jne .end
        call zfill
        C74 0x017C

        cmp word [bp-0x2de],0
        jne .end
        mov ax,SB
        mov es,ax
        mov si,[bp-0x2d4]
        mov bx,[bp-0x30a]
        mov ax,[es:si+0x11]
        mov [es:bx+0x11],ax
        mov byte [es:bx+0x12],0
        mov word [es:bx+0x14],0
        mov word [es:bx+0x16],0
        mov ax,[bp-0x312]
        mov dx,[bp-0x310]
        mov [es:bx+0x18],ax
        mov [es:bx+0x1a],dx
        cmp byte [cs:tsnew],0
        je .rel
        mov ax,[bp-0x31a]
        call 0xF080:0xE6F7
        mov ax,[bp-0x31a]
        mov dx,[bp-0x31e]
        call 0xF080:0x371B
        or ax,ax
        jz .rel
        mov word [bp-0x2de],0xFFFF
        jmp short .end
.err:   mov [bp-0x2de],ax
.end:   C74 0x05E8
.rel:   cmp word [bp-0x318],0
        je .r1
        call 0xD1F7:0x00E3
        dec byte [0x9757]
        call 0xD1F7:0x012F
        mov word [bp-0x318],0
.r1:    mov ax,[bp-0x2de]
.ret:   pop es
        pop di
        pop si
        pop dx
        pop cx
        pop bx
        retf

zfill:  pusha
        push es
        mov cx,[bp-0x30e]
        sub cx,[bp-0x312]
        jcxz .x
        mov ax,SB
        mov es,ax
        mov di,B_FL
        push cx
        xor ax,ax
        rep stosw
        pop cx
        mov ax,[bp-0x312]
        mov dx,[bp-0x310]
        add ax,[cs:DBlo]
        adc dx,[cs:DBhi]
        mov di,B_FL
        mov bl,0
        call dmax
        cmp byte [cs:ster],0
        je .x
        add ax,[cs:DRlo]
        adc dx,[cs:DRhi]
        call dmax
.x:     pop es
        popa
        ret

busy:   cmp byte [0x9757],0
        jne busy2.y
busy2:  cmp byte [0xA7AE],0
        jne .y
        test byte [0xA7AF],0x3F
        jne .y
        call 0xCFC6:0x0D75
        or ax,ax
.y:     ret

NIlo:   dw 0
NIhi:   dw 0
olo:    dw 0
ohi:    dw 0
qD:     dw 0
qcs:    dw 0
qcp:    dw 0
qfp:    dw 0
qf:     dw 0
qLo:    dw 0
QT:     dw 256,16,16,32,8,256,  512,8,32,256,4,1024
esp_:   dw 0
non:    dw 0
ki_:    dw 0

engine: mov [cs:esp_],sp
        call setadr
        mov ax,[bp-0x316]
        mov [cs:NIlo],ax
        mov ax,[bp-0x314]
        mov [cs:NIhi],ax
        xor ax,ax
        mov [cs:olo],ax
        mov [cs:ohi],ax
        mov [cs:non],ax
        mov [cs:ki_],ax
        mov bx,[bp-0x25e]
        cmp bx,1
        jbe .q
        mov bx,1
.q:     imul bx,bx,12
        mov ax,[cs:QT+bx]
        mov [cs:qD],ax
        mov ax,[cs:QT+bx+2]
        mov [cs:qcs],ax
        mov ax,[cs:QT+bx+4]
        mov [cs:qcp],ax
        mov ax,[cs:QT+bx+6]
        mov [cs:qfp],ax
        mov ax,[cs:QT+bx+8]
        mov [cs:qf],ax
        mov ax,[cs:QT+bx+10]
        mov [cs:qLo],ax
        or bx,bx
        jz piece
        call ondet
        jmp piece

abort:  mov sp,[cs:esp_]
        ret

muldiv: push si
        push di
        mov si,dx
        mul cx
        mov di,dx
        push ax
        mov ax,si
        mul cx
        add ax,di
        mov dx,ax
        pop ax
        mov si,ax
        mov ax,dx
        xor dx,dx
        div bx
        mov di,ax
        mov ax,si
        div bx
        mov dx,di
        pop di
        pop si
        ret

pa_lo:  dw 0
pa_hi:  dw 0
pb_lo:  dw 0
pb_hi:  dw 0
pn_lo:  dw 0
pn_hi:  dw 0
guard_lo: dw 0
guard_hi: dw 0
pL:     dw 0
pHs:    dw 0
pD:     dw 0
pws:    dw 0
pLo:    dw 0

piece:  xor ax,ax
        mov [cs:pa_lo],ax
        mov [cs:pa_hi],ax
        mov [cs:guard_lo],ax
        mov [cs:guard_hi],ax
        mov ax,[cs:NIlo]
        mov [cs:pb_lo],ax
        mov ax,[cs:NIhi]
        mov [cs:pb_hi],ax
        mov ax,[bp-0x312]
        mov dx,[bp-0x310]
        mov [cs:pn_lo],ax
        mov [cs:pn_hi],dx
        or ax,dx
        jnz .go
        ret
.go:
        mov ax,[cs:pb_lo]
        mov dx,[cs:pb_hi]
        sub ax,[cs:pa_lo]
        sbb dx,[cs:pa_hi]
        mov cx,2048
.fl:    cmp cx,256
        jbe .fx
        or dx,dx
        jnz .fx
        cmp cx,ax
        jbe .fx
        shr cx,1
        jmp short .fl
.fx:    mov [cs:pL],cx
        shr cx,1
        mov [cs:pHs],cx
        cmp cx,[cs:qLo]
        jbe .lo
        mov cx,[cs:qLo]
.lo:    mov [cs:pLo],cx
        mov ax,1024
        xor dx,dx
        div cx
        mov [cs:pws],ax
        mov ax,[cs:pHs]
        shr ax,1
        cmp ax,[cs:qD]
        jbe .d
        mov ax,[cs:qD]
.d:     mov [cs:pD],ax
        jmp wsola

so_lo:  dw 0
so_hi:  dw 0
first:  db 0
prv_lo: dw 0
prv_hi: dw 0
p_lo:   dw 0
p_hi:   dw 0
nm_lo:  dw 0
nm_hi:  dw 0
lo_lo:  dw 0
lo_hi:  dw 0
hi_lo:  dw 0
hi_hi:  dw 0
rf_lo:  dw 0
rf_hi:  dw 0
rr:     dw 0

wsola:  xor ax,ax
        mov [cs:so_lo],ax
        mov [cs:so_hi],ax
        mov byte [cs:first],1
.f:
        mov ax,[cs:pn_lo]
        mov dx,[cs:pn_hi]
        sub ax,[cs:so_lo]
        sbb dx,[cs:so_hi]
        mov word [cs:rr],0xFFFF
        or dx,dx
        jnz .r1
        cmp ax,[cs:pHs]
        ja .r1
        mov [cs:rr],ax
.r1:
        mov ax,[cs:so_lo]
        mov dx,[cs:so_hi]
        mov cx,[bp-0x31e]
        mov bx,[bp-0x320]
        call muldiv
        add ax,[cs:pa_lo]
        adc dx,[cs:pa_hi]
        mov bx,[cs:pb_lo]
        mov cx,[cs:pb_hi]
        sub bx,1
        sbb cx,0
        cmp dx,cx
        jb .n1
        ja .n0
        cmp ax,bx
        jbe .n1
.n0:    mov ax,bx
        mov dx,cx
.n1:    mov [cs:nm_lo],ax
        mov [cs:nm_hi],dx
        mov [cs:p_lo],ax
        mov [cs:p_hi],dx
        cmp byte [cs:first],0
        jne .have
        call attack
        jc .have
        call search
.have:  cmp word [cs:rr],0xFFFF
        je .full

        mov cx,[cs:rr]
        add cx,XF
        call rdframe
        call xfhead
        mov cx,[cs:rr]
        jmp wrout
.full:  mov cx,[cs:pHs]
        add cx,[cs:pLo]
        call rdframe
        call xfhead
        mov cx,[cs:pHs]
        call wrout

        push ds
        push es
        mov ax,SB
        mov ds,ax
        mov es,ax
        mov si,[cs:pHs]
        shl si,1
        push si
        add si,B_FL
        mov di,B_PL
        mov cx,[cs:pLo]
        rep movsw
        pop si
        add si,B_FR
        mov di,B_PR
        mov cx,[cs:pLo]
        rep movsw
        pop es
        pop ds
        mov ax,[cs:p_lo]
        mov [cs:prv_lo],ax
        mov ax,[cs:p_hi]
        mov [cs:prv_hi],ax
        mov byte [cs:first],0
        mov ax,[cs:pHs]
        add [cs:so_lo],ax
        adc word [cs:so_hi],0
        inc byte [cs:hops]
        test byte [cs:hops],3
        jnz .nx
        C74 0x017C
        cmp word [bp-0x2de],0
        je .nx
        jmp abort
.nx:    jmp .f
hops:   db 0

rdframe:
        mov ax,[cs:p_lo]
        mov dx,[cs:p_hi]
        mov di,B_FL
        xor bx,bx
        call rdin
        cmp byte [cs:ster],0
        je .x
        mov ax,[cs:p_lo]
        mov dx,[cs:p_hi]
        mov di,B_FR
        mov bx,1
        call rdin
.x:     ret

rd_n:   dw 0
rd_v:   dw 0
rdin:   pusha
        push es
        mov [cs:rd_n],cx
        mov si,[cs:NIlo]
        mov bp,[cs:NIhi]
        sub si,ax
        sbb bp,dx
        jc .z0
        or bp,bp
        jnz .v
        cmp si,cx
        jae .v
        mov cx,si
        jmp short .v
.z0:    xor cx,cx
.v:     mov [cs:rd_v],cx
        jcxz .zero
        cmp byte [cs:rsOn],0
        je .nr
        call rsread
        jmp short .zero
.nr:    add ax,[cs:SRClo]
        adc dx,[cs:SRChi]
        or bx,bx
        jz .l
        add ax,[cs:SLlo]
        adc dx,[cs:SLhi]
.l:     mov bl,1
        call dmax
.zero:  mov ax,SB
        mov es,ax
        mov cx,[cs:rd_v]
        shl cx,1
        add di,cx
        mov cx,[cs:rd_n]
        sub cx,[cs:rd_v]
        xor ax,ax
        rep stosw
        pop es
        popa
        ret

dmseg:  dw SB
tsnew:  db 1
rsOn:   db 0
rsPl:   dw 0
rsPh:   dw 1
srcNl:  dw 0
srcNh:  dw 0

rsinit: mov byte [cs:rsOn],0
        cmp word [cs:rsPh],1
        jne .on
        cmp word [cs:rsPl],0
        je .x
.on:    mov byte [cs:rsOn],1
        mov ax,[bp-0x316]
        mov dx,[bp-0x314]
        mov [cs:srcNl],ax
        mov [cs:srcNh],dx
        push si
        push di
        mov bx,dx
        mov dx,ax
        xor ax,ax
        mov cx,[cs:rsPl]
        mov si,[cs:rsPh]
        sub cx,1
        sbb si,0
        add ax,cx
        adc dx,si
        adc bx,0
        xor si,si
        xor di,di
        mov cx,48
.l:     shl ax,1
        rcl dx,1
        rcl bx,1
        rcl si,1
        rcl di,1
        cmp di,[cs:rsPh]
        jb .z
        ja .s
        cmp si,[cs:rsPl]
        jb .z
.s:     sub si,[cs:rsPl]
        sbb di,[cs:rsPh]
        or ax,1
.z:     loop .l
        pop di
        pop si
        mov [bp-0x316],ax
        mov [bp-0x314],dx
.x:     ret
ra_lo:  dw 0
ra_hi:  dw 0
rn:     dw 0
rk:     dw 0
rch:    dw 0
rdst:   dw 0
rF:     dw 0
rI:     dw 0,0

rsread: pusha
        push ds
        push es
        mov [cs:ra_lo],ax
        mov [cs:ra_hi],dx
        mov [cs:rn],cx
        mov [cs:rch],bx
        mov [cs:rdst],di
.ch:    mov cx,[cs:rn]
        or cx,cx
        jnz .go
        jmp .done
.go:    cmp cx,480
        jbe .k
        mov cx,480
.k:     mov [cs:rk],cx
        mov ax,[cs:ra_lo]
        mul word [cs:rsPl]
        mov [cs:rF],ax
        mov [cs:rI],dx
        mov word [cs:rI+2],0
        mov ax,[cs:ra_hi]
        mul word [cs:rsPl]
        add [cs:rI],ax
        adc [cs:rI+2],dx
        mov ax,[cs:ra_lo]
        mul word [cs:rsPh]
        add [cs:rI],ax
        adc [cs:rI+2],dx
        mov ax,[cs:ra_hi]
        mul word [cs:rsPh]
        add [cs:rI+2],ax
        mov ax,[cs:rk]
        dec ax
        mov bx,ax
        mul word [cs:rsPl]
        add ax,[cs:rF]
        adc dx,0
        mov ax,bx
        mov bx,dx
        mul word [cs:rsPh]
        add bx,ax
        add bx,2
        mov ax,[cs:srcNl]
        mov dx,[cs:srcNh]
        sub ax,[cs:rI]
        sbb dx,[cs:rI+2]
        jnc .a
        xor ax,ax
        xor dx,dx
.a:     or dx,dx
        jnz .m
        cmp ax,bx
        jb .c
.m:     mov ax,bx
.c:     mov cx,ax
        push bx
        push cx
        jcxz .zf
        mov ax,[cs:rI]
        mov dx,[cs:rI+2]
        add ax,[cs:SRClo]
        adc dx,[cs:SRChi]
        cmp word [cs:rch],0
        je .d
        add ax,[cs:SLlo]
        adc dx,[cs:SLhi]
.d:     mov word [cs:dmseg],IOS
        mov di,0x600
        mov bl,1
        call dmax
        mov word [cs:dmseg],SB
.zf:    pop cx
        pop bx
        mov ax,IOS
        mov es,ax
        mov di,cx
        shl di,1
        add di,0x600
        sub bx,cx
        mov cx,bx
        xor ax,ax
        cld
        rep stosw
        mov ax,IOS
        mov ds,ax
        mov ax,SB
        mov es,ax
        mov cx,[cs:rk]
        mov di,[cs:rdst]
        xor bp,bp
        mov si,[cs:rF]
.l:     mov bx,bp
        shl bx,1
        mov ax,[bx+0x600]
        mov dx,[bx+0x602]
        sar dx,1
        push ax
        sar ax,1
        sub dx,ax
        mov ax,dx
        mov bx,si
        shr bx,1
        imul bx
        shl ax,1
        rcl dx,1
        shl ax,1
        rcl dx,1
        pop ax
        add ax,dx
        stosw
        add si,[cs:rsPl]
        adc bp,[cs:rsPh]
        loop .l
        mov [cs:rdst],di
        mov ax,[cs:rk]
        add [cs:ra_lo],ax
        adc word [cs:ra_hi],0
        sub [cs:rn],ax
        jmp .ch
.done:  pop es
        pop ds
        popa
        ret

dmax:   pusha
        push es
        push ds
        xor bh,bh
        push bx
        push byte 0
        push cx
        push dx
        push ax
        push word [cs:dmseg]
        push di
        inc byte [0x9757]
        call 0xCF92:0x000C
        dec byte [0x9757]
        add sp,14
        pop ds
        pop es
        popa
        ret

wrout:  jcxz .x
        mov ax,[cs:olo]
        mov dx,[cs:ohi]
        add ax,[cs:DBlo]
        adc dx,[cs:DBhi]
        mov di,B_FL
        mov bl,0
        call dmax
        cmp byte [cs:ster],0
        je .m
        add ax,[cs:DRlo]
        adc dx,[cs:DRhi]
        mov di,B_FR
        call dmax
.m:     add [cs:olo],cx
        adc word [cs:ohi],0
.x:     ret

xfhead: push ds
        push es
        mov ax,SB
        mov es,ax
        cmp byte [cs:first],0
        jne .x
        mov cx,[cs:pLo]
        cmp cx,[cs:rr]
        jbe .c
        mov cx,[cs:rr]
.c:     mov ax,SB
        mov ds,ax
        mov si,B_PL
        mov di,B_FL
        mov bx,[cs:pws]
        call xf
        cmp byte [cs:ster],0
        je .x
        mov si,B_PR
        mov di,B_FR
        call xf
.x:     pop es
        pop ds
        ret

xf:     or cx,cx
        jnz .g
        ret
.g:     pusha
        push es
        mov ax,WSEG
        mov es,ax
        shl bx,1
        mov [cs:xfs],bx
        mov ax,1024
        add ax,bx
        dec ax
        xor dx,dx
        div bx
        cmp ax,cx
        jb .n
        mov ax,cx
.n:     sub cx,ax
        mov [cs:xfn],cx
        mov cx,ax
        xor bp,bp
        jcxz .h2
.l:     mov bx,[si]
        mov ax,[di]
        sar ax,1
        mov dx,bx
        sar dx,1
        sub ax,dx
        imul word [es:WOFF+bp]
        shl ax,1
        rcl dx,1
        shl ax,1
        rcl dx,1
        add dx,bx
        mov [di],dx
        add si,2
        add di,2
        add bp,[cs:xfs]
        loop .l
.h2:    mov cx,[cs:xfn]
        jcxz .e
        neg bp
        add bp,2046
.m:     mov bx,[si]
        mov dx,[di]
        sar dx,1
        mov ax,bx
        sar ax,1
        sub dx,ax
        mov ax,32767
        sub ax,[es:WOFF+bp]
        imul dx
        shl ax,1
        rcl dx,1
        shl ax,1
        rcl dx,1
        add dx,bx
        mov [di],dx
        add si,2
        add di,2
        sub bp,[cs:xfs]
        loop .m
.e:     pop es
        popa
        ret
xfs:    dw 0
xfn:    dw 0

SRClo:  dw 0
SRChi:  dw 0
SLlo:   dw 0
SLhi:   dw 0
DBlo:   dw 0
DBhi:   dw 0
DRlo:   dw 0
DRhi:   dw 0
ster:   db 0
setadr: push es
        mov ax,SB
        mov es,ax
        mov si,[bp-0x2d4]
        mov ax,[es:si+0x20]
        mov dx,[es:si+0x22]
        add ax,[es:si+0x14]
        adc dx,[es:si+0x16]
        mov [cs:SRClo],ax
        mov [cs:SRChi],dx
        mov ax,[es:si+0x1c]
        mov [cs:SLlo],ax
        mov ax,[es:si+0x1e]
        mov [cs:SLhi],ax
        mov si,[bp-0x30a]
        mov ax,[es:si+0x20]
        mov [cs:DBlo],ax
        mov ax,[es:si+0x22]
        mov [cs:DBhi],ax
        mov ax,[bp-0x30e]
        mov [cs:DRlo],ax
        mov ax,[bp-0x30c]
        mov [cs:DRhi],ax
        mov byte [cs:ster],0
        cmp word [bp-0x1c],0
        je .m
        mov byte [cs:ster],1
.m:     pop es
        ret

search:
        mov ax,[cs:prv_lo]
        mov dx,[cs:prv_hi]
        add ax,[cs:pHs]
        adc dx,0
        mov [cs:rf_lo],ax
        mov [cs:rf_hi],dx

        mov ax,[cs:pa_lo]
        mov dx,[cs:pa_hi]
        or dx,dx
        jnz .s1
        cmp ax,XF
        jbe .s2
.s1:    sub ax,XF
        sbb dx,0
.s2:    mov bx,[cs:nm_lo]
        mov cx,[cs:nm_hi]
        sub bx,[cs:pD]
        sbb cx,0
        call max32
        mov bx,[cs:guard_lo]
        mov cx,[cs:guard_hi]
        call max32
        mov [cs:lo_lo],ax
        mov [cs:lo_hi],dx

        mov ax,[cs:NIlo]
        mov dx,[cs:NIhi]
        sub ax,[cs:pL]
        sbb dx,0
        mov bx,[cs:nm_lo]
        mov cx,[cs:nm_hi]
        add bx,[cs:pD]
        adc cx,0
        call min32
        call hiatk
        mov [cs:hi_lo],ax
        mov [cs:hi_hi],dx

        sub ax,[cs:lo_lo]
        sbb dx,[cs:lo_hi]
        jl .nos
        mov ax,[cs:rf_lo]
        mov dx,[cs:rf_hi]
        add ax,[cs:pLo]
        adc dx,0
        cmp dx,[cs:NIhi]
        jg .nos
        jl .go
        cmp ax,[cs:NIlo]
        jbe .go
.nos:
        mov ax,[cs:NIlo]
        mov dx,[cs:NIhi]
        sub ax,[cs:pL]
        sbb dx,0
        mov bx,[cs:nm_lo]
        mov cx,[cs:nm_hi]
        call min32
        xor bx,bx
        xor cx,cx
        call max32
        mov [cs:p_lo],ax
        mov [cs:p_hi],dx
        ret
.go:
        mov cx,[cs:hi_lo]
        sub cx,[cs:lo_lo]
        mov [cs:span],cx
        add cx,[cs:pLo]
        mov ax,[cs:lo_lo]
        mov dx,[cs:lo_hi]
        mov di,B_SR
        xor bx,bx
        call rdin
        mov ax,[cs:rf_lo]
        mov dx,[cs:rf_hi]
        mov cx,[cs:pLo]
        mov di,B_REF
        call rdin
        push ds
        push es
        mov ax,SB
        mov ds,ax
        mov es,ax

        mov ax,[cs:qcp]
        call pts
        mov word [cs:bestlo],0xFFFF
        mov word [cs:besthi],0xFFFF
        mov word [cs:bestp],0
        xor si,si
.c:     cmp si,[cs:span]
        ja .ce
        call try
        add si,[cs:qcs]
        jmp short .c
.ce:
        mov ax,[cs:qfp]
        call pts
        mov bx,[cs:bestp]
        mov word [cs:bestlo],0xFFFF
        mov word [cs:besthi],0xFFFF
        mov si,bx
        sub si,[cs:qf]
        jnc .f1
        xor si,si
.f1:    add bx,[cs:qf]
        cmp bx,[cs:span]
        jbe .f2
        mov bx,[cs:span]
.f2:    mov [cs:fend],bx
.fl:    cmp si,[cs:fend]
        ja .fe
        call try
        inc si
        jmp short .fl
.fe:    pop es
        pop ds
        mov ax,[cs:bestp]
        xor dx,dx
        add ax,[cs:lo_lo]
        adc dx,[cs:lo_hi]
        mov [cs:p_lo],ax
        mov [cs:p_hi],dx
        ret

onget:  push es
        push bx
        mov bx,ASEG
        mov es,bx
        mov bx,si
        shl bx,2
        mov ax,[es:bx+AOFF]
        mov dx,[es:bx+AOFF+2]
        pop bx
        pop es
        ret

attack: cmp word [cs:non],0
        je .no
.sk:    mov si,[cs:ki_]
        cmp si,[cs:non]
        jae .no
        call onget
        mov cx,[bp-0x320]
        mov bx,[bp-0x31e]
        call muldiv
        sub ax,[cs:so_lo]
        sbb dx,[cs:so_hi]
        jns .t
        inc word [cs:ki_]
        jmp short .sk
.t:     or dx,dx
        jnz .no
        mov cx,[cs:pHs]
        shr cx,1
        cmp ax,cx
        jb .no
        add cx,[cs:pHs]
        cmp ax,cx
        jae .no
        push ax
        call onget
        mov bx,ax
        mov cx,dx
        add bx,TA
        adc cx,0
        mov [cs:guard_lo],bx
        mov [cs:guard_hi],cx
        pop bx
        sub ax,bx
        sbb dx,0
        mov bx,[cs:NIlo]
        mov cx,[cs:NIhi]
        sub bx,[cs:pL]
        sbb cx,0
        call min32
        xor bx,bx
        xor cx,cx
        call max32
        mov [cs:p_lo],ax
        mov [cs:p_hi],dx
        inc word [cs:ki_]
        stc
        ret
.no:    clc
        ret

hiatk:  mov si,[cs:ki_]
        cmp si,[cs:non]
        jae .x
        push ax
        push dx
        call onget
        sub ax,[cs:pL]
        sbb dx,0
        add ax,TP
        adc dx,0
        mov bx,ax
        mov cx,dx
        cmp dx,[cs:lo_hi]
        jl .k
        jg .m
        cmp ax,[cs:lo_lo]
        jb .k
.m:     pop dx
        pop ax
        jmp min32
.k:     pop dx
        pop ax
.x:     ret

omx:    dw 0
opass:  db 0
obl:    dw 0,0
olast:  dw 0,0
oring:  dw 0,0,0,0
ondet:  mov word [cs:omx],0
        mov byte [cs:opass],1
        call oscan
        shr word [cs:omx],6
        mov byte [cs:opass],2
oscan:  push es
        push cs
        pop es
        xor ax,ax
        mov di,obl
        mov cx,8
        cld
        rep stosw
        pop es
.c:     mov ax,[cs:obl]
        mov dx,[cs:obl+2]
        mov cx,2048
        mov di,B_SR
        xor bx,bx
        call rdin
        xor si,si
.b:     mov ax,[cs:obl]
        mov dx,[cs:obl+2]
        add ax,256
        adc dx,0
        cmp dx,[cs:NIhi]
        ja .x
        jb .e
        cmp ax,[cs:NIlo]
        ja .x
.e:     push ds
        mov ax,SB
        mov ds,ax
        lea di,[si+B_SR]
        mov bx,[di]
        sar bx,1
        xor dx,dx
        mov cx,127
.s:     add di,4
        mov ax,[di]
        sar ax,1
        push ax
        sub ax,bx
        jns .a
        neg ax
.a:     shr ax,6
        add dx,ax
        pop bx
        loop .s
        pop ds
        cmp byte [cs:opass],1
        jne .p2
        cmp dx,[cs:omx]
        jbe .n
        mov [cs:omx],dx
        jmp .n
.p2:    mov ax,[cs:obl]
        or ax,[cs:obl+2]
        jz .n
        mov ax,[cs:omx]
        mov di,oring
        mov cx,4
.r:     cmp ax,[cs:di]
        jae .r1
        mov ax,[cs:di]
.r1:    add di,2
        loop .r
        cmp ax,0x3FFF
        ja .n
        shl ax,2
        cmp dx,ax
        jbe .n
        mov cx,[cs:non]
        cmp cx,MAXON
        jae .n
        jcxz .st
        mov ax,[cs:obl]
        mov bx,[cs:obl+2]
        sub ax,[cs:olast]
        sbb bx,[cs:olast+2]
        jnz .st
        cmp ax,4096
        jb .n
.st:    push es
        push si
        mov ax,ASEG
        mov es,ax
        mov si,cx
        shl si,2
        mov ax,[cs:obl]
        mov bx,[cs:obl+2]
        mov [es:si+AOFF],ax
        mov [es:si+AOFF+2],bx
        mov [cs:olast],ax
        mov [cs:olast+2],bx
        pop si
        pop es
        inc word [cs:non]
.n:     mov ax,[cs:oring+2]
        mov [cs:oring],ax
        mov ax,[cs:oring+4]
        mov [cs:oring+2],ax
        mov ax,[cs:oring+6]
        mov [cs:oring+4],ax
        mov [cs:oring+6],dx
        add word [cs:obl],256
        adc word [cs:obl+2],0
        add si,512
        cmp si,4096
        jb .b
        jmp .c
.x:     ret

span:   dw 0
fend:   dw 0

pts:    mov cx,[cs:pLo]
        push ax
        xchg ax,cx
        xor dx,dx
        div cx
        or ax,ax
        jnz .s
        inc ax
.s:     shl ax,1
        mov [cs:stp2],ax
        pop ax
        cmp ax,[cs:pLo]
        jbe .c
        mov ax,[cs:pLo]
.c:     mov [cs:cnt],ax
        ret

try:    push si
        shl si,1
        add si,B_SR
        mov di,B_REF
        xor bx,bx
        xor dx,dx
        call sad
        pop si
        jc .x
        cmp dx,[cs:besthi]
        jb .t
        ja .x
        cmp bx,[cs:bestlo]
        jae .x
.t:     mov [cs:bestlo],bx
        mov [cs:besthi],dx
        mov [cs:bestp],si
.x:     ret

max32:  cmp dx,cx
        jg .x
        jl .t
        cmp ax,bx
        jae .x
.t:     mov ax,bx
        mov dx,cx
.x:     ret
min32:  cmp dx,cx
        jl .x
        jg .t
        cmp ax,bx
        jbe .x
.t:     mov ax,bx
        mov dx,cx
.x:     ret

bestlo: dw 0
besthi: dw 0
bestp:  dw 0
stp2:   dw 0
cnt:    dw 0
sad:    push bp
        mov bp,[cs:stp2]
        mov cx,[cs:cnt]
        shr cx,3
.blk:
        mov ax,[si]
        sub ax,[es:di]
        jo .o0
        jns .p0
        neg ax
.p0:    add bx,ax
        adc dx,0
        add si,bp
        add di,bp
        mov ax,[si]
        sub ax,[es:di]
        jo .o1
        jns .p1
        neg ax
.p1:    add bx,ax
        adc dx,0
        add si,bp
        add di,bp
        mov ax,[si]
        sub ax,[es:di]
        jo .o2
        jns .p2
        neg ax
.p2:    add bx,ax
        adc dx,0
        add si,bp
        add di,bp
        mov ax,[si]
        sub ax,[es:di]
        jo .o3
        jns .p3
        neg ax
.p3:    add bx,ax
        adc dx,0
        add si,bp
        add di,bp
        mov ax,[si]
        sub ax,[es:di]
        jo .o4
        jns .p4
        neg ax
.p4:    add bx,ax
        adc dx,0
        add si,bp
        add di,bp
        mov ax,[si]
        sub ax,[es:di]
        jo .o5
        jns .p5
        neg ax
.p5:    add bx,ax
        adc dx,0
        add si,bp
        add di,bp
        mov ax,[si]
        sub ax,[es:di]
        jo .o6
        jns .p6
        neg ax
.p6:    add bx,ax
        adc dx,0
        add si,bp
        add di,bp
        mov ax,[si]
        sub ax,[es:di]
        jo .o7
        jns .p7
        neg ax
.p7:    add bx,ax
        adc dx,0
        add si,bp
        add di,bp
        cmp dx,[cs:besthi]
        ja .stop
        jb .nx
        cmp bx,[cs:bestlo]
        ja .stop
.nx:    dec cx
        jz .end
        jmp .blk
.end:   pop bp
        clc
        ret
.stop:  pop bp
        stc
        ret
.o0:    test ax,ax
        js .p0
        neg ax
        jmp .p0
.o1:    test ax,ax
        js .p1
        neg ax
        jmp .p1
.o2:    test ax,ax
        js .p2
        neg ax
        jmp .p2
.o3:    test ax,ax
        js .p3
        neg ax
        jmp .p3
.o4:    test ax,ax
        js .p4
        neg ax
        jmp .p4
.o5:    test ax,ax
        js .p5
        neg ax
        jmp .p5
.o6:    test ax,ax
        js .p6
        neg ax
        jmp .p6
.o7:    test ax,ax
        js .p7
        neg ax
        jmp .p7
