ED      equ 0xF080
RETF_G  equ 0xE6E6
NSAMP   equ 0x800
LBUF    equ 0x0000
RBUF    equ 0x3000
SBUF    equ 0xA2AE
MAXSTEP equ 8
REVN    equ 32
REVT    equ 0x7C00

T_MAIN  equ 0x00D9
T_DRAW  equ 0x0426
T_ZOOM  equ 0x0706
T_REPRO equ 0x074D
T_HELP  equ 0x06EE
T_FIELD equ 0x041E
T_PDONE equ 0x125C

ntgt:   dw 0
ncall:  push cs
        push word .bk
        push word RETF_G
        push word ED
        push word [cs:ntgt]
        retf
.bk:    ret
%macro NCALL 1
        mov word [cs:ntgt],%1
        call ncall
%endmacro

pip:    dw 0
pcs:    dw 0
wproc:  pop word [cs:pip]
        pop word [cs:pcs]
        cmp word [bp-0x56],1
        jne .f
        mov word [bp-0x76],0
        jmp short .r
.f:     mov word [cs:pip],T_PDONE
        call wfast
.r:     push word [cs:pcs]
        push word [cs:pip]
        retf

aip:    dw 0
acs:    dw 0
walloc: pop word [cs:aip]
        pop word [cs:acs]
        cmp word [bp-0x56],1
        je .o
        mov word [cs:aip],0x1272
.o:     push word [cs:acs]
        push word [cs:aip]
        cmp word [bp-0x106],0
        retf

wsp:    dw 0
w_nb:   db 0
w_qlo:    dw 0
w_qhi:    dw 0
w_qrem:   dw 0
w_acc:    dw 0
w_stp:    dw 1
w_plo:    dw 0
w_phi:    dw 0
w_tlo:    dw 0
w_thi:    dw 0
w_bslo:   dw 0
w_bshi:   dw 0
w_belo:   dw 0
w_behi:   dw 0
w_col:    dw 0
wmin:   dw 0
wmax:   dw 0

wfast:  mov [cs:wsp],sp

        mov ax,[bp-0x106]
        xor dx,dx
        mov cx,236
        div cx
        mov [cs:w_qhi],ax
        mov ax,[bp-0x108]
        div cx
        mov [cs:w_qlo],ax
        mov [cs:w_qrem],dx

        mov word [cs:w_stp],1
        cmp word [cs:w_qhi],0
        jne .smax
        mov ax,[cs:w_qlo]
        cmp ax,512
        jbe .s1
        add ax,511
        jc .smax
        shr ax,9
        cmp ax,MAXSTEP
        jbe .s0
.smax:  mov ax,MAXSTEP
.s0:    mov [cs:w_stp],ax
.s1:    xor ax,ax
        mov [cs:w_plo],ax
        mov [cs:w_phi],ax
        mov [cs:w_tlo],ax
        mov [cs:w_thi],ax
        mov [cs:w_acc],ax
        mov [cs:w_bslo],ax
        mov [cs:w_bshi],ax
        mov [cs:w_belo],ax
        mov [cs:w_behi],ax
        mov [cs:w_col],ax
        mov [bp-0x1e],ax
.col:   mov ax,[cs:w_qlo]
        add [cs:w_tlo],ax
        mov ax,[cs:w_qhi]
        adc [cs:w_thi],ax
        mov ax,[cs:w_qrem]
        add ax,[cs:w_acc]
        cmp ax,236
        jb .a1
        sub ax,236
        add word [cs:w_tlo],1
        adc word [cs:w_thi],0
.a1:    mov [cs:w_acc],ax
        mov word [cs:wmin],0x7FFF
        mov word [cs:wmax],0x8000
.scan:
        mov ax,[cs:w_plo]
        mov dx,[cs:w_phi]
        cmp dx,[cs:w_thi]
        jb .in
        ja .store
        cmp ax,[cs:w_tlo]
        jae .store
.in:
        cmp dx,[cs:w_behi]
        jb .inb
        ja .ld
        cmp ax,[cs:w_belo]
        jb .inb
.ld:    call wload
        mov ax,[cs:w_plo]
        mov dx,[cs:w_phi]
.inb:
        mov bx,[cs:w_tlo]
        mov cx,[cs:w_thi]
        cmp cx,[cs:w_behi]
        jb .l1
        ja .l0
        cmp bx,[cs:w_belo]
        jbe .l1
