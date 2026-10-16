bits 16
cpu 186
org 0
jmp near saturation_block
jmp near gain_target

saturation_sample:
 push bx
 push cx
 push dx
 push di
 mov bx,ax
 xor bx,0x8000
 mov di,bx
 and di,31
 shr bx,4
 and bx,0xfffe
 mov cx,[si+bx]
 mov ax,[si+bx+2]
 sub ax,cx
 mul di
 shr ax,5
 shl dx,11
 or ax,dx
 add ax,cx
 pop di
 pop dx
 pop cx
 pop bx
 ret

saturation_block:
 cmp cx,256
 ja .bad
 cmp bx,0xfe00
 ja .bad
 cmp si,0xeffe
 ja .bad
 jcxz .done
.loop:
 mov ax,[bx]
 call saturation_sample
 mov [bx],ax
 add bx,2
 loop .loop
.done:
 clc
 retf
.bad:
 stc
 retf

gain_target:
 cmp bx,31
 ja .bad
 test ax,0x8000
 jnz .bad
 push dx
 push ax
 mov ax,bx
 or ax,0x400
 mov dx,0x60
 out dx,ax
 mov ax,cx
 mov dx,0x62
 out dx,ax
 pop ax
 or ax,0x8000
 mov dx,0x64
 out dx,ax
 pop dx
 clc
 retf
.bad:
 stc
 retf
