        bits 16
        cpu 186
SONG    equ 0x09DF
W_HSEL  equ 0x37EE
ENVMS   equ 0x33B8
UP0     equ 0x38DA
WHEEL   equ 0x3948
TICK    equ 0xD69F
        org 0x0600
        jmp near kdig
        jmp near kchg
        jmp near kmsg
        jmp near kent
        jmp near kasgo
        jmp near kakey
        jmp near kply
        jmp near kphit
        jmp near kttl
        jmp near krab1
        jmp near krab2
        jmp near knav
        jmp near kunp
        jmp near kpv
        jmp near kpa
        jmp near kpb
        jmp near kfld
        jmp near kml
        jmp near kmk
        jmp near ksolo
        jmp near kfn
        jmp near kapl
        jmp near kmode
        jmp near kvoc
        jmp near knm
        jmp near kr55
        jmp near krsx
        jmp near kwv
        jmp near kpw
tms:    dw 0
tlast:  dw 0
ttick:  dw 0
thsel:  db 0xFF
ttgt:   db 0
tabs:   db 0

kdig:   cmp ax,0x5E
        jne .d
        push bp
        mov bp,sp
        mov word [bp+2],UP0
        pop bp
        retf
.d:     cmp ax,'0'
        jb .x
        cmp ax,'9'
        ja .x
        push es
        push bx
        push cx
        push dx
        mov bx,SONG
        mov es,bx
        mov bl,[es:W_HSEL]
        cmp bl,1
        ja .y
        push ax
        sub ax,'0'
        xchg ax,cx
        mov dx,[TICK]
        mov ax,dx
        xchg ax,[cs:tlast]
        sub dx,ax
        xor ax,ax
        cmp dx,150
        ja .n
        cmp bl,[cs:thsel]
        jne .n
        mov ax,[cs:tms]
.n:     mov [cs:thsel],bl
        mov dx,10
        mul dx
        add ax,cx
        adc dx,0
        jnz .o
        cmp ax,9999
        jbe .k
.o:     mov ax,cx
.k:     mov [cs:tms],ax
        cmp ax,5000
        jbe .c
        mov ax,5000
.c:     mov si,ENVMS
        xor bx,bx
.f:     cmp ax,[es:si]
        jbe .g
        inc si
        inc si
        inc bx
        jmp short .f
.g:     or bx,bx
        jz .h
        mov cx,[es:si]
        sub cx,ax
        sub ax,[es:si-2]
        cmp ax,cx
        jae .h
        dec bx
.h:     mov [cs:ttgt],bl
        mov byte [cs:tabs],1
        mov ax,[TICK]
        mov [cs:ttick],ax
        pop ax
        mov si,1
        mov bx,sp
        mov word [ss:bx+8],WHEEL
.y:     pop dx
        pop cx
        pop bx
        pop es
.x:     retf

kchg:   cmp byte [cs:tabs],0
        je .r
        mov byte [cs:tabs],0
        push dx
        mov dx,[TICK]
        sub dx,[cs:ttick]
        cmp dx,10
        pop dx
        ja .r
        mov al,[cs:ttgt]
        xor ah,ah
        jmp short .s
.r:     xor ah,ah
        add ax,si
        jns .s
        xor ax,ax
.s:     cmp ax,100
        jbe .k
        mov ax,100
.k:     push si
        push di
        push es
        push ax
        mov si,[bp-0x12]
        mov al,[ss:bp+si-0x100]
        call psd
        pop ax
        mov [es:di+bx],al
        cmp bx,0x0C
        jne .y
        mov byte [es:di+0x0D],0
.y:     pop es
        pop di
        pop si
        retf

LDKEY   equ 0x1F85
kmsg:   cmp word [bp-6],1
        jne .x
        mov ax,s_ent
        cmp byte [cs:kstv],0
        je .p
        mov byte [cs:kstv],0
        mov ax,s_ok
        cmp word [cs:kst],0
        je .p
        mov ax,s_nom
        cmp word [cs:kst],-1
        je .p
        mov ax,[cs:kst]
        and al,0x0F
        add al,'0'
        mov [cs:s_err+20],al
        mov ax,s_err
.p:     push cs
        push ax
        call 0xB1B1:0x005B
        add sp,4
.x:     retf
s_ent:  db 'Enter : Preview',0
s_ok:   db 'Enter : Preview',0
s_nom:  db 'Preview: no new sound in memory',0
s_err:  db 'Preview: load error 0 (as F1 Load)',0
kst:    dw 0
kstv:   db 0
kentf:  db 0