.l0:    mov bx,[cs:w_belo]
        mov cx,[cs:w_behi]
.l1:    sub bx,ax

        mov ax,bx
        add ax,[cs:w_stp]
        dec ax
        xor dx,dx
        div word [cs:w_stp]
        mov cx,ax

        mov si,[cs:w_plo]
        sub si,[cs:w_bslo]
        shl si,1
        push cx
        push si
        call wscan
        pop si
        pop cx
        cmp word [bp-0x1c],0
        je .mono
        add si,RBUF
        push cx
        call wscan
        pop cx
.mono:
        mov ax,cx
        mul word [cs:w_stp]
        add [cs:w_plo],ax
        adc [cs:w_phi],dx
        jmp .scan
.store: mov si,[cs:w_col]
        shl si,1
        mov ax,[cs:wmax]
        call wlvl
        mov [ss:bp+si-0x500],al
        mov ax,[cs:wmin]
        call wlvl
        mov [ss:bp+si-0x4ff],al
        inc word [cs:w_col]
        mov ax,[cs:w_col]
        mov [bp-0x1e],ax
        cmp ax,236
        jae .done
        jmp .col
.done:  mov ax,[cs:wmin]
        mov [bp-0x20],ax
        mov ax,[cs:wmax]
        mov [bp-0x22],ax
        ret

w_r4:   dw 0
wscan:  push ds
        mov ax,SBUF
        mov ds,ax
        mov dx,[cs:w_stp]
        dec dx
        shl dx,1
        mov bx,[cs:wmin]
        mov di,[cs:wmax]
        cld
        mov ax,cx
        and ax,3
        mov [cs:w_r4],ax
        shr cx,2
        jcxz .t
.l:
        lodsw
        add si,dx
        cmp ax,bx
        jl .lo0
.c0:    cmp ax,di
        jg .hi0
.n0:
        lodsw
        add si,dx
        cmp ax,bx
        jl .lo1
.c1:    cmp ax,di
        jg .hi1
.n1:
        lodsw
        add si,dx
        cmp ax,bx
        jl .lo2
.c2:    cmp ax,di
        jg .hi2
.n2:
        lodsw
        add si,dx
        cmp ax,bx
        jl .lo3
.c3:    cmp ax,di
        jg .hi3
.n3:
        loop .l
.t:     mov cx,[cs:w_r4]
        jcxz .x
.l1:    lodsw
        add si,dx
        cmp ax,bx
        jl .lo4
.c4:    cmp ax,di
        jg .hi4
.n4:    loop .l1
.x:     mov [cs:wmin],bx
        mov [cs:wmax],di
        pop ds
        ret
.lo0:   mov bx,ax
        jmp short .c0
.hi0:   mov di,ax
        jmp short .n0
.lo1:   mov bx,ax
        jmp short .c1
.hi1:   mov di,ax
        jmp short .n1
.lo2:   mov bx,ax
        jmp short .c2
.hi2:   mov di,ax
        jmp short .n2
.lo3:   mov bx,ax
        jmp short .c3
.hi3:   mov di,ax
        jmp short .n3
.lo4:   mov bx,ax
        jmp short .c4
.hi4:   mov di,ax
        jmp short .n4

wload:  mov ax,[bp-0x108]
        mov dx,[bp-0x106]
        sub ax,[cs:w_plo]
        sbb dx,[cs:w_phi]
        or dx,dx
        jnz .big
        cmp ax,NSAMP
        jbe .n
.big:   mov ax,NSAMP
.n:     mov cx,ax
        mov ax,[cs:w_plo]
        mov dx,[cs:w_phi]
        mov [cs:w_bslo],ax
        mov [cs:w_bshi],dx
        add ax,cx
        adc dx,0
        mov [cs:w_belo],ax
        mov [cs:w_behi],dx

        mov ax,[bp-0x32]
        mov dx,[bp-0x30]
        add ax,[bp-0x104]
        adc dx,[bp-0x102]
        add ax,[cs:w_plo]
        adc dx,[cs:w_phi]
        mov di,LBUF
        mov bl,1
        call wdma
        cmp word [bp-0x1c],0
        je .m
        add ax,[bp-0x26]
        adc dx,[bp-0x24]
        mov di,RBUF
        call wdma
