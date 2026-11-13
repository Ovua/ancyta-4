HDR     equ 48
HBUF    equ 0x800
HTl:    dw 0
HTh:    dw 0
hbl:    dw 0
hbh:    dw 0
Elo:    dw 0
Ehi:    dw 0
Alo:    dw 0
Ahi:    dw 0
slen:   dw 0,0
sstr:   dw 0
sadl:   dw 0,0
scs:    dw 0
hdr:    times HDR dw 0
H_LEN   equ hdr+2
H_NAME  equ hdr+6
H_SLEN  equ hdr+22
H_ST    equ hdr+26
H_CS    equ hdr+28
H_PAR   equ hdr+30

hmemend: mov dx,[bp-2]
        mov ax,[bp-4]
        sub ax,[cs:HTl]
        sbb dx,[cs:HTh]
        retf

hsbase: call 0xD0C0:0x0200
        add ax,[cs:HTl]
        adc dx,[cs:HTh]
        add ax,0x07D0
        adc dx,1
        mov [cs:Elo],ax
        mov [cs:Ehi],dx
        sub ax,[cs:HTl]
        sbb dx,[cs:HTh]
        mov [cs:Alo],ax
        mov [cs:Ahi],dx
        ret

hrd:    mov ax,[cs:Alo]
        mov dx,[cs:Ahi]
        mov di,HBUF
        mov cx,HDR
        mov bl,1
        call dmx2
        push ds
        push es
        push cs
        pop es
        mov ax,IOS
        mov ds,ax
        mov si,HBUF
        mov di,hdr
        mov cx,HDR
        cld
        rep movsw
        pop es
        pop ds
        ret

hwr:    push ds
        push es
        push cs
        pop ds
        mov ax,IOS
        mov es,ax
        mov si,hdr
        mov di,HBUF
        mov cx,HDR
        cld
        rep movsw
        pop es
        pop ds
        mov ax,[cs:hbl]
        mov dx,[cs:hbh]
        mov di,HBUF
        mov cx,HDR
        mov bl,0
        call dmx2
        ret

hsum:   mov di,HBUF
        mov bl,1
        call dmx2
        push ds
        push si
        mov ax,IOS
        mov ds,ax
        mov si,HBUF
        xor ax,ax
.c:     rol ax,1
        add ax,[si]
        add si,2
        loop .c
        pop si
        pop ds
        ret

sinfo:  mov ax,[es:si+0x1c]
        mov dx,[es:si+0x1e]
        mov [cs:slen],ax
        mov [cs:slen+2],dx
        mov al,[es:si+0x13]
        xor ah,ah
        mov [cs:sstr],ax
        mov ax,[es:si+0x20]
        mov [cs:sadl],ax
        mov ax,[es:si+0x22]
        mov [cs:sadl+2],ax
        mov cx,256
        cmp word [cs:slen+2],0
        jne .n
        cmp [cs:slen],cx
        jae .n
        mov cx,[cs:slen]
.n:     jcxz .z
        mov ax,[cs:sadl]
        mov dx,[cs:sadl+2]
        call hsum
.z:     mov [cs:scs],ax
        ret

hmatch: push si
        push di
        push cx
        cmp byte [es:si],0
        je .no
        mov di,H_NAME
        mov cx,16
.n:     mov al,[es:si]
        cmp al,[cs:di]
        jne .no
        or al,al
        je .nm
        inc si
        inc di
        loop .n
.nm:    pop cx
        pop di
        pop si
        push si
        push di
        push cx
        mov ax,[es:si+0x1c]
        cmp ax,[cs:H_SLEN]
        jne .no
        mov ax,[es:si+0x1e]
        cmp ax,[cs:H_SLEN+2]
        jne .no
        mov al,[es:si+0x13]
        xor ah,ah
        cmp ax,[cs:H_ST]
        jne .no
        call sinfo
        mov ax,[cs:scs]
        cmp ax,[cs:H_CS]
        jmp short .x
.no:    or sp,sp
.x:     pop cx
        pop di
        pop si
        ret

hsopen: call hsbase
.w:     mov ax,[cs:Alo]
        mov dx,[cs:Ahi]
        cmp dx,[cs:Ehi]
        jb .h
        ja .end
        cmp ax,[cs:Elo]
        jae .end
.h:     call hrd
        cmp word [cs:hdr],'EQ'
        jne .bad
        cmp word [cs:hdr+4],0
        jne .hk
        cmp word [cs:hdr+2],HDR
        jbe .bad
.hk:
        push es
        mov ax,DLS
        mov es,ax
        mov si,0x4800
.s:     call hmatch
        je .ok
        add si,0x24
        cmp si,0x5A00
        jb .s
        pop es
        call hfree
        jmp hsopen
