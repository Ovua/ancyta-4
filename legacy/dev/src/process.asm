process_navigation:
 cmp al,0x75
 jne .maybe_process
 cmp word [bp+PAGE],10
 jne process_back
 jmp process_options_back
.maybe_process:
 cmp al,0x78
 jne .ordinary_key
 cmp word [bp+PAGE],10
 jne .ordinary_key
 jmp process_live_toggle
.ordinary_key:
 cmp al,'D'
 je process_pad
 cmp al,13
 je .enter
 cmp al,'^'
 je .up
 cmp al,'!'
 je .down
 cmp al,'<'
 je .left
 cmp al,'>'
 je .right
 jmp process_navigation_done
.enter:
 cmp word [bp+PAGE],9
 je process_options
 jmp wait_event
.up:
 mov word [bp+NUMCOUNT],0
 mov di,-1
 jmp .vertical
.down:
 mov word [bp+NUMCOUNT],0
 mov di,1
.vertical:
 cmp word [bp+PAGE],9
 je process_select_delta
 call parameter_table
 mov ax,[bp+PAUX]
 add ax,di
 cmp ax,0
 jl wait_event
 cmp ax,cx
 jae wait_event
 mov [bp+PAUX],ax
 jmp redraw
.left:
 mov word [bp+NUMCOUNT],0
 mov di,-1
 jmp .horizontal
.right:
 mov word [bp+NUMCOUNT],0
 mov di,1
.horizontal:
 cmp word [bp+PAGE],10
 je process_wheel_delta
 cmp di,1
 je process_options
 jmp process_back
process_sync:
 call 0x7900:0x20
 jmp redraw
process_back:
 cmp word [bp+FXMODE],0
 je .editor
 mov word [bp+EXITKEY],'L'
 jmp leave_editor
.editor:
 call 0xb99a:0x1004
 or ax,ax
 js redraw
 xor ax,ax
 call 0xfbb0:384
 call stop_preview
 mov word [bp+PAGE],0
 jmp redraw
process_menu:
 cmp word [bp+FXMODE],0
 jne .effects
 jmp process_back
.effects:
 call 0xb99a:0x1004
 or ax,ax
 js redraw
 mov ax,1
 call 0xfbb0:384
 cmp word [bp+REC],0
 je wait_event
 call stop_preview
 cmp word [bp+PTYPE],6
 jne .menu
 mov word [bp+PTYPE],3
 call process_defaults
.menu:
 mov word [bp+PAGE],9
 jmp redraw
process_options:
 cmp word [bp+PTYPE],2
 jne .ready
 mov bx,[bp+SID]
 mov ax,1
 call 0xb99a:0x9c0
 mov [bp+SPRIOR],ax
 mov [bp+PVAL],ax
 call 0x6c00:0x1a0
.ready:
 cmp word [bp+PTYPE],3
 je native_filter_page
 mov word [bp+PAGE],10
 mov word [bp+PAUX],0
 jmp redraw
process_options_back:
 cmp word [bp+PTYPE],2
 jne .legacy
 mov word [bp+PEDIT],0
 mov word [bp+PCOMMIT],0
 mov word [bp+NUMCOUNT],0
 mov word [bp+ERR],0
 jmp process_menu
.legacy:
 cmp word [bp+PEDIT],0
 je .unchanged
 mov word [bp+PCOMMIT],1
 cmp word [bp+PTYPE],3
 jne .apply
 mov word [bp+PCOMMIT],4
.apply:
 jmp process_render
.unchanged:
 cmp word [bp+PTYPE],3
 je native_filter_page
 cmp word [bp+PTYPE],6
 je trim_page
 jmp process_menu
process_number:
 cmp word [bp+PTYPE],6
 je wait_event
 cmp word [bp+NUMCOUNT],5
 jae wait_event
 sub al,'0'
 xor ah,ah
 mov bx,ax
 mov ax,[bp+NUMVALUE]
 cmp word [bp+NUMCOUNT],0
 jne .append
 xor ax,ax
 mov word [bp+NUMSIGN],0