.m:     inc byte [cs:w_nb]
        test byte [cs:w_nb],3
        jnz .r
        NCALL 0x1403
        cmp word [bp-0x50],0
        jne .ab
.r:     ret
.ab:    mov sp,[cs:wsp]
        ret

wdma:   pusha
        push es
        push ds
        xor bh,bh
        push bx
        push byte 0
        push cx
        push dx
        push ax
        push word SBUF
        push di
        call 0xCF92:0x000C
        add sp,14
        pop ds
        pop es
        popa
        ret

wlvl:   push cx
        push dx
        push si
        xor si,si
        test ax,0x8000
        jz .p
        inc si
        neg ax
.p:     mov cx,15
        mul cx
        add ax,0x4000
        adc dx,0
        mov cx,0x8000
        div cx
        or si,si
        jnz .n
        neg ax
.n:     add ax,0x1A
        pop si
        pop dx
        pop cx
        ret

envms:  incbin "os/base.bin",0x27346,202

cursnd: cmp word [bp-0x14],0
        je .no
        push si
        mov si,[bp-0x12]
        mov al,[ss:bp+si-0x100]
        pop si
        clc
        ret
.no:    stc
        ret

fnote:  push cx
        les di,[0xE5F9]
        add di,0x3E
        mov cx,64
.l:     cmp [es:di],al
        je .y
        add di,24
        loop .l
        pop cx
        stc
        ret
.y:     pop cx
        clc
        ret

evsamp: push bx
        push cx
        xor ah,ah
        cmp al,100
        jbe .v
        mov al,100
.v:     mov bx,ax
        shl bx,1
        mov ax,[cs:envms+bx]
        mov cx,441
        mul cx
        mov cx,10
        mov bx,ax
        mov ax,dx
        xor dx,dx
        div cx
        push ax
        mov ax,bx
        div cx
        pop dx
        pop cx
        pop bx
        ret

filo:   dw 0
fihi:   dw 0
folo:   dw 0
fohi:   dw 0
hasn:   db 0
getfade:
        push ax
        push dx
        push di
        push es
        xor ax,ax
        mov [cs:filo],ax
        mov [cs:fihi],ax
        mov [cs:folo],ax
        mov [cs:fohi],ax
        mov byte [cs:hasn],0
        call cursnd
        jc .x
        call fnote
        jc .x
        mov byte [cs:hasn],1
        mov al,[es:di+0x0B]
        call evsamp
        mov [cs:filo],ax
        mov [cs:fihi],dx
        cmp byte [es:di+0x0D],0
        jne .x
        mov al,[es:di+0x0C]
        call evsamp
        mov [cs:folo],ax
        mov [cs:fohi],dx
.x:     pop es
        pop di
        pop dx
        pop ax
        ret

setnotes:
        push cx
        push dx
        push di
        push es
        mov dl,al
        call cursnd
        jc .x
        mov dh,al
        les di,[0xE5F9]
        add di,0x3E
        mov cx,64
.l:     cmp [es:di],dh
        jne .n
        mov [es:di+bx],dl
        cmp bx,0x0C
        jne .n
        mov byte [es:di+0x0D],0
.n:     add di,24
        loop .l
.x:     pop es
        pop di
        pop dx
        pop cx
        ret

revused: times REVN db 0
rvlo:   dw 0
rvhi:   dw 0
rblo:   dw 0
rbhi:   dw 0
rch:    dw 0
rchh:   dw 0

revfind:
        push ax
        push cx
        push di
        push es
        push ds
        xor bx,bx
.l:     cmp byte [cs:revused+bx],0
        je .n
        mov si,bx
        shl si,5
        add si,REVT
        mov ax,[bp-0x32]
        cmp ax,[cs:si+16]
        jne .n
        mov ax,[bp-0x30]
        cmp ax,[cs:si+18]
        jne .n
        mov ax,[bp-0x26]
        cmp ax,[cs:si+20]
        jne .n
        mov ax,[bp-0x24]
        cmp ax,[cs:si+22]
        jne .n
        push si
        mov di,[bp-0x16]
        mov ax,SBUF
        mov es,ax
        push cs
        pop ds
        mov cx,8
        cld
        repe cmpsw
        pop si
        je .y
