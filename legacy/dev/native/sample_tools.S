.intel_syntax noprefix
.code16
.arch i186
.section .text
.global _start
.equ RATE_TABLE,0x3000
.equ RS,0x3100
.equ R_SID,RS
.equ R_MODE,RS+2
.equ R_OUT,RS+4
.equ R_ERROR,RS+6
.equ R_CHANNEL,RS+8
.equ R_BUSY,RS+10
.equ R_POS,RS+12
.equ R_DONE,RS+16
.equ R_LEN,RS+20
.equ R_NEWLEN,RS+24
.equ R_BASE,RS+28
.equ R_DEST,RS+32
.equ R_STEREO,RS+36
.equ R_PHASE,RS+38
.equ R_NUM,RS+40
.equ R_DEN,RS+42
.equ R_COEFF,RS+44
.equ R_COUNT,RS+46
.equ R_SUM,RS+48
.equ R_CLIPS,RS+52
.equ R_BPM,RS+56
.equ R_STATUS,RS+58
.equ R_EXIT,RS+60
.equ R_UI,RS+62
.equ R_SERIAL,RS+64
.equ R_NAME,RS+66
.equ R_TICK,RS+86
.equ R_LAST,RS+88
.equ R_TARGET,RS+90
.equ R_BITS,RS+92
.equ R_ROOT,RS+94
.equ R_PREVIOUS,RS+96
.equ R_REQUEST,RS+98
.equ R_FRAC,RS+100
.equ R_SUMW,RS+102
.equ R_STAGEBITS,RS+104
.equ R_FOCUS,RS+106
.equ R_DIGITS,RS+108
.equ R_VALUE,RS+110
.equ R_REPEAT,RS+112
.equ R_SUMHI,RS+114
.equ R_PAD,RS+116
.equ R_KEEP_MODE,RS+118
.equ R_PREVIEW,RS+120
.equ R_SRCSTRIDE,RS+122
.equ R_DSTSTRIDE,RS+126
.equ R_VALID,RS+130
.equ TEXTBUF,0x3200
.equ INPUTBUF,0x3400
.equ OUTPUTBUF,0x3800
.equ RATEMETA,0x3900
.equ JOBPOS,8998
_start: jmp resample_page
.org 0x10
 jmp resample_kernel
.org 0x20
 jmp rate_pitch
.org 0x30
 jmp rate_get_far
.org 0x40
 jmp audio_register
.org 0x50
 jmp audio_main_poll
.org 0x60
 jmp rate_save
.org 0x70
 jmp rate_load
.org 0x80
 jmp rate_copy
.org 0x90
 jmp rate_reset
.org 0xa0
 jmp audio_page
.org 0xc0
 jmp sound_process_menu
.org 0xd0
 jmp rate_bpm_begin
.org 0xe0
 jmp rate_bpm_next
.org 0xf0
 jmp audio_voice_candidate
.org 0x100
 jmp audio_transport_key
.org 0x110
 jmp audio_main_key_filter
.org 0x120
 jmp main_length_default

sound_process_menu:
 push bx
 mov word ptr cs:[R_FOCUS],0
 mov ax,1
 lcall 0xfbb0,496
 xor ax,ax
 int 0x43
process_menu_draw:
 mov si,offset process_template
 call text_template
 mov ax,cs:[R_FOCUS]
 mov cs:[0x3350],ax
 cmp ax,2
 jne 1f
 mov word ptr cs:[0x3350],3
1:call text_flush
 lcall 0xd6e0,0
 cmp al,'<'
 je process_menu_prev
 cmp al,'^'
 je process_menu_prev
 cmp al,'>'
 je process_menu_next
 cmp al,'!'
 je process_menu_next
 cmp al,13
 jne 1f
 mov ax,cs:[R_FOCUS]
 cmp ax,2
 je process_menu_back
 add al,0x78
1:cmp al,0x78
 je process_menu_normalize
 cmp al,0x79
 je process_menu_resample
 cmp al,0x75
 je process_menu_back
 cmp al,0x23
 je process_menu_stop
 cmp al,0x58
 je process_menu_stop
 cmp al,'A'
 jb process_menu_draw
 cmp al,'O'
 ja process_menu_draw
 cmp al,'D'
 je process_menu_draw
 cmp al,'N'
 je process_menu_draw
 mov [0xd6ab],al
process_menu_back:
 xor ax,ax
 jmp process_menu_exit
process_menu_normalize:
 mov ax,1
process_menu_exit:
 pop bx
 push ax
 xor ax,ax
 lcall 0xfbb0,496
 int 0x43
 pop ax
 retf
process_menu_resample:
 pop bx
 push cs
 call resample_page
 xor ax,ax
 retf
process_menu_prev:
 cmp word ptr cs:[R_FOCUS],0
 je process_menu_draw
 dec word ptr cs:[R_FOCUS]
 jmp process_menu_draw
process_menu_next:
 cmp word ptr cs:[R_FOCUS],2
 jae process_menu_draw
 inc word ptr cs:[R_FOCUS]
 jmp process_menu_draw
process_menu_stop:
 push ax
 lcall 0xde5c,0xe
 add sp,2
 jmp process_menu_draw

rate_get_far:
 call rate_get
 retf
rate_get:
 mov ax,44100
 cmp bx,128
 jae 1f
 push bx
 shl bx,1
 cmp word ptr cs:[bx+RATE_TABLE],0
 je 2f
 mov ax,cs:[bx+RATE_TABLE]
2:pop bx
1:ret
rate_reset:
 pushf
 lcall 0x6c00,0x70
 push bx
 cmp ax,128
 jae 1f
 mov bx,ax
 shl bx,1
 mov word ptr cs:[bx+RATE_TABLE],0
