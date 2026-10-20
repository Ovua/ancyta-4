.intel_syntax noprefix
.code16
.arch i186
.section .text

f_hpss_mask:
 push bp
 mov bp,sp
 sub sp,176
 push es
 mov ax,[bp+8]
 cmp ax,32767
 ja native_fault
 mov [bp-140],ax
 mov ax,[bp+4]
 xor dx,dx
 mov bx,31
 div bx
 mov ax,dx
 mov bx,1025
 mul bx
 mov bx,ax
 shr bx,14
 shl bx,12
 add bx,0x4000
 mov [bp-136],bx
 shl ax,2
 mov [bp-138],ax

 xor si,si
 xor di,di
.Hs_ptr:
 mov ax,di
 mov bx,1025
 mul bx
 mov bx,ax
 shr bx,14
 shl bx,12
 add bx,0x4000
 shl ax,2
 mov ss:[bp+si-128],ax
 mov ss:[bp+si-126],bx
 add si,4
 inc di
 cmp di,31
 jb .Hs_ptr

 mov ax,[bp+4]
 sub ax,16
 jns 1f
 xor ax,ax
1: xor dx,dx
 mov bx,31
 div bx
 mov [bp-150],dl
 mov ax,[bp+4]
 add ax,15
 cmp ax,[bp-140]
 jb 2f
 mov ax,[bp-140]
 dec ax
2: xor dx,dx
 mov bx,31
 div bx
 mov [bp-151],dl
 mov word ptr [bp-132],0
 mov word ptr [bp-134],0
 mov word ptr [bp-154],0x8000
 mov ax,0x3000
 mov es,ax
.Hs_bin:
 cmp word ptr [bp+4],0
 je .Hs_time_init

 push ds
 push es
 mov ax,0x3000
 mov ds,ax
 push ss
 pop es
 mov si,ss:[bp-154]
 mov di,16800
 mov cx,31
 cld
 rep movsb
 pop es
 pop ds
 xor bx,bx
 mov al,[bp-150]
.Hs_removeid:
 cmp [bx+16800],al
 je .Hs_removefound
 inc bx
 cmp bx,31
 jb .Hs_removeid
 jmp native_fault
.Hs_removefound:
 cmp bx,30
 jae .Hs_insertnew
 mov al,[bx+16801]
 mov [bx+16800],al
 inc bx
 jmp .Hs_removefound
.Hs_insertnew:
 xor ax,ax
 mov al,[bp-151]
 mov [bp-156],ax
 call .Hs_slotval
 mov [bp-160],ax
 mov [bp-158],dx
 mov cx,30
 call .Hs_insertid
 jmp .Hs_time_ready
.Hs_time_init:
 mov word ptr [bp-162],0
.Hs_initid:
 mov ax,[bp-162]
 sub ax,15
 jns 3f
 xor ax,ax
3: cmp ax,[bp-140]
 jb 4f
 mov ax,[bp-140]
 dec ax
4: mov [bp-156],ax
 call .Hs_slotval
 mov [bp-160],ax
 mov [bp-158],dx
 mov cx,[bp-162]
 call .Hs_insertid
 inc word ptr [bp-162]
 cmp word ptr [bp-162],31
 jb .Hs_initid
.Hs_time_ready:
 mov si,16800
 mov di,[bp-154]
 mov cx,31
 rep movsb
 xor ax,ax
 mov al,[16815]
 call .Hs_slotval
 mov [bp-144],ax
 mov [bp-142],dx

 cmp word ptr [bp-132],0
 jne .Hs_freq_slide
 xor di,di
.Hs_freq_init:
 mov ax,di
 shr ax,2
 sub ax,15
 jns 5f
 xor ax,ax
5: call .Hs_freqval
 mov [di+16960],ax
 mov [di+16962],dx
 add di,4
 cmp di,124
 jb .Hs_freq_init
 push 0
 push 31
 push 0
 push 4240
 call f_median
 add sp,8
 jmp .Hs_freq_ready
.Hs_freq_slide:
 mov ax,[bp-132]
 sub ax,16
 jns 6f
 xor ax,ax
6: call .Hs_freqval
 xor si,si
.Hs_removeval:
 cmp [si+16960],ax
 jne .Hs_value_next
 cmp [si+16962],dx
 je .Hs_value_found