.n:     inc bx
        cmp bx,REVN
        jb .l
        stc
        jmp short .x
.y:     clc
.x:     pop ds
        pop es
        pop di
        pop cx
        pop ax
        ret

revoldest: db 0
revadd: push ax
        push bx
        push cx
        push si
        push di
        push ds
        push es
        xor bx,bx
.f:     cmp byte [cs:revused+bx],0
        je .g
        inc bx
        cmp bx,REVN
        jb .f
        mov bl,[cs:revoldest]
        inc byte [cs:revoldest]
        and byte [cs:revoldest],REVN-1
.g:     mov byte [cs:revused+bx],1
        mov di,bx
        shl di,5
        add di,REVT
        push cs
        pop es
        mov si,[bp-0x16]
        mov ax,SBUF
        mov ds,ax
        mov cx,8
        cld
        rep movsw
        pop es
        pop ds
        mov ax,[bp-0x32]
        mov [cs:di],ax
        mov ax,[bp-0x30]
        mov [cs:di+2],ax
        mov ax,[bp-0x26]
        mov [cs:di+4],ax
        mov ax,[bp-0x24]
        mov [cs:di+6],ax
        mov ax,[cs:rvlo]
        mov [cs:di+8],ax
        mov ax,[cs:rvhi]
        mov [cs:di+10],ax
        mov ax,[cs:rblo]
        mov [cs:di+12],ax
        mov ax,[cs:rbhi]
        mov [cs:di+14],ax
        pop di
        pop si
        pop cx
        pop bx
        pop ax
        ret

revzone:
        pusha
        mov ax,[bp-0x32]
        mov dx,[bp-0x30]
        call revch
        cmp word [bp-0x1c],0
        je .x
        mov ax,[bp-0x32]
        mov dx,[bp-0x30]
        add ax,[bp-0x26]
        adc dx,[bp-0x24]
        call revch
.x:     popa
        ret

ralo:   dw 0
rahi:   dw 0
rzlo:   dw 0
rzhi:   dw 0
revch:  mov [cs:rch],ax
        mov [cs:rchh],dx
        mov ax,[cs:rvlo]
        mov [cs:ralo],ax
        mov ax,[cs:rvhi]
        mov [cs:rahi],ax
        mov ax,[cs:rblo]
        mov [cs:rzlo],ax
        mov ax,[cs:rbhi]
        mov [cs:rzhi],ax
.l:
        mov ax,[cs:rzlo]
        mov dx,[cs:rzhi]
        sub ax,[cs:ralo]
        sbb dx,[cs:rahi]
        jc .x
        shr dx,1
        rcr ax,1
        or dx,dx
        jnz .big
        cmp ax,NSAMP
        jbe .n
.big:   mov ax,NSAMP
.n:     or ax,ax
        jz .x
        mov cx,ax

        mov ax,[cs:ralo]
        mov dx,[cs:rahi]
        call .abs
        mov di,LBUF
        mov bl,1
        call .dma
        mov ax,[cs:rzlo]
        mov dx,[cs:rzhi]
        sub ax,cx
        sbb dx,0
        call .abs
        mov di,RBUF
        call .dma

        mov si,LBUF
        call revbuf
        mov si,RBUF
        call revbuf

        mov bl,0
        mov ax,[cs:ralo]
        mov dx,[cs:rahi]
        call .abs
        mov di,RBUF
        call .dma
        mov ax,[cs:rzlo]
        mov dx,[cs:rzhi]
        sub ax,cx
        sbb dx,0
        call .abs
        mov di,LBUF
        call .dma
        add [cs:ralo],cx
        adc word [cs:rahi],0
        sub [cs:rzlo],cx
        sbb word [cs:rzhi],0
        jmp .l
.x:     ret
.abs:   add ax,[cs:rch]
        adc dx,[cs:rchh]
        ret
.dma:   inc byte [0x9757]
        call wdma
        dec byte [0x9757]
        ret

revbuf: push ax
        push dx
        push cx
        push si
        push di
        push ds
        mov ax,SBUF
        mov ds,ax
        mov di,cx
        dec di
        shl di,1
        add di,si
        shr cx,1
        jcxz .x
.l:     mov ax,[si]
        mov dx,[di]
        mov [di],ax
        mov [si],dx
        add si,2
        sub di,2
        loop .l
