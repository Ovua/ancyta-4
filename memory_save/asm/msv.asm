        bits 16
        cpu 186
        org 0x0B80
DLS     equ 0xA2AE
WS      equ 0x5000
INB     equ 0x0400
OUTB    equ 0x4000
BLK     equ 512
PVMAX   equ 441000
MINLEN  equ 0x1B9

        jmp near k7key
        jmp near k7hint
        jmp near k7nav
        jmp near rsmsg

k7f:    db 0
xk:     db 0
slot:   db 0
tmp:    db 0xFF
tmpg:   db 0
gr:     db 1
cnf:    db 0
msg:    dw 0

k7nav:  cmp byte [0xD7CA],7
        jne .x
        mov byte [cs:k7f],0
        cmp cl,0x0D
        jne .x
        mov byte [cs:k7f],1
        mov cl,0x75
.x:     retf

k7key:  cmp ax,0x75
        jne .x
        cmp byte [cs:k7f],0
        jne .m
        push bp
        mov bp,sp
        add word [bp+2],0x54
        pop bp
.x:     retf
.m:     mov byte [cs:k7f],0
        cmp si,-1
        je .x
        mov al,[bp-2]
        cbw
        lea bx,[bp-0x84]
        add bx,ax
        mov al,[ss:bx]
        call msave
        mov al,[cs:xk]
        mov [bp-1],al
        retf

k7hint: mov byte [bp-3],4
        cmp si,-1
        je .x
        pusha
        push es
        mov ax,4
        xor dx,dx
        mov si,s_hint
        call prt
        pop es
        popa
        cmp si,-1
.x:     retf

msave:  pusha
        push es
        mov [cs:slot],al
        mov byte [cs:tmp],0xFF
        mov byte [cs:xk],0
        mov byte [cs:cnf],0
        mov word [cs:msg],0
.dr:    call draw
.lp:    call gkey
        jz .lp
        cmp al,0x2B
        je .up
        cmp al,0xF1
        je .up
        cmp al,0x2D
        je .dn
        cmp al,0xF2
        je .dn
        cmp al,0x78
        je .pv
        cmp al,0x79
        je .or
        cmp al,0x7A
        je .do
        cmp al,0x75
        je .bk
        mov di,mkeys
        mov cx,NMK
        push cs
        pop es
        cld
        repne scasb
        jne .lp
        mov [cs:xk],al
.bk:    call stopa
        call deltmp
        pop es
        popa
        ret
.up:    cmp byte [cs:gr],0
        je .lp
        dec byte [cs:gr]
        jmp short .ch
.dn:    cmp byte [cs:gr],2
        je .lp
        inc byte [cs:gr]
.ch:    mov byte [cs:cnf],0
        mov word [cs:msg],0
        jmp .dr
.or:    mov byte [cs:cnf],0
        mov word [cs:msg],0
        call 0xCFC6:0x0D75
        or ax,ax
        jz .o2
        call 0xCFC6:0x0D93
        jmp .dr
.o2:    mov al,[cs:slot]
        call play
        jmp .dr
.pv:    mov byte [cs:cnf],0
        mov word [cs:msg],0
        call 0xCFC6:0x0D75
        or ax,ax
        jz .p2
        call 0xCFC6:0x0D93
        jmp .dr
.p2:    mov al,[cs:tmp]
        cmp al,0xFF
        je .p3
        mov ah,[cs:gr]
        cmp ah,[cs:tmpg]
        je .p4
        call deltmp
.p3:    call mkprev
        jc .dr2
        mov al,[cs:tmp]
.p4:    call play
.dr2:   jmp .dr
.do:    cmp byte [cs:cnf],0
        jne .d2
        mov byte [cs:cnf],1
        mov word [cs:msg],0
        jmp .dr
.d2:    mov byte [cs:cnf],0
        call apply
        jmp .dr

mkeys:  db 0x4D,0x4C,0x46,0x47,0x4F,0x48,0x45,0x4E,0x44
NMK     equ $-mkeys

gkey:   xor ax,ax
        cmp word [0x12BE],0
        jne .r
        cmp byte [0xD6AB],0
        je .x
.r:     push ds
        push word 0xD69A
        call 0xD6E0:0x001B
        add sp,4
        and ax,0xFF
