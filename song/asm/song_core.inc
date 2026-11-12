T_SEQ   equ 98
D_SEQ   equ 99
MAXS    equ 97
MAXI    equ 64
MAXG    equ 15
MAXF    equ 200
MAXDEP  equ 8
MAXBAR  equ 999

%macro OS 2
        call %1:%2
%endmacro

items:   times MAXI*6 db 0
seqlen:  times 100 dw 0
seqts:   times 100 dw 0
OWN     equ 0x6000
TSA     equ 0x6400
TMPTS   equ 0x6C00
FAL     equ 0x7400
NAMES   equ 0x7500
flat:    times MAXF*4 db 0
nflat:   dw 0
cur:     db 0
sel:     db 0FFh
view:    dw 1
noview:  db 0
cpb:     dw 2
stk:     times MAXDEP db 0
nstk:    db 0
f_type:  db 0
f_num:   db 1
         db 0
f_bar:   dw 1
f_rep:   db 1
         db 0
experr:  db 0
fidx:    db 0
pend:   db 0
deepf:  db 0
stale:   db 0
prevseq: db 0
msgp:    dw 0
err:     db 0
lanes:   times MAXI db 0
lend:    times 4 dw 0
buf:     times 48 db 0
blob:    times 4+MAXI*6+2 db 0
BLOBMAX  equ 4+MAXI*6+2

o_seq:   dw s_seq, 0x09DF, s_grp, 0x09DF, 0, 0
s_seq:   db 'SEQ',0
s_grp:   db 'GRP',0
s_empty: db 0
s_bar:   db ' B:',0
s_rep:   db ' x',0
s_title: db 'SONG',0
s_gtit:  db 'SONG - GRUPPO ',0
s_keys:  db '<Add>    <Remove>  <Open>    <Back>',0
s_vuota: db 'VUOTA: <Add> AGGIUNGE UNA SEQ',0
s_ruler: db 'Bar',0
s_more:  db '+',0
s_ddata: db 'SONG DATA       ',0
s_dplay: db 'SONG            ',0
m_full:  db 'MAX 64 BLOCCHI',0
m_cyc:   db 'IL GRUPPO CONTIENE QUESTO GRUPPO',0
m_deep:  db 'MAX 8 LIVELLI DI GRUPPI',0
m_long:  db 'SONG TROPPO LUNGA (MAX 999 BATT.)',0
m_play:  db 'STOP PER APPLICARE LE MODIFICHE',0
m_rerr:  db 'ERRORE DI MONTAGGIO (MEMORIA?)',0
m_noseq: db 'SEQ VUOTA',0
m_many:  db 'TROPPI BLOCCHI ESPANSI (MAX 200)',0
m_grp:   db 'NON E UN GRUPPO',0
m_rec:   db 'PER REGISTRARE VAI ALLA MAIN',0
m_mkr:   db 'MONTAGGIO...',0

gxy:    push ax
        push bx
        push cx
        push dx
        push es
        xor dx,dx
        mov dl,al
        push dx
        mov dl,ah
        push dx
        OS 0xB1B1,0x0026
        add sp,4
        pop es
        pop dx
        pop cx
        pop bx
        pop ax
        ret

pcs:    push ax
        push bx
        push cx
        push dx
        push es
        push cs
        push si
        OS 0xB1B1,0x005B
        add sp,4
        pop es
        pop dx
        pop cx
        pop bx
        pop ax
        ret

prep:   push ax
        push bx
        push cx
        push dx
        push es
        push cx
        xor ah,ah
        push ax
        OS 0xB1B1,0x0097
        add sp,4
        pop es
        pop dx
        pop cx
        pop bx
        pop ax
        ret

pnum:   push di
        push cx
        mov di,buf+8
        mov byte [cs:di],0
        xor ch,ch
.l:     xor dx,dx
        mov bx,10
        div bx
        add dl,'0'
        dec di
        mov [cs:di],dl
        loop .l
        mov si,di
        call pcs
        pop cx
        pop di
        ret
cls:    push si
        xor si,si
.c:     mov ax,si
        mov ah,al
        xor al,al
        call gxy
        mov al,' '
        mov cx,40
        call prep
        inc si
        cmp si,8
        jb .c
        pop si
        ret

idle:   cmp byte [0xA7AE],0
        jne .x
        cmp byte [0xA7AF],0
.x:     ret

iptr:   xor bh,bh
        imul bx,bx,6
        add bx,items
        ret

reflen: test al,80h
        jnz .g
        push bx
        xor ah,ah
        mov bx,ax
        shl bx,1
        mov ax,[cs:seqlen+bx]
        pop bx
        ret
.g:     and al,7Fh
        mov ah,MAXDEP+1
        jmp grplen

grplen: push bp
        mov bp,sp
        sub sp,6
        push bx
        push cx
        push dx
        push si
        xor bx,bx
        mov bl,al
        mov [bp-2],bx
        mov bl,ah
        mov word [bp-6],0
        or bx,bx
        jnz .dok
        mov byte [cs:deepf],1
        jmp .done
.dok:   dec bx
        mov [bp-4],bx
        xor si,si
.l:     mov bx,si
        call iptr
        cmp byte [cs:bx],0
        je .n
        mov al,[cs:bx+1]
        cmp al,[bp-2]
        jne .n
        mov al,[cs:bx]
        test al,80h
        jz .s
        and al,7Fh
        mov ah,[bp-4]
        call grplen
        jmp short .h
.s:     call reflen
.h:     mov bx,si
        call iptr
        xor dx,dx
        mov dl,[cs:bx+4]
        mul dx
        or ax,ax
        jz .n
        add ax,[cs:bx+2]
        dec ax
        cmp ax,[bp-6]
        jbe .n
        mov [bp-6],ax
.n:     inc si
        cmp si,MAXI
        jb .l
.done:  mov ax,[bp-6]
        pop si
        pop dx
        pop cx
        pop bx
        mov sp,bp
        pop bp
        ret

blklen: push dx
        mov al,[cs:bx]
        call reflen
        xor dx,dx
        mov dl,[cs:bx+4]
        mul dx
        pop dx
        ret

loadseq:
        push bx
        push cx
        push dx
        xor ah,ah
        push ax
        push ds
        push word 0x9208
        OS 0xDF4F,0x0009
        add sp,4
        pop ax
        push ax
        push byte 0
        push ax
        push ds
        push word 0x9208
        OS 0xE521,0x0006
        add sp,8
        pop ax
        xor ax,ax
        cmp byte [0x9208],0
        jl .x
        mov ax,[0x9238]
.x:     pop dx
        pop cx
        pop bx
        ret

selseq: xor ah,ah
        mov [0x8C8C],al
        push byte 1
        push ax
        push ds
        push word 0x9208
        OS 0xE521,0x0006
        add sp,8
        OS 0xDE32,0x000F
        ret

seqname:
        xor ah,ah
        mov cx,ax
        push cs
        push word buf
        mov al,dl
        cbw
        push ax
        push cx
        OS 0xE4D6,0x000D
        add sp,8
        mov byte [cs:buf+16],0
        ret

cmpbuf: push cx
        push di
        push es
        push cs
        pop es
        mov di,buf
        mov cx,16
        cld
        cs repe cmpsb
        pop es
        pop di
        pop cx
        ret

