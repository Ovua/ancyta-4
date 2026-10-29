edge_commit_pending:
 cmp word [bp+FIELD],3
 jne .clear
 call pitch_commit
.clear:
 mov word [bp+DIGITS],0
 ret

edge_left:
 call edge_commit_pending
 cmp word [bp+FIELD],3
 je .end
 call first_group
 cmp [bp+GROUP],ax
 ja .group
 cmp word [bp+FIELD],2
 je .start
 mov word [bp+FIELD],3
 jmp edge_field
.group:
 dec word [bp+GROUP]
 jmp chop_refresh
.start:
 mov word [bp+FIELD],1
 mov word [bp+GROUP],2
 jmp edge_field
.end:
 mov word [bp+FIELD],2
 mov word [bp+GROUP],2
 jmp edge_field

edge_right:
 call edge_commit_pending
 cmp word [bp+FIELD],3
 je .start
 cmp word [bp+GROUP],2
 jb .group
 cmp word [bp+FIELD],1
 je .end
 mov word [bp+FIELD],3
 jmp edge_field
.group:
 inc word [bp+GROUP]
 jmp chop_refresh
.end:
 mov word [bp+FIELD],2
 jmp .first
.start:
 mov word [bp+FIELD],1
.first:
 call first_group
 mov [bp+GROUP],ax
 jmp edge_field

edge_region_range:
 mov bx,[bp+C_SELECTED]
 shl bx,1
 shl bx,1
 add bx,bp
 add bx,C_BOUND
 mov si,[ss:bx]
 mov di,[ss:bx+2]
 mov ax,[ss:bx+4]
 mov dx,[ss:bx+6]
 sub ax,si
 sbb dx,di
 ret
edge_fit_view:
 SAVE
 mov word [bp+ZOOM],0
 call edge_region_range
 mov [bp+VIEW_LENGTH],ax
 mov [bp+VIEW_LENGTH+2],dx
 mov [bp+VIEW_START],si
 mov [bp+VIEW_START+2],di
 call view_changed
 RESTORE
 ret

edge_follow_boundary:
 SAVE
 cmp word [bp+FIELD],3
 jae .done
 call chop_edge_pointer
 mov ax,[ss:bx]
 mov dx,[ss:bx+2]
 sub ax,[bp+VIEW_START]
 sbb dx,[bp+VIEW_START+2]
 jc .center
 mov si,[bp+VIEW_LENGTH]
 mov di,[bp+VIEW_LENGTH+2]
 mov cx,3
.margin:
 shr di,1
 rcr si,1
 loop .margin
 cmp dx,di
 jb .center
 ja .upper
 cmp ax,si
 jb .center
.upper:
 mov cx,[bp+VIEW_LENGTH]
 mov bx,[bp+VIEW_LENGTH+2]
 sub cx,si
 sbb bx,di
 cmp dx,bx
 ja .center
 jb .done
 cmp ax,cx
 jbe .done
.center:
 call chop_edge_center
.done:
 RESTORE
 ret