.x:     or ax,ax
        ret

play:   xor ah,ah
        push ax
        call 0xCFC6:0x0CE9
        add sp,2
        ret
stopa:  call 0xCFC6:0x0D75
        or ax,ax
        jz .x
        call 0xCFC6:0x0D93
.x:     ret
deltmp: cmp byte [cs:tmp],0xFF
        je .x
        call stopa
        push word 0
        push word 0
        mov al,[cs:tmp]
        xor ah,ah
        push ax
        call 0xD0C0:0x0B19
        add sp,6
        mov byte [cs:tmp],0xFF
.x:     ret

desc:   xor ah,ah
        mov bx,0x24
        mul bx
        add ax,0x4800
        mov bx,ax
        mov ax,DLS
        mov es,ax
        ret

nlo:    dw 0
nhi:    dw 0
nch:    dw 0
olo:    dw 0
ohi:    dw 0
tn:     dw 0
tn2:    dw 0
gL:     dw 0
gM:     dw 0
gT:     dw 0
gC:     dw 0
gcf:    dw 0
GRT:    dw 3,4,20,50,cf0
        dw 2,3,24,70,cf1
        dw 1,2,32,120,cf2
calc:   mov al,[cs:gr]
        xor ah,ah
        mov si,10
        mul si
        mov si,ax
        add si,GRT
        mov ax,[cs:si]
        mov [cs:gL],ax
        mov ax,[cs:si+2]
        mov [cs:gM],ax
        mov ax,[cs:si+4]
        mov [cs:gT],ax
        mov ax,[cs:si+6]
        mov [cs:gC],ax
        mov ax,[cs:si+8]
        mov [cs:gcf],ax
        mov al,[cs:slot]
        call desc
        mov ax,[es:bx+0x1C]
        mov [cs:nlo],ax
        mov dx,[es:bx+0x1E]
        mov [cs:nhi],dx
        mov cx,1
        cmp byte [es:bx+0x13],0
        je .m
        inc cx
.m:     mov [cs:nch],cx
        mov al,[es:bx+0x12]
        cbw
        mov [cs:tn],ax
        sub ax,[cs:gC]
        mov [cs:tn2],ax
        mov ax,[cs:nlo]
        mov cx,[cs:gL]
        call mul32
        mov cx,[cs:gM]
        call div32
        mov [cs:olo],ax
        mov [cs:ohi],dx
        ret

mul32:  push bx
        push si
        mov si,dx
        mul cx
        mov bx,ax
        mov ax,si
        mov si,dx
        mul cx
        add ax,si
        mov dx,ax
        mov ax,bx
        pop si
        pop bx
        ret

div32:  push si
        mov si,ax
        mov ax,dx
        xor dx,dx
        div cx
        xchg ax,si
        div cx
        mov bx,dx
        mov dx,si
        pop si
        ret

lbuf:   times 41 db 0
lp_:    dw 0

lclr:   push di
        push cx
        push es
        push cs
        pop es
        mov di,lbuf
        mov [cs:lp_],di
        mov cx,40
        mov al,' '
        cld
        rep stosb
        mov byte [cs:di],0
        pop es
        pop cx
        pop di
        ret
putc:   push bx
        mov bx,[cs:lp_]
        cmp bx,lbuf+40
        jae .x
        mov [cs:bx],al
        inc word [cs:lp_]
.x:     pop bx
        ret
puts:   mov al,[cs:si]
        or al,al
        jz .x
        call putc
        inc si
        jmp short puts
.x:     ret

putd:   push ax
        push bx
        push cx
        push dx
        xor cx,cx
        mov bx,10
.a:     xor dx,dx
        div bx
        push dx
        inc cx
        or ax,ax
        jnz .a
.b:     pop ax
        add al,'0'
        call putc
        loop .b
        pop dx
        pop cx
        pop bx
        pop ax
        ret

putt:   push ax
        mov dl,'+'
        or ax,ax
        jns .p
        neg ax
        mov dl,'-'
.p:     push ax
        mov al,dl
        call putc
        pop ax
        xor dx,dx
        mov bx,10
        div bx
        call putd
        mov al,'.'
        call putc
        mov ax,dx
        call putd
        pop ax
        ret

putk:   mov cx,9
.s:     shr dx,1
        rcr ax,1
        loop .s
        call putd
        mov al,'K'
        jmp putc