.ok:    pop es
        mov ax,[cs:hdr+2]
        add [cs:Alo],ax
        mov ax,[cs:hdr+4]
        adc [cs:Ahi],ax
        jmp .w
.bad:   xor ax,ax
        mov [cs:HTl],ax
        mov [cs:HTh],ax
        call 0xD0C0:0x086F
.end:   call hsbase
.f:     mov ax,[cs:Alo]
        mov dx,[cs:Ahi]
        cmp dx,[cs:Ehi]
        jb .fh
        ja .nf
        cmp ax,[cs:Elo]
        jae .nf
.fh:    call hrd
        push es
        mov ax,DLS
        mov es,ax
        mov si,[bp-0x16]
        call hmatch
        pop es
        je .fd
        mov ax,[cs:hdr+2]
        add [cs:Alo],ax
        mov ax,[cs:hdr+4]
        adc [cs:Ahi],ax
        jmp .f
.fd:    mov ax,[cs:Alo]
        mov dx,[cs:Ahi]
        mov [cs:hbl],ax
        mov [cs:hbh],dx
        clc
        ret
.nf:    stc
        ret

hfree:  mov ax,[cs:Alo]
        mov dx,[cs:Ahi]
        push dx
        push ax
        push word [cs:hdr+4]
        push word [cs:hdr+2]
        call hsbase
        pop word [cs:mzl]
        pop word [cs:mzh]
        pop ax
        pop dx
        sub ax,[cs:Alo]
        sbb dx,[cs:Ahi]
        mov [cs:cpn],ax
        mov [cs:cpn+2],dx
        mov ax,[cs:Alo]
        mov dx,[cs:Ahi]
        mov [cs:cps],ax
        mov [cs:cps+2],dx
        add ax,[cs:mzl]
        adc dx,[cs:mzh]
        mov [cs:cpd],ax
        mov [cs:cpd+2],dx
        mov byte [cs:cpb],1
        call hcopy
        mov ax,[cs:mzl]
        sub [cs:HTl],ax
        mov ax,[cs:mzh]
        sbb [cs:HTh],ax
        call 0xD0C0:0x086F
        ret
mzl:    dw 0
mzh:    dw 0

cps:    dw 0,0
cpd:    dw 0,0
cpn:    dw 0,0
cpb:    db 0
hcopy:  mov ax,[cs:cpn]
        or ax,[cs:cpn+2]
        jz .x
        mov cx,1024
        cmp word [cs:cpn+2],0
        jne .c
        cmp [cs:cpn],cx
        jae .c
        mov cx,[cs:cpn]
.c:     sub [cs:cpn],cx
        sbb word [cs:cpn+2],0
        xor si,si
        cmp byte [cs:cpb],0
        je .f
        mov si,[cs:cpn]
        mov bx,[cs:cpn+2]
        jmp short .g
.f:     xor bx,bx
.g:     mov ax,[cs:cps]
        mov dx,[cs:cps+2]
        add ax,si
        adc dx,bx
        mov di,HBUF
        push bx
        mov bl,1
        call dmx2
        pop bx
        mov ax,[cs:cpd]
        mov dx,[cs:cpd+2]
        add ax,si
        adc dx,bx
        push bx
        mov bl,0
        call dmx2
        pop bx
        cmp byte [cs:cpb],0
        jne hcopy
        add [cs:cps],cx
        adc word [cs:cps+2],0
        add [cs:cpd],cx
        adc word [cs:cpd+2],0
        jmp hcopy
.x:     ret

hnew:   call 0xD0C0:0x086F
        push es
        mov ax,DLS
        mov es,ax
        mov si,[bp-0x16]
        call sinfo
        push si
        mov di,H_NAME
        mov cx,16
.n:     mov al,[es:si]
        mov [cs:di],al
        inc si
        inc di
        loop .n
        pop si
        pop es
        mov ax,[cs:slen]
        mov dx,[cs:slen+2]
        mov [cs:H_SLEN],ax
        mov [cs:H_SLEN+2],dx
        mov [cs:cpn],ax
        mov [cs:cpn+2],dx
        cmp word [cs:sstr],0
        je .m
        shl ax,1
        rcl dx,1
        mov [cs:cpn],ax
        mov [cs:cpn+2],dx
.m:     add ax,HDR
        adc dx,0
        mov [cs:hdr+2],ax
        mov [cs:hdr+4],dx
        push dx
        push ax
        call 0xD0C0:0x0236
        pop bx
        pop cx
        cmp dx,cx
        jb .no
        ja .ok
        cmp ax,bx
        jb .no
