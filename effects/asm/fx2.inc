%include "fx2tab.inc"
IOS     equ 0x5000
BLK     equ 256
DLS     equ 0xA2AE

m_ip:   dw 0
m_cs:   dw 0
fxsel:  pop word [cs:m_ip]
        pop word [cs:m_cs]
        mov ax,[bp-0x31c]
        cmp ax,7
        jb .o
        push bx
        push cx
        push dx
        push si
        push di
        push es
        sub ax,7
        call page
        pop es
        pop di
        pop si
        pop dx
        pop cx
        pop bx
        mov word [cs:m_ip],0x05B4
        mov ax,[bp-0x31c]
.o:     push word [cs:m_cs]
        push word [cs:m_ip]
        cmp ax,4
        retf

FSZ     equ 16
FV      equ 10
RVF:    dw l_size,  2,12, 0,100, 60,0, 86
        dw l_decay,122,12,0,100, 60,0,206
        dw l_damp,  2,22, 0,100, 40,0, 86
        dw l_pre, 122,22, 0, 40, 10,0,206
        dw l_mix,   2,32, 0,100, 30,0, 86
l_size: db 'SIZE',0
l_decay: db 'DECAY',0
l_damp: db 'DAMP',0
l_pre:  db 'PRE-DLY ms',0
l_mix:  db 'MIX %',0
l_no:   db 0
s_rv:   db 'REVERB',0
s_eq:   db 'EQ',0
s_keys: db 'PROCESS',0,0,'PLAY/STOP',0,'BACK',0
s_calc: db 'CALCULATING ',0
s_done: db 'NEW SOUND CREATED',0
s_err:  db 'NOT ENOUGH MEMORY',0
s_nos:  db 'NO SOUND',0
s_busy: db 'STOP AUDIO FIRST',0
s_cncl: db 'CANCELLED',0
s_pv:   db 'PREVIEW',0

kind:   dw 0
fsel:   dw 0
nfld:   dw 0
ftab:   dw 0
msg:    dw 0
pct:    dw -1
tslot:  dw -1
dirty:  db 1

fadr:   mov si,bx
        shl si,4
        add si,[cs:ftab]
        ret

page:   mov [cs:kind],ax
        mov word [cs:ftab],RVF
        mov word [cs:nfld],5
        mov word [cs:cw],118
        or ax,ax
        jz .k
        jmp eqpage
.k:     mov word [cs:fsel],0
        mov word [cs:msg],0
        mov word [cs:pct],-1
        mov byte [cs:dirty],1
.loop:  call draw
.key:   call getkey
        jz .key
        cmp al,0x75
        jne .k1
        call 0xCFC6:0x0D93
        call freetmp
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
.k2:    cmp al,0x78
        jne .k3
        call 0xCFC6:0x0D93
        call freetmp
        mov byte [cs:full],1
        call run
        jmp .loop
.k3:    mov bx,[cs:fsel]
        cmp al,0x3C
        je .prv
        cmp al,0x3E
        je .nxt
        cmp al,0x5E
        je .up
        cmp al,0x21
        je .dn
        mov cx,1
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
.up:    sub bx,2
        cmp word [cs:kind],0
        je .fs
        sub bx,2
        jmp short .fs
.dn:    add bx,2
        cmp word [cs:kind],0
        je .fs
        add bx,2
        jmp short .fs
.prv:   dec bx
        jmp short .fs
.nxt:   inc bx
.fs:    cmp bx,[cs:nfld]
        jae .key
        mov [cs:fsel],bx
        jmp .loop
.chg:   call fadr
        mov ax,[cs:si+FV]
        add ax,cx
        cmp ax,[cs:si+6]
        jl .key
        cmp ax,[cs:si+8]
        jg .key
        mov [cs:si+FV],ax
        mov byte [cs:dirty],1
        jmp .loop

getkey: xor ax,ax
        or al,[cs:pk]
        jz .n
        mov byte [cs:pk],0
        ret
.n:     cmp word [0x12BE],0
        jne .r
        cmp byte [0xD6AB],0
        je .x
.r:     push ds
        push word 0xD69A
        call 0xD6E0:0x001B
        add sp,4
        and ax,0xFF
.x:     ret

pk:     db 0

freetmp:
        cmp word [cs:tslot],-1
        je .x
        push word 0
        push word 0
        push word [cs:tslot]
        call 0xD0C0:0x0B19
        add sp,6
        mov word [cs:tslot],-1
