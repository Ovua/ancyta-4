.intel_syntax noprefix
.code16
.arch i186
.section .text
.global _start
_start:
jmp f_run
f_frame:
push bp
mov bp,sp
sub sp,32
mov ax,0
mov dx,0
push dx
push ax
call f_cfg
add sp,4
mov word ptr [bp-4],ax
mov word ptr [bp-2],dx
mov ax,word ptr [bp+16]
mov dx,word ptr [bp+18]
push dx
push ax
mov ax,word ptr [bp+20]
mov dx,word ptr [bp+22]
push dx
push ax
mov ax,2
mov dx,0
pop bx
pop cx
call __sdiv32
pop bx
pop cx
sub bx,ax
sbb cx,dx
mov ax,bx
mov dx,cx
mov word ptr [bp-8],ax
mov word ptr [bp-6],dx
mov ax,0
mov dx,0
mov word ptr [bp-28],ax
mov word ptr [bp-26],dx
.L2:
mov ax,word ptr [bp-28]
mov dx,word ptr [bp-26]
push dx
push ax
mov ax,word ptr [bp+20]
mov dx,word ptr [bp+22]
pop bx
pop cx
cmp cx,dx
jl .L5
jg .L6
cmp bx,ax
jb .L5
jmp .L6
.L5:
mov ax,1
jmp .L7
.L6:
xor ax,ax
.L7:
xor dx,dx
or ax,dx
jz .L3
mov ax,word ptr [bp-8]
mov dx,word ptr [bp-6]
mov word ptr [bp-12],ax
mov word ptr [bp-10],dx
mov ax,1
mov dx,0
mov word ptr [bp-16],ax
mov word ptr [bp-14],dx
.L8:
mov ax,word ptr [bp-12]
mov dx,word ptr [bp-10]
push dx
push ax
mov ax,0
mov dx,0
pop bx
pop cx
cmp cx,dx
jl .L13
jg .L14
cmp bx,ax
jb .L13
jmp .L14
.L13:
mov ax,1
jmp .L15
.L14:
xor ax,ax
.L15:
xor dx,dx
or ax,dx
jnz .L11
mov ax,word ptr [bp-12]
mov dx,word ptr [bp-10]
push dx
push ax
mov ax,word ptr [bp-4]
mov dx,word ptr [bp-2]
pop bx
pop cx
cmp cx,dx
jl .L17
jg .L16
cmp bx,ax
jae .L16
jmp .L17
.L16:
mov ax,1
jmp .L18
.L17:
xor ax,ax
.L18:
xor dx,dx
or ax,dx
jnz .L11
mov ax,0
jmp .L12
.L11:
mov ax,1
.L12:
xor dx,dx
or ax,dx
jz .L9
mov ax,word ptr [bp-12]
mov dx,word ptr [bp-10]
push dx
push ax
mov ax,0
mov dx,0
pop bx
pop cx
cmp cx,dx
jl .L21
jg .L22
cmp bx,ax
jb .L21
jmp .L22
.L21:
mov ax,1
jmp .L23
.L22:
xor ax,ax
.L23:
xor dx,dx
or ax,dx
jz .L19
mov ax,word ptr [bp-12]
mov dx,word ptr [bp-10]
neg ax
adc dx,0
neg dx
mov word ptr [bp-12],ax
mov word ptr [bp-10],dx
mov ax,word ptr [bp-16]
mov dx,word ptr [bp-14]
neg ax
adc dx,0
neg dx
mov word ptr [bp-16],ax
mov word ptr [bp-14],dx
jmp .L20
.L19:
.L20:
mov ax,word ptr [bp-12]
mov dx,word ptr [bp-10]
push dx
push ax
mov ax,word ptr [bp-4]
mov dx,word ptr [bp-2]
pop bx
pop cx
cmp cx,dx
jl .L27
jg .L26
cmp bx,ax
jae .L26
jmp .L27
.L26:
mov ax,1
jmp .L28
.L27:
xor ax,ax
.L28:
xor dx,dx
or ax,dx
jz .L24
mov ax,2
mov dx,0
push dx
push ax
mov ax,word ptr [bp-4]
mov dx,word ptr [bp-2]
push dx
push ax
mov ax,1
mov dx,0
pop bx
pop cx
sub bx,ax
sbb cx,dx
mov ax,bx
mov dx,cx
pop bx
pop cx
call __mul32
push dx
push ax
mov ax,word ptr [bp-12]
mov dx,word ptr [bp-10]
pop bx
pop cx
sub bx,ax
sbb cx,dx
mov ax,bx
mov dx,cx
mov word ptr [bp-12],ax
mov word ptr [bp-10],dx
mov ax,word ptr [bp-16]
mov dx,word ptr [bp-14]
neg ax
adc dx,0
neg dx
mov word ptr [bp-16],ax
mov word ptr [bp-14],dx
jmp .L25
.L24:
.L25:
.L10:
jmp .L8
.L9:
mov ax,word ptr [bp-16]
mov dx,word ptr [bp-14]
push dx
push ax
mov ax,0
mov dx,0
pop bx
pop cx
cmp cx,dx
jl .L32
jg .L31
cmp bx,ax
ja .L31
jmp .L32
.L31:
mov ax,1
jmp .L33
.L32:
xor ax,ax
.L33:
xor dx,dx
or ax,dx
jz .L29
mov ax,word ptr [bp-4]
mov dx,word ptr [bp-2]
push dx
push ax
mov ax,word ptr [bp-12]
mov dx,word ptr [bp-10]
pop bx
pop cx
sub bx,ax
sbb cx,dx
mov ax,bx
mov dx,cx
jmp .L30
.L29:
mov ax,word ptr [bp-12]
mov dx,word ptr [bp-10]
push dx
push ax
mov ax,1
mov dx,0
pop bx
pop cx
add ax,bx
adc dx,cx
.L30:
mov word ptr [bp-20],ax
mov word ptr [bp-18],dx
mov ax,word ptr [bp+20]
mov dx,word ptr [bp+22]
push dx
push ax
mov ax,word ptr [bp-28]
mov dx,word ptr [bp-26]
pop bx
pop cx
sub bx,ax
sbb cx,dx
mov ax,bx
mov dx,cx
mov word ptr [bp-24],ax
mov word ptr [bp-22],dx
mov ax,word ptr [bp-20]
mov dx,word ptr [bp-18]
push dx
push ax
mov ax,word ptr [bp-24]
mov dx,word ptr [bp-22]
pop bx
pop cx
cmp cx,dx
jl .L37
jg .L36
cmp bx,ax
ja .L36
jmp .L37
.L36:
mov ax,1
jmp .L38
.L37:
xor ax,ax
.L38:
xor dx,dx
or ax,dx
jz .L34
mov ax,word ptr [bp-24]
mov dx,word ptr [bp-22]
mov word ptr [bp-20],ax
mov word ptr [bp-18],dx
jmp .L35
.L34:
.L35:
mov ax,word ptr [bp-20]
mov dx,word ptr [bp-18]
push dx
push ax
mov ax,512
mov dx,0
pop bx
pop cx
cmp cx,dx
jl .L42
jg .L41
cmp bx,ax
ja .L41
jmp .L42
.L41:
mov ax,1
jmp .L43
.L42:
xor ax,ax
.L43:
xor dx,dx
or ax,dx
jz .L39
mov ax,512
mov dx,0
mov word ptr [bp-20],ax
mov word ptr [bp-18],dx
jmp .L40
.L39:
.L40:
mov ax,word ptr [bp-16]
mov dx,word ptr [bp-14]
push dx
push ax
mov ax,0
mov dx,0
pop bx
pop cx
cmp cx,dx
jl .L47
jg .L46
cmp bx,ax
ja .L46
jmp .L47
.L46:
mov ax,1
jmp .L48
.L47:
xor ax,ax
.L48:
xor dx,dx
or ax,dx
jz .L44
mov ax,word ptr [bp-12]
mov dx,word ptr [bp-10]
jmp .L45
.L44:
mov ax,word ptr [bp-12]
mov dx,word ptr [bp-10]
push dx
push ax
mov ax,word ptr [bp-20]
mov dx,word ptr [bp-18]
pop bx
pop cx
sub bx,ax
sbb cx,dx
mov ax,bx
mov dx,cx
push dx
push ax
mov ax,1
mov dx,0
pop bx
pop cx
add ax,bx
adc dx,cx
.L45:
mov word ptr [bp-32],ax
mov word ptr [bp-30],dx
mov ax,3584
mov dx,0
push dx
push ax
mov ax,word ptr [bp-20]
mov dx,word ptr [bp-18]
push dx
push ax
mov ax,word ptr [bp-32]
mov dx,word ptr [bp-30]
push dx
push ax
mov ax,word ptr [bp+12]
mov dx,word ptr [bp+14]
push dx
push ax
mov ax,word ptr [bp+4]
mov dx,word ptr [bp+6]
push dx
push ax
call f_load
add sp,20
push dx
push ax
mov ax,0
mov dx,0
pop bx
pop cx
cmp cx,dx
jl .L51
jg .L52
cmp bx,ax
jb .L51
jmp .L52
.L51:
mov ax,1
jmp .L53
.L52:
xor ax,ax
.L53:
xor dx,dx
or ax,dx
jz .L49
mov ax,31
mov dx,0
neg ax
adc dx,0
neg dx
push dx
push ax
mov ax,1041
mov dx,0
push dx
push ax
mov ax,0
mov dx,0
push dx
push ax
call f_wr
add sp,12
mov ax,31
mov dx,0
neg ax
adc dx,0
neg dx
jmp .L1
jmp .L50
.L49:
.L50:
mov ax,word ptr [bp+20]
mov dx,word ptr [bp+22]
push dx
push ax
mov ax,word ptr [bp-16]
mov dx,word ptr [bp-14]
push dx
push ax
mov ax,word ptr [bp-20]
mov dx,word ptr [bp-18]
push dx
push ax
mov ax,word ptr [bp-16]
mov dx,word ptr [bp-14]
push dx
push ax
mov ax,0
mov dx,0
pop bx
pop cx
cmp cx,dx
jl .L57
jg .L56
cmp bx,ax
ja .L56
jmp .L57
.L56:
mov ax,1
jmp .L58
.L57:
xor ax,ax
.L58:
xor dx,dx
or ax,dx
jz .L54
mov ax,3584
mov dx,0
jmp .L55
.L54:
mov ax,3584
mov dx,0
push dx
push ax
mov ax,word ptr [bp-20]
mov dx,word ptr [bp-18]
pop bx
pop cx
add ax,bx
adc dx,cx
push dx
push ax
mov ax,1
mov dx,0
pop bx
pop cx
sub bx,ax
sbb cx,dx
mov ax,bx
mov dx,cx
.L55:
push dx
push ax
mov ax,word ptr [bp-28]
mov dx,word ptr [bp-26]
push dx
push ax
mov ax,word ptr [bp+8]
mov dx,word ptr [bp+10]
push dx
push ax
call f_window_block
add sp,24
mov ax,word ptr [bp-8]
mov dx,word ptr [bp-6]
push dx
push ax
mov ax,word ptr [bp-20]
mov dx,word ptr [bp-18]
pop bx
pop cx
add ax,bx
adc dx,cx
mov word ptr [bp-8],ax
mov word ptr [bp-6],dx
mov ax,word ptr [bp-28]
mov dx,word ptr [bp-26]
push dx
push ax
mov ax,word ptr [bp-20]
mov dx,word ptr [bp-18]
pop bx
pop cx
add ax,bx
adc dx,cx
mov word ptr [bp-28],ax
mov word ptr [bp-26],dx
.L4:
jmp .L2
.L3:
mov ax,0
mov dx,0
push dx
push ax
mov ax,word ptr [bp+20]
mov dx,word ptr [bp+22]
push dx
push ax
mov ax,word ptr [bp+8]
mov dx,word ptr [bp+10]
push dx
push ax
call f_fft
add sp,12
mov ax,0
mov dx,0
jmp .L1
xor ax,ax
xor dx,dx
.L1:
mov sp,bp
pop bp
ret
