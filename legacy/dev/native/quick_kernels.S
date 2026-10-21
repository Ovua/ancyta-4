.intel_syntax noprefix
.code16
.arch i186
.section .text
.equ QOV,0x204
.equ QEND,0x206
.equ QER32,0x210
.equ QER16,0x214
.equ QER4,0x218
.equ QFADE,0x250
f_packring:
 push bp
 mov bp,sp
 push es
 mov ax,[bp+4]
 shl ax,12
 add ax,0x3000
 mov es,ax
 mov di,[bp+8]
 shl di,1
 mov cx,[bp+12]
 mov si,0x3800
.Qpack:
 mov ax,[si+1]
 mov es:[di],ax
 add si,4
 add di,2
 loop .Qpack
 pop es
 pop bp
 xor ax,ax
 xor dx,dx
 ret
f_copyout:
 push bp
 mov bp,sp
 mov cx,[bp+4]
 mov si,0x3800
.Qident:
 mov ax,[si+1]
 cwd
 mov [si],ax
 mov [si+2],dx
 add si,4
 loop .Qident
 pop bp
 xor ax,ax
 xor dx,dx
 ret
f_guide:
 push bp
 mov bp,sp
 sub sp,16
 push es
 push ds
 mov ax,[bp+12]
 mov [QOV],ax
 add ax,0x4000
 mov [QEND],ax
 mov word ptr [bp-2],0
 mov ax,0x6000
 mov es,ax
 cmp word ptr [bp+16],2
 jne .Qchosen
 xor bx,bx
 xor cx,cx
 xor si,si
 mov di,[bp+12]
 shl di,1
.Qchoose:
 mov ax,es:[si]
 cwd
 xor ax,dx
 sub ax,dx
 shr ax,8
 add bx,ax
 mov ax,es:[si+0x1000]
 cwd
 xor ax,dx
 sub ax,dx
 shr ax,8
 add cx,ax
 add si,32
 cmp si,di
 jb .Qchoose
 cmp cx,bx
 jbe .Qchosen
 mov word ptr [bp-2],1
.Qchosen:
 xor bx,bx
 mov si,[bp-2]
 shl si,12
 mov di,[bp+12]
 shl di,1
 add di,si
.Qpeakref:
 mov ax,es:[si]
 cwd
 xor ax,dx
 sub ax,dx
 cmp ax,bx
 jbe .Qpkrefnext
 mov bx,ax
.Qpkrefnext:
 add si,16
 cmp si,di
 jb .Qpeakref
 mov ax,[bp-2]
 shl ax,12
 add ax,0x3000
 mov [bp-8],ax
 mov es,ax
 mov si,[bp+4]
 shl si,1
 mov di,[bp+8]
 sub di,[bp+4]
 add di,[bp+12]
 mov [bp-10],di
 add di,7
 shr di,3
.Qpeaknew:
 mov ax,es:[si]
 cwd
 xor ax,dx
 sub ax,dx
 cmp ax,bx
 jbe .Qpknewnext
 mov bx,ax
.Qpknewnext:
 add si,16
 dec di
 jnz .Qpeaknew
 mov [bp-4],bx
 xor cx,cx
.Qfindshift:
 cmp bx,128
 jbe .Qshiftready
 shr bx,1
 inc cx
 jmp .Qfindshift
.Qshiftready:
 mov [bp-6],cx
 mov ax,0x5000
 mov es,ax
 mov ax,[bp-8]
 mov ds,ax
 mov si,ss:[bp+4]
 shl si,1
 xor di,di
 mov dx,ss:[bp-10]
 call .Qquantize
 mov ax,0x6000
 mov ds,ax
 mov si,ss:[bp-2]
 shl si,12
 mov di,0x4000
 mov dx,ss:[bp+12]
 call .Qquantize
 pop ds
 mov cx,32
 call .Qrefenergy
 mov [QER32],ax
 mov [QER32+2],dx
 mov cx,16
 call .Qrefenergy
 mov [QER16],ax
 mov [QER16+2],dx
 mov cx,4
 call .Qrefenergy
 mov [QER4],ax
 mov [QER4+2],dx
 mov di,0x300
 mov cx,52
