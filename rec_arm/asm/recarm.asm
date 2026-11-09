[map symbols recarm_ns18.map]

        bits 16
        cpu 186
        org 0x2990

LVSEG   equ 0x6FF8
DSEG    equ 0x8010

LV_STATE equ 0x00
LV_PAD   equ 0x02
LV_FVAL  equ 0x03
LV_FLAGS equ 0x04
LV_ERR   equ 0x06
LV_T0    equ 0x08
LV_T1    equ 0x10
LV_SAVE  equ 0x18
LV_TICK  equ 0x20
LV_WST   equ 0x22
LV_LPOS  equ 0x24
LV_LTICK equ 0x26
LV_PASS  equ 0x28
LV_N     equ 0x2A
LV_SA    equ 0x2E
LV_S9    equ 0x30
LV_SCAN  equ 0x32
LV_PIDX  equ 0x34
LV_PTICK equ 0x36
LV_OLDS  equ 0x38
LV_F2    equ 0x39
LV_PKT   equ 0x3A
LV_NCNT  equ LV_SCAN

F2_NOTE  equ 0x01
F2_CANC  equ 0x02
F2_HOLD  equ 0x04
F2_GEO   equ 0x08
LIVE_ON  equ 0x8634

LV_HOLDAT equ LV_PIDX

LV_D     equ LV_PTICK
LV_PLO   equ LV_WST
LV_PHI   equ 0x05
LV_F3    equ 0x3F
F3_CNT   equ 0x01
F3_ERAS  equ 0x02
F3_SEEN  equ 0x04
F3_FOUND equ 0x08
F3_POUT  equ 0x10
F3_PREQ  equ 0x20
F3_BUSY  equ F3_CNT|F3_POUT|F3_PREQ
F3_DROP  equ 0x40

TBSEG    equ 0x6FD4
TB_NEWB  equ 0x140
TB_NEWT  equ 0x142
WARM     equ 100
LATE     equ 8

ST_OFF   equ 0
ST_OPEN  equ 1
ST_WAIT  equ 2
ST_REC   equ 3
ST_BUSY  equ 6

F_VRES   equ 0x01
F_SCAN   equ 0x02
F_DIRTY  equ 0x04
F_TAKEOK equ 0x08
F_LATCH  equ 0x10
F_SAVED  equ 0x20
F_MUTED  equ 0x40
F_INMAIN equ 0x80

E_NOPAD  equ 1
E_NOMEM  equ 2
E_DIGIT  equ 3
E_NOSLOT equ 4
E_LOOP   equ 5
E_LONG   equ 6
E_MISS   equ 7

%macro FCALL 2
        call %1:%2
%endmacro
%include "ud_common.inc"

%macro LVES 0
        call lves
%endmacro

v_engine:   jmp near engine
v_fieldreg: jmp near h_field_reg
v_field:    jmp near h_field
v_mexit:    jmp near h_main_exit
v_mloop:    jmp near h_main_loop
v_valloc:   jmp near h_valloc
v_release:  jmp near h_release
v_es:       jmp near stub
v_inloop:   jmp near h_inloop
v_erase:    jmp near erase_hook
v_wbatch:   jmp near wbatch
v_tune:     jmp near tune_play
v_help:     jmp near h_help
v_rec:      jmp near h_rec
v_extra:    jmp near h_extra
v_ns295:    jmp near h_ns295
v_fhelp:    jmp near h_fhelp
version:    db 'RNK-RECARM-NS30',0
stub:       retf

h_field_reg:
        cmp byte [LIVE_ON],0
        jne .on
        FCALL 0xC303,0x0FD2
        retf
.on:    pusha
        push es
        call lves_ax
        cld
        cmp byte [es:LV_STATE],ST_OFF
        jne .k
        test byte [es:LV_F3],F3_BUSY
        jnz .k
        cmp byte [es:LV_FLAGS],F_TAKEOK|F_INMAIN
        je .k0
        mov bl,[es:LV_PAD]
        xor di,di
        xor ax,ax
        mov cx,0x20
        rep stosw
        and bl,0x3F
        mov [es:LV_PAD],bl
        jmp short .k
.k0:    and byte [es:LV_FLAGS],F_TAKEOK
.k:     mov byte [es:LV_FVAL],0
        call build_texts
        mov ax,0x0300
        call gotoxy
        mov si,txt_trk
        call print_cs
        mov ax,0x0315
        call gotoxy
        push byte 7
        push cs
        push word opt_tab
        push es
        push byte LV_FVAL
        push cs
        push word txt_lbl
        FCALL 0xB354,0x01C6
        LVES
        add sp,14
        mov ax,0x0324
        call gotoxy
        mov si,txt_eq
        call print_cs
        and byte [es:LV_FLAGS],~F_DIRTY & 0xFF
        or byte [es:LV_FLAGS],F_INMAIN
        pop es
        popa
        FCALL 0xC303,0x0FD2
        retf

h_field:
        mov al,[0x7D79]
        cbw
        mov di,ax
        cmp al,0x13
        je .our
        jmp 0xC303:0x02E7
.our:   pusha
        push es
        call lves_ax
        cld
        call field_change
        pop es
        popa
        jmp 0xC303:0x091B

h_main_loop:
        pusha
        push es
        call U_FLUSH
        call lves_ax
        cld
        call ns_poll
        call async_draw
        pop es
        popa
        mov al,[0x9208]
        cbw
        cmp ax,[bp-4]
        retf

h_inloop:
        push bp
        mov bp,sp
        push word [bp+6]
        FCALL 0xDE5C,0x000E
        add sp,2
        push ax
        pusha
        push es
        call lves_ax
        cld
        test byte [es:LV_FLAGS],F_INMAIN
        jz .x
        call ns_poll
        call async_draw
.x:     call diag_poll
        pop es
        popa
        pop ax
        pop bp
        retf

h_main_exit:
        mov ax,si
        pop di
        pop si
        leave
        pusha
        push es
        mov ax,UDSEG
        mov es,ax
        mov byte [es:D_DSHOW],0
        call lves_ax
        cld
        mov byte [es:LV_ERR],0
        call ns_cancel
        call pass_end_now
        call U_FLUSH
        and byte [es:LV_FLAGS],F_VRES
        pop es
        popa
        retf

h_valloc:
        mov bx,[bp-2]
        push ds
        push ax
        mov ax,LVSEG
        mov ds,ax
        test byte [LV_FLAGS],F_VRES
        pop ax
        pop ds
        jz .ok
        cmp bl,0
        je .skip
        cmp bl,3
        je .skip
        cmp bl,0x10
        je .skip
        cmp bl,0x1F
        je .skip
.ok:    add bx,0x20
        retf
.skip:  shl bx,1
        mov si,bx
        mov word [bp+si-0x48],0
        add sp,4
        jmp 0xCF37:0x016E

