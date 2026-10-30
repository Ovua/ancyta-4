manual_bounds:
 mov bx,[bp+C_SELECTED]
 shl bx,1
 shl bx,1
 add bx,bp
 add bx,C_BOUND
 ret
manual_select_point:
 SAVE
 call manual_bounds
 mov ax,[ss:bx]
 mov dx,[ss:bx+2]
 mov cx,[bp+C_SELECTED]
 inc cx
 cmp cx,[bp+C_PARTS]
 je .set
 mov ax,[ss:bx+4]
 mov dx,[ss:bx+6]
.set:
 mov [bp+M_POINT],ax
 mov [bp+M_POINT+2],dx
 mov word [bp+C_MESSAGE],0
 RESTORE
 ret
manual_point_store:
 call manual_clamp_point
 mov word [bp+C_MESSAGE],0
 call edge_follow_boundary
 jmp chop_refresh
manual_clamp_point:
 call manual_bounds
 cmp dx,[ss:bx+2]
 jb .low
 ja .upper
 cmp ax,[ss:bx]
 jae .upper
.low:
 mov ax,[ss:bx]
 mov dx,[ss:bx+2]
.upper:
 cmp dx,[ss:bx+6]
 jb .set
 ja .high
 cmp ax,[ss:bx+4]
 jbe .set
.high:
 mov ax,[ss:bx+4]
 mov dx,[ss:bx+6]
.set:
 mov [bp+M_POINT],ax
 mov [bp+M_POINT+2],dx
 ret
manual_cut_at_point:
 cmp word [bp+C_PARTS],64
 jae .limit
 call manual_bounds
 mov ax,[bp+M_POINT]
 mov dx,[bp+M_POINT+2]
 cmp dx,[ss:bx+2]
 jb .invalid
 ja .upper
 cmp ax,[ss:bx]
 jbe .invalid
.upper:
 cmp dx,[ss:bx+6]
 ja .invalid
 jb .insert
 cmp ax,[ss:bx+4]
 jb .insert
 ja .invalid
 mov word [bp+C_MESSAGE],manual_end_hint-$$
 jmp chop_refresh
.insert:
 mov si,bx
 jmp chop_insert_cut
.invalid:
 mov word [bp+C_MESSAGE],manual_move_hint-$$
 jmp chop_refresh
.limit:
 mov word [bp+C_MESSAGE],manual_max_hint-$$
 jmp chop_refresh

manual_preview_end:
 push cx
 push di
 mov cx,[bp+M_POINT]
 mov di,[bp+M_POINT+2]
 cmp di,[ss:si+C_BOUND+2]
 jb .done
 ja .upper
 cmp cx,[ss:si+C_BOUND]
 jbe .done
.upper:
 cmp di,dx
 ja .done
 jb .use
 cmp cx,ax
 jae .done
.use:
 mov ax,cx
 mov dx,di
.done:
 pop di
 pop cx
 ret

manual_point_draw:
 SAVE
 mov ax,[bp+M_POINT]
 mov dx,[bp+M_POINT+2]
 call marker
 RESTORE
 ret
manual_cut_label: db 'CUT',0
manual_move_hint: db 'MOVE CUT FIRST',0
manual_max_hint: db 'MAX 64 SLICES',0
manual_end_hint: db 'END: USE ASSIGN',0
