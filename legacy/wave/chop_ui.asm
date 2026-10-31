chop_open:
 mov word [bp+C_ASSIGN_ONE],0
 call commit_number
 mov word [bp+PAGE],1
 mov word [bp+C_VIEW],1
 mov word [bp+C_EDGE],0
 mov word [bp+C_REDETECT],0
 mov word [bp+C_TARGET],0
 mov word [bp+C_GAP],20
 mov word [bp+C_SENSE],4
 mov word [bp+C_PROGRESS_MODE],0
 mov word [bp+C_TUNE],0
 mov word [bp+C_MODE],0
 mov word [bp+C_FIELD],0
 mov word [bp+C_PARTS],16
 mov word [bp+C_BANK],0
 mov word [bp+C_PAD],0
 mov word [bp+C_SELECTED],0
 mov word [bp+C_BARS],1
 mov word [bp+C_BEATS],4
 mov word [bp+C_DIV],2
 mov word [bp+C_RUN],0
 mov word [bp+C_PREVIEW],0
 mov word [bp+C_CONFIRM],0
 mov word [bp+C_MESSAGE],0
 mov word [bp+ZOOM_MODE],0
 mov word [bp+ZOOM],0
 mov word [bp+VIEW_START],0
 mov word [bp+VIEW_START+2],0
 mov ax,[bp+LENGTH]
 mov dx,[bp+LENGTH+2]
 mov [bp+VIEW_LENGTH],ax
 mov [bp+VIEW_LENGTH+2],dx
 cmp word [bp+COUNT],0
 je chop_refresh
 cmp word [bp+STATUS],0
 jne chop_refresh
 mov ax,0xa2ae
 mov es,ax
 mov bx,[bp+DESC]

 call pad_gate_on
 call view_changed
 call chop_partition
 or ax,ax
 jz chop_refresh
 mov word [bp+C_PARTS],1
 call chop_partition
 jmp chop_refresh

chop_key:
 cmp word [bp+C_MODE],3
 jne chop_key_original
 cmp word [bp+C_VIEW],3
 jne chop_key_original
 cmp word [bp+C_CONFIRM],0
 jne chop_key_original
 jmp 0x7400:0x2b03
chop_key_original:
 cmp al,0x80
 jb .ordinary
 cmp al,0xbf
 ja .ordinary
 cmp word [bp+C_VIEW],1
 je input_wait
 jmp chop_pad
.ordinary:
 cmp al,'h'
 je input_wait
 cmp word [bp+C_CONFIRM],0
 jne .common
 cmp word [bp+C_VIEW],1
 je chop_type_key
 cmp word [bp+C_VIEW],2
 je chop_edge_key
.common:
 cmp al,'M'
 je chop_main
 cmp al,'P'
 je input_wait
 cmp al,'D'
 je chop_pad
 cmp al,'N'
 je input_wait
 cmp word [bp+C_CONFIRM],0
 jne .confirm
 cmp al,0x75
 je chop_fourth
 cmp al,0x78
 je chop_first_key
 cmp al,0x79
 je chop_edit
 cmp al,0x7a
 je chop_third_key
 cmp al,'>'
 je .next
 cmp al,'!'
 je .next
 cmp al,'<'
 je .previous
 cmp al,'^'
 je .previous
 cmp al,0x1c
 je .plus
 cmp al,0x1d
 je .minus
 cmp al,'+'
 je .plus
 cmp al,0xf1
 je .plus
 cmp al,'-'
 je .minus
 cmp al,0xf2
 je .minus
 cmp al,'0'
 jb .other
 cmp al,'9'
 jbe chop_digit
.other:
 cmp al,13
 je chop_enter
 cmp al,'H'
 je input_wait
 cmp al,'.'
 jne .native_exit
 cmp word [bp+C_MODE],3
 jne input_wait
 cmp word [bp+C_VIEW],0
 jne input_wait
 mov word [bp+C_EDGE],1
 jmp chop_split
.native_exit:
 mov [bp+EXITKEY],ax
 call chop_stop
 mov word [bp+PAGE],0
 mov word [bp+DIGITS],0
 jmp leave_wave
.next:
 mov si,1
 jmp chop_field
.previous:
 mov si,-1
 jmp chop_field
.plus:
 mov si,1
 jmp chop_adjust
.minus:
 mov si,-1
 jmp chop_adjust
.confirm:
 cmp al,0x75
 je .no
 cmp al,0x78
 jne input_wait
 mov word [bp+C_CONFIRM],0
 mov word [bp+DIGITS],0
 mov word [bp+C_MESSAGE],chop_copying-$$
 call redraw
 cmp word [bp+LCDERR],0
 jne chop_main
 call 0x7400:0x2b00
 or ax,ax
 jnz chop_refresh
 cmp word [bp+C_ASSIGN_ONE],0
 je .all_created
 call view_changed
 jmp chop_edit
