.equ AR,0x3a00
.equ A_MODE,AR
.equ A_STATE,AR+2
.equ A_INPUT,AR+4
.equ A_BARS,AR+6
.equ A_SID,AR+8
.equ A_PAD,AR+10
.equ A_NOTE,AR+12
.equ A_TRACK,AR+14
.equ A_SEQ,AR+16
.equ A_LEN,AR+18
.equ A_BASE,AR+22
.equ A_DONE,AR+26
.equ A_READ,AR+30
.equ A_TICK,AR+32
.equ A_DRAW,AR+34
.equ A_BAR,AR+36
.equ A_STARTBAR,AR+38
.equ A_ERROR,AR+40
.equ A_RESERVED,AR+42
.equ A_ADC,AR+44
.equ A_STEREO,AR+46
.equ A_COUNT,AR+48
.equ A_PG,AR+50
.equ A_EXIT,AR+54
.equ A_BPM,AR+56
.equ A_PEAK,AR+58
.equ A_NAME,AR+60
.equ A_EVENT,AR+80
.equ A_REPEAT,AR+88
.equ A_LASTKEY,AR+90
.equ A_OPEN,AR+92
.equ A_HELD,AR+94
.equ A_REQUEST,AR+96
.equ A_MAIN_KEY,AR+98
.equ A_FOCUS,AR+104
.equ A_LEFT,0x3b00
.equ A_RIGHT,0x3d00
.equ A_MAIN_SHADOW,0x2e00

audio_register:
 pusha
 push es
 push 27
 push 3
 lcall 0xb1b1,0x26
 add sp,4
 push 7
 push cs
 push offset audio_modes
 push cs
 push A_MODE
 push cs
 push offset audio_label
 lcall 0xb354,0x1c6
 add sp,14
 pop es
 popa
 lcall 0xc303,0xfd2
 push 19
 lcall 0xb060,0xad9
 add sp,2
 retf
audio_main_poll:
 pusha
 cmp byte ptr [0x9208],0xff
 jne 8f
 mov ax,[0x846d]
 mov di,AR+102
 mov cx,3
 call text_number
 mov byte ptr cs:[AR+103],0
 push 17
 push 2
 lcall 0xb1b1,0x26
 add sp,4
 push cs
 push AR+100
 lcall 0xb1b1,0x5b
 add sp,4
8:popa
 push 4
 lcall 0xb060,0x35d
 add sp,2
 cmp byte ptr cs:[A_MODE],1
 jne 1f
 push cs
 call audio_page
 mov byte ptr cs:[A_MODE],0

 mov word ptr ss:[bp-2],1
 mov ax,cs:[A_EXIT]
 test ax,ax
 jnz 1f
 mov ax,'M'
1:
 retf
audio_page:
 mov word ptr cs:[A_FOCUS],0
 pusha
 push es
 push ds
 xor ax,ax
 mov ds,ax
 push cs
 pop es
 mov si,0x6a2b
 mov di,A_MAIN_SHADOW
 mov cx,160
 cld
 rep movsw
 pop ds
 mov word ptr cs:[A_STATE],0
 mov word ptr cs:[A_OPEN],1
 mov word ptr cs:[A_HELD],0
 mov word ptr cs:[A_REQUEST],0
 mov word ptr cs:[A_MAIN_KEY],0
 mov word ptr cs:[A_ERROR],0
 mov word ptr cs:[A_SID],0xffff
 mov word ptr cs:[A_EXIT],0
 cmp word ptr cs:[A_BARS],0
 jne 1f
 mov word ptr cs:[A_BARS],2
1:mov ax,1
 lcall 0xfbb0,496
 xor ax,ax
 int 0x43
 mov ax,[0xd69f]
 sub ax,25
 mov cs:[A_DRAW],ax
audio_loop:
 cmp word ptr cs:[A_REQUEST],0
 je 8f
 mov word ptr cs:[A_REQUEST],0
 cmp word ptr cs:[A_STATE],0
 jne 8f
 call audio_prepare
8:
 call audio_service
 mov ax,[0xd69f]
 sub ax,cs:[A_DRAW]
 cmp ax,20
 jb 1f
 mov ax,[0xd69f]
 mov cs:[A_DRAW],ax
 call audio_draw
1:cmp word ptr [0x12be],0
 jne audio_key
 cmp byte ptr [0xd6ab],0
 je audio_loop
