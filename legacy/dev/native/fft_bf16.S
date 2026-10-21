.intel_syntax noprefix
.code16
.arch i186
.section .text

.macro R4VALUE co, si, ha, shift
 mov ax,[di]
 mov bx,[di+2]
 .if \shift
 sar ax,\shift
 sar bx,\shift
 .endif
 cmp word ptr [bp+\si],0
 jne .Rv_notunit\@
 mov dx,bx
 mov bx,ax
 jmp .Rv_done\@
.Rv_notunit\@:
 cmp word ptr [bp+\co],0
 jne .Rv_generic\@
 mov dx,ax
 cmp word ptr [bp+\si],0
 jg .Rv_plusi\@
 neg dx
 jmp .Rv_done\@
.Rv_plusi\@:
 neg bx
 jmp .Rv_done\@
.Rv_generic\@:
 mov cx,ax
 add cx,bx
 imul word ptr [bp+\co]
 add ax,16384
 adc dx,0
 shl ax,1
 rcl dx,1
 mov [bp-100],dx
 mov ax,bx
 imul word ptr [bp+\si]
 add ax,16384
 adc dx,0
 shl ax,1
 rcl dx,1
 mov ax,cx
 mov bx,[bp-100]
 mov cx,bx
 add cx,dx
 sub bx,dx
 imul word ptr [bp+\ha]
 add ax,8192
 adc dx,0
 shl ax,1
 rcl dx,1
 shl ax,1
 rcl dx,1
 sub dx,cx
.Rv_done\@:
.endm

.macro R4GEN co, si, ha, shift
 mov ax,[di]
 mov bx,[di+2]
 .if \shift
 sar ax,\shift
 sar bx,\shift
 .endif
 mov cx,ax
 add cx,bx
 imul word ptr [bp+\co]
 add ax,16384
 adc dx,0
 shl ax,1
 rcl dx,1
 mov [bp-100],dx
 mov ax,bx
 imul word ptr [bp+\si]
 add ax,16384
 adc dx,0
 shl ax,1
 rcl dx,1
 mov ax,cx
 mov bx,[bp-100]
 mov cx,bx
 add cx,dx
 sub bx,dx
 imul word ptr [bp+\ha]
 add ax,8192
 adc dx,0
 shl ax,1
 rcl dx,1
 shl ax,1
 rcl dx,1
 sub dx,cx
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
 mov ax,cx
 add ax,0xa000
 mov [bp-112],ax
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
 cmp word ptr [bp-2],2048
 jne .BFfallback_pack
 mov bx,cx
 shl bx,1
 xor si,si
 xor cx,cx
 jmp word ptr cs:[bx+.BFpack_dispatch]
.BFpack0:
 mov bx,si
 shr bx,1
 mov di,cs:[bx+fft_rev2048]
 mov ax,es:[si+0]
 mov bx,es:[si+4096]
 mov dx,ax
 add ax,bx
 sub dx,bx
 mov [di+40960],ax
 mov [di+40964],dx
 mov bx,dx
 cwd
 xor ax,dx
 or cx,ax
 mov ax,bx
 cwd
 xor ax,dx
 or cx,ax
 mov ax,es:[si+16384]
 mov bx,es:[si+20480]
 mov dx,ax
 add ax,bx
 sub dx,bx
 mov [di+40962],ax
 mov [di+40966],dx
 mov bx,dx
 cwd
 xor ax,dx
 or cx,ax
 mov ax,bx
 cwd
 xor ax,dx
 or cx,ax
 add si,4
 cmp si,4096
 jb .BFpack0
 mov [bp-38],cx
 mov word ptr [bp-36],11
 mov word ptr [bp-18],8
 jmp .R4stage

.BFpack1:
 mov bx,si
 shr bx,1
 mov di,cs:[bx+fft_rev2048]
 mov ax,es:[si+0]
 sar ax,1
 mov bx,es:[si+4096]
 sar bx,1
 mov dx,ax
 add ax,bx
 sub dx,bx
 mov [di+40960],ax
 mov [di+40964],dx
 mov bx,dx
 cwd
 xor ax,dx
 or cx,ax
 mov ax,bx
 cwd
 xor ax,dx
 or cx,ax
 mov ax,es:[si+16384]
 sar ax,1
 mov bx,es:[si+20480]
 sar bx,1
 mov dx,ax
 add ax,bx
 sub dx,bx
 mov [di+40962],ax
 mov [di+40966],dx
 mov bx,dx
 cwd
 xor ax,dx
 or cx,ax
 mov ax,bx
 cwd
 xor ax,dx
 or cx,ax
 add si,4
 cmp si,4096
 jb .BFpack1
 mov [bp-38],cx
 mov word ptr [bp-36],11
 mov word ptr [bp-18],8
 jmp .R4stage

.BFpack2:
 mov bx,si
 shr bx,1
 mov di,cs:[bx+fft_rev2048]
 mov ax,es:[si+0]
 sar ax,2
 mov bx,es:[si+4096]
 sar bx,2
 mov dx,ax
 add ax,bx
 sub dx,bx
 mov [di+40960],ax
 mov [di+40964],dx
 mov bx,dx
 cwd
 xor ax,dx
 or cx,ax
 mov ax,bx
 cwd
 xor ax,dx
 or cx,ax
 mov ax,es:[si+16384]
 sar ax,2
 mov bx,es:[si+20480]
 sar bx,2
 mov dx,ax
 add ax,bx
 sub dx,bx
 mov [di+40962],ax
 mov [di+40966],dx
 mov bx,dx
 cwd
 xor ax,dx
 or cx,ax
 mov ax,bx
 cwd
 xor ax,dx
 or cx,ax
 add si,4
 cmp si,4096
 jb .BFpack2
 mov [bp-38],cx
 mov word ptr [bp-36],11
 mov word ptr [bp-18],8
 jmp .R4stage

.BFpack3:
 mov bx,si
 shr bx,1
 mov di,cs:[bx+fft_rev2048]
 mov ax,es:[si+0]
 mov dx,es:[si+2]
 shr ax,3
 shl dx,13
 or ax,dx
 mov bx,es:[si+4096]
 mov dx,es:[si+4098]
 shr bx,3
 shl dx,13
 or bx,dx
 mov dx,ax
 add ax,bx
 sub dx,bx
 mov [di+40960],ax
 mov [di+40964],dx
 mov bx,dx
 cwd
 xor ax,dx
 or cx,ax
 mov ax,bx
 cwd
 xor ax,dx
 or cx,ax
 mov ax,es:[si+16384]
 mov dx,es:[si+16386]
 shr ax,3
 shl dx,13
 or ax,dx
 mov bx,es:[si+20480]
 mov dx,es:[si+20482]
 shr bx,3
 shl dx,13
 or bx,dx
 mov dx,ax
 add ax,bx
 sub dx,bx
 mov [di+40962],ax
 mov [di+40966],dx
 mov bx,dx
 cwd
 xor ax,dx
 or cx,ax
 mov ax,bx
 cwd
 xor ax,dx
 or cx,ax
 add si,4
 cmp si,4096
 jb .BFpack3
 mov [bp-38],cx
 mov word ptr [bp-36],11
 mov word ptr [bp-18],8
 jmp .R4stage

.BFpack4:
 mov bx,si
 shr bx,1
 mov di,cs:[bx+fft_rev2048]
 mov ax,es:[si+0]
 mov dx,es:[si+2]
 shr ax,4
 shl dx,12
 or ax,dx
 mov bx,es:[si+4096]
 mov dx,es:[si+4098]
 shr bx,4
 shl dx,12
 or bx,dx
 mov dx,ax
 add ax,bx
 sub dx,bx
 mov [di+40960],ax
 mov [di+40964],dx
 mov bx,dx
 cwd
 xor ax,dx
 or cx,ax
 mov ax,bx
 cwd
 xor ax,dx
 or cx,ax
 mov ax,es:[si+16384]
 mov dx,es:[si+16386]
 shr ax,4
 shl dx,12
 or ax,dx
 mov bx,es:[si+20480]
 mov dx,es:[si+20482]
 shr bx,4
 shl dx,12
 or bx,dx
 mov dx,ax
 add ax,bx
 sub dx,bx
 mov [di+40962],ax
 mov [di+40966],dx
 mov bx,dx
 cwd
 xor ax,dx
 or cx,ax
 mov ax,bx
 cwd
 xor ax,dx
 or cx,ax
 add si,4
 cmp si,4096
 jb .BFpack4
 mov [bp-38],cx
 mov word ptr [bp-36],11
 mov word ptr [bp-18],8
 jmp .R4stage