.all_created:

 xor ax,ax
 mov al,[bp+C_IDS]
 mov cx,36
 mul cx
 add ax,0x4800
 mov [bp+DESC],ax
 call pad_gate_off

 mov word [bp+PAGE],0
 call rebuild_list
 call load_sound
 jmp sounds_open
.no:
 mov word [bp+C_CONFIRM],0
 jmp chop_refresh

chop_main:
 call pad_gate_off
 call chop_stop
 mov word [bp+PAGE],0
 mov word [bp+DIGITS],0
 jmp main_exit
chop_back:
 cmp word [bp+C_VIEW],3
 jne .leave
 cmp word [bp+C_MODE],3
 je chop_edit
 jmp chop_review
.leave:
 call pad_gate_off
 call chop_stop
 mov word [bp+PAGE],0
 mov word [bp+DIGITS],0

 call rebuild_list
 jmp chop_refresh
chop_refresh:
 call redraw
 jmp input_wait

chop_field:
 mov word [bp+DIGITS],0
 mov ax,[bp+C_FIELD]
.move:
 add ax,si
 cmp ax,9
 jb .valid
 mov ax,1
 cmp si,0
 jg .valid
 mov ax,8
.valid:
 cmp ax,0
 je .move
 cmp word [bp+C_VIEW],3
 jne .review_fields
 cmp ax,4
 jne .move
 jmp .store
.review_fields:
 cmp ax,8
 jne .not_ms
 cmp word [bp+C_VIEW],4
 je .move
 cmp word [bp+C_MODE],4
 jne .move
 jmp .store
.not_ms:
 cmp ax,7
 jne .normal_field
 cmp word [bp+C_MODE],1
 jne .move
.normal_field:
 cmp ax,3
 je .move
 cmp ax,4
 je .move
 cmp word [bp+C_MODE],4
 je .not_lazy
 cmp word [bp+C_MODE],2
 jb .not_lazy
 cmp ax,1
 je .move
.not_lazy:
 cmp word [bp+C_MODE],1
 je .store
 cmp ax,2
 jne .store
 cmp word [bp+C_MODE],4
 jne .move
.store:
 mov [bp+C_FIELD],ax
 jmp chop_refresh

chop_adjust:
 cmp word [bp+C_FIELD],6
 je pitch_adjust
 mov word [bp+DIGITS],0
 mov word [bp+C_MESSAGE],0
 call chop_field_pointer
 mov ax,[ss:bx]
 add ax,si
 jmp chop_value
chop_digit:
 sub al,'0'
 xor ah,ah
 mov si,ax
 cmp word [bp+C_FIELD],0
 je input_wait
 cmp word [bp+C_FIELD],3
 je input_wait
 cmp word [bp+C_FIELD],2
 jne .digit_allowed
 cmp word [bp+C_MODE],4
 jne input_wait
.digit_allowed:
 mov cx,3
 cmp word [bp+C_FIELD],8
 je .digit_limit
 mov cx,2
 cmp word [bp+C_FIELD],6
 jne .digit_limit
 inc cx
.digit_limit:
 cmp [bp+DIGITS],cx
 jae input_wait
 xor ax,ax
 cmp word [bp+DIGITS],0
 je .append
 mov ax,[bp+DRAFT]
.append:
 mov cx,10
 mul cx
 add ax,si
 mov [bp+DRAFT],ax
 inc word [bp+DIGITS]

 cmp word [bp+C_FIELD],6
 jae .value
 cmp word [bp+C_FIELD],4
 jb .value
 dec ax
.value:
.native_units:
 call chop_field_pointer
 jmp chop_value
chop_field_pointer:
 lea bx,[bp+C_GAP]
 cmp word [bp+C_FIELD],8
 je .done
 lea bx,[bp+C_BARS]
 cmp word [bp+C_FIELD],7
 je .done
 lea bx,[bp+C_MODE]
 cmp word [bp+C_FIELD],0
 je .done
 lea bx,[bp+C_TARGET]
 cmp word [bp+C_MODE],4
 je .parts
 lea bx,[bp+C_PARTS]
 cmp word [bp+C_MODE],1
 jne .parts
 lea bx,[bp+C_BEATS]
.parts:
 cmp word [bp+C_FIELD],1
 je .done
 lea bx,[bp+C_DIV]
 cmp word [bp+C_MODE],4
 jne .division_pointer
 lea bx,[bp+C_SENSE]
