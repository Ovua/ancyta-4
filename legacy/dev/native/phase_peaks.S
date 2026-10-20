.intel_syntax noprefix
.code16
.arch i186
.section .text

f_update_peaks:
 push bp
 mov bp,sp
 sub sp,64
 push es
 mov word ptr [bp-2],0
.UPloop:
 mov si,[bp-2]
 shl si,2
 mov bx,[si+0x5000]
 mov [bp-4],bx
 shl bx,2
 mov [bp-6],bx
 mov ax,0x3000
 mov es,ax
 mov ax,es:[bx]
 mov dx,es:[bx+2]
 mov [bp-10],ax
 mov [bp-8],dx
 mov ax,es:[bx+0x4000]
 mov dx,es:[bx+0x4002]
 mov [bp-14],ax
 mov [bp-12],dx
 mov word ptr [bp-16],0
 cmp word ptr [bp+12],2
 jne .UPguideok
 push word ptr [bp-12]
 push word ptr [bp-14]
 push word ptr [bp-8]
 push word ptr [bp-10]
 call f_hypotq
 add sp,8
 mov [bp-20],ax
 mov [bp-18],dx
 mov ax,0x4000
 mov es,ax
 mov bx,[bp-6]
 mov ax,es:[bx]
 mov dx,es:[bx+2]
 mov [bp-24],ax
 mov [bp-22],dx
 mov ax,es:[bx+0x4000]
 mov dx,es:[bx+0x4002]
 mov [bp-28],ax
 mov [bp-26],dx
 push dx
 push ax
 push word ptr [bp-22]
 push word ptr [bp-24]
 call f_hypotq
 add sp,8
 cmp dx,[bp-18]
 jb .UPguideok
 ja .UPright
 cmp ax,[bp-20]
 jbe .UPguideok
.UPright:
 mov word ptr [bp-16],0x4008
 mov ax,[bp-24]
 mov dx,[bp-22]
 mov [bp-10],ax
 mov [bp-8],dx
 mov ax,[bp-28]
 mov dx,[bp-26]
 mov [bp-14],ax
 mov [bp-12],dx
.UPguideok:
 push word ptr [bp-12]
 push word ptr [bp-14]
 push word ptr [bp-8]
 push word ptr [bp-10]
 call f_phase
 add sp,8
 mov [bp-32],ax
 mov [bp-30],dx
 mov ax,0x5000
 mov es,ax
 mov bx,[bp-6]
 add bx,[bp-16]
 push word ptr es:[bx+0x600e]
 push word ptr es:[bx+0x600c]
 push word ptr es:[bx+0x400a]
 push word ptr es:[bx+0x4008]
 call f_phase
 add sp,8
 mov bx,[bp-32]
 mov cx,[bp-30]
 sub bx,ax
 sbb cx,dx
 mov [bp-34],bx
 mov [bp-36],cx

 mov ax,[bp-4]
 mul word ptr [bp+8]
 mov bx,ax
 shl ax,12
 shr bx,4
 and bx,255
 sub [bp-34],ax
 sbb [bp-36],bx
 mov ax,[bp-34]
 mov dx,[bp-36]
 and dx,255
 test dx,128
 jz .UPdp_pos
 or dx,0xff00
.UPdp_pos:
 mov bx,[bp+8]
 idiv bx
 mov [bp-38],dx
 mov si,[0x68]
 sub si,bx
 imul si
 mov [bp-42],ax
 mov [bp-40],dx
 mov ax,[bp-38]
 imul si
 idiv bx
 cwd
 add [bp-42],ax
 adc [bp-40],dx
 mov ax,[bp-4]
 imul si
 mov bx,ax
 shl ax,12
 shr bx,4
 and bx,255
 add ax,[bp-42]
 adc bx,[bp-40]
 mov di,[bp-6]
 add ax,es:[di]
 adc bx,es:[di+2]
 and bx,255
 test bx,128
 jz .UPcorr_pos
 or bx,0xff00
.UPcorr_pos:
 mov es:[di+8196],ax
 mov es:[di+8198],bx
 inc word ptr [bp-2]
 mov ax,[bp-2]
 cmp ax,[bp+4]
 jb .UPloop
 pop es
 mov sp,bp
 pop bp
 xor ax,ax
 xor dx,dx
 ret
