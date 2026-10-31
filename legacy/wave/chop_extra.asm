clear_frame:
 SAVE
 mov ax,ss
 mov es,ax
 lea di,[bp+FRAME]
 xor ax,ax
 mov cx,960
 rep stosw
 RESTORE
 ret

softkeys:
 SAVE
 xor bx,bx
.next:
 mov dx,55
 mov cx,60
 mov di,9
 call outline
 add bx,4
 mov dx,56
 push bx
 push si
 call text
 pop si
 pop bx
.scan:
 cmp byte [cs:si],0
 je .end
 inc si
 jmp .scan
.end:
 inc si
 add bx,56
 cmp bx,240
 jb .next
 RESTORE
 ret

chop_types:
 call chop_stop
 mov word [bp+C_VIEW],1
 mov word [bp+DIGITS],0
 jmp chop_refresh
chop_type_key:
 cmp al,'M'
 je chop_main
 cmp al,0x75
 je chop_back
 cmp al,0x7a
 je input_wait
 cmp al,'1'
 jb .keys
 cmp al,'5'
 ja .keys
 sub al,'1'
 xor ah,ah
 mov bx,ax
 mov al,[cs:bx+type_modes-$$]
 mov [bp+C_MODE],ax
 jmp chop_type_choose
.keys:
 cmp al,13
 je chop_type_choose
 cmp al,0x78
 je chop_type_choose
 cmp al,'!'
 je .next
 cmp al,'>'
 je .next
 cmp al,'+'
 je .next
 cmp al,0x1c
 je .next
 cmp al,0xf1
 je .next
 cmp al,'^'
 je .prev
 cmp al,'<'
 je .prev
 cmp al,'-'
 je .prev
 cmp al,0x1d
 je .prev
 cmp al,0xf2
 je .prev
 jmp input_wait
.next:
 mov si,1
 jmp .move
.prev:
 mov si,-1
.move:
 xor bx,bx
.find:
 mov al,[cs:bx+type_modes-$$]
 xor ah,ah
 cmp ax,[bp+C_MODE]
 je .found
 inc bx
 cmp bx,5
 jb .find
 xor bx,bx
.found:
 add bx,si
 cmp bx,5
 jb .set
 xor bx,bx
 cmp si,0
 jg .set
 mov bx,4
.set:
 mov al,[cs:bx+type_modes-$$]
 xor ah,ah
 mov [bp+C_MODE],ax
 jmp chop_refresh
chop_type_choose:
 cmp word [bp+COUNT],0
 je input_wait
 cmp word [bp+STATUS],0
 jne input_wait
 mov word [bp+C_REDETECT],0
 mov word [bp+C_TARGET],0
 mov word [bp+C_GAP],20
 mov word [bp+C_VIEW],0
 mov word [bp+C_FIELD],1
 mov word [bp+C_SELECTED],0
 mov word [bp+C_PARTS],16
 cmp word [bp+C_MODE],1
 jne .keep_params
 mov word [bp+C_BARS],1
 mov word [bp+C_FIELD],7
 mov word [bp+C_BEATS],4
 mov word [bp+C_DIV],2
.keep_params:
 mov word [bp+C_MESSAGE],0
 mov word [bp+DIGITS],0
 cmp word [bp+C_MODE],2
 jne .non_lazy
 mov word [bp+C_VIEW],4
.non_lazy:
 cmp word [bp+C_MODE],2
 jb .partition
 mov word [bp+C_PARTS],1
 mov word [bp+C_FIELD],5
 cmp word [bp+C_MODE],4
 jne .partition
 mov word [bp+C_FIELD],1
.partition:
 call chop_partition
 or ax,ax
 jz .valid
 mov word [bp+C_PARTS],1
 call chop_partition
.valid:
 cmp word [bp+C_MODE],3
 jne .not_manual
 call manual_select_point
 jmp chop_edit
.not_manual:
 cmp word [bp+C_MODE],4
 jne chop_refresh
 call chop_detect
 jmp chop_refresh
