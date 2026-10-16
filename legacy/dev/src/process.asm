process_back:
 call stop_preview
 mov word [bp+PAGE],0
 jmp redraw
process_menu:
 cmp word [bp+REC],0
 je wait_event
 call stop_preview
 mov word [bp+PAGE],9
 jmp redraw
process_options:
 mov word [bp+PAGE],10
 mov word [bp+PAUX],0
 jmp redraw
process_parameter:
 xor word [bp+PAUX],1
 jmp redraw
process_numeric:
 cmp al,'1'
 jb wait_event
 cmp al,'5'
 ja wait_event
 sub al,'0'
 xor ah,ah
 mov [bp+PTYPE],ax
 call process_defaults
 jmp process_options
process_select_delta:
 mov ax,[bp+PTYPE]
 add ax,di
 cmp ax,1
 jl wait_event
 cmp ax,5
 jg wait_event
 mov [bp+PTYPE],ax
 call process_defaults
 jmp redraw
process_defaults:
 mov word [bp+PDIRTY],1
 mov word [bp+ERR],0
 mov word [bp+PAB],0
 mov word [bp+PAUX],0
 mov ax,[bp+PTYPE]
 mov word [bp+PVAL],0
 cmp ax,1
 je .done
 mov word [bp+PVAL],100
 cmp ax,2
 je .done
 mov word [bp+PVAL],50
 cmp ax,3
 je .done
 mov word [bp+PVAL],2
 cmp ax,4
 je .done
 mov word [bp+PVAL],6
.done:
 ret
process_value_delta:
 mov ax,[bp+PVAL]
 add ax,di
 xor bx,bx
 mov cx,12
 cmp word [bp+PTYPE],1
 jne .stretch
 mov bx,-12
 jmp .bound
.stretch:
 cmp word [bp+PTYPE],2
 jne .filter
 mov bx,50
 mov cx,200
 jmp .bound
.filter:
 cmp word [bp+PTYPE],3
 jne .sat
 mov bx,1
 mov cx,160
 jmp .bound
.sat:
 cmp word [bp+PTYPE],4
 jne .comp
 mov bx,1
 mov cx,16
 jmp .bound
.comp:
 mov bx,1
 mov cx,16
.bound:
 cmp ax,bx
 jge .high
 mov ax,bx
.high:
 cmp ax,cx
 jle .save
 mov ax,cx
.save:
 mov [bp+PVAL],ax
 mov word [bp+PDIRTY],1
 mov word [bp+ERR],0
 jmp redraw
process_ab:
 call stop_preview
 mov ax,[bp+SID]
 cmp word [bp+POUT],-1
 je .play
 cmp word [bp+PDIRTY],0
 jne .play
 xor word [bp+PAB],1
 cmp word [bp+PAB],0
 je .play
 mov ax,[bp+POUT]
.play:
 push ax
 mov ax,1
 call 0xfbb0:400
 call 0xcfc6:0x0ce9
 add sp,2
 xor ax,ax
 call 0xfbb0:400
 jmp redraw

process_render:
 mov word [bp+PAGE],10
 mov word [bp+ERR],0
 cmp word [0xa7ae],0
 jne .transport_busy
 cmp word [bp+PTYPE],3
 jb .extended
 call stop_preview
 call 0xd0c0:0x084d
 or ax,ax
 jz .slots_full
 mov ax,[bp+EN]
 mov dx,[bp+EN+2]
 sub ax,[bp+ST]
 sbb dx,[bp+ST+2]
 add ax,1
 adc dx,0
 mov [bp+PFRAMES],ax
 mov [bp+PFRAMES+2],dx
 call process_allocate
 or ax,ax
 js .allocation_failed
 mov [bp+POUT],ax
 mov word [bp+PDONE],0
 mov word [bp+PDONE+2],0
 mov word [bp+PSTATE_L],0
 mov word [bp+PSTATE_R],0
 mov word [bp+PENV],0
 mov word [bp+PBUSY],1
 mov word [bp+PCANCEL],0
 mov word [bp+PAGE],10
 mov ax,[bp+PVAL]
 dec ax
 shl ax,1
 mov si,ax
 mov ax,[cs:si+filter_coefficients]
 mov [bp+PCOEF],ax
 cmp word [bp+PTYPE],5
 jne .chunk
 mov ax,[bp+PVAL]
 dec ax
 shl ax,1
 mov si,ax
 mov ax,[cs:si+compressor_thresholds]
 mov [bp+PCOEF],ax