audio_key:
 push cs
 push A_REPEAT
 lcall 0xd6e0,0x1b
 add sp,4
 mov cs:[A_LASTKEY],ax
 cmp al,0x23
 je audio_stop_key
 cmp al,0x58
 je audio_stop_key
 cmp al,0x75
 je audio_back
 cmp al,'A'
 jb 1f
 cmp al,'O'
 ja 1f
 cmp al,'D'
 je audio_native_key
 cmp al,'N'
 je audio_native_key
 mov cs:[A_EXIT],ax
 jmp audio_back
1:cmp al,'<'
 je audio_focus_prev
 cmp al,'^'
 je audio_focus_prev
 cmp al,'>'
 je audio_focus_next
 cmp al,'!'
 je audio_focus_next
 cmp al,13
 je audio_focus_enter
 cmp al,'+'
 je audio_focus_plus
 cmp al,0x1c
 je audio_focus_plus
 cmp al,'-'
 je audio_focus_minus
 cmp al,0x1d
 je audio_focus_minus
audio_key_dispatch:
 cmp al,0x75
 je audio_back
 cmp al,0x7a
 je audio_arm
 cmp word ptr cs:[A_STATE],0
 jne audio_native_key
 cmp al,0x78
 je audio_input
 cmp al,0x79
 je audio_length
audio_native_key:
 push ax
 lcall 0xde5c,0xe
 add sp,2

 call text_flush
 jmp audio_loop
audio_focus_prev:
 cmp word ptr cs:[A_FOCUS],0
 je audio_redraw
 dec word ptr cs:[A_FOCUS]
 jmp audio_redraw
audio_focus_next:
 cmp word ptr cs:[A_FOCUS],3
 jae audio_redraw
 inc word ptr cs:[A_FOCUS]
 jmp audio_redraw
audio_focus_enter:
 cmp word ptr cs:[A_FOCUS],2
 jb audio_loop
 jmp audio_focus_dispatch
audio_focus_plus:
 cmp word ptr cs:[A_FOCUS],1
 ja audio_loop
audio_focus_dispatch:
 mov ax,cs:[A_FOCUS]
 cmp ax,3
 je audio_back
 add al,0x78
 jmp audio_key_dispatch
audio_focus_minus:
 cmp word ptr cs:[A_STATE],0
 jne audio_loop
 cmp word ptr cs:[A_FOCUS],0
 jne 1f
 cmp word ptr cs:[A_INPUT],0
 je audio_redraw
 dec word ptr cs:[A_INPUT]
 jmp audio_redraw
1:cmp word ptr cs:[A_FOCUS],1
 jne audio_loop
 cmp word ptr cs:[A_BARS],1
 jbe audio_redraw
 shr word ptr cs:[A_BARS],1
 jmp audio_redraw
audio_input:
 inc word ptr cs:[A_INPUT]
 cmp word ptr cs:[A_INPUT],3
 jb audio_redraw
 mov word ptr cs:[A_INPUT],0
 jmp audio_redraw
audio_length:
 shl word ptr cs:[A_BARS],1
 cmp word ptr cs:[A_BARS],8
 jbe audio_redraw
 mov word ptr cs:[A_BARS],1
audio_redraw:
 call audio_draw
 jmp audio_loop
audio_arm:
 cmp word ptr cs:[A_STATE],0
 jne audio_loop
 call audio_prepare
 jc audio_redraw
 cmp word ptr [0xa7ae],0
 jne audio_redraw

 mov ax,0x59
 lcall 0xdca2,4
 jmp audio_redraw
audio_stop_key:
 push ax
 lcall 0xde5c,0xe
 add sp,2
 cmp word ptr cs:[A_STATE],3
 jne 1f
 call audio_commit_stopped
 jmp audio_redraw
1:cmp word ptr cs:[A_STATE],4
 je audio_loop
 call audio_cancel
 jmp audio_redraw
audio_back:
 cmp word ptr cs:[A_STATE],4
 je 1f
 call audio_cancel
1:call audio_adc_stop
 mov word ptr cs:[A_RESERVED],0
 mov word ptr cs:[A_OPEN],0
 xor ax,ax
 lcall 0xfbb0,496
 int 0x43
 push ds
 push cs
 pop ds
 xor ax,ax
 mov es,ax
 mov si,A_MAIN_SHADOW
 mov di,0x6a2b
 mov cx,160
 rep movsw
 pop ds
 mov byte ptr cs:[A_MODE],0
 lcall 0xc303,0xfd2
 push 20
 lcall 0xb060,0xad9
 add sp,2
 pop es
 popa
 retf

