%include "fx2tab.inc"
IOS     equ 0x5000
BLK     equ 256
DLS     equ 0xA2AE

m_ip:   dw 0
m_cs:   dw 0
fxsel:  pop word [cs:m_ip]
        pop word [cs:m_cs]
        mov ax,[bp-0x31c]
        or ax,ax
        jnz .s
        mov ax,9
        jmp short .p
.s:     cmp ax,7
        jb .o
.p:     push bx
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
TSF:    dw l_from,  2,12,40,240,120,0, 86
        dw l_to,    2,22,40,240,120,0, 86
        dw l_q,     2,32, 0,  1,  1,6, 86
l_from: db 'FROM BPM',0
l_to:   db 'TO BPM',0
l_q:    db 'QUALITY',0
s_fast: db 'FAST',0
s_high: db 'HIGH',0
s_ts:   db 'TIME STRETCH',0
s_sbpm: db 'SET BPM 40-240',0
s_rng:  db 'RANGE 50-200%',0
l_size: db 'SIZE',0
l_decay: db 'DECAY',0
l_damp: db 'DAMP',0
l_pre:  db 'PRE-DLY ms',0
l_mix:  db 'MIX %',0
l_no:   db 0
s_rv:   db 'REVERB',0
s_eq:   db 'EQ',0
s_keys: db 'PROCESS',0,0,'PLAY/STOP',0,'BACK',0
s_keyk: db 'PROCESS',0,'KEEP',0,'PLAY/STOP',0,'BACK',0
s_res:  db 'PLAY:RESULT  KEEP:NEW SOUND',0
s_calc: db 'CALCULATING ',0
s_err:  db 'NOT ENOUGH MEMORY',0
s_nos:  db 'NO SOUND',0
s_busy: db 'STOP AUDIO FIRST',0
s_cncl: db 'CANCELLED',0

kind:   dw 0
fsel:   dw 0
nfld:   dw 0
ftab:   dw 0
msg:    dw 0
pct:    dw -1
tslot:  dw -1
tpv:    db 0
tcl:    db 0
dirty:  db 1

fadr:   mov si,bx
        shl si,4
        add si,[cs:ftab]
        ret

page:   mov [cs:kind],ax
        mov word [cs:ftab],RVF
        mov word [cs:nfld],5
        mov word [cs:cw],118
        cmp ax,1
        jne .r
        jmp eqpage
.r:     jb .k
        mov word [cs:ftab],TSF
        mov word [cs:nfld],3
        call tsinit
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
.kx:    ret
.k1:    mov word [cs:msg],0
        cmp word [cs:kind],2
        jne .k1b
        call tskey
        jc .kx
        jz .loop
.k1b:   cmp al,0x79
        jne .k1c
        call fxkeep
        jc .kx
        jmp .loop
.k1c:   cmp al,0x7A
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
        call process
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
.up:    dec bx
        cmp word [cs:kind],2
        je .fs
        dec bx
        jmp short .fs
.dn:    inc bx
        cmp word [cs:kind],2
        je .fs
        inc bx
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
        call tsdirty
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
        mov byte [cs:tpv],0
.x:     ret

PVSEG   equ 0x0DDF
PV_C    equ 0x0004
PV_K    equ 0x0005
PV_S    equ 0x0006
PV_B    equ 0x0008
PVNLO   equ 0xB110
PVNHI   equ 0x0002
ph_ip:  dw 0
ph_cs:  dw 0
playhook:
        add sp,4
        push bp
        mov bp,sp
        cmp word [bp+2],0x125C
        jne .org
        cmp word [bp+4],0x7400
        jne .org
        mov bp,[bp]
        cmp word [bp-0x274],2
        jb .org
        cmp word [bp-0x31a],-1
        je .calc
        cmp word [bp-0x266],0
        je .org
        call pvdrop
