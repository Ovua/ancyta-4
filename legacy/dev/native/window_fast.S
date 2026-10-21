.intel_syntax noprefix
.code16
.arch i186
.section .text

window_ptr:
 cmp ax,4096
 jne native_fault
 mov bx,offset window4096
 ret
f_clear_accum:
 push es
 mov ax,0x6000
 mov es,ax
 xor di,di
 mov cx,24576
 xor ax,ax
 cld
 rep stosw
 xor dx,dx
 pop es
 ret
f_window_block:
 push bp
 mov bp,sp
 sub sp,48
 push es
 mov ax,[bp+4]
 shl ax,12
 add ax,0x2000
 mov es,ax
 mov ax,[bp+24]
 call window_ptr
 mov [bp-8],bx
 mov ax,[bp+16]
 mov [bp-2],ax
 mov ax,[bp+20]
 shl ax,2
 mov [bp-4],ax
 mov si,[bp+12]
 shl si,2
 mov di,[bp+8]
 shl di,2
.Wblock:
 mov bx,di
 shr bx,1
 add bx,[bp-8]
 mov cx,cs:[bx]

 mov ax,[si+1]
 imul cx
 test dx,dx
 jns .Wpcm_positive
 add ax,127
 adc dx,0
.Wpcm_positive:
 mov bx,dx
 shr ax,7
 shl bx,9
 or ax,bx
 sar dx,7
 mov es:[di],ax
 mov es:[di+2],dx
 mov word ptr es:[di+0x4000],0
 mov word ptr es:[di+0x4002],0
 add si,[bp-4]
 add di,4
 dec word ptr [bp-2]
 jnz .Wblock
 pop es
 mov sp,bp
 pop bp
 xor ax,ax
 xor dx,dx
 ret
f_add_fft:
 push bp
 mov bp,sp
 sub sp,48
 push ds
 push es
 push 0
 push 1
 push word ptr [bp+18]
 push word ptr [bp+16]
 push word ptr [bp+6]
 push word ptr [bp+4]
 call f_fft
 add sp,12
 cmp word ptr [0x1c2],1
 jne .Wmaterialized
 jmp .Wmantissa
.Wmaterialized:
 mov ax,[bp+4]
 shl ax,12
 add ax,0x2000
 mov es,ax
 mov ax,[bp+16]
 mov [bp-2],ax
 call window_ptr
 mov [bp-8],bx
 mov ax,[bp+8]
 shl ax,14
 mov [bp-4],ax
 mov ax,0x6000
 mov ds,ax
 xor si,si
 mov di,[bp+12]
 and di,4095
 shl di,2
.Wadd:
 mov bx,si
 shr bx,1
 add bx,[bp-8]
 mov cx,cs:[bx]
 mov [bp-10],cx
 mov ax,es:[si]
 mov dx,es:[si+2]
 call qmul_reg
 mov bx,[bp-4]
 add [bx+di],ax
 adc [bx+di+2],dx
 or bx,bx
 jnz .Wnext
 mov ax,[bp-10]
 mul ax
 shl ax,1
 rcl dx,1
 mov ax,dx
 add [di+0x8000],ax
 adc word ptr [di+0x8002],0
.Wnext:
 add si,4
 add di,4
 and di,0x3fff
 dec word ptr [bp-2]
 jnz .Wadd
 pop es
 pop ds
 mov sp,bp
 pop bp
 xor ax,ax
 xor dx,dx
 ret

.Wmantissa:
 mov bx,[0x1c0]
 shl bx,1
 mov ax,0x2000
 mov es,ax
 mov ax,[bp+16]
 mov [bp-2],ax
 push bx
 call window_ptr
 mov [bp-8],bx
 pop bx
 mov ax,[bp+8]
 shl ax,14
 mov [bp-4],ax
 mov ax,0x6000
 mov ds,ax
 xor si,si
 mov di,[bp+12]
 and di,4095
 shl di,2
 jmp word ptr cs:[bx+.Wmantissa_dispatch]
.Wmantissa0:
 mov bx,si
 add bx,[bp-8]
 mov cx,cs:[bx]
 mov [bp-10],cx
 mov ax,es:[si+0xa000]
 imul cx
 test dx,dx
 jns .Wmp0
 add ax,16383
 adc dx,0
.Wmp0:
 mov bx,dx
 shr ax,14
 shl bx,2
 or ax,bx
 sar dx,14
 mov bx,[bp-4]
 add [bx+di],ax
 adc [bx+di+2],dx
 or bx,bx
 jnz .Wmn0
 mov ax,[bp-10]
 mul ax
 shl ax,1
 rcl dx,1
 add [di+0x8000],dx
 adc word ptr [di+0x8002],0