.division_pointer:
 cmp word [bp+C_FIELD],2
 je .done
 lea bx,[bp+C_BANK]
 cmp word [bp+C_FIELD],3
 je .done
 lea bx,[bp+C_PAD]
 cmp word [bp+C_FIELD],4
 je .done
 lea bx,[bp+C_SELECTED]
 cmp word [bp+C_FIELD],5
 je .done
 lea bx,[bp+C_TUNE]
.done:
 ret
chop_value:
 mov cx,[bp+C_PARTS]
 mov [bp+C_SAVE_PARTS],cx
 mov dx,[ss:bx]
 mov cx,63
 xor di,di
 cmp word [bp+C_FIELD],8
 jne .not_gap
 mov cx,999
 jmp .clamp
.not_gap:
 cmp word [bp+C_FIELD],7
 jne .not_bars
 mov cx,64
 inc di
 jmp .clamp
.not_bars:
 cmp word [bp+C_FIELD],0
 jne .parts
 mov cx,4
 jmp .clamp
.parts:
 cmp word [bp+C_FIELD],1
 jne .division
 inc di
 inc cx
 cmp word [bp+C_MODE],4
 jne .clamp
 xor di,di
 jmp .clamp
.division:
 cmp word [bp+C_FIELD],2
 jne .bank
 mov cx,5
 cmp word [bp+C_MODE],4
 jne .clamp
 mov cx,30
 inc di
 jmp .clamp
.bank:
 cmp word [bp+C_FIELD],3
 jne .pad
 mov cx,3
 jmp .clamp
.pad:
 cmp word [bp+C_FIELD],4
 jne .region
 mov cx,15
 jmp .clamp
.region:
 cmp word [bp+C_FIELD],6
 jne .slice
 mov cx,120
 mov di,-120
 jmp .clamp
.slice:
 mov cx,[bp+C_PARTS]
 dec cx
.clamp:
 cmp ax,di
 jge .upper
 mov ax,di
.upper:
 cmp ax,cx
 jle .apply
 mov ax,cx
.apply:
 mov [ss:bx],ax
 cmp word [bp+C_FIELD],0
 jne .parameter
 cmp ax,dx
 je chop_refresh
 call chop_stop
 mov word [bp+C_SELECTED],0
 mov word [bp+C_PARTS],1
 cmp word [bp+C_MODE],2
 je .build
 mov word [bp+C_PARTS],16
 jmp .build
.parameter:
 cmp word [bp+C_FIELD],6
 jne .not_pitch
 call pitch_fast_draw
 jmp input_wait
.not_pitch:
 cmp word [bp+C_FIELD],7
 je .build
 cmp word [bp+C_FIELD],8
 je .build
 cmp word [bp+C_FIELD],2
 ja chop_refresh
.build:
 cmp word [bp+C_MODE],4
 jne .regular_build
 call chop_detect
 jmp chop_refresh
.regular_build:
 push bx
 push dx
 cmp word [bp+C_MODE],1
 jne .partition
 mov bx,[bp+C_DIV]
 xor ax,ax
 mov al,[cs:bx+chop_div_values-$$]
 mul word [bp+C_BEATS]
 mul word [bp+C_BARS]
 or dx,dx
 jnz .bad
 shr ax,1
 shr ax,1
 cmp ax,64
 ja .bad
 mov [bp+C_PARTS],ax
.partition:
 call chop_partition
 or ax,ax
 jnz .bad
 pop dx
 pop bx
 mov ax,[bp+C_SELECTED]
 cmp ax,[bp+C_PARTS]
 jb chop_refresh
 mov word [bp+C_SELECTED],0
 jmp chop_refresh
.bad:
 pop dx
 pop bx
 mov [ss:bx],dx
 mov word [bp+C_MESSAGE],chop_limit-$$
 mov ax,[bp+C_SAVE_PARTS]
 mov [bp+C_PARTS],ax
 call chop_partition
 jmp chop_refresh

chop_third:
 call chop_stop
 mov word [bp+C_MESSAGE],0
 mov word [bp+C_CONFIRM],1
 jmp chop_refresh
chop_play:
 cmp word [bp+C_PREVIEW],0
 je .start
 cmp word [bp+C_RUN],0
 jne .stop
 call 0xcfc6:0x0d75
 or ax,ax
 jnz .stop
 mov word [bp+C_PREVIEW],0
 mov word [bp+C_RUN],0
 jmp .start
.stop:
 call chop_stop
 jmp chop_refresh