.calc:  pop bp
        pusha
        push ds
        push es
        call r55pv
        cmp word [bp-0x2dc],0
        jne .np
        mov ax,[bp-0x31a]
        cmp ax,-1
        je .np
        push es
        mov bx,PVSEG
        mov es,bx
        cmp byte [es:PV_K],0
        je .e4
        mov [es:PV_S],ax
        mov [es:PV_B],bp
        mov bx,DLS
        mov es,bx
        mov bx,0x24
        mul bx
        mov bx,ax
        cmp word [es:bx+0x4800+0x1A],PVNHI
        jb .e4
        ja .e3
        cmp word [es:bx+0x4800+0x18],PVNLO
        jbe .e4
.e3:    mov word [es:bx+0x4800+0x18],PVNLO
        mov word [es:bx+0x4800+0x1A],PVNHI
.e4:    pop es
        push word [bp-0x31a]
        push cs
        call orgplay
        add sp,2
.np:    pop es
        pop ds
        popa
        pop word [cs:ph_ip]
        pop word [cs:ph_cs]
        add sp,2
        push word [cs:ph_cs]
        push word 0x12BA
        retf
.org:   pop bp
        jmp orgplay

pvm:    db 0
r55pv:  mov byte [cs:pvm],1
        jmp short r55pr
r55all: mov byte [cs:pvm],0
r55pr:  push es
        mov ax,PVSEG
        mov es,ax
        mov al,[cs:pvm]
        mov [es:PV_C],al
        C74 0x12CE
        call 0xF800:0x2797
        call 0xB99A:0x0013
        mov [bp-0x2c4],ax
        mov ax,PVSEG
        mov es,ax
        mov byte [es:PV_C],0
        pop es
        ret

pvdrop: pusha
        push es
        xor ax,ax
        push ax
        push ax
        push word [bp-0x31a]
        call 0xD0C0:0x0B19
        add sp,6
        mov word [bp-0x31a],-1
        mov ax,PVSEG
        mov es,ax
        mov word [es:PV_S],-1
        pop es
        popa
        ret

keephook: push es
        push bx
        mov bx,PVSEG
        mov es,bx
        cmp ax,[es:PV_S]
        jne .o
        cmp bp,[es:PV_B]
        jne .o
        pop bx
        pop es
        mov [bp-0x31a],ax
        call pvdrop
        pusha
        push ds
        push es
        call r55all
        pop es
        pop ds
        popa
        cmp word [bp-0x2dc],0
        jne .no
        mov ax,[bp-0x31a]
        cmp ax,-1
        je .no
        mov dx,[bp-0x31e]
        mov word [bp-0x31a],-1
        jmp 0xC887:0x1C6E
.no:    mov ax,1
        retf
.o:     pop bx
        pop es
        jmp 0xC887:0x1C6E

orgplay:
        push bp
        mov bp,sp
        sub sp,0x24
        jmp 0xCFC6:0x0CEF

process:
        cmp word [cs:kind],2
        jne .e
        jmp tskeep
.e:     call 0xCFC6:0x0D93
        cmp byte [cs:dirty],0
        jne .c
        cmp byte [cs:tpv],0
        jne .c
        cmp word [cs:tslot],-1
        jne .r
.c:     call freetmp
        mov byte [cs:full],2
        call run
        cmp word [cs:tslot],-1
        je .x
        mov byte [cs:dirty],0
.r:     cmp word [cs:kind],1
        jne .x
        mov word [cs:msg],s_res
.x:     ret

fxkeep: cmp byte [cs:tpv],0
        je .k
        call process
.k:     cmp byte [cs:dirty],0
        jne .n
        cmp word [cs:tslot],-1
        je .n
        call 0xCFC6:0x0D93
        mov ax,[cs:tslot]
        mov word [cs:tslot],-1
        mov byte [cs:dirty],1
        mov dx,[bp-0x31e]
        call 0xF080:0x3715
        or ax,ax
        jz .lv
        cmp ax,0x75
        je .lv