.x:     pop ds
        pop di
        pop si
        pop cx
        pop dx
        pop ax
        ret

edidle: cmp word [bp-0x14],0
        je .no
        cmp word [bp-0x1a],0
        jne .r
        cmp byte [0xA7AE],0
        jne .r
        test byte [0xA7AF],0x3F
        jne .r
        cmp byte [0x9757],0
.r:     ret
.no:    or sp,sp
        ret

w_kip:    dw 0
w_kcs:    dw 0
w_hsel:   db 0
w_svf:  dw 0
w_svg:  dw 0
wkey:   pop word [cs:w_kip]
        pop word [cs:w_kcs]
        cmp ax,0x48
        je .help
        cmp word [bp-0x114],0
        je .orig
        cmp word [bp-0x18],0
        jne .fld
        cmp ax,0x3C
        je .left
        cmp ax,0x3E
        je .right
        cmp ax,0xF1
        je .wup
        cmp ax,0xF2
        je .wdn
        cmp ax,0x5E
        je .up0
        jmp short .orig
.fld:

        cmp ax,0x21
        jne .f1
        cmp word [bp-0x18],3
        jne .orig
        jmp .tomenu
.f1:    cmp ax,0x3C
        jne .orig
        cmp word [bp-0x18],1
        jne .orig
        push ax
        NCALL 0x06B9
        cmp [bp-0x70],ax
        pop ax
        jne .orig
        mov byte [cs:w_hsel],3
.orig:  cmp ax,0x78
        je .ret
        mov word [cs:w_kip],0x021D
.ret:   push word [cs:w_kcs]
        push word [cs:w_kip]
        retf
.help:  NCALL 0x0616
        cmp word [bp-0x114],0
        jne .hc
        mov ax,[bp-0x18]
        mov [cs:w_svf],ax
        mov ax,[bp-0x70]
        mov [cs:w_svg],ax
        mov word [bp-0x18],0
        mov byte [cs:w_hsel],3
        jmp short .hx
.hc:    cmp word [bp-0x18],0
        jne .hx
        mov ax,[cs:w_svf]
        mov [bp-0x18],ax
        mov ax,[cs:w_svg]
        mov [bp-0x70],ax
.hx:    mov word [cs:w_kip],T_HELP
        jmp .ret
.tomenu:
        NCALL 0x0616
        mov word [bp-0x18],0
        jmp short .fx
.up0:   NCALL 0x0616
        mov word [bp-0x18],3
.fx:    mov word [cs:w_kip],T_FIELD
        jmp .ret
.left:  NCALL 0x0616
        cmp byte [cs:w_hsel],0
        je .lr
        dec byte [cs:w_hsel]
        jmp short .lr
.right: NCALL 0x0616
        cmp byte [cs:w_hsel],3
        jae .rs
        inc byte [cs:w_hsel]
.lr:    mov word [cs:w_kip],T_DRAW
        jmp .ret
.rs:    mov word [bp-0x18],1
        NCALL 0x06B9
        mov [bp-0x70],ax
        jmp short .fx
.wup:   mov si,1
        jmp short .w
.wdn:   mov si,-1
.w:     cmp byte [cs:w_hsel],3
        jne .w1
        mov word [cs:w_kip],T_ZOOM
        jmp .ret
.w1:    mov word [cs:w_kip],T_MAIN
        cmp byte [cs:w_hsel],2
        je .rev
        call edidle0
        jne .ret
        NCALL 0x0616
        call cursnd
        jc .ret
        push es
        push di
        call fnote
        jc .wx
        cmp byte [cs:w_hsel],0
        jne .fo
        mov al,[es:di+0x0B]
        mov bx,0x0B
        jmp short .chg
.fo:    mov bx,0x0C
        mov al,[es:di+0x0C]
        cmp byte [es:di+0x0D],0
        je .chg
        or si,si
        js .wx
        mov al,0
.chg:   xor ah,ah
        add ax,si
        jns .c0
        xor ax,ax
.c0:    cmp ax,100
        jbe .c1
        mov ax,100
.c1:    call setnotes
        mov word [cs:w_kip],T_DRAW
.wx:    pop di
        pop es
        jmp .ret