h_release:
        push bp
        mov bp,sp
        push ds
        push ax
        mov ax,LVSEG
        mov ds,ax
        test byte [LV_FLAGS],F_VRES
        jz .go
        mov ax,[bp+6]
        cmp ax,0
        je .no
        cmp ax,3
        je .no
        cmp ax,0x10
        je .no
        cmp ax,0x1F
        je .no
.go:    pop ax
        pop ds
        mov dx,1
        jmp 0xD21F:0x000E
.no:    pop ax
        pop ds
        pop bp
        retf

engine:
        mov al,[bp+6]
        mov [0xA7AE],al
        pusha
        push es
        push ds
        mov ax,DSEG
        mov ds,ax
        call U_TICK
        call lves_ax
        test byte [es:LV_F3],F3_CNT
        jz .nn
        test byte [es:LV_F3],F3_SEEN
        jnz .sn
        call note_seen
.sn:    inc word [es:LV_NCNT]
        mov ax,[es:LV_NCNT]
        test byte [es:LV_F2],F2_HOLD
        jnz .nh
        cmp byte [es:LV_STATE],ST_REC
        jne .nh
        cmp ax,[es:LV_HOLDAT]
        jb .nh
        inc byte [0x9757]
        mov byte [0xD0AC],1
        or byte [es:LV_F2],F2_HOLD
        jmp .nn
.nh:    cmp ax,[es:LV_PASS]
        jb .nn
        call note_release
        call win_end
        cmp [es:LV_NCNT],ax
        jbe .nn
        call tbl_commit
        and byte [es:LV_F3],~(F3_CNT|F3_ERAS) & 0xFF
        test byte [es:LV_F3],F3_POUT
        jz .nn
        or byte [es:LV_F3],F3_PREQ
        mov byte [0xD6AB],0x50
.nn:    mov al,[es:LV_STATE]
        cmp al,ST_WAIT
        je .wait
        cmp al,ST_OPEN
        je .open
        cmp al,ST_REC
        jne .r

        cmp byte [0x5640],3
        je .post
        cmp byte [0x5640],2
        jne .r
        mov ax,[0x85AA]
        mov dx,10
        imul dx
        cmp ax,[0xD69F]
        ja .r
        jmp .post
.open:  mov ax,[0xD69F]
        sub ax,[es:LV_WST]
        cmp ax,WARM
        jb .r
        jmp .post
.wait:  test byte [es:LV_FLAGS],F_LATCH
        jnz .post
        test byte [es:LV_F3],F3_CNT
        jnz .r
        test byte [es:LV_F2],F2_CANC
        jnz .post

        call rec_mode
        jnz .stop
        call loop_ok
        jnz .stop
        cmp byte [0xA75D],0
        jne .stop
        cmp byte [0x9208],0
        jne .stop
        cmp word [0x98E5],0
        jne .mem
        cmp word [0x98E3],0x20
        jb .stop
.mem:   call pass_ticks
        jcxz .stop
        call dma_pos
        mov di,ax
        mov dx,[0xD69F]
        test byte [es:LV_FLAGS],F_SCAN
        jz .init
        mov ax,dx
        sub ax,[es:LV_PTICK]
        cmp ax,5
        ja .init
        call thr_scan
        jz .trig
.init:  or byte [es:LV_FLAGS],F_SCAN
        mov [es:LV_SCAN],di
        mov [es:LV_PIDX],di
        mov [es:LV_PTICK],dx
        jmp .r
.stop:  and byte [es:LV_FLAGS],~F_SCAN & 0xFF
        jmp .r
.trig:  push cx
        call calc_take
        pop cx
        jnc .tok
        mov byte [es:LV_ERR],E_LONG
        and byte [es:LV_FLAGS],~F_SCAN & 0xFF
        or byte [es:LV_F2],F2_CANC
        jmp .post
.tok:

        mov [es:LV_PASS],cx
        mov word [es:LV_NCNT],0
        call calc_d
        push ax
        mov al,0x90
        call send_note
        or byte [es:LV_F2],F2_NOTE
        mov ax,[es:LV_PIDX]
        mov [es:LV_LPOS],ax
        mov ax,[es:LV_PTICK]
        mov [es:LV_LTICK],ax
        pop ax
        mov [es:LV_D],ax

        mov bl,F3_CNT
        mov dx,ax
        test dx,dx
        jns .dp
        neg dx
.dp:    mov ax,cx
        shr ax,2
        cmp dx,ax
        jae .de
        or bl,F3_ERAS
        test byte [es:LV_D+1],0x80
        jz .de
        sub cx,dx
.de:    mov [es:LV_F3],bl
        push ds
        mov ax,TBSEG
        mov ds,ax
        mov word [TB_NEWB],0
        pop ds
        push cx
        call get_tenths
        LVES
        pop cx
        xor dx,dx
        mov bx,125
        div bx
        add ax,2
        mov bx,cx
        shr bx,1
        cmp ax,bx
        jb .hm
        mov ax,0xFFFF
        jmp short .hs
.hm:    mov bx,cx
        sub bx,ax
        mov ax,bx
.hs:    mov [es:LV_HOLDAT],ax
        and byte [es:LV_FLAGS],~F_SCAN & 0xFF
        or byte [es:LV_FLAGS],F_LATCH
.post:  mov byte [0xD6AB],0x50
.r:     pop ds
        pop es
        popa
        retf

thr_scan:
        push bx
        push cx
        push dx
        push si
        mov al,[0x85A8]
        cbw
        mov dx,0x147
        imul dx
        mov cx,ax
        mov si,[es:LV_SCAN]
        push es
        mov ax,0xA2AE
        mov es,ax
.l:     cmp si,di
        je .no
        cmp si,0x2400
        jb .rd
        xor si,si
        cmp si,di
        je .no
.rd:    mov bx,si
        shl bx,1
        mov ax,[es:bx]
        cwd
        xor ax,dx
        sub ax,dx
        cmp cx,ax
        jle .yes
        inc si
        jmp short .l
.yes:   pop es
        xor ax,ax
        jmp short .r
.no:    pop es
        or al,1
.r:     pop si
        pop dx
        pop cx
        pop bx
        ret

send_note:
        pusha
        mov [es:LV_PKT],al
        mov al,[0x8C88]
        mov [es:LV_PKT+1],al
        push es
        mov al,[es:LV_PAD]
        xor ah,ah
        push ax
        FCALL 0xD9F2,0x000C
        add sp,2
        pop es
        mov [es:LV_PKT+2],al
        mov word [es:LV_PKT+3],0x407F
        cmp byte [es:LV_PKT],0x90
        je .s
        mov word [es:LV_PKT+3],0x0040
.s:     push byte 0
        push es
        push word LV_PKT
        FCALL 0xDD46,0x000B
        add sp,6
        LVES
        popa
        ret