.n:     clc
        ret
.lv:    stc
        ret

preview:
        cmp word [cs:kind],2
        jne .e
        jmp tsplay
.e:     cmp byte [cs:dirty],0
        jne .calc
        cmp word [cs:tslot],-1
        jne .play
.calc:  call freetmp
        mov byte [cs:full],0
        call run
        cmp word [cs:tslot],-1
        je .x
        mov al,[cs:tcl]
        mov [cs:tpv],al
        mov byte [cs:dirty],0
        cmp word [cs:kind],1
        jne .play
        mov word [cs:msg],s_res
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
.t:     mov si,s_fast
        or ax,ax
        jz .x
        mov si,s_high
.x:     ret

draw:   cmp word [cs:kind],1
        jne .r
        jmp eqdraw
.r:     call 0xF080:0xE6E3
        mov si,s_rv
        mov cx,60
        cmp word [cs:kind],0
        je .t
        mov si,s_ts
        mov cx,84
.t:     mov bx,4
        xor dx,dx
        push cx
        call txt
        pop bx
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
        cmp word [cs:tslot],-1
        je .s0
        mov si,s_res
        mov bx,4
        mov dx,44
        call txt
        mov si,s_keyk
.s0:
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
.s:     mov byte [cs:tcl],0
        cmp byte [cs:full],0
        jne .s1
        cmp dx,PVNHI
        jb .s1
        ja .s0
        cmp ax,PVNLO
        jbe .s1
.s0:    mov ax,PVNLO
        mov dx,PVNHI
        mov byte [cs:tcl],1
.s1:    mov [cs:inlo],ax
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
        mov al,0
        cmp word [bp-0x1c],0
        je .m
        mov al,1
.m:     mov [cs:sst],al
        mov ax,[cs:inlo]
        mov dx,[cs:inhi]
        mov cl,[cs:sst]
        cmp word [cs:kind],0
        jne .eq
        cmp byte [cs:tcl],0
        jne .pve
        add ax,44100
        adc dx,0
        add ax,44100
        adc dx,0
.pve:   add ax,1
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
        call draw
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
        inc word [cs:fxnb]
        test word [cs:fxnb],7
        jnz .bl
        call getkey
        jz .pg
        cmp byte [cs:full],0
        jne .fl
        cmp al,0x7A
        je .ab
        mov [cs:pk],al
        jmp short .ab
.fl:    cmp al,0x75
        jne .pg
.ab:    push word 0
        push word 0
        push word [cs:slot]
        call 0xD0C0:0x0B19
        add sp,6
        MSG s_cncl
        mov word [cs:pct],-1
        jmp .rel
.pg:    test word [cs:fxnb],31
        jnz .bl
        call .pg2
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
        call pdraw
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
        mov ax,[cs:slot]
        mov [cs:tslot],ax
        MSG 0
.rel:   call 0xD1F7:0x00E3
        dec byte [0x9757]
        call 0xD1F7:0x012F
        ret

pdraw:  push es
        push ss
        pop es
        lea di,[bp-0xC80]
        mov cx,9*30/2
        xor ax,ax
        cld
        rep stosw
        pop es
        mov si,s_rv
        mov bx,4
        mov cx,60
        cmp word [cs:kind],1
        jb .t
        mov si,s_ts
        mov cx,84
        ja .t
        mov si,s_eq
        xor bx,bx
        mov cx,30
.t:     xor dx,dx
        push cx
        call txt
        pop bx
        xor dx,dx
        mov si,[cs:msg]
        call txt
        mov ax,[cs:pct]
        or ax,ax
        js .f
        xor cl,cl
        call num
        call txt
        mov al,'%'
        call 0xF080:0xE6E7
.f:     call 0xF080:0xE6F3
        ret