.x:     ret

preview:
        cmp byte [cs:dirty],0
        jne .calc
        cmp word [cs:tslot],-1
        jne .play
.calc:  call freetmp
        mov byte [cs:full],0
        call run
        cmp word [cs:tslot],-1
        je .x
        mov byte [cs:dirty],0
.play:  push word [cs:tslot]
        call 0xCFC6:0x0CE9
        add sp,2
.x:     ret

txt:    push ax
        push si
.c:     mov al,[cs:si]
        or al,al
        jz .x
        call 0xF080:0xE6E7
        add bx,6
        inc si
        jmp short .c
.x:     pop si
        pop ax
        ret

pset:   push ax
        push cx
        push si
        mov si,dx
        imul si,si,30
        mov ax,bx
        shr ax,3
        add si,ax
        mov cl,bl
        and cl,7
        mov al,1
        shl al,cl
        or [ss:bp+si-0xC80],al
        pop si
        pop cx
        pop ax
        ret

cw:     dw 0
inv:    pusha
        mov cx,9
.r:     push cx
        push bx
        mov cx,[cs:cw]
.p:     push cx
        mov cl,bl
        and cl,7
        mov al,1
        shl al,cl
        mov si,dx
        imul si,si,30
        mov di,bx
        shr di,3
        add si,di
        xor [ss:bp+si-0xC80],al
        inc bx
        pop cx
        loop .p
        pop bx
        pop cx
        inc dx
        loop .r
        popa
        ret

nbuf:   times 8 db 0

num:    push ax
        push bx
        push dx
        mov si,nbuf+7
        mov byte [cs:si],0
        mov bl,0
        or cl,cl
        jz .p
        or ax,ax
        jz .p
        mov bl,'+'
        jns .p
        mov bl,'-'
        neg ax
.p:     push bx
        mov bx,10
.d:     xor dx,dx
        div bx
        dec si
        add dl,'0'
        mov [cs:si],dl
        or ax,ax
        jnz .d
        pop bx
        or bl,bl
        jz .x
        dec si
        mov [cs:si],bl
.x:     pop dx
        pop bx
        pop ax
        ret

fval:   push bx
        call .v
        pop bx
        ret
.v:     mov ax,[cs:di+FV]
        mov cx,[cs:di+12]
        cmp cx,1
        ja .t
        call num
        ret
.t:     ret

draw:   cmp word [cs:kind],0
        je .r
        jmp eqdraw
.r:     call 0xF080:0xE6E3
        mov si,s_rv
        cmp word [cs:kind],0
        je .t
        mov si,s_eq
.t:     mov bx,4
        xor dx,dx
        call txt
        mov bx,60
        mov si,[cs:msg]
        or si,si
        jz .nm
        call txt
        mov ax,[cs:pct]
        or ax,ax
        js .f
        xor cl,cl
        call num
        call txt
        mov al,'%'
        call 0xF080:0xE6E7
        jmp short .f
.nm:    cmp word [bp-0x14],0
        je .f
        push es
        mov ax,DLS
        mov es,ax
        mov si,[bp-0x16]
        mov cx,16
.n:     mov al,[es:si]
        or al,al
        jz .ne
        call 0xF080:0xE6E7
        add bx,6
        inc si
        loop .n
.ne:    pop es
.f:     xor bx,bx
.fl:    cmp bx,[cs:nfld]
        jae .fe
        push bx
        call fadr
        mov di,si
        mov bx,[cs:di+2]
        mov dx,[cs:di+4]
        mov si,[cs:di]
        call txt
        mov bx,[cs:di+14]
        call fval
        call txt
        pop bx
        cmp bx,[cs:fsel]
        jne .ns
        push bx
        mov bx,[cs:di+2]
        sub bx,2
        dec dx
        call inv
        pop bx
.ns:    inc bx
        jmp .fl
.fe:
.sk:    mov si,s_keys
        xor bx,bx
.s1:    push bx
        mov dx,0x37
        mov cx,60
        mov di,9
        call 0xF080:0xE6EF
        add bx,3
        inc dx
        call txt
.s2:    mov al,[cs:si]
        inc si
        or al,al
        jnz .s2
        pop bx
        add bx,60
        cmp bx,240
        jb .s1
        call 0xF080:0xE6F3
        ret

