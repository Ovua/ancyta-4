%macro LOG_BEGIN 1
 pushf
 pusha
 push ds
 push es
 mov si,bp
 sub sp,16
 mov bp,sp
 push es
 push ss
 pop es
 mov di,bp
 xor ax,ax
 mov cx,8
 cld
 rep stosw
 pop es
 mov word [bp],%1
 mov al,[0x8c8c]
 mov [bp+1],al
%endmacro
%macro LOG_END 0-1
 %if %0
 push %1
 %else
 push word [cs:producer_epoch]
 %endif
 call queue_record
 add sp,2
 add sp,16
 pop es
 pop ds
 popa
 popf
%endmacro
%macro DESTINATION 0
 mov ax,[0x921e]
 mov [bp+4],ax
 mov ax,[0x9220]
 mov [bp+6],ax
%endmacro
before_note_hook:
 pushf
 push ax
 push es
 cmp byte [cs:lifetime],0
 je .original
 call 0x07df:0x1d2c
 mov ax,UDSEG
 mov es,ax
 mov al,[bx+0xa154]
 mov [es:BEFORE+bx],al
 push bx
 shl bx,1
 mov ax,[cs:producer_epoch]
 mov [es:OWNERS+bx],ax
 pop bx
.original:
 pop es
 pop ax
 popf
 mov byte [bx+0xa154],0xff
 jmp 0xdbe6:0x0057
new_note_hook:
 LOG_BEGIN 1
 mov [bp+2],bl
 mov ax,UDSEG
 mov es,ax
 mov al,[es:BEFORE+bx]
 mov [bp+3],al
 DESTINATION
 mov al,[bx+0xa1d4]
 and al,7
 or al,0x98
 mov [bp+8],al
 mov al,[0x8c88]
 mov [bp+9],al
 mov [bp+10],bl
 mov al,[bx+0xa6d4]
 mov [bp+11],al
 mov al,[bx+0xa554]
 mov [bp+12],al
 mov word [bp+13],23
 call 0x07df:0x1d32
 LOG_END ax
 mov al,[bx+0xa1d4]
 and al,7
 jmp 0xdbe6:0x0084

old_note_hook:
 pushf
 cli
 push ax
 push bx
 push es
 cmp byte [0xa75d],0
 jne .native
 cmp byte [0x9208],0
 jne .native
 mov al,[0xe75e]
 and al,0xf8
 cmp al,0x98
 jne .native
 les bx,[0x76f8]
 cmp byte [es:bx],0x88
 jne .native

 pop es
 pop bx
 pop ax
 popf
 retf
.native:
 pop es
 pop bx
 pop ax
 cmp byte [0xa75d],0
 call 0xdc85:0x0009
 cmp byte [0xa75d],0
 jne .done
 cmp byte [0x9208],0
 jne .done
 LOG_BEGIN 2
 mov al,[0xe760]
 mov [bp+2],al
 mov ax,[0x76f8]
 mov [bp+4],ax
 mov ax,[0x76fa]
 mov [bp+6],ax
 mov ax,[0xe75e]
 mov [bp+8],ax
 mov ax,[0xe760]
 mov [bp+10],ax
 mov ax,[0xe762]
 mov [bp+12],ax
 mov al,[0xe764]
 mov [bp+14],al
 LOG_END
.done:
 popf
 retf
complete_note_hook:
 LOG_BEGIN 3
 mov bx,[ss:si+6]
 mov [bp+2],bl
 shl bx,2
 mov ax,[bx+0xa254]
 mov [bp+4],ax
 mov ax,[bx+0xa256]
 mov [bp+6],ax
 les di,[bp+4]
 mov al,[es:di]
 mov [bp+8],al
 mov ax,[ss:si+10]
 or ax,ax
 jnz .duration
 inc ax
.duration:
 mov dl,al
 and dl,0x7f
 mov [bp+9],dl
 shl ax,1
 and ah,0x7f
 mov [bp+10],ah
 xor bx,bx
 mov bl,[bp+2]
 call 0x07df:0x1d32
 LOG_END ax
 pop word [0x9220]
 pop word [0x921e]
 jmp 0xda3d:0x0060
short_note_hook:
 LOG_BEGIN 4
 mov ax,[bp+32]
 mov [bp+2],al
 mov ax,dx
 shr ax,1
 and al,0x7f
 mov [bp+9],al
 mov al,dh
 and al,0x7f
 mov [bp+10],al
 xor bx,bx
 mov bl,[bp+2]
 call 0x07df:0x1d32
 LOG_END ax
 mov byte [0x98e2],1
 jmp 0xdbe6:0x01f2
copy_old_hook:

 pushf
 cli
 cmp byte [bx+0xa154],0xff
 jne .copy
 popf
 jmp 0xdbe6:0x002c
.copy:
 LOG_BEGIN 5
 mov [bp+2],bl
 DESTINATION
 LOG_END
 mov al,[bx+0x9f54]
 and al,7
 jmp 0xdbe6:0x0185
copy_old_done:
 mov byte [0x98e2],1
 popf
 jmp 0xdbe6:0x01cb