lout:   mov si,lbuf
        xor dx,dx
prt:    push dx
        push ax
        call 0xB1B1:0x0026
        add sp,4
        push cs
        push si
        call 0xB1B1:0x005B
        add sp,4
        ret

draw:   call 0xB1B1:0x0002
        push cs
        push word s_ttl
        call 0xB509:0x2289
        add sp,4
        call calc
        call lclr
        mov si,s_snd
        call puts
        mov al,[cs:slot]
        call desc
        mov cx,16
.n:     mov al,[es:bx]
        call putc
        inc bx
        loop .n
        mov si,s_mono
        cmp word [cs:nch],1
        je .m
        mov si,s_st
.m:     call puts
        mov ax,1
        call lout
        call lclr
        mov si,s_size
        call puts
        mov ax,[cs:nlo]
        mov dx,[cs:nhi]
        cmp word [cs:nch],1
        je .s1
        shl ax,1
        rcl dx,1
.s1:    call putk
        mov si,s_to
        call puts
        mov ax,[cs:olo]
        mov dx,[cs:ohi]
        cmp word [cs:nch],1
        je .s2
        shl ax,1
        rcl dx,1
.s2:    call putk
        mov si,s_free
        call puts
        call 0xD0C0:0x0236
        call putk
        mov ax,2
        call lout
        call lclr
        mov si,s_red
        call puts
        mov al,[cs:gr]
        mov ah,12
        mul ah
        add ax,s_g0
        mov si,ax
        call puts
        mov si,s_tune
        call puts
        mov ax,[cs:tn]
        call putt
        mov al,'>'
        call putc
        mov ax,[cs:tn2]
        call putt
        mov ax,3
        call lout
        call lclr
        mov si,[cs:msg]
        or si,si
        jnz .g
        mov si,s_cut
        call puts
        mov al,[cs:gr]
        mov ah,5
        mul ah
        add ax,s_k0
        mov si,ax
        call puts
        mov si,s_khz
.g:     call puts
        mov ax,4
        call lout
        call lclr
        mov si,s_warn
        cmp byte [cs:cnf],0
        je .w
        mov si,s_cnf
.w:     call puts
        mov ax,5
        call lout
        call 0xB77C:0x20C5
        mov ax,7
        xor dx,dx
        mov si,s_keys
        jmp prt

s_ttl:  db 'Memory Save',0
s_hint: db 'Enter : Memory save',0
s_snd:  db 'Sound:',0
s_mono: db '    Mono',0
s_st:   db '    Stereo',0
s_size: db 'Size:',0
s_to:   db ' -> ',0
s_free: db '   Free:',0
s_red:  db 'Reduce to:',0
s_g0:   db '3/4 (-25%)',0,0
s_g1:   db '2/3 (-33%)',0,0
s_g2:   db '1/2 (-50%)',0,0
s_tune: db '  Tune:',0
s_cut:  db 'Highs cut, -3 dB at ',0
s_k0:   db '13.0',0
s_k1:   db '11.6',0
s_k2:   db ' 8.7',0
s_khz:  db ' kHz',0
s_warn: db 'The sound will be overwritten.',0
s_cnf:  db 'Press <Do it> again to overwrite',0
s_keys: db '<Preview> <Original>  <Do it>   <Back>',0
s_busy: db 'STOP AUDIO FIRST',0
s_tlo:  db 'TUNE TOO LOW FOR THIS REDUCTION',0
s_shrt: db 'SOUND TOO SHORT',0
s_seq:  db 'SEQUENCE MEMORY TOO FULL',0
s_mem:  db 'NOT ENOUGH MEMORY FOR THE PREVIEW',0
s_calc: db 'Calculating...   ',0
s_cncl: db 'PREVIEW CANCELLED',0
s_pvok: db 'PREVIEW READY',0
s_done: db 'DONE: MEMORY SAVED',0

check:  call calc
        mov word [cs:msg],s_tlo
        cmp word [cs:tn2],-120
        jl .n
        mov word [cs:msg],s_shrt
        cmp word [cs:ohi],0
        jne .a
        cmp word [cs:olo],MINLEN
        jb .n
