wave_start67:
 lcall 0x6c00,0x250
 pusha
 push es
 lcall 0x6c00,0x1500
 mov word ptr ss:[bp+UI_WAVESTATUS],0
 mov word ptr ss:[bp+UI_WAVEPENDING],0
 mov word ptr ss:[bp+UI_BUSY],0
 mov word ptr ss:[bp+UI_WAVEQUANT],0
 cmp word ptr ss:[bp+UI_FXMODE],0
 jne wstart_done67
 call wave_bounds67
 jc wstart_invalid67
 mov ax,ss:[bp+UI_VIEWLEN]
 mov dx,ss:[bp+UI_VIEWLEN+2]
 mov cx,ax
 or cx,dx
 jz wstart_done67
 mov cs:[J_BP],bp
 mov cx,ss
 mov cs:[J_SS],cx
 mov cx,240
 lcall 0xf100,0x4c
 mov cs:[J_STEP],ax
 mov cs:[J_STEP+2],dx
 mov cs:[J_REM],bx
 mov ax,ss:[bp+UI_SID]
 mov cs:[J_SID],ax
 mov ax,ss:[bp+UI_STEREO]
 cmp ax,1
 ja wstart_done67
 mov cs:[J_STEREO],ax
 lea si,[bp+UI_BASE]
 mov di,J_BASE
 mov ax,ss:[si]
 mov cs:[di],ax
 mov ax,ss:[si+2]
 mov cs:[di+2],ax
 mov ax,ss:[bp+UI_LEN]
 mov dx,ss:[bp+UI_LEN+2]
 mov cs:[J_LEN],ax
 mov cs:[J_LEN+2],dx
 mov ax,ss:[bp+UI_VIEWSTART]
 mov dx,ss:[bp+UI_VIEWSTART+2]
 mov cs:[J_START],ax
 mov cs:[J_START+2],dx
 mov ax,ss:[bp+UI_VIEWLEN]
 mov dx,ss:[bp+UI_VIEWLEN+2]
 mov cs:[J_VIEW],ax
 mov cs:[J_VIEW+2],dx
 mov word ptr cs:[J_PHASE],3
 mov word ptr cs:[J_CHANNEL],0
 mov word ptr cs:[J_BLOCKS],0
 mov word ptr cs:[J_STAGE],0
 mov word ptr ss:[bp+UI_WAVEPENDING],1
 mov word ptr ss:[bp+UI_WAVEPREVIEW],2
 call wave_cache_load67
 jmp wstart_done67
wstart_invalid67:
 mov word ptr ss:[bp+UI_WAVESTATUS],1
wstart_done67:
 pop es
 popa
 retf

editor_wait67:
 push es
 push di
 push bx
 lcall 0xfbb0,0x220
 jc 1f
 mov es:[di+204],bp
 mov es:[di+206],ss
1:lcall 0x6c00,0x1d60
 push -1
 lcall 0xbde3,0xe
 add sp,2
 lcall 0x6c00,0x1d70
 push ax
 lcall 0xfbb0,0x220
 jc 2f
 mov word ptr es:[di+204],0
 mov word ptr es:[di+206],0
2:pop ax
 pop bx
 pop di
 pop es
 retf

editor_idle67:
 pusha
 push ds
 push es
 mov ax,0x8010
 mov ds,ax
 cmp word ptr [0x12be],0
 jne wi_done67
 cmp byte ptr [0xd6ab],0
 jne wi_done67
 lcall 0xfbb0,0x220
 jc wi_done67
 mov ax,ss
 cmp es:[di+206],ax
 jne wi_done67
 mov bp,es:[di+204]
 test bp,bp
 jz wi_done67
 lcall 0x6c00,0x210
 jc wi_done67
 cmp word ptr ss:[bp+UI_WAVEGUARD],0
 jne wi_done67
 mov word ptr ss:[bp+UI_WAVEGUARD],1
 call diag_idle_input69

 cmp word ptr ss:[bp+UI_REC],0
 je wi_unlock67
 mov ax,ss:[bp+UI_LEN]
 or ax,ss:[bp+UI_LEN+2]
 jz wi_unlock67
 lcall 0x6c00,0x230
wi_display67:
 cmp word ptr ss:[bp+UI_WAVEQUANT],0
 je wi_unlock67
 mov ax,[0xd69f]
 mov dx,ax
 sub ax,ss:[bp+UI_WAVETICK]
 cmp word ptr ss:[bp+UI_WAVEPENDING],0
 je 1f
 cmp ax,10
 jb wi_unlock67
1:mov ss:[bp+UI_WAVETICK],dx
 mov word ptr ss:[bp+UI_WAVEQUANT],0
 lcall 0xf100,0x3c
wi_unlock67:
 mov word ptr ss:[bp+UI_WAVEGUARD],0
wi_done67:
 pop es
 pop ds
 popa
 retf

wave_cancel67:
 mov word ptr cs:[0x1d00],0
 mov word ptr cs:[0x1d02],16
 mov word ptr cs:[0x1cc6],16
 mov word ptr ss:[bp+UI_WAVEPENDING],0
 mov word ptr ss:[bp+UI_WAVESTATUS],2
 mov word ptr ss:[bp+UI_WAVEQUANT],1
 retf
editor_cancel_active67:
 pusha
 push es
 lcall 0xfbb0,0x220
 jc 1f
 mov ax,ss
 cmp es:[di+206],ax
 jne 1f
 mov bp,es:[di+204]
 test bp,bp
 jz 1f
 lcall 0x6c00,0x1e0
1:pop es
 popa
 retf
