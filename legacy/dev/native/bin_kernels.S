.intel_syntax noprefix
.code16
.arch i186
.section .text

f_magnitude_bins:
 push bp
 mov bp,sp
 sub sp,32
 push es
 mov word ptr [bp-2],0
 mov ax,1025
 cmp word ptr [bp+4],0
 je 1f
 mov ax,2049
1: mov [bp-4],ax
 mov word ptr [bp-12],0
 mov word ptr [bp-10],0
.MBloop:
 mov ax,0x3000
 mov es,ax
 mov si,[bp-2]
 shl si,2
 push word ptr es:[si+0x4002]
 push word ptr es:[si+0x4000]
 push word ptr es:[si+2]
 push word ptr es:[si]
 call f_hypotq
 add sp,8
 mov [bp-8],ax
 mov [bp-6],dx
 cmp word ptr [bp+4],0
 jne .MBphase
 cmp word ptr [bp+8],0
 je .MBsave0
 mov si,[bp-2]
 shl si,2
 push dx
 push ax
 push word ptr [si+30002]
 push word ptr [si+30000]
 call f_hypotq
 add sp,8
.MBsave0:
 mov si,[bp-2]
 shl si,2
 mov [si+30000],ax
 mov [si+30002],dx
 jmp .MBnext
.MBphase:
 cmp word ptr [bp+8],2
 jne .MBsave3
 mov ax,0x4000
 mov es,ax
 mov si,[bp-2]
 shl si,2
 push word ptr es:[si+0x4002]
 push word ptr es:[si+0x4000]
 push word ptr es:[si+2]
 push word ptr es:[si]
 call f_hypotq
 add sp,8
 push dx
 push ax
 push word ptr [bp-6]
 push word ptr [bp-8]
 call f_hypotq
 add sp,8
.MBsave3:
 mov si,[bp-2]
 shl si,2
 mov bx,0x5000
 mov es,bx
 mov es:[si+49176],ax
 mov es:[si+49178],dx
 cmp dx,[bp-10]
 jb .MBnext
 ja .MBmax
 cmp ax,[bp-12]
 jbe .MBnext
.MBmax:
 mov [bp-12],ax
 mov [bp-10],dx
.MBnext:
 inc word ptr [bp-2]
 mov ax,[bp-2]
 cmp ax,[bp-4]
 jb .MBloop
 mov ax,[bp-12]
 mov dx,[bp-10]
 pop es
 mov sp,bp
 pop bp
 ret

f_peak_list:
 push bp
 mov bp,sp
 sub sp,24
 push es
 mov ax,0x5000
 mov es,ax
 mov word ptr [bp-2],1
 mov word ptr [bp-4],1
 mov word ptr [bp-6],0
 mov word ptr [bp-8],0x5000
.PLloop:
 mov si,[bp-2]
 shl si,2
 mov ax,es:[si+49176]
 mov dx,es:[si+49178]
 mov bx,[bp-4]
 shl bx,2
 cmp dx,es:[bx+49178]
 jb .PLthreshold
 ja .PLnewmax
 cmp ax,es:[bx+49176]
 jbe .PLthreshold
.PLnewmax:
 mov bx,[bp-2]
 mov [bp-4],bx
.PLthreshold:
 cmp dx,[bp+6]
 jb .PLnext
 ja .PLneighbours
 cmp ax,[bp+4]
 jbe .PLnext
.PLneighbours:
 mov bx,si
 sub bx,8
 jns 2f
 xor bx,bx
2: call .PLcmp
 jc .PLnext
 mov bx,si
 sub bx,4
 call .PLcmp
 jc .PLnext
 mov bx,si
 add bx,4
 call .PLcmp
 jc .PLnext
 add bx,4
 cmp bx,8192
 jbe 3f
 mov bx,8192
3: call .PLcmp
 jc .PLnext
 mov bx,[bp-8]
 mov cx,[bp-2]
 mov [bx],cx
 mov word ptr [bx+2],0
 add word ptr [bp-8],4
 inc word ptr [bp-6]
.PLnext:
 inc word ptr [bp-2]
 cmp word ptr [bp-2],2048
 jb .PLloop
 mov ax,[bp-6]
 test ax,ax
 jnz .PLret
 mov ax,[bp-4]
 mov [0x5000],ax
 mov word ptr [0x5002],0
 mov ax,1
.PLret:
 xor dx,dx
 pop es
 mov sp,bp
 pop bp
 ret
.PLcmp:
 cmp dx,es:[bx+49178]
 jne 4f
 cmp ax,es:[bx+49176]
4: ret

f_peak_owner:
 push bp
 mov bp,sp
 push es
 mov ax,0x5000
 mov es,ax
 mov si,0x5000
 mov di,0
 mov bx,[si]
 mov dx,10000
 mov cx,[bp+4]
 dec cx
 jz .POloop
 mov dx,[si+4]
.POloop:
 mov ax,bx
 add ax,dx
 push di
 shr di,1
 cmp di,ax
 pop di
 jbe .POwrite
 test cx,cx
 jz .POwrite
 add si,4
 mov bx,dx
 dec cx
 mov dx,10000
 jz .POloop
 mov dx,[si+4]
 jmp .POloop
.POwrite:
 push bx
 shl bx,2
 mov ax,es:[bx+8196]
 mov bx,es:[bx+8198]
 mov es:[di],ax
 mov es:[di+2],bx
 pop bx
 add di,4
 cmp di,8196
 jb .POloop
 xor ax,ax
 mov es:[0],ax
 mov es:[2],ax
 mov es:[8192],ax
 mov es:[8194],ax
 xor dx,dx
 pop es
 pop bp
 ret

f_export_block:
 push bp
 mov bp,sp
 sub sp,48
 mov ax,[bp+4]
 mov [bp-2],ax
 mov si,0x3800
.EBloop:
 mov ax,[si]
 mov dx,[si+2]
 mov cx,[bp+8]
 cmp cx,32768
 je .EBunity
 call qmul_reg
.EBunity:
 xor di,di
 test dx,dx
 jns 5f
 inc di
 neg ax
 adc dx,0
 neg dx
5: add ax,128
 adc dx,0
 mov al,ah
 mov ah,dl
 mov dl,dh
 xor dh,dh
 test di,di
 jz .EBpos
 test dx,dx
 jnz .EBmin
 cmp ax,32768
 ja .EBmin
 neg ax
 jmp .EBstore
.EBmin:
 mov ax,0x8000
 jmp .EBstore
.EBpos:
 test dx,dx
 jnz .EBmax
 cmp ax,32767
 jbe .EBstore
.EBmax:
 mov ax,32767
.EBstore:
 cwd
 mov [si],ax
 mov [si+2],dx
 add si,4
 dec word ptr [bp-2]
 jnz .EBloop
 mov sp,bp
 pop bp
 xor ax,ax
 xor dx,dx
 ret