audio_prepare:
 mov word ptr cs:[A_ERROR],0
 cmp byte ptr [0x81bf],0
 jne audio_sync_invalid
 lcall 0xe21a,0xb
 test dx,dx
 js audio_sequence_memory
 jnz 9f
 cmp ax,400
 jb audio_sequence_memory
9:
 cmp byte ptr [0x9208],0xff
 jne 1f
 push ds
 push 0xf802
 xor ax,ax
 mov al,[0x8c87]
 push ax
 mov al,[0x8c8c]
 push ax
 lcall 0xc303,0xc0e
 add sp,8
 test ax,ax
 js audio_prepare_error
1:mov ax,[0x9238]
 test byte ptr [0x9209],2
 jz 8f
 sub ax,[0x923a]
 inc ax
8:cmp ax,cs:[A_BARS]
 jb audio_length_invalid
 xor bx,bx
 mov bl,[0x8c89]
 cmp bx,1
 jb audio_invalid
 cmp bx,99
 ja audio_invalid
 test byte ptr [bx+0x92ae],4
 jz audio_invalid
 mov cs:[A_TRACK],bx
 mov al,[0x8c8c]
 mov cs:[A_SEQ],al
 mov ax,[0xe5f9]
 mov dx,[0xe5fb]
 mov cs:[A_PG],ax
 mov cs:[A_PG+2],dx
 mov ax,[0x8c85]
 cmp ax,300
 jb audio_invalid
 mov cs:[A_BPM],ax

 mov ax,[0x9246]
 test ax,ax
 jz audio_invalid
 cmp ax,1536
 ja audio_invalid
 mul word ptr cs:[A_BARS]
 mov bx,ax
 mov cx,0x34a9
 mul cx
 mov si,ax
 mov di,dx
 mov ax,bx
 shl ax,2
 add di,ax
 mov ax,di
 xor dx,dx
 div word ptr cs:[A_BPM]
 mov di,ax
 mov ax,si
 div word ptr cs:[A_BPM]
 mov cs:[A_LEN],ax
 mov cs:[A_LEN+2],di
 mov word ptr cs:[A_STEREO],0
 cmp word ptr cs:[A_INPUT],2
 jne 2f
 mov word ptr cs:[A_STEREO],1
2:mov dx,di
 cmp word ptr cs:[A_STEREO],0
 je 3f
 shl ax,1
 rcl dx,1
3:mov si,0xd848
 xor bx,bx
4:cmp byte ptr [si],0
 jne 5f
 inc bx
5:cmp byte ptr [si],0xff
 jne 6f
 cmp dx,[si+8]
 jb 7f
 ja 6f
 cmp ax,[si+6]
 ja 6f
7:or bx,0x8000
6:add si,10
 cmp si,0xe400
 jb 4b
 test bx,0x8000
 jz audio_memory
 and bx,0x7fff
 jz audio_memory

 xor si,si
audio_pad_search:
 push si
 lcall 0xd9f2,0xc
 add sp,2
 cmp ax,35
 jb audio_pad_next
 cmp ax,98
 ja audio_pad_next
 mov cx,ax
 imul bx,ax,24
 add bx,cs:[A_PG]
 sub bx,0x30a
 mov ax,cs:[A_PG+2]
 mov es,ax
 cmp byte ptr es:[bx],0xff
 je audio_pad_found
audio_pad_next:
 inc si
 cmp si,64
 jb audio_pad_search
 mov ax,-42
 jmp audio_prepare_error
audio_pad_found:
 mov cs:[A_PAD],si
 mov cs:[A_NOTE],cx
 mov word ptr cs:[A_NAME],0x494c
 mov word ptr cs:[A_NAME+2],0x4556
 mov byte ptr cs:[A_NAME+8],0
 mov si,1
audio_name:
 mov ax,si
 mov di,A_NAME+7
 mov cx,4
 call text_number
 push cs
 push A_NAME
 lcall 0xd0c0,0xd17
 add sp,4
 test ax,ax
 js audio_allocate
 inc si
 cmp si,9999
 jbe audio_name
 jmp audio_invalid
