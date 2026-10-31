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

chop_create_far:
 call chop_create
 retf