kent:   cmp si,0x75
        jne .j
        cmp byte [cs:kentf],0
        jne .f
        cmp byte [0x7CBC],0
        jne .j
.f:     mov byte [cs:kentf],0
.e:     cmp word [bp-2],0
        je .z
        push es
        push di
        push cx
        push ax
        les di,[bp+6]
        mov cx,20
        xor al,al
        cld
        repne scasb
        jne .k
        cmp word [es:di-4],'SN'
        jne .k
        cmp byte [es:di-2],'D'
.k:     pop ax
        pop cx
        pop di
        pop es
        jne .z
        pusha
        push es
        push ds
        push word 0x15DF
        pop es
        cmp byte [es:0x207E],1
        jne .ld
        mov dl,[es:0x207F]
        lds si,[bp+6]
        push cs
        pop es
        mov di,0x04C0
        mov cx,20
        cld
        repe cmpsb
        pop ds
        jne .ld2
        call 0xCFC6:0x0D75
        or ax,ax
        jz .pp
        call 0xCFC6:0x0D93
        xor ax,ax
        jmp short .st
.pp:    xor dh,dh
        push dx
        call 0xCFC6:0x0CE9
        add sp,2
        xor ax,ax
        jmp short .st
.ld:    pop ds
.ld2:   call 0x11DF:FXDPREV
.st:
        mov [cs:kst],ax
        mov byte [cs:kstv],1
        pop es
        popa
        xor si,si
        add sp,2
        push word 0x07C8
        retf
.z:     xor si,si
        add sp,2
        push word 0x07C8
        retf
.j:     jmp 0x15DF:LDKEY

RETF_   equ 0x09E7
asgp:   db 0
asnd:   db 0
anote:  db 0
apad:   db 0
abank:  db 0
atick:  dw 0
kasgo:  push si
        mov si,[bp-0x12]
        mov al,[ss:bp+si-0x100]
        pop si
        mov [cs:asnd],al
        mov byte [cs:asgp],1
        jmp 0xF080:0xC286

kply:   cmp byte [cs:asgp],1
        jne .p
        cmp word [bp+4],0xDC2D
        jne .p
        cmp byte [0xA7AE],0
        je .x
.p:     cmp byte [0x7664],0
.x:     retf

kphit:  pushf
        mov [0xD6AD],al
        mov bx,0x12BC
        cmp byte [cs:asgp],1
        jne .r
        cmp word [bp+4],0xDC2D
        jne .r
        cmp byte [0xA7AE],0
        jne .r
        mov [cs:anote],al
        mov byte [cs:asgp],2
        mov bl,[0xD6AC]
        and bl,0x0F
        mov [cs:apad],bl
        mov bl,[0xD6A2]
        shr bl,4
        and bl,3
        mov [cs:abank],bl
        popf
        push bp
        mov bp,sp
        mov word [bp+2],0x003C
        pop bp
        retf
.r:     popf
        retf

kakey:  cmp byte [cs:asgp],0
        je .j
        pusha
        push es
        mov bx,sp
        cmp word [ss:bx+20],0xF080
        jne .n
        cmp word [bp-0x118],4
        jne .q
        cmp byte [cs:asgp],2
        je .a
        cmp byte [cs:asgp],3
        jne .n
        cmp byte [0xD6AB],0
        jne .c
        mov ax,[0xD69F]
        sub ax,[cs:atick]
        cmp ax,200
        jb .n
.c:     mov byte [cs:asgp],0
        jmp short .rd
.q:     mov byte [cs:asgp],0
        jmp short .n
.a:     mov byte [cs:asgp],3
        mov ax,[0xD69F]
        mov [cs:atick],ax
        mov al,[cs:anote]
        sub al,35
        cmp al,64
        jae .c
        mov ah,24
        mul ah
        les bx,[0xE5F9]
        add bx,ax
        mov al,[cs:asnd]
        cmp [es:bx+0x3E],al
        je .p
        mov [es:bx+0x3E],al
        push dx
        mov dl,al
        add bx,0x3E
        call apl
        sub bx,0x3E
        pop dx
.p:     cbw
        push ax
        call 0xCFC6:0x0CE9
        pop ax
        jmp short .rd
.rd:    push cs
        push word .n
        push word RETF_
        jmp 0xF080:0x163F
.n:     pop es
        popa
.j:     jmp 0x15DF:0x03BD

kttl:   cmp byte [cs:asgp],1
        je .h
        cmp byte [cs:asgp],3
        je .d
        mov si,0xEDF4
        push cs
        push word .e
        push word RETF_
        jmp 0xF080:0x15B8