audio_allocate:
 push word ptr cs:[A_STEREO]
 push word ptr cs:[A_LEN+2]
 push word ptr cs:[A_LEN]
 push cs
 push A_NAME
 lcall 0xd0c0,0x611
 add sp,10
 test ax,ax
 js audio_prepare_error
 mov cs:[A_SID],ax
 mov bx,ax
 call record_ptr
 mov ax,es:[di+32]
 mov dx,es:[di+34]
 mov cs:[A_BASE],ax
 mov cs:[A_BASE+2],dx
 mov word ptr cs:[A_DONE],0
 mov word ptr cs:[A_DONE+2],0
 mov word ptr cs:[A_RESERVED],1
 mov word ptr cs:[A_STATE],1
 mov ax,[0x9240]
 mov cs:[A_BAR],ax
 clc
 ret
audio_memory:mov ax,-41
 jmp audio_prepare_error
audio_sequence_memory:mov ax,-46
 jmp audio_prepare_error
audio_sync_invalid:mov ax,-47
 jmp audio_prepare_error
audio_length_invalid:mov ax,-48
 jmp audio_prepare_error
audio_invalid:mov ax,-40
audio_prepare_error:
 mov cs:[A_ERROR],ax
 stc
 ret

audio_service:
 cmp word ptr cs:[A_STATE],0
 je audio_service_done
 cmp word ptr cs:[A_STATE],4
 je audio_service_done
 cmp byte ptr [0x81bf],0
 jne audio_clock_error
 mov al,[0x8c8c]
 cmp al,cs:[A_SEQ]
 jne audio_cancel
 mov ax,[0x8c85]
 cmp ax,cs:[A_BPM]
 jne audio_clock_error
 cmp word ptr cs:[A_STATE],3
 je audio_wait_commit
 cmp word ptr cs:[A_STATE],2
 je audio_drain
 cmp byte ptr [0xa7ae],0
 je audio_service_done
 cmp word ptr cs:[A_ADC],0
 jne audio_adc_ready

 cmp byte ptr [0xe599],0xff
 jne audio_service_done
 push 0x4800
 push 0xa2ae
 push 0
 lcall 0xd90c,0x1cd
 add sp,6
 push word ptr cs:[A_INPUT]
 push 0
 lcall 0xd90c,0x454
 add sp,4
 test ax,ax
 jnz audio_adc_error
 mov word ptr cs:[A_ADC],1
 mov ax,[0x9240]
 mov cs:[A_BAR],ax
audio_adc_ready:
 cmp word ptr cs:[A_STATE],2
 je audio_drain
 mov ax,[0x9240]
 cmp ax,cs:[A_BAR]
 je audio_service_done
 mov cs:[A_STARTBAR],ax
 mov cs:[A_BAR],ax
 call audio_cursor
 mov cs:[A_READ],ax
 mov ax,[0xd69f]
 mov cs:[A_TICK],ax
 mov word ptr cs:[A_STATE],2
audio_drain:
 mov ax,[0xd69f]
 sub ax,cs:[A_TICK]

 cmp ax,8
 ja audio_overrun
 call audio_cursor
 sub ax,cs:[A_READ]
 jnc 1f
 add ax,9216
1:cmp word ptr cs:[A_STEREO],0
 je 2f
 shr ax,1
2:cmp ax,256
 jb audio_service_done
 mov ax,[0xd69f]
 mov cs:[A_TICK],ax
 mov ax,cs:[A_LEN]
 mov dx,cs:[A_LEN+2]
 sub ax,cs:[A_DONE]
 sbb dx,cs:[A_DONE+2]
 test dx,dx
 jnz 3f
 cmp ax,256
 jbe 4f
3:mov ax,256
4:mov cs:[A_COUNT],ax
 mov cx,ax
 mov ax,0xa2ae
 mov es,ax
 mov si,cs:[A_READ]
 shl si,1
 mov di,A_LEFT
 xor bx,bx
audio_deinterleave:
 mov ax,es:[si]
 mov cs:[di],ax
 add si,2
 cmp si,0x4800
 jb 1f
 xor si,si
1:cmp word ptr cs:[A_STEREO],0
 je 2f
 mov dx,es:[si]
 mov cs:[di+512],dx
 add si,2
 cmp si,0x4800
 jb 2f
 xor si,si
2:test ax,ax
 jns 3f
 neg ax
3:cmp ax,bx
 jbe 4f
 mov bx,ax
