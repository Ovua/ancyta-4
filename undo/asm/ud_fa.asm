        bits 16
        cpu 186
%include "ud_common.inc"
        org FA_OFF
        jmp near u_flush
        jmp near del_rm_far

u_flush:
        pusha
        push es
        mov ax,UDSEG
        mov es,ax
        call flush
        pop es
        popa
        retf

del_rm_far:
        call del_rm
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
        mov di,si
        add si,6
        sub cx,si
        cld
        rep movsb
        pop ds
        pop di
        pop si
        pop cx
        dec byte [es:D_NDEL]
        ret

flush:
        cmp byte [es:D_NDEL],0
        je .r
        cmp byte [0xA7AE],0
        jne .r
        cmp byte [0x9208],0
        jl .r
        mov si,0x966B
        mov di,D_SAVE
        call cp8
.l:     cmp byte [es:D_NDEL],0
        je .done
        inc byte [es:D_DCNT]
        mov si,D_DEL
        call erase_one
        call del_rm
        jmp short .l
.done:  push ds
        push es
        push ds
        push es
        pop ds
        pop es
        mov si,D_SAVE
        mov di,0x9667
        call cp8x
        pop es
        pop ds
        mov byte [0xD6AB],0x50
.r:     ret

cp8:    mov ax,[0x966B]
        stosw
        mov ax,[0x966D]
        stosw
        mov ax,[0x9667]
        stosw
        mov ax,[0x9669]
        stosw
        ret
cp8x:   lodsw
        mov [es:0x966B],ax
        lodsw
        mov [es:0x966D],ax
        lodsw
        mov [es:0x9667],ax
        lodsw
        mov [es:0x9669],ax
        ret

erase_one:
        pusha
        push es
        mov al,[es:si+5]
        test al,al
        jz .x
        cmp al,0xFF
        je .x
        mov byte [es:D_DIDX],0
        mov bx,1
.t:     cmp [0x924A+bx],al
        je .tf
        inc bx
        cmp bx,100
        jb .t
        jmp short .x
.tf:    mov [es:D_DIDX],bl
        mov di,D_BLK
        push ax
        xor ax,ax
        mov cx,32
        cld
        rep stosw
        pop ax
        mov dl,[es:si+4]
        xor ah,ah
        push bx
        push es
        push dx
        push ax
        call 0xE4A7:0x0005
        add sp,2
        pop dx
        pop es
        pop bx
        test ax,ax
        jz .midi
        sub dl,0x23
        jb .x
        cmp dl,0x40
        jae .x
        push bx
        mov bl,dl
        xor bh,bh
        mov byte [es:D_BLK+bx],1
        pop bx
        jmp short .tm
.midi:  mov [es:D_BLK],dl
        mov [es:D_BLK+1],dl
.tm:    mov ax,[es:si]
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
