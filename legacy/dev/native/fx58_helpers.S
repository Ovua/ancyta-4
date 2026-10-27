.include "fx58.inc"

fx_select58:
 mov ss:[bp-4],ax
 imul ax,ax,36
 add ax,0x4800
 mov ss:[bp-2],ax
 lcall 0xf100,80
 retf

fx_delete58:
 cmp ax,128
 jae 1f
 push 0
 push 0
 push ax
 lcall 0xd0c0,0xb19
 add sp,6
1:retf

fx_clone58:
 mov ax,ss:[bp-20]
 mov dx,ss:[bp-18]
 mov ss:[bp-5310],ax
 mov ss:[bp-5308],dx
 lcall 0xf100,64
 test ax,ax
 js clone_done58
 mov ss:[bp-5304],ax
 mov ax,ss:[bp-32]
 mov dx,ss:[bp-30]
 mov ss:[bp-5318],ax
 mov ss:[bp-5316],dx
 mov word ptr ss:[bp-5314],0
 mov word ptr ss:[bp-5312],0
 mov word ptr ss:[bp-5440],1
 mov word ptr ss:[bp-5342],1
 mov word ptr ss:[bp-5344],0
1:lcall 0xf100,92
 lcall 0xf100,56
 cmp al,0x75
 je clone_cancel58
 cmp al,'A'
 jb 2f
 cmp al,'O'
 ja 2f
 mov ss:[bp-5344],ax
 jmp clone_cancel58
2:cmp word ptr [0xa7ae],0
 jne clone_cancel58
 mov ax,ss:[bp-5314]
 mov dx,ss:[bp-5312]
 cmp dx,ss:[bp-5308]
 jb 1b
 cmp ax,ss:[bp-5310]
 jb 1b

 mov ax,0xa2ae
 mov es,ax
 mov ax,ss:[bp-5304]
 imul di,ax,36
 add di,0x4800
 mov si,ss:[bp-2]
 mov bx,16
3:mov ax,es:[si+16]
 mov es:[di+16],ax
 add si,2
 add di,2
 add bx,2
 cmp bx,32
 jb 3b

 mov bx,ss:[bp+FMASTER]
 imul bx,bx,36
 mov ax,es:[bx+0x4811]
 mov es:[di+1],ax
 mov bx,ss:[bp-4]
 mov ax,1
 lcall 0xb99a,0x9c0
 mov cx,ax
 mov bx,ss:[bp-5304]
 mov ax,4
 lcall 0xb99a,0x9c0
 mov ax,ss:[bp-5304]
 mov word ptr ss:[bp-5304],-1
 mov word ptr ss:[bp-5342],0
clone_done58:
 retf
clone_cancel58:
 mov ax,ss:[bp-5304]
 lcall 0x6c00,0x120
 mov word ptr ss:[bp-5304],-1
 mov word ptr ss:[bp-5342],0
 mov ax,-22
 retf

fx_swap58:
 mov bx,ss:[bp-5304]
 mov ax,1
 lcall 0xb99a,0x9c0
 mov ss:[bp+FBPM],ax
 push ax
 mov ax,ss:[bp+UI_SID]
 lcall 0x6c00,0x70
 pop ax
 lcall 0xf100,UI_PROCESS_SWAP_FAR
 mov ax,ss:[bp-5304]
 lcall 0x6c00,0x120
 test ax,ax
 jns 1f
 lcall 0xf100,UI_PROCESS_SWAP_FAR
 mov ax,-23
 retf
1:mov bx,ss:[bp-4]
 mov ax,5
 lcall 0xb99a,0x9c0
 mov cx,ss:[bp+FBPM]
 mov bx,ss:[bp-4]
 mov ax,4
 lcall 0xb99a,0x9c0

 cmp word ptr ss:[bp+FKIND],2
 jne 2f
 cmp word ptr ss:[bp+FRESET],0
 jne 2f
 mov bx,ss:[bp+FBACKUP]
 mov cx,ss:[bp+FSAVE+20]
 mov ax,4
 lcall 0xb99a,0x9c0
2:xor ax,ax
 retf

geo_ptr58:
 cmp ax,62
 jb 1f
 sub ax,62
 imul di,ax,36
 add di,0x3600
 jmp 2f
1:imul di,ax,36
2:mov ax,0x7a00
 mov es,ax
 ret

fx_registry58:
 push ax
 mov ax,ss:[bp+FMASTER]
 lcall 0x7900,0x420
 pop dx
 jc 9f
 xor si,si
