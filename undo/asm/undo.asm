        bits 16
        cpu 186
        org 0

UC_MAGIC equ 0x4E55

        dw UC_MAGIC
        dw 25
        times 0x10-($-$$) db 0

e_tick:  jmp near u_tick
e_note:  jmp near u_note
e_help:  jmp near u_help
e_drop:  jmp near u_drop
e_flush: jmp near u_flush

D_LBAR   equ 0x800
D_LBT    equ 0x802
D_GBAR   equ 0x804
D_GBT    equ 0x806
D_GPREV  equ 0x808
D_NEWP   equ 0x809
D_NLOG   equ 0x80A
D_NDEL   equ 0x80B
D_NPEND  equ 0x80C
D_SAVE   equ 0x810
D_PEND   equ 0x820
PEND_MAX equ 16
D_DEL    equ 0x860
DEL_MAX  equ 32
D_BLK    equ 0x920
D_LOG    equ 0x960
LOG_MAX  equ 112

u_tick:
        pusha
        push es
        mov ax,cs
        mov es,ax
        mov ax,[0x9240]
        mov dx,[0x923E]
        cmp ax,[es:D_LBAR]
        jb .wr
        ja .nw
        cmp dx,[es:D_LBT]
        jae .nw
.wr:    mov byte [es:D_NEWP],1
.nw:    mov [es:D_LBAR],ax
        mov [es:D_LBT],dx
        cmp byte [es:D_GPREV],0
        je .ng
        mov [es:D_GBAR],ax
        mov [es:D_GBT],dx
.ng:    mov al,[0x89F4]
        mov [es:D_GPREV],al
        mov al,[0xA7AE]
        cmp al,8
        je .rec
        cmp al,0x0A
        je .rec
        mov byte [es:D_NEWP],1
        mov byte [es:D_NPEND],0
        jmp .x
.rec:

        xor si,si
.p:     mov al,[es:D_NPEND]
        xor ah,ah
        shl ax,2
        cmp si,ax
        jae .x
        mov bl,[es:D_PEND+si]
        xor bh,bh
        mov al,[0xA6D4+bx]
        cmp byte [es:D_PEND+si+2],0
        jne .armed
        test al,al
        jz .rm
        cmp al,0x80
        jae .rm
        mov byte [es:D_PEND+si+2],1
        jmp short .nx
.armed: test al,al
        jz .rm
        cmp al,0x80
        jb .nx
        cmp al,0xFE
        jb .rm
        call log_add
.rm:    call pend_rm
        jmp short .p
.nx:    add si,4
        jmp short .p
.x:     pop es
        popa
        retf

log_add:
        cmp byte [es:D_NEWP],0
        je .k
        mov byte [es:D_NEWP],0
        mov byte [es:D_NLOG],0
.k:     mov al,[es:D_NLOG]
        cmp al,LOG_MAX
        jb .ok
        push si
        push ds
        push es
        pop ds
        mov di,D_LOG
        mov si,D_LOG+6
        mov cx,(LOG_MAX-1)*3
        cld
        rep movsw
        pop ds
        pop si
        dec byte [es:D_NLOG]
.ok:    mov al,[es:D_NLOG]
        mov ah,6
        mul ah
        mov di,ax
        add di,D_LOG
        mov ax,[es:D_GBAR]
        mov [es:di],ax
        mov ax,[es:D_GBT]
        mov [es:di+2],ax
        mov ax,[es:D_PEND+si]
        mov [es:di+4],ax
        inc byte [es:D_NLOG]
        ret

pend_rm:
        push si
        push cx
        push ds
        push es
        pop ds
        mov al,[es:D_NPEND]
        xor ah,ah
        shl ax,2
        mov cx,ax
        sub cx,si
        sub cx,4
        mov di,si
        add di,D_PEND
        lea si,[di+4]
        cld
        rep movsb
        pop ds
        pop cx
        pop si
        dec byte [es:D_NPEND]
        ret

u_note:
        pusha
        push es
        mov al,[0xA7AE]
        cmp al,8
        je .r
        cmp al,0x0A
        jne .x
.r:     les bx,[bp+6]
        mov al,[es:bx]
        and al,0xF0
        cmp al,0x90
        jne .x
        cmp byte [es:bx+3],0
        je .x
        mov dx,[es:bx+1]
        mov ax,cs
        mov es,ax
        pushf
        cli
        mov al,[es:D_NPEND]
        cmp al,PEND_MAX
        jae .f
        xor ah,ah
        shl ax,2
        mov di,ax
        add di,D_PEND
        mov [es:di],dh
        mov [es:di+1],dl
        mov byte [es:di+2],0
        inc byte [es:D_NPEND]