1:pop bx
 popf
 retf
rate_copy:
 pushf
 pusha
 cmp ax,128
 jae 1f
 cmp bx,128
 jae 1f
 mov di,ax
 shl di,1
 shl bx,1
 mov ax,cs:[bx+RATE_TABLE]
 mov cs:[di+RATE_TABLE],ax
1:popa
 popf
 retf

rate_pitch:
 pushf
 mov ax,[bx+0x7164]
 push bx
 push cx
 push dx
 push ax
 xor bx,bx
 mov bl,ss:[bp-0x5c]
 call rate_get
 mov cx,ax
 pop ax
 cmp cx,44100
 je 1f
 mul cx
 add ax,22050
 adc dx,0
 mov cx,44100
 div cx
 or ax,ax
 jnz 1f
 inc ax
1:mov ss:[bp-0x47],ax
 pop dx
 pop cx
 pop bx
 popf
 retf

rate_bpm_begin:
 pusha
 mov bx,si
 call rate_get
 xor dx,dx
 mov cx,100
 div cx
 mov es:[di+9022],ax
 mov es:[di+9024],dx
 mov word ptr es:[di+9026],0
 test dx,dx
 jz 1f
 inc ax
1:mov es:[di+9020],ax
 popa
 retf
rate_bpm_next:
 push ax
 mov ax,es:[di+9020]
 add es:[di+JOBPOS],ax
 adc word ptr es:[di+JOBPOS+2],0
 mov ax,es:[di+9024]
 add ax,es:[di+9026]
 mov es:[di+9026],ax
 mov ax,es:[di+9022]
 cmp word ptr es:[di+9026],100
 jb 1f
 sub word ptr es:[di+9026],100
 inc ax
1:mov es:[di+9020],ax
 pop ax
 retf

rate_save:
 push bp
 mov bp,sp
 sub sp,2
 push bx
 push cx
 push dx
 push si
 push di
 push es
 mov ss:[bp-2],cx
 call rate_get
 mov cs:[RATEMETA+8],ax
 call record_ptr
 mov ax,es:[di+28]
 mov cs:[RATEMETA+10],ax
 mov ax,es:[di+30]
 mov cs:[RATEMETA+12],ax
 xor ax,ax
 mov al,es:[di+19]
 mov cs:[RATEMETA+14],ax
 mov word ptr cs:[RATEMETA],0x4e41
 mov word ptr cs:[RATEMETA+2],0x5243
 mov word ptr cs:[RATEMETA+4],0x5441
 mov word ptr cs:[RATEMETA+6],0x3145
 call rate_crc
 mov cs:[RATEMETA+16],ax
 mov word ptr cs:[RATEMETA+18],0xa55a
 push 20
 push word ptr ss:[bp-2]
 push cs
 push RATEMETA
 lcall 0xcf0c,0x96
 add sp,8
 pop es
 pop di
 pop si
 pop dx
 pop cx
 pop bx
 leave
 retf
rate_load:
 pusha
 push es
 push bx
 push 20
 push cx
 push cs
 push RATEMETA
 lcall 0xcf0c,0x73
 add sp,8
 pop bx
 test ax,ax
 jnz rate_load_done
 cmp word ptr cs:[RATEMETA],0x4e41
 jne rate_load_done
 cmp word ptr cs:[RATEMETA+2],0x5243
 jne rate_load_done
 cmp word ptr cs:[RATEMETA+4],0x5441
 jne rate_load_done
 cmp word ptr cs:[RATEMETA+6],0x3145
 jne rate_load_done
 cmp word ptr cs:[RATEMETA+18],0xa55a
 jne rate_load_done
 call rate_crc
 cmp ax,cs:[RATEMETA+16]
 jne rate_load_done
 call record_ptr
 mov ax,cs:[RATEMETA+10]
 cmp ax,es:[di+28]
 jne rate_load_done
 mov ax,cs:[RATEMETA+12]
 cmp ax,es:[di+30]
 jne rate_load_done
 xor ax,ax
 mov al,es:[di+19]
 cmp ax,cs:[RATEMETA+14]
 jne rate_load_done
 mov ax,cs:[RATEMETA+8]
 cmp ax,4000
 jb rate_load_done
 cmp ax,44100
 ja rate_load_done
rate_load_accept:
 shl bx,1
 mov cs:[bx+RATE_TABLE],ax
rate_load_done:
 pop es
 popa
 retf
rate_crc:
 push bx
 push cx
 push dx
 push si
 mov ax,0xffff
 mov si,RATEMETA
 mov bx,16
1:mov dl,cs:[si]
 xor ah,dl
 mov cx,8
2:shl ax,1
 jnc 3f
 xor ax,0x1021
3:loop 2b
 inc si
 dec bx
 jnz 1b
 pop si
 pop dx
 pop cx
 pop bx
 ret

record_ptr:
 push ax
 imul di,bx,36
 add di,0x4800
 mov ax,0xa2ae
 mov es,ax
 pop ax
 ret

scale_frames:
 push bx
 push cx
 push si
 push di
 push bp
 mov bx,cs:[R_NUM]
 mov cx,cs:[R_DEN]
 mov si,ax
 mov ax,dx
 mul bx
 mov di,ax
 mov bp,dx
 mov ax,si
 mul bx
 add di,dx
 adc bp,0
 mov si,ax
 mov ax,di
 mov dx,bp
 div cx
 mov di,ax
 mov ax,si
 div cx
 mov dx,di
 pop bp
 pop di
 pop si
 pop cx
 pop bx
 ret