.h:     mov si,s_hit
        call tstr
        jmp short .e
.d:     mov si,s_done
        call tstr
        mov al,[cs:abank]
        add al,'A'
        call tchr
        mov al,[cs:apad]
        inc ax
        call tnum
        mov si,s_note
        call tstr
        mov al,[cs:anote]
        call tnum
.e:     retf
tnum:   xor ah,ah
        aam
        push ax
        mov al,ah
        add al,'0'
        call tchr
        pop ax
        add al,'0'
tchr:   push cs
        push word .r
        push word RETF_
        jmp 0xF080:0x15B2
.r:     add bx,6
        ret
tstr:   mov al,[cs:si]
        inc si
        or al,al
        jz .x
        call tchr
        jmp short tstr
.x:     ret
s_hit:  db 'HIT A PAD TO ASSIGN',0
s_done: db 'ASSIGNED TO ',0
s_note: db '  NOTE ',0

krab1:  mov ax,s_l1
        jmp short krab
krab2:  mov ax,s_r1
krab:   test byte [0x8630],2
        jz .p
        add ax,s_l2-s_l1
.p:     push cs
        push ax
        call 0xB1B1:0x005B
        add sp,4
        push ax
        mov ax,0x6FF8
        mov es,ax
        pop ax
        retf
s_l1:   db '============ ',0
s_r1:   db ' ===========',0
s_l2:   db '------------ ',0
s_r2:   db ' -----------',0

knav:   cmp byte [0xD7CB],0x4C
        jne .d
        jmp 0x07DF:0x0B86
.d:     cmp byte [0xD7CB],0x46
        jne .m
        cmp byte [0xD7CA],7
        jne .x
        mov byte [cs:kentf],0
        cmp cl,0x0D
        jne .x
        mov byte [cs:kentf],1
        mov cl,0x75
        retf
.m:     cmp byte [0xD7CB],0x4D
        jne .x
        cmp byte [0x8634],0
        je .x
        push ax
        mov al,[0x7D79]
        cmp cl,0x21
        jne .u
        mov ah,18
        cmp al,7
        jbe .r
        mov ah,7
        cmp al,19
        je .r
        mov ah,al
        dec ah
        cmp al,12
        jae .r
        jmp short .e
.u:     cmp cl,0x5E
        jne .e
        mov ah,4
        cmp al,19
        je .r
        mov ah,18
        cmp al,8
        jb .e
        cmp al,11
        ja .e
.r:     push bx
        push dx
        push es
        mov al,ah
        xor ah,ah
        push ax
        call 0xB060:0x006B
        add sp,2
        pop es
        pop dx
        pop bx
        mov cl,0x3E
.e:     pop ax
.x:     retf

RKXS    equ 0x15DF
V_F     equ 0x0D5E
FDEF    equ 0x0D3C
FKEYS   equ 0x0D38
LBL32   equ 0x224F

b6:     push cx
        cmp bl,3
        jb .a
        test byte [0x8630],0x08
        jmp short .x
.a:     mov cl,bl
        mov ch,0x20
        shl ch,cl
        test [0x8635],ch
.x:     pop cx
        ret

kunp:   call b6
        jz .o
        add al,32
        retf
.o:     push es
        push word RKXS
        pop es
        add al,[es:bx+FDEF]
        and al,0x1F
        pop es
        retf

raw:    push es
        push word RKXS
        pop es
        mov dh,[es:bx+V_F]
        mov dl,dh
        sub dl,32
        cmp dh,32
        jae .x
        mov dl,dh
        sub dl,[es:bx+FDEF]
        and dl,0x1F
.x:     pop es
        ret

kpv:    push dx
        call raw
        mov ah,dl
        push cx
        cmp bl,3
        jb .a
        and al,0xF7
        cmp dh,32
        jb .x
        or al,0x08
        jmp short .x
.a:     mov cl,bl
        mov ch,0x20
        shl ch,cl
        not ch
        and [0x8635],ch
        not ch
        cmp dh,32
        jb .x
        or [0x8635],ch
.x:     pop cx
        pop dx
        retf
kpa:    push dx
        call raw
        mov al,dl
        and al,0x0F
        pop dx
        retf
kpb:    push dx
        inc bx
        call raw
        dec bx
        mov ah,dl
        and ah,0x0F
        pop dx
        retf

kfld:   push bx
        mov bx,sp
        mov word [ss:bx+2+12],klist
        mov word [ss:bx+2+14],cs
        pop bx
        jmp 0xB354:0x01C6

