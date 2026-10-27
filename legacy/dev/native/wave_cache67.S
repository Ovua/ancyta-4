wave_slot67:
 mov bx,ax
 and bx,63
 imul bx,bx,W_SLOT
 add bx,W_CACHE
 ret
wave_cache_load67:
 stc
 ret
 cmp word ptr ss:[bp+UI_ZOOM],0
 jne wc_miss67
 mov ax,ss:[bp+UI_SID]
 call wave_slot67
 inc ax
 cmp cs:[bx],ax
 jne wc_miss67
 mov ax,ss:[bp+UI_LEN]
 cmp cs:[bx+2],ax
 jne wc_miss67
 mov ax,ss:[bp+UI_LEN+2]
 cmp cs:[bx+4],ax
 jne wc_miss67
 mov ax,ss:[bp+UI_BASE]
 cmp cs:[bx+6],ax
 jne wc_miss67
 mov ax,ss:[bp+UI_BASE+2]
 cmp cs:[bx+8],ax
 jne wc_miss67
 mov ax,ss:[bp+UI_STEREO]
 cmp cs:[bx+10],ax
 jne wc_miss67
 mov di,bx
 xor si,si
1:mov ax,si
 mov cx,64
 mul cx
 mov cx,240
 div cx
 shl ax,1
 mov bx,di
 add bx,ax
 mov ax,cs:[bx+12]
 mov bx,si
 shl bx,1
 add bx,bp
 mov ss:[bx+UI_PEAKS],ax
 inc si
 cmp si,240
 jb 1b
 mov word ptr ss:[bp+UI_WAVEPREVIEW],1
 clc
 ret
wc_miss67:
 stc
 ret

chop_preview55:
 pusha
 call wave_cache_load67
 popa
 retf

wave_cache_save67:
 ret
 cmp word ptr ss:[bp+UI_ZOOM],0
 jne wc_save_done67
 mov ax,ss:[bp+UI_SID]
 call wave_slot67
 mov di,bx
 mov word ptr cs:[di],0
 mov ax,ss:[bp+UI_LEN]
 mov dx,ss:[bp+UI_LEN+2]
 mov cs:[di+2],ax
 mov cs:[di+4],dx
 mov ax,ss:[bp+UI_BASE]
 mov dx,ss:[bp+UI_BASE+2]
 mov cs:[di+6],ax
 mov cs:[di+8],dx
 mov ax,ss:[bp+UI_STEREO]
 mov cs:[di+10],ax
 push di
 add di,12
 xor si,si
 xor cx,cx
 mov bx,32767
 mov dx,-32768
wc_reduce67:
 mov ax,ss:[bp+si+UI_RAW16]
 cmp ax,bx
 jge 1f
 mov bx,ax
1:mov ax,ss:[bp+si+UI_RAW16+2]
 cmp ax,dx
 jle 2f
 mov dx,ax
2:add si,4
 add cx,64
 cmp cx,240
 jb wc_reduce67
 sub cx,240
 mov al,bh
 mov ah,dh
 mov cs:[di],ax
 add di,2
 mov bx,32767
 mov dx,-32768
 cmp si,960
 jb wc_reduce67
 pop di
 mov ax,ss:[bp+UI_SID]
 inc ax
 mov cs:[di],ax
wc_save_done67:
 ret

wave_invalidate55:
 retf
 push bx
 cmp ax,128
 jae 1f
 call wave_slot67
 inc ax
 cmp cs:[bx],ax
 jne 2f
 mov word ptr cs:[bx],0
2:dec ax
1:pop bx
 retf