.Wmn0:
 add si,2
 add di,4
 and di,0x3fff
 dec word ptr [bp-2]
 jnz .Wmantissa0
 jmp .Wmreturn
.Wmantissa1:
 mov bx,si
 add bx,[bp-8]
 mov cx,cs:[bx]
 mov [bp-10],cx
 mov ax,es:[si+0xa000]
 imul cx
 test dx,dx
 jns .Wmp1
 add ax,8191
 adc dx,0
.Wmp1:
 mov bx,dx
 shr ax,13
 shl bx,3
 or ax,bx
 sar dx,13
 mov bx,[bp-4]
 add [bx+di],ax
 adc [bx+di+2],dx
 or bx,bx
 jnz .Wmn1
 mov ax,[bp-10]
 mul ax
 shl ax,1
 rcl dx,1
 add [di+0x8000],dx
 adc word ptr [di+0x8002],0
.Wmn1:
 add si,2
 add di,4
 and di,0x3fff
 dec word ptr [bp-2]
 jnz .Wmantissa1
 jmp .Wmreturn
.Wmantissa2:
 mov bx,si
 add bx,[bp-8]
 mov cx,cs:[bx]
 mov [bp-10],cx
 mov ax,es:[si+0xa000]
 imul cx
 test dx,dx
 jns .Wmp2
 add ax,4095
 adc dx,0
.Wmp2:
 mov bx,dx
 shr ax,12
 shl bx,4
 or ax,bx
 sar dx,12
 mov bx,[bp-4]
 add [bx+di],ax
 adc [bx+di+2],dx
 or bx,bx
 jnz .Wmn2
 mov ax,[bp-10]
 mul ax
 shl ax,1
 rcl dx,1
 add [di+0x8000],dx
 adc word ptr [di+0x8002],0
.Wmn2:
 add si,2
 add di,4
 and di,0x3fff
 dec word ptr [bp-2]
 jnz .Wmantissa2
 jmp .Wmreturn
.Wmantissa3:
 mov bx,si
 add bx,[bp-8]
 mov cx,cs:[bx]
 mov [bp-10],cx
 mov ax,es:[si+0xa000]
 imul cx
 test dx,dx
 jns .Wmp3
 add ax,2047
 adc dx,0
.Wmp3:
 mov bx,dx
 shr ax,11
 shl bx,5
 or ax,bx
 sar dx,11
 mov bx,[bp-4]
 add [bx+di],ax
 adc [bx+di+2],dx
 or bx,bx
 jnz .Wmn3
 mov ax,[bp-10]
 mul ax
 shl ax,1
 rcl dx,1
 add [di+0x8000],dx
 adc word ptr [di+0x8002],0
.Wmn3:
 add si,2
 add di,4
 and di,0x3fff
 dec word ptr [bp-2]
 jnz .Wmantissa3
 jmp .Wmreturn
.Wmantissa4:
 mov bx,si
 add bx,[bp-8]
 mov cx,cs:[bx]
 mov [bp-10],cx
 mov ax,es:[si+0xa000]
 imul cx
 test dx,dx
 jns .Wmp4
 add ax,1023
 adc dx,0
.Wmp4:
 mov bx,dx
 shr ax,10
 shl bx,6
 or ax,bx
 sar dx,10
 mov bx,[bp-4]
 add [bx+di],ax
 adc [bx+di+2],dx
 or bx,bx
 jnz .Wmn4
 mov ax,[bp-10]
 mul ax
 shl ax,1
 rcl dx,1
 add [di+0x8000],dx
 adc word ptr [di+0x8002],0
.Wmn4:
 add si,2
 add di,4
 and di,0x3fff
 dec word ptr [bp-2]
 jnz .Wmantissa4
 jmp .Wmreturn
.Wmantissa5:
 mov bx,si
 add bx,[bp-8]
 mov cx,cs:[bx]
 mov [bp-10],cx
 mov ax,es:[si+0xa000]
 imul cx
 test dx,dx
 jns .Wmp5
 add ax,511
 adc dx,0
.Wmp5:
 mov bx,dx
 shr ax,9
 shl bx,7
 or ax,bx
 sar dx,9
 mov bx,[bp-4]
 add [bx+di],ax
 adc [bx+di+2],dx
 or bx,bx
 jnz .Wmn5
 mov ax,[bp-10]
 mul ax
 shl ax,1
 rcl dx,1
 add [di+0x8000],dx
 adc word ptr [di+0x8002],0