4:add di,2
 loop audio_deinterleave
 shr si,1
 mov cs:[A_READ],si
 mov cs:[A_PEAK],bx
 mov ax,cs:[A_BASE]
 mov dx,cs:[A_BASE+2]
 add ax,cs:[A_DONE]
 adc dx,cs:[A_DONE+2]
 mov si,A_LEFT
 call audio_write
 cmp word ptr cs:[A_STEREO],0
 je 5f
 add ax,cs:[A_LEN]
 adc dx,cs:[A_LEN+2]
 mov si,A_RIGHT
 call audio_write
5:mov ax,cs:[A_COUNT]
 add cs:[A_DONE],ax
 adc word ptr cs:[A_DONE+2],0
 mov ax,cs:[A_DONE]
 mov dx,cs:[A_DONE+2]
 cmp dx,cs:[A_LEN+2]
 jb audio_service_done
 cmp ax,cs:[A_LEN]
 jb audio_service_done
 call audio_adc_stop
 mov word ptr cs:[A_RESERVED],0
 mov word ptr cs:[A_STATE],3
 mov ax,[0x9240]
 mov cs:[A_BAR],ax
 ret
audio_wait_commit:
 cmp byte ptr [0xa7ae],0
 jne 7f
 call audio_commit_stopped
 ret
7:
 mov ax,[0x9240]
 cmp ax,cs:[A_BAR]
 je audio_service_done
 mov cs:[A_BAR],ax
 cmp ax,cs:[A_STARTBAR]
 jne audio_service_done
 call audio_commit
audio_service_done:ret
audio_overrun:mov ax,-43
 jmp audio_capture_error
audio_adc_error:mov ax,-44
 jmp audio_capture_error
audio_clock_error:mov ax,-45
audio_capture_error:
 mov cs:[A_ERROR],ax
 jmp audio_cancel

audio_cursor:
 pushf
 cli
 mov dx,0xc001
 mov al,2
 out dx,al
 mov dx,0xc002
 in ax,dx

 and ax,0xfffe
 neg ax
 add ax,9214
 jnc 1f
 cmp ax,9216
 jb 1f
 sub ax,9216
1:popf
 ret
audio_write:
 pusha
 pushf
 cli
 push 0
 push 0
 push word ptr cs:[A_COUNT]
 push dx
 push ax
 push cs
 push si
 lcall 0xcf92,0xc
 add sp,14
 popf
 popa
 ret
audio_adc_stop:
 cmp word ptr cs:[A_ADC],0
 je 1f
 pusha
 mov cl,4
 lcall 0xcf92,0x148
 in al,0xfc
 and al,0xcf
 out 0xfc,al
 mov word ptr cs:[A_ADC],0
 popa
1:ret
audio_cancel:
 call audio_adc_stop
 mov word ptr cs:[A_RESERVED],0
 cmp word ptr cs:[A_SID],0xffff
 je 1f
 push 1
 push 0
 push word ptr cs:[A_SID]
 lcall 0xd0c0,0xb19
 add sp,6
 mov word ptr cs:[A_SID],0xffff
1:mov word ptr cs:[A_STATE],0
 ret

audio_commit_stopped:
 push word ptr [0x9240]
 push word ptr [0x923e]
 push word ptr cs:[A_STARTBAR]
 push 0x100
 lcall 0xe566,0xa
 add sp,4
 call audio_commit
 lcall 0xe566,0xa
 add sp,4
 ret
audio_commit:
 pusha
 push es
 lcall 0xe21a,0xb
 test dx,dx
 js audio_commit_memory
 jnz 8f
 cmp ax,400
 jb audio_commit_memory
8:

 mov ax,cs:[A_NOTE]
 imul bx,ax,24
 add bx,cs:[A_PG]
 sub bx,0x30a
 mov ax,cs:[A_PG+2]
 mov es,ax
 cmp byte ptr es:[bx],0xff
 jne 2f
 mov ax,cs:[A_SID]
 mov es:[bx],al
 mov byte ptr cs:[A_EVENT],0x98
 mov ax,cs:[A_TRACK]
 mov cs:[A_EVENT+1],al
 push word ptr [0x8c88]
 mov [0x8c88],al
 mov ax,cs:[A_NOTE]
 mov cs:[A_EVENT+2],al
 mov word ptr cs:[A_EVENT+3],0x407f
 mov word ptr cs:[A_EVENT+5],23
 pushf
 cli
 push 0
 push 7
 push cs
 push A_EVENT
 lcall 0xdb28,0xd
 add sp,8
 lcall 0xda38,2
 popf
 pop word ptr [0x8c88]
 mov bx,cs:[A_TRACK]
 or byte ptr [bx+0x92ae],2
 mov word ptr cs:[A_STATE],4
 cmp byte ptr [0xa7ae],0
 je 4f
 push 7
 push cs
 push A_EVENT
 lcall 0xdce4,0xc
 add sp,6