ownseq: push si
        mov dl,0FFh
        call seqname
        pop si
        push si
        call cmpbuf
        je .ok
        mov si,s_unused
        call cmpbuf
        je .ok
        pop si
        stc
        ret
.ok:    pop si
        clc
        ret
s_unused: db '(unused)        '

lens:   push si
        push di
        mov di,1
.l:     mov bx,di
        shl bx,1
        mov word [cs:seqlen+bx],0

        xor si,si
.f:     mov bx,si
        call iptr
        mov al,[cs:bx]
        xor ah,ah
        cmp ax,di
        je .use
        inc si
        cmp si,MAXI
        jb .f
        jmp short .n
.use:   mov ax,di
        call len1
.n:     inc di
        cmp di,MAXS
        jbe .l
        pop di
        pop si
        ret

len1:   push bx
        push cx
        push si
        xor ah,ah
        mov si,ax
        shl si,1
        call loadseq
        mov [cs:seqlen+si],ax
        mov word [cs:seqts+si],0
        or ax,ax
        jz .x
        mov cx,ax
        call tsscan
        mov ax,[cs:TMPTS+2]
        mov bx,2
.c:     cmp [cs:TMPTS+bx],ax
        jne .x
        add bx,2
        loop .c
        mov [cs:seqts+si],ax
.x:     pop si
        pop cx
        pop bx
        ret

gettsof:
        push bx
        push di
        push es
        mov bx,si
        shl bx,1
        mov cx,[cs:seqlen+bx]
        mov ax,[cs:seqts+bx]
        or ax,ax
        jz .ld
        push cx
        push cs
        pop es
        mov di,TMPTS+2
        cld
        rep stosw
        pop cx
        jmp short .x
.ld:    mov ax,si
        call loadseq
        call tsscan
.x:     pop es
        pop di
        pop bx
        ret

expand: push bp
        mov bp,sp
        sub sp,8
        push bx
        push cx
        push si
        push di
        xor bx,bx
        mov bl,al
        mov [bp-2],bx
        mov [bp-4],dx
        mov bl,ah
        dec bx
        mov [bp-6],bx
        js .ok
        xor si,si
.l:     mov bx,si
        call iptr
        cmp byte [cs:bx],0
        je .n
        mov al,[cs:bx+1]
        cmp al,[bp-2]
        jne .n
        mov ax,[cs:bx+2]
        add ax,[bp-4]
        dec ax
        mov [bp-8],ax
        mov al,[cs:bx]
        test al,80h
        jnz .grp

        xor ah,ah
        push bx
        mov bx,ax
        shl bx,1
        cmp word [cs:seqlen+bx],0
        pop bx
        je .n
        mov cx,[cs:nflat]
        cmp cx,MAXF
        jae .many
        push bx
        mov di,cx
        shl di,2
        add di,flat
        mov [cs:di],al
        mov al,[cs:bx+4]
        mov [cs:di+1],al
        mov ax,[bp-8]
        mov [cs:di+2],ax
        pop bx
        inc word [cs:nflat]
        jmp short .n
.grp:   cmp word [bp-6],0
        jg .gok
        mov byte [cs:experr],2
        jmp .many2
.gok:
        and al,7Fh
        mov ah,MAXDEP+1
        push bx
        call grplen
        pop bx
        or ax,ax
        jz .n
        mov cx,ax
        xor dx,dx
        mov dl,[cs:bx+4]
        push dx
        mov dx,[bp-8]
.r:     push cx
        push dx
        mov al,[cs:bx]
        and al,7Fh
        mov ah,[bp-6]
        push bx
        call expand
        pop bx
        pop dx
        pop cx
        jc .err2
        add dx,cx
        pop ax
        dec ax
        push ax
        jnz .r
        pop ax
.n:     inc si
        cmp si,MAXI
        jb .l
.ok:    clc
        jmp short .x
.err2:  pop ax
        jmp short .many2
.many:  mov byte [cs:experr],1
.many2: stc
.x:     pop di
        pop si
        pop cx
        pop bx
        mov sp,bp
        pop bp
        ret

songlen:
        mov byte [cs:deepf],0
        mov ax,(MAXDEP+1)*256+0
        call grplen
        cmp byte [cs:deepf],0
        jne .l
        cmp ax,MAXBAR
        ja .l
        clc
        ret
.l:     stc
        ret

ts_w:   dd 0
ts_r:   dd 0
ts_p1:  dd 0
ts_p0:  dd 0
ts_cnt: dd 0
ts_ld:  mov ax,[bx]
        mov dx,[bx+2]
        jmp u_lin

ts_nrm: cmp ax,[cs:ts_w]
        jne .p
        cmp dx,[cs:ts_w+2]
        jne .p
        mov ax,[cs:ts_r]
        mov dx,[cs:ts_r+2]
.p:     cmp ax,[cs:ts_p1]
        jne .x
        cmp dx,[cs:ts_p1+2]
        jne .x
        mov ax,[cs:ts_p0]
        mov dx,[cs:ts_p0+2]
.x:     ret

ts_rd:  push es
        push di
        call u_ptr
        mov bl,[es:di]
        pop di
        pop es
        ret
ts_nx:  add ax,1
        adc dx,0
        jmp ts_nrm

tsscan: push si
        push di
        push bx
        push cx
        push es
        push cs
        pop es
        mov di,TMPTS
        push cx
        inc cx
        xor ax,ax
        cld
        rep stosw
        pop cx
        mov [cs:ts_cnt],cx
        mov bx,0x921E
        call ts_ld
        mov [cs:ts_w],ax
        mov [cs:ts_w+2],dx
        mov bx,0x921A
        call ts_ld
        mov [cs:ts_r],ax
        mov [cs:ts_r+2],dx
        mov bx,0x920E
        call ts_ld
        mov [cs:ts_p1],ax
        mov [cs:ts_p1+2],dx
        mov bx,0x9212
        call ts_ld
        mov [cs:ts_p0],ax
        mov [cs:ts_p0+2],dx
        mov bx,0x9216
        call ts_ld
        call ts_nrm
        call ts_rd
        cmp bl,0xFF
        jne .ev
        call ts_nx
.ev:    xor si,si
.l:     dec si
        jz .fill
        call ts_rd
        cmp bl,0xFF
        je .fill
        cmp bl,0x80
        jb .fill
        mov bh,bl
        call ts_nx
        and bh,0xF8
        cmp bh,0xA8
        jne .skip

        call ts_rd
        mov cl,bl
        call ts_nx
        call ts_rd
        mov ch,bl
        call ts_nx
        call ts_rd
        mov [cs:ts_num],bl
        call ts_nx
        call ts_rd
        mov [cs:ts_den],bl
        call ts_nx

        xor bh,bh
        mov bl,ch
        shl bx,7
        or bl,cl
        or bx,bx
        jz .l
        cmp bx,[cs:ts_cnt]
        ja .l
        cmp byte [cs:ts_num],0
        je .l
        cmp byte [cs:ts_den],0
        je .l
        shl bx,1
        push ax
        mov al,[cs:ts_num]
        mov ah,[cs:ts_den]
        mov [cs:TMPTS+bx],ax
        pop ax
        jmp .l
.skip:  call ts_rd
        cmp bl,0x80
        jae .l
        call ts_nx
        jmp short .skip
.fill:
        mov cx,[cs:ts_cnt]
        mov ax,0x0404
        mov bx,2