.BFpack5:
 mov bx,si
 shr bx,1
 mov di,cs:[bx+fft_rev2048]
 mov ax,es:[si+0]
 mov dx,es:[si+2]
 shr ax,5
 shl dx,11
 or ax,dx
 mov bx,es:[si+4096]
 mov dx,es:[si+4098]
 shr bx,5
 shl dx,11
 or bx,dx
 mov dx,ax
 add ax,bx
 sub dx,bx
 mov [di+40960],ax
 mov [di+40964],dx
 mov bx,dx
 cwd
 xor ax,dx
 or cx,ax
 mov ax,bx
 cwd
 xor ax,dx
 or cx,ax
 mov ax,es:[si+16384]
 mov dx,es:[si+16386]
 shr ax,5
 shl dx,11
 or ax,dx
 mov bx,es:[si+20480]
 mov dx,es:[si+20482]
 shr bx,5
 shl dx,11
 or bx,dx
 mov dx,ax
 add ax,bx
 sub dx,bx
 mov [di+40962],ax
 mov [di+40966],dx
 mov bx,dx
 cwd
 xor ax,dx
 or cx,ax
 mov ax,bx
 cwd
 xor ax,dx
 or cx,ax
 add si,4
 cmp si,4096
 jb .BFpack5
 mov [bp-38],cx
 mov word ptr [bp-36],11
 mov word ptr [bp-18],8
 jmp .R4stage

.BFpack6:
 mov bx,si
 shr bx,1
 mov di,cs:[bx+fft_rev2048]
 mov ax,es:[si+0]
 mov dx,es:[si+2]
 shr ax,6
 shl dx,10
 or ax,dx
 mov bx,es:[si+4096]
 mov dx,es:[si+4098]
 shr bx,6
 shl dx,10
 or bx,dx
 mov dx,ax
 add ax,bx
 sub dx,bx
 mov [di+40960],ax
 mov [di+40964],dx
 mov bx,dx
 cwd
 xor ax,dx
 or cx,ax
 mov ax,bx
 cwd
 xor ax,dx
 or cx,ax
 mov ax,es:[si+16384]
 mov dx,es:[si+16386]
 shr ax,6
 shl dx,10
 or ax,dx
 mov bx,es:[si+20480]
 mov dx,es:[si+20482]
 shr bx,6
 shl dx,10
 or bx,dx
 mov dx,ax
 add ax,bx
 sub dx,bx
 mov [di+40962],ax
 mov [di+40966],dx
 mov bx,dx
 cwd
 xor ax,dx
 or cx,ax
 mov ax,bx
 cwd
 xor ax,dx
 or cx,ax
 add si,4
 cmp si,4096
 jb .BFpack6
 mov [bp-38],cx
 mov word ptr [bp-36],11
 mov word ptr [bp-18],8
 jmp .R4stage

.BFpack7:
 mov bx,si
 shr bx,1
 mov di,cs:[bx+fft_rev2048]
 mov ax,es:[si+0]
 mov dx,es:[si+2]
 shr ax,7
 shl dx,9
 or ax,dx
 mov bx,es:[si+4096]
 mov dx,es:[si+4098]
 shr bx,7
 shl dx,9
 or bx,dx
 mov dx,ax
 add ax,bx
 sub dx,bx
 mov [di+40960],ax
 mov [di+40964],dx
 mov bx,dx
 cwd
 xor ax,dx
 or cx,ax
 mov ax,bx
 cwd
 xor ax,dx
 or cx,ax
 mov ax,es:[si+16384]
 mov dx,es:[si+16386]
 shr ax,7
 shl dx,9
 or ax,dx
 mov bx,es:[si+20480]
 mov dx,es:[si+20482]
 shr bx,7
 shl dx,9
 or bx,dx
 mov dx,ax
 add ax,bx
 sub dx,bx
 mov [di+40962],ax
 mov [di+40966],dx
 mov bx,dx
 cwd
 xor ax,dx
 or cx,ax
 mov ax,bx
 cwd
 xor ax,dx
 or cx,ax
 add si,4
 cmp si,4096
 jb .BFpack7
 mov [bp-38],cx
 mov word ptr [bp-36],11
 mov word ptr [bp-18],8
 jmp .R4stage

.BFpack8:
 mov bx,si
 shr bx,1
 mov di,cs:[bx+fft_rev2048]
 mov ax,es:[si+1]
 mov bx,es:[si+4097]
 mov dx,ax
 add ax,bx
 sub dx,bx
 mov [di+40960],ax
 mov [di+40964],dx
 mov bx,dx
 cwd
 xor ax,dx
 or cx,ax
 mov ax,bx
 cwd
 xor ax,dx
 or cx,ax
 mov ax,es:[si+16385]
 mov bx,es:[si+20481]
 mov dx,ax
 add ax,bx
 sub dx,bx
 mov [di+40962],ax
 mov [di+40966],dx
 mov bx,dx
 cwd
 xor ax,dx
 or cx,ax
 mov ax,bx
 cwd
 xor ax,dx
 or cx,ax
 add si,4
 cmp si,4096
 jb .BFpack8
 mov [bp-38],cx
 mov word ptr [bp-36],11
 mov word ptr [bp-18],8
 jmp .R4stage

.BFpack9:
 mov bx,si
 shr bx,1
 mov di,cs:[bx+fft_rev2048]
 mov ax,es:[si+1]
 sar ax,1
 mov bx,es:[si+4097]
 sar bx,1
 mov dx,ax
 add ax,bx
 sub dx,bx
 mov [di+40960],ax
 mov [di+40964],dx
 mov bx,dx
 cwd
 xor ax,dx
 or cx,ax
 mov ax,bx
 cwd
 xor ax,dx
 or cx,ax
 mov ax,es:[si+16385]
 sar ax,1
 mov bx,es:[si+20481]
 sar bx,1
 mov dx,ax
 add ax,bx
 sub dx,bx
 mov [di+40962],ax
 mov [di+40966],dx
 mov bx,dx
 cwd
 xor ax,dx
 or cx,ax
 mov ax,bx
 cwd
 xor ax,dx
 or cx,ax
 add si,4
 cmp si,4096
 jb .BFpack9
 mov [bp-38],cx
 mov word ptr [bp-36],11
 mov word ptr [bp-18],8
 jmp .R4stage

.BFpack10:
 mov bx,si
 shr bx,1
 mov di,cs:[bx+fft_rev2048]
 mov ax,es:[si+1]
 sar ax,2
 mov bx,es:[si+4097]
 sar bx,2
 mov dx,ax
 add ax,bx
 sub dx,bx
 mov [di+40960],ax
 mov [di+40964],dx
 mov bx,dx
 cwd
 xor ax,dx
 or cx,ax
 mov ax,bx
 cwd
 xor ax,dx
 or cx,ax
 mov ax,es:[si+16385]
 sar ax,2
 mov bx,es:[si+20481]
 sar bx,2
 mov dx,ax
 add ax,bx
 sub dx,bx
 mov [di+40962],ax
 mov [di+40966],dx
 mov bx,dx
 cwd
 xor ax,dx
 or cx,ax
 mov ax,bx
 cwd
 xor ax,dx
 or cx,ax
 add si,4
 cmp si,4096
 jb .BFpack10
 mov [bp-38],cx
 mov word ptr [bp-36],11
 mov word ptr [bp-18],8
 jmp .R4stage

.BFpack11:
 mov bx,si
 shr bx,1
 mov di,cs:[bx+fft_rev2048]
 mov ax,es:[si+0]
 mov dx,es:[si+2]
 shr ax,11
 shl dx,5
 or ax,dx
 mov bx,es:[si+4096]
 mov dx,es:[si+4098]
 shr bx,11
 shl dx,5
 or bx,dx
 mov dx,ax
 add ax,bx
 sub dx,bx
 mov [di+40960],ax
 mov [di+40964],dx
 mov bx,dx
 cwd
 xor ax,dx
 or cx,ax
 mov ax,bx
 cwd
 xor ax,dx
 or cx,ax
 mov ax,es:[si+16384]
 mov dx,es:[si+16386]
 shr ax,11
 shl dx,5
 or ax,dx
 mov bx,es:[si+20480]
 mov dx,es:[si+20482]
 shr bx,11
 shl dx,5
 or bx,dx
 mov dx,ax
 add ax,bx
 sub dx,bx
 mov [di+40962],ax
 mov [di+40966],dx
 mov bx,dx
 cwd
 xor ax,dx
 or cx,ax
 mov ax,bx
 cwd
 xor ax,dx
 or cx,ax
 add si,4
 cmp si,4096
 jb .BFpack11
 mov [bp-38],cx
 mov word ptr [bp-36],11
 mov word ptr [bp-18],8
 jmp .R4stage

