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

%define T_RADIUS C_TOTAL
%define T_LO C_SRC
%define T_HI C_DST
%define T_CANDIDATE C_CHANNEL
%define T_SCORE C_PROGRESS
%define T_DISTANCE C_LAST_PROGRESS
%define T_CENTER C_SAVE_PARTS
transient_count_fit:
 SAVE
 call transient_feasible
 mov ax,[bp+C_LIMIT]
 or ax,ax
 jz .selected
 mov [bp+C_PARTS],ax
 call chop_partition
 cmp word [bp+C_PARTS],1
 jbe .selected
 mov ax,[bp+C_QUOT]
 mov dx,[bp+C_QUOT+2]
 mov cx,3
 call divide32
 mov [bp+T_RADIUS],ax
 mov [bp+T_RADIUS+2],di
 mov word [bp+C_CUT],1
.boundary:
 call transient_nominal_pointer
 mov ax,[ss:bx]
 mov dx,[ss:bx+2]
 call coordinate
 sub bx,PLOT_X
 mov [bp+T_CENTER],bx
 call transient_nominal_pointer
 mov ax,[ss:bx]
 mov dx,[ss:bx+2]
 sub ax,[bp+T_RADIUS]
 sbb dx,[bp+T_RADIUS+2]
 mov [bp+T_LO],ax
 mov [bp+T_LO+2],dx
 mov ax,[ss:bx-4]
 mov dx,[ss:bx-2]
 add ax,[bp+C_MINFRAMES]
 adc dx,[bp+C_MINFRAMES+2]
 cmp dx,[bp+T_LO+2]
 jb .upper
 ja .lower_store
 cmp ax,[bp+T_LO]
 jbe .upper
.lower_store:
 mov [bp+T_LO],ax
 mov [bp+T_LO+2],dx
.upper:
 mov ax,[ss:bx]
 mov dx,[ss:bx+2]
 add ax,[bp+T_RADIUS]
 adc dx,[bp+T_RADIUS+2]
 mov [bp+T_HI],ax
 mov [bp+T_HI+2],dx
 mov ax,[ss:bx+4]
 mov dx,[ss:bx+6]
 sub ax,[bp+C_MINFRAMES]
 sbb dx,[bp+C_MINFRAMES+2]
 cmp dx,[bp+T_HI+2]
 ja .columns
 jb .upper_store
 cmp ax,[bp+T_HI]
 jae .columns
.upper_store:
 mov [bp+T_HI],ax
 mov [bp+T_HI+2],dx
.columns:
 mov ax,[bp+T_LO]
 mov dx,[bp+T_LO+2]
 call coordinate
 sub bx,PLOT_X
 mov si,bx
 or si,si
 jnz .last_column
 inc si
.last_column:
 mov ax,[bp+T_HI]
 mov dx,[bp+T_HI+2]
 call coordinate
 sub bx,PLOT_X
 mov di,bx
 mov word [bp+T_CANDIDATE],0
 mov ax,[bp+C_SENSE]
 mov [bp+T_SCORE],ax
 mov word [bp+T_DISTANCE],0xffff
.scan:
 cmp si,di
 ja .choose
 mov bx,si
 shl bx,1
 add bx,bp
 mov al,[ss:bx+PEAKS+1]
 sub al,[ss:bx+PEAKS]
 xor ah,ah
 mov dx,ax
 mov al,[ss:bx+PEAKS-1]
 sub al,[ss:bx+PEAKS-2]
 xor ah,ah
 sub dx,ax
 cmp dx,[bp+T_SCORE]
 jl .next_column
 mov ax,si
 sub ax,[bp+T_CENTER]
 jns .distance
 neg ax
.distance:
 cmp dx,[bp+T_SCORE]
 jg .best
 cmp ax,[bp+T_DISTANCE]
 jae .next_column
.best:
 mov [bp+T_SCORE],dx
 mov [bp+T_DISTANCE],ax
 mov [bp+T_CANDIDATE],si
.next_column:
 inc si
 jmp .scan
.choose:
 mov ax,[bp+T_CANDIDATE]
 or ax,ax
 jz .next_boundary
 call transient_column_frame
 cmp dx,[bp+T_LO+2]
 jb .next_boundary
 ja .check_high
 cmp ax,[bp+T_LO]
 jb .next_boundary
.check_high:
 cmp dx,[bp+T_HI+2]
 ja .next_boundary
 jb .store
 cmp ax,[bp+T_HI]
 ja .next_boundary
.store:
 call transient_nominal_pointer
 mov [ss:bx],ax
 mov [ss:bx+2],dx
.next_boundary:
 inc word [bp+C_CUT]
 mov ax,[bp+C_CUT]
 cmp ax,[bp+C_PARTS]
 jb .boundary
.selected:
 mov ax,[bp+C_SELECTED]
 cmp ax,[bp+C_PARTS]
 jb .done
 mov word [bp+C_SELECTED],0
.done:
 RESTORE
 ret
transient_nominal_pointer:
 mov bx,[bp+C_CUT]
 shl bx,1
 shl bx,1
 add bx,bp
 add bx,C_BOUND
 ret

transient_column_frame:
 push bx
 push cx
 push si
 push di
 mov si,ax
 mov ax,[bp+LENGTH]
 mov dx,[bp+LENGTH+2]
 mov cx,236
 call divide32
 push dx
 mov cx,si
 mov dx,di
 mul cx
 mov bx,dx
 push ax
 mov ax,di
 mul cx
 add bx,ax
 pop ax
 mov di,bx
 mov bx,ax
 pop ax
 mul cx
 mov cx,236
 div cx
 add ax,bx
 mov dx,di
 adc dx,0
 pop di
 pop si
 pop cx
 pop bx
 ret

editor_record_off:
 pushf
 SAVE
 push ds
 mov ax,0x8010
 mov ds,ax
 mov al,[0xa7af]
 and al,0x3f
 cmp al,4
 je .rec_play
 cmp al,0x10
 je .dub_play
 cmp al,2
 je .rec_armed
 cmp al,8
 jne .done
 mov al,0x77
 jmp .dispatch
.rec_armed:
 mov al,0x76
 jmp .dispatch
.rec_play:
 mov al,0x56
 jmp .dispatch
.dub_play:
 mov al,0x57
.dispatch:
 call 0xdca2:0x0166
 and ax,255
 or ax,ax
 jz .done
 push ax
 call 0xde5c:0x000e
 add sp,2
.done:
 pop ds
 RESTORE
 popf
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