.ok:    call hsbase
        mov ax,[cs:Alo]
        mov dx,[cs:Ahi]
        sub ax,[cs:hdr+2]
        sbb dx,[cs:hdr+4]
        mov [cs:hbl],ax
        mov [cs:hbh],dx
        add ax,HDR
        adc dx,0
        mov [cs:cpd],ax
        mov [cs:cpd+2],dx
        mov ax,[cs:sadl]
        mov dx,[cs:sadl+2]
        mov [cs:cps],ax
        mov [cs:cps+2],dx
        mov byte [cs:cpb],0
        call hcopy
        mov word [cs:hdr],'EQ'
        mov ax,[cs:sstr]
        mov [cs:H_ST],ax
        mov ax,[cs:scs]
        mov [cs:H_CS],ax
        call hwr
        mov ax,[cs:hdr+2]
        add [cs:HTl],ax
        mov ax,[cs:hdr+4]
        adc [cs:HTh],ax
        call 0xD0C0:0x086F
        clc
        ret
.no:    stc
        ret

dspon:  call busy
        jnz .x
        call 0xCFC6:0x0D93
        call 0xD1F7:0x0126
        or ax,ax
        jnz .x
        inc byte [0x9757]
        xor ax,ax
.x:     ret
dspoff: call 0xD1F7:0x00E3
        dec byte [0x9757]
        call 0xD1F7:0x012F
        ret

eqact:  cmp word [cs:eqout],0
        jne .x
        xor bx,bx
.b:     call badr
        cmp word [cs:si],0
        je .n
        mov ax,[cs:si+2]
        cmp ax,1
        je .g
        cmp ax,2
        je .g
        cmp ax,4
        jne .y
.g:     cmp word [cs:si+6],0
        jne .x
.n:     inc bx
        cmp bx,NB
        jb .b
        cmp ax,ax
        ret
.y:     or sp,sp
.x:     ret

pget:   push ds
        push es
        push cs
        pop ds
        push cs
        pop es
        mov si,H_PAR
        mov di,bands
        jmp short pcp
pput:   push ds
        push es
        push cs
        pop ds
        push cs
        pop es
        mov si,bands
        mov di,H_PAR
pcp:    mov cx,NB*5+1
        cld
        rep movsw
        pop es
        pop ds
        ret

s_apl:  db 'APPLYING ',0
eqapply:
        MSG s_apl
        mov word [cs:pct],0
        call eqdraw
        call dspon
        jz .on
        ret
.on:    push es
        mov ax,DLS
        mov es,ax
        mov si,[bp-0x16]
        call sinfo
        pop es
        call eqact
        jnz .eq
        mov ax,[cs:hbl]
        mov dx,[cs:hbh]
        mov [cs:Alo],ax
        mov [cs:Ahi],dx
        add ax,HDR
        adc dx,0
        mov [cs:cps],ax
        mov [cs:cps+2],dx
        mov ax,[cs:sadl]
        mov dx,[cs:sadl+2]
        mov [cs:cpd],ax
        mov [cs:cpd+2],dx
        mov ax,[cs:hdr+2]
        mov dx,[cs:hdr+4]
        sub ax,HDR
        sbb dx,0
        mov [cs:cpn],ax
        mov [cs:cpn+2],dx
        mov byte [cs:cpb],0
        call hcopy
        call hfree
        jmp .off
.eq:    mov ax,[cs:hbl]
        mov dx,[cs:hbh]
        add ax,HDR
        adc dx,0
        mov [cs:srclo],ax
        mov [cs:srchi],dx
        mov ax,[cs:slen]
        mov dx,[cs:slen+2]
        mov [cs:srRlo],ax
        mov [cs:srRhi],dx
        mov [cs:inlo],ax
        mov [cs:inhi],dx
        mov [cs:outlo],ax
        mov [cs:outhi],dx
        mov [cs:allo],ax
        mov [cs:alhi],dx
        mov ax,[cs:sadl]
        mov dx,[cs:sadl+2]
        mov [cs:dlo],ax
        mov [cs:dhi],dx
        mov al,[cs:sstr]
        mov [cs:sst],al
        mov [cs:ost],al
        xor ax,ax
        mov [cs:posl],ax
        mov [cs:posh],ax
        mov [cs:fxnb],ax
        call eqinit
.bl:    call left
        jz .done
        push cx
        call inblk
        pop cx
        push cx
        call eqrun
        pop cx
        call outblk
        add [cs:posl],cx
        adc word [cs:posh],0
        inc word [cs:fxnb]
        test word [cs:fxnb],31
        jnz .bl
        call run.pg2
        jmp .bl
.done:  push es
        mov ax,DLS
        mov es,ax
        mov si,[bp-0x16]
        call sinfo
        pop es
        mov ax,[cs:scs]
        mov [cs:H_CS],ax
        call pput
        call hwr
.off:   call dspoff
        MSG 0
        mov word [cs:pct],-1
        ret
