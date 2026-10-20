.intel_syntax noprefix
.code16
.arch i186
.section .text

window_ptr:
 cmp ax,512
 je 1f
 cmp ax,2048
 je 2f
 cmp ax,4096
 jne native_fault
 mov bx,offset window4096
 ret
1: mov bx,offset window512
 ret
2: mov bx,offset window2048
 ret
f_hann:
 push bp
 mov bp,sp
 mov ax,[bp+8]
 call window_ptr
 mov si,[bp+4]
 shl si,1
 mov ax,cs:[bx+si]
 xor dx,dx
 pop bp
 ret
f_clear_accum:
 push es
 mov ax,0x6000
 mov es,ax
 xor di,di
 mov cx,24576
 xor ax,ax
 cld
 rep stosw
 xor dx,dx
 pop es
 ret
f_window_block:
 push bp
 mov bp,sp
 sub sp,48
 push es
 mov ax,[bp+4]
 shl ax,12
 add ax,0x2000
 mov es,ax
 mov ax,[bp+24]
 call window_ptr
 mov [bp-8],bx
 mov ax,[bp+16]
 mov [bp-2],ax
 mov ax,[bp+20]
 shl ax,2
 mov [bp-4],ax
 mov si,[bp+12]
 shl si,2
 mov di,[bp+8]
 shl di,2
.Wblock:
 mov bx,di
 shr bx,1
 add bx,[bp-8]
 mov cx,cs:[bx]

 mov ax,[si+1]
 imul cx
 test dx,dx
 jns .Wpcm_positive
 add ax,127
 adc dx,0
.Wpcm_positive:
 mov bx,dx
 shr ax,7
 shl bx,9
 or ax,bx
 sar dx,7
 mov es:[di],ax
 mov es:[di+2],dx
 mov word ptr es:[di+0x4000],0
 mov word ptr es:[di+0x4002],0
 add si,[bp-4]
 add di,4
 dec word ptr [bp-2]
 jnz .Wblock
 pop es
 mov sp,bp
 pop bp
 xor ax,ax
 xor dx,dx
 ret
f_add_fft:
 push bp
 mov bp,sp
 sub sp,48
 push ds
 push es
 push 0
 push 1
 push word ptr [bp+18]
 push word ptr [bp+16]
 push word ptr [bp+6]
 push word ptr [bp+4]
 call f_fft
 add sp,12
 mov ax,[bp+4]
 shl ax,12
 add ax,0x2000
 mov es,ax
 mov ax,[bp+16]
 mov [bp-2],ax
 call window_ptr
 mov [bp-8],bx
 mov ax,[bp+8]
 shl ax,14
 mov [bp-4],ax
 mov ax,0x6000
 mov ds,ax
 xor si,si
 mov di,[bp+12]
 and di,4095
 shl di,2
.Wadd:
 mov bx,si
 shr bx,1
 add bx,[bp-8]
 mov cx,cs:[bx]
 mov [bp-10],cx
 mov ax,es:[si]
 mov dx,es:[si+2]
 call qmul_reg
 mov bx,[bp-4]
 add [bx+di],ax
 adc [bx+di+2],dx
 or bx,bx
 jnz .Wnext
 mov ax,[bp-10]
 mul ax
 shl ax,1
 rcl dx,1
 mov ax,dx
 add [di+0x8000],ax
 adc word ptr [di+0x8002],0
.Wnext:
 add si,4
 add di,4
 and di,0x3fff
 dec word ptr [bp-2]
 jnz .Wadd
 pop es
 pop ds
 mov sp,bp
 pop bp
 xor ax,ax
 xor dx,dx
 ret