calc_d:
        push bx
        push cx
        xor ax,ax
        mov bx,[0x89FD]
        test bx,bx
        jz .r
        mov cx,[0x89F9]
        cmp bx,cx
        je .r
        cmp byte [0x89F7],1
        je .bk
        cmp byte [0x89F7],0
        jne .r
        cmp bx,cx
        jb .f1
        mov al,[0x89F5]
        sub ax,bx
        jmp short .r
.f1:    mov ax,cx
        sub ax,bx
        jmp short .r
.bk:    cmp bx,cx
        jb .b1
        mov ax,cx
        sub ax,bx
        jmp short .r
.b1:    sub ax,bx
.r:     pop cx
        pop bx
        ret

note_seen:
        push ax
        push bx
        push dx
        mov bl,[es:LV_PKT+2]
        xor bh,bh
        cmp byte [0xA6D4+bx],0xFE
        jne .r
        shl bx,2
        mov ax,[0xA256+bx]
        mov dx,ax
        shl ax,4
        shr dx,12
        add ax,[0xA254+bx]
        adc dx,0
        mov [es:LV_PLO],ax
        mov [es:LV_PHI],dl
        or byte [es:LV_F3],F3_SEEN
.r:     pop dx
        pop bx
        pop ax
        ret

erase_hook:
        push ax
        push es
        call lves_ax
        cmp di,0x9208
        jne .os
        test byte [es:LV_F3],F3_ERAS
        jz .ud
        mov al,[0xE760]
        cmp al,[es:LV_PKT+2]
        jne .ud
        mov al,[0xE75F]
        cmp al,[es:LV_PKT+1]
        jne .ud
        call erase_decide
        jc .del
.ud:    call u_drop
        jc .del
.os:    pop es
        pop ax
        cmp byte [0xA7B4],0
        je .n
        jmp 0xDCF0:0x03A3
.n:     jmp 0xDCF0:0x03CF
.del:   pop es
        pop ax
        jmp 0xDCF0:0x000C

erase_decide:
        push bx
        push dx
        push si
        test byte [es:LV_F3],F3_SEEN
        jz .t
        mov ax,[0x76FA]
        mov dx,ax
        shl ax,4
        shr dx,12
        add ax,[0x76F8]
        adc dx,0
        add ax,4
        adc dx,0
        cmp ax,[es:LV_PLO]
        jne .t
        cmp dl,[es:LV_PHI]
        je .new
.t:     test byte [es:LV_F3],F3_FOUND
        jnz .old
        mov bx,[es:LV_PASS]
        add bx,[es:LV_D]
        cmp bx,[es:LV_NCNT]
        jne .old
.new:   or byte [es:LV_F3],F3_FOUND
        mov bx,[0x9240]
        mov dx,[0x923C]
        inc bx
        push ds
        mov ax,TBSEG
        mov ds,ax
        mov [TB_NEWB],bx
        mov [TB_NEWT],dx
        pop ds
        jmp short .keep
.old:   test byte [es:LV_F3],F3_DROP
        jnz .keep
        cmp byte [es:LV_PAD],64
        jae .keep
        cmp byte [0xE761],0x7F
        jne .keep
        cmp byte [0xE762],0x40
        jne .keep
        mov bx,[0x9240]
        inc bx
        mov dx,[0x923C]
        mov al,5
        mul byte [es:LV_PAD]
        mov si,ax
        mov ah,[0xE75F]
        push ds
        push ax
        mov ax,TBSEG
        mov ds,ax
        pop ax
        cmp [si],bx
        jne .no
        cmp [si+2],dx
        jne .no
        cmp [si+4],ah
        jne .no
        pop ds
        or byte [es:LV_F3],F3_DROP
        stc
        jmp short .x
.no:    pop ds
.keep:  clc
.x:     pop si
        pop dx
        pop bx
        ret

win_end:
        mov ax,[es:LV_PASS]
        test byte [es:LV_F3],F3_ERAS
        jz .m
        add ax,[es:LV_D]
        mov dx,[es:LV_PASS]
        dec dx
        cmp ax,dx
        jge .r
.m:     mov ax,[es:LV_PASS]
        dec ax
.r:     ret

tbl_commit:
        push ax
        push bx
        push cx
        push dx
        push ds
        cmp byte [es:LV_PAD],64
        jae .x
        mov al,5
        mul byte [es:LV_PAD]
        mov bx,ax
        mov cl,[es:LV_PKT+1]
        mov ax,TBSEG
        mov ds,ax
        xor ax,ax
        xor dx,dx
        test byte [es:LV_F3],F3_FOUND
        jz .w
        mov ax,[TB_NEWB]
        mov dx,[TB_NEWT]
.w:     mov [bx],ax
        mov [bx+2],dx
        mov [bx+4],cl
.x:     pop ds
        pop dx
        pop cx
        pop bx
        pop ax
        ret

pass_end_now:
        pushf
        cli
        test byte [es:LV_F3],F3_BUSY
        jz .no
        test byte [es:LV_F3],F3_CNT
        jz .c
        call tbl_commit
.c:     and byte [es:LV_F3],~(F3_BUSY|F3_ERAS) & 0xFF
        popf
        call note_release
        jmp punch_out
.no:    popf
        ret

note_release:
        pushf
        cli
        test byte [es:LV_F2],F2_NOTE
        jz .no
        and byte [es:LV_F2],~F2_NOTE & 0xFF
        popf
        mov al,0x80
        jmp send_note
.no:    popf
        ret

rec_mode:
        mov al,[0xA7AE]
        cmp al,8
        je .r
        cmp al,0x0A
.r:     ret

loop_ok:
        test byte [0x9209],1
        jz .no
        cmp byte [0x923A],1
        jne .no
        mov ax,[0x9226]
        or ax,[0x9228]
        ret
.no:    mov al,1
        or al,al
        ret

pass_ticks:
        mov ax,[0x922A]
        mov dx,[0x922C]
        sub ax,[0x9226]
        sbb dx,[0x9228]
        jnz .z
        mov cx,ax
        ret
.z:     xor cx,cx
        ret

dma_pos:
        push dx
        pushf
        cli
        mov dx,0xC001
        mov al,2
        out dx,al
        mov dx,0xC002
        in ax,dx
        popf
        and ax,0xFFFE
        mov dx,0x2400
        sub dx,ax
        mov ax,dx
        cmp ax,0x2400
        jb .r
        xor ax,ax
.r:     pop dx
        ret

get_tenths:
        push word [0xD7FD]
        FCALL 0xDC08,0x000E
        add sp,2
        ret

ticks2frames:
        push si
        push di
        mov ax,cx
        mov si,0x34A9
        mul si
        mov di,ax
        mov si,dx
        mov ax,cx
        xor dx,dx
        shl ax,1
        rcl dx,1
        shl ax,1
        rcl dx,1
        add si,ax
        adc dx,0
        mov ax,dx
        xor dx,dx
        div bx
        mov ax,si
        div bx
        mov si,ax
        mov ax,di
        div bx
        mov dx,si
        pop di
        pop si
        ret