.Wmn5:
 add si,2
 add di,4
 and di,0x3fff
 dec word ptr [bp-2]
 jnz .Wmantissa5
 jmp .Wmreturn
.Wmantissa6:
 mov bx,si
 add bx,[bp-8]
 mov cx,cs:[bx]
 mov [bp-10],cx
 mov ax,es:[si+0xa000]
 imul cx
 test dx,dx
 jns .Wmp6
 add ax,255
 adc dx,0
.Wmp6:
 mov bx,dx
 shr ax,8
 shl bx,8
 or ax,bx
 sar dx,8
 mov bx,[bp-4]
 add [bx+di],ax
 adc [bx+di+2],dx
 or bx,bx
 jnz .Wmn6
 mov ax,[bp-10]
 mul ax
 shl ax,1
 rcl dx,1
 add [di+0x8000],dx
 adc word ptr [di+0x8002],0
.Wmn6:
 add si,2
 add di,4
 and di,0x3fff
 dec word ptr [bp-2]
 jnz .Wmantissa6
 jmp .Wmreturn
.Wmantissa7:
 mov bx,si
 add bx,[bp-8]
 mov cx,cs:[bx]
 mov [bp-10],cx
 mov ax,es:[si+0xa000]
 imul cx
 test dx,dx
 jns .Wmp7
 add ax,127
 adc dx,0
.Wmp7:
 mov bx,dx
 shr ax,7
 shl bx,9
 or ax,bx
 sar dx,7
 mov bx,[bp-4]
 add [bx+di],ax
 adc [bx+di+2],dx
 or bx,bx
 jnz .Wmn7
 mov ax,[bp-10]
 mul ax
 shl ax,1
 rcl dx,1
 add [di+0x8000],dx
 adc word ptr [di+0x8002],0
.Wmn7:
 add si,2
 add di,4
 and di,0x3fff
 dec word ptr [bp-2]
 jnz .Wmantissa7
 jmp .Wmreturn
.Wmantissa8:
 mov bx,si
 add bx,[bp-8]
 mov cx,cs:[bx]
 mov [bp-10],cx
 mov ax,es:[si+0xa000]
 imul cx
 test dx,dx
 jns .Wmp8
 add ax,63
 adc dx,0
.Wmp8:
 mov bx,dx
 shr ax,6
 shl bx,10
 or ax,bx
 sar dx,6
 mov bx,[bp-4]
 add [bx+di],ax
 adc [bx+di+2],dx
 or bx,bx
 jnz .Wmn8
 mov ax,[bp-10]
 mul ax
 shl ax,1
 rcl dx,1
 add [di+0x8000],dx
 adc word ptr [di+0x8002],0
.Wmn8:
 add si,2
 add di,4
 and di,0x3fff
 dec word ptr [bp-2]
 jnz .Wmantissa8
 jmp .Wmreturn
.Wmantissa9:
 mov bx,si
 add bx,[bp-8]
 mov cx,cs:[bx]
 mov [bp-10],cx
 mov ax,es:[si+0xa000]
 imul cx
 test dx,dx
 jns .Wmp9
 add ax,31
 adc dx,0
.Wmp9:
 mov bx,dx
 shr ax,5
 shl bx,11
 or ax,bx
 sar dx,5
 mov bx,[bp-4]
 add [bx+di],ax
 adc [bx+di+2],dx
 or bx,bx
 jnz .Wmn9
 mov ax,[bp-10]
 mul ax
 shl ax,1
 rcl dx,1
 add [di+0x8000],dx
 adc word ptr [di+0x8002],0
.Wmn9:
 add si,2
 add di,4
 and di,0x3fff
 dec word ptr [bp-2]
 jnz .Wmantissa9
 jmp .Wmreturn
.Wmantissa10:
 mov bx,si
 add bx,[bp-8]
 mov cx,cs:[bx]
 mov [bp-10],cx
 mov ax,es:[si+0xa000]
 imul cx
 test dx,dx
 jns .Wmp10
 add ax,15
 adc dx,0
.Wmp10:
 mov bx,dx
 shr ax,4
 shl bx,12
 or ax,bx
 sar dx,4
 mov bx,[bp-4]
 add [bx+di],ax
 adc [bx+di+2],dx
 or bx,bx
 jnz .Wmn10
 mov ax,[bp-10]
 mul ax
 shl ax,1
 rcl dx,1
 add [di+0x8000],dx
 adc word ptr [di+0x8002],0
.Wmn10:
 add si,2
 add di,4
 and di,0x3fff
 dec word ptr [bp-2]
 jnz .Wmantissa10
 jmp .Wmreturn
