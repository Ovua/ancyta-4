.intel_syntax noprefix
.code16
.arch i186
.section .text

__mul32:
 mov si,ax
 mov di,dx
 mov ax,bx
 mul di
 mov di,ax
 mov ax,si
 mul cx
 add di,ax
 mov ax,si
 mul bx
 add dx,di
 ret
__shl32:
 and ax,31
 mov si,ax
 mov ax,bx
 mov dx,cx
 or si,si
 jz 2f
1: shl ax,1
 rcl dx,1
 dec si
 jnz 1b
2: ret
__sar32:
 and ax,31
 mov si,ax
 mov ax,bx
 mov dx,cx
 or si,si
 jz 2f
1: sar dx,1
 rcr ax,1
 dec si
 jnz 1b
2: ret

__udiv32:
 or dx,dx
 jnz .div_long
 or ax,ax
 jz native_fault
 mov si,ax
 mov ax,cx
 xor dx,dx
 div si
 mov di,ax
 mov ax,bx
 div si
 mov bx,dx
 xor cx,cx
 mov dx,di
 ret
.div_long:
 push bp
 sub sp,4
 mov bp,sp
 mov [bp],ax
 mov [bp+2],dx
 mov ax,bx
 mov dx,cx
 xor bx,bx
 xor cx,cx
 mov si,32
.div_bit:
 shl ax,1
 rcl dx,1
 rcl bx,1
 rcl cx,1
 cmp cx,[bp+2]
 ja .div_sub
 jb .div_next
 cmp bx,[bp]
 jb .div_next
.div_sub:
 sub bx,[bp]
 sbb cx,[bp+2]
 or ax,1
.div_next:
 dec si
 jnz .div_bit
 add sp,4
 pop bp
 ret
__sdiv32:
 push bp
 xor bp,bp
 or cx,cx
 jns 1f
 or bp,1
 neg bx
 adc cx,0
 neg cx
1: or dx,dx
 jns 2f
 xor bp,1
 neg ax
 adc dx,0
 neg dx
2: call __udiv32
 test bp,1
 jz 3f
 neg ax
 adc dx,0
 neg dx
3: pop bp
 ret
__smod32:
 push bp
 xor bp,bp
 or cx,cx
 jns 1f
 mov bp,1
 neg bx
 adc cx,0
 neg cx
1: or dx,dx
 jns 2f
 neg ax
 adc dx,0
 neg dx
2: call __udiv32
 mov ax,bx
 mov dx,cx
 or bp,bp
 jz 3f
 neg ax
 adc dx,0
 neg dx
3: pop bp
 ret

f_rd:
 push bp
 mov bp,sp
 push es
 mov ax,[bp+4]
 cmp ax,4
 ja native_fault
 shl ax,12
 add ax,0x2000
 mov es,ax
 mov bx,[bp+8]
 cmp bx,16384
 jae native_fault
 shl bx,2
 mov ax,es:[bx]
 mov dx,es:[bx+2]
 pop es
 pop bp
 ret
f_wr:
 push bp
 mov bp,sp
 push es
 mov ax,[bp+4]
 cmp ax,4
 ja native_fault
 shl ax,12
 add ax,0x2000
 mov es,ax
 mov bx,[bp+8]
 cmp bx,16384
 jae native_fault
 shl bx,2
 mov ax,[bp+12]
 mov dx,[bp+14]
 mov es:[bx],ax
 mov es:[bx+2],dx
 pop es
 pop bp
 ret

f_qmul:
 push bp
 mov bp,sp
 mov ax,[bp+4]
 mov dx,[bp+6]
 mov bx,[bp+8]
 xor cx,cx
 or dx,dx
 jns 1f
 inc cx
 neg ax
 adc dx,0
 neg dx
1: cmp word ptr [bp+10],0
 jge 2f
 xor cx,1
 neg bx
2: push cx
 mov si,dx
 mul bx
 mov di,ax
 mov cx,dx
 mov ax,si
 mul bx
 add ax,cx
 adc dx,0
 shl di,1
 rcl ax,1
 rcl dx,1
 pop cx
 or cx,cx
 jz 3f
 neg ax
 adc dx,0
 neg dx
3: pop bp
 ret

f_norm:
 push bp
 mov bp,sp
 mov ax,[bp+4]
 mov dx,[bp+6]
 xor di,di
 or dx,dx
 jns 1f
 inc di
 neg ax
 adc dx,0
 neg dx
1: mov bx,[bp+8]
 mov cx,[bp+10]
2: or cx,cx
 jz 3f
 shr cx,1
 rcr bx,1
 shr dx,1
 rcr ax,1
 jmp 2b
3: or bx,bx
 jz native_fault
 push di
 div bx
 mov si,ax
 mov ax,dx
 mov dx,ax
 shr dx,1
 shl ax,15
 div bx
 mov cx,si
 shr cx,1
 shl si,15
 add ax,si
 adc cx,0
 mov dx,cx
 pop di
 or di,di
 jz 4f
 neg ax
 adc dx,0
 neg dx