.chunk:
 mov ax,[bp+PFRAMES]
 mov dx,[bp+PFRAMES+2]
 sub ax,[bp+PDONE]
 sbb dx,[bp+PDONE+2]
 or dx,dx
 jnz .full_chunk
 cmp ax,256
 jbe .count
.full_chunk:
 mov ax,256
.count:
 mov [bp+PCOUNT],ax
 mov si,PLBUF
 xor di,di
 call process_read
 cmp word [bp+STEREO],0
 je .mono
 mov si,PRBUF
 mov di,1
 call process_read
.mono:
 xor si,si
 mov cx,[bp+PCOUNT]
.sample:
 cmp word [bp+PTYPE],5
 je .compress
 mov ax,[ss:bp+si+PLBUF]
 mov di,PSTATE_L
 call process_sample
 mov [ss:bp+si+PLBUF],ax
 cmp word [bp+STEREO],0
 je .sample_done
 mov ax,[ss:bp+si+PRBUF]
 mov di,PSTATE_R
 call process_sample
 mov [ss:bp+si+PRBUF],ax
 jmp .sample_done
.compress:
 call process_compressor
.sample_done:
 add si,2
 loop .sample
 mov si,PLBUF
 xor di,di
 call process_write
 cmp word [bp+STEREO],0
 je .written
 mov si,PRBUF
 mov di,1
 call process_write
.written:
 mov ax,[bp+PCOUNT]
 add [bp+PDONE],ax
 adc word [bp+PDONE+2],0

 call process_poll
 cmp al,0x75
 je .cancel
 cmp al,'A'
 jb .no_command
 cmp al,'O'
 ja .no_command
 mov [bp+PCANCEL],ax
 jmp .cancel
.no_command:
 cmp word [0xa7ae],0
 jne .cancel
 test word [bp+PDONE],8191
 jnz .progress_done
 call draw
.progress_done:
 mov ax,[bp+PDONE]
 mov dx,[bp+PDONE+2]
 cmp dx,[bp+PFRAMES+2]
 jb .chunk
 cmp ax,[bp+PFRAMES]
 jb .chunk
 mov word [bp+PBUSY],0
 mov word [bp+PDIRTY],0
 mov word [bp+PAB],0
 call process_refresh
 jmp redraw
.cancel:
 push 1
 push 0
 push word [bp+POUT]
 call 0xd0c0:0x0b19
 add sp,6
 or ax,ax
 js .cleanup_failed
 mov word [bp+POUT],-1
 mov word [bp+PBUSY],0
 mov word [bp+ERR],-22
 call load_record
 call process_refresh
 cmp word [bp+PCANCEL],0
 je redraw
 mov ax,[bp+PCANCEL]
 mov [bp+EXITKEY],ax
 jmp leave_editor
 .cleanup_failed:
 mov word [bp+PBUSY],0
 mov word [bp+ERR],-23
 call process_refresh
 jmp redraw
.transport_busy:
 mov word [bp+ERR],-20
 jmp redraw
.slots_full:
 mov word [bp+ERR],-3
 jmp redraw
.allocation_failed:
 mov [bp+ERR],ax
 jmp redraw
.extended:

 jmp process_time_pitch

process_poll:
 xor ax,ax
 cmp word [0x12be],0
 jne .ready
 cmp byte [0xd6ab],0
 je .done
.ready:
 push ds
 push word 0xd69a
 call 0xd6e0:0x001b
 add sp,4
 push ax
 call 0xde5c:0x000e
 add sp,2
.done:
 ret

process_allocate:
 call record_ptr
 xor si,si
.name:
 mov al,[es:bx+si]
 cmp al,32
 jae .char
 mov al,' '
.char:
 mov [ss:bp+si+NAME],al
 inc si
 cmp si,10
 jb .name
 mov byte [bp+NAME+10],'_'
 mov byte [bp+NAME+11],'P'
 mov byte [bp+NAME+16],0
 mov word [bp+SERIAL],1
.unique:
 mov ax,[bp+SERIAL]
 mov si,15
 mov cx,10
.digit:
 xor dx,dx
 div cx
 add dl,'0'
 mov [ss:bp+si+NAME],dl
 dec si
 cmp si,12
 jae .digit
 push ss
 lea ax,[bp+NAME]
 push ax
 call 0xd0c0:0x0d17
 add sp,4
 or ax,ax
 js .allocate
 inc word [bp+SERIAL]
 cmp word [bp+SERIAL],9999
 jbe .unique
 mov ax,-1
 ret