kml:    cmp bx,64
        jae .n
        push es
        push word RKXS
        pop es
        mov ax,[es:bx+0x0E62]
        pop es
        retf
.n:     mov ax,[cs:bx-64+lbl32]
        cmp bx,66
        jne .x
        cmp byte [0xA75B],0
        je .x
        mov ax,LBL32+41
.x:     retf
lbl32:  dw LBL32, LBL32+12, LBL32+23, LBL32+32

kmk:    cmp bl,31
        je .z
        cmp bl,32
        jae .o
        shl bx,3
        cmp bl,0xFF
        retf
.o:     push es
        push word RKXS
        pop es
        mov bl,[es:bx-32+FKEYS]
        pop es
        mov si,bx
        cmp ax,ax
.z:     retf
s_c32:  db 'TK ON/OFF',0
s_c33:  db 'SOLO',0
s_c34:  db 'TRACK-',0
s_c35:  db 'TRACK+',0
klist:  times 32 dd 0
        dw s_c32, KSEG, s_c33, KSEG, s_c34, KSEG, s_c35, KSEG
        dd 0

ksolo:  test byte [0x8630],1
        jnz .s
        jmp 0x15DF:0x05F8
.s:     push 0
        push 7
        call 0xB1B1:0x0026
        add sp,4
        call 0x15DF:0x000F
        add sp,4
        retf

kfn:    push cx
        les di,[0xE5F9]
        add di,0x3E
        mov cx,64
.l:     cmp [es:di],al
        je .y
        add di,24
        loop .l
        call psd
.y:     pop cx
        clc
        retf

psd:    push ax
        push bx
        push cx
        push dx
        push ds
        and ax,0x7F
        push ax
        mov cl,0x24
        mul cl
        add ax,0x4800+0x1C
        xchg ax,bx
        mov ax,0xA2AE
        mov ds,ax
        mov cx,[bx]
        mov dx,[bx+2]
        pop bx
        pop ds
        push cs
        pop es
        mov ax,bx
        mov di,ax
        add di,ax
        add di,ax
        shl bx,2
        cmp cx,[cs:bx+psig]
        jne .n
        cmp dx,[cs:bx+psig+2]
        jne .n
        add di,prec-0x0B
        clc
        jmp short .x
.n:     mov [cs:bx+psig],cx
        mov [cs:bx+psig+2],dx
        mov word [cs:di+prec],0
        mov byte [cs:di+prec+2],0
        add di,prec-0x0B
        stc
.x:     pop dx
        pop cx
        pop bx
        pop ax
        ret

apl:    push ax
        push di
        push es
        push es
        mov al,dl
        call psd
        mov ax,[es:di+0x0B]
        pop es
        jc .n
        mov [es:bx+0x0B],al
        mov [es:bx+0x0C],ah
        mov byte [es:bx+0x0D],0
        jmp short .x
.n:     mov byte [es:bx+0x0C],0
.x:     pop es
        pop di
        pop ax
        ret
kapl:   call apl
        retf
prec:   times 128*3 db 0
psig:   times 128*4 db 0

kmode:  push cx
        push di
        push es
        push cs
        pop es
        mov di,kmodes
        mov cx,9
        cld
        repne scasb
        jne .n
        push 0x15DF
        pop es
        mov [es:0x0D44],al
        mov word [es:0x0D4C],1
        pop es
        pop di
        pop cx
        stc
        retf
.n:     pop es
        pop di
        pop cx
        clc
        retf
kmodes: db 0x4D,0x4C,0x46,0x47,0x4F,0x48,0x45,0x4E,0x44

kvoc:   cmp word [bp+4],0xDD8A
        jne .go
        cmp byte [0xA7AE],0
        jne .go
        cmp byte [cs:asgp],1
        je .no
        cmp byte [cs:asgp],2
        jne .go
        push es
        push bx
        les bx,[bp+6]
        mov bl,[es:bx+2]
        cmp bl,[cs:anote]
        pop bx
        pop es
        jne .go
.no:    retf
.go:    jmp 0xCFC6:0x0007

knm:    push ax
        push bx
        push cx
        push dx
        push si
        push di
        push ds
        mov [cs:nmcc],ax
        mov [cs:nmsi],si
        mov [cs:nmdi],di
        mov word [cs:nmn],1
.try:   mov ax,[cs:nmn]
        mov cx,12
        cmp ax,10
        jb .s
        dec cx
        cmp ax,100
        jb .s
        dec cx