4: pop bp
 ret
native_fault:
 cli
 hlt
 jmp native_fault

f_sine:
 push bp
 mov bp,sp
 mov ax,[bp+4]
 call sine_reg
 pop bp
 ret
sine_reg:
 mov bx,ax
 shr bx,14
 mov si,bx
 and ax,0x3fff
 test bx,1
 jz 1f
 neg ax
 add ax,16384
1: mov cx,ax
 and cx,15
 shr ax,4
 shl ax,1
 mov bx,ax
 mov ax,cs:[bx+sintab]
 or cx,cx
 jz 2f
 mov di,ax
 mov ax,cs:[bx+sintab+2]
 sub ax,di
 mul cx
 shr ax,4
 add ax,di
2: cmp si,2
 jb 3f
 neg ax
3: cwd
 ret

f_phase:
 push bp
 mov bp,sp
 sub sp,12
 mov ax,[bp+4]
 mov dx,[bp+6]
 mov bx,[bp+8]
 mov cx,[bp+10]
 mov word ptr [bp-2],0
 or dx,dx
 jns 1f
 or word ptr [bp-2],1
 neg ax
 adc dx,0
 neg dx
1: or cx,cx
 jns 2f
 or word ptr [bp-2],2
 neg bx
 adc cx,0
 neg cx
2: mov si,dx
 or si,cx
 jnz 3f
 cmp ax,32767
 ja 3f
 cmp bx,32767
 jbe 4f
3: shr dx,1
 rcr ax,1
 shr cx,1
 rcr bx,1
 jmp 2b
4: mov si,ax
 or si,bx
 jnz 5f
 xor ax,ax
 xor dx,dx
 jmp .phase_ret
5: cmp ax,bx
 jae 6f
 xchg ax,bx
 or word ptr [bp-2],4
6: mov [bp-4],ax
 mov ax,bx
 mov dx,bx
 shr dx,6
 shl ax,10
 div word ptr [bp-4]
 mov [bp-6],dx
 shl ax,2
 mov bx,ax
 mov ax,cs:[atantab+bx]
 mov dx,cs:[atantab+bx+2]
 mov [bp-10],ax
 mov [bp-8],dx
 cmp bx,4096
 jae 7f
 mov si,cs:[atantab+bx+4]
 sub si,ax
 mov ax,[bp-6]
 mul si
 div word ptr [bp-4]
 add [bp-10],ax
 adc word ptr [bp-8],0
7: mov ax,[bp-10]
 mov dx,[bp-8]
 test word ptr [bp-2],4
 jz 8f
 neg ax
 adc dx,0
 neg dx
 add dx,64
8: test word ptr [bp-2],1
 jz 9f
 neg ax
 adc dx,0
 neg dx
 add dx,128
9: test word ptr [bp-2],2
 jz 10f
 neg ax
 adc dx,0
 neg dx
10: and dx,255
 cmp dx,128
 jb .phase_ret
 or dx,0xff00
.phase_ret:
 mov sp,bp
 pop bp
 ret

f_hypotq:
 push bp
 mov bp,sp
 sub sp,16
 mov ax,[bp+4]
 mov dx,[bp+6]
 mov bx,[bp+8]
 mov cx,[bp+10]
 or dx,dx
 jns 1f
 neg ax
 adc dx,0
 neg dx
1: or cx,cx
 jns 2f
 neg bx
 adc cx,0
 neg cx
2: xor si,si
3: mov di,dx
 or di,cx
 jnz 4f
 cmp ax,16383
 ja 4f
 cmp bx,16383
 jbe 5f
4: shr dx,1
 rcr ax,1
 shr cx,1
 rcr bx,1
 inc si
 jmp 3b
5: mov [bp-2],si
 mul ax
 mov si,ax
 mov di,dx
 mov ax,bx
 mul bx
 add ax,si
 adc dx,di
 mov [bp-6],ax
 mov [bp-4],dx

 xor bx,bx
 mov cx,0x4000
6: mov ax,bx
 or ax,cx
 mov si,ax
 mul ax
 cmp dx,[bp-4]
 ja 7f
 jb 8f
 cmp ax,[bp-6]
 ja 7f
8: mov bx,si
7: shr cx,1
 jnz 6b
 mov ax,bx
 xor dx,dx
 mov cx,[bp-2]
 jcxz 10f
9: shl ax,1
 rcl dx,1
 loop 9b
10: mov sp,bp
 pop bp
 ret

f_median:
 push bp
 mov bp,sp
 mov si,[bp+4]
 shl si,2
 mov bx,si
 mov cx,[bp+8]
 dec cx
 add si,4
1: push cx
 mov ax,[si]
 mov dx,[si+2]
 mov di,si
2: cmp di,bx
 jbe 4f
 cmp [di-2],dx
 jg 3f
 jl 4f
 cmp [di-4],ax
 jbe 4f