resample_kernel:
 pusha
 mov cs:[R_ROOT],bx
 mov cs:[R_PREVIOUS],bx
 mov cs:[R_REQUEST],cx
 mov cs:[R_BITS],dx
 cmp cx,4000
 jb rs_request_bad
 cmp cx,44100
 ja rs_request_bad
 cmp dx,16
 je rs_next_stage
 cmp dx,12
 je rs_next_stage
 cmp dx,8
 je rs_next_stage
 cmp dx,4
 jne rs_request_bad
rs_next_stage:
 mov bx,cs:[R_PREVIOUS]
 call rate_get
 mov cx,cs:[R_REQUEST]
 mov word ptr cs:[R_STAGEBITS],16
 mov dx,cx
 shl dx,1
 jc 1f
 cmp ax,dx
 jbe 1f
 inc ax
 shr ax,1
 mov cx,ax
 jmp 2f
1:mov ax,cs:[R_BITS]
 mov cs:[R_STAGEBITS],ax
2:push cs
 call resample_stage
 push ax
 mov bx,cs:[R_PREVIOUS]
 cmp bx,cs:[R_ROOT]
 je 3f
 push 1
 push 0
 push bx
 lcall 0xd0c0,0xb19
 add sp,6
3:pop ax
 test ax,ax
 js rs_request_done
 mov cx,cs:[R_NEWLEN]
 mov dx,cs:[R_NEWLEN+2]
 mov cs:[R_VALID],cx
 mov cs:[R_VALID+2],dx
 mov cs:[R_PREVIOUS],ax
 mov ax,cs:[R_NUM]
 cmp ax,cs:[R_REQUEST]
 jne rs_next_stage
 jmp rs_request_done
rs_request_bad:
 mov word ptr cs:[R_ERROR],-9
 mov word ptr cs:[R_OUT],0xffff
rs_request_done:
 mov ax,cs:[R_ROOT]
 mov cs:[R_SID],ax
 popa
 mov ax,cs:[R_ERROR]
 test ax,ax
 jnz 1f
 mov ax,cs:[R_OUT]
1:retf

resample_stage:
 push bp
 pusha
 push es
 mov cs:[R_SID],bx
 mov cs:[R_NUM],cx
 mov word ptr cs:[R_OUT],0xffff
 mov word ptr cs:[R_ERROR],0
 mov word ptr cs:[R_EXIT],0
 mov word ptr cs:[R_CLIPS],0
 mov word ptr cs:[R_CLIPS+2],0
 cmp bx,128
 jae rs_bad
 cmp word ptr [0xa7ae],0
 jne rs_transport
 call rate_get
 mov cs:[R_DEN],ax
 call record_ptr
 cmp byte ptr es:[di],0
 je rs_bad
 mov ax,es:[di+28]
 mov dx,es:[di+30]
 or dx,dx
 jne 1f
 cmp ax,96
 jb rs_bad
1:mov cs:[R_SRCSTRIDE],ax
 mov cs:[R_SRCSTRIDE+2],dx
 cmp bx,cs:[R_ROOT]
 je 8f

 mov ax,cs:[R_VALID]
 mov dx,cs:[R_VALID+2]
8:mov cs:[R_LEN],ax
 mov cs:[R_LEN+2],dx
 xor ax,ax
 mov al,es:[di+19]
 cmp ax,1
 ja rs_bad
 mov cs:[R_STEREO],ax
 mov ax,cs:[R_NUM]
 mov cx,cs:[R_DEN]
 cmp ax,cx
 je 1f
 lcall 0x7000,0
1:
 mov ax,cs:[R_LEN]
 mov dx,cs:[R_LEN+2]
 call scale_frames
 test dx,dx
 jnz 3f
 cmp ax,32
 jb rs_bad
3:
 mov cs:[R_NEWLEN],ax
 mov cs:[R_NEWLEN+2],dx

 mov bx,cs:[R_SID]
 mov ax,10
 xor cx,cx
 lcall 0xb99a,0x9c0
 mov bx,cs:[R_SID]
 mov ax,1
 lcall 0xb99a,0x9c0
 mov cs:[R_BPM],ax
 lcall 0xcfc6,0xd93
 mov word ptr cs:[R_SERIAL],1
rs_name:
 push cs
 pop es
 mov di,R_NAME
 mov si,offset name_prefix
 mov cx,8
1:mov al,cs:[si]
 mov es:[di],al
 inc si
 inc di
 loop 1b
 mov ax,cs:[R_SERIAL]
 mov di,R_NAME+7
 mov cx,4
 mov bx,10
2:xor dx,dx
 div bx
 add dl,'0'
 mov cs:[di],dl
 dec di
 loop 2b
 mov byte ptr cs:[R_NAME+8],0
 push cs
 push R_NAME
 lcall 0xd0c0,0xd17
 add sp,4
 test ax,ax
 js rs_allocate
 inc word ptr cs:[R_SERIAL]
 cmp word ptr cs:[R_SERIAL],9999
 jbe rs_name
 jmp rs_bad
rs_allocate:

 mov ax,cs:[R_NEWLEN]
 mov dx,cs:[R_NEWLEN+2]
 test dx,dx
 jnz 8f
 cmp ax,441
 jae 8f
 mov ax,441
8:mov cs:[R_DSTSTRIDE],ax
 mov cs:[R_DSTSTRIDE+2],dx
 push word ptr cs:[R_STEREO]
 push dx
 push ax
 push cs
 push R_NAME
 lcall 0xd0c0,0x611
 add sp,10
 test ax,ax
 js rs_failed_ax
 mov cs:[R_OUT],ax

 mov bx,cs:[R_SID]
 call record_ptr
 mov ax,es:[di+32]
 mov dx,es:[di+34]
 mov cs:[R_BASE],ax
 mov cs:[R_BASE+2],dx
 mov bx,cs:[R_OUT]
 call record_ptr
 mov ax,es:[di+32]
 mov dx,es:[di+34]
 mov cs:[R_DEST],ax
 mov cs:[R_DEST+2],dx
 mov word ptr cs:[R_BUSY],1
 mov word ptr cs:[R_CHANNEL],0