4:mov ax,cs:[A_BPM]
 add ax,5
 xor dx,dx
 mov cx,10
 div cx
 mov cx,ax
 mov bx,cs:[A_SID]
 mov ax,4
 lcall 0xb99a,0x9c0
 jmp 3f
2:mov word ptr cs:[A_ERROR],-42
 call audio_cancel
 jmp 3f
audio_commit_memory:
 mov word ptr cs:[A_ERROR],-46
 call audio_cancel
3:pop es
 popa
 ret

audio_voice_candidate:
 cmp word ptr cs:[A_RESERVED],0
 je 1f
 cmp word ptr ss:[bp-2],0
 jne 1f
 mov word ptr ss:[bp-2],1
 inc cx
1:mov bx,ss:[bp-2]
 add bx,0x20
 retf

audio_draw:
 pusha
 mov si,offset audio_template
 call text_template
 xor ax,ax
 mov al,[0x8c89]
 mov di,TEXTBUF+41+5
 mov cx,2
 call text_number
 mov ax,[0x8c85]
 xor dx,dx
 mov cx,10
 div cx
 push dx
 mov di,TEXTBUF+41+15
 mov cx,3
 call text_number
 pop ax
 mov di,TEXTBUF+41+17
 mov cx,1
 call text_number
 mov ax,[0x9240]
 mov di,TEXTBUF+41+25
 mov cx,3
 call text_number
 mov ax,cs:[A_BARS]
 mov di,TEXTBUF+3*41+14
 mov cx,1
 call text_number
 mov si,cs:[A_INPUT]
 shl si,1
 mov si,cs:[si+audio_input_names]
 mov di,TEXTBUF+3*41+3
 call text_at
 mov si,offset audio_ready
 cmp word ptr cs:[A_STATE],1
 jne 1f
 mov si,offset audio_wait
1:cmp word ptr cs:[A_STATE],2
 jne 2f
 mov si,offset audio_recording
2:cmp word ptr cs:[A_STATE],3
 jne 3f
 mov si,offset audio_commit_wait
3:cmp word ptr cs:[A_STATE],4
 jne 4f
 mov si,offset audio_finished
4:cmp word ptr cs:[A_ERROR],0
 je 5f
 mov si,offset audio_error_text
 mov bx,cs:[A_ERROR]
 neg bx
 sub bx,40
 cmp bx,8
 ja 5f
 shl bx,1
 mov si,cs:[bx+audio_errors]
5:mov di,TEXTBUF+5*41
 call text_at
 mov si,offset audio_keys_ready
 cmp word ptr cs:[A_STATE],0
 je 7f
 mov si,offset audio_keys_busy
 cmp word ptr cs:[A_STATE],4
 jne 7f
 mov si,offset audio_keys_done
7:mov di,TEXTBUF+7*41
 call text_at
 cmp word ptr cs:[A_SID],128
 jae 8f
 mov ax,cs:[A_PAD]
 xor dx,dx
 mov cx,16
 div cx
 add al,'A'
 mov byte ptr cs:[TEXTBUF+3*41+22],al
 mov ax,dx
 inc ax
 mov di,TEXTBUF+3*41+24
 mov cx,2
 call text_number
 mov byte ptr cs:[TEXTBUF+3*41+25],' '
 mov si,A_NAME
 mov di,TEXTBUF+6*41
 call text_at
8:
 cmp word ptr cs:[A_ERROR],0
 je 6f
 mov ax,cs:[A_ERROR]
 neg ax
 mov di,TEXTBUF+6*41+7
 mov cx,2
 call text_number
6:mov ax,cs:[A_FOCUS]
 mov cs:[0x3350],ax
 call text_flush
 popa
 ret
