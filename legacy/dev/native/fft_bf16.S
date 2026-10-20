.intel_syntax noprefix
.code16
.arch i186
.section .text

.macro R4ROT co, si, ha, dest
 mov ax,[di+0xa000]
 mov bx,[di+0xa002]
 cmp word ptr [bp+\si],0
 jne .Rrot_notunit\@

 mov [bp+\dest],ax
 mov [bp+\dest+2],bx
 jmp .Rrot_done\@
.Rrot_notunit\@:
 cmp word ptr [bp+\co],0
 jne .Rrot_generic\@
 mov cx,ax
 mov ax,bx
 cmp word ptr [bp+\si],0
 jg .Rrot_plus_i\@
 neg cx
 jmp .Rrot_i_store\@
.Rrot_plus_i\@:
 neg ax
.Rrot_i_store\@:
 mov [bp+\dest],ax
 mov [bp+\dest+2],cx
 jmp .Rrot_done\@
.Rrot_generic\@:
 mov [bp-100],ax
 mov [bp-102],bx
 imul word ptr [bp+\co]
 add ax,16384
 adc dx,0
 shl ax,1
 rcl dx,1
 mov [bp-104],dx
 mov ax,[bp-102]
 imul word ptr [bp+\si]
 add ax,16384
 adc dx,0
 shl ax,1
 rcl dx,1
 mov bx,[bp-104]
 mov cx,bx
 sub bx,dx
 add cx,dx
 mov [bp+\dest],bx
 mov [bp-106],cx
 mov ax,[bp-100]
 add ax,[bp-102]
 imul word ptr [bp+\ha]
 add ax,8192
 adc dx,0
 shl ax,1
 rcl dx,1
 shl ax,1
 rcl dx,1
 sub dx,[bp-106]
 mov [bp+\dest+2],dx
.Rrot_done\@:
.endm
.macro R4PUT off
 mov [di+0xa000+\off],ax
 cwd
 xor ax,dx
 or cx,ax
.endm
f_fft:
 push bp
 mov bp,sp
 sub sp,112
 push es
 mov ax,[bp+4]
 shl ax,12
 add ax,0x2000
 mov es,ax
 mov cx,[bp+8]
 mov [bp-2],cx
 shl cx,2
 mov [bp-4],cx
 mov ax,[bp+12]
 mov [bp-6],ax
 mov word ptr [bp-8],0

 xor si,si
 xor bx,bx
 xor di,di
.BFmax32:
 mov ax,es:[si]
 mov dx,es:[si+2]
 test dx,dx
 jns 1f
 neg ax
 adc dx,0
 neg dx
1: cmp dx,di
 jb 2f
 ja 3f
 cmp ax,bx
 jbe 2f
3: mov bx,ax
 mov di,dx
2: mov ax,es:[si+0x4000]
 mov dx,es:[si+0x4002]
 test dx,dx
 jns 4f
 neg ax
 adc dx,0
 neg dx
4: cmp dx,di
 jb 5f
 ja 6f
 cmp ax,bx
 jbe 5f
6: mov bx,ax
 mov di,dx
5: add si,4
 cmp si,[bp-4]
 jb .BFmax32
 xor cx,cx
.BFinitnorm:
 test di,di
 jnz 7f
 cmp bx,6143
 jbe .BFpack
7: shr di,1
 rcr bx,1
 inc cx
 jmp .BFinitnorm
.BFpack:
 mov [bp-38],bx
 mov [bp-8],cx
 xor si,si
 mov di,0xa000
.BFpackloop:
 mov ax,es:[si]
 mov dx,es:[si+2]
 call .BFshift_in
 mov [di],ax
 mov ax,es:[si+0x4000]
 mov dx,es:[si+0x4002]
 call .BFshift_in
 mov [di+2],ax
 add si,4
 add di,4
 cmp si,[bp-4]
 jb .BFpackloop

 mov si,4
 xor di,di