full:   db 0
sst:    db 0
ost:    db 0
inlo:   dw 0
inhi:   dw 0
srclo:  dw 0
srchi:  dw 0
srRlo:  dw 0
srRhi:  dw 0
outlo:  dw 0
outhi:  dw 0
allo:   dw 0
alhi:   dw 0
dlo:    dw 0
dhi:    dw 0
slot:   dw 0
posl:   dw 0
posh:   dw 0
fxnb:   dw 0
nmb:    times 20 db 0

%macro MSG 1
        mov word [cs:msg],%1
%endmacro
run:    mov word [cs:pct],-1
        cmp word [bp-0x14],0
        je .nos
        cmp word [bp-0x1a],0
        jne .nos
        mov ax,[bp-0x2e]
        mov dx,[bp-0x2c]
        sub ax,[bp-0x2a]
        sbb dx,[bp-0x28]
        jc .nos
        mov bx,ax
        or bx,dx
        jnz .s
.nos:   MSG s_nos
        ret
.s:     mov [cs:inlo],ax
        mov [cs:inhi],dx
        push es
        mov ax,DLS
        mov es,ax
        mov si,[bp-0x16]
        mov ax,[es:si+0x20]
        mov dx,[es:si+0x22]
        add ax,[bp-0x2a]
        adc dx,[bp-0x28]
        mov [cs:srclo],ax
        mov [cs:srchi],dx
        mov ax,[es:si+0x1c]
        mov [cs:srRlo],ax
        mov ax,[es:si+0x1e]
        mov [cs:srRhi],ax
        pop es
        cmp word [cs:kind],0
        je .src
        mov ax,[cs:hbl]
        mov dx,[cs:hbh]
        add ax,HDR
        adc dx,0
        add ax,[bp-0x2a]
        adc dx,[bp-0x28]
        mov [cs:srclo],ax
        mov [cs:srchi],dx
.src:
        mov al,0
        cmp word [bp-0x1c],0
        je .m
        mov al,1
.m:     mov [cs:sst],al
        cmp byte [cs:full],0
        jne .l
        cmp word [cs:kind],0
        je .rvc
        cmp word [cs:inhi],0
        jne .c2
        cmp word [cs:inlo],22050
        jbe .l
.c2:    mov word [cs:inlo],22050
        mov word [cs:inhi],0
        jmp .l
.rvc:
        cmp word [cs:inhi],1
        jb .l
        ja .cut
        cmp word [cs:inlo],0x5888
        jbe .l
.cut:   mov word [cs:inlo],0x5888
        mov word [cs:inhi],1
.l:     mov ax,[cs:inlo]
        mov dx,[cs:inhi]
        mov cl,[cs:sst]
        cmp word [cs:kind],0
        jne .eq
        add ax,44100
        adc dx,0
        cmp byte [cs:full],0
        je .t1
        add ax,44100
        adc dx,0
.t1:
        add ax,1
        adc dx,0
        and al,0xFE
        mov cl,1
.eq:    mov [cs:outlo],ax
        mov [cs:outhi],dx
        mov [cs:ost],cl
        or dx,dx
        jnz .a
        cmp ax,0x1B9
        jae .a
        mov ax,0x1B9
.a:     mov [cs:allo],ax
        mov [cs:alhi],dx

        call busy
        jnz .eb
        call 0xCFC6:0x0D93
        call 0xD1F7:0x0126
        or ax,ax
        jz .b1
.eb:    MSG s_busy
        ret
.b1:    inc byte [0x9757]
        call busy2
        jz .b2
        MSG s_busy
        jmp .rel
.b2:    MSG s_calc
        mov word [cs:pct],0
        cmp byte [cs:full],0
        jne .b3
        MSG s_pv
        mov word [cs:pct],-1
.b3:    call draw
        call 0xD0C0:0x086F
        call 0xD0C0:0x084D
        or ax,ax
        jz .em
        call 0xD0C0:0x0236
        mov bx,[cs:allo]
        mov cx,[cs:alhi]
        cmp byte [cs:ost],0
        je .f1
        shl bx,1
        rcl cx,1
        jc .em
.f1:    cmp dx,cx
        jb .em
        ja .f2
        cmp ax,bx
        jb .em
.f2:    call mkname
        jnc .f3
.em:    MSG s_err
        jmp .rel
