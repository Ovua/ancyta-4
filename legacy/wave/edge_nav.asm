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

edge_follow_boundary:
 SAVE
 cmp word [bp+ZOOM],0
 je .done
 cmp word [bp+FIELD],3
 jae .done
 call chop_edge_pointer
 mov ax,[ss:bx]
 mov dx,[ss:bx+2]
 sub ax,[bp+VIEW_START]
 sbb dx,[bp+VIEW_START+2]
 jc .center
 cmp dx,[bp+VIEW_LENGTH+2]
 jb .done
 ja .center
 cmp ax,[bp+VIEW_LENGTH]
 jbe .done
.center:
 call chop_edge_center
.done:
 RESTORE
 ret