.rev:   mov [cs:kwhl],si
        call edidle
        jne .ret
        NCALL 0x0616
        call revfind
        jc .roff
        cmp word [cs:kwhl],0
        jg .ret
        mov ax,[cs:si+24]
        mov [cs:rvlo],ax
        mov ax,[cs:si+26]
        mov [cs:rvhi],ax
        mov ax,[cs:si+28]
        mov [cs:rblo],ax
        mov ax,[cs:si+30]
        mov [cs:rbhi],ax
        call revgo
        jc .ret
        mov byte [cs:revused+bx],0
        jmp short .rdone
.roff:  cmp word [cs:kwhl],0
        jl .ret
        mov ax,[bp-0x2a]
        mov dx,[bp-0x28]
        mov [cs:rvlo],ax
        mov [cs:rvhi],dx
        mov ax,[bp-0x2e]
        mov dx,[bp-0x2c]
        cmp dx,[bp-0x24]
        jb .e1
        ja .e0
        cmp ax,[bp-0x26]
        jbe .e1
.e0:    mov ax,[bp-0x26]
        mov dx,[bp-0x24]
.e1:    mov [cs:rblo],ax
        mov [cs:rbhi],dx
        sub ax,[cs:rvlo]
        sbb dx,[cs:rvhi]
        jc .ret
        jnz .rgo
        cmp ax,2
        jb .ret
.rgo:   call revgo
        jc .ret
        call revadd
.rdone: mov word [cs:w_kip],T_REPRO
        jmp .ret
kwhl:   dw 0

revgo:  pusha
        call 0xCFC6:0x0D93
        mov cx,20
.a:     push cx
        call 0xD1F7:0x0126
        pop cx
        or ax,ax
        jnz .busy
        push cx
        call 0xCFC6:0x0D75
        pop cx
        or ax,ax
        jz .go
        call 0xD1F7:0x012F
        mov ax,[0xD69F]
.t:     cmp ax,[0xD69F]
        je .t
        loop .a
.busy:  popa
        stc
        ret
.go:    call revzone
        call 0xD1F7:0x00E3
        call 0xD1F7:0x012F
        popa
        clc
        ret

edidle0:
        cmp word [bp-0x14],0
        je .no
        cmp word [bp-0x1a],0
        ret
.no:    or sp,sp
        ret

wdraw:  NCALL 0x1682
        call overlay
        NCALL 0x14FB
        retf

w_logo:   cmp word [bp-0x14],0
        je .n
        cmp word [bp-0x6c],0
        je .n
        cmp word [bp-0x116],0
        jne .n
        cmp byte [0xA7AE],0
        jne .n
        test byte [0xA7AF],0x3F
        jne .n
        or sp,sp
        ret
.n:     cmp ax,ax
        ret

overlay:
        pusha
        push es
        call w_logo
        jnz .x
        call getfade
        cmp word [bp-0x6c],0
        jne .m
        cmp word [bp-0x1a],0
        jne .m
        cmp byte [cs:hasn],0
        je .m
        call w_fades
.m:     cmp word [bp-0x114],0
        je .hm
        call w_menu
        jmp short .x
.hm:    call hmore
.x:     pop es
        popa
        ret

w_fpix:   push cx
        mov si,dx
        imul si,si,30
        mov ax,bx
        shr ax,3
        add si,ax
        add si,bp
        sub si,0xC80
        mov cl,bl
        and cl,7
        mov al,1
        shl al,cl
        pop cx
        ret
w_fset:   push ax
        push si
        call w_fpix
        or [ss:si],al
        pop si
        pop ax
        ret
fclr0:
w_fclr:   push ax
        push si
        call w_fpix
        not al
        and [ss:si],al
        pop si
        pop ax
        ret

dplo:   dw 0
dphi:   dw 0
dacc:   dw 0
dqlo:   dw 0
dqhi:   dw 0
dqr:    dw 0
w_fades:  mov ax,[cs:filo]
        or ax,[cs:fihi]
        or ax,[cs:folo]
        or ax,[cs:fohi]
        jnz .go
        ret
.go:    mov ax,[bp-0x106]
        xor dx,dx
        mov cx,236
        div cx
        mov [cs:dqhi],ax
        mov ax,[bp-0x108]
        div cx
        mov [cs:dqlo],ax
        mov [cs:dqr],dx
        mov ax,[bp-0x104]
        mov [cs:dplo],ax
        mov ax,[bp-0x102]
        mov [cs:dphi],ax
        mov word [cs:dacc],0
        mov bx,2