.f3:    xor ax,ax
        mov al,[cs:ost]
        push ax
        push word [cs:alhi]
        push word [cs:allo]
        push cs
        push word nmb
        call 0xD0C0:0x0611
        add sp,10
        or ax,ax
        js .em
        mov [cs:slot],ax
        mov cx,0x24
        mul cx
        add ax,0x4800
        mov bx,ax
        push es
        mov ax,DLS
        mov es,ax
        mov ax,[es:bx+0x20]
        mov [cs:dlo],ax
        mov ax,[es:bx+0x22]
        mov [cs:dhi],ax
        pop es
        xor ax,ax
        mov [cs:posl],ax
        mov [cs:posh],ax
        mov [cs:fxnb],ax
        cmp word [cs:kind],0
        jne .q
        call rvinit
        jmp short .bl
.q:     call eqinit
.bl:    call left
        jz .end
        push cx
        call inblk
        pop cx
        push cx
        cmp word [cs:kind],0
        jne .q2
        call rvblk
        jmp short .w
.q2:    pop cx
        push cx
        call eqrun
.w:     pop cx
        call outblk
        add [cs:posl],cx
        adc word [cs:posh],0
        cmp byte [cs:full],0
        jne .fl
        call getkey
        jz .bl
        mov [cs:pk],al
        push word 0
        push word 0
        push word [cs:slot]
        call 0xD0C0:0x0B19
        add sp,6
        MSG 0
        jmp .rel
.fl:    inc word [cs:fxnb]
        test word [cs:fxnb],31
        jnz .bl
        call getkey
        jz .pg
        cmp al,0x75
        jne .pg
        push word 0
        push word 0
        push word [cs:slot]
        call 0xD0C0:0x0B19
        add sp,6
        MSG s_cncl
        mov word [cs:pct],-1
        jmp .rel
.pg:    call .pg2
        jmp .bl
.pg2:   mov ax,[cs:posl]
        mov dx,[cs:posh]
        mov al,ah
        mov ah,dl
        mov cx,100
        mul cx
        mov bx,[cs:outlo]
        mov cx,[cs:outhi]
        mov bl,bh
        mov bh,cl
        inc bx
        div bx
        mov [cs:pct],ax
        call draw
        ret
.end:   push es
        mov ax,DLS
        mov es,ax
        mov si,[bp-0x16]
        mov ax,[cs:slot]
        mov cx,0x24
        mul cx
        add ax,0x4800
        mov bx,ax
        mov ax,[es:si+0x11]
        mov [es:bx+0x11],ax
        mov al,[es:si+0x12]
        mov [es:bx+0x12],al
        xor ax,ax
        mov [es:bx+0x14],ax
        mov [es:bx+0x16],ax
        mov ax,[cs:outlo]
        mov [es:bx+0x18],ax
        mov ax,[cs:outhi]
        mov [es:bx+0x1a],ax
        pop es
        mov word [cs:pct],-1
        cmp byte [cs:full],0
        jne .new
        mov ax,[cs:slot]
        mov [cs:tslot],ax
        MSG 0
        jmp short .rel
.new:   call .rel
        MSG s_done
        mov ax,[cs:slot]
        call 0xF080:0xE6F7
        mov ax,[cs:slot]
        mov dx,[bp-0x31e]
        call 0xF080:0x371B
        ret
.rel:   call 0xD1F7:0x00E3
        dec byte [0x9757]
        call 0xD1F7:0x012F
        ret

mkname: push es
        push ds
        push cs
        pop es
        mov di,nmb
        cld
        cmp byte [cs:full],0
        jne .n
        push cs
        pop ds
        mov si,s_pv
        mov cx,7
        rep movsb
        jmp short .tr
.n:     mov ax,DLS
        mov ds,ax
        mov si,[bp-0x16]
        mov cx,11
.c:     lodsb
        or al,al
        jz .e
        cmp al,' '
        jne .s
        mov al,'_'
.s:     stosb
        loop .c
.e:     cmp di,nmb
        jbe .tr
        cmp byte [es:di-1],'_'
        jne .tr
        dec di
        jmp short .e
.tr:    pop ds
        mov ax,'_R'
        mov bx,'V'
        cmp word [cs:kind],0
        je .k
        mov ax,'_E'
        mov bx,'Q'
.k:     stosw
        mov al,bl
        stosb
        mov [cs:dgp],di
        mov word [cs:dgn],1
.try:   mov di,[cs:dgp]
        mov ax,[cs:dgn]
        mov bl,10
        div bl
        add ax,'00'
        stosw
        mov byte [es:di],0
        push cs
        push word nmb
        call 0xD0C0:0x0D17
        add sp,4
        cmp ax,-4
        je .ok
        inc word [cs:dgn]
        cmp word [cs:dgn],99
        jbe .try
        stc
        pop es
        ret