field_change:
        cmp byte [es:LV_STATE],ST_BUSY
        je .draw
        mov al,[es:LV_FVAL]
        cmp byte [es:LV_STATE],ST_OFF
        jne .armed
        test al,al
        jnz .on
        mov byte [es:LV_ERR],0
        and byte [es:LV_FLAGS],~F_TAKEOK & 0xFF
        jmp .draw
.on:    test byte [es:LV_F3],F3_BUSY
        jz .on2
        mov byte [es:LV_FVAL],0
        jmp .draw
.on2:   test byte [es:LV_FLAGS],F_TAKEOK
        jz .arm
        cmp byte [es:LV_PAD],0x3F
        jae .arm
        inc byte [es:LV_PAD]
.arm:   and byte [es:LV_FLAGS],~F_TAKEOK & 0xFF
        call ns_arm
        jnc .draw
        mov byte [es:LV_FVAL],0
        jmp short .draw
.armed: mov byte [es:LV_FVAL],1
        cmp byte [es:LV_STATE],ST_REC
        je .inrec
        test byte [es:LV_FLAGS],F_LATCH
        jnz .inrec
        test al,al
        jz .down
        cmp al,2
        jne .draw
        cmp byte [es:LV_PAD],0x3F
        jae .draw
        inc byte [es:LV_PAD]
        jmp short .draw
.down:  cmp byte [es:LV_PAD],0
        je .off
        dec byte [es:LV_PAD]
        jmp short .draw
.inrec: test al,al
        jnz .draw
.off:   mov byte [es:LV_ERR],0
        call ns_cancel
.draw:  call build_texts
        and byte [es:LV_FLAGS],~F_DIRTY & 0xFF
        push byte 0x13
        FCALL 0xB060,0x0AD9
        LVES
        add sp,2
        ret

ns_arm:
        mov byte [es:LV_ERR],0
        cmp byte [0x85A5],0
        je .an
        mov al,E_DIGIT
        jmp .err0
.an:    and byte [es:LV_PAD],0x3F
        call loop_ok
        jz .lp
        mov al,E_LOOP
        jmp .err0
.lp:    and byte [es:LV_FLAGS],~(F_SCAN|F_LATCH|F_MUTED) & 0xFF
        mov byte [es:LV_F2],0
        mov byte [es:LV_F3],0
        mov byte [es:LV_STATE],ST_BUSY
        call build_texts
        push byte 0x13
        FCALL 0xB060,0x0AD9
        LVES
        add sp,2

        push bp
        mov bp,sp
        sub sp,0x10
        push si
        push di
        mov byte [0x85A7],1
        mov al,[0x85A5]
        mov [0x563E],al
        inc byte [0x9757]
        call dsp_quiet
        FCALL 0xCFC6,0x0D93
        mov ax,0x0700
        call gotoxy
        push ds
        push word 0x567E
        FCALL 0xB1B1,0x005B
        add sp,4
        push byte -1
        push byte -1
        push byte 0
        FCALL 0xD0C0,0x03A3
        add sp,6
        call restore_keys
        FCALL 0xD0C0,0x0236
        mov [bp-2],dx
        mov [bp-4],ax
        cmp word [bp-2],0
        jg .mem
        jl .nomem
        cmp word [bp-4],0x4020
        jae .mem
.nomem: mov al,E_NOMEM
        jmp .err1
.mem:   mov si,1
.name:  mov cx,si
        call build_name
        push byte 0
        push word [bp-2]
        push word [bp-4]
        push ds
        push word 0xF847
        FCALL 0xD0C0,0x0611
        add sp,10
        cmp ax,-1
        jne .slot
        inc si
        cmp si,100
        jb .name
        mov al,E_NOSLOT
        jmp .err1
.slot:  mov [0x563D],al
        cmp byte [0x563D],0
        jge .geo
        cmp al,0xFD
        mov al,E_NOSLOT
        je .err1
        mov al,E_NOMEM
        jmp .err1
.geo:   push es
        call lves
        or byte [es:LV_F2],F2_GEO
        pop es
        jmp 0xC6C2:0x00BF
..@geo_back:
        call lves_ax
        and byte [es:LV_F2],~F2_GEO & 0xFF
        mov ax,[bp-6]
        mov [es:LV_SAVE+0],ax
        mov ax,[bp-8]
        mov [es:LV_SAVE+2],ax
        mov ax,[bp-0x0A]
        mov [es:LV_SAVE+4],ax
        mov ax,[bp-0x0C]
        mov [es:LV_SAVE+6],ax
        incbin "ns_clamp.bin"
        mov byte [0xF844],0xFF
        mov al,[0x85A7]
        cbw
        push ax
        mov al,[0x85A6]
        cbw
        push ax
        mov al,[0x85A5]
        cbw
        push ax
        FCALL 0xC6C2,0x182D
        add sp,6
        call seq_resume
        mov byte [0x5640],0

        call lves_ax
        or byte [es:LV_FLAGS],F_VRES
        mov ax,[0xD69F]
        mov [es:LV_TICK],ax
        mov [es:LV_WST],ax
        mov byte [es:LV_STATE],ST_OPEN
        pop di
        pop si
        leave
        call pass_ticks
        jcxz .lok
        call calc_take
        jnc .lok
        mov byte [es:LV_ERR],E_LONG
        call ns_cancel
        stc
        ret
.lok:   call post_dirty
        clc
        ret
.err1:  call seq_resume
        pop di
        pop si
        leave
        call lves
        mov byte [es:LV_STATE],ST_OFF
.err0:  mov [es:LV_ERR],al
        stc
        ret

build_name:
        push es
        push di
        push cx
        push ds
        pop es
        mov di,0xF847
        mov ax,'LI'
        stosw
        mov ax,'VE'
        stosw
        mov ax,cx
        aam
        add ax,0x3030
        xchg al,ah
        stosw
        xor ax,ax
        mov cx,5
        rep stosw
        pop cx
        pop di
        pop es
        ret

ns_poll:
        test byte [es:LV_F3],F3_PREQ
        jz .np
        pushf
        cli
        and byte [es:LV_F3],~(F3_PREQ|F3_POUT) & 0xFF
        popf
        call punch_out
.np:    test byte [es:LV_F2],F2_CANC
        jz .nc
        and byte [es:LV_F2],~F2_CANC & 0xFF
        jmp ns_cancel
.nc:    mov al,[es:LV_STATE]
        cmp al,ST_OPEN
        je .go
        cmp al,ST_WAIT
        je .go
        cmp al,ST_REC
        je .go
        ret