copy_direct_hook:
 pushf
 cmp di,1
 jne .skip
 cmp si,0xe75e
 jne .skip
 cmp byte [si],0x98
 jb .skip
 cmp byte [si],0x9f
 ja .skip
 popf
 push bp
 mov bp,sp
 cmp word [ss:bp+12],7
 jne .unframed
 pushf
 cli
 push ax
 push bx
 push es
 les bx,[0x76f8]
 cmp byte [es:bx],0x88
 pop es
 pop bx
 pop ax
 je .obsolete
 LOG_BEGIN 6
 DESTINATION
 mov ax,[0x76f8]
 mov [bp+8],ax
 mov ax,[0x76fa]
 mov [bp+10],ax

 push word [ss:si+12]
 push word [ss:si+10]
 push word [ss:si+8]
 push word [ss:si+6]
 call 0xdde9:0x0006
 add sp,8
 mov [ss:bp+34],ax
 LOG_END
 popf
 pop bp
 retf
.obsolete:
 xor ax,ax
 popf
 pop bp
 retf
.unframed:
 pop bp
 jmp 0xdde9:0x0006
.skip:
 popf
 jmp 0xdde9:0x0006
move_hook:
 push bp
 mov bp,sp
 sub sp,4
 call 0x7000:0x29c0
 jc .native
 LOG_BEGIN 7
 mov ax,[ss:si+6]
 mov [bp+4],ax
 mov ax,[ss:si+8]
 mov [bp+6],ax
 mov ax,[ss:si+10]
 mov [bp+8],ax
 mov ax,[ss:si+12]
 mov [bp+10],ax
 mov ax,[ss:si+14]
 mov [bp+12],ax
 mov ax,[ss:si+16]
 mov [bp+14],ax
 LOG_END
.native:
 jmp 0xd967:0x0007

queue_record:
 pusha
 push ds
 push es
 mov ax,UDSEG
 mov es,ax
 cmp byte [cs:lifetime],0
 je .done
 xor di,di
 cmp word [es:di+ACTIVE],1
 jne .done
 mov ax,1
 xchg ax,[es:di+50]
 or ax,ax
 jnz .collision
 mov bx,[es:di+QHEAD]
 push di
 mov di,bx
 shl di,1
 mov si,sp
 mov ax,[ss:si+24]
 mov [es:di+QEPOCH],ax
 pop di
 mov dx,bx
 inc dx
 and dx,63
 cmp dx,[es:di+QTAIL]
 je .full
 push di
 shl bx,4
 add di,bx
 add di,QUEUE
 mov si,bp
 push ss
 pop ds
 mov cx,8
 cld
 rep movsw
 pop di
 mov [es:di+QHEAD],dx
 mov word [es:di+50],0
 jmp .done
.full:
 mov word [es:di+50],0
.collision:
 mov word [es:di+QOVER],1
.done:
 pop es
 pop ds
 popa
 ret

live_note_hook:
 pushf
 pusha
 push ds
 push es
 cmp byte [cs:lifetime],0
 je .out
 mov ax,0x8010
 mov ds,ax
 mov ax,0x6ff8
 mov es,ax
 cmp byte [es:0x3a],0x80
 jne .out
 xor bx,bx
 mov bl,[es:0x3c]
 cmp bx,128
 jae .out
 mov di,bx
 call 0x07df:0x1d32
 cmp ax,[cs:producer_epoch]
 jne .out
 mov al,[bx+0xa6d4]
 cmp al,0xfd
 jb .out
 cmp al,0xfe
 je .out
 shl bx,2
 mov ax,[bx+0xa254]
 mov dx,[bx+0xa256]
 call linear
 sub ax,4
 sbb dx,0

 push ax
 push dx
 mov ax,[0x9212]
 mov dx,[0x9214]
 call linear
 mov bx,ax
 mov cx,dx
 pop dx
 pop ax
 cmp dx,cx
 jb .out
 ja .upper
 cmp ax,bx
 jb .out
.upper:
 push ax
 push dx
 mov ax,[0x920e]
 mov dx,[0x9210]
 call linear
 mov bx,ax
 mov cx,dx
 pop dx
 pop ax
 add ax,7
 adc dx,0
 cmp dx,cx
 ja .out
 jb .inside
 cmp ax,bx
 ja .out
.inside:
 sub ax,7
 sbb dx,0
 cmp dx,8
 jae .out
 cmp ax,0xfff9
 ja .out
 mov si,ax
 shl dx,12
 mov es,dx
 mov al,[es:si]
 and al,0xf8
 cmp al,0x98
 jne .out
 mov ax,di
 cmp al,[es:si+2]
 jne .out
 push es
 mov ax,0x6ff8
 mov es,ax
 mov bl,[es:0x3b]
 pop es
 cmp bl,[es:si+1]
 jne .out

 LOG_BEGIN 8
 mov si,[ss:bp+22]
 mov [bp+4],si
 mov ax,es
 mov [bp+6],ax
 mov ax,[es:si]
 mov [bp+8],ax
 mov ax,[es:si+2]
 mov [bp+10],ax
 mov [bp+2],al
 mov ax,[es:si+4]
 mov [bp+12],ax
 mov al,[es:si+6]
 mov [bp+14],al
 LOG_END
 LOG_BEGIN 3
 mov si,[ss:bp+22]
 mov al,[es:si+2]
 mov [bp+2],al
 mov al,[es:si+4]
 mov [bp+8],al
 mov ax,[es:si+5]
 mov [bp+9],ax
 LOG_END
 mov byte [cs:5],1
.out:
 pop es
 pop ds
 popa
 popf
 retf
