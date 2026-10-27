wave_step67:
 pusha
 push es
 cmp cs:[J_BP],bp
 jne ws_done67
 mov ax,ss
 cmp cs:[J_SS],ax
 jne ws_done67
 mov ax,ss:[bp+UI_SID]
 cmp cs:[J_SID],ax
 jne ws_cancel67
 mov ax,ss:[bp+UI_BASE]
 cmp cs:[J_BASE],ax
 jne ws_cancel67
 mov ax,ss:[bp+UI_BASE+2]
 cmp cs:[J_BASE+2],ax
 jne ws_cancel67
 cmp word ptr [0xa7ae],0
 jne ws_done67
 cmp byte ptr [0xd0ac],0
 jne ws_done67
 lcall 0xd09d,5
 test ax,ax
 jnz ws_done67
 cmp word ptr cs:[J_PHASE],3
 jne ws_column_test67
 mov ax,cs:[J_BASE]
 mov dx,cs:[J_BASE+2]
 add ax,cs:[J_START]
 adc dx,cs:[J_START+2]
 cmp word ptr cs:[J_CHANNEL],0
 je 1f
 add ax,cs:[J_LEN]
 adc dx,cs:[J_LEN+2]
1:mov cs:[J_SRC],ax
 mov cs:[J_SRC+2],dx
 add ax,cs:[J_VIEW]
 adc dx,cs:[J_VIEW+2]
 mov cs:[J_END],ax
 mov cs:[J_END+2],dx
 mov word ptr cs:[J_COLUMN],0
 mov word ptr cs:[J_ACC],0
 mov word ptr cs:[J_BUFFERED],0
 mov word ptr cs:[J_PHASE],1
ws_column_test67:
 cmp word ptr cs:[J_PHASE],1
 jne ws_read67
 mov ax,cs:[J_STEP]
 mov dx,cs:[J_STEP+2]
 mov bx,cs:[J_REM]
 add cs:[J_ACC],bx
 cmp word ptr cs:[J_ACC],240
 jb 1f
 sub word ptr cs:[J_ACC],240
 add ax,1
 adc dx,0
1:mov bx,ax
 or bx,dx
 mov cs:[J_ADVANCE],bx
 jnz 2f
 inc ax
2:mov cs:[J_LEFT],ax
 mov cs:[J_LEFT+2],dx
 mov bx,32767
 mov dx,-32768
 cmp word ptr cs:[J_CHANNEL],0
 je 3f
 mov si,cs:[J_COLUMN]
 shl si,2
 mov bx,ss:[bp+si+UI_RAW16]
 mov dx,ss:[bp+si+UI_RAW16+2]
3:mov cs:[J_MIN],bx
 mov cs:[J_MAX],dx
 mov word ptr cs:[J_PHASE],2
ws_read67:
 cmp word ptr cs:[J_BUFFERED],0
 jne ws_samples67
 mov ax,cs:[J_END]
 mov dx,cs:[J_END+2]
 sub ax,cs:[J_SRC]
 sbb dx,cs:[J_SRC+2]
 jc ws_failed67
 mov cx,W_PCM_WORDS
 test dx,dx
 jnz 1f
 cmp ax,cx
 jae 1f
 mov cx,ax
1:test cx,cx
 jz ws_failed67
 mov cs:[J_BUFFERED],cx
 mov word ptr cs:[J_STAGE],1
 cmp word ptr cs:[J_BLOCKS],0
 jne 8f
 call diag_before_wave68
8:
 push 1
 push 0
 push cx
 push word ptr cs:[J_SRC+2]
 push word ptr cs:[J_SRC]
 push W_PCM_SEG
 push W_PCM_OFFSET
 lcall 0x6c00,0x1300
 jc ws_dma_failed67
 add sp,14
 inc word ptr cs:[J_BLOCKS]
 cmp word ptr cs:[J_BLOCKS],1
 jne 8f
 call diag_after_wave68
8:
 mov word ptr cs:[J_STAGE],2
 mov ax,cs:[J_BUFFERED]
 add cs:[J_SRC],ax
 adc word ptr cs:[J_SRC+2],0
 mov word ptr cs:[J_PTR],W_PCM_OFFSET
ws_samples67:
 mov ax,W_PCM_SEG
 mov es,ax
 mov cx,cs:[J_BUFFERED]
 cmp word ptr cs:[J_LEFT+2],0
 jne 1f
 cmp cx,cs:[J_LEFT]
 jbe 1f
 mov cx,cs:[J_LEFT]
1:test cx,cx
 jz ws_failed67
 mov cs:[J_COUNT],cx
 mov si,cs:[J_PTR]
 mov bx,cs:[J_MIN]
 mov dx,cs:[J_MAX]
2:mov ax,es:[si]
 add si,2
 cmp ax,bx
 jge 3f
 mov bx,ax
3:cmp ax,dx
 jle 4f
 mov dx,ax
4:loop 2b
 mov cs:[J_MIN],bx
 mov cs:[J_MAX],dx
 cmp word ptr cs:[J_ADVANCE],0
 je ws_store67
 mov cs:[J_PTR],si
 mov ax,cs:[J_COUNT]
 sub cs:[J_BUFFERED],ax
 sub cs:[J_LEFT],ax
 sbb word ptr cs:[J_LEFT+2],0
 mov ax,cs:[J_LEFT]
 or ax,cs:[J_LEFT+2]
 jnz ws_done67
ws_store67:
 mov si,cs:[J_COLUMN]
 shl si,2
 mov ss:[bp+si+UI_RAW16],bx
 mov ss:[bp+si+UI_RAW16+2],dx
 shr si,1
 mov ss:[bp+si+UI_PEAKS],bh
 mov ss:[bp+si+UI_PEAKS+1],dh
 mov word ptr ss:[bp+UI_WAVEQUANT],1
 inc word ptr cs:[J_COLUMN]
 mov word ptr cs:[J_PHASE],1
 cmp word ptr cs:[J_COLUMN],240
 jb ws_done67
 mov ax,cs:[J_CHANNEL]
 cmp ax,cs:[J_STEREO]
 jae ws_complete67
 inc word ptr cs:[J_CHANNEL]
 mov word ptr cs:[J_PHASE],3
 jmp ws_done67
ws_complete67:
 mov ax,7
 lcall 0x6c00,0x260
 mov word ptr cs:[J_STAGE],3
 lcall 0xf080,0x6c0
 call wave_cache_save67
 mov word ptr ss:[bp+UI_WAVEPENDING],0
 mov word ptr ss:[bp+UI_WAVEPREVIEW],0
 jmp ws_done67
ws_dma_failed67:
 add sp,14
ws_failed67:
 mov word ptr ss:[bp+UI_WAVESTATUS],1
 jmp ws_abort67
ws_cancel67:
 mov word ptr ss:[bp+UI_WAVESTATUS],2
ws_abort67:
 mov word ptr ss:[bp+UI_WAVEPENDING],0
 mov word ptr ss:[bp+UI_WAVEQUANT],1
 mov word ptr cs:[J_STAGE],4
ws_done67:
 pop es
 popa
 ret