chop_type_draw:
 SAVE
 call clear_frame
 mov bx,2
 mov dx,1
 mov si,type_title-$$
 call text
 xor di,di
.row:
 mov bx,4
 mov dx,di
 shl dx,1
 shl dx,1
 shl dx,1
 add dx,di
 add dx,10
 mov si,di
 shl si,1
 mov si,[cs:si+type_labels-$$]
 call text
 mov si,di
 mov al,[cs:si+type_modes-$$]
 xor ah,ah
 cmp ax,[bp+C_MODE]
 jne .next
 push di
 mov bx,1
 dec dx
 mov cx,237
 mov di,9
 call outline
 pop di
.next:
 inc di
 cmp di,5
 jb .row
 mov si,type_footer-$$
 call softkeys
 call flush
 RESTORE
 ret

chop_review:
 call chop_stop
 mov word [bp+C_VIEW],0
 mov word [bp+C_FIELD],5
 mov word [bp+DIGITS],0
 mov word [bp+ZOOM_MODE],0
 mov word [bp+ZOOM],0
 mov word [bp+VIEW_START],0
 mov word [bp+VIEW_START+2],0
 mov ax,[bp+LENGTH]
 mov dx,[bp+LENGTH+2]
 mov [bp+VIEW_LENGTH],ax
 mov [bp+VIEW_LENGTH+2],dx
 call view_changed
 jmp chop_refresh
chop_edit:
 cmp word [bp+C_VIEW],4
 jne .edge
 cmp word [bp+C_RUN],0
 jne .mark
 jmp chop_play
.mark:
 call chop_mark
 jmp chop_refresh
.edge:
 cmp word [bp+C_REDETECT],0
 jne chop_refresh
 mov word [bp+C_MESSAGE],0
 call chop_stop
 mov word [bp+C_VIEW],2
 mov word [bp+C_EDGE],1
 mov word [bp+FIELD],2
 mov word [bp+GROUP],2
 mov word [bp+DIGITS],0
 mov word [bp+ZOOM_MODE],0
 call edge_fit_view
 jmp chop_refresh
chop_assign:
 mov word [bp+C_ASSIGN_ONE],0
 cmp word [bp+C_REDETECT],0
 jne chop_refresh
 cmp word [bp+C_VIEW],4
 jne .regular
 call chop_stop
 mov word [bp+C_VIEW],0
.regular:
 cmp word [bp+C_VIEW],3
 je chop_third
 mov word [bp+C_MESSAGE],0
 mov word [bp+DIGITS],0
 mov word [bp+C_VIEW],3
 mov word [bp+C_FIELD],4
 jmp chop_refresh
chop_pad:
 cmp word [bp+C_VIEW],4
 jne .select
 cmp word [bp+C_RUN],0
 je chop_play
 call chop_mark
 jmp chop_refresh
.select:
 cmp al,0x80
 jb .legacy
 cmp al,0xbf
 ja .legacy
 and ax,63
 jmp .selected
.legacy:
 xor ax,ax
 mov al,[0xd6ac]
 and ax,15
 xor dx,dx
 mov dl,[0xd6a2]
 and dx,48

 mov cx,[bp+C_PARTS]
 add cx,15
 and cx,0xfff0
 cmp dx,cx
 jae input_wait
 add ax,dx
.selected:
 cmp ax,[bp+C_PARTS]
 jae input_wait
 push ax
 cmp word [bp+C_VIEW],2
 jne .selection_ready
 call edge_commit_pending
.selection_ready:
 pop ax
 mov word [bp+DIGITS],0
 mov [bp+C_SELECTED],ax
 call chop_stop
 cmp word [bp+C_VIEW],2
 jne .play
 cmp word [bp+C_MODE],3
 jne .fit
 call manual_select_point
.fit:
 call edge_fit_view
.play:
 jmp chop_play

chop_edge_pointer:
 cmp word [bp+C_MODE],3
 jne .boundary
 cmp word [bp+FIELD],2
 jne .boundary
 lea bx,[bp+M_POINT]
 ret