audio_label:.asciz " REC:"
audio_modes:.word audio_mode_pad,0x7400,audio_mode_audio,0x7400,0,0
audio_mode_pad:.asciz "PAD"
audio_mode_audio:.asciz "AUDIO"
audio_input_names:.word audio_left,audio_right,audio_stereo
audio_left:.asciz "L   "
audio_right:.asciz "R   "
audio_stereo:.asciz "ST  "
audio_ready:.asciz "REC+PLAY OR F3 TO ARM"
audio_wait:.asciz "ARMED / WAITING FOR NEXT BAR"
audio_recording:.asciz "RECORDING / STOP CANCELS TAKE"
audio_commit_wait:.asciz "TAKE READY / NEXT LOOP OR STOP TO KEEP"
audio_finished:.asciz "SAMPLE AND SEQUENCE EVENT KEPT"
audio_error_text:.asciz "TAKE CANCELLED / INPUT UNAVAILABLE"
audio_errors:.word audio_invalid_text,audio_memory_text,audio_pad_text,audio_overrun_text,audio_input_text,audio_clock_text,audio_sequence_text,audio_sync_text,audio_length_text
audio_sequence_text:.asciz "NOT ENOUGH SEQUENCE MEMORY"
audio_sync_text:.asciz "TURN SYNC IN OFF FOR AUDIO REC"
audio_length_text:.asciz "EXTEND SEQUENCE BARS BEFORE RECORDING"
audio_invalid_text:.asciz "UNSUPPORTED TRACK OR TEMPO"
audio_memory_text:.asciz "NOT ENOUGH CONTIGUOUS SAMPLE MEMORY"
audio_pad_text:.asciz "NO FREE PAD IN CURRENT PROGRAM"
audio_overrun_text:.asciz "INPUT STOPPED / TAKE DISCARDED"
audio_input_text:.asciz "ANALOG INPUT COULD NOT START"
audio_clock_text:.asciz "TEMPO CHANGED / TAKE DISCARDED"
audio_keys_ready:.asciz "INPUT     LENGTH    ARM       BACK      "
audio_keys_busy:.asciz "                             CANCEL     "
audio_keys_done:.asciz "                             BACK       "
audio_template:
 .asciz "MAIN / AUDIO REC - EXPERIMENTAL         "
 .asciz "TRK:00   BPM:120.0 BAR:001              "
 .asciz "ANALOG INPUT / 16 BIT 44100 HZ          "
 .asciz "IN:L    BARS:02   PAD:AUTO              "
 .asciz "START:NEXT BAR   MON:EXTERNAL           "
 .asciz "                                        "
 .asciz "                                        "
 .asciz "                                        "

audio_transport_key:
 cmp word ptr cs:[A_OPEN],1
 jne 9f
 cmp al,0x56
 je 1f
 cmp al,0x76
 je 2f
 cmp al,'M'
 je 5f
 cmp al,0x59
 je 3f
 cmp al,0x5a
 jne 9f
3:cmp word ptr cs:[A_HELD],1
 jne 9f
 mov word ptr cs:[A_REQUEST],1
 cmp byte ptr [0xa7ae],0
 je 9f
 stc
 retf

1:mov word ptr cs:[A_HELD],1
 stc
 retf
2:mov word ptr cs:[A_HELD],0
 stc
 retf
5:mov word ptr cs:[A_MAIN_KEY],1
9:clc
 retf

audio_main_key_filter:
 mov al,ss:[bp-1]
 mov ah,[0x7d79]
 cmp ah,7
 jne 7f
 cmp al,'>'
 jne 9f
 mov di,20
 jmp 5f
7:cmp ah,8
 jne 8f
 cmp al,'<'
 jne 9f
 mov di,20
 jmp 5f
8:cmp ah,10
 jne 4f
 cmp al,'^'
 jne 9f
 mov di,20
 jmp 5f
4:
 cmp ah,6
 jne 1f
 cmp al,0x21
 jne 9f
 mov di,20
 jmp 5f
1:cmp ah,20
 jne 9f
 mov di,6
 cmp al,0x5e
 je 5f
 mov di,10
 cmp al,0x21
 je 5f
 mov di,8
 cmp al,0x3e
 je 5f
 mov di,7
 cmp al,0x3c
 jne 9f
5:lcall 0xb060,0x715
 xor si,si
 test ax,ax
 jz 6f
 mov si,0x8000
6:mov ax,di
 mov [0x7d7a],al
 ljmp 0xb060,0x6c4
9:ljmp 0x7e00,0x1e40

main_length_default:
 mov ax,[0x9238]
 cmp byte ptr [0x9208],0xff
 jne 1f
 mov ax,[0x846d]
 test ax,ax
 jnz 1f
 mov ax,2
1:retf
