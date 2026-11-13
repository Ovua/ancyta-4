        bits 16
        cpu 186
        org 0x3EA4
APV     equ 0x0012
FXSEG   equ 0x11DF
        jmp near ttl
        jmp near apshow

ttl:
        mov al,[0xE60E]
        inc al
        mov [bp-2],al
        push 8
        push 0x18
        push 1
        push 2
        push ss
        lea ax,[bp-2]
        push ax
        push cs
        push s_ttl
        call 0xB354:0x03B1
        add sp,16
        mov al,[0xD6AD]
        mov [bp-3],al
        push es
        mov bx,FXSEG
        mov es,bx
        mov [es:APV],al
        pop es
        push 26
        push 0
        call 0xB1B1:0x0026
        add sp,4
        push cs
        push s_end
        call 0xB1B1:0x005B
        add sp,4
        push 0
        push 5
        call 0xB1B1:0x0026
        add sp,4
        push 0x18
        push 104
        push 35
        push 2
        push FXSEG
        push APV
        push cs
        push s_apl
        call 0xB354:0x03B1
        add sp,16
        call apsh
        retf

apshow: call apsh
        retf

apsh:   push es
        mov bx,FXSEG
        mov es,bx
        mov al,[es:APV]
        pop es
        cmp al,98
        ja .txt
        mov [bp-3],al
        push 11
        push 5
        cbw
        push ax
        call 0xB77C:0x1FDB
        add sp,6
        push 15
        push 5
        call 0xB1B1:0x0026
        add sp,4
        push cs
        push s_tx+6
        jmp short .pr
.txt:   cmp al,102
        ja .tx2
        push ax
        sub al,99
        shl al,4
        cbw
        push ax
        call 0xD9F2:0x000C
        add sp,2
        cmp ax,35
        jb .tx1
        cmp ax,98
        ja .tx1
        mov [bp-3],al
.tx1:   pop ax
.tx2:   push ax
        push 9
        push 5
        call 0xB1B1:0x0026
        add sp,4
        pop ax
        sub al,99
        mov ah,9
        mul ah
        add ax,s_tx
        push cs
        push ax
.pr:    call 0xB1B1:0x005B
        add sp,4
        ret

s_ttl:  db '=========== Filter (Pgm:',0
s_end:  db ') ============',0
s_apl:  db 'Apply to:',0
s_tx:   db 'BANK A  ',0,'BANK B  ',0,'BANK C  ',0,'BANK D  ',0,'ALL PADS',0,'ALL PGMS',0