rs_channel:
 mov word ptr cs:[R_POS],0
 mov word ptr cs:[R_POS+2],0
 mov word ptr cs:[R_DONE],0
 mov word ptr cs:[R_DONE+2],0
 mov word ptr cs:[R_PHASE],0
rs_block:
 mov ax,cs:[R_NEWLEN]
 mov dx,cs:[R_NEWLEN+2]
 sub ax,cs:[R_DONE]
 sbb dx,cs:[R_DONE+2]
 or dx,dx
 jnz 1f
 cmp ax,128
 jbe 2f
1:mov ax,128
2:mov cs:[R_COUNT],ax
 call rs_read_block
 mov si,INPUTBUF
 mov di,OUTPUTBUF
rs_output:
 push si
 mov ax,cs:[R_NUM]
 cmp ax,cs:[R_DEN]
 jne rs_filtered
 mov ax,cs:[si+190]
 jmp rs_quantize
rs_filtered:
 mov ax,cs:[R_PHASE]
 mov bx,4096
 mul bx
 div word ptr cs:[R_NUM]
 xor bx,bx
 mov bl,al
 mov cs:[R_FRAC],bx
 mov al,ah
 xor ah,ah
 mov bx,384
 mul bx
 add ax,0x1e00
 mov bx,ax
 mov ax,0x7000
 mov es,ax
 mov word ptr cs:[R_SUM],0
 mov word ptr cs:[R_SUM+2],0
 mov word ptr cs:[R_SUMHI],0
 mov word ptr cs:[R_SUMW],0
 mov cx,192
rs_fir:
 mov ax,es:[bx+384]
 sub ax,es:[bx]
 imul word ptr cs:[R_FRAC]
 test ah,1
 jz 1f
 add ax,1
 adc dx,0
1:add ax,127
 adc dx,0
 mov al,ah
 mov ah,dl
 add ax,es:[bx]
 add cs:[R_SUMW],ax
 imul word ptr cs:[si]
 add cs:[R_SUM],ax
 adc cs:[R_SUM+2],dx
 adc word ptr cs:[R_SUMHI],0
 sar dx,15
 add cs:[R_SUMHI],dx
 add si,2
 add bx,2
 loop rs_fir

 mov ax,cs:[R_SUM]
 mov dx,cs:[R_SUM+2]
 mov bx,cs:[R_SUMHI]
 mov cx,bx
 and cx,0x8000
 push cx
 test cx,cx
 jz 1f
 not ax
 not dx
 not bx
 add ax,1
 adc dx,0
 adc bx,0
1:mov cx,cs:[R_SUMW]
 push si
 mov si,cx
 shr si,1
 add ax,si
 adc dx,0
 adc bx,0
 pop si
 test bx,bx
 jnz rs_saturate_magnitude
 cmp dx,cx
 jae rs_saturate_magnitude
 div cx
 cmp ax,32768
 jbe rs_magnitude
rs_saturate_magnitude:
 mov ax,32768
rs_magnitude:
 pop bx
 test bx,bx
 jnz rs_signed_negative
 cmp ax,32768
 jne rs_quantize
 dec ax
 jmp rs_quantize
rs_signed_negative:
 neg ax
 jmp rs_quantize
rs_clip_positive:
 mov ax,32767
 jmp rs_clip
rs_negative:
 cmp dx,0xffff
 jne rs_clip_negative
 cmp ax,0x8000
 jae rs_store
rs_clip_negative:
 mov ax,0x8000
rs_clip:
 add word ptr cs:[R_CLIPS],1
 adc word ptr cs:[R_CLIPS+2],0
rs_quantize:

 mov cx,16
 sub cx,cs:[R_STAGEBITS]
 jz rs_store
 mov bx,0xffff
 shl bx,cl
 mov dx,bx
 not dx
 inc dx
 shr dx,1
 add ax,dx
 jno 1f
 mov ax,32767
1:and ax,bx
rs_store:
 mov cs:[di],ax
 add di,2
 pop si
 mov ax,cs:[R_PHASE]
 xor dx,dx
 add ax,cs:[R_DEN]
 adc dx,0
 div word ptr cs:[R_NUM]
 mov cs:[R_PHASE],dx
 add cs:[R_POS],ax
 adc word ptr cs:[R_POS+2],0
 shl ax,1
 add si,ax
 mov ax,di
 sub ax,OUTPUTBUF
 shr ax,1
 cmp ax,cs:[R_COUNT]
 jb rs_output
 call rs_write_block
 mov ax,cs:[R_COUNT]
 add cs:[R_DONE],ax
 adc word ptr cs:[R_DONE+2],0
 call rs_poll
 jc rs_cancel
 mov ax,cs:[R_DONE]
 mov dx,cs:[R_DONE+2]
 cmp dx,cs:[R_NEWLEN+2]
 jb rs_block
 cmp ax,cs:[R_NEWLEN]
 jb rs_block
 call rs_zero_tail
 mov ax,cs:[R_CHANNEL]
 cmp ax,cs:[R_STEREO]
 jae rs_publish
 inc word ptr cs:[R_CHANNEL]
 mov ax,cs:[R_SRCSTRIDE]
 mov dx,cs:[R_SRCSTRIDE+2]
 add cs:[R_BASE],ax
 adc cs:[R_BASE+2],dx
 mov ax,cs:[R_DSTSTRIDE]
 mov dx,cs:[R_DSTSTRIDE+2]
 add cs:[R_DEST],ax
 adc cs:[R_DEST+2],dx
 jmp rs_channel