.boundary:
 mov bx,[bp+C_SELECTED]
 add bx,[bp+C_EDGE]
 mov [bp+C_CUT],bx
 shl bx,1
 shl bx,1
 add bx,bp
 add bx,C_BOUND
 ret
chop_edge_key:
 cmp al,'M'
 je chop_main
 cmp al,0x75
 je chop_edge_back
 cmp al,'h'
 je input_wait
 cmp al,'H'
 je .help
 cmp al,'D'
 je chop_pad
 cmp al,'N'
 je input_wait
 cmp al,'P'
 je input_wait
 cmp al,0x78
 je .first
 cmp al,0x79
 je .second
 cmp al,0x7a
 je .third
 cmp al,'.'
 je .split
 cmp al,13
 je .enter
 cmp al,'^'
 je edge_previous
 cmp al,'!'
 je edge_next
 cmp al,'<'
 je .left
 cmp al,'>'
 je .right
 cmp al,0xf1
 je .plus
 cmp al,0xf2
 je .minus
 cmp al,'+'
 je .keyplus
 cmp al,0x1c
 je .keyplus
 cmp al,'-'
 je .keyminus
 cmp al,0x1d
 je .keyminus
 cmp al,'0'
 jb input_wait
 cmp al,'9'
 ja input_wait
 cmp word [bp+FIELD],3
 je digit
 cmp word [bp+DIGITS],3
 jae input_wait
 sub al,'0'
 xor ah,ah
 mov si,ax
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

 call chop_edge_pointer
 push word [bp+START]
 push word [bp+START+2]
 push word [bp+FIELD]
 mov ax,[ss:bx]
 mov dx,[ss:bx+2]
 mov [bp+START],ax
 mov [bp+START+2],dx
 mov word [bp+FIELD],1
 call compose_number
 pop word [bp+FIELD]
 pop word [bp+START+2]
 pop word [bp+START]
 jmp chop_edge_store
.enter:
 cmp word [bp+FIELD],3
 jne .trim_enter
 call pitch_commit
 jmp chop_refresh
.trim_enter:
 cmp word [bp+DIGITS],0
 je chop_play
 mov word [bp+DIGITS],0
 jmp chop_refresh
.help:
 xor word [bp+ZOOM_MODE],1
 cmp word [bp+ZOOM_MODE],0
 jne .help_done
 call zoom_reset
.help_done:
 jmp chop_refresh
.first:
 cmp word [bp+C_MODE],3
 je manual_add_cut
 jmp .start
.second:
 cmp word [bp+C_MODE],3
 je chop_play
 jmp .end
.third:
 cmp word [bp+C_MODE],3
 jne chop_play
 call edge_commit_pending
 jmp chop_assign
.split:
 cmp word [bp+C_MODE],3
 je manual_add_cut
 jmp chop_split
.start:
 call edge_commit_pending
 mov word [bp+FIELD],1
 jmp edge_field
.end:
 call edge_commit_pending
 mov word [bp+FIELD],2
 jmp edge_field
.left:
 jmp edge_left
.right:
 jmp edge_right
.keyplus:
 mov si,1
 cmp word [bp+ZOOM_MODE],0
 jne chop_edge_zoom
 jmp .adjust
.keyminus:
 mov si,-1
 cmp word [bp+ZOOM_MODE],0
 jne chop_edge_zoom
 jmp .adjust
.plus:
 mov si,1
 jmp .adjust
.minus:
 mov si,-1
.adjust:
 cmp word [bp+FIELD],3
 je pitch_adjust
 mov word [bp+DIGITS],0
 mov ax,[0xd69a]
 or ax,ax
 jnz .delta
 inc ax
.delta:
 cmp ax,1024
 jbe .bounded
 mov ax,1024
.bounded:
 call wheel_delta
 mov cx,ax
 mov di,dx
 call chop_edge_pointer
 mov ax,[ss:bx]
 mov dx,[ss:bx+2]
 cmp si,0
 jl .sub
 add ax,cx
 adc dx,di
 jmp chop_edge_store
.sub:
 sub ax,cx
 sbb dx,di
 jnc chop_edge_store
 xor ax,ax
 xor dx,dx
 jmp chop_edge_store

