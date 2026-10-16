chop_more:
 mov word [bp+PAGE],14
 jmp redraw

lazy_reset:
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
 push word [bp+SID]
 mov ax,1
 call 0xfbb0:400
 call 0xcfc6:0x0ce9
 add sp,2
 xor ax,ax
 call 0xfbb0:400
 jmp redraw
lazy_mark:
 cmp word [bp+NMARK],16
 jae wait_event
 call 0xfbb0:448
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
draw_lazy:
 mov bx,3
 mov dx,2
 mov si,msg_more_title
 cmp word [bp+PAGE],14
 je .title
 mov si,msg_lazy_title
.title:
 call text
 mov dx,11
 call horizontal_rule
 mov dx,16
 mov si,msg_more_bpm
 cmp word [bp+PAGE],14
 je .first
 mov si,msg_lazy_play
.first:
 call text
 mov dx,27
 mov si,msg_more_lazy
 cmp word [bp+PAGE],14
 je .second
 mov si,msg_lazy_mark
.second:
 call text
 mov dx,39
 mov si,msg_lazy_count
 cmp word [bp+PAGE],15
 jne .footer
 call text
 mov ax,[bp+NMARK]
 xor dx,dx
 mov bx,66
 mov di,39
 call number
 mov bx,96
 mov dx,39
 mov si,msg_lazy_limit
 call text
.footer:
 mov si,msg_more_keys
 cmp word [bp+PAGE],14
 je .keys
 mov si,msg_lazy_keys
.keys:
 call softkeys
 ret
msg_more_title db 'CHOP / MORE MODES',0
msg_more_bpm db 'F1 BPM / TEMPO AND BEAT DIVISION',0
msg_more_lazy db 'F2 LAZY / TAP CUTS WHILE LISTENING',0
msg_more_keys db 'BPM       LAZY                BACK      ',0
msg_lazy_title db 'LAZY CHOP / PADS ADD CUTS',0
msg_lazy_play db 'F2 PLAY / STOP THE SOURCE',0
msg_lazy_mark db 'TAP PAD OR F3 AT EACH CUT',0
msg_lazy_count db 'REGIONS:',0
msg_lazy_limit db '/ 16  THEN REVIEW',0
msg_lazy_keys db 'BACK      PLAY/STP  MARK      REVIEW    ',0
