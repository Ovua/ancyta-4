undo_norm:
        push ax
        push bx
        push cx
        push dx
        mov ax,[ss:si+4]
        mov dx,[ss:si+6]
        call u_lin
        mov bx,ax
        mov cx,dx
        mov ax,[ss:si+8]
        mov dx,[ss:si+10]
        call u_lin
        cmp cx,dx
        ja .done
        jb .up
        cmp bx,ax
        jae .done
.up:    push ax
        push dx
        mov ax,[ss:si+12]
        mov dx,[ss:si+14]
        sub ax,1
        sbb dx,0
        jc .nolen
        sub bx,ax
        sbb cx,dx
        mov [ss:si+4],bx
        push cx
        shl cx,12
        mov [ss:si+6],cx
        pop cx
        pop cx
        pop bx
        sub bx,ax
        sbb cx,dx
        mov [ss:si+8],bx
        shl cx,12
        mov [ss:si+10],cx
        jmp short .done
.nolen: pop dx
        pop ax
.done:  pop dx
        pop cx
        pop bx
        pop ax
        add sp,4
        push word 0x0A8B
        jmp 0x06DF:0x0C80

u_lin:
        push bx
        mov bx,dx
        shr dx,12
        shl bx,4
        add ax,bx
        adc dx,0
        pop bx
        ret

U_JOURNAL equ 64
U_QUEUE   equ 5184
U_REQ     equ 40
U_JSLOT   equ 46
undo_take:
        push ax
        mov al,[0xA7AE]
        or al,2
        cmp al,0x0A
        mov al,0
        jne .s
        inc ax
.s:     cmp al,[cs:u_rec]
        je .same
        mov [cs:u_rec],al
        test al,al
        jz .same
        push cx
        push di
        push es
        push ss
        pop es
        mov di,U_JOURNAL
        mov cx,(U_QUEUE-U_JOURNAL)/2
        xor ax,ax
        cld
        rep stosw
        mov word [ss:U_JSLOT],0
        mov word [ss:U_REQ],0
        pop es
        pop di
        pop cx
.same:  pop ax
        mov cx,64
        cmp dx,2
        retf
u_rec:  db 0

U_E_BAR equ 40
U_E_TICK equ 42
U_E_POS equ 44

U_MAXB  equ 0xFFF0
u_mode: db 0
u_scan:
        push bp
        mov bp,sp
        sub sp,36

        push si
        push di
        push es
        mov [bp-4],ax
        mov [bp-6],dx
        mov [bp-18],cx
        mov [bp-20],bx
        xor ax,ax
        mov [bp-12],ax
        mov [bp-14],ax
        mov [bp-16],ax
        mov ax,[0x921E]
        mov dx,[0x9220]
        call u_lin
        mov [bp-22],dx
        mov [bp-24],ax
        mov ax,[0x921A]
        mov dx,[0x921C]
        call u_lin
        mov [bp-26],dx
        mov [bp-28],ax
        mov ax,[0x9212]
        mov dx,[0x9214]
        call u_lin
        mov [bp-30],dx
        mov [bp-32],ax
        mov ax,[0x920E]
        mov dx,[0x9210]
        call u_lin
        mov [bp-34],dx
        mov [bp-36],ax
        mov ax,[0x9216]
        mov dx,[0x9218]
        call u_lin
        call u_ptr
        cmp byte [es:di],0xFF
        jne .ev
        call u_step
.ev:    call u_step0
        inc word [bp-16]
        cmp word [bp-16],U_MAXB
        jae .no
        call u_ptr
        mov cl,[es:di]
        test cl,0x80
        jz .no
        cmp cl,0xFF
        je .no
        cmp byte [cs:u_mode],0
        jne .m1
        cmp dx,[bp-18]
        jne .len
        cmp ax,[bp-20]
        jne .len
        mov ax,[bp-12]
        mov dx,[bp-14]
        clc
        jmp .out
.m1:    mov ch,cl
        and ch,0xF8
        cmp ch,0x98
        jne .len
        mov bx,[bp-12]
        cmp bx,[bp-4]
        jne .len
        mov bx,[bp-14]
        cmp bx,[bp-6]
        jne .len
        call u_cmp7
        jne .len
        mov bx,ax
        mov cx,dx
        clc
        jmp .out
.len:   cmp cl,0x88
        jne .bar
        call u_d01
        jc .no
        add [bp-14],bx
        jmp .skip
.bar:   mov ch,cl
        and ch,0xF8
        cmp ch,0xA8
        jne .skip
        call u_d01
        jc .no
        mov [bp-12],bx
        mov word [bp-14],0
.skip:  call u_step
.dat:   call u_step0
        call u_ptr
        test byte [es:di],0x80
        jnz .ev
        inc word [bp-16]
        cmp word [bp-16],U_MAXB
        jae .no
        call u_step
        jmp .dat
.no:    stc
.out:   pop es
        pop di
        pop si
        mov sp,bp
        pop bp
        ret