.Hs_value_next:
 add si,4
 cmp si,124
 jb .Hs_removeval
 jmp native_fault
.Hs_value_found:
 cmp si,120
 jae .Hs_value_removed
 mov ax,[si+16964]
 mov dx,[si+16966]
 mov [si+16960],ax
 mov [si+16962],dx
 add si,4
 jmp .Hs_value_found
.Hs_value_removed:
 mov ax,[bp-132]
 add ax,15
 cmp ax,1024
 jbe 7f
 mov ax,1024
7: call .Hs_freqval
 mov si,120
.Hs_insertval:
 or si,si
 jz .Hs_putval
 cmp [si+16958],dx
 ja .Hs_moveval
 jb .Hs_putval
 cmp [si+16956],ax
 jbe .Hs_putval
.Hs_moveval:
 mov bx,[si+16956]
 mov [si+16960],bx
 mov bx,[si+16958]
 mov [si+16962],bx
 sub si,4
 jmp .Hs_insertval
.Hs_putval:
 mov [si+16960],ax
 mov [si+16962],dx
 mov ax,[17020]
 mov dx,[17022]
.Hs_freq_ready:
 mov bx,[bp-144]
 mov cx,[bp-142]
.Hs_reduce:
 mov si,cx
 or si,dx
 jnz .Hs_shift
 cmp ax,16383
 ja .Hs_shift
 cmp bx,16383
 jbe .Hs_squares
.Hs_shift:
 shr dx,1
 rcr ax,1
 shr cx,1
 rcr bx,1
 jmp .Hs_reduce
.Hs_squares:
 mul ax
 mov [bp-148],ax
 mov [bp-146],dx
 mov ax,bx
 mul ax
 mov bx,ax
 mov cx,dx
 mov di,ax
 mov si,dx
 add di,[bp-148]
 adc si,[bp-146]
 mov ax,di
 or ax,si
 jz .Hs_zero
 cmp cx,si
 ja .Hs_one
 jb .Hs_ratio
 cmp bx,di
 jae .Hs_one
.Hs_ratio:
 xor ax,ax
 mov dx,15
.Hs_bit:
 shl bx,1
 rcl cx,1
 shl ax,1
 cmp cx,si
 ja .Hs_sub
 jb .Hs_nextbit
 cmp bx,di
 jb .Hs_nextbit
.Hs_sub:
 sub bx,di
 sbb cx,si
 inc ax
.Hs_nextbit:
 dec dx
 jnz .Hs_bit
 jmp .Hs_store
.Hs_one:
 mov ax,32768
 jmp .Hs_store
.Hs_zero:
 xor ax,ax
.Hs_store:
 mov bx,[bp-134]
 mov [bx+36000],ax
 mov word ptr [bx+36002],0
 add word ptr [bp-134],4
 add word ptr [bp-154],31
 inc word ptr [bp-132]
 cmp word ptr [bp-132],1025
 jb .Hs_bin
 pop es
 mov sp,bp
 pop bp
 xor ax,ax
 xor dx,dx
 ret

.Hs_slotval:
 mov si,ax
 shl si,2
 mov bx,ss:[bp+si-128]
 mov ax,ss:[bp+si-126]
 add bx,[bp-134]
 jnc 8f
 add ax,0x1000
8: push ds
 mov ds,ax
 mov ax,[bx]
 mov dx,[bx+2]
 pop ds
 ret

.Hs_freqval:
 mov bx,ax
 shl bx,2
 mov ax,[bp-136]
 add bx,[bp-138]
 jnc 9f
 add ax,0x1000
9: push ds
 mov ds,ax
 mov ax,[bx]
 mov dx,[bx+2]
 pop ds
 ret

.Hs_insertid:
 or cx,cx
 jz .Hs_putid
 mov bx,cx
 dec bx
 xor ax,ax
 mov al,[bx+16800]
 call .Hs_slotval
 cmp dx,[bp-158]
 ja .Hs_moveid
 jb .Hs_putid
 cmp ax,[bp-160]
 jbe .Hs_putid
.Hs_moveid:
 mov bx,cx
 dec bx
 mov al,[bx+16800]
 mov [bx+16801],al
 dec cx
 jmp .Hs_insertid
.Hs_putid:
 mov bx,cx
 mov al,[bp-156]
 mov [bx+16800],al
 ret