mkname: push es
        push ds
        push cs
        pop es
        mov di,nmb
        cld
        mov ax,DLS
        mov ds,ax
        mov si,[bp-0x16]
        mov cx,10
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
.try:   push cs
        pop es
        mov di,[cs:dgp]
        mov ax,[cs:dgn]
        mov bl,100
        div bl
        add al,'0'
        stosb
        mov al,ah
        xor ah,ah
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
        cmp word [cs:dgn],999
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
APb:    dw 139,110,144,116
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
wet:    dw 0
dry:    dw 0
inp:    dw 0
acc:    dw 0
xd:     times 8 dw 0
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
        shr ax,2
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
        imul ax,ax,22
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
        mov cx,[di]
        add bp,cx
        SATF bp
        mov ax,[cs:cfl+%1]
        sar ax,1
        mov bx,cx
        sar bx,1
        sub ax,bx
        imul word [cs:dmp]
        shl ax,1
        rcl dx,1
        shl ax,1
        rcl dx,1
        add dx,cx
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
%macro MIX 2
        imul word [cs:wet]
        add ax,[cs:xd+%2]
        adc dx,[cs:xd+%2+2]
        shl ax,1
        rcl dx,1
        mov [es:si+%1],dx
%endmacro

%macro WOUT 2
        add ax,ax
        SATF ax
        mov bx,ax
        sar bx,1
        mov dx,[cs:wp+%2]
        sar dx,1
        sub bx,dx
        sar bx,1
        mov cx,[cs:wp+%2]
        mov [cs:wp+%2],ax
        push ax
        mov ax,cx
        add ax,bx
        SATF ax
        mov cx,ax
        MIX %1,0
        mov ax,cx
        add ax,bx
        SATF ax
        mov cx,ax
        MIX %1+2,4
        mov ax,cx
        add ax,bx
        SATF ax
        MIX %1+4,8
        pop ax
        MIX %1+6,12
%endmacro

rvblk:  push ds
        push bp
        mov ax,DLS
        mov ds,ax
        mov ax,IOS
        mov es,ax
        add cx,3
        shr cx,2
        xor si,si
.s:     push cx
        xor cx,cx
        cmp byte [cs:sst],0
        jne .st
%assign j 0
%rep 4
        mov ax,[es:si+j*2]
        mov bx,ax
        sar bx,2
        add cx,bx
        imul word [cs:dry]
        mov [cs:xd+j*4],ax
        mov [cs:xd+j*4+2],dx
%assign j j+1
%endrep
        jmp .im
.st:
%assign j 0
%rep 4
        mov ax,[es:si+j*2]
        sar ax,1
        mov dx,[es:si+j*2+0x200]
        sar dx,1
        add ax,dx
        mov bx,ax
        sar bx,2
        add cx,bx
        imul word [cs:dry]
        mov [cs:xd+j*4],ax
        mov [cs:xd+j*4+2],dx
%assign j j+1
%endrep
.im:
        mov ax,cx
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
        WOUT 0x400,0
        mov ax,[cs:acc]
        AP 4
        AP 6
        WOUT 0x600,2
        add si,8
        pop cx
        dec cx
        jz .x
        jmp .s
.x:     pop bp
        pop ds
        ret

tsinit: mov word [bp-0x274],0
        mov word [bp-0x266],0
        mov word [bp-0x31a],-1
        mov word [bp-0x318],0
        mov word [bp-0x2da],0
        mov word [bp-0x2c4],0
        mov word [bp-0x2d6],0
        mov word [bp-0x264],1
        push es
        mov ax,0x7800
        mov es,ax
        xor ax,ax
        mov al,[es:0xB]
        pop es
        call bpmadj
        or ax,ax
        jz .x
        cmp ax,40
        jae .a
        mov ax,40
.a:     cmp ax,240
        jbe .b
        mov ax,240
.b:     mov [cs:TSF+FV],ax
        mov [cs:TSF+FSZ+FV],ax
.x:     ret

bpmadj: or ax,ax
        jz .x
        cmp ax,130
        jbe .p
        shr ax,1