.BFpack12:
 mov bx,si
 shr bx,1
 mov di,cs:[bx+fft_rev2048]
 mov ax,es:[si+0]
 mov dx,es:[si+2]
 shr ax,12
 shl dx,4
 or ax,dx
 mov bx,es:[si+4096]
 mov dx,es:[si+4098]
 shr bx,12
 shl dx,4
 or bx,dx
 mov dx,ax
 add ax,bx
 sub dx,bx
 mov [di+40960],ax
 mov [di+40964],dx
 mov bx,dx
 cwd
 xor ax,dx
 or cx,ax
 mov ax,bx
 cwd
 xor ax,dx
 or cx,ax
 mov ax,es:[si+16384]
 mov dx,es:[si+16386]
 shr ax,12
 shl dx,4
 or ax,dx
 mov bx,es:[si+20480]
 mov dx,es:[si+20482]
 shr bx,12
 shl dx,4
 or bx,dx
 mov dx,ax
 add ax,bx
 sub dx,bx
 mov [di+40962],ax
 mov [di+40966],dx
 mov bx,dx
 cwd
 xor ax,dx
 or cx,ax
 mov ax,bx
 cwd
 xor ax,dx
 or cx,ax
 add si,4
 cmp si,4096
 jb .BFpack12
 mov [bp-38],cx
 mov word ptr [bp-36],11
 mov word ptr [bp-18],8
 jmp .R4stage

.BFpack13:
 mov bx,si
 shr bx,1
 mov di,cs:[bx+fft_rev2048]
 mov ax,es:[si+0]
 mov dx,es:[si+2]
 shr ax,13
 shl dx,3
 or ax,dx
 mov bx,es:[si+4096]
 mov dx,es:[si+4098]
 shr bx,13
 shl dx,3
 or bx,dx
 mov dx,ax
 add ax,bx
 sub dx,bx
 mov [di+40960],ax
 mov [di+40964],dx
 mov bx,dx
 cwd
 xor ax,dx
 or cx,ax
 mov ax,bx
 cwd
 xor ax,dx
 or cx,ax
 mov ax,es:[si+16384]
 mov dx,es:[si+16386]
 shr ax,13
 shl dx,3
 or ax,dx
 mov bx,es:[si+20480]
 mov dx,es:[si+20482]
 shr bx,13
 shl dx,3
 or bx,dx
 mov dx,ax
 add ax,bx
 sub dx,bx
 mov [di+40962],ax
 mov [di+40966],dx
 mov bx,dx
 cwd
 xor ax,dx
 or cx,ax
 mov ax,bx
 cwd
 xor ax,dx
 or cx,ax
 add si,4
 cmp si,4096
 jb .BFpack13
 mov [bp-38],cx
 mov word ptr [bp-36],11
 mov word ptr [bp-18],8
 jmp .R4stage

.BFpack14:
 mov bx,si
 shr bx,1
 mov di,cs:[bx+fft_rev2048]
 mov ax,es:[si+0]
 mov dx,es:[si+2]
 shr ax,14
 shl dx,2
 or ax,dx
 mov bx,es:[si+4096]
 mov dx,es:[si+4098]
 shr bx,14
 shl dx,2
 or bx,dx
 mov dx,ax
 add ax,bx
 sub dx,bx
 mov [di+40960],ax
 mov [di+40964],dx
 mov bx,dx
 cwd
 xor ax,dx
 or cx,ax
 mov ax,bx
 cwd
 xor ax,dx
 or cx,ax
 mov ax,es:[si+16384]
 mov dx,es:[si+16386]
 shr ax,14
 shl dx,2
 or ax,dx
 mov bx,es:[si+20480]
 mov dx,es:[si+20482]
 shr bx,14
 shl dx,2
 or bx,dx
 mov dx,ax
 add ax,bx
 sub dx,bx
 mov [di+40962],ax
 mov [di+40966],dx
 mov bx,dx
 cwd
 xor ax,dx
 or cx,ax
 mov ax,bx
 cwd
 xor ax,dx
 or cx,ax
 add si,4
 cmp si,4096
 jb .BFpack14
 mov [bp-38],cx
 mov word ptr [bp-36],11
 mov word ptr [bp-18],8
 jmp .R4stage

.BFpack15:
 mov bx,si
 shr bx,1
 mov di,cs:[bx+fft_rev2048]
 mov ax,es:[si+0]
 mov dx,es:[si+2]
 shr ax,15
 shl dx,1
 or ax,dx
 mov bx,es:[si+4096]
 mov dx,es:[si+4098]
 shr bx,15
 shl dx,1
 or bx,dx
 mov dx,ax
 add ax,bx
 sub dx,bx
 mov [di+40960],ax
 mov [di+40964],dx
 mov bx,dx
 cwd
 xor ax,dx
 or cx,ax
 mov ax,bx
 cwd
 xor ax,dx
 or cx,ax
 mov ax,es:[si+16384]
 mov dx,es:[si+16386]
 shr ax,15
 shl dx,1
 or ax,dx
 mov bx,es:[si+20480]
 mov dx,es:[si+20482]
 shr bx,15
 shl dx,1
 or bx,dx
 mov dx,ax
 add ax,bx
 sub dx,bx
 mov [di+40962],ax
 mov [di+40966],dx
 mov bx,dx
 cwd
 xor ax,dx
 or cx,ax
 mov ax,bx
 cwd
 xor ax,dx
 or cx,ax
 add si,4
 cmp si,4096
 jb .BFpack15
 mov [bp-38],cx
 mov word ptr [bp-36],11
 mov word ptr [bp-18],8
 jmp .R4stage

.BFpack16:
 mov bx,si
 shr bx,1
 mov di,cs:[bx+fft_rev2048]
 mov ax,es:[si+2]
 mov bx,es:[si+4098]
 mov dx,ax
 add ax,bx
 sub dx,bx
 mov [di+40960],ax
 mov [di+40964],dx
 mov bx,dx
 cwd
 xor ax,dx
 or cx,ax
 mov ax,bx
 cwd
 xor ax,dx
 or cx,ax
 mov ax,es:[si+16386]
 mov bx,es:[si+20482]
 mov dx,ax
 add ax,bx
 sub dx,bx
 mov [di+40962],ax
 mov [di+40966],dx
 mov bx,dx
 cwd
 xor ax,dx
 or cx,ax
 mov ax,bx
 cwd
 xor ax,dx
 or cx,ax
 add si,4
 cmp si,4096
 jb .BFpack16
 mov [bp-38],cx
 mov word ptr [bp-36],11
 mov word ptr [bp-18],8
 jmp .R4stage

.BFpack17:
 mov bx,si
 shr bx,1
 mov di,cs:[bx+fft_rev2048]
 mov ax,es:[si+2]
 sar ax,1
 mov bx,es:[si+4098]
 sar bx,1
 mov dx,ax
 add ax,bx
 sub dx,bx
 mov [di+40960],ax
 mov [di+40964],dx
 mov bx,dx
 cwd
 xor ax,dx
 or cx,ax
 mov ax,bx
 cwd
 xor ax,dx
 or cx,ax
 mov ax,es:[si+16386]
 sar ax,1
 mov bx,es:[si+20482]
 sar bx,1
 mov dx,ax
 add ax,bx
 sub dx,bx
 mov [di+40962],ax
 mov [di+40966],dx
 mov bx,dx
 cwd
 xor ax,dx
 or cx,ax
 mov ax,bx
 cwd
 xor ax,dx
 or cx,ax
 add si,4
 cmp si,4096
 jb .BFpack17
 mov [bp-38],cx
 mov word ptr [bp-36],11
 mov word ptr [bp-18],8
 jmp .R4stage

.BFpack18:
 mov bx,si
 shr bx,1
 mov di,cs:[bx+fft_rev2048]
 mov ax,es:[si+2]
 sar ax,2
 mov bx,es:[si+4098]
 sar bx,2
 mov dx,ax
 add ax,bx
 sub dx,bx
 mov [di+40960],ax
 mov [di+40964],dx
 mov bx,dx
 cwd
 xor ax,dx
 or cx,ax
 mov ax,bx
 cwd
 xor ax,dx
 or cx,ax
 mov ax,es:[si+16386]
 sar ax,2
 mov bx,es:[si+20482]
 sar bx,2
 mov dx,ax
 add ax,bx
 sub dx,bx
 mov [di+40962],ax
 mov [di+40966],dx
 mov bx,dx
 cwd
 xor ax,dx
 or cx,ax
 mov ax,bx
 cwd
 xor ax,dx
 or cx,ax
 add si,4
 cmp si,4096
 jb .BFpack18
 mov [bp-38],cx
 mov word ptr [bp-36],11
 mov word ptr [bp-18],8
 jmp .R4stage

