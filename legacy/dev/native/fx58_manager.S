.include "fx58_ui.inc"
.include "fx58.inc"
 jmp fx_render58
.org 0x410
 jmp fx_reset58
.org 0x420
 jmp fx_cache58
.org 0x430
 jmp fx_ui_save58
.org 0x440
 jmp fx_ui_restore58
.org 0x450
 jmp fx_core58

fx_cache58:
 cmp ax,128
 jae 1f
 push ax
 lcall 0xfbb0,0x220
 pop ax
 jc 1f
 shl ax,4
 add di,208
 add di,ax
 clc
 retf
1:stc
 retf

fx_reset58:
 mov ax,ss:[bp-5298]
 cmp ax,2
 je 1f
 cmp ax,4
 je 1f
 cmp ax,5
 jne 2f
1:mov word ptr ss:[bp+FRESET],1
 mov word ptr ss:[bp-5460],5
 mov word ptr ss:[bp-5442],0
 jmp fx_begin58
2:retf
fx_render58:

 cmp word ptr ss:[bp-5460],5
 jne fx_render_apply59
 cmp word ptr ss:[bp-5462],0
 jne fx_render_apply59

 cmp word ptr ss:[bp-92],0
 je fx_render_neutral60
 cmp word ptr ss:[bp+FRESET],0
 je fx_render_apply59
fx_render_neutral60:
 mov ax,ss:[bp-4]
 lcall 0x7900,0x420
 jc fx_render_apply59
 mov ax,ss:[bp-5298]
 mov dl,1
 cmp ax,5
 je fx_render_test59
 mov dl,2
 cmp ax,4
 je fx_render_test59
 mov dl,4
fx_render_test59:
 test es:[di],dl
 jz fx_reset58
fx_render_apply59:
 mov word ptr ss:[bp+FRESET],0
fx_begin58:
 mov word ptr ss:[bp-92],0
 mov word ptr ss:[bp-5344],0
 cmp word ptr [0xa7ae],0
 je 1f
 mov word ptr ss:[bp-92],-20
 retf
1:cmp word ptr ss:[bp-2],0
 je 9f
 mov word ptr ss:[bp+FRESULT],0
 mov word ptr ss:[bp+FNEW],0
 mov word ptr ss:[bp+FBACKUP],-1
 mov word ptr ss:[bp+FWORK],-1
 mov ax,ss:[bp-4]
 mov ss:[bp+FMASTER],ax
 mov ax,ss:[bp-5460]
 mov ss:[bp+FCOMMIT],ax
 mov ax,ss:[bp-5298]
 mov ss:[bp+FKIND],ax
 call fx_save_near58
 lcall 0xf100,88
 mov ax,ss:[bp-5304]
 lcall 0x6c00,0x120
 mov word ptr ss:[bp-5304],-1
 xor ax,ax
 lcall 0x6c00,0x130

 mov al,ss:[bp+FCACHE+1]
 xor ah,ah
 dec ax
 mov ss:[bp+FBACKUP],ax
 mov ax,ss:[bp+FKIND]
 mov bx,0
 cmp ax,5
 je 2f
 inc bx
 cmp ax,4
 je 2f
 inc bx
2:mov ss:[bp+FINDEX],bx
 mov cx,bx
 mov ax,1
 shl ax,cl
 mov ss:[bp+FPENDING],ax
 cmp word ptr ss:[bp+FRESET],0
 je fx_apply58
 test ss:[bp+FCACHE],al
 jnz fx_remove58

 jmp fx_finish58
9:retf

fx_remove58:
 not al
 and ss:[bp+FCACHE],al

 xor bx,bx
 xor cx,cx
 xor dx,dx
 mov dl,ss:[bp+FCACHE+13]
1:mov ax,dx
 and ax,3
 jz 3f
 shr dx,2
 dec ax
 cmp ax,ss:[bp+FINDEX]
 je 1b
 inc ax
 shl ax,cl
 or bx,ax
 add cl,2
 jmp 1b
3:mov ss:[bp+FCACHE+13],bl
 mov al,ss:[bp+FCACHE]
 and al,7
 jnz fx_have_snapshot58

 mov ax,ss:[bp+FBACKUP]
 mov ss:[bp+FWORK],ax
 mov word ptr ss:[bp+FBACKUP],-1
 mov word ptr ss:[bp+FCACHE],0
 jmp fx_publish58

fx_apply58:

 mov ax,ss:[bp+FPENDING]
 test ss:[bp+FCACHE],al
 jnz 2f
 mov ax,ss:[bp+FINDEX]
 inc ax
 mov dl,ss:[bp+FCACHE+13]
 mov cl,0
1:test dl,3
 jz 3f
 shr dl,2
 add cl,2
 jmp 1b
3:shl al,cl
 or ss:[bp+FCACHE+13],al

 mov si,ss:[bp+FINDEX]
 imul si,si,12
 mov ax,ss:[bp-24]
 mov dx,ss:[bp-22]
 mov ss:[bp+si+FGEO],ax
 mov ss:[bp+si+FGEO+2],dx
 mov ax,ss:[bp-28]
 mov dx,ss:[bp-26]
 add ax,1
 adc dx,0
 mov ss:[bp+si+FGEO+4],ax
 mov ss:[bp+si+FGEO+6],dx
 mov ax,ss:[bp-20]
 mov dx,ss:[bp-18]
 mov ss:[bp+si+FGEO+8],ax
 mov ss:[bp+si+FGEO+10],dx
