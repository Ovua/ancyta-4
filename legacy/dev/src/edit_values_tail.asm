draw_edit_pitch:
 xor dx,dx
 mov cx,10
 div cx
 xor dx,dx
 call number
 mov bx,216
 mov dx,45
 mov si,msg_compact_help
 call text
 mov bx,33
 mov cx,49
 cmp word [bp+FOCUS],0
 je .focus
 mov bx,105
 cmp word [bp+FOCUS],1
 je .focus
 mov bx,191
 mov cx,21
.focus:
 mov dx,44
 mov ax,9
 call invert_rect
 ret
msg_compact_start db 'START',0
msg_compact_end db 'END',0
msg_compact_pitch db 'PITCH',0
msg_compact_help db 'HELP',0
msg_compact_zoom db 'ZOOM',0
