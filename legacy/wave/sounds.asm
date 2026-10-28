%define S_CONFIRM -392
%define S_PARENT -128

actions_open:
 call commit_number
 mov word [bp+PAGE],4
 jmp chop_refresh
actions_key:
 cmp al,0x78
 je sounds_edit
 cmp al,0x79
 je sounds_open
 cmp al,0x7a
 je .chop
 cmp al,0x75
 je sounds_edit
 cmp al,'M'
 je main_exit
 jmp input_wait
.chop:
 mov word [bp+PAGE],0
 jmp chop_open
actions_draw:
 SAVE
 call clear_frame
 mov bx,3
 mov dx,2
 mov si,actions_title-$$
 call text
 mov dx,18
 mov si,actions_trim-$$
 call text
 mov bx,3
 mov dx,30
 mov si,actions_sounds-$$
 call text
 mov si,actions_footer-$$
 call softkeys
 call flush
 RESTORE
 ret
sounds_open:
 call commit_number
 mov ax,[bp+PAGE]
 mov [bp+S_PARENT],ax
 mov word [bp+PAGE],3
 mov word [bp+S_CONFIRM],0
 mov word [bp+DIGITS],0
 jmp chop_refresh
sounds_key:
 cmp al,'M'
 je main_exit
 cmp al,'D'
 je pad_select
 cmp al,'P'
 je input_wait
 cmp al,'N'
 je input_wait
 cmp al,'h'
 je input_wait
 cmp word [bp+S_CONFIRM],0
 jne .confirm
 cmp al,0x75
 je .back
 cmp word [bp+COUNT],0
 je input_wait
 cmp al,0x78
 je sounds_edit
 cmp al,13
 je sounds_edit
 cmp al,0x79
 je .delete
 cmp al,0x7a
 je .rename
 cmp al,'.'
 je play_sound
 cmp al,'^'
 je .previous
 cmp al,'<'
 je .previous
 cmp al,'-'
 je .previous
 cmp al,0x1d
 je .previous
 cmp al,0xf2
 je .previous
 cmp al,'!'
 je .next
 cmp al,'>'
 je .next
 cmp al,'+'
 je .next
 cmp al,0x1c
 je .next
 cmp al,0xf1
 je .next
 jmp input_wait
.previous:
 mov si,-1
 jmp .select
.next:
 mov si,1
.select:
 mov ax,[bp+SELECT]
 add ax,si
 cmp ax,[bp+COUNT]
 jae input_wait
 mov [bp+SELECT],ax
 mov [0xe40a],ax
 call load_sound
 jmp chop_refresh
.delete:
 mov word [bp+S_CONFIRM],1
 jmp chop_refresh
.confirm:
 cmp al,0x75
 je .cancel
 cmp al,0x78
 jne input_wait
 cmp word [bp+S_CONFIRM],2
 je input_wait
 call sounds_delete_checked
 or ax,ax
 jnz .blocked
 call rebuild_list
 call load_sound
 jmp .cancel
.blocked:
 mov word [bp+S_CONFIRM],2
 jmp chop_refresh
.cancel:
 mov word [bp+S_CONFIRM],0
 jmp chop_refresh
.rename:
 xor ax,ax
 int 0x43
 push word [bp+SELECT]
 call 0xb99a:0x2d4d
 add sp,2
 push ax
 call rebuild_list
 call load_sound
 mov word [bp+S_CONFIRM],0
 mov byte [0xd7ca],6
 mov byte [0x7664],1
 call graphics
 pop ax
 cmp ax,0x75
 je chop_refresh
 or ax,ax
 jz chop_refresh
 mov [bp+EXITKEY],ax
 jmp leave_wave
.back:
 mov ax,[bp+S_PARENT]
 mov [bp+PAGE],ax
 jmp chop_refresh
sounds_edit:
 mov word [bp+PAGE],0
 mov word [bp+FIELD],1
 mov word [bp+DIGITS],0
 call load_sound
 jmp chop_refresh
sounds_draw:
 SAVE
 call clear_frame
 mov bx,4
 mov dx,2
 mov si,sounds_title-$$
 call text
 mov bx,174
 mov ax,[bp+SELECT]
 cmp word [bp+COUNT],0
 je .count
 inc ax
.count:
 call ui_integer
 mov al,'/'
 call character
 add bx,6
 mov ax,[bp+COUNT]
 call ui_integer
 xor bx,bx
 mov dx,11
 mov cx,240
