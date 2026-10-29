pad_parameters_entry:
 call 0xc887:0x09d5
 cmp al,0x79
 jne .done
 push es
 mov ax,CACHE_SEG
 mov es,ax
 cmp word [es:2],0x3035
 jne .fallback
 mov byte [es:8],1
 pop es
 push cs
 call entry
 push es
 mov dx,CACHE_SEG
 mov es,dx
 mov byte [es:8],0
 pop es
 cmp al,0x75
 je pad_parameters_entry
 retf
.fallback:
 pop es
 jmp pad_parameters_entry
.done:
 retf
pad_parameters_footer:
 SAVE
 mov si,pad_footer-$$
.next:
 mov bl,[cs:si]
 inc si
 or bl,bl
 jz .done
 mov ax,4
 int 0x43
 jmp .next
.done:
 RESTORE
 retf
pad_footer: db '<Play>    <Groups>',0

bank_poll:
 SAVE
 mov ax,[bp+PAGE]
 cmp ax,1
 je .active
 cmp ax,2
 jne .done
.active:
 xor ax,ax
 mov al,[0xd6a2]
 mov cl,4
 shr ax,cl
 and ax,3
 lea bx,[bp+C_BANK]
 cmp word [bp+PAGE],2
 jne .compare
 lea bx,[bp+G_BANK]
.compare:
 cmp [ss:bx],ax
 je .done
 mov [ss:bx],ax
 mov word [bp+DIGITS],0
 call redraw
.done:
 RESTORE
 ret

global_input_hook:
 push bp
 mov bp,sp
 push word [bp+6]
 push cs
 call global_input_native
 lea sp,[bp]
 pushf
 SAVE
 push ds
 cmp byte [bp+6],0x23
 je .stop
 cmp byte [bp+6],0x58
 jne .done
.stop:
 mov ax,0x8010
 mov ds,ax

 cmp byte [bp+6],0x58
 jne .all
 cmp byte [0xd7ca],5
 jne .all
 cmp byte [0xd0ac],1
 jne .all
 cmp byte [0x5640],0
 jne .all
 cmp byte [0xa7af],0
 jne .all
 cmp byte [0xa7ae],0
 jne .all
 cmp byte [0xa762],1
 je .done
.all:
 call 0xcfc6:0x0d93
.done:
 pop ds
 RESTORE
 popf
 pop bp
 retf
global_input_native:
 push bp
 mov bp,sp
 sub sp,16
 jmp 0xde5c:0x0014
editor_stop:
 push ax
 call 0xde5c:0x000e
 add sp,2
 cmp word [bp+PAGE],1
 jne .redraw
 mov word [bp+C_PREVIEW],0
 mov word [bp+C_RUN],0
.redraw:
 call redraw
 jmp input_wait

chop_effective_tune:
 mov al,[es:bx+0x12]
 cbw
 add ax,[bp+C_TUNE]
 cmp ax,120
 jle .low
 mov ax,120
.low:
 cmp ax,-120
 jge .done
 mov ax,-120
.done:
 ret

chop_duration:
 SAVE
 mov si,[bp+C_SELECTED]
 shl si,1
 shl si,1
 add si,bp
 mov ax,[ss:si+C_BOUND+4]
 mov dx,[ss:si+C_BOUND+6]
 sub ax,[ss:si+C_BOUND]
 sbb dx,[ss:si+C_BOUND+2]
 mov cx,10
 mov di,dx
 mul cx
 mov bx,dx
 push ax
 mov ax,di
 mul cx
 add bx,ax
 pop ax
 mov dx,bx
 mov cx,441
 call divide32
 mov dx,di
 xor si,si
.digit:
 mov cx,10
 call divide32
 push dx
 inc si
 mov dx,di
 mov cx,ax
 or cx,dx
 jnz .digit
 mov bx,162
 mov dx,1
.print:
 pop ax
 add al,'0'
 call character
 add bx,6
 dec si
 jnz .print
 mov si,ms_label-$$
 call text
 RESTORE
 ret
ms_label: db 'ms',0

editor_bank:
 push ax
 call 0xde5c:0x000e
 add sp,2
 call bank_poll
 jmp input_wait

record_input_gate:
 pushf
 push ax
 push es
 mov ax,CACHE_SEG
 mov es,ax
 cmp word [es:0],0x5756
 jne .native
 cmp word [es:2],0x3035
 jne .native
 cmp byte [es:6],1
 jne .native
 cmp byte [es:8],1
 je .native
 pop es
 pop ax
 popf
 retf
.native:
 pop es
 pop ax
 popf
 push bp
 mov bp,sp
 sub sp,8
 jmp 0xdd46:0x0011