.f:     jcxz .x
        cmp word [cs:TMPTS+bx],0
        jne .f1
        mov [cs:TMPTS+bx],ax
.f1:    mov ax,[cs:TMPTS+bx]
        add bx,2
        loop .f
.x:     pop es
        pop cx
        pop bx
        pop di
        pop si
        ret
ts_num: db 0
ts_den: db 0

mkts_L: dw 0
mkts:   push si
        push di
        push bx
        push cx
        push dx
        push es
        cmp ax,MAXBAR
        jbe .l0
        mov ax,MAXBAR
.l0:    mov [cs:mkts_L],ax
        push cs
        pop es
        cld
        mov di,OWN
        mov cx,1000
        mov al,0FFh
        rep stosb
        mov di,TSA
        mov cx,1000
        xor ax,ax
        rep stosw

        xor si,si
.o:     cmp si,[cs:nflat]
        jae .od
        mov bx,si
        shl bx,2
        add bx,flat
        xor ax,ax
        mov al,[cs:bx]
        mov di,ax
        shl di,1
        mov ax,[cs:seqlen+di]
        xor dx,dx
        mov dl,[cs:bx+1]
        mul dx
        or dx,dx
        jz .o0
        mov ax,0FFFFh
.o0:    mov cx,ax
        mov di,[cs:bx+2]
.ob:    jcxz .on
        cmp di,[cs:mkts_L]
        ja .on
        mov al,[cs:OWN+di]
        cmp al,0FFh
        je .set
        push bx
        xor ah,ah
        mov bx,ax
        shl bx,2
        mov ax,[cs:flat+bx+2]
        pop bx
        cmp ax,[cs:bx+2]
        jbe .nx
.set:   mov ax,si
        mov [cs:OWN+di],al
.nx:    inc di
        dec cx
        jmp short .ob
.on:    inc si
        jmp short .o
.od:
        mov si,1
.s:
        mov di,1
.s1:    cmp di,[cs:mkts_L]
        ja .sn
        call ownseqof
        xor ah,ah
        cmp ax,si
        je .sl
        inc di
        jmp short .s1
.sl:    call gettsof
        mov di,1
.s2:    cmp di,[cs:mkts_L]
        ja .sn
        call ownseqof
        xor ah,ah
        cmp ax,si
        jne .s3

        xor bx,bx
        mov bl,[cs:OWN+di]
        shl bx,2
        mov ax,di
        sub ax,[cs:flat+bx+2]
        xor dx,dx
        div cx
        mov bx,dx
        inc bx
        shl bx,1
        mov ax,[cs:TMPTS+bx]
        mov bx,di
        shl bx,1
        mov [cs:TSA+bx],ax
.s3:    inc di
        jmp short .s2
.sn:    inc si
        cmp si,MAXS
        jbe .s

        mov ax,0x0404
        mov bx,2
        mov cx,[cs:mkts_L]
        jcxz .hx
.g:     cmp word [cs:TSA+bx],0
        je .g1
        mov ax,[cs:TSA+bx]
        jmp short .g2
.g1:    add bx,2
        loop .g
.g2:    mov bx,2
        mov cx,[cs:mkts_L]
.h:     cmp word [cs:TSA+bx],0
        jne .h1
        mov [cs:TSA+bx],ax
.h1:    mov ax,[cs:TSA+bx]
        add bx,2
        loop .h
.hx:

        push cs
        pop es
        cld
        mov di,FAL
        mov cx,MAXF
        xor al,al
        rep stosb
        mov si,1
.a:     xor di,di
.a1:    cmp di,[cs:nflat]
        jae .an
        mov bx,di
        shl bx,2
        xor ax,ax
        mov al,[cs:flat+bx]
        cmp ax,si
        je .al
        inc di
        jmp short .a1
.al:    call gettsof
.a2:    cmp di,[cs:nflat]
        jae .an
        mov bx,di
        shl bx,2
        xor ax,ax
        mov al,[cs:flat+bx]
        cmp ax,si
        jne .a5
        call aligned
        mov [cs:FAL+di],al
.a5:    inc di
        jmp short .a2
.an:    inc si
        cmp si,MAXS
        jbe .a
        pop es
        pop dx
        pop cx
        pop bx
        pop di
        pop si
        ret

aligned:
        push bx
        push cx
        push dx
        push si
        push di
        mov si,cx
        mov bx,di
        shl bx,2
        mov di,[cs:flat+bx+2]
        xor ax,ax
        mov al,[cs:flat+bx+1]
        mul si
        mov cx,ax
        mov bx,1
.l:     jcxz .ok
        cmp di,[cs:mkts_L]
        ja .ok
        push bx
        shl bx,1
        mov ax,[cs:TMPTS+bx]
        mov bx,di
        shl bx,1
        cmp ax,[cs:TSA+bx]
        pop bx
        jne .no
        inc di
        inc bx
        cmp bx,si
        jbe .n
        mov bx,1
.n:     dec cx
        jmp short .l
.ok:    mov al,1
        jmp short .x
.no:    xor al,al
.x:     pop di
        pop si
        pop dx
        pop cx
        pop bx
        ret

ownseqof:
        push bx
        xor bx,bx
        mov bl,[cs:OWN+di]
        xor al,al
        cmp bl,0FFh
        je .x
        shl bx,2
        mov al,[cs:flat+bx]
.x:     pop bx
        ret

cpyev:  push ax
        push bx
        mov al,[cs:si]
        mov [0x9658],al
        mov byte [0x9657],0
        mov word [0x966D],1
        mov word [0x966B],0x0100
        xor ah,ah
        mov bx,ax
        shl bx,1
        mov ax,[cs:seqlen+bx]
        inc ax
        mov [0x9669],ax
        mov word [0x9667],0x0100
        mov byte [0x9656],T_SEQ
        mov byte [0x9655],0
        mov byte [0x85B6],1
        pop bx
        pop ax
        mov [0x9653],ax
        mov [0x9665],dx
        mov word [0x9663],0x0100
        OS 0xE3ED,0x06F6
        cmp ax,-3
        je .c2
        or ax,ax
        jl .e
.c2:    push cs
        push word filt
        push byte 1
        OS 0xE3ED,0x000A
        add sp,6
        or ax,ax
        jl .e
        clc
        ret
.e:     stc
        ret

filt:   times 64 db 0
render: push bp
        mov bp,sp
        sub sp,12

        push si
        push di
        mov byte [cs:stale],0
        mov si,s_dplay
        mov al,T_SEQ
        call ownseq
        jnc .own
        mov word [cs:msgp],m_t98
        jmp .fail
.own:   call lens
        call songlen
        jnc .lenok
        mov word [cs:msgp],m_long
        cmp byte [cs:deepf],0
        je .fl
        mov word [cs:msgp],m_deep
.fl:
        jmp .fail
.lenok: mov [bp-2],ax
        mov word [cs:nflat],0
        mov ax,(MAXDEP+1)*256+0
        mov dx,1
        mov byte [cs:experr],0
        call expand
        jnc .exok
        mov word [cs:msgp],m_many
        cmp byte [cs:experr],2
        jne .fx
        mov word [cs:msgp],m_deep