.ok:    clc
        pop es
        ret
dgp:    dw 0
dgn:    dw 0

left:   mov ax,[cs:outlo]
        mov dx,[cs:outhi]
        sub ax,[cs:posl]
        sbb dx,[cs:posh]
        or dx,dx
        jnz .f
        cmp ax,BLK
        jbe .n
.f:     mov ax,BLK
.n:     mov cx,ax
        or cx,cx
        ret

inblk:  push es
        mov ax,IOS
        mov es,ax
        xor di,di
        mov cx,BLK*2
        xor ax,ax
        cld
        rep stosw
        pop es
        mov ax,[cs:inlo]
        mov dx,[cs:inhi]
        sub ax,[cs:posl]
        sbb dx,[cs:posh]
        jc .x
        or dx,dx
        jnz .f
        cmp ax,BLK
        jbe .n
.f:     mov ax,BLK
.n:     or ax,ax
        jz .x
        mov cx,ax
        mov ax,[cs:posl]
        mov dx,[cs:posh]
        add ax,[cs:srclo]
        adc dx,[cs:srchi]
        xor di,di
        mov bl,1
        call dmx2
        cmp byte [cs:sst],0
        je .x
        add ax,[cs:srRlo]
        adc dx,[cs:srRhi]
        mov di,0x200
        call dmx2
.x:     ret

outblk: mov ax,[cs:posl]
        mov dx,[cs:posh]
        add ax,[cs:dlo]
        adc dx,[cs:dhi]
        mov di,0x400
        mov bl,0
        call dmx2
        cmp byte [cs:ost],0
        je .x
        add ax,[cs:allo]
        adc dx,[cs:alhi]
        mov di,0x600
        call dmx2
.x:     ret

dmx2:   pusha
        push es
        push ds
        xor bh,bh
        push bx
        push byte 0
        push cx
        push dx
        push ax
        push word IOS
        push di
        inc byte [0x9757]
        call 0xCF92:0x000C
        dec byte [0x9757]
        add sp,14
        pop ds
        pop es
        popa
        ret

%macro SATF 1
        jno %%o
        mov %1,0x7FFF
        js %%o
        mov %1,0x8000
%%o:
%endmacro

sat32:  push bx
        mov bx,ax
        sar bx,15
        cmp bx,dx
        pop bx
        je .x
        mov ax,0x7FFF
        or dx,dx
        jns .x
        mov ax,0x8000
.x:     ret

CBb:    dw 1116,1188,1277,1356
APb:    dw 278,220,289,232
cpt:    times 4 dw 0
cbs:    times 4 dw 0
cen:    times 4 dw 0
cfl:    times 4 dw 0
apt:    times 4 dw 0
abs_:   times 4 dw 0
aen:    times 4 dw 0
pdp:    dw 0
pdb:    dw 0
pde:    dw 0
fb:     dw 0
dmp:    dw 0
dmp1:   dw 0
wet:    dw 0
dry:    dw 0
inp:    dw 0
acc:    dw 0
d0l:    dw 0
d0h:    dw 0
d1l:    dw 0
d1h:    dw 0
wp:     dw 0,0

rvinit: mov ax,[cs:RVF+FV]
        shr ax,1
        add ax,50
        mov cx,ax
        xor di,di
        xor bx,bx
.cl:    mov ax,[cs:CBb+bx]
        mul cx
        push bx
        mov bx,100
        div bx
        shr ax,1
        pop bx
        mov [cs:cbs+bx],di
        mov [cs:cpt+bx],di
        shl ax,1
        add di,ax
        mov [cs:cen+bx],di
        mov word [cs:cfl+bx],0
        add bx,2
        cmp bx,8
        jb .cl
        xor bx,bx
