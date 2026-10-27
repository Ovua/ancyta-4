.equ D_MODE68,0x1d00
.equ D_STAGE68,0x1d02
.equ D_TICK68,0x1d04
.equ D_FIRST68,0x1d06
.equ D_COUNT68,0x1d08
.equ D_BPM_BASE68,0x1d0a
.equ D_TRAP_STAGE68,0x1cc6

diag_reset68:
 push ax
 mov word ptr cs:[D_MODE68],0
 mov word ptr cs:[D_STAGE68],0

 mov ax,cs:[0x2600]
 mov cs:[D_COUNT68],ax
 mov word ptr cs:[D_FIRST68],0
 mov word ptr cs:[D_TRAP_STAGE68],0
 mov ax,[0xd69f]
 mov cs:[D_TICK68],ax
 pop ax
 retf

diag_marker68:
 pushf
 pusha
 mov cs:[D_STAGE68],ax
 mov cs:[D_TRAP_STAGE68],ax
 lcall 0xf100,0x3c
 popa
 popf
 retf

diag_key68:
 cmp word ptr ss:[bp+UI_FXMODE],0
 jne dk_return68
 lcall 0x6c00,0x210
 jc dk_return68
 cmp ax,0x75
 je dk_native68
 cmp ax,0x78
 jb dk_return68
 cmp ax,0x7a
 ja dk_return68
 sub ax,0x77
 jmp dk_prepare68
dk_native68:
 mov ax,4
dk_prepare68:
 mov word ptr cs:[D_TRACE_EN69],0
 push ax
 lcall 0x6c00,0x1f0
 pop ax
 cmp word ptr ss:[bp+UI_REC],0
 je dk_empty68
 mov dx,ss:[bp+UI_LEN]
 or dx,ss:[bp+UI_LEN+2]
 jz dk_empty68
 cmp word ptr ss:[bp+UI_WAVESTATUS],0
 jne dk_error68
 mov cs:[D_MODE68],ax
 cmp ax,3
 jne 1f

 pusha
 push es
 mov ax,0x7a00
 mov es,ax
 mov ax,es:[6894]
 mov cs:[D_BPM_BASE68],ax
 pop es
 mov bx,ss:[bp+UI_SID]
 mov ax,5
 lcall 0xb99a,0x9c0
 popa
 mov word ptr ss:[bp+UI_WAVEPENDING],0
 mov ax,9
 jmp dk_stage68
1:cmp ax,4
 jne 2f
 mov word ptr ss:[bp+UI_WAVEPENDING],0
 mov ax,13
 jmp dk_stage68
2:cmp ax,2
 jne 3f
 mov ax,4
 jmp dk_stage68
3:mov ax,1
 jmp dk_stage68
dk_empty68:
 mov ax,17
 jmp dk_stage68
dk_error68:
 mov ax,15
dk_stage68:
 mov cs:[D_STAGE68],ax
 mov cs:[D_TRAP_STAGE68],ax
 xor ax,ax
dk_return68:
 retf

diag_idle68:
 pusha
 push es
 cmp word ptr cs:[D_MODE68],0
 je di_done68
 cmp word ptr ss:[bp+UI_REC],0
 je di_done68
 mov ax,ss:[bp+UI_LEN]
 or ax,ss:[bp+UI_LEN+2]
 jz di_done68
 cmp word ptr [0xa7ae],0
 jne di_done68
 cmp byte ptr [0xd0ac],0
 jne di_done68
 mov ax,0x7400
 mov es,ax
 cmp word ptr es:[0x3a02],0
 jne di_done68
 cmp word ptr cs:[D_MODE68],4
 je di_native68
 cmp word ptr cs:[D_MODE68],3
 je di_bpm68
 call wave_step67
 mov ax,cs:[J_BLOCKS]
 mov cs:[D_COUNT68],ax
 cmp word ptr ss:[bp+UI_WAVESTATUS],0
 jne di_failed68
 cmp word ptr cs:[D_MODE68],1
 jne di_wave68
 test ax,ax
 jz di_done68
 mov word ptr ss:[bp+UI_WAVEPENDING],0
 mov ax,18
 jmp di_finish68
di_wave68:
 cmp word ptr ss:[bp+UI_WAVEPENDING],0
 jne di_done68
 mov ax,8
 jmp di_finish68
di_bpm68:

 mov ax,[0xd69f]
 cmp ax,cs:[D_TICK68]
 je di_done68
 mov cs:[D_TICK68],ax
 cmp word ptr cs:[D_FIRST68],0
 jne 1f
 mov word ptr cs:[D_FIRST68],1
 mov ax,10
 lcall 0x6c00,0x260
1:mov ax,6
 lcall 0xb99a,0x9c0
 mov ax,0x7a00
 mov es,ax
 mov ax,es:[6894]
 sub ax,cs:[D_BPM_BASE68]
 mov cs:[D_COUNT68],ax
 mov bx,ss:[bp+UI_SID]
 mov ax,1
 lcall 0xb99a,0x9c0
 cmp dx,3
 jb di_done68
 mov ax,12
 jmp di_finish68
di_native68:
 lcall 0xd09d,5
 test ax,ax
 jnz di_done68
 mov ax,13
 lcall 0x6c00,0x260
 mov ax,ss:[bp+UI_BASE]
 mov dx,ss:[bp+UI_BASE+2]
 add ax,ss:[bp+UI_VIEWSTART]
 adc dx,ss:[bp+UI_VIEWSTART+2]
 mov cx,W_PCM_WORDS
 cmp word ptr ss:[bp+UI_VIEWLEN+2],0
 jne 1f
 cmp cx,ss:[bp+UI_VIEWLEN]
 jbe 1f
 mov cx,ss:[bp+UI_VIEWLEN]