manual_add_cut:
 call chop_stop
 call edge_commit_pending
 jmp manual_cut_at_point
chop_edge_back:
 cmp word [bp+C_MODE],3
 je chop_types
 jmp chop_review
chop_edge_store:
 cmp word [bp+C_MODE],3
 jne .boundary
 cmp word [bp+FIELD],2
 je manual_point_store
.boundary:
 call chop_edge_pointer
 push ax
 push dx
 xor ax,ax
 xor dx,dx
 cmp word [bp+C_CUT],0
 je .minimum
 mov ax,[ss:bx-4]
 mov dx,[ss:bx-2]
 add ax,1
 adc dx,0
.minimum:
 mov cx,ax
 mov di,dx
 pop dx
 pop ax
 cmp dx,di
 jb .low
 ja .upper
 cmp ax,cx
 jae .upper
.low:
 mov ax,cx
 mov dx,di
.upper:
 mov cx,[bp+LENGTH]
 mov di,[bp+LENGTH+2]
 mov si,[bp+C_CUT]
 cmp si,[bp+C_PARTS]
 jae .maximum
 mov cx,[ss:bx+4]
 mov di,[ss:bx+6]
 sub cx,1
 sbb di,0
.maximum:
 cmp dx,di
 jb .store
 ja .high
 cmp ax,cx
 jbe .store
.high:
 mov ax,cx
 mov dx,di
.store:
 mov [ss:bx],ax
 mov [ss:bx+2],dx
 cmp word [bp+C_MODE],3
 jne .follow
 mov ax,[bp+M_POINT]
 mov dx,[bp+M_POINT+2]
 call manual_clamp_point
.follow:
 mov word [bp+C_MESSAGE],0
 call edge_follow_boundary
 jmp chop_refresh
chop_edge_center:
 SAVE
 call chop_edge_pointer
 push word [bp+START]
 push word [bp+START+2]
 push word [bp+FIELD]
 mov ax,[ss:bx]
 mov dx,[ss:bx+2]
 mov [bp+START],ax
 mov [bp+START+2],dx
 mov word [bp+FIELD],1
 call center_view
 pop word [bp+FIELD]
 pop word [bp+START+2]
 pop word [bp+START]
 call view_changed
.done:
 RESTORE
 ret
chop_edge_zoom:
 mov ax,[bp+ZOOM]
 add ax,si
 cmp ax,8
 ja input_wait
 mov [bp+ZOOM],ax
 mov cx,ax
 call edge_region_range
 jcxz .set
.halve:
 add ax,1
 adc dx,0
 shr dx,1
 rcr ax,1
 loop .halve
.set:
 mov [bp+VIEW_LENGTH],ax
 mov [bp+VIEW_LENGTH+2],dx

 cmp word [bp+ZOOM],0
 jne .center
 call edge_fit_view
 jmp chop_refresh
.center:
 call chop_edge_center
 jmp chop_refresh

chop_split:
 cmp word [bp+C_EDGE],0
 je chop_join
 cmp word [bp+C_PARTS],64
 jae input_wait
 mov si,[bp+C_SELECTED]
 shl si,1
 shl si,1
 add si,bp
 add si,C_BOUND
 mov ax,[ss:si+4]
 mov dx,[ss:si+6]
 sub ax,[ss:si]
 sbb dx,[ss:si+2]
 or dx,dx
 jnz .valid
 cmp ax,2
 jb input_wait
.valid:
 shr dx,1
 rcr ax,1
 add ax,[ss:si]
 adc dx,[ss:si+2]
chop_insert_cut:
 mov di,[bp+C_PARTS]
 shl di,1
 shl di,1
 add di,bp
 add di,C_BOUND
 add si,4
.shift:
 mov cx,[ss:di]
 mov [ss:di+4],cx
 mov cx,[ss:di+2]
 mov [ss:di+6],cx
 cmp di,si
 je .insert
 sub di,4
 jmp .shift