.s:     mov si,[cs:nmsi]
        mov di,[cs:nmdi]
        mov bx,0xA2AE
        mov ds,bx
        cld
.c:     lodsb
        or al,al
        jz .e
        cmp al,' '
        jne .t
        mov al,'_'
.t:     stosb
        loop .c
.e:     cmp di,[cs:nmdi]
        jbe .u
        cmp byte [es:di-1],'_'
        jne .u
        dec di
        jmp short .e
.u:     mov al,'_'
        stosb
        mov ax,[cs:nmcc]
        stosw
        mov ax,[cs:nmn]
        mov bl,100
        div bl
        or al,al
        jz .d2
        add al,'0'
        stosb
        mov al,ah
        xor ah,ah
        mov bl,10
        div bl
        jmp short .d3
.d2:    mov al,ah
        xor ah,ah
        mov bl,10
        div bl
        or al,al
        jz .d4
.d3:    add al,'0'
        stosb
.d4:    mov al,ah
        add al,'0'
        stosb
        mov byte [es:di],0
        pop ds
        push ds
        push es
        push es
        push word [cs:nmdi]
        call 0xD0C0:0x0D17
        add sp,4
        pop es
        cmp ax,-4
        je .ok
        inc word [cs:nmn]
        cmp word [cs:nmn],999
        jbe .try
        stc
        jmp short .x
.ok:    clc
.x:     pop ds
        pop di
        pop si
        pop dx
        pop cx
        pop bx
        pop ax
        retf
nmcc:   dw 0
nmsi:   dw 0
nmdi:   dw 0
nmn:    dw 0

krsx:   push bx
        push cx
        push dx
        push si
        mov cx,[bp-0x14]
        xor si,si
.l:     cmp si,cx
        jae .d
        mov bl,[bp+si-0x100]
        xor bh,bh
        mov ax,0x24
        mul bx
        add ax,0x4800
        cmp ax,[bp-0x2D4]
        je .f
        inc si
        jmp short .l
.f:     mov [bp-0x12],si
.d:     mov ax,[bp-0x12]
        add ax,di
        pop si
        pop dx
        pop cx
        pop bx
        retf

kwv:    push es
        push ax
        mov ax,0x7800
        mov es,ax
        cmp byte [es:8],2
        pop ax
        pop es
        je .s
        cmp word [bp-0x118],6
        jne .g
        cmp word [bp-0x274],8
        je .s
.g:     pop word [cs:kwr]
        pop word [cs:kwr+2]
        push ax
        mov word [bp-0xC82],0
        jmp far [cs:kwr]
.s:     add sp,4
        jmp 0xF080:0xE70E
kwr:    dw 0,0

kpw:    push es
        push ax
        mov ax,0x7800
        mov es,ax
        cmp byte [es:8],2
        pop ax
        pop es
        jne .g
        pusha
        push es
        push cs
        push .r1
        push 0xE6E6
        jmp 0xF080:0x1486
.r1:    push cs
        push .r2
        push 0xE6E6
        jmp 0xF080:0x163F
.r2:    pop es
        popa
        retf
.g:     jmp 0x7000:0x29AE

kr55:   add sp,4
        push bp
        mov bp,sp
        cmp word [bp+2],0x05CB
        jne .x
        cmp word [bp+4],0x7400
        jne .x
        push ax
        push si
        push di
        push ds
        lds si,[bp+6]
        mov di,si
.e:     cmp byte [di],0
        je .f
        inc di
        jmp short .e
.f:     sub di,si
        cmp di,6
        jb .y
        add di,si
        cmp byte [di-6],'_'
        jne .y
        mov al,[di-5]
        call .up
        jc .y
        mov al,[di-4]
        call .up
        jc .y
        mov al,[di-3]
        call .dg
        jc .y
        mov al,[di-2]
        call .dg
        jc .y
        mov al,[di-1]
        call .dg
        jc .y
        sub di,3
        mov si,di
        cmp byte [si],'0'
        jne .c
        inc si
        cmp byte [si],'0'
        jne .c
        inc si
.c:     mov al,[si]
        mov [di],al
        inc si
        inc di
        or al,al
        jnz .c
.y:     pop ds
        pop di
        pop si
        pop ax
.x:     pop bp
        push bp
        mov bp,sp
        sub sp,0x12
        jmp 0xD0C0:0x0D1C
.up:    cmp al,'A'
        jb .n
        cmp al,'Z'
        ja .n
        clc
        ret
.dg:    cmp al,'0'
        jb .n
        cmp al,'9'
        ja .n
        clc
        ret
.n:     stc
        ret
