.intel_syntax noprefix
.code16
.arch i186
.section .text

.macro RQ16
 imul cx
 test dx,dx
 jns .RQpositive\@
 add ax,32767
 adc dx,0
.RQpositive\@:
 shl ax,1
 rcl dx,1
.endm
.macro RNSTORE index,offset
 cmp word ptr [bp-4],0
 jne .RNwrite\@
 sar ax,1
.RNwrite\@:
 cwd
 mov es:[\index+\offset],ax
 mov es:[\index+\offset+2],dx
.endm

f_fft:
 push bp
 mov bp,sp
 sub sp,80
 push es
 mov ax,[bp+4]
 shl ax,12
 add ax,0x2000
 mov es,ax
 mov ax,[bp+8]
 mov [bp-64],ax
 shl ax,1
 mov [bp-2],ax
 mov ax,[bp+12]
 mov [bp-4],ax
 cmp ax,0
 jne .Rpost_init
 cmp word ptr [0x1d0],1
 jne .Rnotpacked
 mov word ptr [0x1d0],0
 call .Rcallcomplex
 jmp .Rpost_init
.Rnotpacked:

 xor si,si
 xor di,di
.Rpack:
 mov ax,es:[si]
 mov dx,es:[si+2]
 mov bx,es:[si+4]
 mov cx,es:[si+6]
 mov es:[di],ax
 mov es:[di+2],dx
 mov es:[di+0x4000],bx
 mov es:[di+0x4002],cx
 add si,8
 add di,4
 cmp di,[bp-2]
 jb .Rpack
 call .Rcallcomplex
.Rpost_init:

 mov ax,es:[0]
 mov dx,es:[2]
 cmp word ptr [bp-4],0
 jne 1f
 mov bx,es:[0x4000]
 mov cx,es:[0x4002]
 jmp 2f
1: mov si,[bp-2]
 mov bx,es:[si]
 mov cx,es:[si+2]
2: mov si,ax
 mov di,dx
 add ax,bx
 adc dx,cx
 sar dx,1
 rcr ax,1
 mov es:[0],ax
 mov es:[2],dx
 sub si,bx
 sbb di,cx
 sar di,1
 rcr si,1
 cmp word ptr [bp-4],0
 jne 3f
 mov bx,[bp-2]
 mov es:[bx],si
 mov es:[bx+2],di
 mov word ptr es:[0x4000],0
 mov word ptr es:[0x4002],0
 mov word ptr es:[bx+0x4000],0
 mov word ptr es:[bx+0x4002],0
 jmp 4f
3: mov es:[0x4000],si
 mov es:[0x4002],di
4: mov si,4
 mov ax,8192
 xor dx,dx
 div word ptr [bp-64]
 mov [bp-68],ax
 mov [bp-66],ax
.Rpair:
 mov di,[bp-2]
 sub di,si
 mov ax,es:[si+0]
 mov dx,es:[si+2]
 add ax,8192
 adc dx,0
 test dx,dx
 jnz .Rwide_pair
 cmp ax,16383
 ja .Rwide_pair
 mov ax,es:[di+0]
 mov dx,es:[di+2]
 add ax,8192
 adc dx,0
 test dx,dx
 jnz .Rwide_pair
 cmp ax,16383
 ja .Rwide_pair
 mov ax,es:[si+16384]
 mov dx,es:[si+16386]
 add ax,8192
 adc dx,0
 test dx,dx
 jnz .Rwide_pair
 cmp ax,16383
 ja .Rwide_pair
 mov ax,es:[di+16384]
 mov dx,es:[di+16386]
 add ax,8192
 adc dx,0
 test dx,dx
 jnz .Rwide_pair
 cmp ax,16383
 ja .Rwide_pair

 mov ax,es:[si]
 mov bx,es:[di]
 mov dx,ax
 add ax,bx
 sub dx,bx
 sar ax,1
 sar dx,1
 mov [bp-20],ax
 mov [bp-28],dx
 mov ax,es:[si+0x4000]
 mov bx,es:[di+0x4000]
 mov dx,ax
 sub ax,bx
 add dx,bx
 sar ax,1
 sar dx,1
 mov [bp-24],ax
 mov [bp-32],dx
 mov bx,[bp-66]
 mov ax,cs:[fft_cos+bx]
 mov [bp-34],ax
 mov ax,cs:[fft_sin+bx]
 mov [bp-36],ax
 mov ax,[bp-32]
 mov cx,[bp-34]
 RQ16
 cmp word ptr [bp-4],0
 je .RN1
 neg dx
.RN1:
 mov [bp-56],dx
 mov ax,[bp-28]
 mov cx,[bp-36]
 RQ16
 sub [bp-56],dx
 mov ax,[bp-28]
 mov cx,[bp-34]
 RQ16
 cmp word ptr [bp-4],0
 jne .RN2
 neg dx
.RN2:
 mov [bp-60],dx
 mov ax,[bp-32]
 mov cx,[bp-36]
 RQ16
 sub [bp-60],dx
 mov ax,[bp-20]
 add ax,[bp-56]
 RNSTORE si,0
 mov ax,[bp-24]
 add ax,[bp-60]
 RNSTORE si,0x4000
 mov ax,[bp-20]
 sub ax,[bp-56]
 RNSTORE di,0
 mov ax,[bp-60]
 sub ax,[bp-24]
 RNSTORE di,0x4000
 jmp .Radvance