.insert:
 mov [ss:si],ax
 mov [ss:si+2],dx
 inc word [bp+C_PARTS]
 cmp word [bp+C_MODE],3
 jne .done

 mov word [bp+FIELD],2
 mov word [bp+C_EDGE],1
 mov word [bp+DIGITS],0
 mov word [bp+C_MESSAGE],0
 mov word [bp+ZOOM_MODE],0
 call edge_fit_view
.done:
 jmp chop_refresh

chop_join:
 mov si,[bp+C_SELECTED]
 or si,si
 jz input_wait
 mov cx,[bp+C_PARTS]
 sub cx,si
 shl si,1
 shl si,1
 add si,bp
 add si,C_BOUND
.shift:
 mov ax,[ss:si+4]
 mov dx,[ss:si+6]
 mov [ss:si],ax
 mov [ss:si+2],dx
 add si,4
 loop .shift
 dec word [bp+C_PARTS]
 dec word [bp+C_SELECTED]
 jmp chop_refresh

chop_detect:
 SAVE
 cmp word [bp+PENDING],0
 jne .defer
 mov word [bp+C_REDETECT],0
 call transient_gap_frames
 mov word [bp+C_PARTS],1
 call chop_partition
 xor si,si
 xor di,di
 xor bx,bx
.column:
 mov ax,si
 shl ax,1
 push bx
 mov bx,ax
 add bx,bp
 mov al,[ss:bx+PEAKS+1]
 sub al,[ss:bx+PEAKS]
 xor ah,ah
 pop bx
 mov cx,ax
 sub ax,di
 mov di,cx
 cmp ax,[bp+C_SENSE]
 jl .next
 cmp si,bx
 jb .next
 cmp word [bp+C_PARTS],64
 jae .done
 push bx
 push si
 mov ax,[bp+LENGTH]
 mov dx,[bp+LENGTH+2]
 mov cx,236
 call divide32

 push dx
 mov cx,si
 mov dx,di
 mul cx
 mov bx,dx
 push ax
 mov ax,di
 mul cx
 add bx,ax
 pop ax
 mov di,bx
 mov bx,ax
 pop ax
 mul cx
 mov cx,236
 div cx
 add ax,bx
 mov dx,di
 adc dx,0
 pop si
 pop bx
 push di
 mov di,[bp+C_PARTS]
 shl di,1
 shl di,1
 add di,bp
 add di,C_BOUND
 cmp dx,[ss:di-2]
 jb .skip
 ja .end
 cmp ax,[ss:di-4]
 jbe .skip
.end:
 cmp dx,[bp+END+2]
 jb .insert
 ja .skip
 cmp ax,[bp+END]
 jae .skip
.insert:
 push bx
 push ax
 push dx
 sub ax,[ss:di-4]
 sbb dx,[ss:di-2]
 cmp dx,[bp+C_MINFRAMES+2]
 jb .gap_reject
 ja .end_gap
 cmp ax,[bp+C_MINFRAMES]
 jb .gap_reject
.end_gap:
 pop dx
 pop ax
 push ax
 push dx
 mov cx,[bp+END]
 mov bx,[bp+END+2]
 sub cx,ax
 sbb bx,dx
 cmp bx,[bp+C_MINFRAMES+2]
 jb .gap_reject
 ja .gap_ok
 cmp cx,[bp+C_MINFRAMES]
 jb .gap_reject
.gap_ok:
 pop dx
 pop ax
 pop bx
 jmp .gap_insert
.gap_reject:
 pop dx
 pop ax
 pop bx
 jmp .skip
.gap_insert:
 mov [ss:di],ax
 mov [ss:di+2],dx
 mov ax,[bp+END]
 mov dx,[bp+END+2]
 mov [ss:di+4],ax
 mov [ss:di+6],dx
 inc word [bp+C_PARTS]
 mov bx,si
 inc bx
.skip:
 pop di

 push bx
 mov bx,si
 shl bx,1
 add bx,bp
 mov al,[ss:bx+PEAKS+1]
 sub al,[ss:bx+PEAKS]
 xor ah,ah
 mov di,ax
 pop bx
.next:
 inc si
 cmp si,236
 jb .column