.p:     push bx
        push cx
        push dx
        mov bx,ax
        call getP
        mov cx,dx
        mul bx
        add ax,0x8000
        adc dx,0
        mov ax,cx
        mov cx,dx
        mul bx
        add ax,cx
        pop dx
        pop cx
        pop bx
.x:     ret

getP:   push bx
        push es
        mov ax,DLS
        mov es,ax
        mov bx,[bp-0x16]
        mov al,[es:bx+0x12]
        pop es
        cbw
        xor dx,dx
        or ax,ax
        jns .p
        add ax,120
        dec dx
.p:     cmp ax,120
        jb .t
        sub ax,120
        inc dx
.t:     mov bx,ax
        shl bx,1
        mov ax,[cs:PT+bx]
        mov bx,dx
        mov dx,1
        cmp bx,0
        je .x
        jl .h
        shl ax,1
        rcl dx,1
        jmp short .x
.h:     shr dx,1
        rcr ax,1
.x:     pop bx
        ret
PT:     dw 0,380,761,1146,1532,1920,2311,2704,3099,3497,3897,4299,4704,5111,5520,5932,6346,6762,7181,7602,8026,8452,8880,9312,9745,10181,10620,11061,11505,11951,12400,12851,13305,13762,14222,14684,15148,15616,16086,16559
        dw 17034,17513,17994,18477,18964,19454,19946,20441,20939,21440,21944,22451,22961,23473,23989,24507,25029,25554,26081,26612,27146,27683,28223,28766,29312,29862,30414,30970,31529,32092,32657,33226,33798,34373,34952,35534,36120,36709,37301,37897
        dw 38496,39099,39705,40314,40928,41544,42165,42788,43416,44047,44682,45320,45963,46609,47258,47912,48569,49230,49895,50563,51236,51912,52593,53277,53965,54658,55354,56054,56759,57467,58179,58896,59617,60342,61071,61805,62542,63284,64031,64781

bpmshow:
        xor ax,ax
        mov al,[es:0xB]
        call bpmadj
        retf

ts_msg: cmp ax,0xFFFE
        jne .1
        MSG s_sbpm
        ret
.1:     cmp ax,0xFFFD
        jne .2
        MSG s_rng
        ret
.2:     cmp ax,0xFFFC
        jne .3
        MSG s_nos
        ret
.3:     cmp ax,0xFFFB
        jne .4
        MSG s_busy
        ret
.4:     cmp ax,0xFFF6
        jb .5
        cmp ax,0xFFFA
        ja .5
        MSG s_err
        ret
.5:     MSG s_cncl
        ret

tscalc: call 0xCFC6:0x0D93
        mov ax,[bp-0x16]
        mov [bp-0x2d4],ax
        mov ax,[cs:TSF+FV]
        mov [bp-0x320],ax
        mov ax,[cs:TSF+FSZ+FV]
        mov [bp-0x31e],ax
        mov ax,[cs:TSF+2*FSZ+FV]
        mov [bp-0x25e],ax
        mov word [bp-0x264],1
        mov word [bp-0x274],0
        mov word [bp-0x31a],-1
        call getP
        mov [cs:rsPl],ax
        mov [cs:rsPh],dx
        MSG s_calc
        mov word [cs:pct],-1
        call draw
        push cs
        call tsproc
        mov word [cs:pct],-1
        or ax,ax
        jz .ok
        call ts_msg
        cmp word [cs:msg],s_cncl
        je .c
        stc
        ret
.ok:    mov ax,[bp-0x31a]
        cmp ax,-1
        jne .r
        MSG s_cncl
.c:     call getkey
        stc
        ret
.r:     mov word [bp-0x31a],-1
        clc
        ret
tsplay: call tsclamp
        cmp word [cs:tslot],-1
        je .n
        cmp byte [cs:dirty],0
        je .pl
        call freetmp