.ap:    mov [cs:abs_+bx],di
        mov [cs:apt+bx],di
        mov ax,[cs:APb+bx]
        shl ax,1
        add di,ax
        mov [cs:aen+bx],di
        add bx,2
        cmp bx,8
        jb .ap
        mov [cs:pdb],di
        mov [cs:pdp],di
        mov ax,[cs:RVF+3*FSZ+FV]
        imul ax,ax,44
        add di,ax
        mov [cs:pde],di
        push es
        mov ax,DLS
        mov es,ax
        mov cx,di
        shr cx,1
        xor di,di
        xor ax,ax
        cld
        rep stosw
        pop es
        mov ax,[cs:RVF+FSZ+FV]
        imul ax,ax,92
        add ax,22938
        mov [cs:fb],ax
        mov ax,[cs:RVF+2*FSZ+FV]
        imul ax,ax,131
        mov [cs:dmp],ax
        mov bx,32767
        sub bx,ax
        mov [cs:dmp1],bx
        mov ax,[cs:RVF+4*FSZ+FV]
        imul ax,ax,327
        mov [cs:wet],ax
        mov ax,100
        sub ax,[cs:RVF+4*FSZ+FV]
        imul ax,ax,327
        mov [cs:dry],ax
        xor ax,ax
        mov [cs:wp],ax
        mov [cs:wp+2],ax
        ret

%macro COMB 1
        mov di,[cs:cpt+%1]
        mov ax,[di]
        add bp,ax
        SATF bp
        imul word [cs:dmp1]
        mov cx,ax
        mov bx,dx
        mov ax,[cs:cfl+%1]
        imul word [cs:dmp]
        add ax,cx
        adc dx,bx
        shl ax,1
        rcl dx,1
        mov [cs:cfl+%1],dx
        mov ax,dx
        imul word [cs:fb]
        shl ax,1
        rcl dx,1
        add dx,[cs:inp]
        SATF dx
        mov [di],dx
        add di,2
        cmp di,[cs:cen+%1]
        jb %%w
        mov di,[cs:cbs+%1]
%%w:    mov [cs:cpt+%1],di
%endmacro
%macro AP 1
        mov di,[cs:apt+%1]
        mov dx,[di]
        mov bx,dx
        sar bx,1
        add bx,ax
        SATF bx
        mov [di],bx
        sub dx,ax
        SATF dx
        mov ax,dx
        add di,2
        cmp di,[cs:aen+%1]
        jb %%w
        mov di,[cs:abs_+%1]
%%w:    mov [cs:apt+%1],di
%endmacro
%macro MIX 3
        imul word [cs:wet]
        add ax,[cs:%2]
        adc dx,[cs:%3]
        shl ax,1
        rcl dx,1
        mov [es:si+%1],dx
%endmacro

rvblk:  push ds
        push bp
        mov ax,DLS
        mov ds,ax
        mov ax,IOS
        mov es,ax
        inc cx
        shr cx,1
        xor si,si
.s:     push cx
        mov ax,[es:si]
        mov bx,[es:si+2]
        cmp byte [cs:sst],0
        je .m
        sar ax,1
        mov dx,[es:si+0x200]
        sar dx,1
        add ax,dx
        sar bx,1
        mov dx,[es:si+0x202]
        sar dx,1
        add bx,dx
.m:     push ax
        imul word [cs:dry]
        mov [cs:d0l],ax
        mov [cs:d0h],dx
        mov ax,bx
        imul word [cs:dry]
        mov [cs:d1l],ax
        mov [cs:d1h],dx
        pop ax
        sar ax,1
        sar bx,1
        add ax,bx
        mov di,[cs:pdp]
        cmp di,[cs:pde]
        je .np
        xchg ax,[di]
        add di,2
        cmp di,[cs:pde]
        jb .p1
        mov di,[cs:pdb]
.p1:    mov [cs:pdp],di
.np:    sar ax,4
        mov [cs:inp],ax
        xor bp,bp
        COMB 0
        COMB 2
        COMB 4
        COMB 6
        mov [cs:acc],bp
        mov ax,bp
        AP 0
        AP 2
        add ax,ax
        SATF ax
        mov bx,ax
        sar bx,1
        mov dx,[cs:wp]
        sar dx,1
        add bx,dx
        mov [cs:wp],ax
        push ax
        mov ax,bx
        MIX 0x400,d0l,d0h
        pop ax
        MIX 0x402,d1l,d1h
        mov ax,[cs:acc]
        AP 4
        AP 6
        add ax,ax
        SATF ax
        mov bx,ax
        sar bx,1
        mov dx,[cs:wp+2]
        sar dx,1
        add bx,dx
        mov [cs:wp+2],ax
        push ax
        mov ax,bx
        MIX 0x600,d0l,d0h
        pop ax
        MIX 0x602,d1l,d1h
        add si,4
        pop cx
        dec cx
        jz .x
        jmp .s
.x:     pop bp
        pop ds
        ret

%include "eq4.inc"
%include "hs.inc"
