transient_controls:
 SAVE
 mov bx,2
 mov dx,46
 mov si,pads13-$$
 call text
 mov ax,[bp+C_TARGET]
 or ax,ax
 jnz .number
 mov si,auto13-$$
 call text
 jmp .sense
.number:
 call chop_small_number
.sense:
 mov bx,72
 mov si,sense13-$$
 call text
 mov ax,[bp+C_SENSE]
 call chop_small_number
 RESTORE
 ret
pads13: db 'PADS:',0
sense13: db 'SENSE:',0
auto13: db 'AUTO',0

transient_count_fit:
 SAVE
 call transient_feasible
 mov ax,[bp+C_LIMIT]
 or ax,ax
 jz .selected
 cmp ax,64
 jbe .capacity
 mov ax,64
.capacity:
 mov cx,[bp+END]
 mov dx,[bp+END+2]
 sub cx,[bp+START]
 sbb dx,[bp+START+2]
 or dx,dx
 jnz .target
 cmp ax,cx
 jbe .target
 mov ax,cx
.target:
 or ax,ax
 jz .selected
 mov [bp+C_LIMIT],ax
 cmp ax,1
 je .regular_fallback
 cmp [bp+C_PARTS],ax
 jbe .again

 mov si,1
.scores:
 mov bx,si
 shl bx,1
 shl bx,1
 add bx,bp
 add bx,C_BOUND
 mov ax,[ss:bx]
 mov dx,[ss:bx+2]
 call transient_cut_score
 mov bx,si
 add bx,bp
 mov [ss:bx+C_IDS],al
 inc si
 cmp si,[bp+C_PARTS]
 jb .scores
.again:
 mov ax,[bp+C_LIMIT]
 cmp [bp+C_PARTS],ax
 je .selected
 jb .split
 mov si,1
 mov di,1
 mov cx,0x7fff
.weakest:
 mov bx,si
 add bx,bp
 xor ax,ax
 mov al,[ss:bx+C_IDS]
 cmp ax,cx
 jae .next_cut
 mov cx,ax
 mov di,si
.next_cut:
 inc si
 cmp si,[bp+C_PARTS]
 jb .weakest
 mov [bp+C_CUT],di
 mov cx,[bp+C_PARTS]
 sub cx,di
 shl cx,1
 shl di,1
 shl di,1
 add di,bp
 add di,C_BOUND
 mov si,di
 add si,4
 push ds
 push es
 push ss
 pop ds
 push ss
 pop es
 cld
 rep movsw
 mov cx,[bp+C_PARTS]
 dec cx
 sub cx,[bp+C_CUT]
 mov si,[bp+C_CUT]
 add si,bp
 add si,C_IDS+1
 mov di,si
 dec di
 rep movsb
 pop es
 pop ds
 dec word [bp+C_PARTS]
 jmp .again
.split:
 mov ax,[bp+C_PARTS]
 shl ax,1
 shl ax,1
 add ax,bp
 add ax,C_BOUND
 mov [bp+C_CUT],ax
 lea si,[bp+C_BOUND]
 mov di,si
 xor cx,cx
 xor bx,bx
.longest:
 mov ax,[ss:si+4]
 mov dx,[ss:si+6]
 sub ax,[ss:si]
 sbb dx,[ss:si+2]
 cmp dx,bx
 jb .next_span
 ja .best
 cmp ax,cx
 jbe .next_span
.best:
 mov cx,ax
 mov bx,dx
 mov di,si
.next_span:
 add si,4
 cmp si,[bp+C_CUT]
 jb .longest
 mov ax,cx
 mov dx,bx
 shr dx,1
 rcr ax,1
 cmp dx,[bp+C_MINFRAMES+2]
 jb .regular_fallback
 ja .midpoint
 cmp ax,[bp+C_MINFRAMES]
 jb .regular_fallback
.midpoint:
 add ax,[ss:di]
 adc dx,[ss:di+2]
 push ax
 push dx
 mov bx,di
 add bx,4
 mov si,[bp+C_CUT]
 mov di,si
 add di,4
.shift:
 mov ax,[ss:si]
 mov dx,[ss:si+2]
 mov [ss:di],ax
 mov [ss:di+2],dx
 cmp si,bx
 je .insert
 sub si,4
 sub di,4
 jmp .shift
.insert:
 pop dx
 pop ax
 mov [ss:bx],ax
 mov [ss:bx+2],dx
 inc word [bp+C_PARTS]
 jmp .again
.regular_fallback:
 mov ax,[bp+C_LIMIT]
 mov [bp+C_PARTS],ax
 call chop_partition
.selected:
 mov ax,[bp+C_SELECTED]
 cmp ax,[bp+C_PARTS]
 jb .done
 mov word [bp+C_SELECTED],0
.done:
 RESTORE
 ret

transient_cut_score:
 push bx
 push cx
 push dx
 push si
 push di
 call coordinate
 sub bx,PLOT_X
 cmp bx,1
 jae .upper
 mov bx,1
.upper:
 cmp bx,235
 jbe .column
 mov bx,235
.column:
 shl bx,1
 add bx,bp
 mov al,[ss:bx+PEAKS+1]
 sub al,[ss:bx+PEAKS]
 xor ah,ah
 mov cx,ax
 mov al,[ss:bx+PEAKS-1]
 sub al,[ss:bx+PEAKS-2]
 xor ah,ah
 sub cx,ax
 jns .score
 xor cx,cx
.score:
 mov ax,cx
 pop di
 pop si
 pop dx
 pop cx
 pop bx
 ret

transient_gap_frames:
 mov ax,[bp+C_GAP]
 mov cx,441
 mul cx
 add ax,9
 adc dx,0
 mov cx,10
 call divide32
 mov dx,di
 mov cx,ax
 or cx,dx
 jnz .store
 inc ax
.store:
 mov [bp+C_MINFRAMES],ax
 mov [bp+C_MINFRAMES+2],dx
 ret
transient_feasible:
 mov word [bp+C_MESSAGE],0
 mov word [bp+C_LIMIT],0
 cmp word [bp+C_TARGET],0
 je .done
 mov ax,[bp+END]
 mov dx,[bp+END+2]
 sub ax,[bp+START]
 sbb dx,[bp+START+2]
 mov [bp+C_LEN],ax
 mov [bp+C_LEN+2],dx
 xor ax,ax
 xor dx,dx
 xor bx,bx
.next:
 add ax,[bp+C_MINFRAMES]
 adc dx,[bp+C_MINFRAMES+2]
 cmp dx,[bp+C_LEN+2]
 ja .limit
 jb .fits
 cmp ax,[bp+C_LEN]
 ja .limit
.fits:
 inc bx
 cmp bx,[bp+C_TARGET]
 jb .next
.limit:
 or bx,bx
 jnz .count
 inc bx
.count:
 mov [bp+C_LIMIT],bx
 cmp bx,[bp+C_TARGET]
 jae .done
 mov word [bp+C_MESSAGE],gap_limit13-$$
.done:
 ret
transient_gap_draw:
 SAVE
 mov bx,156
 mov dx,1
 mov si,min13-$$
 call text
 mov ax,[bp+C_GAP]
 call ui_integer
 mov si,ms_label-$$
 call text
 RESTORE
 ret
min13: db 'MIN:',0
gap_limit13: db 'MIN GAP LIMITS PAD COUNT',0