.allocate:
 push word [bp+STEREO]
 push word [bp+PFRAMES+2]
 push word [bp+PFRAMES]
 push ss
 lea ax,[bp+NAME]
 push ax
 call 0xd0c0:0x0611
 add sp,10
 or ax,ax
 js .done
 push ax
 mov cx,36
 mul cx
 mov bx,ax
 add bx,0x4800
 mov ax,0xa2ae
 mov es,ax
 mov ax,[bp+TUNE]
 mov [es:bx+18],al
 mov ax,[bp+LEVEL]
 mov [es:bx+17],al
 mov ax,[es:bx+32]
 mov dx,[es:bx+34]
 mov [bp+POUTBASE],ax
 mov [bp+POUTBASE+2],dx
 call load_record
 mov ax,[bp+BASE]
 mov dx,[bp+BASE+2]
 add ax,[bp+ST]
 adc dx,[bp+ST+2]
 mov [bp+PINBASE],ax
 mov [bp+PINBASE+2],dx
 pop ax
.done:
 ret
process_read:
 pusha
 mov ax,[bp+PINBASE]
 mov dx,[bp+PINBASE+2]
 add ax,[bp+PDONE]
 adc dx,[bp+PDONE+2]
 or di,di
 jz .address
 add ax,[bp+LEN]
 adc dx,[bp+LEN+2]
.address:
 push 1
 push 0
 push word [bp+PCOUNT]
 push dx
 push ax
 push ss
 add si,bp
 push si
 call 0xcf92:0x000c
 add sp,14
 popa
 ret
process_write:
 pusha
 mov ax,[bp+POUTBASE]
 mov dx,[bp+POUTBASE+2]
 add ax,[bp+PDONE]
 adc dx,[bp+PDONE+2]
 or di,di
 jz .address
 add ax,[bp+PFRAMES]
 adc dx,[bp+PFRAMES+2]
.address:
 push 0
 push 0
 push word [bp+PCOUNT]
 push dx
 push ax
 push ss
 add si,bp
 push si
 call 0xcf92:0x000c
 add sp,14
 popa
 ret

process_sample:
 push bx
 push cx
 push dx
 cmp word [bp+PTYPE],3
 jne .saturate
 imul word [bp+PCOEF]
 mov [bp+PTEMP],ax
 mov [bp+PTEMP+2],dx
 mov ax,32767
 sub ax,[bp+PCOEF]
 imul word [ss:bp+di]
 add ax,[bp+PTEMP]
 adc dx,[bp+PTEMP+2]
 mov cx,15
.filter_shift:
 sar dx,1
 rcr ax,1
 loop .filter_shift
 mov [ss:bp+di],ax
 jmp .done
.saturate:
 imul word [bp+PVAL]
 cmp dx,0
 jl .negative
 jg .positive_clip
 cmp ax,32767
 jbe .shape
.positive_clip:
 mov ax,32767
 jmp .shape
.negative:
 cmp dx,-1
 jl .negative_clip
 cmp ax,0x8000
 ja .shape
.negative_clip:
 mov ax,-32767
.shape:
 mov bx,ax
 imul ax
 mov cx,15
.square:
 shr dx,1
 rcr ax,1
 loop .square
 cmp ax,32767
 jbe .square_ok
 mov ax,32767
.square_ok:
 imul bx
 mov cx,15
.cube:
 sar dx,1
 rcr ax,1
 loop .cube
 mov cx,ax
 mov ax,bx
 cwd
 shl ax,1
 rcl dx,1
 add ax,bx
 adc dx,0
 test bx,0x8000
 jz .positive
 dec dx
.positive:
 sub ax,cx
 sbb dx,0
 test cx,0x8000
 jz .halve
 inc dx
.halve:
 sar dx,1
 rcr ax,1
 cmp dx,0
 jl .negative_result
 cmp ax,32767
 jbe .done
 mov ax,32767
 jmp .done
.negative_result:
 cmp ax,0x8000
 jae .done
 mov ax,-32768
.done:
 pop dx
 pop cx
 pop bx
 ret

process_compressor:
 push cx
 push dx
 push bx
 mov ax,[ss:bp+si+PLBUF]
 test ax,0x8000
 jz .left_abs
 neg ax