.fx:    jmp .fail
.exok:  mov ax,[bp-2]
        call mkts

        push ds
        push word 0x9208
        OS 0xDF4F,0x0009
        add sp,4
        push byte T_SEQ
        OS 0xE12D,0x0009
        add sp,2
        cmp word [cs:nflat],0
        jne .some
        jmp .empty
.some:
        mov si,flat
        mov cx,[cs:nflat]
        mov di,si
.mn:    mov ax,[cs:si+2]
        cmp ax,[cs:di+2]
        jae .mn2
        mov di,si
.mn2:   add si,4
        loop .mn
        xor ax,ax
        mov al,[cs:di]
        mov [bp-4],ax

        push byte T_SEQ
        push ax
        OS 0xE08C,0x0001
        add sp,4
        or ax,ax
        jz .cp
        jmp .rerr
.cp:    mov al,T_SEQ
        call loadseq
        or ax,ax
        jnz .ld
        jmp .rerr
.ld:    mov [bp-6],ax

        mov dx,[bp-2]
.ru:    or dx,dx
        jz .rud
        mov bx,dx
        shl bx,1
        mov ax,[cs:TSA+bx]
        mov cx,dx
.ru1:   cmp cx,1
        jbe .ru2
        mov bx,cx
        dec bx
        shl bx,1
        cmp [cs:TSA+bx],ax
        jne .ru2
        dec cx
        jmp short .ru1
.ru2:   push cx
        push dx
        mov bl,ah
        xor bh,bh
        push bx
        xor ah,ah
        push ax
        push byte 1
        sub dx,cx
        inc dx
        push dx
        OS 0xE2F9,0x000A
        add sp,8
        mov [bp-12],ax
        push byte 1
        push ds
        push word 0x9208
        OS 0xDE36,0x000C
        add sp,6
        pop dx
        pop cx
        cmp word [bp-12],0
        jge .ru3
        jmp .rerr
.ru3:   mov dx,cx
        dec dx
        jmp short .ru
.rud:

        mov ax,[bp-2]
        mov bx,ax
        add bx,[bp-6]
        inc bx
        inc ax
        push bx
        push ax
        OS 0xE122,0x0007
        add sp,4
        mov al,T_SEQ
        call loadseq
        cmp ax,[bp-2]
        je .bars
        jmp .rerr
.bars:
        mov si,flat
        mov cx,[cs:nflat]
.cv:    push cx
        push si
        mov al,[cs:si+1]
        xor ah,ah
        mov dx,[cs:si+2]
        mov bx,si
        sub bx,flat
        shr bx,2
        cmp byte [cs:FAL+bx],0
        je .cvr
        call cpyev
        jc .cverr
        jmp short .cvn
.cvr:   mov cx,ax
.cvr1:  push cx
        push dx
        mov ax,1
        call cpyev
        pop dx
        pop cx
        jc .cverr
        xor bx,bx
        mov bl,[cs:si]
        shl bx,1
        add dx,[cs:seqlen+bx]
        loop .cvr1
.cvn:
        pop si
        pop cx
        add si,4
        loop .cv

        mov al,T_SEQ
        call selseq
        push cs
        push word s_dplay
        push byte -1
        push byte T_SEQ
        OS 0xE582,0x0000
        add sp,8
        and byte [0x9209],0FEh
        clc
        jmp short .x
.cverr: pop si
        pop cx
.rerr:  mov word [cs:msgp],m_rerr
.fail:  mov byte [cs:stale],1
        mov al,[cs:prevseq]
        call selseq
        stc
        jmp short .x
.empty: mov al,[cs:prevseq]
        call selseq
        clc
.x:     pop di
        pop si
        mov sp,bp
        pop bp
        ret
m_t98:  db 'SEQ 98 OCCUPATA: LIBERALA',0
m_t99:  db 'SEQ 99 OCCUPATA: SONG NON SALVATA',0

NTRK    equ 33
cbuf:   times NTRK*16+1 db 0

mkblob: push si
        push di
        mov di,blob+4
        xor si,si
        xor dx,dx
.l:     mov bx,si
        call iptr
        cmp byte [cs:bx],0
        je .n
        push si
        mov si,bx
        mov cx,6
.c:     mov al,[cs:si]
        mov [cs:di],al
        inc si
        inc di
        loop .c
        pop si
        inc dx
.n:     inc si
        cmp si,MAXI
        jb .l
        mov word [cs:blob],'RS'
        mov byte [cs:blob+2],1
        mov [cs:blob+3],dl

        mov cx,di
        sub cx,blob
        xor ax,ax
        mov si,blob
.s:     xor bx,bx
        mov bl,[cs:si]
        add ax,bx
        inc si
        cmp si,di
        jb .s
        mov [cs:di],ax
        add di,2
        mov cx,di
        sub cx,blob
        pop di
        pop si
        ret

enc:    push si
        push di
        mov si,blob
        mov di,cbuf
        mov bx,cx
        add bx,blob
.l:     cmp si,bx
        jae .pad
        mov al,[cs:si]
        mov ah,[cs:si+1]
        mov dl,[cs:si+2]

        push bx
        mov bl,al
        shr bl,2
        add bl,'0'
        mov [cs:di],bl
        mov bl,al
        and bl,3
        shl bl,4
        mov bh,ah
        shr bh,4
        or bl,bh
        add bl,'0'
        mov [cs:di+1],bl
        mov bl,ah
        and bl,0Fh
        shl bl,2
        mov bh,dl
        shr bh,6
        or bl,bh
        add bl,'0'
        mov [cs:di+2],bl
        mov bl,dl
        and bl,3Fh
        add bl,'0'
        mov [cs:di+3],bl
        pop bx
        add si,3
        add di,4
        jmp short .l
.pad:   cmp di,cbuf+NTRK*16
        jae .x
        mov byte [cs:di],'0'
        inc di
        jmp short .pad
.x:     pop di
        pop si
        ret

dec6:   push si
        push di
        mov si,cbuf
        mov di,blob
.l:     cmp di,blob+BLOBMAX
        jae .ok
        mov cx,4
        xor dx,dx
        xor bx,bx
        xor ax,ax
.c:     mov al,[cs:si]
        sub al,'0'
        cmp al,63
        ja .bad

        push cx
        mov cx,6
.sh:    shl word [cs:acc],1
        rcl byte [cs:acc+2],1
        loop .sh
        pop cx
        or [cs:acc],al
        inc si
        loop .c
        mov al,[cs:acc+2]
        mov [cs:di],al
        mov al,[cs:acc+1]
        mov [cs:di+1],al
        mov al,[cs:acc]
        mov [cs:di+2],al
        mov word [cs:acc],0
        mov byte [cs:acc+2],0
        add di,3
        jmp short .l
.ok:    clc
        jmp short .x
.bad:   stc
.x:     pop di
        pop si
        ret
acc:    db 0,0,0

mk99:   mov si,s_ddata
        mov al,D_SEQ
        call ownseq
        jc .x
        mov dl,0FFh
        mov al,D_SEQ
        call seqname
        mov si,s_unused
        call cmpbuf
        jne .ok
        push word [0x846D]
        mov word [0x846D],1
        push byte D_SEQ
        OS 0xE0AA,0x000A
        add sp,2
        pop word [0x846D]
        push cs
        push word s_ddata
        push byte -1
        push byte D_SEQ
        OS 0xE582,0x0000
        add sp,8
.ok:    clc
.x:     ret