.BFpack19:
 mov bx,si
 shr bx,1
 mov di,cs:[bx+fft_rev2048]
 mov ax,es:[si+2]
 sar ax,3
 mov bx,es:[si+4098]
 sar bx,3
 mov dx,ax
 add ax,bx
 sub dx,bx
 mov [di+40960],ax
 mov [di+40964],dx
 mov bx,dx
 cwd
 xor ax,dx
 or cx,ax
 mov ax,bx
 cwd
 xor ax,dx
 or cx,ax
 mov ax,es:[si+16386]
 sar ax,3
 mov bx,es:[si+20482]
 sar bx,3
 mov dx,ax
 add ax,bx
 sub dx,bx
 mov [di+40962],ax
 mov [di+40966],dx
 mov bx,dx
 cwd
 xor ax,dx
 or cx,ax
 mov ax,bx
 cwd
 xor ax,dx
 or cx,ax
 add si,4
 cmp si,4096
 jb .BFpack19
 mov [bp-38],cx
 mov word ptr [bp-36],11
 mov word ptr [bp-18],8
 jmp .R4stage
.balign 2
.BFpack_dispatch:
.word .BFpack0,.BFpack1,.BFpack2,.BFpack3,.BFpack4,.BFpack5,.BFpack6,.BFpack7,.BFpack8,.BFpack9,.BFpack10,.BFpack11
.word .BFpack12,.BFpack13,.BFpack14,.BFpack15,.BFpack16,.BFpack17,.BFpack18,.BFpack19
.BFfallback_pack:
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
.BFreversed:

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
 mov [bp-108],cx
 add [bp-8],cx
.R4noshift:
 mov word ptr [bp-38],0

 mov ax,32768
 xor dx,dx
 div word ptr [bp-10]
 mov [bp-14],ax
 mov word ptr [bp-16],0
 mov word ptr [bp-20],0
.R4twiddle:
 cmp word ptr [bp-2],2048
 jne .R4oldtwiddle
 mov bx,[bp-20]
 shr bx,2
 imul bx,18
 add bx,offset fft_plan2048
 mov ax,cs:[bx+0]
 mov [bp-60],ax
 mov ax,cs:[bx+2]
 mov [bp-58],ax
 mov ax,cs:[bx+4]
 mov [bp-56],ax
 mov ax,cs:[bx+6]
 mov [bp-54],ax
 mov ax,cs:[bx+8]
 mov [bp-52],ax
 mov ax,cs:[bx+10]
 mov [bp-50],ax
 mov ax,cs:[bx+12]
 mov [bp-48],ax
 mov ax,cs:[bx+14]
 mov [bp-46],ax
 mov ax,cs:[bx+16]
 mov [bp-44],ax
 cmp word ptr [bp-6],0
 je .R4twiddle_ready
 mov ax,[bp-58]
 sub [bp-56],ax
 neg word ptr [bp-58]
 mov ax,[bp-52]
 sub [bp-50],ax
 neg word ptr [bp-52]
 mov ax,[bp-46]
 sub [bp-44],ax
 neg word ptr [bp-46]
 jmp .R4twiddle_ready
.R4oldtwiddle:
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
.R4twiddle_ready:
 mov si,[bp-16]
 add si,0xa000
 mov bx,[bp-108]
 shl bx,1
 cmp word ptr [bp-16],0
 je .R4special39
 mov ax,[bp-18]
 shr ax,1
 cmp ax,[bp-16]
 je .R4special39
 jmp word ptr cs:[bx+.R4general_dispatch]
.R4special39:
 jmp word ptr cs:[bx+.R4body_dispatch]
.R4body0:
 mov di,si
 add di,[bp-18]
 R4VALUE -48,-46,-44,0
 mov cx,[si]
 mov ax,cx
 add cx,bx
 sub ax,bx
 mov [si],cx
 mov [di],ax
 mov cx,[si+2]
 mov ax,cx
 add cx,dx
 sub ax,dx
 mov [si+2],cx
 mov [di+2],ax
 add di,[bp-18]
 R4VALUE -54,-52,-50,0
 push bx
 push dx
 add di,[bp-18]
 R4VALUE -60,-58,-56,0
 pop cx
 pop ax
 sub ax,bx
 shl bx,1
 add bx,ax
 sub cx,dx
 shl dx,1
 add dx,cx
 cmp word ptr [bp-6],0
 je .R4newsign0
 neg ax
 neg cx
.R4newsign0:
 push ax
 push cx
 push dx
 sub di,[bp-18]
 xor cx,cx
 mov ax,[si]
 mov dx,ax
 add ax,bx
 sub dx,bx
 mov [si],ax
 mov [di],dx
 mov bx,dx
 cwd
 xor ax,dx
 or cx,ax
 mov ax,bx
 cwd
 xor ax,dx
 or cx,ax
 pop bx
 mov ax,[si+2]
 mov dx,ax
 add ax,bx
 sub dx,bx
 mov [si+2],ax
 mov [di+2],dx
 mov bx,dx
 cwd
 xor ax,dx
 or cx,ax
 mov ax,bx
 cwd
 xor ax,dx
 or cx,ax
 add si,[bp-18]
 add di,[bp-18]
 pop bx
 mov ax,[si]
 mov dx,ax
 add ax,bx
 sub dx,bx
 mov [si],ax
 mov [di],dx
 mov bx,dx
 cwd
 xor ax,dx
 or cx,ax
 mov ax,bx
 cwd
 xor ax,dx
 or cx,ax
 pop bx
 mov ax,[si+2]
 mov dx,ax
 sub ax,bx
 add dx,bx
 mov [si+2],ax
 mov [di+2],dx
 mov bx,dx
 cwd
 xor ax,dx
 or cx,ax
 mov ax,bx
 cwd
 xor ax,dx
 or cx,ax
 or [bp-38],cx
 sub si,[bp-18]
 add si,[bp-10]
 cmp si,[bp-112]
 jb .R4body0
 jmp .R4body_end
.R4body1:
 mov di,si
 add di,[bp-18]
 R4VALUE -48,-46,-44,1
 mov cx,[si]
 sar cx,1
 mov ax,cx
 add cx,bx
 sub ax,bx
 mov [si],cx
 mov [di],ax
 mov cx,[si+2]
 sar cx,1
 mov ax,cx
 add cx,dx
 sub ax,dx
 mov [si+2],cx
 mov [di+2],ax
 add di,[bp-18]
 R4VALUE -54,-52,-50,1
 push bx
 push dx
 add di,[bp-18]
 R4VALUE -60,-58,-56,1
 pop cx
 pop ax
 sub ax,bx
 shl bx,1
 add bx,ax
 sub cx,dx
 shl dx,1
 add dx,cx
 cmp word ptr [bp-6],0
 je .R4newsign1
 neg ax
 neg cx
.R4newsign1:
 push ax
 push cx
 push dx
 sub di,[bp-18]
 xor cx,cx
 mov ax,[si]
 mov dx,ax
 add ax,bx
 sub dx,bx
 mov [si],ax
 mov [di],dx
 mov bx,dx
 cwd
 xor ax,dx
 or cx,ax
 mov ax,bx
 cwd
 xor ax,dx
 or cx,ax
 pop bx
 mov ax,[si+2]
 mov dx,ax
 add ax,bx
 sub dx,bx
 mov [si+2],ax
 mov [di+2],dx
 mov bx,dx
 cwd
 xor ax,dx
 or cx,ax
 mov ax,bx
 cwd
 xor ax,dx
 or cx,ax
 add si,[bp-18]
 add di,[bp-18]
 pop bx
 mov ax,[si]
 mov dx,ax
 add ax,bx
 sub dx,bx
 mov [si],ax
 mov [di],dx
 mov bx,dx
 cwd
 xor ax,dx
 or cx,ax
 mov ax,bx
 cwd
 xor ax,dx
 or cx,ax
 pop bx
 mov ax,[si+2]
 mov dx,ax
 sub ax,bx
 add dx,bx
 mov [si+2],ax
 mov [di+2],dx
 mov bx,dx
 cwd
 xor ax,dx
 or cx,ax
 mov ax,bx
 cwd
 xor ax,dx
 or cx,ax
 or [bp-38],cx
 sub si,[bp-18]
 add si,[bp-10]
 cmp si,[bp-112]
 jb .R4body1
 jmp .R4body_end