.f:     popf
.x:     pop es
        popa
        retf

u_help:
        pusha
        push es
        mov ax,cs
        mov es,ax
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
        mov ax,[es:si]
        mov [es:di],ax
        mov ax,[es:si+2]
        mov [es:di+2],ax
        mov ax,[es:si+4]
        mov [es:di+4],ax
        inc byte [es:D_NDEL]
.n:     popf
        call flush
        pop es
        popa
        retf

u_drop:
        push ax
        push bx
        push cx
        push dx
        push si
        push es
        mov ax,cs
        mov es,ax
        mov cl,[es:D_NDEL]
        xor ch,ch
        jcxz .k
        mov bx,[0x9240]
        mov dx,[0x923E]
        mov ah,[0xE760]
        mov al,[0xE75F]
        mov si,D_DEL
.l:     cmp [es:si],bx
        jne .nx
        cmp [es:si+2],dx
        jne .nx
        cmp [es:si+4],ah
        jne .nx
        cmp [es:si+5],al
        jne .nx
        call del_rm
        stc
        jmp short .x
.nx:    add si,6
        loop .l
.k:     clc
.x:     pop es
        pop si
        pop dx
        pop cx
        pop bx
        pop ax
        retf

del_rm:
        push cx
        push si
        push di
        push ds
        push es
        pop ds
        mov al,[es:D_NDEL]
        mov ah,6
        mul ah
        add ax,D_DEL
        mov cx,ax
        lea di,[si]
        lea si,[di+6]
        sub cx,si
        cld
        rep movsb
        pop ds
        pop di
        pop si
        pop cx
        dec byte [es:D_NDEL]
        ret

u_flush:
        pusha
        push es
        mov ax,cs
        mov es,ax
        call flush
        pop es
        popa
        retf

flush:
        cmp byte [es:D_NDEL],0
        je .r
        cmp byte [0xA7AE],0
        jne .r
        cmp byte [0x9208],0
        jl .r
        mov ax,[0x966B]
        mov [es:D_SAVE],ax
        mov ax,[0x966D]
        mov [es:D_SAVE+2],ax
        mov ax,[0x9667]
        mov [es:D_SAVE+4],ax
        mov ax,[0x9669]
        mov [es:D_SAVE+6],ax
.l:     cmp byte [es:D_NDEL],0
        je .done
        mov si,D_DEL
        call erase_one
        call del_rm
        jmp short .l
.done:  mov ax,[es:D_SAVE]
        mov [0x966B],ax
        mov ax,[es:D_SAVE+2]
        mov [0x966D],ax
        mov ax,[es:D_SAVE+4]
        mov [0x9667],ax
        mov ax,[es:D_SAVE+6]
        mov [0x9669],ax
        mov byte [0xD6AB],0x50
.r:     ret

erase_one:
        pusha
        push es
        mov al,[es:si+5]
        test al,al
        jz .x0
        cmp al,0xFF
        je .x0
        mov bx,1
.t:     cmp [0x924A+bx],al
        je .tf
        inc bx
        cmp bx,100
        jb .t
.x0:    jmp .x
.tf:    push bx

        mov di,D_BLK
        xor ax,ax
        mov cx,32
        cld
        push di
        rep stosw
        pop di
        mov dl,[es:si+4]
        mov al,[es:si+5]
        xor ah,ah
        push es
        push dx
        push ax
        call 0xE4A7:0x0005
        add sp,2
        pop dx
        pop es
        test ax,ax
        jz .midi
        cmp dl,0x23
        jb .nof
        cmp dl,0x62
        ja .nof
        xor bh,bh
        mov bl,dl
        sub bl,0x23
        mov byte [es:D_BLK+bx],1
        jmp short .tm
.nof:   pop bx
        jmp .x
.midi:  mov [es:D_BLK],dl
        mov [es:D_BLK+1],dl
.tm:
        mov ax,[es:si]
        mov [0x966D],ax
        mov [0x9669],ax
        mov ax,[es:si+2]
        mov [0x966B],ax
        inc al
        cmp al,96
        jb .e
        xor al,al
        inc ah
.e:     mov [0x9667],ax
        pop bx
        push byte 0
        push byte 2
        push es
        push word D_BLK
        push bx
        call 0xE739:0x0009
        add sp,10
.x:     pop es
        popa
        ret

uc_end:
%if (uc_end-$$) > 0x800
%error "codice UNDO oltre 2 KB"
%endif
