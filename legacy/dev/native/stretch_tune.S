.intel_syntax noprefix
.code16
.arch i186
.section .text

f_transient_detect:
 push bp
 mov bp,sp
 sub sp,24
 push ds
 push es
 xor ax,ax
 mov [bp-2],ax
 mov [bp-4],ax
 mov [bp-6],ax
 mov [bp-8],ax
 mov ax,0x5000
 mov ds,ax
 mov ax,0x4000
 mov es,ax
 xor si,si
.TDloop:
 mov ax,[si+49176]
 mov dx,[si+49178]
 add ss:[bp-4],ax
 adc ss:[bp-2],dx
 mov bx,es:[si+0x8000]
 mov cx,es:[si+0x8002]
 mov es:[si+0x8000],ax
 mov es:[si+0x8002],dx
 sub ax,bx
 sbb dx,cx
 test dx,dx
 js .TDnext
 jnz .TDpositive
 test ax,ax
 jz .TDnext
.TDpositive:
 add ss:[bp-8],ax
 adc ss:[bp-6],dx
.TDnext:
 add si,4
 cmp si,516
 jb .TDloop
 pop es
 pop ds
 xor di,di
 cmp word ptr [0x1a4],1
 jne attack_mode
 mov di,1
 jmp .TDstore
attack_mode:
 cmp word ptr [0x1a0],1
 je .TDstore
 mov ax,[bp-4]
 mov dx,[bp-2]

 shr dx,1
 rcr ax,1
 cmp word ptr [0x1a0],3
 jne attack_soft
 shr dx,1
 rcr ax,1
 jmp attack_threshold
attack_soft:
 cmp word ptr [0x1a0],2
 jne attack_threshold
 mov bx,ax
 mov cx,dx
 shr dx,1
 rcr ax,1
 add ax,bx
 adc dx,cx
attack_threshold:
 cmp [bp-6],dx
 jb .TDstore
 ja .TDgrowth
 cmp [bp-8],ax
 jbe .TDstore
.TDgrowth:
 mov ax,[0x5c]
 mov dx,[0x5e]
 mov bx,ax
 mov cx,dx
 shr dx,1
 rcr ax,1
 shr dx,1
 rcr ax,1
 add ax,bx
 adc dx,cx
 cmp [bp-2],dx
 jb .TDstore
 ja .TDrefractory
 cmp [bp-4],ax
 jbe .TDstore
.TDrefractory:
 mov ax,[bp+4]
 sub ax,[0x60]
 cmp ax,2
 jb .TDstore
 mov ax,[bp+4]
 mov [0x60],ax
 mov di,1
 inc word ptr [0x64]
.TDstore:
 mov ax,[bp-4]
 mov dx,[bp-2]
 mov [0x5c],ax
 mov [0x5e],dx
 mov ax,di
 xor dx,dx
 mov sp,bp
 pop bp
 ret

.global stretch_hop
stretch_hop:
 cmp word ptr [0x1a2],0
 je hop_store
 push cx
 mov cx,3
 xor dx,dx
 div cx
 cmp word ptr [0x1a2],1
 jne hop_dense
 shl ax,1
hop_dense:
 pop cx
 xor dx,dx
hop_store:
 mov [bp-116],ax
 mov [bp-114],dx
 ret
