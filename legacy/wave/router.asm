bits 16
cpu 8086
org 472
%include 'fx.inc'
push bx
push cx
push dx
push si
push di
push es
cmp word [bp+FID],-1
jne .already
cmp byte [0xa7ae],0
jne .busy
test byte [0xa7af],0x3f
jnz .busy
cmp byte [0x9757],0
jne .busy
call 0xcfc6:0x0d75
or ax,ax
jnz .busy
call 0xb99a:0x1728
or ax,ax
jnz .error
call 0x7400:0x0013
push ax
call 0xb99a:0x172b
pop ax
jmp .exit
.error:
mov [bp+FERROR],ax
jmp .exit
.busy:
mov ax,-5
jmp .error
.already:
xor ax,ax
.exit:
pop es
pop di
pop si
pop dx
pop cx
pop bx
retf
