bits 16
cpu 186
org 5
pushf
pusha
push ds
push es
cld
mov ax,0xa800
mov ds,ax
xor si,si
mov ax,0x06df
mov es,ax
xor di,di
mov cx,4083
rep movsb
mov ax,0xa900
mov ds,ax
xor si,si
mov ax,0x07df
mov es,ax
xor di,di
mov cx,7988
rep movsb
mov ax,0xc000
mov ds,ax
xor si,si
mov ax,0x09df
mov es,ax
xor di,di
mov cx,SONG_LEN
rep movsb
mov ax,0xc400
mov ds,ax
xor si,si
mov ax,0x11df
mov es,ax
xor di,di
mov cx,FX_LEN
rep movsb
mov dx,0xff62
mov ax,0x24
out dx,ax
xor si,si
mov ax,0x15df
mov es,ax
xor di,di
mov cx,X_LEN
rep movsb
mov ax,0x23
out dx,ax
pop es
pop ds
popa
popf
mov ax,0
mov ds,ax
jmp 0xfac0:0x94