rs_zero_tail:
 pusha
 push es
 push cs
 pop es
 mov ax,cs:[R_DSTSTRIDE]
 mov dx,cs:[R_DSTSTRIDE+2]
 sub ax,cs:[R_NEWLEN]
 sbb dx,cs:[R_NEWLEN+2]
 or ax,dx
 jz 3f
 mov di,OUTPUTBUF
 xor ax,ax
 mov cx,128
 rep stosw
1:mov ax,cs:[R_DSTSTRIDE]
 sub ax,cs:[R_DONE]
 cmp ax,128
 jbe 2f
 mov ax,128
2:mov cs:[R_COUNT],ax
 call rs_write_block
 mov ax,cs:[R_COUNT]
 add cs:[R_DONE],ax
 mov ax,cs:[R_DONE]
 cmp ax,cs:[R_DSTSTRIDE]
 jb 1b
 mov ax,cs:[R_NEWLEN]
 mov cs:[R_DONE],ax
3:pop es
 popa
 ret
rs_publish:
 mov bx,cs:[R_SID]
 call record_ptr
 mov si,di
 mov bx,cs:[R_OUT]
 call record_ptr
 mov ax,es:[si+17]
 mov es:[di+17],ax
 mov ax,es:[si+20]
 mov dx,es:[si+22]
 call scale_frames
 mov es:[di+20],ax
 mov es:[di+22],dx
 mov ax,es:[si+24]
 mov dx,es:[si+26]
 add ax,1
 adc dx,0
 call scale_frames

 mov cx,ax
 or cx,dx
 jnz 9f
 inc ax
9:sub ax,1
 sbb dx,0
 cmp dx,cs:[R_NEWLEN+2]
 jb 1f
 cmp ax,cs:[R_NEWLEN]
 jb 1f
 mov ax,cs:[R_NEWLEN]
 mov dx,cs:[R_NEWLEN+2]
 sub ax,1
 sbb dx,0
1:mov es:[di+24],ax
 mov es:[di+26],dx

 push bx
 mov ax,cs:[R_NEWLEN]
 mov dx,cs:[R_NEWLEN+2]
 sub ax,1
 sbb dx,0
 cmp es:[di+22],dx
 ja 6f
 jb 7f
 cmp es:[di+20],ax
 jbe 7f
6:mov es:[di+20],ax
 mov es:[di+22],dx
7:mov ax,es:[di+20]
 mov dx,es:[di+22]
 cmp es:[di+26],dx
 jb 8f
 ja 9f
 cmp es:[di+24],ax
 jae 9f
8:mov es:[di+24],ax
 mov es:[di+26],dx
9:pop bx
 shl bx,1
 mov ax,cs:[R_NUM]
 mov cs:[bx+RATE_TABLE],ax
 mov bx,cs:[R_OUT]
 mov cx,cs:[R_BPM]
 cmp cx,20
 jb 2f
 mov ax,4
 lcall 0xb99a,0x9c0
2:mov word ptr cs:[R_ERROR],0
 jmp rs_finish
rs_cancel:
 mov ax,-22
 jmp rs_error_delete
rs_transport:
 mov ax,-20
 jmp rs_failed_ax
rs_already:
 mov ax,-30
 jmp rs_failed_ax
rs_bad:
 mov ax,-9
rs_failed_ax:
 mov cs:[R_ERROR],ax
 jmp rs_finish
rs_error_delete:
 mov cs:[R_ERROR],ax
 call rs_delete
rs_finish:
 mov word ptr cs:[R_BUSY],0
 pop es
 popa
 pop bp
 mov ax,cs:[R_ERROR]
 test ax,ax
 jnz 1f
 mov ax,cs:[R_OUT]
1:retf

rs_read_block:
 pusha
 push es
 push cs
 pop es
 mov di,INPUTBUF
 xor ax,ax
 mov cx,512
 rep stosw
 mov ax,cs:[R_POS]
 mov dx,cs:[R_POS+2]
 sub ax,95
 sbb dx,0
 mov si,INPUTBUF
 mov cx,512
 test dx,0x8000
 jz 1f
 neg ax
 sub cx,ax
 shl ax,1
 add si,ax
 xor ax,ax
 xor dx,dx
1:mov bx,cs:[R_LEN]
 mov di,cs:[R_LEN+2]
 sub bx,ax
 sbb di,dx
 or di,di
 jnz 2f
 cmp bx,cx
 jae 2f
 mov cx,bx
2:add ax,cs:[R_BASE]
 adc dx,cs:[R_BASE+2]
 push 1
 push 0
 push cx
 push dx
 push ax
 push cs
 push si
 lcall 0xb99a,0xf88
 add sp,14
 pop es
 popa
 ret
rs_write_block:
 pusha
 mov ax,cs:[R_DEST]
 mov dx,cs:[R_DEST+2]
 add ax,cs:[R_DONE]
 adc dx,cs:[R_DONE+2]
 push 0
 push 0
 push word ptr cs:[R_COUNT]
 push dx
 push ax
 push cs
 push OUTPUTBUF
 lcall 0xb99a,0xf88
 add sp,14
 popa
 ret
rs_poll:
 cmp word ptr cs:[R_UI],0
 je rs_poll_ok
 cmp word ptr [0x12be],0
 jne rs_poll_key
 cmp byte ptr [0xd6ab],0
 je rs_poll_draw
rs_poll_key:
 push cs
 push R_REPEAT
 lcall 0xd6e0,0x1b
 add sp,4
 cmp al,0x75
 je rs_poll_cancel
 cmp al,0x23
 je rs_poll_cancel
 cmp al,0x58
 je rs_poll_cancel
 cmp al,'D'
 je rs_poll_draw
 cmp al,'N'
 je rs_poll_draw
 cmp al,'A'
 jb rs_poll_draw
 cmp al,'O'
 ja rs_poll_draw
 mov cs:[R_EXIT],ax