1:test cx,cx
 jz di_failed68
 push 1
 push 0
 push cx
 push dx
 push ax
 push W_PCM_SEG
 push W_PCM_OFFSET

 lcall 0xb99a,0xf88
 add sp,14
 mov word ptr cs:[D_COUNT68],1
 mov ax,14
 jmp di_finish68
di_failed68:
 mov ax,15
di_finish68:
 mov word ptr cs:[D_MODE68],0
 mov cs:[D_STAGE68],ax
 mov cs:[D_TRAP_STAGE68],ax
 mov word ptr ss:[bp+UI_WAVEQUANT],1
di_done68:
 pop es
 popa
 retf

diag_before_wave68:
 push ax
 mov ax,2
 cmp word ptr cs:[D_MODE68],2
 jne 1f
 mov ax,5
1:lcall 0x6c00,0x260
 pop ax
 ret
diag_after_wave68:
 push ax
 mov ax,3
 cmp word ptr cs:[D_MODE68],2
 jne 1f
 mov ax,6
1:lcall 0x6c00,0x260
 pop ax
 ret

diag_overlay68:
 cmp word ptr ss:[bp+UI_FXMODE],0
 jne do_native68
 lcall 0x6c00,0x210
 jc do_native68
 pusha
 push es
 push ss
 pop es
 cld

 lea di,[bp+UI_FB+13]
 mov dx,10
1:mov cx,17
 xor ax,ax
 rep stosb
 add di,13
 dec dx
 jnz 1b
 mov bx,104
 mov dx,2
 mov si,offset diag_title68
 call chop_text55
 mov ax,cs:[D_STAGE68]
 cmp ax,23
 jbe 2f
 xor ax,ax
2:shl ax,1
 mov si,ax
 mov si,cs:[si+diag_labels68]
 call chop_text55
 mov ax,cs:[D_COUNT68]
 mov bx,210
 call diag_hex68

 lea di,[bp+UI_FB+55*30]
 call diag_frame68
 lea di,[bp+UI_FB+63*30]
 call diag_frame68
 lea di,[bp+UI_FB+56*30]
 mov dx,7
3:push di
 xor ax,ax
 mov cx,15
 rep stosw
 pop di
 mov byte ptr ss:[di],1
 mov byte ptr ss:[di+7],0x14
 mov byte ptr ss:[di+14],0x40
 mov byte ptr ss:[di+15],1
 mov byte ptr ss:[di+22],0x14
 mov byte ptr ss:[di+29],0x40
 add di,30
 dec dx
 jnz 3b
 mov bx,4
 mov dx,57
 mov si,offset diag_key_read68
 call chop_text55
 mov bx,64
 mov si,offset diag_key_wave68
 call chop_text55
 mov bx,124
 mov si,offset diag_key_bpm68
 call chop_text55
 mov bx,184
 mov si,offset diag_key_native68
 call chop_text55
 pop es
 popa
 retf
do_native68:
 ljmp 0x6c00,0x1540
diag_frame68:
 push di
 mov ax,0xffff
 mov cx,15
 rep stosw
 pop di
 mov byte ptr ss:[di+7],0xf7
 mov byte ptr ss:[di+14],0x7f
 mov byte ptr ss:[di+22],0xf7
 mov byte ptr ss:[di+29],0x7f
 ret
diag_hex68:
 push si
 mov si,ax
 mov cx,4
1:rol si,4
 mov ax,si
 and ax,15
 add al,'0'
 cmp al,'9'
 jbe 2f
 add al,7
2:lcall 0xf100,0x98
 add bx,6
 loop 1b
 pop si
 ret
diag_title68:.asciz "D71 "
diag_key_read68:.asciz "READ 1"
diag_key_wave68:.asciz "WAVE"
diag_key_bpm68:.asciz "BPM"
diag_key_native68:.asciz "NATIVE"
diag_labels68:
 .word dl0,dl1,dl2,dl3,dl4,dl5,dl6,dl7,dl8,dl9,dl10,dl11,dl12,dl13,dl14,dl15,dl16,dl17,dl18
 .word dl19,dl20,dl21,dl22,dl23
dl0:.asciz "U0 INPUT"
dl1:.asciz "R0 READY"
dl2:.asciz "R1 DMA"
dl3:.asciz "R2 DATA"
dl4:.asciz "W0 START"
dl5:.asciz "W1 DMA"
dl6:.asciz "W2 DATA"
dl7:.asciz "W3 FINAL"
dl8:.asciz "W4 OK"
dl9:.asciz "B0 READY"
dl10:.asciz "B1 BEGIN"
dl11:.asciz "B2 READ"
dl12:.asciz "B3 DONE"
dl13:.asciz "N1 DMA"
dl14:.asciz "N2 OK"
dl15:.asciz "E1 READ"
dl16:.asciz "H0 STOP"
dl17:.asciz "U1 EMPTY"
dl18:.asciz "R3 OK"
dl19:.asciz "I0 DRAWN"
dl20:.asciz "I1 WAIT"
dl21:.asciz "I2 IDLE"
dl22:.asciz "I3 KEY"
dl23:.asciz "I4 TICK"
.include "input_trace69.S"