.Qreset_energy:
 mov word ptr [di],-1
 add di,6
 loop .Qreset_energy
 mov ax,[bp-4]
 xor dx,dx
 pop es
 mov sp,bp
 pop bp
 ret
.Qrefenergy:
 mov si,0x4000
 xor bx,bx
 xor dx,dx
.Qreloop:
 mov al,es:[si]
 imul al
 add bx,ax
 adc dx,0
 add si,cx
 cmp si,[QEND]
 jb .Qreloop
 mov ax,bx
 ret

.Qquantize:
 cmp cl,8
 je .Qq8
 cmp dx,4
 jb .Qqtail
.Qq4:
 mov ax,[si+0]
 sar ax,cl
 cmp ax,127
 jle .Qqmin0
 mov ax,127
.Qqmin0:
 cmp ax,-128
 jge .Qqput0
 mov ax,-128
.Qqput0:
 stosb
 mov ax,[si+2]
 sar ax,cl
 cmp ax,127
 jle .Qqmin1
 mov ax,127
.Qqmin1:
 cmp ax,-128
 jge .Qqput1
 mov ax,-128
.Qqput1:
 stosb
 mov ax,[si+4]
 sar ax,cl
 cmp ax,127
 jle .Qqmin2
 mov ax,127
.Qqmin2:
 cmp ax,-128
 jge .Qqput2
 mov ax,-128
.Qqput2:
 stosb
 mov ax,[si+6]
 sar ax,cl
 cmp ax,127
 jle .Qqmin3
 mov ax,127
.Qqmin3:
 cmp ax,-128
 jge .Qqput3
 mov ax,-128
.Qqput3:
 stosb
 add si,8
 sub dx,4
 cmp dx,4
 jae .Qq4
.Qqtail:
 test dx,dx
 jz .Qqreturn
.Qqone:
 mov ax,[si]
 sar ax,cl
 cmp ax,127
 jle .Qqtmin
 mov ax,127
.Qqtmin:
 cmp ax,-128
 jge .Qqtput
 mov ax,-128
.Qqtput:
 stosb
 add si,2
 dec dx
 jnz .Qqone
.Qqreturn:
 ret
.Qq8:
 cmp dx,4
 jb .Qq8tail
.Qq8four:
 mov al,[si+1]
 stosb
 mov al,[si+3]
 stosb
 mov al,[si+5]
 stosb
 mov al,[si+7]
 stosb
 add si,8
 sub dx,4
 cmp dx,4
 jae .Qq8four
.Qq8tail:
 test dx,dx
 jz .Qqreturn
.Qq8one:
 mov al,[si+1]
 stosb
 add si,2
 dec dx
 jnz .Qq8one
 ret

f_corr:
 push bp
 mov bp,sp
 sub sp,8
 push es
 mov ax,0x5000
 mov es,ax

 mov bx,[bp+4]
 mov cx,[bp+8]
 call .Qenergy
 mov [bp-4],ax
 mov [bp-2],dx
 mov word ptr [bp-6],0
 mov si,0x4000
 mov di,[bp+4]
 xor bx,bx
 xor cx,cx
 cmp word ptr [QOV],128
 jb .Qdotsmall
 cmp word ptr [bp+8],32
 je .Qdot32
 cmp word ptr [bp+8],16
 je .Qdot16
 jmp .Qdot4
.Qdot32:
 mov al,es:[si+0]
 imul byte ptr es:[di+0]
 cwd
 add bx,ax
 adc cx,dx
 mov al,es:[si+32]
 imul byte ptr es:[di+32]
 cwd
 add bx,ax
 adc cx,dx
 mov al,es:[si+64]
 imul byte ptr es:[di+64]
 cwd
 add bx,ax
 adc cx,dx
 mov al,es:[si+96]
 imul byte ptr es:[di+96]
 cwd
 add bx,ax
 adc cx,dx
 add si,128
 add di,128
 cmp si,[QEND]
 jb .Qdot32
 jmp .Qdotdone
