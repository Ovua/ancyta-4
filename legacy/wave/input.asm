wheel_hook:
 mov cl,'+'
 or al,al
 jz .wheel
 mov cl,'-'
 cmp al,0x7f
 je .wheel
 jmp 0xd547:0x048c
.wheel:
 pushf
 push ax
 push es
 mov ax,CACHE_SEG
 mov es,ax
 cmp word [es:0],0x5756
 jne .done
 cmp word [es:2],0x3035
 jne .done
 cmp byte [es:6],1
 jne .done
 mov cl,0xf1
 or al,al

 push bp
 mov bp,sp
 cmp byte [ss:bp+4],0
 je .plus
 inc cl
.plus:
 pop bp
.done:
 pop es
 pop ax
 popf
 jmp 0xd547:0x047e

wheel_enable:
 push ax
 push es
 mov ax,CACHE_SEG
 mov es,ax
 mov byte [es:6],1
 pop es
 pop ax
 ret

wheel_disable:
 pushf
 cli
 SAVE
 mov ax,CACHE_SEG
 mov es,ax
 mov word [es:6],0

 mov cx,[0x12bc]
 cmp cx,8
 jne .done
 mov bx,0x12c4
.token:
 jcxz .done
 cmp byte [bx],0xf3
 jne .wheel_token
 mov byte [bx],'D'
.wheel_token:
 cmp byte [bx],0xf1
 jne .minus
 mov byte [bx],'+'
.minus:
 cmp byte [bx],0xf2
 jne .next
 mov byte [bx],'-'
.next:
 inc bx
 loop .token
.done:
 RESTORE
 popf
 ret

pad_gate_hook:
 cmp word [bp+12],1
 jne .native
 push ax
 push es
 mov ax,CACHE_SEG
 mov es,ax
 cmp word [es:0],0x5756
 jne .pass
 cmp word [es:2],0x3035
 jne .pass
 cmp word [es:6],0x0101
 jne .pass
 pop es
 pop ax
 jmp 0xdc2d:0x0026
.pass:
 pop es
 pop ax
.native:
 cmp byte [0xa7b4],0
 jmp 0xdc2d:0x0012
pad_gate_on:
 push ax
 push es
 mov ax,CACHE_SEG
 mov es,ax
 mov byte [es:7],1
 pop es
 pop ax
 ret
pad_gate_off:
 push ax
 push es
 mov ax,CACHE_SEG
 mov es,ax
 mov byte [es:7],0
 pop es
 pop ax
 ret

pad_notification_hook:
 mov cl,'D'
 pushf
 push ax
 push es
 push si
 cmp word [bp+4],0xdc2d
 jne .queue
 mov si,[bp]
 cmp word [ss:si+12],1
 jne .queue
 mov ax,CACHE_SEG
 mov es,ax
 cmp word [es:0],0x5756
 jne .queue
 cmp word [es:2],0x3035
 jne .queue
 cmp byte [es:6],1
 jne .queue
 mov al,[0xd6ad]
 mov [es:10],al
 mov cl,0xf3
.queue:
 pop si
 pop es
 pop ax
 popf
 call 0xda09:0x0000
 jmp 0xd6d4:0x003c