.append:
 mov cx,10
 mul cx
 or dx,dx
 jnz .overflow
 add ax,bx
 jc .overflow
 mov [bp+NUMVALUE],ax
 inc word [bp+NUMCOUNT]
 jmp redraw
.overflow:
 jmp wait_event
process_commit_number:
 call process_accept_number
 jmp live_value_redraw
process_accept_number:
 cmp word [bp+NUMCOUNT],0
 jne .pending
 ret
.pending:
 mov word [bp+NUMCOUNT],0
 call selected_parameter
 mov ax,[bp+NUMVALUE]
 cmp ax,32767
 jbe .range
 mov ax,32767
.range:
 cmp word [bp+PTYPE],3
 jne .threshold
 xor dx,dx
 mov cx,100
 div cx
.threshold:
 cmp word [bp+PTYPE],5
 jne .delta
 cmp word [bp+PAUX],0
 jne .delta
 cmp ax,20
 jbe .threshold_range
 mov ax,20
.threshold_range:
 cmp word [bp+NUMSIGN],0
 je .positive
 neg ax
.positive:
 add ax,20
.delta:
 mov di,ax
 sub di,[ss:bp+si]
 call process_value_delta_core
 ret
process_wheel_delta:
 mov ax,[0xd69a]
 cmp ax,1
 jae .ticks
 mov ax,1
.ticks:
 cmp ax,240
 jbe .bounded
 mov ax,240
.bounded:
 imul di
 mov di,ax
 jmp process_value_delta
process_numeric:
 cmp al,'1'
 jb wait_event
 cmp al,'4'
 ja wait_event
 sub al,'1'
 xor ah,ah
 mov [bp+FXINDEX],ax
 call effects_selection
 jmp process_options
process_select_delta:
 mov ax,[bp+FXINDEX]
 add ax,di
 cmp ax,0
 jl wait_event
 cmp ax,3
 jg wait_event
 mov [bp+FXINDEX],ax
 call effects_selection
 jmp redraw
effects_selection:
 mov bx,[bp+FXINDEX]
 mov al,[cs:bx+effects_types]
 xor ah,ah
 mov [bp+PTYPE],ax
 call process_defaults
 ret
effects_types db 3,5,4,2
process_defaults:
 call 0xb99a:0x500
 call 0xb99a:0x1040
 ret
process_value_delta:
 call process_value_delta_core
 jmp live_value_redraw
process_value_delta_core:
 or di,di
 jnz .changed
 ret
.changed:
 call selected_parameter
 mov ax,[ss:bp+si]
 add ax,di
 cmp ax,[es:bx+4]
 jge .high
 mov ax,[es:bx+4]
.high:
 cmp ax,[es:bx+6]
 jle .save
 mov ax,[es:bx+6]
.save:
 mov [ss:bp+si],ax
 mov ax,9
 call 0xb99a:0x9c0
 or ax,ax
 jnz .metadata_only
 mov word [bp+PEDIT],1
.metadata_only:
 mov word [bp+PDIRTY],1
 mov word [bp+ERR],0
 ret
process_ab:
 call stop_preview
 mov ax,[bp+POUT]
 cmp ax,-1
 je redraw
 push ax
 mov ax,1
 call 0xfbb0:400
 call 0xcfc6:0x0ce9
 add sp,2
 xor ax,ax
 call 0xfbb0:400
 jmp redraw

process_render:
 cmp word [bp+PTYPE],2
 je .managed
 cmp word [bp+PTYPE],4
 je .managed
 cmp word [bp+PTYPE],5
 je .managed
 call process_execute
 jmp process_render_done
.managed:
 call 0x7900:0x400
 jmp process_render_done
process_execute_far:
 call process_execute
 retf
process_replace_far:
 call process_replace
 retf
process_swap_far:
 call process_replace.swap
 retf