rs_poll_cancel:
 stc
 ret
rs_poll_draw:
 mov ax,[0xd69f]
 sub ax,cs:[R_TICK]
 cmp ax,20
 jb rs_poll_ok
 mov ax,[0xd69f]
 mov cs:[R_TICK],ax
 call rs_draw
rs_poll_ok:
 clc
 ret
rs_delete:
 cmp word ptr cs:[R_OUT],0xffff
 je 1f
 push 1
 push 0
 push word ptr cs:[R_OUT]
 lcall 0xd0c0,0xb19
 add sp,6
 test ax,ax
 js 1f
 mov word ptr cs:[R_OUT],0xffff
1:ret

resample_page:
 pusha
 push es
 mov cs:[R_SID],bx
 mov word ptr cs:[R_UI],1
 call rate_get
 mov cs:[R_TARGET],ax
 mov word ptr cs:[R_BITS],16
 mov word ptr cs:[R_FOCUS],0
 mov word ptr cs:[R_DIGITS],0
 mov word ptr cs:[R_OUT],0xffff
 mov word ptr cs:[R_ERROR],0
 mov word ptr cs:[R_BUSY],0
 mov word ptr cs:[R_EXIT],0
 mov word ptr cs:[R_PREVIEW],0
 xor ax,ax
 mov al,[0xd6ac]
 and ax,15
 add al,[0xd6a2]
 mov cs:[R_PAD],ax
 mov word ptr cs:[R_KEEP_MODE],0
 mov ax,1
 lcall 0xfbb0,384
 lcall 0xfbb0,496
 xor ax,ax
 int 0x43
rs_page_loop:
 call rs_draw
 push cs
 push R_REPEAT
 lcall 0xd6e0,0x1b
 add sp,4
 cmp al,0x75
 je rs_page_cancel
 cmp al,'A'
 jb 9f
 cmp al,'O'
 ja 9f
 cmp al,'D'
 je 9f
 cmp al,'N'
 je 9f
 mov cs:[R_EXIT],ax
 jmp rs_page_cancel
9:cmp al,0x23
 je rs_page_stop
 cmp al,0x58
 je rs_page_stop
 cmp al,'<'
 je rs_focus_prev
 cmp al,'^'
 je rs_focus_prev
 cmp al,'>'
 je rs_focus_next
 cmp al,'!'
 je rs_focus_next
 cmp al,13
 jne rs_page_key
 cmp word ptr cs:[R_FOCUS],2
 jae rs_enter_button
 call rs_commit_value
 jmp rs_page_loop
rs_enter_button:
 mov ax,cs:[R_FOCUS]
 sub ax,2
 cmp ax,3
 je rs_page_cancel
 add al,0x78
rs_page_key:
 cmp al,'D'
 je rs_pad_preview
 cmp word ptr cs:[R_OUT],0xffff
 jne rs_page_result
 cmp al,0x78
 je rs_page_original
 cmp al,0x79
 je rs_bits_focus
 cmp al,0x7a
 je rs_page_process
 cmp al,'+'
 je rs_value_plus
 cmp al,0x1c
 je rs_value_plus
 cmp al,'-'
 je rs_value_minus
 cmp al,0x1d
 je rs_value_minus
 cmp al,'0'
 jb rs_page_loop
 cmp al,'9'
 ja rs_page_loop
 cmp word ptr cs:[R_FOCUS],1
 ja rs_page_loop
 cmp word ptr cs:[R_DIGITS],5
 jae rs_page_loop
 sub al,'0'
 xor ah,ah
 mov bx,ax
 mov ax,cs:[R_VALUE]
 cmp word ptr cs:[R_DIGITS],0
 jne 1f
 xor ax,ax
1:mov cx,10
 mul cx
 test dx,dx
 jnz rs_page_loop
 add ax,bx
 jc rs_page_loop
 mov cs:[R_VALUE],ax
 inc word ptr cs:[R_DIGITS]
 jmp rs_page_loop
rs_bits_focus:
 mov word ptr cs:[R_DIGITS],0
 mov word ptr cs:[R_FOCUS],1
 jmp rs_page_loop
rs_focus_prev:
 mov word ptr cs:[R_DIGITS],0
 cmp word ptr cs:[R_FOCUS],0
 je rs_page_loop
 dec word ptr cs:[R_FOCUS]
 jmp rs_page_loop
rs_focus_next:
 mov word ptr cs:[R_DIGITS],0
 cmp word ptr cs:[R_FOCUS],5
 jae rs_page_loop
 inc word ptr cs:[R_FOCUS]
 jmp rs_page_loop
rs_value_plus:
 mov di,1
 jmp rs_value_delta
rs_value_minus:
 mov di,-1
rs_value_delta:
 mov word ptr cs:[R_DIGITS],0
 mov word ptr cs:[R_ERROR],0
 cmp word ptr cs:[R_FOCUS],1
 je rs_bits_delta
 cmp word ptr cs:[R_FOCUS],0
 jne rs_page_loop
 mov cx,cs:[R_REPEAT]
 test cx,cx
 jnz 1f
 inc cx
1:cmp cx,4096
 jbe 2f
 mov cx,4096
2:mov ax,cs:[R_TARGET]
 test di,di
 js 3f
 add ax,cx
 cmp ax,44100
 jbe 4f
 mov ax,44100
 jmp 4f
3:sub ax,cx
 jc 5f
 cmp ax,4000
 jae 4f
5:mov ax,4000
4:mov cs:[R_TARGET],ax
 jmp rs_page_loop
