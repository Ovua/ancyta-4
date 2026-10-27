.org 0x1200

main_focus65:
 cmp al,5
 jne 9f
 cmp ah,4
 je 1f
 cmp ah,6
 je 1f
 cmp ah,19
 je 2f
 cmp ah,21
 jne 9f
2:call channel2_off65
 jne 9f
 mov ah,19
 jmp 3f
1:call channel1_off65
 jne 9f
 mov ah,4
3:mov dh,3
9:retf

.org 0x1240

main_midi_key65:
 cmp ah,12
 je 1f
 cmp ah,14
 je 2f
 cmp ah,15
 je 3f
 cmp ah,17
 je 4f
 clc
 retf
1:cmp al,0x21
 je 5f
 cmp al,0x3e
 jne 9f
5:call channel1_off65
 jne 9f
 mov di,14
 jmp 8f
2:cmp al,0x5e
 je 6f
 cmp al,0x3c
 jne 9f
6:call channel1_off65
 jne 9f
 mov di,12
 jmp 8f
3:cmp al,0x21
 je 7f
 cmp al,0x3e
 jne 9f
7:call channel2_off65
 jne 9f
 mov di,17
 jmp 8f
4:cmp al,0x5e
 je 7f
 cmp al,0x3c
 jne 9f
7:call channel2_off65
 jne 9f
 mov di,15
8:stc
 retf
9:clc
 retf

.org 0x12c0
main_idle65:
 push ax
 push ds
 mov ax,0x8010
 mov ds,ax
 mov ax,[0xd69f]
 cmp ax,cs:[main_tick65]
 je 1f
 mov cs:[main_tick65],ax
 pop ds
 pop ax
 clc
 retf
1:pop ds
 pop ax
 stc
 retf
main_tick65:.word 0

.org 0x1300

wave_dma65:
 push bp
 mov bp,sp
 sub sp,14
 pusha
 push ds
 mov ax,0x8010
 mov ds,ax
 cmp word ptr ss:[bp+18],1
 jne wd_invalid
 cmp word ptr ss:[bp+16],0
 jne wd_invalid
 mov ax,ss:[bp+14]
 dec ax
 cmp ax,440
 ja wd_invalid
 inc byte ptr [0x9757]
 mov ax,ss:[bp+8]
 xor dx,dx
 mov cx,4
1:shl ax,1
 rcl dx,1
 loop 1b
 add ax,ss:[bp+6]
 adc dx,0
 mov ss:[bp-4],ax
 mov ss:[bp-2],dx
 mov cl,8
 lcall 0xcf92,0x148
 mov dx,0xc00b
 in al,dx
 xor bx,bx
 mov ax,bx
 out 0x60,ax
 mov ax,ss:[bp+10]
 mov dx,ss:[bp+12]
 and dx,0x1ff
 ror ax,4
 push ax
 and ax,0xf000
 mov ss:[bp-10],ax
 pop ax
 and ax,0x0fff
 ror dx,4
 or ah,dh
 mov ss:[bp-8],ax
 xchg ax,dx
 cbw
 or ax,0x100
 out 0x66,ax
 mov ax,ss:[bp-8]
 out 0x64,ax
 mov ax,ss:[bp-10]
 out 0x62,ax
 mov ax,0x100
 out 0x60,ax
 mov ax,15
 out 0x66,ax
 mov ax,0xffff
 out 0x64,ax
 mov ax,0x1000
 out 0x62,ax
 add bl,2
 mov ax,bx
 out 0x60,ax
 mov ax,0x100
 out 0x66,ax
 mov dx,0xc001
 mov al,3
 out dx,al
 mov dx,0xc004
 mov ax,ss:[bp-4]
 out dx,ax
 mov dx,0xc006
 mov al,ss:[bp-2]
 or al,0x30
 out dx,al
 mov ax,ss:[bp+14]
 dec ax
 mov dx,0xc002
 out dx,ax
 mov dx,0xc00a
 mov al,0x45
 out dx,al
 mov cl,0xf7
 lcall 0xcf92,0x163
 mov ax,0x6f
 out 0x68,ax
 mov cx,0xffff
 mov dx,0xc00b
wd_wait:
 in al,dx
 test al,8
 jnz wd_success
 loop wd_wait
 mov cl,8
 lcall 0xcf92,0x148
 mov ax,0x80
 out 0x68,ax
 mov dx,0xc00b
 in al,dx
 dec byte ptr [0x9757]
wd_invalid:
 pop ds
 popa
 mov sp,bp
 pop bp
 stc
 retf
wd_success:
 mov ax,0x80
 out 0x68,ax
 dec byte ptr [0x9757]
 pop ds
 popa
 mov sp,bp
 pop bp
 clc
 retf

