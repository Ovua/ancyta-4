.include "stretch_state.inc"
.global _start
_start:
stretch_read:
mov word ptr [bp-6994],-1
pusha
push es
mov [bp+SREADCOUNT],cx
mov [bp+SBUFPTR],si
push ss
pop es
lea di,[bp+si]
xor ax,ax
rep stosw
mov ax,[bp+SRPOS]
mov dx,[bp+SRPOS+2]
cmp dx,[bp+SEND+2]
jae stretch_read_check_end
jmp stretch_read_remaining
stretch_read_check_end:
ja stretch_read_done
cmp ax,[bp+SEND]
jae stretch_read_done
stretch_read_remaining:
mov cx,[bp+SEND]
mov bx,[bp+SEND+2]
sub cx,ax
sbb bx,dx
or bx,bx
jnz stretch_read_full
cmp cx,[bp+SREADCOUNT]
jbe stretch_read_count
stretch_read_full:
mov cx,[bp+SREADCOUNT]
stretch_read_count:
add ax,[bp+PINBASE]
adc dx,[bp+PINBASE+2]
cmp word ptr [bp+SCHAN],0
je stretch_read_dma
add ax,[bp+LEN]
adc dx,[bp+LEN+2]
stretch_read_dma:
push 1
push 0
push cx
push dx
push ax
push ss
mov ax,[bp+SBUFPTR]
add ax,bp
push ax
lcall 0xcf92,0x000c
add sp,14
stretch_read_done:
pop es
popa
ret