process_scan_far:
 call full_view
 call scan_wave
 call process_refresh
 retf
process_execute:
 call 0xb99a:0x1004
 or ax,ax
 js .return_error
 cmp word [bp+POUT],-1
 je .no_output
 push 1
 push 0
 push word [bp+POUT]
 call 0xd0c0:0x0b19
 add sp,6
 or ax,ax
 js .cleanup_failed
 mov word [bp+POUT],-1
.no_output:
 mov word [bp+PAGE],10
 mov word [bp+ERR],0
 cmp word [0xa7ae],0
 jne .transport_busy
 cmp word [bp+PTYPE],2
 je .extended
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
 or dx,dx
 jnz .length_ok
 cmp ax,441
 jb .short_zone
.length_ok:
 cmp word [bp+PTYPE],1
 jne .allocate_output
 call normalize_scan
 or ax,ax
 js .scan_failed
.allocate_output:
 call process_allocate
 or ax,ax
 js .allocation_failed
 mov [bp+POUT],ax
 mov word [bp+PDONE],0
 mov word [bp+PDONE+2],0
 mov word [bp+PSTATE_L],0
 mov word [bp+PSTATE_R],0
 mov word [bp+PFRACL],0
 mov word [bp+PFRACR],0
 mov word [bp+PENV],0
 mov word [bp+PBUSY],1
 mov word [bp+PCANCEL],0
 mov word [bp+PAGE],10
 mov word [bp+LDRY],0
 cmp word [bp+PTYPE],6
 jne .chunk
 mov word [bp+LDRY],1
.chunk:
 call live_chunk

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
 xor ax,ax
 ret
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
 mov word [bp+PEDIT],0
 call load_record
 call process_refresh
 jmp .return_error
 .cleanup_failed:
 mov word [bp+PBUSY],0
 mov word [bp+ERR],-23
 jmp .return_error
.transport_busy:
 mov word [bp+ERR],-20
 jmp .return_error
.slots_full:
 mov word [bp+ERR],-3
 jmp .return_error
.short_zone:
 mov word [bp+ERR],-9
 jmp .return_error
.scan_failed:
.allocation_failed:
 mov word [bp+PBUSY],0
 mov [bp+ERR],ax
.return_error:
 mov ax,[bp+ERR]
 ret
.extended:

 jmp process_time_stretch

process_poll:
 cmp word [bp+PBUSY],0
 je .input
 inc word [bp+LOADINGTICK]
 test word [bp+LOADINGTICK],7
 jnz .input
 call draw
.input:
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
 cmp word [bp+PTYPE],6
 jne .suffix_ready
 mov byte [bp+NAME+11],'Z'
.suffix_ready:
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
 mov bx,[bp+SID]
 call 0x7400:0x80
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
 call 0xb99a:0xf88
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
 call 0xb99a:0xf88
 add sp,14
 popa
 ret

process_sample:
 push bx
 push cx
 push dx
 call process_sample_inner
 pop dx
 pop cx
 pop bx
 ret
process_sample_inner:
 cmp word [bp+PTYPE],1
 je .normalize
 cmp word [bp+PTYPE],3
 jne .saturate
.filter:
 push ax
 sub ax,[ss:bp+di]
 jo .wide_delta
 imul word [bp+PCOEF]
 jmp .delta_product
.wide_delta:

 imul word [bp+PCOEF]
 pop bx
 push bx
 test bx,0x8000
 jnz .negative_delta
 add dx,[bp+PCOEF]
 jmp .delta_product
.negative_delta:
 sub dx,[bp+PCOEF]
.delta_product:
 mov cx,[ss:bp+di-106]
 add ax,cx
 adc dx,0
 mov cx,ax
 and cx,32767
 mov [ss:bp+di-106],cx
 shl ax,1
 rcl dx,1
 mov ax,dx
 add ax,[ss:bp+di]
 mov [ss:bp+di],ax
 pop bx
 cmp word [bp+PFILTER],0
 je .done
 mov cx,ax
 mov ax,bx
 cwd
 sar cx,15
 sub ax,[ss:bp+di]
 sbb dx,cx
 cmp dx,0
 jl .hp_negative
 jg .hp_positive_clip
 cmp ax,32767
 jbe .done