.go:    mov ax,[0xD69F]
        cmp ax,[es:LV_TICK]
        je .r
        mov [es:LV_TICK],ax

        cmp byte [es:LV_STATE],ST_REC
        jne .nocall
        cmp byte [0x5640],2
        jne .nocall
        mov ax,[0x85AA]
        mov dx,10
        imul dx
        cmp ax,[0xD69F]
        ja .nocall
        mov al,[0xD6A8]
        push ax
        mov byte [0xD6A8],1
        FCALL 0xC6C2,0x1362
        pop ax
        mov [0xD6A8],al
.nocall:
        LVES
        cmp byte [es:LV_STATE],ST_OPEN
        jne .rr

        mov ax,[0xD69F]
        sub ax,[es:LV_WST]
        cmp ax,WARM
        jb .r

        push es
        push ds
        pop es
        xor ax,ax
        mov di,0xFA5B
        stosw
        stosw
        stosb
        mov di,0xFA56
        stosw
        stosw
        stosb
        pop es
        mov byte [es:LV_STATE],ST_WAIT
        jmp post_dirty
.rr:    cmp byte [es:LV_STATE],ST_WAIT
        jne .rec
        test byte [es:LV_FLAGS],F_LATCH
        jz .r
        jmp ns_take
.rec:   cmp byte [0x5640],3
        je ns_finish
        cmp byte [0x5640],2
        jne .r
        cmp byte [es:LV_STATE],ST_REC
        je .r
        mov byte [es:LV_STATE],ST_REC
        call restore_keys
        call post_dirty
.r:     ret

calc_take:
        jcxz .bad
        push cx
        call get_tenths
        LVES
        pop cx
        test ax,ax
        jz .bad
        mov bx,ax
        call ticks2frames
        mov [es:LV_N],ax
        mov [es:LV_N+2],dx
        cmp dx,4410
        jae .bad
        mov bx,4410
        div bx
        test dx,dx
        jz .q
        inc ax
.q:     mov cx,ax
        push cx
        push byte 0
        push word 0x113A
        push word [0xF82E]
        push word [0xF82C]
        FCALL 0xF800,0x20FA
        LVES
        pop cx
        cmp byte [0x563F],0
        jne .st
        shl ax,1
.st:    cmp cx,ax
        ja .bad
        clc
        ret
.bad:   stc
        ret

ns_take:
        and byte [es:LV_FLAGS],~F_LATCH & 0xFF
        mov ax,[0xD69F]
        sub ax,[es:LV_LTICK]
        cmp ax,LATE
        ja .skip
        mov cx,[es:LV_PASS]
        call calc_take
        jc .long
        inc byte [0x9757]
        push cx
        mov cl,3
        call dsp_quiet_n
        pop cx
        mov ax,[0xD69F]
        sub ax,[es:LV_LTICK]
        cmp ax,LATE
        ja .busy
        mov al,[0x85A9]
        mov [es:LV_S9],al
        mov ax,[0x85AA]
        mov [es:LV_SA],ax
        or byte [es:LV_FLAGS],F_SAVED
        mov byte [0x85A9],0
        mov [0x85AA],cx

        pushf
        cli
        call dma_pos
        mov [0x5641],ax
        push ax
        FCALL 0xD90C,0x01AD
        pop cx
        popf
        push dx
        push ax
        push cx
        push word [es:LV_LPOS]
        FCALL 0xC6C2,0x0D24
        add sp,8
        dec byte [0x9757]
        LVES

        mov al,[es:LV_PAD]
        call pad_info
        push es
        mov es,dx
        mov al,[es:bx]
        mov byte [es:bx],0xFF
        pop es
        mov [es:LV_OLDS],al
        or byte [es:LV_FLAGS],F_MUTED
        mov byte [es:LV_STATE],ST_REC
        call restore_keys
        jmp post_dirty
.skip:  mov byte [es:LV_ERR],E_MISS
        jmp ns_cancel
.busy:  dec byte [0x9757]
        jmp short .skip
.long:  mov byte [es:LV_ERR],E_LONG
        jmp ns_cancel

restore_user:
        test byte [es:LV_FLAGS],F_SAVED
        jz .r
        mov al,[es:LV_S9]
        mov [0x85A9],al
        mov ax,[es:LV_SA]
        mov [0x85AA],ax
        and byte [es:LV_FLAGS],~F_SAVED & 0xFF
.r:     ret

punch_out:
        pushf
        cli
        mov al,[0xA7AF]
        and al,0x3F
        cmp al,0x10
        je .p
        cmp al,0x04
        jne .n
.p:     mov byte [0xA7AF],1
        mov byte [0xA7B0],6
        popf
        FCALL 0xDCA2,0x0371
        LVES
        ret
.n:     popf
        ret

ns_finish:
        mov byte [es:LV_STATE],ST_BUSY
        call build_texts
        push byte 0x13
        FCALL 0xB060,0x0AD9
        add sp,2
        inc byte [0x9757]
        call dsp_quiet
        mov byte [0xD0AC],0
        FCALL 0xD90C,0x016C
        mov byte [0xF844],0xFF
        FCALL 0xC6C2,0x0BC5
        FCALL 0xD20A,0x0008
        LVES
        mov ax,[es:LV_N]
        mov dx,[es:LV_N+2]
        sub ax,1
        sbb dx,0
        les bx,[0xF83C]
        mov [es:bx+0x18],ax
        mov [es:bx+0x1A],dx
        FCALL 0xD0C0,0x086F
        mov byte [0x5640],4
        LVES
        call ns_exit
        call seq_resume
        mov al,[es:LV_PAD]
        call pad_info
        mov cl,[0x563D]
        push es
        mov es,dx
        mov [es:bx],cl
        mov byte [es:bx+6],0
        pop es
        and byte [es:LV_FLAGS],~F_MUTED & 0xFF
        or byte [es:LV_FLAGS],F_TAKEOK
        mov byte [es:LV_FVAL],0
        mov byte [es:LV_STATE],ST_OFF
        call restore_user
        pushf
        cli
        test byte [es:LV_F3],F3_CNT
        jz .now
        or byte [es:LV_F3],F3_POUT
        popf
        jmp short .go
.now:   popf
        call note_release
        call punch_out
.go:    call hold_release
        jmp post_dirty

ns_cancel:
        mov al,[es:LV_STATE]
        cmp al,ST_OPEN
        je .c
        cmp al,ST_WAIT
        je .c
        cmp al,ST_REC
        je .c
        ret
.c:     mov byte [es:LV_STATE],ST_BUSY
        and byte [es:LV_FLAGS],~F_LATCH & 0xFF
        mov byte [0x5640],0
        and byte [es:LV_F3],0
        inc byte [0x9757]
        call dsp_quiet
        call note_release
        call ns_exit
        call seq_resume
        call hold_release
        call unmute_pad
        mov byte [es:LV_STATE],ST_OFF
        mov byte [es:LV_FVAL],0
        call restore_user
        jmp post_dirty

