draw_edit_values:
 cmp word [bp+ZOOM],0
 je .normal
 mov bx,180
 mov dx,2
 mov si,msg_compact_zoom
 call text
 mov cx,[bp+ZOOM]
 dec cx
 mov ax,1
 shl ax,cl
 xor dx,dx
 mov bx,216
 mov di,2
 call number
.normal:
 mov bx,2
 mov dx,45
 mov si,msg_compact_start
 call text
 mov ax,[bp+ST]
 mov dx,[bp+ST+2]
 cmp word [bp+NUMCOUNT],0
 je .start
 cmp word [bp+FOCUS],0
 jne .start
 mov ax,[bp+NUMVALUE]
 mov dx,[bp+NUMVALUE+2]
.start:
 mov bx,34
 mov di,45
 call number
 mov bx,86
 mov dx,45
 mov si,msg_compact_end
 call text
 mov ax,[bp+EN]
 mov dx,[bp+EN+2]
 cmp word [bp+NUMCOUNT],0
 je .end
 cmp word [bp+FOCUS],1
 jne .end
 mov ax,[bp+NUMVALUE]
 mov dx,[bp+NUMVALUE+2]
.end:
 mov bx,106
 call number
 mov bx,156
 mov dx,45
 mov si,msg_compact_pitch
 call text
 call selected_tune
 call numeric_pitch_display
 mov bx,188
 test ax,ax
 jns draw_edit_pitch
 neg ax
 push ax
 mov ax,'-'
 call character
 add bx,6
 pop ax
 jmp draw_edit_pitch