.hp_positive_clip:
 mov ax,32767
 jmp .done
.hp_negative:
 cmp dx,-1
 jl .hp_negative_clip
 cmp ax,0x8000
 jae .done
.hp_negative_clip:
 mov ax,0x8000
 jmp .done
.normalize:
 cmp word [bp+PNORMPEAK],0
 je .done
 mov bx,ax
 test ax,0x8000
 jz .absolute
 neg ax
.absolute:
 mul word [bp+PNORMTARGET]
 div word [bp+PNORMPEAK]
 test bx,0x8000
 jz .done
 neg ax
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
 shl ax,1
 rcl dx,1
 mov ax,dx
 cmp ax,32767
 jbe .square_ok
 mov ax,32767
.square_ok:
 imul bx
 shl ax,1
 rcl dx,1
 mov ax,dx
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
 ret

process_compressor_inner:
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
 mov cx,[bp+PATTCOEF]
 jnc .attack
 neg ax
 mov cx,[bp+PRELCOEF]
 mul cx
 add ax,[bp+PFRACL]
 adc dx,0
 mov [bp+PFRACL],ax
 mov ax,dx
 sub [bp+PENV],ax
 jmp .gain
.attack:
 or ax,ax
 jz .gain
 mul cx
 add ax,[bp+PFRACL]
 adc dx,0
 mov [bp+PFRACL],ax
 mov ax,dx
 add [bp+PENV],ax
.gain:
 cmp word [bp+PRATIO],1
 je .done
 mov ax,[bp+PENV]
 cmp ax,[bp+PCOEF]
 jbe .done
 sub ax,[bp+PCOEF]
 xor dx,dx
 div word [bp+PRATIO]
 add ax,[bp+PCOEF]
 mov bx,32767
 mul bx
 div word [bp+PENV]
 jmp .apply
.apply:
 mov [bp+PGAIN],ax
 mov ax,[ss:bp+si+PLBUF]
 imul word [bp+PGAIN]
 shl ax,1
 rcl dx,1
 mov ax,dx
 mov [ss:bp+si+PLBUF],ax
 cmp word [bp+STEREO],0
 je .done
 mov ax,[ss:bp+si+PRBUF]
 imul word [bp+PGAIN]
 shl ax,1
 rcl dx,1
 mov ax,dx
 mov [ss:bp+si+PRBUF],ax
.done:
 ret
process_refresh:
 call 0xb99a:0x680
 ret

copy_zone_options:
 cmp word [bp+REC],0
 je wait_event
 call stop_preview
 mov word [bp+PTYPE],6
 mov word [bp+PVAL],1
 mov word [bp+PDIRTY],1
 mov word [bp+PAB],0
 mov word [bp+ERR],0
 jmp process_options

draw_process:
 cmp word [bp+PBUSY],0
 je .normal
 call draw_processing
 mov si,msg_proc_busykeys
 call softkeys
 ret
.normal:
 mov bx,3
 mov dx,2
 mov si,msg_process_title
 cmp word [bp+PTYPE],6
 jne .title
 mov si,msg_copy_title
.title:
 cmp word [bp+PAGE],10
 jne .title_ready
 mov si,[bp+PTYPE]
 dec si
 shl si,1
 mov si,[cs:si+process_names]
.title_ready:
 call text
 call effects_sound_name
 mov dx,11
 call horizontal_rule
 cmp word [bp+PAGE],10
 je .options
 mov di,1
.item:
 mov si,di
 dec si
 shl si,1
 mov si,[cs:si+effects_names]
 mov ax,di
 dec ax
 shl ax,3
 add ax,14
 mov dx,ax
 mov bx,3
 call text
 mov ax,[bp+FXINDEX]
 inc ax
 cmp di,ax
 jne .next
 dec dx
 mov cx,232
 mov ax,8
 call invert_rect
