.intel_syntax noprefix
.code16
.arch i186
.section .text

f_fft:
 push bp
 mov bp,sp
 sub sp,48
 push es
 mov ax,[bp+4]
 shl ax,12
 add ax,0x2000
 mov es,ax
 mov ax,[bp+8]
 shl ax,2
 mov [bp-2],ax
 mov ax,[bp+12]
 mov [bp-4],ax
 mov si,4
 xor di,di
.Frev:
 mov bx,[bp-2]
 shr bx,1
.Frevbit:
 test di,bx
 jz .Frevdone
 xor di,bx
 shr bx,1
 jmp .Frevbit
.Frevdone:
 xor di,bx
 cmp si,di
 jae .Frevnext
 mov ax,es:[si]
 xchg ax,es:[di]
 mov es:[si],ax
 mov ax,es:[si+2]
 xchg ax,es:[di+2]
 mov es:[si+2],ax
 mov ax,es:[si+0x4000]
 xchg ax,es:[di+0x4000]
 mov es:[si+0x4000],ax
 mov ax,es:[si+0x4002]
 xchg ax,es:[di+0x4002]
 mov es:[si+0x4002],ax
.Frevnext:
 add si,4
 cmp si,[bp-2]
 jb .Frev
 mov word ptr [bp-6],8
 mov word ptr [bp-14],32768
.Fstage:
 mov ax,[bp-6]
 shr ax,1
 mov [bp-8],ax
 mov word ptr [bp-10],0
 mov word ptr [bp-12],0
.Ftwiddle:
 mov ax,[bp-12]
 add ax,16384
 call sine_reg
 mov [bp-16],ax
 mov ax,[bp-12]
 cmp word ptr [bp-4],0
 jne .Fsin
 neg ax
.Fsin:
 call sine_reg
 mov [bp-18],ax
 mov si,[bp-10]
.Fbutterfly:
 mov di,si
 add di,[bp-8]
 mov ax,es:[di]
 mov dx,es:[di+2]
 mov cx,[bp-16]
 call qmul_reg
 mov [bp-24],ax
 mov [bp-22],dx
 mov ax,es:[di+0x4000]
 mov dx,es:[di+0x4002]
 mov cx,[bp-18]
 call qmul_reg
 sub [bp-24],ax
 sbb [bp-22],dx
 mov ax,es:[di]
 mov dx,es:[di+2]
 mov cx,[bp-18]
 call qmul_reg
 mov [bp-28],ax
 mov [bp-26],dx
 mov ax,es:[di+0x4000]
 mov dx,es:[di+0x4002]
 mov cx,[bp-16]
 call qmul_reg
 add [bp-28],ax
 adc [bp-26],dx
 mov ax,es:[si]
 mov dx,es:[si+2]
 push ax
 push dx
 add ax,[bp-24]
 adc dx,[bp-22]
 cmp word ptr [bp-4],0
 jne .Fsr
 sar dx,1
 rcr ax,1
.Fsr:
 mov es:[si],ax
 mov es:[si+2],dx
 pop dx
 pop ax
 sub ax,[bp-24]
 sbb dx,[bp-22]
 cmp word ptr [bp-4],0
 jne .Fdr
 sar dx,1
 rcr ax,1
.Fdr:
 mov es:[di],ax
 mov es:[di+2],dx
 mov ax,es:[si+0x4000]
 mov dx,es:[si+0x4002]
 push ax
 push dx
 add ax,[bp-28]
 adc dx,[bp-26]
 cmp word ptr [bp-4],0
 jne .Fsi
 sar dx,1
 rcr ax,1
.Fsi:
 mov es:[si+0x4000],ax
 mov es:[si+0x4002],dx
 pop dx
 pop ax
 sub ax,[bp-28]
 sbb dx,[bp-26]
 cmp word ptr [bp-4],0
 jne .Fdi
 sar dx,1
 rcr ax,1
.Fdi:
 mov es:[di+0x4000],ax
 mov es:[di+0x4002],dx
 add si,[bp-6]
 cmp si,[bp-2]
 jb .Fbutterfly
 add word ptr [bp-10],4
 mov ax,[bp-14]
 add [bp-12],ax
 mov ax,[bp-10]
 cmp ax,[bp-8]
 jb .Ftwiddle
 shl word ptr [bp-6],1
 shr word ptr [bp-14],1
 mov ax,[bp-6]
 cmp ax,[bp-2]
 jbe .Fstage
 xor ax,ax
 xor dx,dx
 pop es
 mov sp,bp
 pop bp
 ret

qmul_reg:
 mov word ptr [bp-46],0
 or dx,dx
 jns 1f
 mov word ptr [bp-46],1
 neg ax
 adc dx,0
 neg dx
1: or cx,cx
 jns 2f
 xor word ptr [bp-46],1
 neg cx
2: or dx,dx
 jnz .Qwide
 mul cx
 mov bx,dx
 shr bx,15
 shl dx,1
 shr ax,15
 or ax,dx
 mov dx,bx
 jmp .Qsign
.Qwide:
 mov bx,dx
 mul cx
 mov [bp-42],ax
 mov [bp-44],dx
 mov ax,bx
 mul cx
 add ax,[bp-44]
 adc dx,0
 shl dx,1
 mov bx,ax
 shr bx,15
 or dx,bx
 shl ax,1
 mov bx,[bp-42]
 shr bx,15
 or ax,bx
.Qsign:
 cmp word ptr [bp-46],0
 je 3f
 neg ax
 adc dx,0
 neg dx
3: ret