.rule:
 call pixel
 inc bx
 loop .rule
 mov si,[bp+SELECT]
 and si,0xfffc
 mov di,14
.row:
 cmp si,[bp+COUNT]
 jae .footer
 mov bx,8
 mov dx,di
 mov ax,si
 inc ax
 call ui_integer
 mov ax,0xa2ae
 mov es,ax
 xor ax,ax
 mov al,[ss:bp+si+INDEX]
 mov cx,36
 mul cx
 add ax,0x4800
 push si
 mov si,ax
 mov bx,36
 mov dx,di
 mov cx,16
.name:
 mov al,[es:si]
 or al,al
 jz .format
 call character
 add bx,6
 inc si
 loop .name
.format:
 pop si
 mov bx,174
 mov ax,0xa2ae
 mov es,ax
 xor ax,ax
 mov al,[ss:bp+si+INDEX]
 mov cx,36
 mul cx
 add ax,0x4800
 push si
 mov si,ax
 mov al,'M'
 cmp byte [es:si+19],0
 je .channel
 mov al,'S'
.channel:
 mov dx,di
 call character
 pop si
 cmp si,[bp+SELECT]
 jne .next
 push di
 mov bx,4
 mov dx,di
 dec dx
 mov cx,226
 mov di,9
 call invert_rect
 pop di
.next:
 inc si
 add di,10
 cmp di,54
 jb .row
.footer:
 mov bx,236
 mov dx,14
.track:
 call pixel
 inc dx
 cmp dx,51
 jb .track
 mov ax,[bp+SELECT]
 mov cx,34
 mul cx
 mov cx,[bp+COUNT]
 cmp cx,1
 jbe .first
 dec cx
 div cx
 jmp .thumb
.first:
 xor ax,ax
.thumb:
 add ax,14
 mov dx,ax
 mov cx,3
.dot:
 mov bx,235
 call pixel
 mov bx,237
 call pixel
 inc dx
 loop .dot
 mov si,sounds_footer-$$
 call softkeys
 cmp word [bp+S_CONFIRM],0
 je .flush
 call clear_frame
 mov bx,4
 mov dx,20
 mov si,sounds_delete-$$
 cmp word [bp+S_CONFIRM],2
 jne .question
 mov si,sounds_stop-$$
.question:
 call text
 mov si,sounds_yesno-$$
 call softkeys
.flush:
 call flush
 RESTORE
 ret

ui_integer:
 push ax
 push cx
 push si
 push di
 push dx
 mov di,dx
 xor si,si
 test ax,0x8000
 jz .positive
 push ax
 mov al,'-'
 call character
 add bx,6
 pop ax
 neg ax
.positive:
 mov cx,10
.digit:
 xor dx,dx
 div cx
 push dx
 inc si
 or ax,ax
 jnz .digit
 mov dx,di
.print:
 pop ax
 add al,'0'
 call character
 add bx,6
 dec si
 jnz .print
 pop dx
 pop di
 pop si
 pop cx
 pop ax
 ret

pitch_adjust:
 mov word [bp+DIGITS],0

 mov ax,[0xd69a]
 or ax,ax
 jnz .repeat
 inc ax
.repeat:
 cmp ax,24
 jbe .bounded
 mov ax,24
.bounded:
 imul si
 mov cx,10
 imul cx
 mov si,ax
 call pitch_pointer
 mov ax,[ss:bx]
 add ax,si
 jmp pitch_store_ui
pitch_pointer:
 lea bx,[bp+C_TUNE]
 cmp word [bp+PAGE],1
 je .done
 mov ax,0xa2ae
 mov es,ax
 mov bx,[bp+DESC]
 mov al,[es:bx+18]
 cbw
 mov [bp+C_TUNE],ax
 lea bx,[bp+C_TUNE]
.done:
 ret
pitch_commit:
 cmp word [bp+DIGITS],0
 je .done
 mov ax,[bp+DRAFT]
 mov cx,10
 imul cx
 call pitch_store
 mov word [bp+DIGITS],0
.done:
 ret
pitch_store_ui:
 call pitch_store
 jmp chop_refresh
pitch_store:
 cmp ax,120
 jle .low
 mov ax,120
.low:
 cmp ax,-120
 jge .store
 mov ax,-120