.next:
 inc di
 cmp di,4
 jbe .item
 jmp .footer
.options:
 cmp word [bp+ERR],-27
 je .bpm_error
 cmp word [bp+ERR],-28
 jne .check_error
.bpm_error:
 call draw_parameters
 mov bx,54
 mov dx,42
 mov si,msg_bpm_required
 cmp word [bp+ERR],-28
 jne .bpm_error_text
 mov si,msg_target_required
.bpm_error_text:
 call text
 jmp .footer
.check_error:
 cmp word [bp+ERR],0
 jne .hint_row
 cmp word [bp+PBUSY],0
 jne .hint_row
 cmp word [bp+PTYPE],6
 jne .parameters
 mov bx,3
 mov dx,26
 mov si,msg_copy_exact
 call text
 jmp .footer
.parameters:
 call draw_parameters
 jmp .footer
.hint_row:
 mov bx,3
 mov dx,26
 mov si,msg_proc_blank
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
.not_extended:
 cmp word [bp+ERR],-22
 jne .hint
 mov si,msg_proc_cancelled
.hint:
 cmp word [bp+ERR],-23
 jne .hint_ready
 mov si,msg_rollbackfailed
.hint_ready:
 cmp word [bp+ERR],-9
 jne .hint_draw
 mov si,msg_shortzone
.hint_draw:
 cmp word [bp+ERR],-25
 jne .hint_final
 mov si,msg_stretch_limit
.hint_final:
 cmp word [bp+ERR],-26
 jne .not_underrun
 mov si,msg_live_underrun
.not_underrun:
 cmp word [bp+ERR],-27
 jne .bpm_ready
 mov si,msg_bpm_required
.bpm_ready:
 cmp word [bp+NUMCOUNT],0
 je .hint_text
 mov si,msg_enterconfirm
.hint_text:
 call text
.footer:
 mov si,msg_proc_keys
 cmp word [bp+PAGE],9
 je .keys
 mov si,msg_proc_optionkeys
 cmp word [bp+PTYPE],6
 jne .busy_keys
 mov si,msg_copy_keys
.busy_keys:
 cmp word [bp+PBUSY],0
 je .keys
 mov si,msg_proc_busykeys
.keys:
 call softkeys
 call 0x7900:0x300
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
 mov si,msg_edit_keys
 call softkeys
 ret
msg_process_title db 'PROGRAM / EFFECTS',0
effects_names dw effect_lpf,effect_comp,effect_sat,effect_stretch
effect_lpf db '1.LPF',0
effect_comp db '2.COMPRESSOR',0
effect_sat db '3.SATURATOR',0
effect_stretch db '4.TIME STRETCH',0
process_names dw msg_proc_normalize,msg_proc_stretch,msg_proc_filter,msg_proc_sat,msg_proc_comp,msg_copy_zone
msg_copy_title db 'EDIT SOUND / COPY ZONE',0
msg_copy_zone db 'COPY SELECTED START - END',0
msg_copy_exact db 'EXACT AUDIO / NEW SOUND',0
msg_copy_keys db 'PLAY/STP            CREATE    BACK',0
msg_proc_normalize db 'NORMALIZE',0
msg_proc_filter db 'LPF',0
msg_proc_sat db 'SATURATOR',0
msg_proc_comp db 'COMPRESSOR',0
msg_param_peak db 'PEAK %:',0
msg_param_filter db 'CUTOFF HZ:',0
msg_param_sat db 'DRIVE X:',0
msg_param_comp db 'THRESHOLD DB:',0
msg_mix db 'MIX %:',0
msg_output db 'OUTPUT %:',0
msg_attack db 'ATTACK MS:',0
msg_release db 'RELEASE MS:',0
msg_ratio db 'RATIO / 1:',0
msg_proc_busy db 'RENDERING / F4 CANCEL',0
msg_proc_failed db 'FAILED / ORIGINAL KEPT',0
msg_proc_stop db 'STOP SEQUENCER TO PREPARE',0
msg_stretch_limit db 'TOO MANY ATTACKS / TRIM SOUND',0
msg_proc_cancelled db 'CANCELLED / ORIGINAL KEPT',0
msg_proc_blank db 0
msg_proc_keys db '                              BACK',0
msg_proc_optionkeys db 'PROCESS                       BACK',0
msg_proc_busykeys db '                              CANCEL',0
msg_edit_title db 'EDIT SOUND / ACTIONS',0
msg_edit_trim db 'F1 TRIM / START / END / ZOOM',0
msg_edit_sounds db 'F2 SOUNDS / F3 RESAMPLE',0
msg_edit_keys db 'TRIM      SOUNDS    RESAMPLE  BACK',0
%include "process_tables.inc"
%include "normalize.asm"