3: mov cx,[di-4]
 mov [di],cx
 mov cx,[di-2]
 mov [di+2],cx
 sub di,4
 jmp 2b
4: mov [di],ax
 mov [di+2],dx
 add si,4
 pop cx
 loop 1b
 mov ax,[bp+8]
 shr ax,1
 shl ax,2
 add bx,ax
 mov ax,[bx]
 mov dx,[bx+2]
 pop bp
 ret
f_cfg:
 push bp
 mov bp,sp
 mov bx,[bp+4]
 shl bx,2
 mov ax,[bx+0x40]
 mov dx,[bx+0x42]
 pop bp
 ret

f_copybank:
 push bp
 mov bp,sp
 push ds
 push es
 mov ax,[bp+4]
 cmp ax,4
 ja native_fault
 shl ax,12
 add ax,0x2000
 mov bx,[bp+12]
 cmp bx,4
 ja native_fault
 shl bx,12
 add bx,0x2000
 mov ds,ax
 mov es,bx
 mov si,[bp+8]
 mov di,[bp+16]
 mov cx,[bp+20]
 mov ax,si
 add ax,cx
 jc native_fault
 cmp ax,16384
 ja native_fault
 mov ax,di
 add ax,cx
 jc native_fault
 cmp ax,16384
 ja native_fault
 shl si,2
 shl di,2
 shl cx,1
 cld
 rep movsw
 pop es
 pop ds
 xor ax,ax
 xor dx,dx
 pop bp
 ret

f_mask_fft:
 push bp
 mov bp,sp
 sub sp,48
 push es
 mov ax,0x3000
 mov es,ax
 xor si,si
.Vmask:
 mov bx,si
 cmp bx,4096
 jbe .Vmask_index
 mov bx,8192
 sub bx,si
.Vmask_index:
 mov cx,[bx+36000]
 cmp cx,32768
 je .Vmask_next
 mov [bp-2],cx
 mov ax,es:[si]
 mov dx,es:[si+2]
 QMUL_FAST
 mov es:[si],ax
 mov es:[si+2],dx
 mov cx,[bp-2]
 mov ax,es:[si+0x4000]
 mov dx,es:[si+0x4002]
 QMUL_FAST
 mov es:[si+0x4000],ax
 mov es:[si+0x4002],dx
.Vmask_next:
 add si,4
 cmp si,8192
 jb .Vmask
 pop es
 mov sp,bp
 pop bp
 xor ax,ax
 xor dx,dx
 ret

f_rotate_fft:
 push bp
 mov bp,sp
 sub sp,48
 push ds
 push es
 mov ax,[bp+4]
 cmp ax,1
 ja native_fault
 shl ax,12
 add ax,0x3000
 mov ds,ax
 mov ax,0x5000
 mov es,ax
 mov word ptr [bp-4],0x0100
 xor si,si
.Vrotate:
 mov ax,es:[si]
 mov dx,es:[si+2]
 cmp dx,[bp-4]
 jne .Vtrig
 cmp ax,[bp-2]
 je .Vrot_calc
.Vtrig:
 mov [bp-2],ax
 mov [bp-4],dx
 shr ax,8
 shl dx,8
 or ax,dx
 mov [bp-10],ax
 push si
 call sine_reg
 mov [bp-8],ax
 mov ax,[bp-10]
 add ax,16384
 call sine_reg
 mov [bp-6],ax
 pop si
.Vrot_calc:
 mov ax,[si]
 mov dx,[si+2]
 mov cx,[bp-6]
 QMUL_FAST
 mov [bp-24],ax
 mov [bp-22],dx
 mov ax,[si+0x4000]
 mov dx,[si+0x4002]
 mov cx,[bp-8]
 QMUL_FAST
 sub [bp-24],ax
 sbb [bp-22],dx
 mov ax,[si]
 mov dx,[si+2]
 mov cx,[bp-8]
 QMUL_FAST
 mov [bp-28],ax
 mov [bp-26],dx
 mov ax,[si+0x4000]
 mov dx,[si+0x4002]
 mov cx,[bp-6]
 QMUL_FAST
 add ax,[bp-28]
 adc dx,[bp-26]
 mov [si+0x4000],ax
 mov [si+0x4002],dx
 mov bx,[bp-24]
 mov cx,[bp-22]
 mov [si],bx
 mov [si+2],cx
 or si,si
 jz .Vrot_next
 cmp si,8192
 jae .Vrot_next
 mov di,16384
 sub di,si
 mov [di],bx
 mov [di+2],cx
 neg ax
 adc dx,0
 neg dx
 mov [di+0x4000],ax
 mov [di+0x4002],dx
.Vrot_next:
 add si,4
 cmp si,8192
 jbe .Vrotate
 pop es
 pop ds
 mov sp,bp
 pop bp
 xor ax,ax
 xor dx,dx
 ret