.Qdot16:
 mov al,es:[si+0]
 imul byte ptr es:[di+0]
 cwd
 add bx,ax
 adc cx,dx
 mov al,es:[si+16]
 imul byte ptr es:[di+16]
 cwd
 add bx,ax
 adc cx,dx
 mov al,es:[si+32]
 imul byte ptr es:[di+32]
 cwd
 add bx,ax
 adc cx,dx
 mov al,es:[si+48]
 imul byte ptr es:[di+48]
 cwd
 add bx,ax
 adc cx,dx
 add si,64
 add di,64
 cmp si,[QEND]
 jb .Qdot16
 jmp .Qdotdone
.Qdot4:
 mov al,es:[si+0]
 imul byte ptr es:[di+0]
 cwd
 add bx,ax
 adc cx,dx
 mov al,es:[si+4]
 imul byte ptr es:[di+4]
 cwd
 add bx,ax
 adc cx,dx
 mov al,es:[si+8]
 imul byte ptr es:[di+8]
 cwd
 add bx,ax
 adc cx,dx
 mov al,es:[si+12]
 imul byte ptr es:[di+12]
 cwd
 add bx,ax
 adc cx,dx
 add si,16
 add di,16
 cmp si,[QEND]
 jb .Qdot4
 jmp .Qdotdone
.Qdotsmall:
 mov al,es:[si]
 imul byte ptr es:[di]
 cwd
 add bx,ax
 adc cx,dx
 mov dx,[bp+8]
 add si,dx
 add di,dx
 cmp si,[QEND]
 jb .Qdotsmall
.Qdotdone:
 cmp word ptr [bp+8],32
 jne .Qref16
 mov si,QER32
 jmp .Qaddref
.Qref16:
 mov si,QER16
 cmp word ptr [bp+8],16
 je .Qaddref
 mov si,QER4
.Qaddref:
 mov ax,[si]
 mov dx,[si+2]
 add ax,[bp-4]
 adc dx,[bp-2]
 mov si,ax
 mov di,dx
 or ax,dx
 jz .Qcorrzero
 test cx,cx
 jns .Qcorrpositive
 neg bx
 adc cx,0
 neg cx
 mov word ptr [bp-6],1
.Qcorrpositive:
 test di,di
 jz .Qcorrcalc
.Qcorrscale:
 shr di,1
 rcr si,1
 shr cx,1
 rcr bx,1
 test di,di
 jnz .Qcorrscale
.Qcorrcalc:
 mov ax,bx
 mov dx,bx
 shr dx,1
 shl ax,15
 div si
 cmp word ptr [bp-6],0
 je .Qcorrout
 neg ax
 jmp .Qcorrout
.Qcorrzero:
 xor ax,ax
.Qcorrout:
 cwd
 pop es
 mov sp,bp
 pop bp
 ret

.Qenergy:
 push bp
 mov bp,sp
 sub sp,12
 mov [bp-2],bx
 mov [bp-4],cx
 mov ax,cx
 dec ax
 and ax,bx
 cmp cx,32
 je .QEindex
 add ax,32
 cmp cx,16
 je .QEindex
 add ax,16
.QEindex:
 mov si,ax
 shl ax,1
 add ax,si
 shl ax,1
 add ax,0x300
 mov [bp-6],ax
 mov di,ax
 mov si,[di]
 cmp si,-1
 je .QEfull
 mov ax,bx
 sub ax,si
 jz .QEexisting
 jns .QEforward_check
 neg ax
 cmp ax,[QOV]
 jae .QEfull
 jmp .QEbackward
.QEforward_check:
 cmp ax,[QOV]
 jae .QEfull

 mov bx,[di+2]
 mov cx,[di+4]
 mov di,si
 add di,[QOV]
 mov dx,[bp-4]
.QEright:
 mov al,es:[si]
 imul al
 sub bx,ax
 sbb cx,0
 mov al,es:[di]
 imul al
 add bx,ax
 adc cx,0
 add si,dx
 add di,dx
 cmp si,[bp-2]
 jb .QEright
 jmp .QEsave
.QEbackward:
 mov [bp-8],si
 mov si,[bp-2]
 mov bx,[di+2]
 mov cx,[di+4]
 mov di,si
 add di,[QOV]
 mov dx,[bp-4]