process_render_done:
 cmp word [bp+PCANCEL],0
 je .no_command
 mov ax,[bp+PCANCEL]
 mov [bp+EXITKEY],ax
 mov word [bp+PEDIT],0
 jmp leave_editor
.no_command:
 cmp word [bp+ERR],-22
 jne .not_cancelled
 mov word [bp+PEDIT],0
.not_cancelled:
 cmp word [bp+PCOMMIT],0
 je .audition
 cmp word [bp+ERR],0
 jne .commit_failed
 cmp word [bp+PTYPE],2
 je .committed
 cmp word [bp+PTYPE],4
 je .committed
 cmp word [bp+PTYPE],5
 je .committed
 call process_replace
 or ax,ax
 js .commit_failed
 call 0xb99a:0x1044
.committed:
 mov word [bp+PEDIT],0
 mov ax,[bp+PCOMMIT]
 mov word [bp+PCOMMIT],0
 cmp ax,2
 je leave_editor
 cmp ax,3
 je process_pad_switch
 cmp ax,4
 je native_filter_page
 cmp ax,5
 je redraw
 jmp process_menu
.commit_failed:
 mov word [bp+PCOMMIT],0
 jmp redraw
.audition:
 cmp word [bp+ERR],0
 jne .clear
 cmp word [bp+LAUTOPLAY],0
 je .clear
 mov word [bp+LAUTOPLAY],0
 jmp process_ab
.clear:
 mov word [bp+LAUTOPLAY],0
 jmp redraw
msg_live_underrun db 'PREVIEW STOPPED / BUFFER LOW',0

process_pad:
 call stop_preview
 mov ax,15
 call 0xb99a:0x9c0
 cmp ax,0xffff
 je wait_event
 cmp dx,[bp+SID]
 je process_live_play
 mov ax,[bp+PADNOTE]
 mov [bp+PENDINGPAD],ax
 cmp word [bp+PTYPE],2
 je process_pad_switch
 cmp word [bp+PEDIT],0
 je process_pad_switch
 mov word [bp+PCOMMIT],3
 jmp process_render
process_pad_switch:
 call 0xb99a:0x1004
 or ax,ax
 js redraw
 mov ax,[bp+PENDINGPAD]
 mov [0xd6ad],al
 call 0xb99a:0x300
 jc redraw
 mov word [bp+PEDIT],0
 mov word [bp+PADAUTOPLAY],1
 mov word [bp+NMARK],0
 mov word [bp+NUMCOUNT],0
 jmp select_sound

%include "parameters.asm"

normalize_entry:
 cmp word [bp+REC],0
 je wait_event
 mov word [bp+PTYPE],1
 call process_defaults
 jmp process_options

section .tail start=0xef50

process_time_stretch:

 sub sp,2048
 mov [bp-8172],sp
 call 0xb99a:0x0ba0
 add sp,2048
.done:
 mov [bp+ERR],ax
 ret

msg_target_required db 'SET TARGET BPM',0
section .extension start=0xd400