.c:
        cmp bx,[bp-0x10c]
        jle .nx
        cmp bx,[bp-0x10e]
        jge .nx
        call w_envh
        cmp cx,16
        jae .nx
        call w_ecol
.nx:    mov ax,[cs:dqlo]
        add [cs:dplo],ax
        mov ax,[cs:dqhi]
        adc [cs:dphi],ax
        mov ax,[cs:dqr]
        add ax,[cs:dacc]
        cmp ax,236
        jb .a
        sub ax,236
        add word [cs:dplo],1
        adc word [cs:dphi],0
.a:     mov [cs:dacc],ax
        inc bx
        cmp bx,238
        jb .c
        ret

w_envh:   push ax
        push dx
        mov cx,16

        mov ax,[cs:dplo]
        mov dx,[cs:dphi]
        cmp dx,[bp-0x28]
        jb .x
        ja .s
        cmp ax,[bp-0x2a]
        jb .x
.s:     cmp dx,[bp-0x2c]
        ja .x
        jb .e
        cmp ax,[bp-0x2e]
        jae .x
.e:
        mov ax,[cs:filo]
        or ax,[cs:fihi]
        jz .o
        mov ax,[cs:dplo]
        mov dx,[cs:dphi]
        sub ax,[bp-0x2a]
        sbb dx,[bp-0x28]
        cmp dx,[cs:fihi]
        ja .o
        jb .i
        cmp ax,[cs:filo]
        jae .o
.i:     push word [cs:fihi]
        push word [cs:filo]
        call frac15
        cmp ax,cx
        jae .o
        mov cx,ax
.o:
        mov ax,[cs:folo]
        or ax,[cs:fohi]
        jz .x
        mov ax,[bp-0x2e]
        mov dx,[bp-0x2c]
        sub ax,[cs:dplo]
        sbb dx,[cs:dphi]
        cmp dx,[cs:fohi]
        ja .x
        jb .j
        cmp ax,[cs:folo]
        ja .x
.j:     push word [cs:fohi]
        push word [cs:folo]
        call frac15
        cmp ax,cx
        jae .x
        mov cx,ax
.x:     pop dx
        pop ax
        ret

frac15: push bp
        mov bp,sp
        push bx
        push cx
        push si
        push di
        mov bx,[bp+4]
        mov si,[bp+6]

        mov di,dx
        mov cx,15
        mul cx
        push ax
        push dx
        mov ax,di
        mul cx
        pop dx
        add dx,ax
        pop ax
.sh:    or si,si
        jz .d
        shr si,1
        rcr bx,1
        shr dx,1
        rcr ax,1
        jmp short .sh
.d:     or bx,bx
        jz .z
        cmp dx,bx
        jae .z
        div bx
        jmp short .r
.z:     mov ax,15
.r:     pop di
        pop si
        pop cx
        pop bx
        pop bp
        ret 4

w_ecol:   push dx
        mov dx,10
.t:     mov ax,26
        sub ax,cx
        cmp dx,ax
        jae .b0
        call w_fclr
        inc dx
        jmp short .t
.b0:    call w_fset
        mov dx,26
        add dx,cx
        call w_fset
        inc dx
.b:     cmp dx,42
        ja .x
        call w_fclr
        inc dx
        jmp short .b
.x:     pop dx
        ret

s_mzoom: db 'ZOOM',0
s_mfin:  db 'FADE IN',0
s_mfout: db 'FADE OUT',0
s_mrev:  db 'REVERSE',0
s_on:    db 'ON',0
s_off:   db 'OFF',0
s_nopad: db 'NO PAD',0
s_ms:    db 'MS',0
w_mtab:   dw s_mfin,0, s_mfout,48, s_mrev,102
w_vbuf:   times 16 db 0
s_zpre:  db '+/-x',0
s_hmore: db 'HELP:MORE',0
s_hmore2: db 'HELP~MORE',0
w_zx:   dw 0

slen6:  push si
        xor ax,ax
.l:     cmp byte [cs:si],0
        je .x
        inc si
        add ax,6
        jmp short .l
.x:     pop si
        ret

w_menu: push ss
        pop es
        lea di,[bp-0xC80]
        mov cx,135
        xor ax,ax
        cld
        rep stosw
        xor bx,bx