.a:     mov word [cs:msg],s_busy
        cmp byte [0x9757],0
        jne .n
        cmp byte [0xA7AE],0
        jne .n
        test byte [0xA7AF],0x3F
        jne .n
        call 0xCFC6:0x0D93
        call 0xD1F7:0x0126
        or ax,ax
        jnz .n
        mov word [cs:msg],s_seq
        cmp word [0x8E2A],0x3FFE
        jne .n
        cmp word [0x8E2C],0x6800
        jne .n
        mov ax,[0x8E20]
        mov dx,ax
        mov cl,12
        shr dx,cl
        mov cl,4
        shl ax,cl
        add ax,[0x8E1E]
        adc dx,0
        cmp dx,4
        ja .n
        jb .y
        cmp ax,0xFFC0
        jae .n
.y:     mov word [cs:msg],0
        clc
        ret
.n:     stc
        ret

mkprev: call check
        jc .x
        mov ax,[cs:olo]
        mov dx,[cs:ohi]
        cmp dx,PVMAX>>16
        jb .a
        ja .c
        cmp ax,PVMAX&0xFFFF
        jbe .a
.c:     mov ax,PVMAX&0xFFFF
        mov dx,PVMAX>>16
.a:     mov [cs:plo],ax
        mov [cs:phi],dx
        inc byte [0x9757]
        call 0xD0C0:0x086F
        call 0xD0C0:0x084D
        call 0xD0C0:0x0236
        mov bx,[cs:plo]
        mov cx,[cs:phi]
        cmp word [cs:nch],1
        je .f
        shl bx,1
        rcl cx,1
.f:     cmp dx,cx
        jb .em
        ja .f2
        cmp ax,bx
        jb .em
.f2:    mov ax,[cs:nch]
        dec ax
        push ax
        push word [cs:phi]
        push word [cs:plo]
        push cs
        push word s_tmpn
        call 0xD0C0:0x0611
        add sp,10
        or ax,ax
        js .em
        mov [cs:tmp],al
        mov ah,[cs:gr]
        mov [cs:tmpg],ah
        call desc
        mov ax,[es:bx+0x20]
        mov [cs:dlo],ax
        mov ax,[es:bx+0x22]
        mov [cs:dhi],ax
        mov ax,[cs:plo]
        mov [cs:dslo],ax
        mov ax,[cs:phi]
        mov [cs:dshi],ax
        mov byte [cs:mode],0
        call engine
        jc .cn
        mov al,[cs:slot]
        call desc
        mov si,bx
        mov al,[cs:tmp]
        call desc
        mov ax,[es:si+0x10]
        mov [es:bx+0x10],ax
        mov ax,[cs:tn2]
        mov [es:bx+0x12],al
        xor ax,ax
        mov [es:bx+0x14],ax
        mov [es:bx+0x16],ax
        mov ax,[cs:plo]
        mov [es:bx+0x18],ax
        mov ax,[cs:phi]
        mov [es:bx+0x1A],ax
        mov word [cs:msg],s_pvok
        dec byte [0x9757]
        clc
.x:     ret
.cn:    dec byte [0x9757]
        call deltmp
        mov word [cs:msg],s_cncl
        stc
        ret
.em:    dec byte [0x9757]
        mov word [cs:msg],s_mem
        stc
        ret
s_tmpn: db 'MEMSAVE PREVIEW',0
plo:    dw 0
phi:    dw 0

apply:  call deltmp
        call check
        jc .x
        inc byte [0x9757]
        mov al,[cs:slot]
        call desc
        mov ax,[es:bx+0x20]
        mov [cs:dlo],ax
        mov ax,[es:bx+0x22]
        mov [cs:dhi],ax
        mov ax,[cs:olo]
        mov [cs:dslo],ax
        mov ax,[cs:ohi]
        mov [cs:dshi],ax
        mov byte [cs:mode],1
        call engine
        mov al,[cs:slot]
        call desc
        mov di,bx
        mov ax,[es:di+0x14]
        mov dx,[es:di+0x16]
        mov cx,[cs:gL]
        call mul32
        mov cx,[cs:gM]
        call div32
        mov [es:di+0x14],ax
        mov [es:di+0x16],dx
        mov ax,[es:di+0x18]
        mov dx,[es:di+0x1A]
        cmp ax,[cs:nlo]
        jne .e
        cmp dx,[cs:nhi]
        je .e2