.R4body2:
 mov di,si
 add di,[bp-18]
 R4VALUE -48,-46,-44,2
 mov cx,[si]
 sar cx,2
 mov ax,cx
 add cx,bx
 sub ax,bx
 mov [si],cx
 mov [di],ax
 mov cx,[si+2]
 sar cx,2
 mov ax,cx
 add cx,dx
 sub ax,dx
 mov [si+2],cx
 mov [di+2],ax
 add di,[bp-18]
 R4VALUE -54,-52,-50,2
 push bx
 push dx
 add di,[bp-18]
 R4VALUE -60,-58,-56,2
 pop cx
 pop ax
 sub ax,bx
 shl bx,1
 add bx,ax
 sub cx,dx
 shl dx,1
 add dx,cx
 cmp word ptr [bp-6],0
 je .R4newsign2
 neg ax
 neg cx
.R4newsign2:
 push ax
 push cx
 push dx
 sub di,[bp-18]
 xor cx,cx
 mov ax,[si]
 mov dx,ax
 add ax,bx
 sub dx,bx
 mov [si],ax
 mov [di],dx
 mov bx,dx
 cwd
 xor ax,dx
 or cx,ax
 mov ax,bx
 cwd
 xor ax,dx
 or cx,ax
 pop bx
 mov ax,[si+2]
 mov dx,ax
 add ax,bx
 sub dx,bx
 mov [si+2],ax
 mov [di+2],dx
 mov bx,dx
 cwd
 xor ax,dx
 or cx,ax
 mov ax,bx
 cwd
 xor ax,dx
 or cx,ax
 add si,[bp-18]
 add di,[bp-18]
 pop bx
 mov ax,[si]
 mov dx,ax
 add ax,bx
 sub dx,bx
 mov [si],ax
 mov [di],dx
 mov bx,dx
 cwd
 xor ax,dx
 or cx,ax
 mov ax,bx
 cwd
 xor ax,dx
 or cx,ax
 pop bx
 mov ax,[si+2]
 mov dx,ax
 sub ax,bx
 add dx,bx
 mov [si+2],ax
 mov [di+2],dx
 mov bx,dx
 cwd
 xor ax,dx
 or cx,ax
 mov ax,bx
 cwd
 xor ax,dx
 or cx,ax
 or [bp-38],cx
 sub si,[bp-18]
 add si,[bp-10]
 cmp si,[bp-112]
 jb .R4body2
 jmp .R4body_end
.R4body3:
 mov di,si
 add di,[bp-18]
 R4VALUE -48,-46,-44,3
 mov cx,[si]
 sar cx,3
 mov ax,cx
 add cx,bx
 sub ax,bx
 mov [si],cx
 mov [di],ax
 mov cx,[si+2]
 sar cx,3
 mov ax,cx
 add cx,dx
 sub ax,dx
 mov [si+2],cx
 mov [di+2],ax
 add di,[bp-18]
 R4VALUE -54,-52,-50,3
 push bx
 push dx
 add di,[bp-18]
 R4VALUE -60,-58,-56,3
 pop cx
 pop ax
 sub ax,bx
 shl bx,1
 add bx,ax
 sub cx,dx
 shl dx,1
 add dx,cx
 cmp word ptr [bp-6],0
 je .R4newsign3
 neg ax
 neg cx
.R4newsign3:
 push ax
 push cx
 push dx
 sub di,[bp-18]
 xor cx,cx
 mov ax,[si]
 mov dx,ax
 add ax,bx
 sub dx,bx
 mov [si],ax
 mov [di],dx
 mov bx,dx
 cwd
 xor ax,dx
 or cx,ax
 mov ax,bx
 cwd
 xor ax,dx
 or cx,ax
 pop bx
 mov ax,[si+2]
 mov dx,ax
 add ax,bx
 sub dx,bx
 mov [si+2],ax
 mov [di+2],dx
 mov bx,dx
 cwd
 xor ax,dx
 or cx,ax
 mov ax,bx
 cwd
 xor ax,dx
 or cx,ax
 add si,[bp-18]
 add di,[bp-18]
 pop bx
 mov ax,[si]
 mov dx,ax
 add ax,bx
 sub dx,bx
 mov [si],ax
 mov [di],dx
 mov bx,dx
 cwd
 xor ax,dx
 or cx,ax
 mov ax,bx
 cwd
 xor ax,dx
 or cx,ax
 pop bx
 mov ax,[si+2]
 mov dx,ax
 sub ax,bx
 add dx,bx
 mov [si+2],ax
 mov [di+2],dx
 mov bx,dx
 cwd
 xor ax,dx
 or cx,ax
 mov ax,bx
 cwd
 xor ax,dx
 or cx,ax
 or [bp-38],cx
 sub si,[bp-18]
 add si,[bp-10]
 cmp si,[bp-112]
 jb .R4body3
 jmp .R4body_end
.balign 2
.R4general0:
 mov di,si
 add di,[bp-18]
 R4GEN -48,-46,-44,0
 mov cx,[si]
 mov ax,cx
 add cx,bx
 sub ax,bx
 mov [si],cx
 mov [di],ax
 mov cx,[si+2]
 mov ax,cx
 add cx,dx
 sub ax,dx
 mov [si+2],cx
 mov [di+2],ax
 add di,[bp-18]
 R4GEN -54,-52,-50,0
 push bx
 push dx
 add di,[bp-18]
 R4GEN -60,-58,-56,0
 pop cx
 pop ax
 sub ax,bx
 shl bx,1
 add bx,ax
 sub cx,dx
 shl dx,1
 add dx,cx
 cmp word ptr [bp-6],0
 je .R4gen_sign0
 neg ax
 neg cx
.R4gen_sign0:
 push ax
 push cx
 push dx
 sub di,[bp-18]
 xor cx,cx
 mov ax,[si]
 mov dx,ax
 add ax,bx
 sub dx,bx
 mov [si],ax
 mov [di],dx
 mov bx,dx
 cwd
 xor ax,dx
 or cx,ax
 mov ax,bx
 cwd
 xor ax,dx
 or cx,ax
 pop bx
 mov ax,[si+2]
 mov dx,ax
 add ax,bx
 sub dx,bx
 mov [si+2],ax
 mov [di+2],dx
 mov bx,dx
 cwd
 xor ax,dx
 or cx,ax
 mov ax,bx
 cwd
 xor ax,dx
 or cx,ax
 add si,[bp-18]
 add di,[bp-18]
 pop bx
 mov ax,[si]
 mov dx,ax
 add ax,bx
 sub dx,bx
 mov [si],ax
 mov [di],dx
 mov bx,dx
 cwd
 xor ax,dx
 or cx,ax
 mov ax,bx
 cwd
 xor ax,dx
 or cx,ax
 pop bx
 mov ax,[si+2]
 mov dx,ax
 sub ax,bx
 add dx,bx
 mov [si+2],ax
 mov [di+2],dx
 mov bx,dx
 cwd
 xor ax,dx
 or cx,ax
 mov ax,bx
 cwd
 xor ax,dx
 or cx,ax
 or [bp-38],cx
 sub si,[bp-18]
 add si,[bp-10]
 cmp si,[bp-112]
 jb .R4general0
 jmp .R4body_end
.R4general1:
 mov di,si
 add di,[bp-18]
 R4GEN -48,-46,-44,1
 mov cx,[si]
 sar cx,1
 mov ax,cx
 add cx,bx
 sub ax,bx
 mov [si],cx
 mov [di],ax
 mov cx,[si+2]
 sar cx,1
 mov ax,cx
 add cx,dx
 sub ax,dx
 mov [si+2],cx
 mov [di+2],ax
 add di,[bp-18]
 R4GEN -54,-52,-50,1
 push bx
 push dx
 add di,[bp-18]
 R4GEN -60,-58,-56,1
 pop cx
 pop ax
 sub ax,bx
 shl bx,1
 add bx,ax
 sub cx,dx
 shl dx,1
 add dx,cx
 cmp word ptr [bp-6],0
 je .R4gen_sign1
 neg ax
 neg cx
.R4gen_sign1:
 push ax
 push cx
 push dx
 sub di,[bp-18]
 xor cx,cx
 mov ax,[si]
 mov dx,ax
 add ax,bx
 sub dx,bx
 mov [si],ax
 mov [di],dx
 mov bx,dx
 cwd
 xor ax,dx
 or cx,ax
 mov ax,bx
 cwd
 xor ax,dx
 or cx,ax
 pop bx
 mov ax,[si+2]
 mov dx,ax
 add ax,bx
 sub dx,bx
 mov [si+2],ax
 mov [di+2],dx
 mov bx,dx
 cwd
 xor ax,dx
 or cx,ax
 mov ax,bx
 cwd
 xor ax,dx
 or cx,ax
 add si,[bp-18]
 add di,[bp-18]
 pop bx
 mov ax,[si]
 mov dx,ax
 add ax,bx
 sub dx,bx
 mov [si],ax
 mov [di],dx
 mov bx,dx
 cwd
 xor ax,dx
 or cx,ax
 mov ax,bx
 cwd
 xor ax,dx
 or cx,ax
 pop bx
 mov ax,[si+2]
 mov dx,ax
 sub ax,bx
 add dx,bx
 mov [si+2],ax
 mov [di+2],dx
 mov bx,dx
 cwd
 xor ax,dx
 or cx,ax
 mov ax,bx
 cwd
 xor ax,dx
 or cx,ax
 or [bp-38],cx
 sub si,[bp-18]
 add si,[bp-10]
 cmp si,[bp-112]
 jb .R4general1
 jmp .R4body_end