save:   push si
        push di
        call idle
        jne .x
        call mk99
        jnc .w
        mov word [cs:msgp],m_t99
        jmp short .x
.w:     call mkblob
        call enc
        xor di,di
.t:     mov si,di
        shl si,4
        add si,cbuf
        mov al,[cs:si+16]
        push ax
        mov byte [cs:si+16],0
        push cs
        push si
        lea ax,[di+1]
        push ax
        push byte D_SEQ
        OS 0xE4FA,0x000C
        add sp,8
        pop ax
        mov si,di
        shl si,4
        add si,cbuf
        mov [cs:si+16],al
        inc di
        cmp di,NTRK
        jb .t
.x:     pop di
        pop si
        ret

load:   push si
        push di

        push cs
        pop es
        mov di,items
        mov cx,MAXI*6
        xor al,al
        cld
        rep stosb
        mov al,D_SEQ
        mov dl,0FFh
        call seqname
        mov si,s_ddata
        call cmpbuf
        jne .x
        xor di,di
.t:     mov ax,D_SEQ
        lea dx,[di+1]
        call seqname
        mov si,buf
        mov bx,di
        shl bx,4
        add bx,cbuf
        mov cx,16
.c:     mov al,[cs:si]
        mov [cs:bx],al
        inc si
        inc bx
        loop .c
        inc di
        cmp di,NTRK
        jb .t
        call dec6
        jc .x
        cmp word [cs:blob],'RS'
        jne .x
        cmp byte [cs:blob+2],1
        jne .x
        xor cx,cx
        mov cl,[cs:blob+3]
        cmp cx,MAXI
        ja .x

        mov ax,cx
        mov dx,6
        mul dx
        add ax,4
        mov bx,ax
        xor ax,ax
        xor si,si
.s:     cmp si,bx
        jae .sc
        xor dx,dx
        mov dl,[cs:blob+si]
        add ax,dx
        inc si
        jmp short .s
.sc:    cmp ax,[cs:blob+bx]
        jne .x

        mov si,blob+4
        mov di,items
        jcxz .x
.cp:    push cx
        mov cx,6
.cb:    mov al,[cs:si]
        mov [cs:di],al
        inc si
        inc di
        loop .cb
        pop cx
        loop .cp
        call sanity
.x:     pop di
        pop si
        ret

sanity: xor si,si
.l:     mov bx,si
        call iptr
        mov al,[cs:bx]
        or al,al
        jz .n
        test al,80h
        jnz .g
        cmp al,MAXS
        ja .k
        jmp short .c
.g:     and al,7Fh
        jz .k
        cmp al,MAXG
        ja .k
.c:     cmp byte [cs:bx+1],MAXG
        ja .k
        mov ax,[cs:bx+2]
        or ax,ax
        jz .k
        cmp ax,MAXBAR
        ja .k
        mov al,[cs:bx+4]
        or al,al
        jz .k
        cmp al,99
        ja .k
        jmp short .n
.k:     mov byte [cs:bx],0
.n:     inc si
        cmp si,MAXI
        jb .l
        ret

selmove:
        push si
        push di
        mov [cs:dir_],al
        mov dl,[cs:sel]
        mov dh,0FFh
        xor si,si
.l:     mov bx,si
        call iptr
        cmp byte [cs:bx],0
        je .n
        mov al,[cs:bx+1]
        cmp al,[cs:cur]
        jne .n
        mov ax,si
        cmp dl,0FFh
        je .cand0

        push bx
        mov bl,dl
        call iptr
        mov cx,[cs:bx+2]
        pop bx
        mov di,[cs:bx+2]
        cmp byte [cs:dir_],1
        jne .back

        cmp di,cx
        ja .cand
        jb .n
        cmp al,dl
        jbe .n
        jmp short .cand
.back:  cmp di,cx
        jb .cand
        ja .n
        cmp al,dl
        jae .n
.cand:
        cmp dh,0FFh
        je .take
        push bx
        mov bl,dh
        call iptr
        mov cx,[cs:bx+2]
        pop bx
        mov di,[cs:bx+2]
        cmp byte [cs:dir_],1
        jne .bk2
        cmp di,cx
        jb .take
        ja .n
        cmp al,dh
        jb .take
        jmp short .n
.bk2:   cmp di,cx
        ja .take
        jb .n
        cmp al,dh
        ja .take
        jmp short .n
.cand0:
        jmp short .cand
.take:  mov dh,al
.n:     inc si
        cmp si,MAXI
        jb .l
        cmp dh,0FFh
        je .x
        mov [cs:sel],dh
.x:     pop di
        pop si
        ret
dir_:   db 1

selfirst:
        mov byte [cs:sel],0FFh
        mov al,1
        jmp selmove

selok:  mov bl,[cs:sel]
        cmp bl,0FFh
        je .no
        call iptr
        cmp byte [cs:bx],0
        je .no
        mov al,[cs:bx+1]
        cmp al,[cs:cur]
        jne .no
        test sp,sp
        ret
.no:    cmp al,al
        ret

contains:
        push cx
        mov cl,MAXDEP
        call .rec
        pop cx
        ret
.rec:   dec cl
        jz .no
        push si
        push bx
        xor si,si
.l:     mov bx,si
        call iptr
        cmp byte [cs:bx],0
        je .n
        cmp [cs:bx+1],al
        jne .n
        mov dl,[cs:bx]
        test dl,80h
        jz .n
        and dl,7Fh
        cmp dl,ah
        je .yes
        push ax
        mov al,dl
        call .rec
        pop ax
        jc .yes
.n:     inc si
        cmp si,MAXI
        jb .l
        pop bx
        pop si
        inc cl
.no:    clc
        ret
.yes:   pop bx
        pop si
        inc cl
        stc
        ret

rowb:   times 41 db 0
VCOLS   equ 32

dolanes:
        push si
        push di
        push cs
        pop es
        mov di,lanes
        mov cx,MAXI
        mov al,0FFh
        cld
        rep stosb
        mov word [cs:lend],0
        mov word [cs:lend+2],0
        mov word [cs:lend+4],0
        mov word [cs:lend+6],0
.pick:
        mov dl,0FFh
        xor si,si
.l:     mov bx,si
        call iptr
        cmp byte [cs:bx],0
        je .n
        mov al,[cs:bx+1]
        cmp al,[cs:cur]
        jne .n
        cmp byte [cs:lanes+si],0FFh
        jne .n
        cmp dl,0FFh
        je .t
        mov cx,[cs:bx+2]
        push bx
        mov bl,dl
        call iptr
        cmp cx,[cs:bx+2]
        pop bx
        jae .n
.t:     mov dx,si
.n:     inc si
        cmp si,MAXI
        jb .l
        cmp dl,0FFh
        je .x
        mov bl,dl
        call iptr
        push dx
        call blklen
        pop dx
        or ax,ax
        jnz .ln
        inc ax
.ln:    add ax,[cs:bx+2]
        dec ax
        mov cx,[cs:bx+2]
        xor di,di
.f:     cmp di,4
        jae .ov
        mov si,di
        shl si,1
        cmp [cs:lend+si],cx
        jb .put
        inc di
        jmp short .f
.put:   mov [cs:lend+si],ax
.ov:    xor dh,dh
        mov si,dx
        mov ax,di
        mov [cs:lanes+si],al
        jmp .pick
.x:     pop di
        pop si
        ret