.n:     mov ax,[bp-0x16]
        sub ax,0x4800
        mov bl,0x24
        div bl
        xor ah,ah
        push ax
        jmp short .go
.pl:    push word [cs:tslot]
.go:    call 0xCFC6:0x0CE9
        add sp,2
.x:     ret

tskeep: call 0xCFC6:0x0D93
        call tsclamp
        cmp byte [cs:dirty],0
        jne .c
        cmp word [cs:tslot],-1
        jne .x
.c:     call freetmp
        mov byte [cs:tsnew],0
        call tscalc
        jc .x
        mov [cs:tslot],ax
        mov byte [cs:dirty],0
        MSG 0
.x:     ret

tsdirty:
        mov byte [cs:tsdg],0
        call 0xCFC6:0x0D93
        call freetmp
.x:     ret
tsdg:   db 0

tskey:  mov bx,[cs:fsel]
        cmp al,0x30
        jb .e
        cmp al,0x39
        ja .e
        cmp bx,2
        jae .e
        call fadr
        sub al,0x30
        xor ah,ah
        cmp byte [cs:tsdg],0
        je .d1
        xchg ax,[cs:si+FV]
        imul ax,ax,10
        add [cs:si+FV],ax
        jmp short .d2
.d1:    mov [cs:si+FV],ax
.d2:    inc byte [cs:tsdg]
        cmp byte [cs:tsdg],3
        jb .dd
        call tsclamp
.dd:    mov byte [cs:dirty],1
        call 0xCFC6:0x0D93
        call freetmp
        jmp short .z
.e:     push ax
        call tsclamp
        pop ax
        cmp al,0x0D
        je .z
        cmp al,0x79
        jne .o
        cmp word [cs:tslot],-1
        je .z
        call 0xCFC6:0x0D93
        mov ax,[cs:tslot]
        mov dx,[cs:TSF+FSZ+FV]
        mov word [cs:tslot],-1
        call 0xF080:0x3715
        or ax,ax
        jz .lv
        cmp ax,0x75
        je .lv
.z:     xor ax,ax
        ret
.lv:    stc
        ret
.o:     or al,al
        ret
tsclamp:
        mov byte [cs:tsdg],0
        mov si,TSF
        call .c
        mov si,TSF+FSZ
.c:     mov ax,[cs:si+FV]
        cmp ax,40
        jge .a
        mov ax,40
.a:     cmp ax,240
        jle .b
        mov ax,240
.b:     mov [cs:si+FV],ax
        ret

tscur:  push ax
        call 0xF080:0xE6F7
        pop ax
        mov dx,[bp-0x31e]
        call 0xF080:0x371B
        ret

%include "eq5.inc"

rsf:    db 0
rsv:    dw 0
recstop: cmp ax,0x75
        jne .k
        call rsback
        retf
.k:     cmp ax,0x79
        jne .l
        cmp byte [0x5640],2
        jne .l
        cmp byte [cs:rsf],0
        jne .l
        push ax
        push bx
        push dx
        mov ax,[0x85AA]
        mov [cs:rsv],ax
        mov ax,[0xD69F]
        xor dx,dx
        mov bx,10
        div bx
        or ax,ax
        jnz .s
        inc ax
.s:     cmp ax,[cs:rsv]
        jae .s2
        mov [0x85AA],ax
        mov byte [cs:rsf],1
.s2:    pop dx
        pop bx
        pop ax
.l:     add sp,4
        push word 0xC6C2
        push word 0x115D
        retf

recend: call 0xC6C2:0x0E4B
        call rsback
        retf
rsback: cmp byte [cs:rsf],0
        je .x
        push ax
        mov ax,[cs:rsv]
        mov [0x85AA],ax
        mov byte [cs:rsf],0
        pop ax
.x:     ret

asgnote: les bx,[bp-0x10]
        cmp [es:bx],dl
        je .x
        mov [es:bx],dl
        mov byte [es:bx+0x0C],0
.x:     retf