.R4general2:
 mov di,si
 add di,[bp-18]
 R4GEN -48,-46,-44,2
 mov cx,[si]
 sar cx,2
 mov ax,cx
 add cx,bx
 sub ax,bx
 mov [si],cx
 mov [di],ax
 mov cx,[si+2]
 sar cx,2
 mov ax,cx
 add cx,dx
 sub ax,dx
 mov [si+2],cx
 mov [di+2],ax
 add di,[bp-18]
 R4GEN -54,-52,-50,2
 push bx
 push dx
 add di,[bp-18]
 R4GEN -60,-58,-56,2
 pop cx
 pop ax
 sub ax,bx
 shl bx,1
 add bx,ax
 sub cx,dx
 shl dx,1
 add dx,cx
 cmp word ptr [bp-6],0
 je .R4gen_sign2
 neg ax
 neg cx
.R4gen_sign2:
 push ax
 push cx
 push dx
 sub di,[bp-18]
 xor cx,cx
 mov ax,[si]
 mov dx,ax
 add ax,bx
 sub dx,bx
 mov [si],ax
 mov [di],dx
 mov bx,dx
 cwd
 xor ax,dx
 or cx,ax
 mov ax,bx
 cwd
 xor ax,dx
 or cx,ax
 pop bx
 mov ax,[si+2]
 mov dx,ax
 add ax,bx
 sub dx,bx
 mov [si+2],ax
 mov [di+2],dx
 mov bx,dx
 cwd
 xor ax,dx
 or cx,ax
 mov ax,bx
 cwd
 xor ax,dx
 or cx,ax
 add si,[bp-18]
 add di,[bp-18]
 pop bx
 mov ax,[si]
 mov dx,ax
 add ax,bx
 sub dx,bx
 mov [si],ax
 mov [di],dx
 mov bx,dx
 cwd
 xor ax,dx
 or cx,ax
 mov ax,bx
 cwd
 xor ax,dx
 or cx,ax
 pop bx
 mov ax,[si+2]
 mov dx,ax
 sub ax,bx
 add dx,bx
 mov [si+2],ax
 mov [di+2],dx
 mov bx,dx
 cwd
 xor ax,dx
 or cx,ax
 mov ax,bx
 cwd
 xor ax,dx
 or cx,ax
 or [bp-38],cx
 sub si,[bp-18]
 add si,[bp-10]
 cmp si,[bp-112]
 jb .R4general2
 jmp .R4body_end
.R4general3:
 mov di,si
 add di,[bp-18]
 R4GEN -48,-46,-44,3
 mov cx,[si]
 sar cx,3
 mov ax,cx
 add cx,bx
 sub ax,bx
 mov [si],cx
 mov [di],ax
 mov cx,[si+2]
 sar cx,3
 mov ax,cx
 add cx,dx
 sub ax,dx
 mov [si+2],cx
 mov [di+2],ax
 add di,[bp-18]
 R4GEN -54,-52,-50,3
 push bx
 push dx
 add di,[bp-18]
 R4GEN -60,-58,-56,3
 pop cx
 pop ax
 sub ax,bx
 shl bx,1
 add bx,ax
 sub cx,dx
 shl dx,1
 add dx,cx
 cmp word ptr [bp-6],0
 je .R4gen_sign3
 neg ax
 neg cx
.R4gen_sign3:
 push ax
 push cx
 push dx
 sub di,[bp-18]
 xor cx,cx
 mov ax,[si]
 mov dx,ax
 add ax,bx
 sub dx,bx
 mov [si],ax
 mov [di],dx
 mov bx,dx
 cwd
 xor ax,dx
 or cx,ax
 mov ax,bx
 cwd
 xor ax,dx
 or cx,ax
 pop bx
 mov ax,[si+2]
 mov dx,ax
 add ax,bx
 sub dx,bx
 mov [si+2],ax
 mov [di+2],dx
 mov bx,dx
 cwd
 xor ax,dx
 or cx,ax
 mov ax,bx
 cwd
 xor ax,dx
 or cx,ax
 add si,[bp-18]
 add di,[bp-18]
 pop bx
 mov ax,[si]
 mov dx,ax
 add ax,bx
 sub dx,bx
 mov [si],ax
 mov [di],dx
 mov bx,dx
 cwd
 xor ax,dx
 or cx,ax
 mov ax,bx
 cwd
 xor ax,dx
 or cx,ax
 pop bx
 mov ax,[si+2]
 mov dx,ax
 sub ax,bx
 add dx,bx
 mov [si+2],ax
 mov [di+2],dx
 mov bx,dx
 cwd
 xor ax,dx
 or cx,ax
 mov ax,bx
 cwd
 xor ax,dx
 or cx,ax
 or [bp-38],cx
 sub si,[bp-18]
 add si,[bp-10]
 cmp si,[bp-112]
 jb .R4general3
 jmp .R4body_end
.balign 2
.R4general_dispatch:
.word .R4general0,.R4general1,.R4general2,.R4general3
.R4body_dispatch:
.word .R4body0,.R4body1,.R4body2,.R4body3
.R4body_end:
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
 mov word ptr [0x1c2],0
 cmp word ptr [bp-6],0
 je .BFregular_output
 cmp ax,0
 jl .BFregular_output
 cmp ax,15
 jg .BFregular_output
 cmp word ptr [bp-2],2048
 jne .BFregular_output
 mov [0x1c0],ax
 mov word ptr [0x1c2],1
 jmp .BFreturn
.BFregular_output:
 cmp ax,-11
 jl native_fault
 cmp ax,31
 jg native_fault
 add ax,11
 shl ax,1
 mov bx,ax
 xor si,si
 jmp word ptr cs:[bx+.BFout_dispatch]
.BFout_0:
 mov ax,[si+0xa000]
 sar ax,11
 cwd
 mov es:[si],ax
 mov es:[si+2],dx
 mov ax,[si+0xa002]
 sar ax,11
 cwd
 mov es:[si+0x4000],ax
 mov es:[si+0x4002],dx
 add si,4
 cmp si,[bp-4]
 jb .BFout_0
 jmp .BFreturn
.BFout_1:
 mov ax,[si+0xa000]
 sar ax,10
 cwd
 mov es:[si],ax
 mov es:[si+2],dx
 mov ax,[si+0xa002]
 sar ax,10
 cwd
 mov es:[si+0x4000],ax
 mov es:[si+0x4002],dx
 add si,4
 cmp si,[bp-4]
 jb .BFout_1
 jmp .BFreturn
.BFout_2:
 mov ax,[si+0xa000]
 sar ax,9
 cwd
 mov es:[si],ax
 mov es:[si+2],dx
 mov ax,[si+0xa002]
 sar ax,9
 cwd
 mov es:[si+0x4000],ax
 mov es:[si+0x4002],dx
 add si,4
 cmp si,[bp-4]
 jb .BFout_2
 jmp .BFreturn
.BFout_3:
 mov ax,[si+0xa000]
 sar ax,8
 cwd
 mov es:[si],ax
 mov es:[si+2],dx
 mov ax,[si+0xa002]
 sar ax,8
 cwd
 mov es:[si+0x4000],ax
 mov es:[si+0x4002],dx
 add si,4
 cmp si,[bp-4]
 jb .BFout_3
 jmp .BFreturn
.BFout_4:
 mov ax,[si+0xa000]
 sar ax,7
 cwd
 mov es:[si],ax
 mov es:[si+2],dx
 mov ax,[si+0xa002]
 sar ax,7
 cwd
 mov es:[si+0x4000],ax
 mov es:[si+0x4002],dx
 add si,4
 cmp si,[bp-4]
 jb .BFout_4
 jmp .BFreturn
.BFout_5:
 mov ax,[si+0xa000]
 sar ax,6
 cwd
 mov es:[si],ax
 mov es:[si+2],dx
 mov ax,[si+0xa002]
 sar ax,6
 cwd
 mov es:[si+0x4000],ax
 mov es:[si+0x4002],dx
 add si,4
 cmp si,[bp-4]
 jb .BFout_5
 jmp .BFreturn