.left_abs:
 mov bx,ax
 cmp word [bp+STEREO],0
 je .peak
 mov ax,[ss:bp+si+PRBUF]
 test ax,0x8000
 jz .right_abs
 neg ax
.right_abs:
 cmp ax,bx
 jbe .peak
 mov bx,ax
.peak:
 mov ax,bx
 sub ax,[bp+PENV]
 mov cx,736
 jnc .attack
 neg ax
 mov cx,7
 mul cx
 mov cx,15
.release_shift:
 shr dx,1
 rcr ax,1
 loop .release_shift
 or ax,ax
 jnz .release_nonzero
 inc ax
.release_nonzero:
 sub [bp+PENV],ax
 jmp .gain
.attack:
 or ax,ax
 jz .gain
 mul cx
 mov cx,15
.attack_shift:
 shr dx,1
 rcr ax,1
 loop .attack_shift
 or ax,ax
 jnz .attack_nonzero
 inc ax
.attack_nonzero:
 add [bp+PENV],ax
.gain:
 mov ax,[bp+PENV]
 cmp ax,[bp+PCOEF]
 jbe .unity
 sub ax,[bp+PCOEF]
 shr ax,2
 add ax,[bp+PCOEF]
 mov bx,32767
 mul bx
 div word [bp+PENV]
 jmp .apply
.unity:
 mov ax,32767
.apply:
 mov [bp+PGAIN],ax
 mov ax,[ss:bp+si+PLBUF]
 imul word [bp+PGAIN]
 mov cx,15
.left:
 sar dx,1
 rcr ax,1
 loop .left
 mov [ss:bp+si+PLBUF],ax
 cmp word [bp+STEREO],0
 je .done
 mov ax,[ss:bp+si+PRBUF]
 imul word [bp+PGAIN]
 mov cx,15
.right:
 sar dx,1
 rcr ax,1
 loop .right
 mov [ss:bp+si+PRBUF],ax
.done:
 pop bx
 pop dx
 pop cx
 ret
process_refresh:
 call 0xd0c0:0x086f
 push 0
 push ss
 lea ax,[bp+NAMES]
 push ax
 push ss
 lea ax,[bp+IDS]
 push ax
 call 0xb99a:0x27f2
 add sp,10
 mov [bp+NS],ax
 xor si,si
.find:
 cmp si,ax
 jae .done
 xor bx,bx
 mov bl,[ss:bp+si+IDS]
 cmp bx,[bp+SID]
 je .index
 inc si
 jmp .find
.index:
 mov [0xe40a],si
.done:
 ret

process_time_pitch:
 mov word [bp+ERR],-21
 jmp redraw

draw_process:
 mov bx,3
 mov dx,2
 mov si,msg_process_title
 call text
 mov bx,186
 mov dx,2
 mov si,msg_proc_label_a
 cmp word [bp+PAB],0
 je .ab_label
 mov si,msg_proc_label_b
.ab_label:
 call text
 mov dx,11
 call horizontal_rule
 cmp word [bp+PAGE],10
 je .options
 mov di,1
.item:
 mov si,di
 dec si
 shl si,1
 mov si,[cs:si+process_names]
 mov ax,di
 dec ax
 shl ax,3
 add ax,14
 mov dx,ax
 mov bx,3
 call text
 cmp di,[bp+PTYPE]
 jne .next
 dec dx
 mov cx,232
 mov ax,8
 call invert_rect
.next:
 inc di
 cmp di,5
 jbe .item
 jmp .footer
.options:
 mov si,[bp+PTYPE]
 dec si
 shl si,1
 mov si,[cs:si+process_names]
 mov bx,3
 mov dx,15
 call text
 mov bx,3
 mov dx,26
 mov si,[bp+PTYPE]
 dec si
 shl si,1
 mov si,[cs:si+process_param_names]
 call text
 mov ax,[bp+PVAL]
 cmp word [bp+PTYPE],3
 jne .no_hz
 mov cx,100
 mul cx
 jmp .value
.no_hz:
 cmp word [bp+PTYPE],5
 jne .not_threshold
 mov cx,3
 mul cx
 neg ax
.not_threshold:
 xor dx,dx
.value:
 mov bx,120
 mov di,26
 test ax,0x8000
 jz .number
 push ax
 mov ax,'-'
 mov dx,26
 call character
 pop ax
 neg ax
 add bx,6