.Wmantissa11:
 mov bx,si
 add bx,[bp-8]
 mov cx,cs:[bx]
 mov [bp-10],cx
 mov ax,es:[si+0xa000]
 imul cx
 test dx,dx
 jns .Wmp11
 add ax,7
 adc dx,0
.Wmp11:
 mov bx,dx
 shr ax,3
 shl bx,13
 or ax,bx
 sar dx,3
 mov bx,[bp-4]
 add [bx+di],ax
 adc [bx+di+2],dx
 or bx,bx
 jnz .Wmn11
 mov ax,[bp-10]
 mul ax
 shl ax,1
 rcl dx,1
 add [di+0x8000],dx
 adc word ptr [di+0x8002],0
.Wmn11:
 add si,2
 add di,4
 and di,0x3fff
 dec word ptr [bp-2]
 jnz .Wmantissa11
 jmp .Wmreturn
.Wmantissa12:
 mov bx,si
 add bx,[bp-8]
 mov cx,cs:[bx]
 mov [bp-10],cx
 mov ax,es:[si+0xa000]
 imul cx
 test dx,dx
 jns .Wmp12
 add ax,3
 adc dx,0
.Wmp12:
 sar dx,1
 rcr ax,1
 sar dx,1
 rcr ax,1
 mov bx,[bp-4]
 add [bx+di],ax
 adc [bx+di+2],dx
 or bx,bx
 jnz .Wmn12
 mov ax,[bp-10]
 mul ax
 shl ax,1
 rcl dx,1
 add [di+0x8000],dx
 adc word ptr [di+0x8002],0
.Wmn12:
 add si,2
 add di,4
 and di,0x3fff
 dec word ptr [bp-2]
 jnz .Wmantissa12
 jmp .Wmreturn
.Wmantissa13:
 mov bx,si
 add bx,[bp-8]
 mov cx,cs:[bx]
 mov [bp-10],cx
 mov ax,es:[si+0xa000]
 imul cx
 test dx,dx
 jns .Wmp13
 add ax,1
 adc dx,0
.Wmp13:
 sar dx,1
 rcr ax,1
 mov bx,[bp-4]
 add [bx+di],ax
 adc [bx+di+2],dx
 or bx,bx
 jnz .Wmn13
 mov ax,[bp-10]
 mul ax
 shl ax,1
 rcl dx,1
 add [di+0x8000],dx
 adc word ptr [di+0x8002],0
.Wmn13:
 add si,2
 add di,4
 and di,0x3fff
 dec word ptr [bp-2]
 jnz .Wmantissa13
 jmp .Wmreturn
.Wmantissa14:
 mov bx,si
 add bx,[bp-8]
 mov cx,cs:[bx]
 mov [bp-10],cx
 mov ax,es:[si+0xa000]
 imul cx
 mov bx,[bp-4]
 add [bx+di],ax
 adc [bx+di+2],dx
 or bx,bx
 jnz .Wmn14
 mov ax,[bp-10]
 mul ax
 shl ax,1
 rcl dx,1
 add [di+0x8000],dx
 adc word ptr [di+0x8002],0
.Wmn14:
 add si,2
 add di,4
 and di,0x3fff
 dec word ptr [bp-2]
 jnz .Wmantissa14
 jmp .Wmreturn
.Wmantissa15:
 mov bx,si
 add bx,[bp-8]
 mov cx,cs:[bx]
 mov [bp-10],cx
 mov ax,es:[si+0xa000]
 imul cx
 shl ax,1
 rcl dx,1
 mov bx,[bp-4]
 add [bx+di],ax
 adc [bx+di+2],dx
 or bx,bx
 jnz .Wmn15
 mov ax,[bp-10]
 mul ax
 shl ax,1
 rcl dx,1
 add [di+0x8000],dx
 adc word ptr [di+0x8002],0
.Wmn15:
 add si,2
 add di,4
 and di,0x3fff
 dec word ptr [bp-2]
 jnz .Wmantissa15
 jmp .Wmreturn
.balign 2
.Wmantissa_dispatch:
.word .Wmantissa0,.Wmantissa1,.Wmantissa2,.Wmantissa3,.Wmantissa4,.Wmantissa5,.Wmantissa6,.Wmantissa7,.Wmantissa8,.Wmantissa9,.Wmantissa10,.Wmantissa11
.word .Wmantissa12,.Wmantissa13,.Wmantissa14,.Wmantissa15
.Wmreturn:
 pop es
 pop ds
 mov sp,bp
 pop bp
 xor ax,ax
 xor dx,dx
 ret