.QEleft:
 mov al,es:[si]
 imul al
 add bx,ax
 adc cx,0
 mov al,es:[di]
 imul al
 sub bx,ax
 sbb cx,0
 add si,dx
 add di,dx
 cmp si,[bp-8]
 jb .QEleft
 jmp .QEsave
.QEfull:
 mov si,[bp-2]
 mov di,si
 add di,[QOV]
 xor bx,bx
 xor cx,cx
 mov dx,[bp-4]
.QEsum:
 mov al,es:[si]
 imul al
 add bx,ax
 adc cx,0
 add si,dx
 cmp si,di
 jb .QEsum
.QEsave:
 mov di,[bp-6]
 mov ax,[bp-2]
 mov [di],ax
 mov [di+2],bx
 mov [di+4],cx
 mov ax,bx
 mov dx,cx
 jmp .QEreturn
.QEexisting:
 mov ax,[di+2]
 mov dx,[di+4]
.QEreturn:
 mov sp,bp
 pop bp
 ret

f_setfade:
 push bp
 mov bp,sp
 sub sp,6
 mov cx,[bp+4]
 cmp cx,[QFADE]
 je .Qfadeout
 mov [QFADE],cx
 test cx,cx
 jz .Qfadeout
 cmp cx,1
 jne .Qfadenormal
 mov word ptr [0x6000],16384
 mov word ptr [0x7000],16384
 jmp .Qfadeout
.Qfadenormal:
 dec cx
 mov [bp-2],cx
 xor dx,dx
 mov ax,2047
 div cx
 mov [bp-4],ax
 mov [bp-6],dx
 xor bx,bx
 xor dx,dx
 mov di,0x6000
 mov cx,[bp+4]
.Qfadeloop:
 mov si,bx
 shl si,1
 mov ax,cs:[si+q_cosfade]
 mov [di],ax
 mov [di+0x1000],ax
 add di,2
 add bx,[bp-4]
 add dx,[bp-6]
 cmp dx,[bp-2]
 jb .Qfadenext
 sub dx,[bp-2]
 inc bx
.Qfadenext:
 loop .Qfadeloop
.Qfadeout:
 mov sp,bp
 pop bp
 xor ax,ax
 xor dx,dx
 ret
f_render:
 push bp
 mov bp,sp
 sub sp,12
 push ds
 push es
 mov ax,[bp+4]
 shl ax,12
 mov bx,ax
 add ax,0x3000
 mov es,ax
 mov ax,0x6000
 mov ds,ax
 mov ax,ss:[bp+12]
 shl ax,1
 add bx,ax
 mov si,ss:[bp+8]
 add si,ss:[bp+12]
 shl si,1
 mov di,0x3800
 mov cx,ss:[bp+16]
 mov ss:[bp-6],cx
 mov ax,ss:[bp+20]
 sub ax,ss:[bp+12]
 jle .Qraw
 cmp ax,cx
 jbe .Qmixedcount
 mov ax,cx
.Qmixedcount:
 mov ss:[bp-8],ax
 sub ss:[bp-6],ax
 cmp word ptr ss:[bp-8],4
 jb .Qmixsingle
.Qmixfour:
 mov cx,ss:[bx+0x6000+0]
 mov ax,es:[si+0]
 sub ax,[bx+0]
 jo .Qwide_four0
 imul cx
.Qround_four0:
 add ax,8192
 adc dx,0
 shl ax,1
 rcl dx,1
 shl ax,1
 rcl dx,1
 mov ax,dx
 add ax,[bx+0]
 mov ss:[di+0],ax
 mov cx,ss:[bx+0x6000+2]
 mov ax,es:[si+2]
 sub ax,[bx+2]
 jo .Qwide_four1
 imul cx
.Qround_four1:
 add ax,8192
 adc dx,0
 shl ax,1
 rcl dx,1
 shl ax,1
 rcl dx,1
 mov ax,dx
 add ax,[bx+2]
 mov ss:[di+2],ax
 mov cx,ss:[bx+0x6000+4]
 mov ax,es:[si+4]
 sub ax,[bx+4]
 jo .Qwide_four2
 imul cx