.l:     push bx
        shl bx,2
        mov si,[cs:w_mtab+bx]
        mov bx,[cs:w_mtab+bx+2]
        call w_mstr
        pop bx
        inc bx
        cmp bx,3
        jb .l
        call zoomtxt
        call slen6
        mov bx,240
        sub bx,ax
        mov [cs:w_zx],bx
        call w_mstr
        cmp word [bp-0x18],0
        jne .x
        cmp byte [cs:w_hsel],3
        je .hz
        call w_mval
        call slen6
        mov bx,[cs:w_zx]
        sub bx,6
        sub bx,ax
        call w_mstr
        xor bx,bx
        mov bl,[cs:w_hsel]
        shl bx,2
        mov si,[cs:w_mtab+bx]
        mov cx,[cs:w_mtab+bx+2]
        jmp short .inv
.hz:    mov cx,[cs:w_zx]
        call zoomtxt
.inv:   call slen6
        mov bx,cx
        dec bx
        jns .b1
        xor bx,bx
.b1:    add cx,ax
.col:   cmp bx,cx
        jae .x
        mov dx,0
.row:   call w_fpix
        xor [ss:si],al
        inc dx
        cmp dx,9
        jb .row
        inc bx
        jmp short .col
.x:     ret

hmore:  mov bx,186
.c:     mov dx,0
.r:     call fclr0
        inc dx
        cmp dx,9
        jb .r
        inc bx
        cmp bx,240
        jb .c
        mov si,s_hmore
        cmp word [bp-0x116],0
        je .t
        mov si,s_hmore2
.t:     mov bx,186
        jmp w_mstr

w_mstr:   push ax
        push dx
        push si
        mov dx,1
.c:     mov al,[cs:si]
        or al,al
        jz .x
        call 0xF800:0x7F44
        add bx,6
        inc si
        jmp short .c
.x:     pop si
        pop dx
        pop ax
        ret

numtxt: push cx
        push dx
        push di
        mov di,w_vbuf+8
.s:     mov cl,[cs:si]
        mov [cs:di],cl
        inc si
        inc di
        or cl,cl
        jnz .s
        mov si,w_vbuf+8
        mov cx,10
.d:     xor dx,dx
        div cx
        dec si
        add dl,'0'
        mov [cs:si],dl
        or ax,ax
        jnz .d
        pop di
        pop dx
        pop cx
        ret

zoomtxt:
        push cx
        mov cx,[bp-0x10a]
        cmp cx,8
        jbe .z
        mov cx,8
.z:     mov ax,1
        shl ax,cl
        mov si,s_empty
        call numtxt
        sub si,4
        mov ax,[cs:s_zpre]
        mov [cs:si],ax
        mov ax,[cs:s_zpre+2]
        mov [cs:si+2],ax
        pop cx
        ret
s_empty: db 0

w_mval: push es
        push di
        mov al,[cs:w_hsel]
        cmp al,2
        jne .v2
        mov si,s_off
        call cursnd
        jc .x
        push bx
        call revfind
        pop bx
        mov si,s_off
        jc .x
        mov si,s_on
        jmp short .x
.v2:    mov si,s_nopad
        call cursnd
        jc .x
        call fnote
        jc .x
        mov al,[es:di+0x0B]
        cmp byte [cs:w_hsel],0
        je .ms
        mov si,s_off
        cmp byte [es:di+0x0D],0
        jne .x
        mov al,[es:di+0x0C]
.ms:    xor ah,ah
        mov si,ax
        shl si,1
        mov ax,[cs:envms+si]
        mov si,s_ms
        call numtxt
.x:     pop di
        pop es
        ret

wprev:  mov al,[bp+6]
        mov [bp-0x24],al
        push ax
        push di
        push es
        mov di,0x7800
        mov es,di
        cmp word [es:0],'VW'
        jne .x
        cmp word [es:2],'50'
        jne .x
        cmp byte [es:6],1
        jne .x
        call fnote
        jc .x
        mov ah,[es:di+0x0B]
        mov [bp-0x24+0x0B],ah
        cmp byte [es:di+0x0D],0
        jne .x
        mov ah,[es:di+0x0C]
        mov [bp-0x24+0x0C],ah
.x:     pop es
        pop di
        pop ax
        retf