.e:     mov cx,[cs:gL]
        call mul32
        add ax,[cs:gM]
        adc dx,0
        sub ax,1
        sbb dx,0
        mov cx,[cs:gM]
        call div32
        cmp dx,[cs:ohi]
        jb .e3
        ja .e2
        cmp ax,[cs:olo]
        jbe .e3
.e2:    mov ax,[cs:olo]
        mov dx,[cs:ohi]
.e3:    mov [es:di+0x18],ax
        mov [es:di+0x1A],dx
        mov ax,[cs:olo]
        mov [es:di+0x1C],ax
        mov ax,[cs:ohi]
        mov [es:di+0x1E],ax
        mov ax,[cs:tn2]
        mov [es:di+0x12],al
        call 0xD0C0:0x086F
        call 0xD0C0:0x084D
        dec byte [0x9757]
        mov word [cs:msg],s_done
.x:     ret

dlo:    dw 0
dhi:    dw 0
dslo:   dw 0
dshi:   dw 0
mode:   db 0
sblo:   dw 0
sbhi:   dw 0
dblo:   dw 0
dbhi:   dw 0
n0lo:   dw 0
n0hi:   dw 0
nb:     dw 0
pdone:  dw 0
ptot:   dw 0
engine: mov al,[cs:slot]
        call desc
        mov ax,[es:bx+0x20]
        mov [cs:sblo],ax
        mov ax,[es:bx+0x22]
        mov [cs:sbhi],ax
        mov ax,[cs:dlo]
        mov [cs:dblo],ax
        mov ax,[cs:dhi]
        mov [cs:dbhi],ax
        mov ax,[cs:dslo]
        mov dx,[cs:dshi]
        mov al,ah
        mov ah,dl
        cmp word [cs:nch],1
        je .t
        shl ax,1
.t:     inc ax
        mov [cs:ptot],ax
        mov word [cs:pdone],0
        mov cx,[cs:nch]
.pl:    push cx
        xor ax,ax
        mov [cs:n0lo],ax
        mov [cs:n0hi],ax
.bl:    mov ax,[cs:dslo]
        mov dx,[cs:dshi]
        sub ax,[cs:n0lo]
        sbb dx,[cs:n0hi]
        or dx,dx
        jnz .f
        or ax,ax
        jz .np
        cmp ax,BLK
        jbe .n
.f:     mov ax,BLK
.n:     mov [cs:nb],ax
        call block
        mov ax,[cs:n0lo]
        mov dx,[cs:n0hi]
        add ax,[cs:dblo]
        adc dx,[cs:dbhi]
        mov cx,[cs:nb]
        mov di,OUTB
        mov bl,0
        call dmx
        mov ax,[cs:nb]
        add [cs:n0lo],ax
        adc word [cs:n0hi],0
        add word [cs:pdone],2
        call prog
        cmp byte [cs:mode],0
        jne .bl
        call gkey
        jz .bl
        pop cx
        stc
        ret
.np:    mov ax,[cs:nlo]
        add [cs:sblo],ax
        mov ax,[cs:nhi]
        adc [cs:sbhi],ax
        mov ax,[cs:dslo]
        add [cs:dblo],ax
        mov ax,[cs:dshi]
        adc [cs:dbhi],ax
        pop cx
        dec cx
        jz .end
        jmp .pl
.end:   clc
        ret

prog:   test word [cs:pdone],15
        jnz .x
        call lclr
        mov si,s_calc
        call puts
        mov ax,[cs:pdone]
        mov cx,100
        mul cx
        div word [cs:ptot]
        cmp ax,99
        jbe .a
        mov ax,99
.a:     call putd
        mov al,'%'
        call putc
        mov ax,4
        call lout
.x:     ret