.BFrev:
 mov bx,[bp-4]
 shr bx,1
.BFrevbit:
 test di,bx
 jz .BFrevend
 xor di,bx
 shr bx,1
 jmp .BFrevbit
.BFrevend:
 xor di,bx
 cmp si,di
 jae .BFrevnext
 mov ax,[si+0xa000]
 xchg ax,[di+0xa000]
 mov [si+0xa000],ax
 mov ax,[si+0xa002]
 xchg ax,[di+0xa002]
 mov [si+0xa002],ax
.BFrevnext:
 add si,4
 cmp si,[bp-4]
 jb .BFrev

 mov ax,[bp-2]
 xor cx,cx
.R4log:
 shr ax,1
 jz .R4logdone
 inc cx
 jmp .R4log
.R4logdone:
 mov [bp-36],cx
 mov word ptr [bp-18],4
 test cx,1
 jz .R4stage
 xor si,si
 xor cx,cx
.R2initial:
 mov ax,[si+0xa000]
 mov bx,[si+0xa004]
 mov dx,ax
 add ax,bx
 sub dx,bx
 mov [si+0xa000],ax
 mov [si+0xa004],dx
 mov bx,dx
 cwd
 xor ax,dx
 or cx,ax
 mov ax,bx
 cwd
 xor ax,dx
 or cx,ax
 mov ax,[si+0xa002]
 mov bx,[si+0xa006]
 mov dx,ax
 add ax,bx
 sub dx,bx
 mov [si+0xa002],ax
 mov [si+0xa006],dx
 mov bx,dx
 cwd
 xor ax,dx
 or cx,ax
 mov ax,bx
 cwd
 xor ax,dx
 or cx,ax
 add si,8
 cmp si,[bp-4]
 jb .R2initial
 mov [bp-38],cx
 mov word ptr [bp-18],8
.R4stage:
 mov ax,[bp-18]
 shl ax,2
 mov [bp-10],ax
 cmp ax,[bp-4]
 ja .R4done
 mov bx,[bp-38]
 xor cx,cx
.R4scale:
 cmp bx,6143
 jbe .R4scaled
 shr bx,1
 inc cx
 jmp .R4scale
.R4scaled:
 jcxz .R4noshift
 add [bp-8],cx
 xor si,si
.R4shift:
 sar word ptr [si+0xa000],cl
 add si,2
 cmp si,[bp-4]
 jb .R4shift
.R4noshift:
 mov word ptr [bp-38],0

 mov ax,32768
 xor dx,dx
 div word ptr [bp-10]
 mov [bp-14],ax
 mov word ptr [bp-16],0
 mov word ptr [bp-20],0
.R4twiddle:
 mov ax,[bp-20]
 shl ax,1
 mov bx,ax
 and bx,8191
 mov di,-48
 call .R4coeff
 mov bx,[bp-20]
 mov di,-54
 call .R4coeff
 mov ax,[bp-20]
 mov bx,ax
 shl ax,1
 add bx,ax
 and bx,8191
 mov di,-60
 call .R4coeff
 mov si,[bp-16]
.R4butterfly:
 mov di,si
 add di,[bp-18]
 R4ROT -48,-46,-44,-68
 add di,[bp-18]
 R4ROT -54,-52,-50,-72
 add di,[bp-18]
 R4ROT -60,-58,-56,-76

 mov ax,[si+0xa000]
 mov dx,ax
 add ax,[bp-68]
 sub dx,[bp-68]
 mov [bp-80],ax
 mov [bp-84],dx
 mov ax,[si+0xa002]
 mov dx,ax
 add ax,[bp-66]
 sub dx,[bp-66]
 mov [bp-78],ax
 mov [bp-82],dx
 mov ax,[bp-72]
 mov dx,ax
 add ax,[bp-76]
 sub dx,[bp-76]
 mov [bp-88],ax
 mov [bp-92],dx
 mov ax,[bp-70]
 mov dx,ax
 add ax,[bp-74]
 sub dx,[bp-74]
 mov [bp-86],ax
 mov [bp-90],dx
 cmp word ptr [bp-6],0
 je .R4signok
 neg word ptr [bp-92]
 neg word ptr [bp-90]