u_step: add ax,1
        adc dx,0
        ret

u_step0:
        cmp dx,[bp-22]
        jne .p
        cmp ax,[bp-24]
        jne .p
        mov dx,[bp-26]
        mov ax,[bp-28]
.p:     cmp dx,[bp-34]
        jne .r
        cmp ax,[bp-36]
        jne .r
        mov dx,[bp-30]
        mov ax,[bp-32]
.r:     ret

u_d01:  push ax
        push dx
        push es
        push di
        call u_step
        call u_step0
        call u_ptr
        mov bl,[es:di]
        call u_step
        call u_step0
        call u_ptr
        mov bh,[es:di]
        pop di
        pop es
        pop dx
        pop ax
        test bx,0x8080
        jnz .bad
        shl bl,1
        shr bx,1
        clc
        ret
.bad:   stc
        ret

u_cmp7: push ax
        push dx
        push si
        push cx
        push es
        push di
        mov cx,4
.c:     call u_step0
        call u_ptr
        mov bl,[es:di]
        cmp bl,[ss:si]
        jne .x
        inc si
        call u_step
        loop .c
        xor bl,bl
.x:     pop di
        pop es
        pop cx
        pop si
        pop dx
        pop ax
        ret

u_ptr:
        push ax
        push dx
        mov di,ax
        and di,0x000F
        shr ax,4
        shl dx,12
        or ax,dx
        mov es,ax
        pop dx
        pop ax
        ret

undo_pos:
        pusha
        push es
        mov byte [ss:di+U_E_POS],0
        mov bx,[ss:di+8]
        mov cx,[ss:di+10]
        mov ax,bx
        or ax,cx
        jz .x
        mov byte [cs:u_mode],0
        call u_scan
        jc .x
        mov [ss:di+U_E_BAR],ax
        mov [ss:di+U_E_TICK],dx
        mov byte [ss:di+U_E_POS],1
.x:     pop es
        popa
        inc word [ss:46]
        and word [ss:46],63
        retf

undo_find:
        or dx,dx
        jnz .ok
        push ax
        push bx
        push cx
        push si
        cmp byte [ss:di+U_E_POS],1
        jne .stale
        cmp byte [0xA7AE],0
        jne .stale
        cmp byte [0x9208],0
        jl .stale
        mov ax,[ss:di+U_E_BAR]
        mov dx,[ss:di+U_E_TICK]
        lea si,[di+24]
        mov byte [cs:u_mode],1
        call u_scan
        jc .stale
        mov ax,bx
        mov dx,cx
        call u_live
        jc .stale
        mov [ss:di+8],bx
        mov [ss:di+10],cx
        mov dx,1
        pop si
        pop cx
        pop bx
        pop ax
.ok:    retf
.stale: pop si
        pop cx
        pop bx
        pop ax
        add sp,4
        push word 0x06DF
        push word 0x0E88
        retf

undo_valid:
        cmp dx,8
        jae .bad
        cmp ax,0xFFF9
        ja .bad
        call u_live
        retf
.bad:   stc
        retf

u_live: push ax
        push bx
        push cx
        push dx
        push si
        push di
        push bp
        mov bp,sp
        sub sp,16
        mov [bp-2],dx
        mov [bp-4],ax
        add ax,7
        adc dx,0
        mov [bp-6],dx
        mov [bp-8],ax
        mov ax,[0x921A]
        mov dx,[0x921C]
        call u_lin
        mov [bp-10],dx
        mov [bp-12],ax
        mov ax,[0x921E]
        mov dx,[0x9220]
        call u_lin
        mov [bp-14],dx
        mov [bp-16],ax

        mov cx,[bp-10]
        mov bx,[bp-12]
        cmp cx,dx
        ja .wrap
        jb .lin
        cmp bx,ax
        ja .wrap
.lin:   call .ge_a_r
        jc .no
        call .le_e_w
        jmp .done
.wrap:
        call .ge_a_r
        jc .low
        mov ax,[0x920E]
        mov dx,[0x9210]
        call u_lin
        call .le_e_dxax
        jmp .done
.low:   mov ax,[0x9212]
        mov dx,[0x9214]
        call u_lin
        cmp [bp-2],dx
        ja .w2
        jb .no
        cmp [bp-4],ax
        jb .no
.w2:    call .le_e_w
        jmp .done
.no:    stc
.done:  mov sp,bp
        pop bp
        pop di
        pop si
        pop dx
        pop cx
        pop bx
        pop ax
        ret
.ge_a_r:
        mov dx,[bp-10]
        mov ax,[bp-12]
        cmp [bp-2],dx
        ja .t
        jb .f
        cmp [bp-4],ax
        jb .f
.t:     clc
        ret
.f:     stc
        ret
.le_e_w:
        mov dx,[bp-14]
        mov ax,[bp-16]
.le_e_dxax:
        cmp [bp-6],dx
        jb .t
        ja .f
        cmp [bp-8],ax
        jbe .t
        jmp .f
