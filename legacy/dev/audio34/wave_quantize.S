.include "stretch_state.inc"
.global _start
_start:
wave_quantize16:
pusha
push es
push ss
pop es
lea di,[bp-624]
mov ax,[bp-3310]
or ax,[bp-3308]
jnz wave_present
xor ax,ax
mov cx,240
cld
rep stosw
jmp wave_done
wave_present:
lea si,[bp-7940]
cmp word ptr [bp-3302],0
jne wave_peak
mov cx,480
wave_overview:
mov ax,ss:[si]
mov es:[di],ah
add si,2
inc di
loop wave_overview
jmp wave_done
wave_peak:
xor bx,bx
mov cx,480
wave_peak_loop:
mov ax,ss:[si]
add si,2
or ax,ax
jns wave_abs
neg ax
wave_abs:
cmp ax,bx
jbe wave_peak_next
mov bx,ax
wave_peak_next:
loop wave_peak_loop
or bx,bx
jnz wave_gain
mov bx,1
wave_gain:
lea si,[bp-7940]
mov cx,480
wave_scale_loop:
mov ax,ss:[si]
add si,2
push ax
or ax,ax
jns wave_scale_abs
neg ax
wave_scale_abs:
push cx
mov cx,127
mul cx
div bx
pop cx
pop dx
or dx,dx
jns wave_positive
neg ax
wave_positive:
mov es:[di],al
inc di
loop wave_scale_loop
wave_done:
pop es
popa
retf