ialo:   dw 0
iahi:   dw 0
rpos:   dw 0
ph:     dw 0
block:  push bp
        mov ax,[cs:gL]
        mul word [cs:gT]
        shr ax,1
        mov [cs:ulo],ax
        mov ax,[cs:n0lo]
        mov dx,[cs:n0hi]
        mov cx,[cs:gM]
        call mul32
        add ax,[cs:ulo]
        adc dx,0
        mov [cs:ulo],ax
        mov [cs:uhi],dx
        mov cx,[cs:gL]
        call div32
        mov [cs:ph],bx
        sub ax,[cs:gT]
        sbb dx,0
        add ax,1
        adc dx,0
        mov [cs:ialo],ax
        mov [cs:iahi],dx
        mov ax,[cs:nb]
        dec ax
        mul word [cs:gM]
        add ax,[cs:ulo]
        adc dx,[cs:uhi]
        mov cx,[cs:gL]
        call div32
        sub ax,[cs:ialo]
        inc ax
        mov [cs:cnt],ax
        call rdin
        mov ax,[cs:gT]
        dec ax
        mov [cs:rpos],ax
        push ds
        mov ax,WS
        mov ds,ax
        mov es,ax
        mov di,OUTB
        mov cx,[cs:nb]
.o:     push cx
        mov ax,[cs:ph]
        mul word [cs:gT]
        shl ax,1
        add ax,[cs:gcf]
        mov bp,ax
        mov si,[cs:rpos]
        shl si,1
        add si,INB
        xor bx,bx
        xor cx,cx
        mov ax,32
        sub ax,[cs:gT]
        mov dx,11
        mul dx
        add ax,.unr
        jmp ax
.unr:
%assign k 31
%rep 32
        db 0x8B,0x44,(-2*k)&0xFF
        db 0x2E,0xF7,0x6E,(2*k)&0xFF
        db 0x01,0xC3
        db 0x11,0xD1
%assign k k-1
%endrep
        add bx,16384
        adc cx,0
        cmp cx,0x3FFF
        jg .hi
        cmp cx,-0x4000
        jl .lo
        mov ax,cx
        shl ax,1
        shl bx,1
        adc ax,0
        jmp short .st
.hi:    mov ax,0x7FFF
        jmp short .st
.lo:    mov ax,0x8000
.st:    stosw
        mov ax,[cs:ph]
        add ax,[cs:gM]
.c:     cmp ax,[cs:gL]
        jb .c2
        sub ax,[cs:gL]
        inc word [cs:rpos]
        jmp short .c
.c2:    mov [cs:ph],ax
        pop cx
        dec cx
        jz .oe
        jmp .o
.oe:    pop ds
        pop bp
        ret
kk:     dw 0
ulo:    dw 0
uhi:    dw 0
cnt:    dw 0

rdin:   push es
        mov ax,WS
        mov es,ax
        mov di,INB
        mov cx,[cs:cnt]
        xor ax,ax
        cld
        rep stosw
        pop es
        mov ax,[cs:ialo]
        mov dx,[cs:iahi]
        xor di,di
        or dx,dx
        jns .a
        mov di,ax
        neg di
        xor ax,ax
        xor dx,dx
.a:     mov cx,[cs:cnt]
        sub cx,di
        jbe .x
        push ax
        push dx
        mov bx,[cs:nlo]
        mov si,[cs:nhi]
        sub bx,ax
        sbb si,dx
        jc .z
        jnz .k
        cmp bx,cx
        jae .k
        mov cx,bx
.k:     pop dx
        pop ax
        jcxz .x
        add ax,[cs:sblo]
        adc dx,[cs:sbhi]
        shl di,1
        add di,INB
        mov bl,1
        jmp dmx
.z:     pop dx
        pop ax
.x:     ret

dmx:    jcxz .x
        pusha
        push es
        push ds
.l:     mov si,cx
        cmp si,256
        jbe .a
        mov si,256
.a:     pusha
        push ds
        xor bh,bh
        push bx
        push byte 0
        push si
        push dx
        push ax
        push word WS
        push di
        call 0xCF92:0x000C
        add sp,14
        pop ds
        popa
        add ax,si
        adc dx,0
        add di,si
        add di,si
        sub cx,si
        jnz .l
        pop ds
        pop es
        popa
.x:     ret

rsmsg:  push ax
        mov si,0x0929
        mov ax,[bp-0x2C4]
        cmp ax,0xFFFB
        jne .a
        mov si,0x09A7
        jmp short .x
.a:     cmp ax,0xFFF6
        jb .x
        cmp ax,0xFFFA
        ja .x
        mov si,s_nem
        mov bx,136
.x:     pop ax
        ret
s_nem:  db 'NOT ENOUGH MEMORY',0

%include "msv_coef.inc"
