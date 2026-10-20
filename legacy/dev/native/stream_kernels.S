.intel_syntax noprefix
.code16
.arch i186
.section .text

f_resblock:
 push bp
 mov bp,sp
 sub sp,64
 push es
 mov ax,0x6000
 mov es,ax
 mov ax,[bp+4]
 shl ax,14
 mov [bp-2],ax
 mov ax,[bp+8]
 add ax,[bp+12]
 and ax,4095
 shl ax,2
 mov di,ax
 mov ax,[bp+12]
 shl ax,1
 add ax,offset window512
 mov [bp-4],ax
 mov ax,[bp+16]
 mov [bp-6],ax
 mov si,0x3800
 mov ax,[bp+20]
 shl ax,2
 mov [bp-8],ax
 test ax,ax
 jns .res_loop
 mov ax,[bp+16]
 dec ax
 shl ax,2
 add si,ax
.res_loop:
 mov bx,[bp-4]
 mov cx,cs:[bx]
 mov [bp-10],cx
 mov ax,[si]
 mov dx,[si+2]
 sub ax,[si+0x800]
 sbb dx,[si+0x802]
 call qmul_reg
 mov bx,[bp-2]
 add bx,di
 add es:[bx],ax
 adc es:[bx+2],dx
 cmp word ptr [bp-2],0
 jne .res_next
 mov ax,[bp-10]
 add es:[di+0x8000],ax
 adc word ptr es:[di+0x8002],0
.res_next:
 add si,[bp-8]
 add word ptr [bp-4],2
 add di,4
 and di,0x3fff
 dec word ptr [bp-6]
 jnz .res_loop
 pop es
 mov sp,bp
 pop bp
 xor ax,ax
 xor dx,dx
 ret

f_flush_block:
 push bp
 mov bp,sp
 sub sp,64
 push es
 mov ax,0x6000
 mov es,ax
 mov ax,[bp+4]
 shl ax,14
 mov [bp-2],ax
 mov ax,[bp+8]
 and ax,4095
 shl ax,2
 mov si,ax
 mov ax,[bp+12]
 sub ax,[bp+8]
 mov [bp-4],ax
 mov ax,[bp+20]
 mov [bp-6],ax
 mov ax,[bp+16]
 sub ax,[bp+8]
 mov [bp-8],ax
 xor di,di
.flushblk:
 cmp word ptr [bp-8],0
 jne .flush_skip_prefix
 cmp word ptr [bp-6],0
 je .flush_clear
 mov bx,[bp-2]
 add bx,si
 mov ax,es:[bx]
 mov dx,es:[bx+2]
 mov bx,es:[si+0x8000]
 mov cx,es:[si+0x8002]

 mov word ptr [bp-10],0
 test dx,dx
 jns 1f
 inc word ptr [bp-10]
 neg ax
 adc dx,0
 neg dx
1: test cx,cx
 jz 3f
2: shr cx,1
 rcr bx,1
 shr dx,1
 rcr ax,1
 test cx,cx
 jnz 2b
3: test bx,bx
 jz native_fault
 div bx
 mov [bp-12],ax
 mov ax,dx
 mov dx,ax
 shr dx,1
 shl ax,15
 div bx
 mov cx,[bp-12]
 shr cx,1
 shl word ptr [bp-12],15
 add ax,[bp-12]
 adc cx,0
 mov dx,cx
 cmp word ptr [bp-10],0
 je 4f
 neg ax
 adc dx,0
 neg dx
4: cmp word ptr [bp+24],0
 je .flush_write
 cmp word ptr [bp+24],1
 jne .flush_nomix
 add ax,[di+0x4000]
 adc dx,[di+0x4002]
.flush_nomix:
 mov bx,ax
 mov cx,dx
 test cx,cx
 jns 5f
 neg bx
 adc cx,0
 neg cx
5: cmp cx,[0x1042]
 jb .flush_write
 ja .flush_peak
 cmp bx,[0x1040]
 jbe .flush_write
.flush_peak:
 mov [0x1040],bx
 mov [0x1042],cx
.flush_write:
 mov [di+0x3800],ax
 mov [di+0x3802],dx
 add di,4
 dec word ptr [bp-6]
 jmp .flush_clear
.flush_skip_prefix:
 dec word ptr [bp-8]
.flush_clear:
 mov bx,[bp-2]
 add bx,si
 mov word ptr es:[bx],0
 mov word ptr es:[bx+2],0
 add si,4
 and si,0x3fff
 dec word ptr [bp-4]
 jnz .flushblk
 pop es
 mov sp,bp
 pop bp
 xor ax,ax
 xor dx,dx
 ret
f_clear_norm:
 push bp
 mov bp,sp
 push es
 mov ax,0x6000
 mov es,ax
 mov di,[bp+4]
 and di,4095
 shl di,2
 mov cx,[bp+8]
 sub cx,[bp+4]
 xor ax,ax
.clnorm:
 mov es:[di+0x8000],ax
 mov es:[di+0x8002],ax
 add di,4
 and di,0x3fff
 loop .clnorm
 pop es
 pop bp
 xor dx,dx
 ret