unmute_pad:
        test byte [es:LV_FLAGS],F_MUTED
        jz .r
        and byte [es:LV_FLAGS],~F_MUTED & 0xFF
        mov al,[es:LV_PAD]
        call pad_info
        mov cl,[es:LV_OLDS]
        push es
        mov es,dx
        cmp byte [es:bx],0xFF
        jne .p
        mov [es:bx],cl
.p:     pop es
.r:     ret

ns_exit:
        mov byte [0xD0AC],0
        mov al,[0x85A7]
        cbw
        push ax
        mov al,[0x85A6]
        cbw
        push ax
        push byte 0
        FCALL 0xC6C2,0x182D
        add sp,6
        FCALL 0xD90C,0x016C
        cmp byte [0x5640],4
        je .kept
        LVES
        mov ax,[es:LV_SAVE+0]
        mov dx,[es:LV_SAVE+2]
        mov cx,[es:LV_SAVE+4]
        mov si,[es:LV_SAVE+6]
        les bx,[0xF83C]
        mov [es:bx+0x22],ax
        mov [es:bx+0x20],dx
        mov [es:bx+0x1E],cx
        mov [es:bx+0x1C],si
        push byte 1
        push byte 0
        mov al,[0x563D]
        cbw
        push ax
        FCALL 0xD0C0,0x0B19
        add sp,6
.kept:  FCALL 0xD6CC,0x0055
        xor di,di
.v:     push di
        FCALL 0xD1F7,0x00EE
        add sp,2
        inc di
        cmp di,0x20
        jl .v
        call led_replay
        LVES
        and byte [es:LV_FLAGS],~F_VRES & 0xFF
        jmp restore_keys

led_replay:
        push ds
        mov ax,0x6FF4
        mov ds,ax
        mov dx,[0]
        pop ds
        xor cx,cx
.l:     mov al,cl
        xor ah,ah
        shr dx,1
        adc ah,0
        int 0x46
        inc cx
        cmp cx,16
        jb .l
        ret

restore_keys:
        push si
        mov ax,0x0700
        call gotoxy
        push ds
        push word 0x4DD2
        FCALL 0xB1B1,0x005B
        add sp,4
        FCALL 0xC303,0x0F62
        LVES
        pop si
        ret

pad_info:
        push es
        push cx
        xor ah,ah
        push ax
        FCALL 0xD9F2,0x000C
        add sp,2
        xor ah,ah
        mov cx,0x18
        mul cx
        les bx,[0xE5F9]
        add bx,ax
        sub bx,0x30A
        mov dx,es
        pop cx
        pop es
        ret

pad_text:
        push ax
        mov ah,al
        shr al,4
        add al,'A'
        stosb
        mov al,ah
        and al,0x0F
        inc al
        aam
        add ax,0x3030
        xchg al,ah
        stosw
        pop ax
        ret

build_texts:
        push si
        push di
        push cx
        cld
        mov di,LV_T0
        mov al,[es:LV_ERR]
        test al,al
        jz .ok
        cmp al,E_MISS
        ja .off
        dec al
        mov ah,7
        mul ah
        mov si,txt_err
        add si,ax
        jmp short .cp
.ok:    test byte [es:LV_FLAGS],F_TAKEOK
        jz .off
        mov al,[es:LV_PAD]
        call pad_text
        mov ax,' O'
        stosw
        mov ax,'K '
        stosw
        jmp short .t1
.off:   mov si,txt_off
.cp:    mov cx,7
.c:     mov al,[cs:si]
        stosb
        inc si
        loop .c
.t1:    mov byte [es:LV_T0+7],0
        mov di,LV_T1
        mov al,[es:LV_PAD]
        call pad_text
        mov al,' '
        stosb
        mov al,[es:LV_STATE]
        mov si,txt_rdy
        cmp al,ST_WAIT
        je .s
        mov si,txt_rec
        cmp al,ST_REC
        je .s
        mov si,txt_bsy
        cmp al,ST_OPEN
        je .s
        cmp al,ST_BUSY
        je .s
        mov si,txt_sp
.s:     mov cx,3
.c2:    mov al,[cs:si]
        stosb
        inc si
        loop .c2
        mov byte [es:LV_T1+7],0
        pop cx
        pop di
        pop si
        ret

dsp_quiet:
        mov cl,10
dsp_quiet_n:
        pushf
        sti
        push dx
        mov dx,[0xD69F]
.l:     mov ax,[0xD69F]
        sub ax,dx
        jz .l
        push ax
        call sem_free
        pop ax
        je .free
        cmp al,cl
        jb .l
        mov al,1
        jmp short .r
.free:  xor al,al
.r:     pop dx
        popf
        ret

sem_free:
        push ds
        push ax
        push bx
        mov ax,0xA850
        mov ds,ax
        cmp word [0x0006],0xFFFF
        je .r
        mov bl,[0x0008]
        FCALL 0xFB00,0x0552
        cmp al,bl
.r:     pop bx
        pop ax
        pop ds
        ret

hold_release:
        LVES
        test byte [es:LV_F2],F2_HOLD
        jz .r
        and byte [es:LV_F2],~F2_HOLD & 0xFF
        call seq_resume
.r:     ret

seq_resume:
        pushf
        cli
        dec byte [0x9757]
        jnz .r
        cmp word [0xFFA6],1
        jbe .r
        mov word [0xFFA6],1
.r:     popf
        ret

post_dirty:
        or byte [es:LV_FLAGS],F_DIRTY
        mov byte [0xD6AB],0x50
        ret

async_draw:
        test byte [es:LV_FLAGS],F_INMAIN
        jz .r
        test byte [es:LV_FLAGS],F_DIRTY
        jz .r
        cmp byte [0xD6A8],0
        jne .r
        and byte [es:LV_FLAGS],~F_DIRTY & 0xFF
        cmp byte [es:LV_STATE],ST_OFF
        jne .b
        mov byte [es:LV_FVAL],0
.b:     call build_texts
        push bp
        mov bp,sp
        sub sp,4
        push ss
        lea ax,[bp-2]
        push ax
        push ss
        lea ax,[bp-1]
        push ax
        FCALL 0xB1B1,0x0081
        LVES
        add sp,8
        mov ax,0x031D
        call gotoxy
        mov ax,LV_T0
        cmp byte [es:LV_FVAL],0
        je .t
        mov ax,LV_T1
.t:     push es
        push ax
        FCALL 0xB1B1,0x005B
        LVES
        add sp,4
        mov ah,[bp-2]
        mov al,[bp-1]
        call gotoxy
        mov sp,bp
        pop bp
.r:     ret

gotoxy:
        push ax
        xor dx,dx
        mov dl,al
        push dx
        mov dl,ah
        push dx
        FCALL 0xB1B1,0x0026
        LVES
        add sp,4
        pop ax
        ret

print_cs:
        push cs
        push si
        FCALL 0xB1B1,0x005B
        LVES
        add sp,4
        ret