2:lcall 0x6c00,0x1b0
 mov ax,ss:[bp+FPENDING]
 or ss:[bp+FCACHE],al
 cmp word ptr ss:[bp+FBACKUP],-1
 jne fx_have_snapshot58
 mov word ptr ss:[bp+FACTIVE],1
 lcall 0x6c00,0x100
 test ax,ax
 js fx_fail58
 mov ss:[bp+FBACKUP],ax

 push ax
 imul bx,ax,36
 mov ax,0xa2ae
 mov es,ax
 mov byte ptr es:[bx+0x4800],1
 pop ax
 inc word ptr ss:[bp+FNEW]
 inc ax
 mov ss:[bp+FCACHE+1],al

fx_have_snapshot58:
 mov word ptr ss:[bp+FACTIVE],1
 mov ax,ss:[bp+FBACKUP]
 lcall 0x6c00,0x160
 lcall 0x6c00,0x100
 test ax,ax
 js fx_fail58
 mov ss:[bp+FWORK],ax
 lcall 0x6c00,0x160
 xor ax,ax
 mov al,ss:[bp+FCACHE+13]
 mov ss:[bp+FORDER],ax

 cmp word ptr ss:[bp+FKIND],2
 jne fx_next58
 cmp word ptr ss:[bp+FRESET],0
 jne fx_next58
 mov cx,ss:[bp+FSAVE+20]
 mov bx,ss:[bp-4]
 mov ax,4
 lcall 0xb99a,0x9c0
fx_next58:
 mov ax,ss:[bp+FORDER]
 and ax,3
 jz fx_ready58
 shr word ptr ss:[bp+FORDER],2
 dec ax
 mov ss:[bp+FINDEX],ax
 mov cx,ax
 mov ax,1
 shl ax,cl
 test ss:[bp+FCACHE],al
 jz fx_next58
 lcall 0x6c00,0x150
 lcall 0x6c00,0x140
 lcall 0xf100,UI_PROCESS_EXECUTE_FAR
 test ax,ax
 js fx_fail58
 lcall 0xf100,UI_PROCESS_REPLACE_FAR
 test ax,ax
 js fx_fail58
 jmp fx_next58
fx_ready58:
 cmp word ptr ss:[bp+FCOMMIT],0
 jne fx_publish58

 mov ax,ss:[bp+FWORK]
 mov ss:[bp-5304],ax
 mov word ptr ss:[bp+FWORK],-1
 jmp fx_cleanup58

fx_publish58:
 mov ax,ss:[bp+FMASTER]
 lcall 0x6c00,0x160
 mov ax,ss:[bp+FWORK]
 mov ss:[bp-5304],ax

 lcall 0x6c00,0x110
 test ax,ax
 js fx_fail58
 mov word ptr ss:[bp+FWORK],-1
 mov word ptr ss:[bp-5304],-1
 mov ax,1
 lcall 0x6c00,0x130
 mov word ptr ss:[bp+FNEW],0
 jmp fx_cleanup58

fx_fail58:
 mov ss:[bp+FRESULT],ax
 mov ax,ss:[bp-5304]
 lcall 0x6c00,0x120
 mov word ptr ss:[bp-5304],-1
fx_cleanup58:
 mov ax,ss:[bp+FWORK]
 lcall 0x6c00,0x120
 cmp word ptr ss:[bp+FNEW],0
 je fx_finish58
 mov ax,ss:[bp+FBACKUP]
 lcall 0x6c00,0x120
fx_finish58:
 mov word ptr ss:[bp+FACTIVE],0
 mov word ptr ss:[bp-5342],0
 mov ax,ss:[bp+FMASTER]
 lcall 0x6c00,0x160
 call fx_restore_near58
 mov ax,ss:[bp+FCOMMIT]
 mov ss:[bp-5460],ax
 mov ax,ss:[bp+FRESULT]
 mov ss:[bp-92],ax
 mov word ptr ss:[bp-5462],0
 test ax,ax
 jnz 1f
 cmp word ptr ss:[bp+FCOMMIT],0
 jne 2f
 mov word ptr ss:[bp-5462],1
2:
 mov word ptr ss:[bp-5340],0
 cmp word ptr ss:[bp+FRESET],0
 je 1f
 lcall 0xb99a,0x500
 lcall 0xb99a,0x1040
 lcall 0x6c00,0x1a0
1:lcall 0xf100,UI_PROCESS_SCAN_FAR
 mov ax,ss:[bp+FRESULT]
 mov ss:[bp-92],ax
 retf

fx_ui_save58:
 call fx_save_near58
 retf
fx_ui_restore58:
 call fx_restore_near58
 retf
fx_save_near58:
 pusha
 xor di,di
1:mov si,cs:[di+fx_fields58]
 mov ax,ss:[bp+si]
 mov ss:[bp+di+FSAVE],ax
 add di,2
 cmp di,24
 jb 1b
 popa
 ret
fx_restore_near58:
 pusha
 xor di,di
1:mov si,cs:[di+fx_fields58]
 mov ax,ss:[bp+di+FSAVE]
 mov ss:[bp+si],ax
 add di,2
 cmp di,24
 jb 1b
 popa
 ret
fx_fields58:
 .word -5298,-5300,-5464,-6802,-6804,-6806,-6808,-6970,-6972,-6974,-5476,-5302

fx_core58:
 pusha
 push es
 lcall 0xfbb0,0x220
 jc fx_workspace_bad60
 mov ax,ss
 mov dx,es
 cmp ax,dx
 jne fx_workspace_bad60
 add di,2688
 mov ss:[bp+FSCRATCH60],di

 mov word ptr ss:[bp-6820],0
 pop es
 popa
 xor ax,ax
 retf
fx_workspace_bad60:
 pop es
 popa
 mov ax,-23
 retf
