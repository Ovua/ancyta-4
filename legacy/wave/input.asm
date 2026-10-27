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
 cmp word [es:2],0x3034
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
 mov byte [es:6],0

 mov cx,[0x12bc]
 cmp cx,8
 jne .done
 mov bx,0x12c4
.token:
 jcxz .done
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