1:test dx,dx
 jnz 2f
 mov ax,es:[di]
 mov ss:[bp+si+FCACHE],ax
 jmp 3f
2:mov ax,ss:[bp+si+FCACHE]
 mov es:[di],ax
3:add di,2
 add si,2
 cmp si,16
 jb 1b
 push dx
 mov ax,ss:[bp+FMASTER]
 call geo_ptr58
 pop dx
 xor si,si
4:test dx,dx
 jnz 5f
 mov ax,es:[di]
 mov ss:[bp+si+FGEO],ax
 jmp 6f
5:mov ax,ss:[bp+si+FGEO]
 mov es:[di],ax
6:add di,2
 add si,2
 cmp si,36
 jb 4b
9:retf

fx_config58:
 mov ax,ss:[bp+FINDEX]
 test ax,ax
 jnz 1f
 mov ax,ss:[bp-5300]
 mov ss:[bp+FCACHE+2],ax
 mov ax,ss:[bp-5464]
 mov ss:[bp+FCACHE+4],ax
 mov ax,ss:[bp-6806]
 mov ss:[bp+FCACHE+6],ax
 mov ax,ss:[bp-6808]
 mov ss:[bp+FCACHE+8],ax
 retf
1:cmp ax,1
 jne 2f
 mov ax,ss:[bp-5300]
 mov ss:[bp+FCACHE+10],al
 mov ax,ss:[bp-6802]
 mov ss:[bp+FCACHE+11],al
 mov ax,ss:[bp-6804]
 mov ss:[bp+FCACHE+12],al
 retf
2:mov ax,ss:[bp-5300]
 mov ss:[bp+FCACHE+14],ax
 mov ax,ss:[bp-6974]
 shl ax,2
 or ax,ss:[bp-6972]
 shl ax,2
 or ax,ss:[bp-6970]
 shl ax,3
 and byte ptr ss:[bp+FCACHE],7
 or ss:[bp+FCACHE],al
 retf

fx_stage58:
 mov ax,ss:[bp+FINDEX]
 test ax,ax
 jnz 1f
 mov word ptr ss:[bp-5298],5
 mov ax,ss:[bp+FCACHE+2]
 mov ss:[bp-5300],ax
 mov ax,ss:[bp+FCACHE+4]
 mov ss:[bp-5464],ax
 mov ax,ss:[bp+FCACHE+6]
 mov ss:[bp-6806],ax
 mov ax,ss:[bp+FCACHE+8]
 mov ss:[bp-6808],ax
 retf
1:cmp ax,1
 jne 2f
 mov word ptr ss:[bp-5298],4
 xor ax,ax
 mov al,ss:[bp+FCACHE+10]
 mov ss:[bp-5300],ax
 mov al,ss:[bp+FCACHE+11]
 mov ss:[bp-6802],ax
 mov al,ss:[bp+FCACHE+12]
 mov ss:[bp-6804],ax
 retf
2:mov word ptr ss:[bp-5298],2
 mov ax,ss:[bp+FCACHE+14]
 mov ss:[bp-5300],ax
 xor ax,ax
 mov al,ss:[bp+FCACHE]
 call decode_controls58
 mov bx,ss:[bp-4]
 mov ax,1
 lcall 0xb99a,0x9c0
 mov ss:[bp-5476],ax
 retf
decode_controls58:
 shr ax,3
 mov dx,ax
 and dx,3
 mov ss:[bp-6970],dx
 shr ax,2
 mov dx,ax
 and dx,3
 mov ss:[bp-6972],dx
 shr ax,2
 and ax,1
 mov ss:[bp-6974],ax
 ret

fx_geometry58:
 mov si,ss:[bp+FINDEX]
 imul si,si,12
 add si,FGEO
 mov ax,ss:[bp+si]
 mov dx,ss:[bp+si+2]
 call scale_position58
 mov ss:[bp-24],ax
 mov ss:[bp-22],dx
 mov ax,ss:[bp+si+4]
 mov dx,ss:[bp+si+6]
 call scale_position58
 sub ax,1
 sbb dx,0
 mov ss:[bp-28],ax
 mov ss:[bp-26],dx
 mov ax,0xa2ae
 mov es,ax
 mov bx,ss:[bp-2]
 mov ax,ss:[bp-24]
 mov dx,ss:[bp-22]
 mov es:[bx+20],ax
 mov es:[bx+22],dx
 mov ax,ss:[bp-28]
 mov dx,ss:[bp-26]
 mov es:[bx+24],ax
 mov es:[bx+26],dx
 retf