.org 0x1500
wave_failed65:
 push es
 push di
 push cx
 push ax
 push ss
 pop es
 lea di,[bp-7940]
 mov cx,480
 xor ax,ax
 rep stosw
 lea di,[bp-624]
 mov cx,240
 rep stosw
 pop ax
 pop cx
 pop di
 pop es
 retf

.org 0x1540
wave_status65:
 lcall 0x6c00,0x210
 jc 2f
 cmp word ptr ss:[bp+UI_WAVEPENDING],0
 jne wave_busy_keys65
 cmp word ptr ss:[bp-8178],0
 je 2f
 pusha
 call wave_error_panel65
 mov bx,12
 mov dx,23
 mov si,offset wave_read_error65
 cmp word ptr ss:[bp-8178],2
 jne 1f
 mov si,offset wave_cancel65
1:call chop_text55
 mov bx,12
 mov dx,32
 mov si,offset wave_retry65
 call chop_text55
 popa
2:retf
wave_busy_keys65:
 pusha
 call wave_clear_key67
 mov bx,184
 mov dx,56
 mov si,offset wave_cancel_key65
 call chop_text55
 popa
 retf
wave_read_error65:.asciz "WAVE READ FAILED"
wave_cancel65:.asciz "WAVE CANCELLED"
wave_retry65:.asciz "F4 RETRY / MAIN EXIT"
wave_cancel_key65:.asciz "CANCEL"

.org 0x1600
.include "wave_step67.S"

.org 0x1900

 pusha
 push es
 mov ax,ss:[bp+6]
 lcall 0x6c00,0x170
 pop es
 popa
 retf

.org 0x1920

wave_bounds67:
 cmp word ptr ss:[bp+UI_SID],128
 jae wb_bad67
 cmp word ptr ss:[bp+UI_STEREO],1
 ja wb_bad67
 mov ax,ss:[bp+UI_VIEWSTART]
 mov dx,ss:[bp+UI_VIEWSTART+2]
 add ax,ss:[bp+UI_VIEWLEN]
 adc dx,ss:[bp+UI_VIEWLEN+2]
 jc wb_bad67
 cmp dx,ss:[bp+UI_LEN+2]
 ja wb_bad67
 jb 1f
 cmp ax,ss:[bp+UI_LEN]
 ja wb_bad67
1:mov ax,ss:[bp+UI_LEN]
 mov dx,ss:[bp+UI_LEN+2]
 cmp word ptr ss:[bp+UI_STEREO],0
 je 2f
 shl ax,1
 rcl dx,1
 jc wb_bad67
2:add ax,ss:[bp+UI_BASE]
 adc dx,ss:[bp+UI_BASE+2]
 jc wb_bad67

 cmp dx,0x200
 ja wb_bad67
 jb 3f
 test ax,ax
 jnz wb_bad67
3:clc
 ret
wb_bad67:
 stc
 ret

.org 0x19a0

wave_invalidate_all67:
 retf
 pusha
 mov bx,W_CACHE
 mov cx,64
1:mov word ptr cs:[bx],0
 add bx,W_SLOT
 loop 1b
 popa
 retf

.org 0x19c0

wave_page67:
 push ax
 push cx
 mov cx,ss:[bp+UI_PAGE]
 cmp cx,16
 ja 2f
 je 1f
 mov ax,1
 shl ax,cl
 test ax,0xe917
 jz 2f
1:pop cx
 pop ax
 clc
 retf
2:pop cx
 pop ax
 stc
 retf

.org 0x1a00

wave_error_panel65:
 lea di,[bp-3260+14*30]
 mov cx,25
1:and byte ptr ss:[di],0x1f
 and byte ptr ss:[di+29],0xf0
 push cx
 mov bx,di
 mov si,1
 mov cx,28
2:mov byte ptr ss:[bx+si],0
 inc si
 loop 2b
 pop cx
 add di,30
 loop 1b
 call wave_clear_key67
 mov bx,184
 mov dx,56
 mov si,offset wave_retry_key65
 call chop_text55
 ret
wave_clear_key67:
 lea di,[bp-3260+56*30+22]
 mov cx,7
3:and byte ptr ss:[di],0x1f
 and byte ptr ss:[di+7],0xc0
 push cx
 mov bx,di
 mov si,1
 mov cx,6
4:mov byte ptr ss:[bx+si],0
 inc si
 loop 4b
 pop cx
 add di,30
 loop 3b
 ret
wave_retry_key65:.asciz "RETRY"

.org 0x1a80

.include "native_page56.S"

.org 0x1c00

channel1_off65:
 push bx
 mov bx,0x66f7
 call displayed_off65
 pop bx
 ret
channel2_off65:
 push bx
 mov bx,0x6706
 call displayed_off65
 pop bx
 ret
displayed_off65:
 push ax
 push es
 mov ax,0x40
 mov es,ax
 cmp word ptr es:[bx],0x464f
 jne 1f
 cmp byte ptr es:[bx+2],'F'
1:pop es
 pop ax
 ret

.org 0x1c80
.space 0x80,0
