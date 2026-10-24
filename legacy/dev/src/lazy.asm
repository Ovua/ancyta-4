chop_more:
 mov word [bp+PAGE],14
 jmp redraw

lazy_reset:
 mov word [bp+SLVALID],0
 call stop_preview
 mov ax,[bp+ST]
 mov dx,[bp+ST+2]
 mov [bp+MARK],ax
 mov [bp+MARK+2],dx
 mov ax,[bp+EN]
 mov dx,[bp+EN+2]
 add ax,1
 adc dx,0
 mov [bp+MARK+4],ax
 mov [bp+MARK+6],dx
 mov word [bp+NMARK],1
 mov word [bp+SEL],1
 mov word [bp+CHOPERR],0
 ret
lazy_mode:
 call lazy_reset
 mov word [bp+TYPE],0
 mov word [bp+PAGE],15
 mov ax,1
 call 0xfbb0:384
 jmp redraw
lazy_back:
 call stop_preview
 xor ax,ax
 call 0xfbb0:384
 jmp choose_type
lazy_play:
 call 0xfbb0:432
 or ax,ax
 jz .start
 call stop_preview
 jmp redraw
.start:
 call lazy_reset
 push word [bp+SID]
 mov ax,1
 call 0xfbb0:400
 call 0xcfc6:0x0ce9
 add sp,2
 xor ax,ax
 call 0xfbb0:400
 jmp redraw
lazy_mark:
 cmp word [bp+NMARK],64
 jae wait_event
 call 0xfbb0:480
 jc wait_event
 sub ax,[bp+BASE]
 sbb dx,[bp+BASE+2]
 jc wait_event
 cmp dx,[bp+LEN+2]
 jb .left_plane
 ja .right_plane
 cmp ax,[bp+LEN]
 jb .left_plane
.right_plane:
 cmp word [bp+STEREO],0
 je wait_event
 sub ax,[bp+LEN]
 sbb dx,[bp+LEN+2]
.left_plane:
 mov si,[bp+NMARK]
 shl si,2
 cmp dx,[ss:bp+si+MARK-2]
 jb wait_event
 ja .after_start
 cmp ax,[ss:bp+si+MARK-4]
 jbe wait_event
.after_start:
 cmp dx,[bp+EN+2]
 ja wait_event
 jb .insert
 cmp ax,[bp+EN]
 jae wait_event
.insert:
 call 0xf080:0x480
 jc wait_event
 mov bx,[ss:bp+si+MARK]
 mov cx,[ss:bp+si+MARK+2]
 mov [ss:bp+si+MARK+4],bx
 mov [ss:bp+si+MARK+6],cx
 mov [ss:bp+si+MARK],ax
 mov [ss:bp+si+MARK+2],dx
 inc word [bp+NMARK]
 mov ax,[bp+NMARK]
 mov [bp+SEL],ax
 jmp redraw

lazy_pad:
 call 0xfbb0:432
 or ax,ax
 jnz lazy_mark
 jmp lazy_play.start
chop_numeric:
 cmp al,'1'
 je manual_mode
 cmp al,'2'
 je auto_chop
 cmp al,'3'
 je lazy_mode
 cmp al,'4'
 je bpm_mode
 cmp al,'5'
 je grid_chop
 jmp wait_event
msg_lazy_keys db 'BACK      PLAY/STP  MARK      REVIEW    ',0

draw_lazy_status:
 call draw_slice_header
 mov bx,3
 mov dx,45
 mov si,msg_lazy_tap
 call text
 ret
msg_lazy_tap db 'PAD: START / TAP TO CUT',0

musical_focus:
 mov ax,[bp+FOCUS]
 cmp ax,8
 jne .beats
 mov word [bp+FOCUS],12
 jmp redraw
.beats:
 cmp ax,12
 jne .bars
 mov word [bp+FOCUS],9
 jmp redraw
.bars:
 mov word [bp+FOCUS],8
 jmp redraw