.BFout_6:
 mov ax,[si+0xa000]
 sar ax,5
 cwd
 mov es:[si],ax
 mov es:[si+2],dx
 mov ax,[si+0xa002]
 sar ax,5
 cwd
 mov es:[si+0x4000],ax
 mov es:[si+0x4002],dx
 add si,4
 cmp si,[bp-4]
 jb .BFout_6
 jmp .BFreturn
.BFout_7:
 mov ax,[si+0xa000]
 sar ax,4
 cwd
 mov es:[si],ax
 mov es:[si+2],dx
 mov ax,[si+0xa002]
 sar ax,4
 cwd
 mov es:[si+0x4000],ax
 mov es:[si+0x4002],dx
 add si,4
 cmp si,[bp-4]
 jb .BFout_7
 jmp .BFreturn
.BFout_8:
 mov ax,[si+0xa000]
 sar ax,3
 cwd
 mov es:[si],ax
 mov es:[si+2],dx
 mov ax,[si+0xa002]
 sar ax,3
 cwd
 mov es:[si+0x4000],ax
 mov es:[si+0x4002],dx
 add si,4
 cmp si,[bp-4]
 jb .BFout_8
 jmp .BFreturn
.BFout_9:
 mov ax,[si+0xa000]
 sar ax,2
 cwd
 mov es:[si],ax
 mov es:[si+2],dx
 mov ax,[si+0xa002]
 sar ax,2
 cwd
 mov es:[si+0x4000],ax
 mov es:[si+0x4002],dx
 add si,4
 cmp si,[bp-4]
 jb .BFout_9
 jmp .BFreturn
.BFout_10:
 mov ax,[si+0xa000]
 sar ax,1
 cwd
 mov es:[si],ax
 mov es:[si+2],dx
 mov ax,[si+0xa002]
 sar ax,1
 cwd
 mov es:[si+0x4000],ax
 mov es:[si+0x4002],dx
 add si,4
 cmp si,[bp-4]
 jb .BFout_10
 jmp .BFreturn
.BFout_11:
 mov ax,[si+0xa000]
 cwd
 mov es:[si],ax
 mov es:[si+2],dx
 mov ax,[si+0xa002]
 cwd
 mov es:[si+0x4000],ax
 mov es:[si+0x4002],dx
 add si,4
 cmp si,[bp-4]
 jb .BFout_11
 jmp .BFreturn
.BFout_12:
 mov ax,[si+0xa000]
 mov dx,ax
 sar dx,15
 shl ax,1
 mov es:[si],ax
 mov es:[si+2],dx
 mov ax,[si+0xa002]
 mov dx,ax
 sar dx,15
 shl ax,1
 mov es:[si+0x4000],ax
 mov es:[si+0x4002],dx
 add si,4
 cmp si,[bp-4]
 jb .BFout_12
 jmp .BFreturn
.BFout_13:
 mov ax,[si+0xa000]
 mov dx,ax
 sar dx,14
 shl ax,2
 mov es:[si],ax
 mov es:[si+2],dx
 mov ax,[si+0xa002]
 mov dx,ax
 sar dx,14
 shl ax,2
 mov es:[si+0x4000],ax
 mov es:[si+0x4002],dx
 add si,4
 cmp si,[bp-4]
 jb .BFout_13
 jmp .BFreturn
.BFout_14:
 mov ax,[si+0xa000]
 mov dx,ax
 sar dx,13
 shl ax,3
 mov es:[si],ax
 mov es:[si+2],dx
 mov ax,[si+0xa002]
 mov dx,ax
 sar dx,13
 shl ax,3
 mov es:[si+0x4000],ax
 mov es:[si+0x4002],dx
 add si,4
 cmp si,[bp-4]
 jb .BFout_14
 jmp .BFreturn
.BFout_15:
 mov ax,[si+0xa000]
 mov dx,ax
 sar dx,12
 shl ax,4
 mov es:[si],ax
 mov es:[si+2],dx
 mov ax,[si+0xa002]
 mov dx,ax
 sar dx,12
 shl ax,4
 mov es:[si+0x4000],ax
 mov es:[si+0x4002],dx
 add si,4
 cmp si,[bp-4]
 jb .BFout_15
 jmp .BFreturn
.BFout_16:
 mov ax,[si+0xa000]
 mov dx,ax
 sar dx,11
 shl ax,5
 mov es:[si],ax
 mov es:[si+2],dx
 mov ax,[si+0xa002]
 mov dx,ax
 sar dx,11
 shl ax,5
 mov es:[si+0x4000],ax
 mov es:[si+0x4002],dx
 add si,4
 cmp si,[bp-4]
 jb .BFout_16
 jmp .BFreturn
.BFout_17:
 mov ax,[si+0xa000]
 mov dx,ax
 sar dx,10
 shl ax,6
 mov es:[si],ax
 mov es:[si+2],dx
 mov ax,[si+0xa002]
 mov dx,ax
 sar dx,10
 shl ax,6
 mov es:[si+0x4000],ax
 mov es:[si+0x4002],dx
 add si,4
 cmp si,[bp-4]
 jb .BFout_17
 jmp .BFreturn
.BFout_18:
 mov ax,[si+0xa000]
 mov dx,ax
 sar dx,9
 shl ax,7
 mov es:[si],ax
 mov es:[si+2],dx
 mov ax,[si+0xa002]
 mov dx,ax
 sar dx,9
 shl ax,7
 mov es:[si+0x4000],ax
 mov es:[si+0x4002],dx
 add si,4
 cmp si,[bp-4]
 jb .BFout_18
 jmp .BFreturn
.BFout_19:
 mov ax,[si+0xa000]
 mov dx,ax
 sar dx,8
 shl ax,8
 mov es:[si],ax
 mov es:[si+2],dx
 mov ax,[si+0xa002]
 mov dx,ax
 sar dx,8
 shl ax,8
 mov es:[si+0x4000],ax
 mov es:[si+0x4002],dx
 add si,4
 cmp si,[bp-4]
 jb .BFout_19
 jmp .BFreturn
.BFout_20:
 mov ax,[si+0xa000]
 mov dx,ax
 sar dx,7
 shl ax,9
 mov es:[si],ax
 mov es:[si+2],dx
 mov ax,[si+0xa002]
 mov dx,ax
 sar dx,7
 shl ax,9
 mov es:[si+0x4000],ax
 mov es:[si+0x4002],dx
 add si,4
 cmp si,[bp-4]
 jb .BFout_20
 jmp .BFreturn
.BFout_21:
 mov ax,[si+0xa000]
 mov dx,ax
 sar dx,6
 shl ax,10
 mov es:[si],ax
 mov es:[si+2],dx
 mov ax,[si+0xa002]
 mov dx,ax
 sar dx,6
 shl ax,10
 mov es:[si+0x4000],ax
 mov es:[si+0x4002],dx
 add si,4
 cmp si,[bp-4]
 jb .BFout_21
 jmp .BFreturn
.BFout_22:
 mov ax,[si+0xa000]
 mov dx,ax
 sar dx,5
 shl ax,11
 mov es:[si],ax
 mov es:[si+2],dx
 mov ax,[si+0xa002]
 mov dx,ax
 sar dx,5
 shl ax,11
 mov es:[si+0x4000],ax
 mov es:[si+0x4002],dx
 add si,4
 cmp si,[bp-4]
 jb .BFout_22
 jmp .BFreturn
.BFout_23:
 mov ax,[si+0xa000]
 mov dx,ax
 sar dx,4
 shl ax,12
 mov es:[si],ax
 mov es:[si+2],dx
 mov ax,[si+0xa002]
 mov dx,ax
 sar dx,4
 shl ax,12
 mov es:[si+0x4000],ax
 mov es:[si+0x4002],dx
 add si,4
 cmp si,[bp-4]
 jb .BFout_23
 jmp .BFreturn
.BFout_24:
 mov ax,[si+0xa000]
 mov dx,ax
 sar dx,3
 shl ax,13
 mov es:[si],ax
 mov es:[si+2],dx
 mov ax,[si+0xa002]
 mov dx,ax
 sar dx,3
 shl ax,13
 mov es:[si+0x4000],ax
 mov es:[si+0x4002],dx
 add si,4
 cmp si,[bp-4]
 jb .BFout_24
 jmp .BFreturn
.BFout_25:
 mov ax,[si+0xa000]
 mov dx,ax
 sar dx,2
 shl ax,14
 mov es:[si],ax
 mov es:[si+2],dx
 mov ax,[si+0xa002]
 mov dx,ax
 sar dx,2
 shl ax,14
 mov es:[si+0x4000],ax
 mov es:[si+0x4002],dx
 add si,4
 cmp si,[bp-4]
 jb .BFout_25
 jmp .BFreturn
