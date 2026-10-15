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
%macro LOG_END 0
 call queue_record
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
new_note_hook:
 LOG_BEGIN 1
 mov [bp+2],bl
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
 LOG_END
 mov al,[bx+0xa1d4]
 and al,7
 jmp 0xdbe6:0x0084
old_note_hook:
 pushf
 cmp byte [0xa75d],0
 jne .skip
 cmp byte [0x9208],0
 jne .skip
 popf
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
 cmp byte [0xa75d],0
 jmp 0xdc85:0x0009
.skip:
 popf
 cmp byte [0xa75d],0
 jmp 0xdc85:0x0009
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
 LOG_END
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
 LOG_END
 mov byte [0x98e2],1
 jmp 0xdbe6:0x01f2
copy_old_hook:
 LOG_BEGIN 5
 mov [bp+2],bl
 DESTINATION
 LOG_END
 mov al,[bx+0x9f54]
 and al,7
 jmp 0xdbe6:0x0185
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
 LOG_BEGIN 6
 DESTINATION
 mov ax,[0x76f8]
 mov [bp+8],ax
 mov ax,[0x76fa]
 mov [bp+10],ax
 LOG_END
 jmp 0xdde9:0x0006
.skip:
 popf
 jmp 0xdde9:0x0006
move_hook:
 push bp
 mov bp,sp
 sub sp,4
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
 jmp 0xd967:0x0007

queue_record:
 pusha
 push ds
 push es
 xor ax,ax
 mov es,ax
 les di,[es:0x10c]
 cmp word [es:di+3],MODSEG
 jne .done
 cmp word [es:di+5],0x414d
 jne .done
 mov ax,1
 xchg ax,[es:di+4210]
 or ax,ax
 jnz .collision
 mov bx,[es:di+QHEAD]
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
 mov word [es:di+4210],0
 jmp .done
.full:
 mov word [es:di+4210],0
.collision:
 mov word [es:di+QOVER],1
.done:
 pop es
 pop ds
 popa
 ret
