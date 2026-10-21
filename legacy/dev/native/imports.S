.include "stub_symbols.inc"
.macro IOENTRY name,req
f_\name:
 push bp
 mov bp,sp
 mov word ptr [0x100],\req
 mov si,4
 mov di,0x102
 mov cx,10
1: mov ax,ss:[bp+si]
 mov [di],ax
 add si,2
 add di,2
 loop 1b
 lcall 0xb99a,ST_engine_gate
 pop bp
 ret
.endm
IOENTRY load,1
IOENTRY store,2
IOENTRY block_read,4
IOENTRY store_raw,5
f_poll:
 push bp
 mov bp,sp
 mov ax,[bp+4]
 mov bx,[0x54]
 add bx,1
 cmp ax,bx
 jae .poll_real
 xor ax,ax
 xor dx,dx
 pop bp
 ret
.poll_real:
 mov [0x54],ax
 mov word ptr [0x100],3
 mov ax,[bp+4]
 mov dx,[bp+6]
 mov [0x102],ax
 mov [0x104],dx
 lcall 0xb99a,ST_engine_gate
 pop bp
 ret
finish_core:
 mov [0x118],ax
 mov [0x11a],dx
 mov word ptr [0x100],9
 lcall 0xb99a,ST_engine_gate
 jmp native_fault