scale_position58:
 cmp dx,ss:[bp+si+10]
 ja full_position58
 jb 1f
 cmp ax,ss:[bp+si+8]
 jae full_position58
1:mov bx,ss:[bp-20]
 mov cx,ss:[bp-18]
 cmp bx,ss:[bp+si+8]
 jne 2f
 cmp cx,ss:[bp+si+10]
 jne 2f
 ret
full_position58:
 mov ax,ss:[bp-20]
 mov dx,ss:[bp-18]
 ret
2:push si

 mov ss:[bp+FMATH+8],ax
 mov ss:[bp+FMATH+10],dx
 mul bx
 mov ss:[bp+FMATH],ax
 mov ss:[bp+FMATH+2],dx
 mov ax,ss:[bp+FMATH+10]
 mul cx
 mov ss:[bp+FMATH+4],ax
 mov ss:[bp+FMATH+6],dx
 mov ax,ss:[bp+FMATH+8]
 mul cx
 add ss:[bp+FMATH+2],ax
 adc ss:[bp+FMATH+4],dx
 adc word ptr ss:[bp+FMATH+6],0
 mov ax,ss:[bp+FMATH+10]
 mul bx
 add ss:[bp+FMATH+2],ax
 adc ss:[bp+FMATH+4],dx
 adc word ptr ss:[bp+FMATH+6],0
 mov bx,ss:[bp+si+8]
 mov si,ss:[bp+si+10]
 mov cx,32
3:shl word ptr ss:[bp+FMATH],1
 rcl word ptr ss:[bp+FMATH+2],1
 rcl word ptr ss:[bp+FMATH+4],1
 rcl word ptr ss:[bp+FMATH+6],1
 mov dx,ss:[bp+FMATH+6]
 cmp dx,si
 jb 4f
 ja 5f
 mov ax,ss:[bp+FMATH+4]
 cmp ax,bx
 jb 4f
5:sub ss:[bp+FMATH+4],bx
 sbb ss:[bp+FMATH+6],si
 or word ptr ss:[bp+FMATH],1
4:loop 3b
 mov ax,ss:[bp+FMATH]
 mov dx,ss:[bp+FMATH+2]
 pop si
 ret

fx_ui_load58:
 cmp word ptr ss:[bp-5298],2
 jne 9f
 pusha
 push es
 mov ax,ss:[bp-4]
 lcall 0x7900,0x420
 jc 8f
 test byte ptr es:[di],4
 jnz 4f
 mov word ptr ss:[bp-6970],0
 mov word ptr ss:[bp-6972],0
 mov word ptr ss:[bp-6974],0
 jmp 1f
4:
 mov ax,es:[di+14]
 mov ss:[bp-5300],ax
 xor ax,ax
 mov al,es:[di]
 call decode_controls58
1:xor bx,bx
 mov bl,es:[di+1]
 test bx,bx
 jz 2f
 dec bx
 jmp 3f
2:mov bx,ss:[bp-4]
3:mov ax,1
 lcall 0xb99a,0x9c0
 mov ss:[bp-5476],ax
 push ax
 mov ax,ss:[bp-4]
 lcall 0x7900,0x420
 pop ax
 jc 8f
 test byte ptr es:[di],4
 jnz 8f
 mov ss:[bp-5300],ax
8:pop es
 popa
9:retf

fx_forget58:
 pusha
 push es
 mov bx,ax
 lcall 0x7900,0x420
 jc 8f
 xor ax,ax
 mov al,es:[di+1]
 mov word ptr es:[di],0
 mov byte ptr es:[di+13],0
 test ax,ax
 jz 8f
 dec ax
 cmp ax,bx
 je 8f
 lcall 0x6c00,0x120
8:pop es
 popa
 retf
fx_allocated58:
 pusha
 push es
 push ax
 lcall 0x6c00,0x170
 pop dx
 inc dx
 lcall 0xfbb0,0x220
 jc 8f
 add di,208
 mov cx,128
1:cmp es:[di+1],dl
 jne 2f
 mov word ptr es:[di],0
 mov byte ptr es:[di+13],0
2:add di,16
 loop 1b
8:pop es
 popa
 retf
fx_enum58:
 cmp byte ptr es:[bx+0x4800],0
 je 9f
 pusha
 push es
 mov dx,cx
 inc dl
 lcall 0xfbb0,0x220
 jc 8f
 add di,208
 mov cx,128
1:cmp es:[di+1],dl
 je 7f
 add di,16
 loop 1b
8:mov ax,1
 jmp 6f
7:xor ax,ax
6:test ax,ax
 pop es
 popa
9:retf