.done:
 call transient_count_fit
 RESTORE
 ret
.defer:
 mov word [bp+C_REDETECT],1
 mov word [bp+C_MESSAGE],transient_wait15-$$
 RESTORE
 ret

chop_wave_ready:
 cmp word [bp+PAGE],1
 jne .done
 cmp word [bp+C_MODE],4
 jne .done
 cmp word [bp+C_REDETECT],1
 jne .done
 cmp word [bp+C_VIEW],0
 jne .done
 cmp word [bp+PENDING],0
 jne .done
 jmp chop_detect
.done:
 ret
transient_wait15: db 'WAIT FOR WAVE / STOP PLAYBACK',0

chop_controls:
 SAVE

 cmp word [bp+C_VIEW],2
 je .edge
 mov ax,ss
 mov es,ax
 lea di,[bp+FRAME]
 xor ax,ax
 mov cx,135
 rep stosw
 call chop_clear_bottom
 mov bx,2
 mov dx,1
 mov ax,0xa2ae
 mov es,ax
 mov si,[bp+DESC]
 mov cx,16
.name:
 mov al,[es:si]
 or al,al
 jz .name_done
 call character
 inc si
 add bx,6
 loop .name
.name_done:
 mov bx,114
 mov si,chop_slice-$$
 call text
 mov ax,[bp+C_SELECTED]
 inc ax
 call chop_small_number
 mov al,'/'
 call character
 add bx,6
 mov ax,[bp+C_PARTS]
 call chop_small_number
 cmp word [bp+C_MODE],4
 jne .regular_duration
 call transient_gap_draw
 jmp .duration_done
.regular_duration:
 call chop_duration
.duration_done:
 cmp word [bp+C_MODE],4
 jne .not_transient_controls
 call transient_controls
 mov dx,46
 jmp .pitch
.not_transient_controls:
 cmp word [bp+C_MODE],1
 je .bpm_fields
 mov bx,2
 mov dx,46
 mov si,chop_slices-$$
 mov ax,[bp+C_PARTS]
 cmp word [bp+C_MODE],4
 jne .not_transient
 mov si,chop_sense-$$
 mov ax,[bp+C_SENSE]
.not_transient:
 cmp word [bp+C_MODE],1
 jne .parts
 mov si,chop_beats-$$
 mov ax,[bp+C_BEATS]
.parts:
 call text
 call chop_small_number
 cmp word [bp+C_MODE],1
 jne .pitch
 mov bx,72
 mov si,chop_div-$$
 call text
 mov si,[bp+C_DIV]
 shl si,1
 mov si,[cs:si+chop_div_labels-$$]
 call text
 jmp .pitch
.bpm_fields:
 mov bx,2
 mov dx,46
 mov si,bars_label-$$
 call text
 mov ax,[bp+C_BARS]
 call chop_small_number
 mov bx,50
 mov si,chop_beats-$$
 call text
 mov ax,[bp+C_BEATS]
 call chop_small_number
 mov bx,108
 mov si,chop_div-$$
 call text
 mov si,[bp+C_DIV]
 shl si,1
 mov si,[cs:si+chop_div_labels-$$]
 call text
.pitch:
 cmp word [bp+C_MODE],3
 jne .pitch_label
 mov bx,64
 mov dx,46
 mov si,manual_split_hint-$$
 call text
.pitch_label:
 mov bx,150
 cmp word [bp+C_MODE],1
 jne .pitch_pos
 mov bx,170
.pitch_pos:
 mov si,chop_pitch-$$
 call text
 mov ax,[bp+C_TUNE]
 call chop_pitch_number
 mov si,review_footer-$$
 cmp word [bp+C_VIEW],4
 jne .footer
 mov si,lazy_footer-$$
.footer:
 call softkeys

 cmp word [bp+C_FIELD],8
 jne .other_boxes
 mov bx,179
 xor dx,dx
 mov cx,38
 mov di,9
 call outline
 jmp .assign
.other_boxes:
 cmp word [bp+C_MODE],4
 jne .regular_boxes
 cmp word [bp+C_FIELD],1
 jne .sense_box
 mov bx,31
 mov cx,26
 jmp .transient_box