.start:
 cmp byte [0xa7ae],0
 jne .busy
 test byte [0xa7af],0x3f
 jnz .busy
 cmp word [bp+C_VIEW],4
 je .lazy

 mov ax,0xa2ae
 mov es,ax
 mov bx,[bp+DESC]
 xor ax,ax
 mov al,[es:bx+0x12]
 push ax
 call chop_effective_tune
 mov [es:bx+0x12],al
 push word [es:bx+0x14]
 push word [es:bx+0x16]
 push word [es:bx+0x18]
 push word [es:bx+0x1a]
 mov si,[bp+C_SELECTED]
 shl si,1
 shl si,1
 add si,bp
 pushf
 cli
 mov ax,[ss:si+C_BOUND]
 mov dx,[ss:si+C_BOUND+2]
 mov [es:bx+0x14],ax
 mov [es:bx+0x16],dx
 mov ax,[ss:si+C_BOUND+4]
 mov dx,[ss:si+C_BOUND+6]
 cmp word [bp+C_MODE],3
 jne .preview_end
 cmp word [bp+C_VIEW],2
 jne .preview_end
 call manual_preview_end
.preview_end:
 mov [es:bx+0x18],ax
 mov [es:bx+0x1a],dx
 popf
 call chop_native_preview
 mov ax,0xa2ae
 mov es,ax
 mov bx,[bp+DESC]
 pop dx
 pop ax
 pushf
 cli
 mov [es:bx+0x18],ax
 mov [es:bx+0x1a],dx
 popf
 pop dx
 pop ax
 pushf
 cli
 mov [es:bx+0x14],ax
 mov [es:bx+0x16],dx
 popf
 pop ax
 mov [es:bx+0x12],al
 jmp .started
.lazy:

 mov ax,0xa2ae
 mov es,ax
 mov bx,[bp+DESC]
 xor ax,ax
 mov al,[es:bx+0x12]
 mov [bp+C_SAVED_TUNE],ax
 call chop_effective_tune
 mov [es:bx+0x12],al
 mov word [bp+PLAY_VOICE],0xffff
 call 0xcfc6:0x0d93
 call chop_native_preview
 mov ax,0xa2ae
 mov es,ax
 mov bx,[bp+DESC]
 mov ax,[bp+C_SAVED_TUNE]
 mov [es:bx+0x12],al
 mov word [bp+C_PARTS],1
 mov word [bp+C_SELECTED],0
 call chop_partition
 mov word [bp+C_RUN],1
.started:
 mov word [bp+C_PREVIEW],1
 jmp chop_refresh
.busy:
 mov word [bp+C_MESSAGE],chop_stop_lazy-$$
 jmp chop_refresh
chop_native_preview:
 mov word [bp+PLAY_VOICE],0xffff
 mov ax,[bp+DESC]
 sub ax,0x4800
 xor dx,dx
 mov cx,36
 div cx
 push ax
 call 0xcfc6:0x0ce9
 add sp,2
 ret
chop_stop:
 SAVE
 cmp word [bp+C_PREVIEW],0
 je .done

 cmp byte [0xa7ae],0
 jne .clear
 test byte [0xa7af],0x3f
 jnz .clear
 call 0xcfc6:0x0d93
.clear:
 mov word [bp+C_PREVIEW],0
 mov word [bp+C_RUN],0
.done:
 RESTORE
 ret

chop_mark:
 SAVE
 cmp word [bp+C_PARTS],64
 jae .done
 call chop_position
 jc .done
 cmp dx,[bp+END+2]
 jb .before_end
 cmp ax,[bp+END]
 jae .done
.before_end:
 mov si,[bp+C_PARTS]
 dec si
 shl si,1
 shl si,1
 add si,bp
 cmp dx,[ss:si+C_BOUND+2]
 jb .done
 ja .insert
 cmp ax,[ss:si+C_BOUND]
 jbe .done
.insert:
 mov [ss:si+C_BOUND+4],ax
 mov [ss:si+C_BOUND+6],dx
 mov ax,[bp+END]
 mov dx,[bp+END+2]
 mov [ss:si+C_BOUND+8],ax
 mov [ss:si+C_BOUND+10],dx
 mov ax,[bp+C_PARTS]
 mov [bp+C_SELECTED],ax
 inc word [bp+C_PARTS]
.done:
 RESTORE
 ret
chop_poll:
 SAVE
 cmp word [bp+C_RUN],0
 je .done
 call chop_position
 jnc .done

 xor si,si
.owned:
 cmp byte [si+0xe599],0xff
 jne .done
 mov bx,si
 shl bx,1
 cmp word [bx+0xe450],0
 jne .done
 inc si
 cmp si,32
 jb .owned
 mov word [bp+C_RUN],0
 mov word [bp+C_PREVIEW],0
 call redraw