rs_bits_delta:
 mov ax,cs:[R_BITS]
 shl di,2
 add ax,di
 cmp ax,4
 jb rs_page_loop
 cmp ax,16
 ja rs_page_loop
 mov cs:[R_BITS],ax
 jmp rs_page_loop
rs_commit_value:
 cmp word ptr cs:[R_DIGITS],0
 je rs_commit_ok
 mov word ptr cs:[R_DIGITS],0
 mov ax,cs:[R_VALUE]
 cmp word ptr cs:[R_FOCUS],1
 je rs_commit_bits
 cmp ax,4000
 jae 8f
 mov ax,8000
8:
 cmp ax,44100
 ja rs_commit_bad
 mov cs:[R_TARGET],ax
 jmp rs_commit_ok
rs_commit_bits:
 cmp ax,4
 jb rs_commit_bad
 cmp ax,16
 ja rs_commit_bad
 test ax,3
 jnz rs_commit_bad
 mov cs:[R_BITS],ax
rs_commit_ok:
 mov word ptr cs:[R_ERROR],0
 clc
 ret
rs_commit_bad:
 mov word ptr cs:[R_ERROR],-31
 stc
 ret
rs_page_process:
 call rs_commit_value
 jc rs_page_loop
 mov bx,cs:[R_SID]
 mov cx,cs:[R_TARGET]
 mov dx,cs:[R_BITS]
 push cs
 call resample_kernel
 cmp word ptr cs:[R_OUT],128
 jb 8f
 mov word ptr cs:[R_PREVIEW],0
 jmp rs_page_loop
8:cmp word ptr cs:[R_PREVIEW],0
 jne rs_page_new
 mov word ptr cs:[R_FOCUS],4
 jmp rs_page_loop
rs_page_result:
 cmp al,'+'
 je rs_change_result
 cmp al,'-'
 je rs_change_result
 cmp al,0x1c
 je rs_change_result
 cmp al,0x1d
 je rs_change_result
 cmp al,'0'
 jb 8f
 cmp al,'9'
 jbe rs_change_result
8:cmp al,0x78
 je rs_page_original
 cmp al,0x79
 je rs_page_new
 cmp al,0x7a
 jne rs_page_loop
 call rs_keep_dialog
 cmp word ptr cs:[R_EXIT],0
 jne rs_page_cancel
 test ax,ax
 jnz rs_page_done
 jmp rs_page_loop
rs_change_result:
 cmp word ptr cs:[R_FOCUS],1
 ja rs_page_loop
 push ax
 lcall 0xcfc6,0xd93
 call rs_delete
 pop ax
 jmp rs_page_key
rs_pad_preview:
 cmp word ptr cs:[R_OUT],128
 jb rs_page_new
 mov word ptr cs:[R_PREVIEW],1
 jmp rs_page_process
rs_page_original:
 mov ax,cs:[R_SID]
 jmp rs_page_preview
rs_page_new:
 mov ax,cs:[R_OUT]
rs_page_preview:
 mov word ptr cs:[R_PREVIEW],0
 push ax
 lcall 0xcfc6,0xd93
 lcall 0xcfc6,0xce9
 add sp,2
 jmp rs_page_loop
rs_page_stop:
 push ax
 lcall 0xde5c,0xe
 add sp,2
 jmp rs_page_loop
rs_page_cancel:
 lcall 0xcfc6,0xd93
 cmp word ptr cs:[R_OUT],0xffff
 je rs_page_done
 call rs_delete
 mov word ptr cs:[R_PREVIEW],0
 cmp word ptr cs:[R_EXIT],0
 jne rs_page_done
 mov word ptr cs:[R_ERROR],0
 mov word ptr cs:[R_FOCUS],0
 jmp rs_page_loop
rs_page_done:
 lcall 0xcfc6,0xd93
 xor ax,ax
 lcall 0xfbb0,384
 mov word ptr cs:[R_UI],0
 xor ax,ax
 lcall 0xfbb0,496
 int 0x43
 cmp word ptr cs:[R_OUT],128
 jae 7f
 mov ax,cs:[R_OUT]
 mov ss:[bp-4],ax
 imul ax,ax,36
 add ax,0x4800
 mov ss:[bp-2],ax
7:pop es
 popa

 lcall 0xf100,88
 push 0
 push ss
 lea ax,[bp-1212]
 push ax
 push ss
 lea ax,[bp-1340]
 push ax
 lcall 0xb99a,0x27f2
 add sp,10
 mov ss:[bp-6],ax
 xor bx,bx
1:cmp bx,ax
 jae 2f
 mov si,bp
 add si,bx
 mov dl,ss:[si-1340]
 cmp dl,byte ptr ss:[bp-4]
 je 3f
 inc bx
 jmp 1b
3:mov [0xe40a],bx
2:mov ax,cs:[R_EXIT]
 test ax,ax
 jz 4f
 mov [0xd6ab],al
4:
 mov ax,cs:[R_OUT]
 retf

text_template:
 push es
 push cs
 pop es
 mov di,TEXTBUF
 mov cx,328
1:mov al,cs:[si]
 mov es:[di],al
 inc si
 inc di
 loop 1b
 pop es
 ret
text_at:

 push ax
1:mov al,cs:[si]
 or al,al
 jz 2f
 mov cs:[di],al
 inc si
 inc di
 jmp 1b
2:pop ax
 ret
text_number:

 push bx
 push dx
 mov bx,10
1:xor dx,dx
 div bx
 add dl,'0'
 mov cs:[di],dl
 dec di
 loop 1b
 pop dx
 pop bx
 ret
text_flush:
 pusha
 xor si,si
 mov di,TEXTBUF