.number:
 call number
 mov bx,119
 mov dx,25
 mov cx,50
 mov ax,9
 call invert_rect
 mov bx,3
 mov dx,36
 mov si,msg_proc_new
 cmp word [bp+PAB],0
 je .status
 mov si,msg_proc_b
.status:
 call text
 mov bx,3
 mov dx,46
 mov si,msg_proc_original
 cmp word [bp+PDIRTY],0
 jne .not_rendered
 cmp word [bp+POUT],-1
 je .not_rendered
 mov si,msg_proc_ready
.not_rendered:
 cmp word [bp+PBUSY],0
 je .error
 mov si,msg_proc_busy
.error:
 cmp word [bp+ERR],0
 je .hint
 mov si,msg_proc_failed
 cmp word [bp+ERR],-20
 jne .not_playing
 mov si,msg_proc_stop
.not_playing:
 cmp word [bp+ERR],-21
 jne .not_extended
 mov si,msg_proc_pending
.not_extended:
 cmp word [bp+ERR],-22
 jne .hint
 mov si,msg_proc_cancelled
.hint:
 cmp word [bp+ERR],-23
 jne .hint_ready
 mov si,msg_rollbackfailed
.hint_ready:
 call text
.footer:
 mov si,msg_proc_keys
 cmp word [bp+PAGE],9
 je .keys
 mov si,msg_proc_optionkeys
 cmp word [bp+PBUSY],0
 je .keys
 mov si,msg_proc_busykeys
.keys:
 call softkeys
 ret

draw_edit_menu:
 mov bx,3
 mov dx,2
 mov si,msg_edit_title
 call text
 mov dx,11
 call horizontal_rule
 mov dx,16
 mov si,msg_edit_trim
 call text
 mov dx,27
 mov si,msg_edit_sounds
 call text
 mov dx,38
 mov si,msg_edit_tools
 call text
 mov si,msg_edit_keys
 call softkeys
 ret
msg_process_title db 'PROCESS SOUND / OFFLINE',0
process_names dw msg_proc_pitch,msg_proc_stretch,msg_proc_filter,msg_proc_sat,msg_proc_comp
msg_proc_pitch db '1 PITCH / KEEP LENGTH',0
msg_proc_stretch db '2 TIME STRETCH / KEEP PITCH',0
msg_proc_filter db '3 FILTER / LOW PASS',0
msg_proc_sat db '4 SATURATOR',0
msg_proc_comp db '5 COMPRESSOR / LINKED STEREO',0
process_param_names dw msg_param_pitch,msg_param_time,msg_param_filter,msg_param_sat,msg_param_comp
msg_param_pitch db 'SEMITONES:',0
msg_param_time db 'LENGTH %:',0
msg_param_filter db 'CUTOFF HZ:',0
msg_param_sat db 'DRIVE X:',0
msg_param_comp db 'THRESHOLD DB:',0
msg_proc_new db 'OUTPUT: NEW SOUND / A: ORIGINAL',0
msg_proc_b db 'OUTPUT: NEW SOUND / B: PROCESSED',0
msg_proc_original db 'ORIGINAL KEPT / RENDER TO APPLY',0
msg_proc_ready db 'RENDERED / A-B TO COMPARE',0
msg_proc_busy db 'RENDERING / F4 CANCEL',0
msg_proc_failed db 'RENDER FAILED / ORIGINAL KEPT',0
msg_proc_stop db 'STOP SEQUENCER BEFORE RENDER',0
msg_proc_pending db 'PROCESS ENGINE IN DEVELOPMENT',0
msg_proc_cancelled db 'CANCELLED / ORIGINAL KEPT',0
msg_proc_keys db 'BACK      A/B       RENDER    OPTIONS   ',0
msg_proc_label_a db 'A:ORIG',0
msg_proc_label_b db 'B:NEW',0
msg_proc_optionkeys db 'BACK      A/B       RENDER    SOUNDS    ',0
msg_proc_busykeys db '                              CANCEL    ',0
msg_edit_title db 'EDIT SOUND / ACTIONS',0
msg_edit_trim db 'F1 TRIM / START / END / ZOOM',0
msg_edit_sounds db 'F2 SOUNDS / SELECT / DELETE',0
msg_edit_tools db 'F3 PAD TOOLS / PITCH / FILTER',0
msg_edit_keys db 'TRIM      SOUNDS    TOOLS     BACK      ',0
%include "process_tables.inc"
