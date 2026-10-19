selected_tune:
 cmp word [bp+PAGE],1
 je .slice
 cmp word [bp+PAGE],8
 je .slice
 cmp word [bp+PAGE],16
 je .slice
 mov ax,[bp+TUNE]
 ret
.slice:
 push si
 mov si,[bp+SEL]
 call slice_tune
 pop si
 ret
slice_tune:
 push cx
 push dx
 mov cx,si
 dec cx
 mov dx,1
 shl dx,cl
 mov ax,[bp+TUNE]
 test [bp+SLVALID],dx
 jz .done
 mov al,[ss:bp+si+SLTUNES-1]
 cbw
.done:
 pop dx
 pop cx
 ret
save_selected_tune:
 cmp word [bp+PAGE],1
 je .slice
 cmp word [bp+PAGE],16
 je .slice
 mov [bp+TUNE],ax
 push ax
 call record_ptr
 pop ax
 mov [es:bx+18],al
 jmp redraw
.slice:
 mov si,[bp+SEL]
 mov [ss:bp+si+SLTUNES-1],al
 mov cx,si
 dec cx
 mov dx,1
 shl dx,cl
 or [bp+SLVALID],dx
 jmp redraw
preview_tune:
 call selected_tune
 push ax
 call record_ptr
 pop ax
 mov [es:bx+18],al
 ret
restore_preview_record:
 call record_ptr
 mov ax,[bp+TUNE]
 mov [es:bx+18],al
 mov si,ST
 mov di,EN
 cmp word [bp+PAGE],16
 jne .copy
 mov si,CHOPST
 mov di,CHOPEN
.copy:
 mov ax,[ss:bp+si]
 mov dx,[ss:bp+si+2]
 mov [es:bx+20],ax
 mov [es:bx+22],dx
 mov ax,[ss:bp+di]
 mov dx,[ss:bp+di+2]
 mov [es:bx+24],ax
 mov [es:bx+26],dx
 ret
transient_field:
 mov bx,[bp+FOCUS]
 cmp al,'<'
 je .left
 mov ax,10
 cmp bx,5
 je .set
 mov ax,2
 cmp bx,10
 je .set
 mov ax,5
 jmp .set
.left:
 mov ax,10
 cmp bx,2
 je .set
 mov ax,5
 cmp bx,10
 je .set
 mov ax,2
.set:
 mov [bp+FOCUS],ax
 jmp redraw
chop_edit_or_split:
 cmp word [bp+TYPE],0
 je split_marker
slice_edit:
 cmp word [bp+NMARK],0
 je redraw
 call stop_preview
 mov ax,[bp+ST]
 mov dx,[bp+ST+2]
 mov [bp+CHOPST],ax
 mov [bp+CHOPST+2],dx
 mov ax,[bp+EN]
 mov dx,[bp+EN+2]
 mov [bp+CHOPEN],ax
 mov [bp+CHOPEN+2],dx
 mov word [bp+PAGE],16
 mov word [bp+FOCUS],0
slice_load:
 mov si,[bp+SEL]
 shl si,2
 mov ax,[ss:bp+si+MARK-4]
 mov dx,[ss:bp+si+MARK-2]
 mov [bp+ST],ax
 mov [bp+ST+2],dx
 mov ax,[ss:bp+si+MARK]
 mov dx,[ss:bp+si+MARK+2]
 sub ax,1
 sbb dx,0
 mov [bp+EN],ax
 mov [bp+EN+2],dx
 cmp word [bp+ZOOM],0
 jne refresh_zoom
 jmp redraw
slice_pad:
 xor ax,ax
 mov al,[0xd6ac]
 and ax,15
 inc ax
 cmp ax,[bp+NMARK]
 ja wait_event
 mov [bp+SEL],ax
 call stop_preview

 call .load
 cmp word [bp+ZOOM],0
 je .play
 call refresh_zoom_data
.play:
 jmp play_key
.load:
 mov si,[bp+SEL]
 shl si,2
 mov ax,[ss:bp+si+MARK-4]
 mov dx,[ss:bp+si+MARK-2]
 mov [bp+ST],ax
 mov [bp+ST+2],dx
 mov ax,[ss:bp+si+MARK]
 mov dx,[ss:bp+si+MARK+2]
 sub ax,1
 sbb dx,0
 mov [bp+EN],ax
 mov [bp+EN+2],dx
 ret
slice_commit:
 mov si,[bp+SEL]
 shl si,2

 mov ax,[bp+ST]
 mov dx,[bp+ST+2]
 cmp si,4
 je .startok
 mov bx,[ss:bp+si+MARK-8]
 mov cx,[ss:bp+si+MARK-6]
 add bx,1
 adc cx,0
 cmp dx,cx
 ja .startok
 jb .startmin
 cmp ax,bx
 jae .startok
.startmin:
 mov ax,bx
 mov dx,cx
.startok:
 mov [ss:bp+si+MARK-4],ax
 mov [ss:bp+si+MARK-2],dx
 mov ax,[bp+EN]
 mov dx,[bp+EN+2]
 add ax,1
 adc dx,0
 mov bx,[bp+SEL]
 cmp bx,[bp+NMARK]
 je .endok
 mov bx,[ss:bp+si+MARK+4]
 mov cx,[ss:bp+si+MARK+6]
 sub bx,1
 sbb cx,0
 cmp dx,cx
 jb .endok
 ja .endmax
 cmp ax,bx
 jbe .endok
.endmax:
 mov ax,bx
 mov dx,cx
.endok:
 mov [ss:bp+si+MARK],ax
 mov [ss:bp+si+MARK+2],dx
 jmp slice_load
slice_back:
 cmp word [bp+ZOOM],0
 jne close_zoom
 call stop_preview
 mov ax,[bp+CHOPST]
 mov dx,[bp+CHOPST+2]
 mov [bp+ST],ax
 mov [bp+ST+2],dx
 mov ax,[bp+CHOPEN]
 mov dx,[bp+CHOPEN+2]
 mov [bp+EN],ax
 mov [bp+EN+2],dx
 mov word [bp+PAGE],1
 mov word [bp+FOCUS],5
 jmp redraw

draw_transient_fields:
 mov bx,3
 mov dx,44
 mov si,msg_sens
 call text
 mov ax,[bp+SENS]
 xor dx,dx
 mov cx,5
 call numeric_display
 mov bx,36
 mov di,44
 call number
 mov bx,68
 mov dx,44
 mov si,msg_gap
 call text
 mov ax,[bp+MINGAP]
 xor dx,dx
 mov cx,10
 call numeric_display
 mov bx,94
 call number
 mov bx,116
 mov dx,44
 mov si,msg_gapunit
 call text
 mov bx,146
 mov si,msg_pitch
 call text
 call selected_tune
 call numeric_pitch_display
 mov bx,184
 test ax,ax
 jns .number
 neg ax
 push ax
 mov al,'-'
 call character
 pop ax
 add bx,6
.number:
 xor dx,dx
 mov di,44
 call number
 mov bx,35
 cmp word [bp+FOCUS],5
 je .focus
 mov bx,93
 cmp word [bp+FOCUS],10
 je .focus
 mov bx,183
 cmp word [bp+FOCUS],2
 jne .done
.focus:
 mov dx,43
 mov cx,25
 mov ax,9
 call invert_rect
.done:
 ret
msg_slice_keys db 'START     END       PLAY/STP  BACK      ',0