ruler:  push cs
        pop es
        mov di,rowb
        mov cx,40
        mov al,' '
        cld
        rep stosb
        mov byte [cs:rowb+40],0
        mov word [cs:rowb],'Ba'
        mov byte [cs:rowb+2],'r'
        cmp byte [cs:cur],0
        jne .nn
        call nowbar
        mov [cs:lastnow],ax
        mov word [cs:rowb],'No'
        mov byte [cs:rowb+2],'w'
        mov cl,100
        div cl
        add al,'0'
        mov [cs:rowb+4],al
        mov al,ah
        xor ah,ah
        mov cl,10
        div cl
        add ax,'00'
        mov [cs:rowb+5],al
        mov [cs:rowb+6],ah
.nn:
        xor si,si
.l:
        mov ax,si
        xor dx,dx
        div word [cs:cpb]
        or dx,dx
        jnz .n
        add ax,[cs:view]
        cmp ax,MAXBAR
        ja .x
        test si,7
        jnz .dot
        cmp si,VCOLS-3
        ja .dot
        mov di,rowb+8
        add di,si
        mov cl,100
        div cl
        add al,'0'
        mov [cs:di],al
        mov al,ah
        xor ah,ah
        mov cl,10
        div cl
        add ax,'00'
        mov [cs:di+1],al
        mov [cs:di+2],ah
        add si,3
        jmp short .l
.dot:   mov byte [cs:rowb+8+si],'.'
.n:     inc si
        cmp si,VCOLS
        jb .l
.x:     cmp byte [cs:cur],0
        jne .y
        mov ax,[cs:lastnow]
        sub ax,[cs:view]
        jb .y
        mul word [cs:cpb]
        cmp ax,VCOLS
        jae .y
        mov bx,ax
        mov al,[cs:rowb+8+bx]
        cmp al,'.'
        je .mk
        cmp al,' '
        jne .y
.mk:    mov byte [cs:rowb+8+bx],'^'
.y:     mov ax,0x0100
        call gxy
        mov si,rowb
        call pcs
        ret

nowbar: mov ax,[0x9240]
        test byte [0xA7AF],0x15
        jz .t
        mov ax,[0x8A05]
.t:     or ax,ax
        jnz .x
        inc ax
.x:     ret
lastnow: dw 0
active:  db 0
inkey:   db 0

songon: cmp byte [cs:active],0
        je .n
        cmp byte [0xD7CB],0x47
        jne .n
        mov byte [cs:recrej],1
        stc
        ret
.n:     clc
        ret
rec_arm:
        call songon
        jc .no
        test byte [0xA7AD],0xFF
        retf
.no:    or sp,sp
        retf
rec_pb3:
        call songon
        jc .no
        cmp byte [0xA7B3],0
        retf
.no:    cmp sp,sp
        retf
rec_pb1:
        call songon
        jc .no
        cmp byte [0xA7B1],0
        retf
.no:    cmp sp,sp
        retf
recrej: db 0

stop_hook:
        mov byte [0xA761],0
        xor al,al
        cmp byte [0xD7CB],0x47
        jne .x
        cmp byte [cs:active],0
        je .x
        mov al,0x50
.x:     retf

now_hook:
        pusha
        push es
        cmp byte [0xD7CB],0x47
        jne .x
        cmp byte [cs:active],0
        je .x
        cmp byte [cs:inkey],0
        je .x
        cmp byte [cs:cur],0
        jne .x
        call nowbar
        cmp ax,[cs:lastnow]
        je .x
        mov [cs:nowtmp],ax
        push cs
        push word curcol
        push cs
        push word currow
        OS 0xB1B1,0x0081
        add sp,8
        mov ax,[cs:nowtmp]
        cmp ax,[cs:view]
        jb .mv
        push ax
        mov ax,VCOLS
        xor dx,dx
        div word [cs:cpb]
        add ax,[cs:view]
        mov dx,ax
        pop ax
        cmp ax,dx
        jb .r
.mv:    mov [cs:view],ax
        call ruler
        call dolanes
        call drlanes
        jmp short .c
.r:     call ruler
.c:     mov al,[cs:curcol]
        cbw
        push ax
        mov al,[cs:currow]
        cbw
        push ax
        OS 0xB1B1,0x0026
        add sp,4
.x:     pop es
        popa
        retf
nowtmp: dw 0
currow: db 0
curcol: db 0

lbl:    times 20 db 0
mklabel:
        push bx
        push si
        mov al,[cs:bx]
        test al,80h
        jnz .g
        xor ah,ah
        mov si,ax
        shl si,4
        add si,NAMES
        mov cl,10
        div cl
        add ax,'00'
        mov [cs:lbl],al
        mov [cs:lbl+1],ah
        mov di,lbl+2
        mov cx,14
.c:     mov al,[cs:si]
        mov [cs:di],al
        inc si
        inc di
        loop .c
        mov byte [cs:di],0
        jmp short .x
.g:     and al,7Fh
        xor ah,ah
        mov cl,10
        div cl
        add ax,'00'
        mov byte [cs:lbl],'G'
        mov [cs:lbl+1],al
        mov [cs:lbl+2],ah
        push cx
        push di
        push es
        push cs
        pop es
        mov di,lbl+3
        mov cx,17
        xor al,al
        cld
        rep stosb
        pop es
        pop di
        pop cx
.x:     pop si
        pop bx
        ret

drlanes:
        push si
        push di
        xor di,di
.row:   push cs
        pop es
        push di
        mov di,rowb
        mov cx,40
        mov al,' '
        cld
        rep stosb
        pop di
        mov byte [cs:rowb+40],0
        xor si,si
.b:     mov al,[cs:lanes+si]
        xor ah,ah
        cmp ax,di
        je .draw
        cmp al,4
        jne .nb
        cmp di,3
        jne .nb
        mov byte [cs:rowb],'+'
        jmp short .nb
.draw:  mov bx,si
        call iptr
        push si
        call drblock
        pop si
.nb:    inc si
        cmp si,MAXI
        jb .b
        mov ax,di
        add ax,2
        mov ah,al
        xor al,al
        call gxy
        push si
        mov si,rowb
        call pcs
        pop si
        inc di
        cmp di,4
        jb .row
        pop di
        pop si
        ret

drblock:
        push di
        mov dx,si
        mov byte [cs:dbsel],0
        cmp dl,[cs:sel]
        jne .ns
        mov byte [cs:dbsel],1
.ns:    call mklabel
        call blklen
        or ax,ax
        jnz .l1
        inc ax
.l1:    mul word [cs:cpb]
        mov cx,ax
        mov ax,[cs:bx+2]
        sub ax,[cs:view]
        imul word [cs:cpb]
        mov dx,ax
        xor si,si
.p:     cmp si,cx
        jae .x
        mov ax,dx
        add ax,si
        js .nx
        cmp ax,VCOLS
        jge .x
        mov di,rowb+8
        add di,ax
        cmp cx,1
        jne .multi
        mov al,'#'
        cmp byte [cs:dbsel],0
        je .put
        mov al,'*'
        jmp short .put
.multi: or si,si
        jnz .mid
        mov al,'['
        cmp byte [cs:dbsel],0
        je .put
        mov al,'<'
        jmp short .put