1:push 0
 push si
 lcall 0xb1b1,0x26
 add sp,4
 push cs
 push di
 lcall 0xb1b1,0x5b
 add sp,4
 add di,41
 inc si
 cmp si,8
 jb 1b
 call text_lcd
 popa
 ret

text_lcd:
 lcall 0x7000,0x10
 ret
text_lcd_word:
 pushf
 cli
 lcall 0xfbb0,0x28b0
 popf
 ret

rs_trim_zeros:

 push ax
 push di
 inc di
1:cmp byte ptr cs:[di],'0'
 jne 2f
 cmp byte ptr cs:[di+1],'0'
 jb 2f
 cmp byte ptr cs:[di+1],'9'
 ja 2f
 mov byte ptr cs:[di],' '
 inc di
 jmp 1b
2:pop di
 pop ax
 ret
rs_draw:
 pusha
 mov si,offset rs_template
 call text_template
 mov bx,cs:[R_SID]
 call rate_get
 mov di,TEXTBUF+41+12
 mov cx,5
 call text_number
 call rs_trim_zeros
 mov ax,cs:[R_TARGET]
 mov di,TEXTBUF+2*41+12
 cmp word ptr cs:[R_FOCUS],0
 jne 1f
 mov byte ptr cs:[TEXTBUF+2*41],'>'
 cmp word ptr cs:[R_DIGITS],0
 je 1f
 mov ax,cs:[R_VALUE]
1:mov cx,5
 call text_number
 call rs_trim_zeros
 mov ax,cs:[R_BITS]
 mov di,TEXTBUF+3*41+9
 cmp word ptr cs:[R_FOCUS],1
 jne 2f
 mov byte ptr cs:[TEXTBUF+3*41],'>'
 cmp word ptr cs:[R_DIGITS],0
 je 2f
 mov ax,cs:[R_VALUE]
2:mov cx,2
 call text_number
 call rs_trim_zeros
 mov word ptr cs:[0x3350],0xffff
 mov ax,cs:[R_FOCUS]
 cmp ax,2
 jae 7f
 add ax,4
 jmp 8f
7:sub ax,2
8:mov cs:[0x3350],ax
3:
 cmp word ptr cs:[R_BUSY],0
 je rs_draw_idle
 mov si,offset msg_render
 mov di,TEXTBUF+5*41
 call text_at
 mov si,offset keys_cancel
 jmp rs_draw_keys
rs_draw_idle:
 cmp word ptr cs:[R_ERROR],0
 jne rs_draw_error
 cmp word ptr cs:[R_OUT],0xffff
 je rs_draw_ready
 mov di,TEXTBUF+4*41
 mov cx,40
1:mov byte ptr cs:[di],' '
 inc di
 loop 1b
 mov si,R_NAME
 mov di,TEXTBUF+4*41
 call text_at
 mov si,offset msg_result
 mov di,TEXTBUF+5*41
 call text_at
 mov si,offset keys_result
 jmp rs_draw_keys
rs_draw_error:
 mov si,offset msg_failed
 cmp word ptr cs:[R_ERROR],-20
 jne 1f
 mov si,offset msg_stop
1:cmp word ptr cs:[R_ERROR],-30
 jne 2f
 mov si,offset msg_rate_source
2:cmp word ptr cs:[R_ERROR],-22
 jne 3f
 mov si,offset msg_cancelled
3:cmp word ptr cs:[R_ERROR],-31
 jne 4f
 mov si,offset msg_range
4:mov di,TEXTBUF+5*41
 call text_at
rs_draw_ready:
 mov si,offset keys_ready
rs_draw_keys:
 mov di,TEXTBUF+7*41
 call text_at
 call text_flush
 popa
 ret

rates_hz: .word 33075,29400,22050
ratios_num: .word 3,2,1
ratios_den: .word 4,3,2

name_prefix: .ascii "RATE0001"
msg_render: .asciz "FILTERING / F4 CANCEL"
msg_result: .asciz "COPY READY / ORIGINAL KEPT"
msg_failed: .asciz "FAILED / ORIGINAL KEPT"
msg_stop: .asciz "STOP SEQUENCER FIRST"
msg_rate_source: .asciz "SELECT A 44100 HZ SOURCE"
msg_cancelled: .asciz "CANCELLED / ORIGINAL KEPT"
keys_cancel: .asciz "                              CANCEL    "
keys_result: .asciz "ORIGINAL  NEW       KEEP      CANCEL    "
keys_ready: .asciz "ORIGINAL  BITS      PROCESS   BACK      "
msg_range: .asciz "HZ:4000..44100 / BITS:16,12,8,4"
rs_template:
 .asciz "EDIT SOUND / RESAMPLE                   "
 .asciz " SOURCE:44100 Hz                        "
 .asciz "  RATE: 44100 Hz                        "
 .asciz "  BITS: 16                              "
 .asciz "NEW COPY / ORIGINAL KEPT                "
 .asciz "READY                                   "
 .asciz "ARROWS:FIELD  PAD:PROCESS / LISTEN       "
 .asciz "ORIGINAL  BITS      PROCESS   BACK      "
process_template:
 .asciz "EDIT SOUND / PROCESS                    "
 .asciz "                                        "
 .asciz "NORMALIZE / LEVEL                       "
 .asciz "RESAMPLE / RATE AND BIT DEPTH           "
 .asciz "                                        "
 .asciz "                                        "
 .asciz "ARROWS:SELECT / ENTER:OPEN              "
 .asciz "NORMALIZE RESAMPLE            BACK      "
.include "resample55.S"
.include "audio_rec.S"
.include "split_map65.S"
.org 0x2e00
.space 0x200,0
.org 0x3000
.space 0xffe,0
.word 0x5353