.done:
 RESTORE
 ret

rebuild_list:
 SAVE
 call rebuild_native_list
 call order_selected
 RESTORE
 ret
rebuild_native_list:
 SAVE
 xor ax,ax
 push ax
 push ss
 lea ax,[bp+POINTERS]
 push ax
 push ss
 lea ax,[bp+INDEX]
 push ax
 call 0xb99a:0x27f2
 add sp,10
 cmp ax,128
 jbe .count
 xor ax,ax
.count:
 mov [bp+COUNT],ax
 mov ax,[bp+DESC]
 sub ax,0x4800
 xor dx,dx
 mov cx,36
 div cx
 xor si,si
.find:
 cmp [ss:bp+si+INDEX],al
 je .found
 inc si
 cmp si,[bp+COUNT]
 jb .find
 xor si,si
.found:
 mov [bp+SELECT],si
 mov [0xe40a],si
 RESTORE
 ret

chop_redraw:
 cmp word [bp+C_MODE],3
 jne .ordinary
 cmp word [bp+C_VIEW],3
 jne .ordinary
 cmp word [bp+C_CONFIRM],0
 jne .ordinary
 call 0x7400:0x2b06
 ret
.ordinary:
 cmp word [bp+C_VIEW],1
 je chop_type_draw
 SAVE
 push word [bp+START]
 push word [bp+START+2]
 push word [bp+END]
 push word [bp+END+2]
 push word [bp+DIGITS]
 mov word [bp+DIGITS],0
 mov si,[bp+C_SELECTED]
 shl si,1
 shl si,1
 add si,bp
 mov ax,[ss:si+C_BOUND]
 mov dx,[ss:si+C_BOUND+2]
 mov [bp+START],ax
 mov [bp+START+2],dx
 mov ax,[ss:si+C_BOUND+4]
 mov dx,[ss:si+C_BOUND+6]
 mov [bp+END],ax
 mov [bp+END+2],dx
 cmp word [bp+C_MODE],3
 jne .draw
 cmp word [bp+C_VIEW],2
 jne .draw
 mov ax,[bp+M_POINT]
 mov dx,[bp+M_POINT+2]
 mov [bp+END],ax
 mov [bp+END+2],dx
.draw:
 call draw_frame
.restore:
 pop word [bp+DIGITS]
 pop word [bp+END+2]
 pop word [bp+END]
 pop word [bp+START+2]
 pop word [bp+START]

 mov si,1
.boundary:
 cmp si,[bp+C_PARTS]
 jae .controls
 cmp si,[bp+C_SELECTED]
 je .next_boundary
 mov ax,[bp+C_SELECTED]
 inc ax
 cmp si,ax
 je .next_boundary
 push si
 shl si,1
 shl si,1
 add si,bp
 mov ax,[ss:si+C_BOUND]
 mov dx,[ss:si+C_BOUND+2]
 pop si
 call coordinate
 mov dx,12
 mov cx,1
 mov di,1
.dot:
 call invert_rect
 add dx,3
 cmp dx,42
 jb .dot
.next_boundary:
 inc si
 jmp .boundary
 .controls:
 call chop_controls
 call flush
 RESTORE
 ret
chop_clear_bottom:
 SAVE
 mov ax,ss
 mov es,ax
 lea di,[bp+FRAME+1320]
 xor ax,ax
 mov cx,300
 rep stosw
 RESTORE
 ret
chop_small_number:
 push ax
 push cx
 push dx
 mov cx,10
 push dx
 xor dx,dx
 div cx
 mov cl,dl
 pop dx
 add al,'0'
 call character
 add bx,6
 mov al,cl
 add al,'0'
 call character
 add bx,6
 pop dx
 pop cx
 pop ax
 ret

chop_regions: db 'REGIONS',0
chop_bpm: db 'BPM',0
chop_lazy: db 'LAZY',0
chop_confirm_text: db 'CREATE ',0
chop_limit: db 'MAX 64 REGIONS / CHECK LENGTH',0
chop_stop_lazy: db 'STOP SEQUENCE FOR AUDITION',0
chop_copying: db 'COPYING... MAIN / F4 CANCEL',0
chop_div_values: db 4,8,16,32,12,24
chop_div_labels: dw chop_d4-$$,chop_d8-$$,chop_d16-$$,chop_d32-$$,chop_d8t-$$,chop_d16t-$$
chop_d4: db '1/4',0
chop_d8: db '1/8',0
chop_d16: db '1/16',0
chop_d32: db '1/32',0
chop_d8t: db '1/8T',0
chop_d16t: db '1/16T',0
