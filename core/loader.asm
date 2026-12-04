bits 16
cpu 186
org 5
%macro COPY 5
mov ax,%1
mov ds,ax
%if %2
mov si,%2
%else
xor si,si
%endif
mov ax,%3
mov es,ax
%if %4
mov di,%4
%else
xor di,di
%endif
mov cx,%5
rep movsb
%endmacro
pushf
pusha
push ds
push es
cld
COPY 0xa800,0,0x06df,0,4083
COPY 0xa900,0,0x07df,0,7988
COPY 0xc000,0,0x09df,0,SONG_LEN
COPY 0xc400,0,0x11df,0,FX_LEN
COPY 0xc800,0,0x15df,0,X_LEN
COPY 0xc800,0x3c00,0x6c00,0,0x400
COPY 0xa800,0x3000,0x6c00,0x600,KP_LEN
pop es
pop ds
popa
popf
mov ax,0
mov ds,ax
jmp 0xfac0:0x94
