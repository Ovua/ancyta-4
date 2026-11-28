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
        retf
.r:     xor ah,ah
        add ax,si
        jns .e
        xor ax,ax
.e:     retf

LDKEY   equ 0x1F85
kmsg:   cmp word [bp-6],1
        jne .x
        cmp byte [0x7CBC],0
        jne .x
        push cs
        push word s_ent
        call 0xB1B1:0x005B
        add sp,4
.x:     retf
s_ent:  db 'Enter : Preview',0

kent:   cmp si,0x47
        je .e
        cmp si,0x0D
        jne .j
.e:     cmp di,1
        jne .j
        cmp byte [0x7CBC],0
        jne .j
        cmp word [bp-2],0
        je .j
        mov si,0x75
.j:     jmp 0x15DF:LDKEY