.Rwide_pair:
 mov ax,es:[si]
 mov dx,es:[si+2]
 mov bx,es:[di]
 mov cx,es:[di+2]
 push ax
 push dx
 add ax,bx
 adc dx,cx
 sar dx,1
 rcr ax,1
 mov [bp-20],ax
 mov [bp-18],dx
 pop dx
 pop ax
 sub ax,bx
 sbb dx,cx
 sar dx,1
 rcr ax,1
 mov [bp-28],ax
 mov [bp-26],dx
 mov ax,es:[si+0x4000]
 mov dx,es:[si+0x4002]
 mov bx,es:[di+0x4000]
 mov cx,es:[di+0x4002]
 push ax
 push dx
 sub ax,bx
 sbb dx,cx
 sar dx,1
 rcr ax,1
 mov [bp-24],ax
 mov [bp-22],dx
 pop dx
 pop ax
 add ax,bx
 adc dx,cx
 sar dx,1
 rcr ax,1
 mov [bp-32],ax
 mov [bp-30],dx
 mov bx,[bp-66]
 mov ax,cs:[fft_cos+bx]
 mov [bp-34],ax
 mov ax,cs:[fft_sin+bx]
 mov [bp-36],ax
 mov ax,[bp-32]
 mov dx,[bp-30]
 mov cx,[bp-34]
 QMUL_FAST
 cmp word ptr [bp-4],0
 je 5f
 neg ax
 adc dx,0
 neg dx
5: mov [bp-56],ax
 mov [bp-54],dx
 mov ax,[bp-28]
 mov dx,[bp-26]
 mov cx,[bp-36]
 QMUL_FAST
 sub [bp-56],ax
 sbb [bp-54],dx
 mov ax,[bp-28]
 mov dx,[bp-26]
 mov cx,[bp-34]
 QMUL_FAST
 cmp word ptr [bp-4],0
 jne 6f
 neg ax
 adc dx,0
 neg dx
6: mov [bp-60],ax
 mov [bp-58],dx
 mov ax,[bp-32]
 mov dx,[bp-30]
 mov cx,[bp-36]
 QMUL_FAST
 sub [bp-60],ax
 sbb [bp-58],dx

 mov ax,[bp-20]
 mov dx,[bp-18]
 add ax,[bp-56]
 adc dx,[bp-54]
 cmp word ptr [bp-4],0
 jne 99f
 sar dx,1
 rcr ax,1
99:
 mov es:[si],ax
 mov es:[si+2],dx
 mov ax,[bp-24]
 mov dx,[bp-22]
 add ax,[bp-60]
 adc dx,[bp-58]
 cmp word ptr [bp-4],0
 jne 99f
 sar dx,1
 rcr ax,1
99:
 mov es:[si+0x4000],ax
 mov es:[si+0x4002],dx
 mov ax,[bp-20]
 mov dx,[bp-18]
 sub ax,[bp-56]
 sbb dx,[bp-54]
 cmp word ptr [bp-4],0
 jne 99f
 sar dx,1
 rcr ax,1
99:
 mov es:[di],ax
 mov es:[di+2],dx
 mov ax,[bp-60]
 mov dx,[bp-58]
 sub ax,[bp-24]
 sbb dx,[bp-22]
 cmp word ptr [bp-4],0
 jne 99f
 sar dx,1
 rcr ax,1
99:
 mov es:[di+0x4000],ax
 mov es:[di+0x4002],dx
.Radvance:
 add si,4
 mov ax,[bp-68]
 add [bp-66],ax
 mov ax,[bp-2]
 shr ax,1
 cmp si,ax
 jbe .Rpair
 cmp word ptr [bp-4],0
 jne .Rinverse

 jmp .Rdone
.Rinverse:
 call .Rcallcomplex
 cmp word ptr [0x1c2],1
 je .Rdone
 mov si,[bp-2]
 sub si,4
 mov di,[bp-2]
 shl di,1
 sub di,8
.Runpack:
 mov ax,es:[si]
 mov dx,es:[si+2]
 shl ax,1
 rcl dx,1
 mov es:[di],ax
 mov es:[di+2],dx
 mov ax,es:[si+0x4000]
 mov dx,es:[si+0x4002]
 shl ax,1
 rcl dx,1
 mov es:[di+4],ax
 mov es:[di+6],dx
 sub di,8
 sub si,4
 jnc .Runpack
.Rdone:
 pop es
 mov sp,bp
 pop bp
 xor ax,ax
 xor dx,dx
 ret
.Rnormalize:
 cmp word ptr [bp-4],0
 jne 1f
 sar dx,1
 rcr ax,1
1: ret
.Rcallcomplex:
 push 0
 push word ptr [bp-4]
 push 0
 mov ax,[bp-64]
 shr ax,1
 push ax
 push 0
 push word ptr [bp+4]
 call f_cfft
 add sp,12
 ret