.mid:   mov ax,cx
        dec ax
        cmp si,ax
        jne .txt
        mov al,']'
        cmp byte [cs:dbsel],0
        je .put
        mov al,'>'
        jmp short .put
.txt:   mov al,'-'
        cmp si,17
        ja .put
        push bx
        mov bx,si
        dec bx
        mov ah,[cs:lbl+bx]
        pop bx
        or ah,ah
        jz .put
        cmp ah,' '
        je .put
        mov al,ah
.put:   mov [cs:di],al
.nx:    inc si
        jmp short .p
.x:     pop di
        ret
dbsel:  db 0

s_tbuf: times 24 db 0
title:  xor ax,ax
        call gxy
        push cs
        pop es
        mov di,s_tbuf
        mov si,s_title
        cmp byte [cs:cur],0
        je .c
        mov si,s_gtit
.c:     mov al,[cs:si]
        or al,al
        jz .e
        mov [cs:di],al
        inc si
        inc di
        jmp short .c
.e:     cmp byte [cs:cur],0
        je .st
        mov al,[cs:cur]
        xor ah,ah
        mov cl,10
        div cl
        add ax,'00'
        mov [cs:di],al
        mov [cs:di+1],ah
        add di,2
.st:    cmp byte [cs:stale],0
        je .z
        mov word [cs:di],'*'*256+' '
        add di,2
.z:     mov byte [cs:di],0
        push cs
        push word s_tbuf
        OS 0xEBFF,0x0000
        add sp,4
        ret

s_len:  db ' =',0
fields: OS 0xB060,0x000D
        call selok
        jnz .have
        mov ax,0x0600
        call gxy
        mov si,s_vuota
        call pcs
        ret
.have:  mov bl,[cs:sel]
        call iptr
        mov al,[cs:bx]
        mov ah,0
        test al,80h
        jz .s
        and al,7Fh
        mov ah,1
.s:     mov [cs:f_type],ah
        mov [cs:f_num],al
        mov ax,[cs:bx+2]
        mov [cs:f_bar],ax
        mov al,[cs:bx+4]
        mov [cs:f_rep],al
        push bx
        mov ax,0x0600
        call gxy
        push byte 3
        push cs
        push word o_seq
        push cs
        push word f_type
        push cs
        push word s_empty
        OS 0xB354,0x01C6
        add sp,14
        mov ax,0x0603
        call gxy
        mov ax,MAXS
        cmp byte [cs:f_type],0
        je .m
        mov ax,MAXG
.m:     push byte 8
        push ax
        push byte 1
        push byte 2
        push cs
        push word f_num
        push cs
        push word s_empty
        OS 0xB354,0x03B1
        add sp,16
        pop bx
        push bx
        mov ax,0x0606
        call gxy
        call mklabel
        mov si,lbl+2
        cmp byte [cs:f_type],0
        je .nm
        mov si,s_grpn
.nm:    call pcs
        mov ax,0x0616
        call gxy
        push byte 0
        push word MAXBAR
        push byte 1
        push byte 3
        push cs
        push word f_bar
        push cs
        push word s_bar
        OS 0xB354,0x03B1
        add sp,16
        mov ax,0x061C
        call gxy
        push byte 8
        push byte 99
        push byte 1
        push byte 2
        push cs
        push word f_rep
        push cs
        push word s_rep
        OS 0xB354,0x03B1
        add sp,16
        mov ax,0x0620
        call gxy
        mov si,s_len
        call pcs
        pop bx
        call blklen
        mov cx,3
        call pnum
        mov al,[cs:fidx]
        xor ah,ah
        cmp al,4
        jb .fi
        xor al,al
.fi:    push ax
        OS 0xB060,0x0AD9
        add sp,2
        ret
s_grpn: db 'GRUPPO          ',0

keys:   mov ax,0x0700
        call gxy
        mov al,' '
        mov cx,40
        call prep
        mov ax,0x0700
        call gxy
        mov si,[cs:msgp]
        or si,si
        jnz .m
        mov si,s_keys
.m:     call pcs
        ret

fixview:
        mov al,[cs:cur]
        mov ah,MAXDEP+1
        call grplen
        push ax
        mov ax,VCOLS
        xor dx,dx
        div word [cs:cpb]
        pop dx
        cmp dx,ax
        ja .big
        mov word [cs:view],1
        mov byte [cs:noview],0
        ret
.big:   cmp byte [cs:noview],0
        je .go
        mov byte [cs:noview],0
        ret
.go:    call selok
        jz .x
        mov ax,[cs:bx+2]
        cmp ax,[cs:view]
        jb .set
        push ax
        mov ax,VCOLS
        xor dx,dx
        div word [cs:cpb]
        mov dx,ax
        pop ax
        add dx,[cs:view]
        sub dx,2
        cmp ax,dx
        jb .x
.set:   sub ax,1
        jg .ok
        mov ax,1
.ok:    mov [cs:view],ax
.x:     ret

nowview:
        cmp byte [cs:cur],0
        jne .x
        call nowbar
        cmp ax,[cs:view]
        jb .mv
        push ax
        mov ax,VCOLS
        xor dx,dx
        div word [cs:cpb]
        add ax,[cs:view]
        mov dx,ax
        pop ax
        cmp ax,dx
        jb .x
.mv:    mov [cs:view],ax
.x:     mov byte [cs:noview],1
        ret

autozoom:
        mov al,[cs:cur]
        mov ah,MAXDEP+1
        call grplen
        mov word [cs:cpb],4
        cmp ax,VCOLS/4
        jbe .x
        mov word [cs:cpb],2
.x:     ret

fillnames:
        push si
        push di
        xor si,si
.l:     mov bx,si
        call iptr
        mov al,[cs:bx]
        or al,al
        jz .n
        test al,80h
        jnz .n
        push ax
        mov dl,0FFh
        call seqname
        pop ax
        xor ah,ah
        shl ax,4
        add ax,NAMES
        mov di,ax
        mov bx,buf
        mov cx,16
.c:     mov al,[cs:bx]
        mov [cs:di],al
        inc bx
        inc di
        loop .c
.n:     inc si
        cmp si,MAXI
        jb .l
        pop di
        pop si
        ret

draw:   call cls
        call fillnames
        call autozoom
        call fixview
        call title
        call ruler
        call dolanes
        call drlanes
        call keys
        call fields
        ret

changed:
        call idle
        je .go
        mov byte [cs:stale],1
        mov byte [cs:pend],1
        mov word [cs:msgp],m_play
        ret
.go:    mov byte [cs:pend],0
        mov word [cs:msgp],0
        call save
        call render
        ret

apply:  call selok
        jz .none
        mov al,[cs:f_num]
        or al,al
        jnz .n1
        mov al,1
.n1:    cmp byte [cs:f_type],0
        je .seq
        cmp al,MAXG
        jbe .g1
        mov al,MAXG
.g1:
        cmp byte [cs:cur],0
        je .g2
        cmp al,[cs:cur]
        je .cyc
        push ax
        mov ah,[cs:cur]
        call contains
        pop ax
        jc .cyc
.g2:    or al,80h
        jmp short .ref
.seq:   cmp al,MAXS
        jbe .ref
        mov al,MAXS
.ref:   mov ah,0
        cmp [cs:bx],al
        je .r1
        mov [cs:bx],al
        mov ah,1
.r1:    mov dx,[cs:f_bar]
        or dx,dx
        jnz .b1
        inc dx
