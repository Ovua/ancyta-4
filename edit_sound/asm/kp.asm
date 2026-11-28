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

RETF_   equ 0x09E7
asgp:   db 0
asnd:   db 0
anote:  db 0
apad:   db 0
abank:  db 0
kasgo:  mov al,[0xE40A]
        mov [cs:asnd],al
        mov byte [cs:asgp],1
        jmp 0xF080:0xC286

kply:   cmp byte [cs:asgp],1
        jne .p
        cmp word [bp+4],0xDC2D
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
        cmp byte [cs:asgp],2
        je .a
        cmp byte [0xD6AB],0
        je .n
        mov byte [cs:asgp],0
        jmp short .rd
.a:     mov byte [cs:asgp],3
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
        mov byte [es:bx+0x3E+0x0C],0
.p:     cbw
        push ax
        call 0xCFC6:0x0CE9
        pop ax
        jmp short .rd
.c:     mov byte [cs:asgp],0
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