txt_trk: db '==== Track Data ==== ',0
txt_lbl: db 'REC ARM:',0
txt_eq:  db ' ===',0
opt_tab: dw LV_T0, LVSEG, LV_T1, LVSEG, LV_T1, LVSEG, 0, 0
txt_off: db 'OFF    '
txt_err: db 'NO PAD '
         db 'NO MEM '
         db 'DIGITAL'
         db 'NO SLOT'
         db 'LOOP?  '
         db 'TOO LNG'
         db 'MISSED '

%macro NCALL 1
        mov ax,%1
        call ncall_ax
%endmacro

WC_SEG   equ 0x7800
WB_MAX   equ 64

wbatch:
        pusha
        push es
        NCALL 0x1486
        cmp word [bp-0x4e],0
        jne .draw
        call wb_need
        jnc .draw
        call wb_run
.draw:  NCALL 0x163F
        pop es
        popa
        retf

wb_need:
        push cx
        push si
        xor si,si
.l:     cmp si,[bp-0x14]
        jae .no
        cmp si,WB_MAX
        jae .no
        mov al,[ss:bp+si-0x100]
        call wb_cached
        jc .yes
        inc si
        jmp short .l
.no:    clc
        jmp short .x
.yes:   stc
.x:     pop si
        pop cx
        ret

wb_cached:
        push ax
        push bx
        push cx
        push dx
        push si
        push di
        push ds
        push es
        xor ah,ah
        mov bx,0x24
        mul bx
        add ax,0x4800
        mov si,ax
        mov ax,0xA2AE
        mov ds,ax
        cmp byte [si],0
        je .ok
        mov ax,[si+0x1C]
        mov dx,[si+0x1E]
        mov cx,ax
        or cx,dx
        jz .ok
        cmp dx,0x100
        jae .ok
        cmp word [si+0x22],0x100
        jae .ok
        mov ax,WC_SEG
        mov es,ax
        mov di,0x40
        mov cx,64
.e:     mov ax,[es:di]
        cmp ax,0xFFFF
        je .nx
        and ax,0x7FFF
        cmp ax,si
        jne .nx
        push cx
        push si
        push di
        add di,2
        mov cx,8
        cld
        repe cmpsw
        pop di
        pop si
        pop cx
        jne .nx
        mov ax,[si+0x1C]
        cmp ax,[es:di+0x12]
        jne .nx
        cmp ax,[es:di+0x20]
        jne .nx
        mov ax,[si+0x1E]
        cmp ax,[es:di+0x14]
        jne .nx
        cmp ax,[es:di+0x22]
        jne .nx
        mov ax,[si+0x20]
        cmp ax,[es:di+0x16]
        jne .nx
        mov ax,[si+0x22]
        cmp ax,[es:di+0x18]
        jne .nx
        xor ax,ax
        cmp byte [si+0x13],0
        je .st
        inc ax
.st:    cmp ax,[es:di+0x1A]
        jne .nx
        cmp word [es:di+0x1C],0
        jne .nx
        cmp word [es:di+0x1E],0
        jne .nx
        jmp short .ok
.nx:    add di,0x1FC
        loop .e
        stc
        jmp short .x
.ok:    clc
.x:     pop es
        pop ds
        pop di
        pop si
        pop dx
        pop cx
        pop bx
        pop ax
        ret

wb_run:
        cmp byte [0x9208],0
        jnl .st
        mov al,[0x8C8C]
        cbw
        push ax
        call 0xE0AA:0x000A
        add sp,2
.st:    mov cx,50
.sw:    cmp byte [0xA7AE],0
        jne .sn
        test byte [0xA7AF],0x3F
        jz .sk
.sn:    call wb_tick
        loop .sw
.sk:    push word [bp-0x12]
        push word [bp-0x56]
        mov word [bp-0x56],0
        inc byte [0x9757]
        call 0xCFC6:0x0D93
        xor si,si
.l:     cmp si,[bp-0x14]
        jae .end
        cmp si,WB_MAX
        jae .end
        mov al,[ss:bp+si-0x100]
        call wb_cached
        jnc .nx
        push si
        call wb_save
        mov [bp-0x12],si
        NCALL 0x09E8
        cmp word [bp-0x1a],0
        jne .rs
        cmp word [bp-0x6c],0
        je .rs
        NCALL 0x163F
        call wb_proc

.rs:    call wb_restore
        pop si
        cmp word [bp-0x4e],0
        jne .end
        cmp word [bp-0x50],0
        jne .end
.nx:    inc si
        jmp short .l
.end:   pushf
        cli
        dec byte [0x9757]
        jnz .bk
        mov word [0xFFA6],1
.bk:    popf
        pop word [bp-0x56]
        pop word [bp-0x12]
        mov word [bp-0x50],0
        NCALL 0x09E8
        NCALL 0x1DEE
        ret

wb_proc:
        mov cx,20
.a:     push cx
        call 0xD1F7:0x0126
        pop cx
        or ax,ax
        jnz .x
        push cx
        call 0xCFC6:0x0D75
        pop cx
        or ax,ax
        jz .go
        push cx
        call 0xD1F7:0x012F
        call wb_tick
        pop cx
        loop .a
        ret
.go:    NCALL 0xE70B
        cmp word [bp-0x50],0
        jne .e
        cmp word [bp-0x4e],0
        jne .e
        cmp word [bp-0x1e],0xEC
        jne .e
        NCALL 0x0D70
        mov word [bp-0x6c],0
        mov word [bp-0x116],0
.e:     mov word [bp-0x56],0
        call 0xD1F7:0x00E3
        call 0xD1F7:0x012F
.x:     ret

wb_tick:
        mov ax,[0xD69F]
.w:     cmp ax,[0xD69F]
        je .w
        ret

WB_SAVE  equ 0x150
wb_save:
        push ax
        push bx
        push cx
        push si
        push di
        push ds
        push es
        mov cl,al
        mov ax,TBSEG
        mov es,ax
        mov [es:WB_SAVE],cl
        xor ch,ch
        mov bx,cx
        shr bx,3
        mov ax,WC_SEG
        mov ds,ax
        mov al,[bx+0x7FEC]
        mov [es:WB_SAVE+1],al
        mov al,cl
        xor ah,ah
        mov bx,0x24
        mul bx
        add ax,0x4812
        mov si,ax
        mov ax,0xA2AE
        mov ds,ax
        mov di,WB_SAVE+2
        mov cx,10
        cld
        rep movsb
        pop es
        pop ds
        pop di
        pop si
        pop cx
        pop bx
        pop ax
        ret

wb_restore:
        push ax
        push bx
        push cx
        push si
        push di
        push ds
        push es
        mov ax,TBSEG
        mov ds,ax
        mov cl,[WB_SAVE]
        xor ch,ch
        mov bx,cx
        shr bx,3
        mov al,1
        and cl,7
        shl al,cl
        test [WB_SAVE+1],al
        jnz .x
        mov ax,WC_SEG
        mov es,ax
        mov al,[WB_SAVE+1]
        mov [es:bx+0x7FEC],al
        mov al,[WB_SAVE]
        xor ah,ah
        mov bx,0x24
        mul bx
        add ax,0x4812
        mov di,ax
        mov ax,0xA2AE
        mov es,ax
        mov si,WB_SAVE+2
        mov cx,10
        cld
        pushf
        cli
        rep movsb
        popf