.b1:    cmp dx,MAXBAR
        jbe .b2
        mov dx,MAXBAR
.b2:    cmp [cs:bx+2],dx
        je .b3
        mov [cs:bx+2],dx
        mov ah,1
.b3:    mov dl,[cs:f_rep]
        or dl,dl
        jnz .p1
        inc dl
.p1:    cmp dl,99
        jbe .p2
        mov dl,99
.p2:    cmp [cs:bx+4],dl
        je .p3
        mov [cs:bx+4],dl
        mov ah,1
.p3:    or ah,ah
        jz .none
        call lenref
        test sp,sp
        ret
.cyc:   mov word [cs:msgp],m_cyc
.none:  cmp al,al
        ret

lenref: mov al,[cs:bx]
        test al,80h
        jnz .x
        xor ah,ah
        push bx
        mov bx,ax
        shl bx,1
        mov dx,ax
        call idle
        jne .y
        mov ax,dx
        call len1
.y:     pop bx
.x:     ret

k_add:  xor si,si
.f:     mov bx,si
        call iptr
        cmp byte [cs:bx],0
        je .free
        inc si
        cmp si,MAXI
        jb .f
        mov word [cs:msgp],m_full
        ret
.free:  mov di,bx
        call selok
        jz .def

        mov al,[cs:bx]
        mov [cs:di],al
        push di
        call blklen
        pop di
        add ax,[cs:bx+2]
        cmp ax,MAXBAR
        jbe .b
        mov ax,MAXBAR
.b:     mov [cs:di+2],ax
        jmp short .set
.def:
        mov cx,1
.s:     push cx
        push di
        mov al,cl
        mov dl,0FFh
        call seqname
        mov si,s_unused
        call cmpbuf
        pop di
        pop cx
        jne .sf
        inc cx
        cmp cx,MAXS
        jbe .s
        mov cx,1
.sf:    mov [cs:di],cl

        mov ax,di
        sub ax,items
        mov bl,6
        div bl
        xor ah,ah
        mov si,ax
        mov word [cs:di+2],1
.set:   mov al,[cs:cur]
        mov [cs:di+1],al
        mov byte [cs:di+4],1
        mov ax,si
        mov [cs:sel],al
        mov bx,di
        call lenref
        call changed
        ret

k_rem:  call selok
        jz .x
        push bx
        mov al,1
        call selmove
        pop bx
        mov al,[cs:sel]
        push ax
        mov byte [cs:bx],0
        pop ax
        call selok
        jnz .c
        mov al,-1
        call selmove
        call selok
        jnz .c
        mov byte [cs:sel],0FFh
.c:     call changed
.x:     ret

k_open: call selok
        jz .x
        mov al,[cs:bx]
        test al,80h
        jnz .g
        mov word [cs:msgp],m_grp
        ret
.g:     mov cl,[cs:nstk]
        cmp cl,MAXDEP
        jb .ok
        mov word [cs:msgp],m_deep
        ret
.ok:    xor ch,ch
        mov si,cx
        mov dl,[cs:cur]
        mov [cs:stk+si],dl
        inc byte [cs:nstk]
        and al,7Fh
        mov [cs:cur],al
        mov word [cs:view],1
        mov byte [cs:fidx],0
        call selfirst
.x:     ret

k_back: cmp byte [cs:nstk],0
        je .x
        dec byte [cs:nstk]
        mov al,[cs:cur]
        or al,80h
        mov dl,al
        xor bx,bx
        mov bl,[cs:nstk]
        mov al,[cs:stk+bx]
        mov [cs:cur],al
        mov word [cs:view],1
        mov byte [cs:fidx],0

        mov byte [cs:sel],0FFh
        xor si,si
.f:     mov bx,si
        call iptr
        cmp [cs:bx],dl
        jne .n
        mov al,[cs:bx+1]
        cmp al,[cs:cur]
        jne .n
        mov ax,si
        mov [cs:sel],al
        jmp short .x
.n:     inc si
        cmp si,MAXI
        jb .f
        call selfirst
.x:     ret

song_page:
        push bp
        mov bp,sp
        push si
        push di
        mov al,[0x8C8C]
        cmp al,T_SEQ
        jne .ps
        cmp byte [cs:prevseq],0
        jne .ps1
.ps:    mov [cs:prevseq],al
.ps1:   mov byte [cs:active],1
        mov byte [cs:cur],0
        mov byte [cs:nstk],0
        mov word [cs:view],1
        mov byte [cs:fidx],0
        mov word [cs:msgp],0
        call cls
        mov ax,0x0300
        call gxy
        mov si,m_mkr
        call pcs
        cmp byte [cs:pend],0
        jne .nold
        call load
.nold:  call idle
        jne .noren
        cmp byte [cs:pend],0
        je .ren0
        mov byte [cs:pend],0
        call save
.ren0:
        call render
        jmp short .sel
.noren: mov byte [cs:stale],1
        mov word [cs:msgp],m_play
.sel:   call selfirst
.redraw:
        call draw
.k:     cmp byte [cs:recrej],0
        je .k00
        mov byte [cs:recrej],0
        mov word [cs:msgp],m_rec
        jmp .redraw
.k00:   cmp byte [cs:pend],0
        je .k0
        call idle
        jne .k0
        call changed
        jmp .redraw
.k0:    mov byte [cs:inkey],1
        push byte 0x24
        OS 0xB060,0x035D
        add sp,2
        mov byte [cs:inkey],0
        mov dl,[0x7D79]
        mov [cs:fidx],dl
        or ax,ax
        jnz .key

        mov word [cs:msgp],0
        call apply
        jz .redraw
        call changed
        jmp .redraw
.key:   cmp ax,0x4D
        jne .key1
        cmp byte [0xA7AE],0
        jne .key1
        mov dl,[0xA7AF]
        test dl,0x1E
        jz .kp
        OS 0xE704,0x0007
        mov word [cs:msgp],m_rec
        jmp .redraw
.kp:    test dl,0x01
        jnz .k
.key1:  cmp ax,0x47
        je .k
        cmp ax,0x50
        jne .key2
        call nowview
        jmp .redraw
.key2:  cmp ax,0x6D
        je .k
        cmp ax,0x51
        jb .kk
        cmp ax,0x5A
        jbe .k
        cmp ax,0x76
        je .k
        cmp ax,0x77
        je .k
.kk:
        mov word [cs:msgp],0
        cmp ax,0x21
        jne .k1
        mov al,1
        call selmove
        mov byte [cs:fidx],0
        jmp .redraw
.k1:    cmp ax,0x5E
        jne .k2
        mov al,-1
        call selmove
        mov byte [cs:fidx],0
        jmp .redraw
.k2:    cmp ax,0x78
        jne .k3
        call k_add
        jmp .redraw
.k3:    cmp ax,0x79
        jne .k4
        call k_rem
        jmp .redraw
.k4:    cmp ax,0x7A
        jne .k5
        call k_open
        jmp .redraw
.k5:    cmp ax,0x75
        jne .exit
        call k_back
        jmp .redraw
.exit:
        push ax
        call idle
        jne .e1
        mov al,[cs:prevseq]
        cmp al,[0x8C8C]
        je .e1
        call selseq
.e1:    pop ax
        mov byte [cs:active],0
        pop di
        pop si
        mov sp,bp
        pop bp
        retf