.sense_box:
 cmp word [bp+C_FIELD],2
 jne .regular_boxes
 mov bx,107
 mov cx,14
.transient_box:
 mov dx,44
 mov di,11
 call outline
 jmp .assign
.regular_boxes:
 cmp word [bp+C_MODE],1
 je .bpm_boxes
 mov bx,43
 mov cx,14
 mov dx,44
 mov di,11
 cmp word [bp+C_FIELD],1
 je .box
 mov bx,95
 mov cx,38
 cmp word [bp+C_FIELD],2
 je .box
 mov bx,113
 mov dx,0
 mov cx,13
 mov di,9
 cmp word [bp+C_FIELD],5
 je .box
 mov bx,185
 mov ax,[bp+C_TUNE]
 call pitch_box_width
 mov dx,44
 mov di,11
 cmp word [bp+C_FIELD],6
 jne .assign
.box:
 call outline
.assign:
 cmp word [bp+C_VIEW],3
 jne .message
 call chop_clear_bottom
 mov bx,2
 mov dx,46
 mov si,assign_label-$$
 call text
 mov ax,[bp+C_BANK]
 add al,'A'
 call character
 add bx,8
 mov ax,[bp+C_PAD]
 inc ax
 call chop_small_number
 mov si,assign_footer-$$
 call softkeys
 mov bx,57
 mov cx,14
.assign_box:
 mov dx,44
 mov di,11
 call outline
 jmp .message
.bpm_boxes:
 mov bx,31
 mov cx,14
 mov dx,44
 mov di,11
 cmp word [bp+C_FIELD],7
 je .bpm_box
 mov bx,91
 cmp word [bp+C_FIELD],1
 je .bpm_box
 mov bx,131
 mov cx,26
 cmp word [bp+C_FIELD],2
 je .bpm_box
 mov bx,113
 mov cx,13
 xor dx,dx
 mov di,9
 cmp word [bp+C_FIELD],5
 je .bpm_box
 mov bx,205
 mov ax,[bp+C_TUNE]
 call pitch_box_width
 mov dx,44
 mov di,11
.bpm_box:
 call outline
 jmp .assign
.edge:
 mov si,edge_footer-$$
 cmp word [bp+C_MODE],3
 jne .edge_mode_ready
 call manual_header
 mov si,manual_footer-$$
 jmp .edge_keys
.edge_mode_ready:
 cmp word [bp+C_EDGE],0
 jne .edge_keys
 mov si,join_footer-$$
.edge_keys:

 mov ax,ss
 mov es,ax
 lea di,[bp+FRAME+1650]
 xor ax,ax
 mov cx,135
 rep stosw
 call softkeys
.message:
 cmp word [bp+C_MODE],3
 jne .ordinary_message
 cmp word [bp+C_VIEW],2
 je .done
.ordinary_message:
 cmp word [bp+C_CONFIRM],0
 jne .confirm
 cmp word [bp+C_MESSAGE],0
 je .done
 call chop_clear_bottom
 mov bx,2
 mov dx,46
 mov si,[bp+C_MESSAGE]
 call text
 mov si,review_footer-$$
 call softkeys
 jmp .done
.confirm:
 call chop_clear_bottom
 mov bx,2
 mov dx,46
 mov si,chop_confirm_text-$$
 call text
 call 0x7400:0x2b09
 call chop_small_number
 mov si,confirm_pads-$$
 call text
 mov si,confirm_footer-$$
 call softkeys
.done:
 RESTORE
 ret
chop_pitch_number:
 jmp pitch_display

manual_header:
 SAVE
 mov ax,ss
 mov es,ax
 lea di,[bp+FRAME]
 xor ax,ax
 mov cx,135
 rep stosw
 xor bx,bx
 mov dx,1
 cmp word [bp+C_MESSAGE],0
 je .source
 mov si,[bp+C_MESSAGE]
 call text
 jmp .mode
.source:
 mov ax,0xa2ae
 mov es,ax
 mov si,[bp+DESC]
 mov cx,16
