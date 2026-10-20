.intel_syntax noprefix
.code16
.arch i186
.section .text
.global _start
_start:
jmp f_run
f_fft:
push bp
mov bp,sp
sub sp,60
mov ax,0
mov dx,0
mov word ptr [bp-8],ax
mov word ptr [bp-6],dx
mov ax,1
mov dx,0
mov word ptr [bp-4],ax
mov word ptr [bp-2],dx
.L2:
mov ax,word ptr [bp-4]
mov dx,word ptr [bp-2]
push dx
push ax
mov ax,word ptr [bp+8]
mov dx,word ptr [bp+10]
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
mov ax,word ptr [bp+8]
mov dx,word ptr [bp+10]
sar dx,1
rcr ax,1
mov word ptr [bp-12],ax
mov word ptr [bp-10],dx
.L8:
mov ax,word ptr [bp-8]
mov dx,word ptr [bp-6]
push dx
push ax
mov ax,word ptr [bp-12]
mov dx,word ptr [bp-10]
pop bx
pop cx
and ax,bx
and dx,cx
or ax,dx
jz .L9
mov ax,word ptr [bp-8]
mov dx,word ptr [bp-6]
push dx
push ax
mov ax,word ptr [bp-12]
mov dx,word ptr [bp-10]
pop bx
pop cx
xor ax,bx
xor dx,cx
mov word ptr [bp-8],ax
mov word ptr [bp-6],dx
mov ax,word ptr [bp-12]
mov dx,word ptr [bp-10]
sar dx,1
rcr ax,1
mov word ptr [bp-12],ax
mov word ptr [bp-10],dx
.L10:
jmp .L8
.L9:
mov ax,word ptr [bp-8]
mov dx,word ptr [bp-6]
push dx
push ax
mov ax,word ptr [bp-12]
mov dx,word ptr [bp-10]
pop bx
pop cx
xor ax,bx
xor dx,cx
mov word ptr [bp-8],ax
mov word ptr [bp-6],dx
mov ax,word ptr [bp-4]
mov dx,word ptr [bp-2]
push dx
push ax
mov ax,word ptr [bp-8]
mov dx,word ptr [bp-6]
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
jz .L11
mov ax,word ptr [bp-4]
mov dx,word ptr [bp-2]
push dx
push ax
mov ax,word ptr [bp+4]
mov dx,word ptr [bp+6]
push dx
push ax
call f_rd
add sp,8
mov word ptr [bp-16],ax
mov word ptr [bp-14],dx
mov ax,word ptr [bp-8]
mov dx,word ptr [bp-6]
push dx
push ax
mov ax,word ptr [bp+4]
mov dx,word ptr [bp+6]
push dx
push ax
call f_rd
add sp,8
push dx
push ax
mov ax,word ptr [bp-4]
mov dx,word ptr [bp-2]
push dx
push ax
mov ax,word ptr [bp+4]
mov dx,word ptr [bp+6]
push dx
push ax
call f_wr
add sp,12
mov ax,word ptr [bp-16]
mov dx,word ptr [bp-14]
push dx
push ax
mov ax,word ptr [bp-8]
mov dx,word ptr [bp-6]
push dx
push ax
mov ax,word ptr [bp+4]
mov dx,word ptr [bp+6]
push dx
push ax
call f_wr
add sp,12
mov ax,word ptr [bp-4]
mov dx,word ptr [bp-2]
push dx
push ax
mov ax,4096
mov dx,0
pop bx
pop cx
add ax,bx
adc dx,cx
push dx
push ax
mov ax,word ptr [bp+4]
mov dx,word ptr [bp+6]
push dx
push ax
call f_rd
add sp,8
mov word ptr [bp-16],ax
mov word ptr [bp-14],dx
mov ax,word ptr [bp-8]
mov dx,word ptr [bp-6]
push dx
push ax
mov ax,4096
mov dx,0
pop bx
pop cx
add ax,bx
adc dx,cx
push dx
push ax
mov ax,word ptr [bp+4]
mov dx,word ptr [bp+6]
push dx
push ax
call f_rd
add sp,8
push dx
push ax
mov ax,word ptr [bp-4]
mov dx,word ptr [bp-2]
push dx
push ax
mov ax,4096
mov dx,0
pop bx
pop cx
add ax,bx
adc dx,cx
push dx
push ax
mov ax,word ptr [bp+4]
mov dx,word ptr [bp+6]
push dx
push ax
call f_wr
add sp,12
mov ax,word ptr [bp-16]
mov dx,word ptr [bp-14]
push dx
push ax
mov ax,word ptr [bp-8]
mov dx,word ptr [bp-6]
push dx
push ax
mov ax,4096
mov dx,0
pop bx
pop cx
add ax,bx
adc dx,cx
push dx
push ax
mov ax,word ptr [bp+4]
mov dx,word ptr [bp+6]
push dx
push ax
call f_wr
add sp,12
jmp .L12
.L11:
.L12:
.L4:
mov ax,word ptr [bp-4]
mov dx,word ptr [bp-2]
add word ptr [bp-4],1
adc word ptr [bp-2],0
jmp .L2
.L3:
mov ax,2
mov dx,0
mov word ptr [bp-20],ax
mov word ptr [bp-18],dx
.L16:
mov ax,word ptr [bp-20]
mov dx,word ptr [bp-18]
push dx
push ax
mov ax,word ptr [bp+8]
mov dx,word ptr [bp+10]
pop bx
pop cx
cmp cx,dx
jl .L19
jg .L20
cmp bx,ax
jbe .L19
jmp .L20
.L19:
mov ax,1
jmp .L21
.L20:
xor ax,ax
.L21:
xor dx,dx
or ax,dx
jz .L17
mov ax,word ptr [bp-20]
mov dx,word ptr [bp-18]
push dx
push ax
mov ax,2
mov dx,0
pop bx
pop cx
call __sdiv32
mov word ptr [bp-24],ax
mov word ptr [bp-22],dx
mov ax,0
mov dx,0
mov word ptr [bp-28],ax
mov word ptr [bp-26],dx
.L22:
mov ax,word ptr [bp-28]
mov dx,word ptr [bp-26]
push dx
push ax
mov ax,word ptr [bp-24]
mov dx,word ptr [bp-22]
pop bx
pop cx
cmp cx,dx
jl .L25
jg .L26
cmp bx,ax
jb .L25
jmp .L26
.L25:
mov ax,1
jmp .L27
.L26:
xor ax,ax
.L27:
xor dx,dx
or ax,dx
jz .L23
mov ax,word ptr [bp-28]
mov dx,word ptr [bp-26]
push dx
push ax
mov ax,0
mov dx,1
push dx
push ax
mov ax,word ptr [bp-20]
mov dx,word ptr [bp-18]
pop bx
pop cx
call __sdiv32
pop bx
pop cx
call __mul32
mov word ptr [bp-32],ax
mov word ptr [bp-30],dx
mov ax,word ptr [bp-32]
mov dx,word ptr [bp-30]
push dx
push ax
mov ax,16384
mov dx,0
pop bx
pop cx
add ax,bx
adc dx,cx
push dx
push ax
call f_sine
add sp,4
mov word ptr [bp-36],ax
mov word ptr [bp-34],dx
mov ax,word ptr [bp+12]
mov dx,word ptr [bp+14]
or ax,dx
jz .L28
mov ax,word ptr [bp-32]
mov dx,word ptr [bp-30]
jmp .L29
.L28:
mov ax,word ptr [bp-32]
mov dx,word ptr [bp-30]
neg ax
adc dx,0
neg dx
.L29:
push dx
push ax
call f_sine
add sp,4
mov word ptr [bp-40],ax
mov word ptr [bp-38],dx
mov ax,word ptr [bp-28]
mov dx,word ptr [bp-26]
mov word ptr [bp-4],ax
mov word ptr [bp-2],dx
.L30:
mov ax,word ptr [bp-4]
mov dx,word ptr [bp-2]
push dx
push ax
mov ax,word ptr [bp+8]
mov dx,word ptr [bp+10]
pop bx
pop cx
cmp cx,dx
jl .L33
jg .L34
cmp bx,ax
jb .L33
jmp .L34
.L33:
mov ax,1
jmp .L35
.L34:
xor ax,ax
.L35:
xor dx,dx
or ax,dx
jz .L31
mov ax,word ptr [bp-4]
mov dx,word ptr [bp-2]
push dx
push ax
mov ax,word ptr [bp-24]
mov dx,word ptr [bp-22]
pop bx
pop cx
add ax,bx
adc dx,cx
mov word ptr [bp-44],ax
mov word ptr [bp-42],dx
mov ax,word ptr [bp-36]
mov dx,word ptr [bp-34]
push dx
push ax
mov ax,word ptr [bp-44]
mov dx,word ptr [bp-42]
push dx
push ax
mov ax,word ptr [bp+4]
mov dx,word ptr [bp+6]
push dx
push ax
call f_rd
add sp,8
push dx
push ax
call f_qmul
add sp,8
push dx
push ax
mov ax,word ptr [bp-40]
mov dx,word ptr [bp-38]
push dx
push ax
mov ax,4096
mov dx,0
push dx
push ax
mov ax,word ptr [bp-44]
mov dx,word ptr [bp-42]
pop bx
pop cx
add ax,bx
adc dx,cx
push dx
push ax
mov ax,word ptr [bp+4]
mov dx,word ptr [bp+6]
push dx
push ax
call f_rd
add sp,8
push dx
push ax
call f_qmul
add sp,8
pop bx
pop cx
sub bx,ax
sbb cx,dx
mov ax,bx
mov dx,cx
mov word ptr [bp-48],ax
mov word ptr [bp-46],dx
mov ax,word ptr [bp-40]
mov dx,word ptr [bp-38]
push dx
push ax
mov ax,word ptr [bp-44]
mov dx,word ptr [bp-42]
push dx
push ax
mov ax,word ptr [bp+4]
mov dx,word ptr [bp+6]
push dx
push ax
call f_rd
add sp,8
push dx
push ax
call f_qmul
add sp,8
push dx
push ax
mov ax,word ptr [bp-36]
mov dx,word ptr [bp-34]
push dx
push ax
mov ax,4096
mov dx,0
push dx
push ax
mov ax,word ptr [bp-44]
mov dx,word ptr [bp-42]
pop bx
pop cx
add ax,bx
adc dx,cx
push dx
push ax
mov ax,word ptr [bp+4]
mov dx,word ptr [bp+6]
push dx
push ax
call f_rd
add sp,8
push dx
push ax
call f_qmul
add sp,8
pop bx
pop cx
add ax,bx
adc dx,cx
mov word ptr [bp-52],ax
mov word ptr [bp-50],dx
mov ax,word ptr [bp-4]
mov dx,word ptr [bp-2]
push dx
push ax
mov ax,word ptr [bp+4]
mov dx,word ptr [bp+6]
push dx
push ax
call f_rd
add sp,8
mov word ptr [bp-56],ax
mov word ptr [bp-54],dx
mov ax,4096
mov dx,0
push dx
push ax
mov ax,word ptr [bp-4]
mov dx,word ptr [bp-2]
pop bx
pop cx
add ax,bx
adc dx,cx
push dx
push ax
mov ax,word ptr [bp+4]
mov dx,word ptr [bp+6]
push dx
push ax
call f_rd
add sp,8
mov word ptr [bp-60],ax
mov word ptr [bp-58],dx
mov ax,word ptr [bp+12]
mov dx,word ptr [bp+14]
or ax,dx
jz .L36
mov ax,word ptr [bp-56]
mov dx,word ptr [bp-54]
push dx
push ax
mov ax,word ptr [bp-48]
mov dx,word ptr [bp-46]
pop bx
pop cx
add ax,bx
adc dx,cx
push dx
push ax
mov ax,word ptr [bp-4]
mov dx,word ptr [bp-2]
push dx
push ax
mov ax,word ptr [bp+4]
mov dx,word ptr [bp+6]
push dx
push ax
call f_wr
add sp,12
mov ax,word ptr [bp-60]
mov dx,word ptr [bp-58]
push dx
push ax
mov ax,word ptr [bp-52]
mov dx,word ptr [bp-50]
pop bx
pop cx
add ax,bx
adc dx,cx
push dx
push ax
mov ax,4096
mov dx,0
push dx
push ax
mov ax,word ptr [bp-4]
mov dx,word ptr [bp-2]
pop bx
pop cx
add ax,bx
adc dx,cx
push dx
push ax
mov ax,word ptr [bp+4]
mov dx,word ptr [bp+6]
push dx
push ax
call f_wr
add sp,12
mov ax,word ptr [bp-56]
mov dx,word ptr [bp-54]
push dx
push ax
mov ax,word ptr [bp-48]
mov dx,word ptr [bp-46]
pop bx
pop cx
sub bx,ax
sbb cx,dx
mov ax,bx
mov dx,cx
push dx
push ax
mov ax,word ptr [bp-44]
mov dx,word ptr [bp-42]
push dx
push ax
mov ax,word ptr [bp+4]
mov dx,word ptr [bp+6]
push dx
push ax
call f_wr
add sp,12
mov ax,word ptr [bp-60]
mov dx,word ptr [bp-58]
push dx
push ax
mov ax,word ptr [bp-52]
mov dx,word ptr [bp-50]
pop bx
pop cx
sub bx,ax
sbb cx,dx
mov ax,bx
mov dx,cx
push dx
push ax
mov ax,4096
mov dx,0
push dx
push ax
mov ax,word ptr [bp-44]
mov dx,word ptr [bp-42]
pop bx
pop cx
add ax,bx
adc dx,cx
push dx
push ax
mov ax,word ptr [bp+4]
mov dx,word ptr [bp+6]
push dx
push ax
call f_wr
add sp,12
jmp .L37
.L36:
mov ax,word ptr [bp-56]
mov dx,word ptr [bp-54]
push dx
push ax
mov ax,word ptr [bp-48]
mov dx,word ptr [bp-46]
pop bx
pop cx
add ax,bx
adc dx,cx
sar dx,1
rcr ax,1
push dx
push ax
mov ax,word ptr [bp-4]
mov dx,word ptr [bp-2]
push dx
push ax
mov ax,word ptr [bp+4]
mov dx,word ptr [bp+6]
push dx
push ax
call f_wr
add sp,12
mov ax,word ptr [bp-60]
mov dx,word ptr [bp-58]
push dx
push ax
mov ax,word ptr [bp-52]
mov dx,word ptr [bp-50]
pop bx
pop cx
add ax,bx
adc dx,cx
sar dx,1
rcr ax,1
push dx
push ax
mov ax,4096
mov dx,0
push dx
push ax
mov ax,word ptr [bp-4]
mov dx,word ptr [bp-2]
pop bx
pop cx
add ax,bx
adc dx,cx
push dx
push ax
mov ax,word ptr [bp+4]
mov dx,word ptr [bp+6]
push dx
push ax
call f_wr
add sp,12
mov ax,word ptr [bp-56]
mov dx,word ptr [bp-54]
push dx
push ax
mov ax,word ptr [bp-48]
mov dx,word ptr [bp-46]
pop bx
pop cx
sub bx,ax
sbb cx,dx
mov ax,bx
mov dx,cx
sar dx,1
rcr ax,1
push dx
push ax
mov ax,word ptr [bp-44]
mov dx,word ptr [bp-42]
push dx
push ax
mov ax,word ptr [bp+4]
mov dx,word ptr [bp+6]
push dx
push ax
call f_wr
add sp,12
mov ax,word ptr [bp-60]
mov dx,word ptr [bp-58]
push dx
push ax
mov ax,word ptr [bp-52]
mov dx,word ptr [bp-50]
pop bx
pop cx
sub bx,ax
sbb cx,dx
mov ax,bx
mov dx,cx
sar dx,1
rcr ax,1
push dx
push ax
mov ax,4096
mov dx,0
push dx
push ax
mov ax,word ptr [bp-44]
mov dx,word ptr [bp-42]
pop bx
pop cx
add ax,bx
adc dx,cx
push dx
push ax
mov ax,word ptr [bp+4]
mov dx,word ptr [bp+6]
push dx
push ax
call f_wr
add sp,12
.L37:
.L32:
mov ax,word ptr [bp-4]
mov dx,word ptr [bp-2]
push dx
push ax
mov ax,word ptr [bp-20]
mov dx,word ptr [bp-18]
pop bx
pop cx
add ax,bx
adc dx,cx
mov word ptr [bp-4],ax
mov word ptr [bp-2],dx
jmp .L30
.L31:
.L24:
mov ax,word ptr [bp-28]
mov dx,word ptr [bp-26]
add word ptr [bp-28],1
adc word ptr [bp-26],0
jmp .L22
.L23:
.L18:
mov ax,word ptr [bp-20]
mov dx,word ptr [bp-18]
push dx
push ax
mov ax,2
mov dx,0
pop bx
pop cx
call __mul32
mov word ptr [bp-20],ax
mov word ptr [bp-18],dx
jmp .L16
.L17:
mov ax,0
mov dx,0
jmp .L1
xor ax,ax
xor dx,dx
.L1:
mov sp,bp
pop bp
ret