.R4signok:
 xor cx,cx
 mov di,si
 mov ax,[bp-80]
 add ax,[bp-88]
 R4PUT 0
 mov ax,[bp-78]
 add ax,[bp-86]
 R4PUT 2
 add di,[bp-18]
 mov ax,[bp-84]
 add ax,[bp-90]
 R4PUT 0
 mov ax,[bp-82]
 sub ax,[bp-92]
 R4PUT 2
 add di,[bp-18]
 mov ax,[bp-80]
 sub ax,[bp-88]
 R4PUT 0
 mov ax,[bp-78]
 sub ax,[bp-86]
 R4PUT 2
 add di,[bp-18]
 mov ax,[bp-84]
 sub ax,[bp-90]
 R4PUT 0
 mov ax,[bp-82]
 add ax,[bp-92]
 R4PUT 2
 or [bp-38],cx
 add si,[bp-10]
 cmp si,[bp-4]
 jb .R4butterfly
 mov ax,[bp-14]
 add [bp-20],ax
 add word ptr [bp-16],4
 mov ax,[bp-16]
 cmp ax,[bp-18]
 jb .R4twiddle
 shl word ptr [bp-18],2
 jmp .R4stage
.R4coeff:

 mov cx,bx
 and bx,4095
 mov ax,cs:[fft_cos+bx]
 test cx,4096
 jz .R4cos_ok
 neg ax
.R4cos_ok:
 mov [bp+di],ax
 mov ax,cs:[fft_sin+bx]
 test cx,4096
 jz .R4sin_ok
 neg ax
.R4sin_ok:
 cmp word ptr [bp-6],0
 jne .R4positive
 neg ax
.R4positive:
 mov [bp+di+2],ax
 cwd
 mov bx,[bp+di]
 mov cx,bx
 sar cx,15
 add ax,bx
 adc dx,cx
 sar dx,1
 rcr ax,1
 mov [bp+di+4],ax
 ret
.R4done:
 mov ax,[bp-8]
 cmp word ptr [bp-6],0
 jne .BFoutshift
 sub ax,[bp-36]
.BFoutshift:
 mov [bp-28],ax
 xor si,si
.BFout:
 mov ax,[si+0xa000]
 call .BFshift_out
 mov es:[si],ax
 mov es:[si+2],dx
 mov ax,[si+0xa002]
 call .BFshift_out
 mov es:[si+0x4000],ax
 mov es:[si+0x4002],dx
 add si,4
 cmp si,[bp-4]
 jb .BFout
 pop es
 mov sp,bp
 pop bp
 xor ax,ax
 xor dx,dx
 ret
.BFshift_in:
 mov cx,[bp-8]
 jcxz 2f
 cmp cx,16
 jb 1f
 mov ax,dx
 sub cx,16
 sar ax,cl
 ret
1: shr ax,cl
 mov bx,cx
 mov cx,16
 sub cx,bx
 shl dx,cl
 or ax,dx
2: ret
.BFshift_out:
 cwd
 mov cx,[bp-28]
 test cx,cx
 jz 2f
 js 3f
 cmp cx,16
 jae 4f
 mov bx,ax
 shl ax,cl
 shl dx,cl
 mov di,cx
 mov cx,16
 sub cx,di
 shr bx,cl
 or dx,bx
 ret
3: neg cx
 cmp cx,15
 jbe 5f
 mov ax,dx
 ret
5: sar ax,cl
 cwd
 ret
4: mov dx,ax
 xor ax,ax
 sub cx,16
 shl dx,cl
2: ret