.x:     pop es
        pop ds
        pop di
        pop si
        pop cx
        pop bx
        pop ax
        ret

tune_play:
        mov al,[es:bx+0x12]
        cbw
        cmp word [bp-0x118],1
        jne .r
        add ax,[bp-0x12C]
        cmp ax,0x78
        jle .a
        mov ax,0x78
.a:     cmp ax,-0x78
        jge .r
        mov ax,-0x78
.r:     retf

lves:   push ax
        call lves_ax
        pop ax
        ret
lves_ax:
        mov ax,LVSEG
        mov es,ax
        ret

ncall_ax:
        push cs
        push word .b
        push word 0xE6E6
        push word 0xF080
        push ax
        retf
.b:     ret

h_help:
        cmp si,0x48
        je .u
        mov bx,si
        cmp bx,0x65
        jmp 0xC303:0x0933
.u:     pusha
        push es
        mov ax,UDSEG
        mov es,ax
        mov al,[es:D_NLOG]
        mov [es:D_DSNAP],al
        mov al,[0xA7AE]
        mov [es:D_DSNAP+1],al
        mov al,[0x9208]
        mov [es:D_DSNAP+2],al
        mov ax,0xFFFF
        mov [es:D_DSNAP+3],ax
        mov [es:D_DSNAP+5],ax
        mov [es:D_DSNAP+7],al
        mov byte [es:D_DIDX],0xEE
        mov byte [es:D_DCNT],0
        mov byte [es:D_DSHOW],1
        pushf
        cli
        mov al,[es:D_NLOG]
        test al,al
        jz .n
        cmp byte [es:D_NDEL],DEL_MAX
        jae .n
        dec al
        mov [es:D_NLOG],al
        mov ah,6
        mul ah
        mov si,ax
        add si,D_LOG
        mov al,[es:D_NDEL]
        mov ah,6
        mul ah
        mov di,ax
        add di,D_DEL
        push ds
        push es
        pop ds
        mov cx,3
        cld
        rep movsw
        pop ds
        mov ax,[es:di-2]
        mov [es:D_DSNAP+3],ax
        mov al,[es:di-6]
        mov [es:D_DSNAP+5],al
        mov ax,[es:di-4]
        mov [es:D_DSNAP+6],ah
        mov [es:D_DSNAP+7],al
        inc byte [es:D_NDEL]
.n:     popf
        pop es
        popa
        call U_FLUSH
        jmp 0xC303:0x0BBD

h_fhelp:
        cmp byte [bp-1],0x48
        jne .no
        cmp word [bp+2],0x0922
        jne .hlp
        cmp word [bp+4],0xC303
        jne .hlp
        mov si,0x0048
        jmp 0xB060:0x06AD
.hlp:   jmp 0xB060:0x0428
.no:    jmp 0xB060:0x0459

%macro DFLD 2
        mov al,%1
        stosb
        mov al,[%2]
        call dhex
        mov al,' '
        stosb
%endmacro
diag_poll:
        push es
        mov ax,UDSEG
        mov es,ax
        mov al,[es:D_DSHOW]
        cmp al,1
        jb .x
        cmp al,3
        jae .x
        cmp byte [0xD6AB],0
        jne .x
        inc byte [es:D_DSHOW]
        cmp al,2
        jne .x
        call diag_draw
.x:     pop es
        ret

diag_draw:
        push bp
        mov bp,sp
        sub sp,44
        push ss
        lea ax,[bp-2]
        push ax
        push ss
        lea ax,[bp-1]
        push ax
        FCALL 0xB1B1,0x0081
        add sp,8
        push ds
        mov ax,UDSEG
        mov ds,ax
        push ss
        pop es
        lea di,[bp-44]
        cld
        DFLD 'L',D_DSNAP
        DFLD 'M',D_DSNAP+1
        DFLD 'S',D_DSNAP+2
        DFLD 'N',D_DSNAP+3
        DFLD 'K',D_DSNAP+4
        DFLD 'B',D_DSNAP+5
        mov al,'P'
        stosb
        mov al,[D_DSNAP+6]
        call dhex
        mov al,[D_DSNAP+7]
        call dhex
        mov al,' '
        stosb
        DFLD 'I',D_DIDX
        mov al,'E'
        stosb
        mov al,[D_DCNT]
        call dhex
        mov al,0
        stosb
        pop ds
        mov ax,0x0700
        call gotoxy
        push ss
        lea ax,[bp-44]
        push ax
        FCALL 0xB1B1,0x005B
        add sp,4
        mov ah,[bp-2]
        mov al,[bp-1]
        call gotoxy
        mov sp,bp
        pop bp
        ret

dhex:
        push ax
        shr al,4
        call .n
        pop ax
        and al,0x0F
.n:     add al,'0'
        cmp al,'9'
        jbe .s
        add al,7
.s:     stosb
        ret

h_rec:
        push ax
        mov al,[0xA7AE]
        or al,2
        cmp al,0x0A
        pop ax
        jne .j
        call U_NOTE
.j:     jmp 0xDD46:0x0011

u_drop:
        pusha
        push es
        mov ax,UDSEG
        mov es,ax
        mov cl,[es:D_NDEL]
        xor ch,ch
        jcxz .k
        mov bx,[0x9240]
        mov dx,[0x923E]
        mov ax,[0xE75F]
        xchg al,ah
        mov si,D_DEL
.l:     cmp [es:si],bx
        jne .nx
        cmp [es:si+2],dx
        jne .nx
        cmp [es:si+4],ax
        jne .nx
        call U_DELRM
        stc
        jmp short .x
.nx:    add si,6
        loop .l
.k:     clc
.x:     pop es
        popa
        ret

h_ns295:
        push ax
        push es
        call lves_ax
        test byte [es:LV_F2],F2_GEO
        pop es
        pop ax
        jz .nat
        jmp ..@geo_back
.nat:   push byte 0
        push byte 1
        FCALL 0xB1B1,0x0026
        jmp 0xC6C2:0x029E

h_extra:
        mov ax,0x0716
        call gotoxy
        push byte 3
        push ds
        push byte 0x20
        push ds
        push word LIVE_ON
        push cs
        push word txt_live
        FCALL 0xB354,0x01C6
        add sp,14
        push byte 0
        push byte 7
        FCALL 0xB1B1,0x0026
        add sp,4
        retf
txt_live: db 'Live sampling:',0

txt_rdy: db 'RDY'
txt_rec: db 'REC'
txt_bsy: db '...'
txt_sp:  db '   '
ns_end:
