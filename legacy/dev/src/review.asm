open_review:
 cmp word [bp+CHOPERR],0
 jne redraw
 cmp word [bp+NMARK],0
 je redraw
 call stop_preview
 mov ax,1
 call 0xfbb0:384
 mov word [bp+PAGE],8
 jmp redraw
review_back:
 call stop_preview
 xor ax,ax
 call 0xfbb0:384
 jmp back_chop
review_edit:
 call stop_preview
 xor ax,ax
 call 0xfbb0:384
 mov word [bp+FOCUS],4
 jmp back_chop
review_assign:
 call stop_preview
 xor ax,ax
 call 0xfbb0:384
 jmp confirm_create
review_pad:
 xor ax,ax
 mov al,[0xd6ac]
 and ax,15
 inc ax
 cmp ax,[bp+NMARK]
 ja wait_event
 mov [bp+SEL],ax
 call stop_preview
 jmp play_key

draw_review:
 mov bx,3
 mov dx,2
 mov si,msg_review
 call text
 mov ax,[bp+SEL]
 xor dx,dx
 mov bx,150
 mov di,2
 call number
 mov bx,168
 mov dx,2
 mov al,'/'
 call character
 mov ax,[bp+NMARK]
 xor dx,dx
 mov bx,180
 call number
 mov dx,11
 call horizontal_rule
 call record_ptr
 mov si,bx
 mov bx,3
 mov dx,15
 mov cx,16
.name:
 mov al,[es:si]
 inc si
 call character
 add bx,6
 loop .name
 mov bx,3
 mov dx,26
 mov si,msg_review_start
 call text
 mov si,[bp+SEL]
 shl si,2
 mov ax,[ss:bp+si+MARK-4]
 mov dx,[ss:bp+si+MARK-2]
 mov bx,42
 mov di,26
 call number
 mov bx,123
 mov dx,26
 mov si,msg_review_end
 call text
 mov si,[bp+SEL]
 shl si,2
 mov ax,[ss:bp+si+MARK]
 mov dx,[ss:bp+si+MARK+2]
 sub ax,1
 sbb dx,0
 mov bx,150
 call number
 mov bx,3
 mov dx,36
 mov si,msg_review_len
 call text
 mov si,[bp+SEL]
 shl si,2
 mov ax,[ss:bp+si+MARK]
 mov dx,[ss:bp+si+MARK+2]
 sub ax,[ss:bp+si+MARK-4]
 sbb dx,[ss:bp+si+MARK-2]
 mov bx,42
 mov di,36
 call number
 mov bx,3
 mov dx,46
 mov si,msg_review_pad
 call text
 mov si,msg_review_keys
 call softkeys
 ret
msg_review db 'CHOP REVIEW',0
msg_review_start db 'START:',0
msg_review_end db 'END:',0
msg_review_len db 'LEN:',0
msg_review_pad db 'PADS: PREVIEW REGIONS / NO NEW SOUNDS',0
msg_review_keys db 'BACK      EDIT      PLAY/STP  ASSIGN    ',0