.store:
 mov [bp+C_TUNE],ax
 cmp word [bp+PAGE],1
 je .done
 mov bx,[bp+DESC]
 push es
 mov dx,0xa2ae
 mov es,dx
 mov [es:bx+18],al
 pop es
.done:
 ret
draw_pitch:
 SAVE
 mov bx,180
 mov dx,1
 mov si,chop_pitch-$$
 call text
 call pitch_pointer
 mov ax,[ss:bx]
 cmp word [bp+FIELD],3
 jne .value
 cmp word [bp+DIGITS],0
 je .value
 mov ax,[bp+DRAFT]
 cmp ax,12
 jbe .draft_ok
 mov ax,12
.draft_ok:
 mov cx,10
 imul cx
.value:
 mov dx,1
 mov bx,216
 call pitch_display
 RESTORE
 ret
edge_previous:
 cmp word [bp+FIELD],1
 jne .dec
 mov word [bp+FIELD],4
.dec:
 dec word [bp+FIELD]
 jmp edge_field
edge_next:
 inc word [bp+FIELD]
 cmp word [bp+FIELD],4
 jb edge_field
 mov word [bp+FIELD],1
edge_field:
 mov word [bp+DIGITS],0
 cmp word [bp+FIELD],3
 je chop_refresh
 mov ax,[bp+FIELD]
 dec ax
 mov [bp+C_EDGE],ax
 jmp chop_refresh

actions_title: db 'EDIT SOUND / ACTIONS',0
actions_trim: db 'F1 TRIM / START / END / ZOOM',0
actions_sounds: db 'F2 SOUNDS / F3 CHOP',0
actions_footer: db 'TRIM',0,'SOUNDS',0,'CHOP',0,'BACK',0
sounds_title: db 'SOUND LIBRARY',0
sounds_footer: db 'EDIT',0,'DELETE',0,'RENAME',0,'BACK',0
sounds_delete: db 'DELETE SELECTED SOUND?',0
sounds_yesno: db 'YES',0,'',0,'',0,'NO',0

sounds_delete_checked:
 cmp byte [0xa7ae],0
 jne .busy
 test byte [0xa7af],0x3f
 jnz .busy
 call 0xcfc6:0x0d93
 call 0xd1f7:0x0126
 or ax,ax
 jnz .busy
 inc byte [0x9757]
 call 0xcfc6:0x0d75
 or ax,ax
 jnz .unlock_busy
 cmp byte [0xa7ae],0
 jne .unlock_busy
 test byte [0xa7af],0x3f
 jnz .unlock_busy
 call 0xd0c0:0x086f
 mov ax,1
 push ax
 xor ax,ax
 push ax
 mov si,[bp+SELECT]
 mov al,[ss:bp+si+INDEX]
 push ax
 call 0xd0c0:0x0b19
 add sp,6
 push ax
 call 0xd1f7:0x00e3
 dec byte [0x9757]
 call 0xd1f7:0x012f
 pop ax
 cmp ax,0
 jl .busy
 xor ax,ax
 ret
.unlock_busy:
 dec byte [0x9757]
 call 0xd1f7:0x012f
.busy:
 mov ax,1
 ret
sounds_stop: db 'STOP PLAYBACK BEFORE DELETE',0

rename_input:
.next:
 mov ax,0x84
 push ax
 call 0xb060:0x035d
 add sp,2
 cmp al,0x79
 je .next
 cmp al,0x7a
 je .next
 retf
rename_footer:
 SAVE
 mov si,rename_keys-$$
.next:
 mov bl,[cs:si]
 inc si
 or bl,bl
 jz .done
 mov ax,4
 int 0x43
 jmp .next
.done:
 RESTORE
 retf
rename_keys: db '<Rename>                      <Back>',0

pitch_box_width:
 push ax
 push dx
 cwd
 mov cx,10
 idiv cx
 mov cx,7
 or ax,ax
 jz .done
 add cx,6
 cmp ax,0
 jge .positive
 neg ax
.positive:
 cmp ax,10
 jb .done
 add cx,6
.done:
 pop dx
 pop ax
 ret
pitch_display:
 push ax
 push cx
 push dx
 cwd
 mov cx,10
 idiv cx
 pop dx
 pop cx
 cmp ax,0
 jle .number
 push ax
 mov al,'+'
 call character
 add bx,6
 pop ax
.number:
 call ui_integer
 pop ax
 ret
wave_footer: db 'START',0,'END',0,'PLAY/STP',0,'MENU',0
