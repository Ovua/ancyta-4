.intel_syntax noprefix
.code16
.arch i186
.section .text

f_fftcache:
 push bp
 mov bp,sp
 sub sp,8
 push ds
 push es
 mov ax,[bp+4]
 and ax,3
 mov bx,[bp+8]
 shl bx,2
 add ax,bx
 shl ax,13
 mov ss:[bp-2],ax
 cmp word ptr [bp+12],0
 jne .FCrestore
 mov ax,0x3000
 mov ds,ax
 mov ax,0x5000
 mov es,ax
 xor si,si
 mov di,ss:[bp-2]
 mov cx,2048
 cld
 rep movsw
 mov si,0x4000
 mov cx,2048
 rep movsw
 mov bx,ss:[bp-2]
 mov ax,[4096]
 mov dx,[4098]
 mov es:[bx+4096],ax
 mov es:[bx+4098],dx
 jmp .FCdone
.FCrestore:
 mov ax,0x5000
 mov ds,ax
 mov ax,0x3000
 mov es,ax
 mov si,ss:[bp-2]
 xor di,di
 mov cx,2048
 cld
 rep movsw
 mov di,0x4000
 mov cx,2048
 rep movsw
 mov ax,es:[0x4000]
 mov dx,es:[0x4002]
 mov es:[4096],ax
 mov es:[4098],dx
 xor ax,ax
 mov es:[0x4000],ax
 mov es:[0x4002],ax
 mov es:[0x5000],ax
 mov es:[0x5002],ax
 mov ax,0x3000
 mov ds,ax
 mov si,4
 mov di,8188
 mov cx,1023
.FCmirror:
 mov ax,[si]
 mov dx,[si+2]
 mov [di],ax
 mov [di+2],dx
 mov ax,[si+0x4000]
 mov dx,[si+0x4002]
 neg ax
 adc dx,0
 neg dx
 mov [di+0x4000],ax
 mov [di+0x4002],dx
 add si,4
 sub di,4
 loop .FCmirror
.FCdone:
 pop es
 pop ds
 mov sp,bp
 pop bp
 xor ax,ax
 xor dx,dx
 ret