.BFout_26:
 mov ax,[si+0xa000]
 mov dx,ax
 sar dx,1
 shl ax,15
 mov es:[si],ax
 mov es:[si+2],dx
 mov ax,[si+0xa002]
 mov dx,ax
 sar dx,1
 shl ax,15
 mov es:[si+0x4000],ax
 mov es:[si+0x4002],dx
 add si,4
 cmp si,[bp-4]
 jb .BFout_26
 jmp .BFreturn
.BFout_27:
 mov ax,[si+0xa000]
 mov dx,ax
 xor ax,ax
 mov es:[si],ax
 mov es:[si+2],dx
 mov ax,[si+0xa002]
 mov dx,ax
 xor ax,ax
 mov es:[si+0x4000],ax
 mov es:[si+0x4002],dx
 add si,4
 cmp si,[bp-4]
 jb .BFout_27
 jmp .BFreturn
.BFout_28:
 mov ax,[si+0xa000]
 mov dx,ax
 xor ax,ax
 shl dx,1
 mov es:[si],ax
 mov es:[si+2],dx
 mov ax,[si+0xa002]
 mov dx,ax
 xor ax,ax
 shl dx,1
 mov es:[si+0x4000],ax
 mov es:[si+0x4002],dx
 add si,4
 cmp si,[bp-4]
 jb .BFout_28
 jmp .BFreturn
.BFout_29:
 mov ax,[si+0xa000]
 mov dx,ax
 xor ax,ax
 shl dx,2
 mov es:[si],ax
 mov es:[si+2],dx
 mov ax,[si+0xa002]
 mov dx,ax
 xor ax,ax
 shl dx,2
 mov es:[si+0x4000],ax
 mov es:[si+0x4002],dx
 add si,4
 cmp si,[bp-4]
 jb .BFout_29
 jmp .BFreturn
.BFout_30:
 mov ax,[si+0xa000]
 mov dx,ax
 xor ax,ax
 shl dx,3
 mov es:[si],ax
 mov es:[si+2],dx
 mov ax,[si+0xa002]
 mov dx,ax
 xor ax,ax
 shl dx,3
 mov es:[si+0x4000],ax
 mov es:[si+0x4002],dx
 add si,4
 cmp si,[bp-4]
 jb .BFout_30
 jmp .BFreturn
.BFout_31:
 mov ax,[si+0xa000]
 mov dx,ax
 xor ax,ax
 shl dx,4
 mov es:[si],ax
 mov es:[si+2],dx
 mov ax,[si+0xa002]
 mov dx,ax
 xor ax,ax
 shl dx,4
 mov es:[si+0x4000],ax
 mov es:[si+0x4002],dx
 add si,4
 cmp si,[bp-4]
 jb .BFout_31
 jmp .BFreturn
.BFout_32:
 mov ax,[si+0xa000]
 mov dx,ax
 xor ax,ax
 shl dx,5
 mov es:[si],ax
 mov es:[si+2],dx
 mov ax,[si+0xa002]
 mov dx,ax
 xor ax,ax
 shl dx,5
 mov es:[si+0x4000],ax
 mov es:[si+0x4002],dx
 add si,4
 cmp si,[bp-4]
 jb .BFout_32
 jmp .BFreturn
.BFout_33:
 mov ax,[si+0xa000]
 mov dx,ax
 xor ax,ax
 shl dx,6
 mov es:[si],ax
 mov es:[si+2],dx
 mov ax,[si+0xa002]
 mov dx,ax
 xor ax,ax
 shl dx,6
 mov es:[si+0x4000],ax
 mov es:[si+0x4002],dx
 add si,4
 cmp si,[bp-4]
 jb .BFout_33
 jmp .BFreturn
.BFout_34:
 mov ax,[si+0xa000]
 mov dx,ax
 xor ax,ax
 shl dx,7
 mov es:[si],ax
 mov es:[si+2],dx
 mov ax,[si+0xa002]
 mov dx,ax
 xor ax,ax
 shl dx,7
 mov es:[si+0x4000],ax
 mov es:[si+0x4002],dx
 add si,4
 cmp si,[bp-4]
 jb .BFout_34
 jmp .BFreturn
.BFout_35:
 mov ax,[si+0xa000]
 mov dx,ax
 xor ax,ax
 shl dx,8
 mov es:[si],ax
 mov es:[si+2],dx
 mov ax,[si+0xa002]
 mov dx,ax
 xor ax,ax
 shl dx,8
 mov es:[si+0x4000],ax
 mov es:[si+0x4002],dx
 add si,4
 cmp si,[bp-4]
 jb .BFout_35
 jmp .BFreturn
.BFout_36:
 mov ax,[si+0xa000]
 mov dx,ax
 xor ax,ax
 shl dx,9
 mov es:[si],ax
 mov es:[si+2],dx
 mov ax,[si+0xa002]
 mov dx,ax
 xor ax,ax
 shl dx,9
 mov es:[si+0x4000],ax
 mov es:[si+0x4002],dx
 add si,4
 cmp si,[bp-4]
 jb .BFout_36
 jmp .BFreturn
.BFout_37:
 mov ax,[si+0xa000]
 mov dx,ax
 xor ax,ax
 shl dx,10
 mov es:[si],ax
 mov es:[si+2],dx
 mov ax,[si+0xa002]
 mov dx,ax
 xor ax,ax
 shl dx,10
 mov es:[si+0x4000],ax
 mov es:[si+0x4002],dx
 add si,4
 cmp si,[bp-4]
 jb .BFout_37
 jmp .BFreturn
.BFout_38:
 mov ax,[si+0xa000]
 mov dx,ax
 xor ax,ax
 shl dx,11
 mov es:[si],ax
 mov es:[si+2],dx
 mov ax,[si+0xa002]
 mov dx,ax
 xor ax,ax
 shl dx,11
 mov es:[si+0x4000],ax
 mov es:[si+0x4002],dx
 add si,4
 cmp si,[bp-4]
 jb .BFout_38
 jmp .BFreturn
.BFout_39:
 mov ax,[si+0xa000]
 mov dx,ax
 xor ax,ax
 shl dx,12
 mov es:[si],ax
 mov es:[si+2],dx
 mov ax,[si+0xa002]
 mov dx,ax
 xor ax,ax
 shl dx,12
 mov es:[si+0x4000],ax
 mov es:[si+0x4002],dx
 add si,4
 cmp si,[bp-4]
 jb .BFout_39
 jmp .BFreturn
.BFout_40:
 mov ax,[si+0xa000]
 mov dx,ax
 xor ax,ax
 shl dx,13
 mov es:[si],ax
 mov es:[si+2],dx
 mov ax,[si+0xa002]
 mov dx,ax
 xor ax,ax
 shl dx,13
 mov es:[si+0x4000],ax
 mov es:[si+0x4002],dx
 add si,4
 cmp si,[bp-4]
 jb .BFout_40
 jmp .BFreturn
.BFout_41:
 mov ax,[si+0xa000]
 mov dx,ax
 xor ax,ax
 shl dx,14
 mov es:[si],ax
 mov es:[si+2],dx
 mov ax,[si+0xa002]
 mov dx,ax
 xor ax,ax
 shl dx,14
 mov es:[si+0x4000],ax
 mov es:[si+0x4002],dx
 add si,4
 cmp si,[bp-4]
 jb .BFout_41
 jmp .BFreturn
.BFout_42:
 mov ax,[si+0xa000]
 mov dx,ax
 xor ax,ax
 shl dx,15
 mov es:[si],ax
 mov es:[si+2],dx
 mov ax,[si+0xa002]
 mov dx,ax
 xor ax,ax
 shl dx,15
 mov es:[si+0x4000],ax
 mov es:[si+0x4002],dx
 add si,4
 cmp si,[bp-4]
 jb .BFout_42
 jmp .BFreturn
.balign 2
.BFout_dispatch:
.word .BFout_0,.BFout_1,.BFout_2,.BFout_3,.BFout_4,.BFout_5,.BFout_6,.BFout_7,.BFout_8,.BFout_9,.BFout_10,.BFout_11
.word .BFout_12,.BFout_13,.BFout_14,.BFout_15,.BFout_16,.BFout_17,.BFout_18,.BFout_19,.BFout_20,.BFout_21,.BFout_22,.BFout_23
.word .BFout_24,.BFout_25,.BFout_26,.BFout_27,.BFout_28,.BFout_29,.BFout_30,.BFout_31,.BFout_32,.BFout_33,.BFout_34,.BFout_35
.word .BFout_36,.BFout_37,.BFout_38,.BFout_39,.BFout_40,.BFout_41,.BFout_42
.BFreturn:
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
