.intel_syntax noprefix
.code16
.arch i186
.section .text

__mul32:
 mov si,ax
 mov di,dx
 mov ax,bx
 mul di
 mov di,ax
 mov ax,si
 mul cx
 add di,ax
 mov ax,si
 mul bx
 add dx,di
 ret
__shl32:
 and ax,31
 mov si,ax
 mov ax,bx
 mov dx,cx
 or si,si
 jz 2f
1: shl ax,1
 rcl dx,1
 dec si
 jnz 1b
2: ret
__sar32:
 and ax,31
 mov si,ax
 mov ax,bx
 mov dx,cx
 or si,si
 jz 2f
1: sar dx,1
 rcr ax,1
 dec si
 jnz 1b
2: ret

__udiv32:
 or dx,dx
 jnz .div_long
 or ax,ax
 jz native_fault
 mov si,ax
 mov ax,cx
 xor dx,dx
 div si
 mov di,ax
 mov ax,bx
 div si
 mov bx,dx
 xor cx,cx
 mov dx,di
 ret
.div_long:
 push bp
 sub sp,4
 mov bp,sp
 mov [bp],ax
 mov [bp+2],dx
 mov ax,bx
 mov dx,cx
 xor bx,bx
 xor cx,cx
 mov si,32
.div_bit:
 shl ax,1
 rcl dx,1
 rcl bx,1
 rcl cx,1
 cmp cx,[bp+2]
 ja .div_sub
 jb .div_next
 cmp bx,[bp]
 jb .div_next
.div_sub:
 sub bx,[bp]
 sbb cx,[bp+2]
 or ax,1
.div_next:
 dec si
 jnz .div_bit
 add sp,4
 pop bp
 ret
__sdiv32:
 push bp
 xor bp,bp
 or cx,cx
 jns 1f
 or bp,1
 neg bx
 adc cx,0
 neg cx
1: or dx,dx
 jns 2f
 xor bp,1
 neg ax
 adc dx,0
 neg dx
2: call __udiv32
 test bp,1
 jz 3f
 neg ax
 adc dx,0
 neg dx
3: pop bp
 ret
__smod32:
 push bp
 xor bp,bp
 or cx,cx
 jns 1f
 mov bp,1
 neg bx
 adc cx,0
 neg cx
1: or dx,dx
 jns 2f
 neg ax
 adc dx,0
 neg dx
2: call __udiv32
 mov ax,bx
 mov dx,cx
 or bp,bp
 jz 3f
 neg ax
 adc dx,0
 neg dx
3: pop bp
 ret

f_rd:
 push bp
 mov bp,sp
 push es
 mov ax,[bp+4]
 cmp ax,4
 ja native_fault
 shl ax,12
 add ax,0x2000
 mov es,ax
 mov bx,[bp+8]
 cmp bx,16384
 jae native_fault
 shl bx,2
 mov ax,es:[bx]
 mov dx,es:[bx+2]
 pop es
 pop bp
 ret
f_wr:
 push bp
 mov bp,sp
 push es
 mov ax,[bp+4]
 cmp ax,4
 ja native_fault
 shl ax,12
 add ax,0x2000
 mov es,ax
 mov bx,[bp+8]
 cmp bx,16384
 jae native_fault
 shl bx,2
 mov ax,[bp+12]
 mov dx,[bp+14]
 mov es:[bx],ax
 mov es:[bx+2],dx
 pop es
 pop bp
 ret
native_fault:
 cli
 hlt
 jmp native_fault
f_cfg:
 push bp
 mov bp,sp
 mov bx,[bp+4]
 shl bx,2
 mov ax,[bx+0x40]
 mov dx,[bx+0x42]
 pop bp
 ret
