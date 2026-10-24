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
 xor dx,dx
 mov dl,[0xd6a2]
 add ax,dx
 inc ax
 cmp ax,[bp+NMARK]
 ja wait_event
 mov [bp+SEL],ax
 call stop_preview
 jmp play_key

draw_review:
 call draw_slice_header
 mov bx,3
 mov dx,45
 mov si,msg_review_pad
 call text
 mov si,msg_review_keys
 call softkeys
 ret

draw_slice_header:
 mov bx,120
 mov dx,2
 mov si,msg_review
 call text
 mov ax,[bp+SEL]
 xor dx,dx
 mov bx,168
 mov di,2
 call number
 mov bx,186
 mov dx,2
 mov al,'/'
 call character
 mov ax,[bp+NMARK]
 xor dx,dx
 mov bx,198
 call number
 ret
msg_review db 'SLICE',0
msg_review_pad db 'PADS: AUDITION / F2: EDIT CUT',0
msg_review_keys db 'BACK      EDIT      PLAY/STP  ASSIGN    ',0