.Qround_four2:
 add ax,8192
 adc dx,0
 shl ax,1
 rcl dx,1
 shl ax,1
 rcl dx,1
 mov ax,dx
 add ax,[bx+4]
 mov ss:[di+4],ax
 mov cx,ss:[bx+0x6000+6]
 mov ax,es:[si+6]
 sub ax,[bx+6]
 jo .Qwide_four3
 imul cx
.Qround_four3:
 add ax,8192
 adc dx,0
 shl ax,1
 rcl dx,1
 shl ax,1
 rcl dx,1
 mov ax,dx
 add ax,[bx+6]
 mov ss:[di+6],ax
 add di,8
 add bx,8
 add si,8
 sub word ptr ss:[bp-8],4
 cmp word ptr ss:[bp-8],4
 jae .Qmixfour
.Qmixsingle:
 cmp word ptr ss:[bp-8],0
 je .Qraw
.Qmixone:
 mov cx,ss:[bx+0x6000+0]
 mov ax,es:[si+0]
 sub ax,[bx+0]
 jo .Qwide_one
 imul cx
.Qround_one:
 add ax,8192
 adc dx,0
 shl ax,1
 rcl dx,1
 shl ax,1
 rcl dx,1
 mov ax,dx
 add ax,[bx+0]
 mov ss:[di+0],ax
 add di,2
 add bx,2
 add si,2
 dec word ptr ss:[bp-8]
 jnz .Qmixone
.Qraw:
 mov cx,ss:[bp-6]
 jcxz .Qrenderdone

 push ds
 push es
 mov ax,es
 mov ds,ax
 push ss
 pop es
 cld
 rep movsw
 pop es
 pop ds
.Qrenderdone:
 pop es
 pop ds
 mov sp,bp
 pop bp
 xor ax,ax
 xor dx,dx
 ret
.Qwide_four0:
 test ax,ax
 js .Qwidepos_four0
 imul cx
 sub dx,cx
 jmp .Qround_four0
.Qwidepos_four0:
 imul cx
 add dx,cx
 jmp .Qround_four0
.Qwide_four1:
 test ax,ax
 js .Qwidepos_four1
 imul cx
 sub dx,cx
 jmp .Qround_four1
.Qwidepos_four1:
 imul cx
 add dx,cx
 jmp .Qround_four1
.Qwide_four2:
 test ax,ax
 js .Qwidepos_four2
 imul cx
 sub dx,cx
 jmp .Qround_four2
.Qwidepos_four2:
 imul cx
 add dx,cx
 jmp .Qround_four2
.Qwide_four3:
 test ax,ax
 js .Qwidepos_four3
 imul cx
 sub dx,cx
 jmp .Qround_four3
.Qwidepos_four3:
 imul cx
 add dx,cx
 jmp .Qround_four3
.Qwide_one:
 test ax,ax
 js .Qwidepos_one
 imul cx
 sub dx,cx
 jmp .Qround_one
.Qwidepos_one:
 imul cx
 add dx,cx
 jmp .Qround_one

f_tail:
 push bp
 mov bp,sp
 sub sp,4
 push ds
 push es
 mov ax,[bp+16]
 mov dx,[bp+18]
 sub ax,[bp+8]
 sbb dx,[bp+10]
 test dx,dx
 js .Qnovalid
 cmp dx,0
 ja .Qallvalid
 cmp ax,[bp+12]
 jae .Qallvalid
 jmp .Qvalidset
.Qnovalid:
 xor ax,ax
 jmp .Qvalidset
.Qallvalid:
 mov ax,[bp+12]
.Qvalidset:
 mov cx,ax
 mov ax,[bp+12]
 sub ax,cx
 mov [bp-2],ax
 mov ax,[bp+4]
 shl ax,12
 mov di,ax
 add ax,0x3000
 mov ds,ax
 mov ax,0x6000
 mov es,ax
 mov si,ss:[bp+8]
 shl si,1
 cld
 rep movsw
 mov bx,ss:[bp+16]
 dec bx
 shl bx,1
 mov ax,[bx]
 mov cx,ss:[bp-2]
 rep stosw
 pop es
 pop ds
 mov sp,bp
 pop bp
 xor ax,ax
 xor dx,dx
 ret