.name:
 mov al,[es:si]
 or al,al
 jz .mode
 call character
 inc si
 add bx,6
 loop .name
.mode:
 mov bx,98
 mov si,chop_manual-$$
 call text
 mov bx,140
 mov ax,[bp+C_SELECTED]
 inc ax
 call chop_small_number
 mov al,'/'
 call character
 add bx,6
 mov ax,[bp+C_PARTS]
 call chop_small_number
 mov bx,182
 mov si,help_zoom_label-$$
 cmp word [bp+ZOOM_MODE],0
 je .hint
 mov si,active_zoom_label-$$
.hint:
 call text
 cmp word [bp+ZOOM_MODE],0
 je .done
 mov si,[bp+ZOOM]
 shl si,1
 shl si,1
 add si,zoom_values-$$
 call text
.done:
 RESTORE
 ret

type_modes: db 3,4,2,1,0
type_labels: dw type_manual-$$,type_auto-$$,type_lazy-$$,type_bpm-$$,type_regions-$$
type_title: db 'CHOP - SELECT TYPE',0
type_manual: db '1 MANUAL',0
type_auto: db '2 TRANSIENT',0
type_lazy: db '3 LAZY CHOP',0
type_bpm: db '4 BPM / MUSICAL DIVISION',0
type_regions: db '5 REGIONS / EQUAL PARTS',0
type_footer: db 'SELECT',0,'',0,'',0,'BACK',0
review_footer: db 'ASSIGN',0,'EDIT',0,'PLAY/STP',0,'BACK',0
lazy_footer: db 'ASSIGN',0,'PLAY/MARK',0,'EDIT',0,'BACK',0
edge_footer: db 'START',0,'END',0,'PLAY/STP',0,'BACK',0
manual_footer: db 'ADD CUT',0,'PLAY/STP',0,'ASSIGN',0,'BACK',0
assign_footer: db 'TYPE',0,'EDIT',0,'CREATE',0,'BACK',0
confirm_footer: db 'YES',0,'',0,'',0,'NO',0
assign_label: db 'TO PAD: ',0
confirm_pads: db ' / REPLACE PADS?',0
chop_slice: db '',0
chop_slices: db 'SLICES:',0
chop_beats: db 'BEATS: ',0
chop_div: db 'DIV:',0
manual_split_hint: db '.:SPLIT',0
chop_pitch: db 'PITCH:',0
chop_manual: db 'MANUAL',0
chop_transient: db 'TRANSIENT',0

join_footer: db 'START',0,'END',0,'PLAY/STP',0,'BACK',0
chop_sense: db 'SENSE: ',0

chop_enter:
 cmp word [bp+DIGITS],0
 je chop_play
 mov word [bp+DIGITS],0
 jmp chop_refresh

chop_fourth:
 cmp word [bp+C_VIEW],0
 je chop_types
 cmp word [bp+C_VIEW],4
 je chop_types
 jmp chop_back
chop_third_key:
 cmp word [bp+C_VIEW],4
 jne .normal
 call chop_stop
 mov word [bp+C_VIEW],0
 jmp chop_edit
.normal:
 cmp word [bp+C_VIEW],0
 je chop_play
 jmp chop_assign

bars_label: db "BARS:",0

chop_first_key:
 cmp word [bp+C_VIEW],4
 je chop_assign
 cmp word [bp+C_VIEW],0
 je chop_assign
 jmp chop_types
zoom_reset:
 cmp word [bp+PAGE],1
 jne .normal
 cmp word [bp+C_VIEW],2
 je edge_fit_view
.normal:
 SAVE
 mov word [bp+ZOOM],0
 mov word [bp+VIEW_START],0
 mov word [bp+VIEW_START+2],0
 mov ax,[bp+LENGTH]
 mov dx,[bp+LENGTH+2]
 mov [bp+VIEW_LENGTH],ax
 mov [bp+VIEW_LENGTH+2],dx
 cmp word [bp+STATUS],0
 jne .done
 call view_changed
.done:
 RESTORE
 ret
