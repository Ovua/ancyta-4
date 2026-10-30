%define S_CONFIRM -392
%define S_PARENT -128
%define S_MARKS -800
%define S_TOTAL -388
%define S_DONE -386
%define S_ID -384

actions_open:
 mov word [bp+C_FIELD],0
 call commit_number
 mov word [bp+PAGE],4
 jmp chop_refresh
actions_key:
 cmp al,'4'
 je fx_open
 cmp al,13
 je .selected
 cmp al,'^'
 je .previous
 cmp al,'<'
 je .previous
 cmp al,'!'
 je .next
 cmp al,'>'
 je .next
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
.previous:
 cmp word [bp+C_FIELD],0
 je input_wait
 dec word [bp+C_FIELD]
 jmp chop_refresh
.next:
 cmp word [bp+C_FIELD],3
 jae input_wait
 inc word [bp+C_FIELD]
 jmp chop_refresh
.selected:
 mov ax,[bp+C_FIELD]
 cmp ax,3
 je fx_open
 or ax,ax
 jz sounds_edit
 cmp ax,1
 je sounds_open
 jmp .chop
actions_draw:
 SAVE
 call clear_frame
 mov bx,3
 mov dx,2
 mov si,actions_title-$$
 call text
 mov bx,3
 mov dx,14
 mov si,actions_trim-$$
 call text
 mov bx,3
 mov dx,24
 mov si,actions_sounds-$$
 call text
 mov bx,3
 mov dx,34
 mov si,actions_chop-$$
 call text
 mov bx,3
 mov dx,44
 mov si,actions_fx-$$
 call text
 mov ax,[bp+C_FIELD]
 mov cx,10
 mul cx
 add ax,12
 mov dx,ax
 xor bx,bx
 mov cx,146
 mov di,11
 call outline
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
 cmp word [bp+S_CONFIRM],2
 jae .confirm
 cmp word [bp+S_CONFIRM],1
 jne .normal
 cmp al,0x75
 je .cancel
 cmp al,0x78
 je .all
 cmp al,0x79
 je .none
 cmp al,0x7a
 je .ask
 cmp al,13
 je .toggle
 jmp .browse
.normal:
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
.browse:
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
 call sounds_unmark
 call sounds_toggle
 mov word [bp+S_CONFIRM],1
 jmp chop_refresh
.toggle:
 call sounds_toggle
 jmp chop_refresh
.all:
 call sounds_unmark
 xor si,si
.mark:
 cmp si,[bp+COUNT]
 jae chop_refresh
 xor bx,bx
 mov bl,[ss:bp+si+INDEX]
 add bx,bp
 mov byte [ss:bx+S_MARKS],1
 inc si
 jmp .mark
.none:
 call sounds_unmark
 jmp chop_refresh
.ask:
 call sounds_count
 or ax,ax
 jz input_wait
 mov [bp+S_TOTAL],ax
 mov word [bp+S_CONFIRM],2
 jmp chop_refresh
.confirm:
 cmp al,0x75
 je .selection
 cmp al,0x78
 jne input_wait
 cmp word [bp+S_CONFIRM],4
 je .cancel
 call sounds_delete_checked
 cmp ax,1
 je .blocked
 push ax
 call rebuild_list
 call load_sound
 pop ax
 or ax,ax
 jz .cancel
 mov word [bp+S_CONFIRM],4
 jmp chop_refresh
.blocked:
 mov word [bp+S_CONFIRM],3
 jmp chop_refresh
.selection:
 cmp word [bp+S_CONFIRM],4
 je .cancel
 mov word [bp+S_CONFIRM],1
 jmp chop_refresh
.cancel:
 mov word [bp+S_CONFIRM],0
 jmp chop_refresh
.rename:
 call native_alpha_selection
 call rename_native_input
 xor ax,ax
 int 0x43
 push word [0xe40a]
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
 cmp word [bp+S_CONFIRM],0
 je .title
 mov si,sounds_select-$$
.title:
 call text
 cmp word [bp+S_CONFIRM],1
 jne .selected
 mov bx,112
 mov si,sounds_sel-$$
 call text
 call sounds_count
 call ui_integer
.selected:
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
 cmp word [bp+S_CONFIRM],1
 jne .four_rows
 mov ax,si
 xor dx,dx
 mov cx,3
 div cx
 sub si,dx
 jmp .rows_ready
.four_rows:
 and si,0xfffc
.rows_ready:
 mov di,14
.row:
 cmp si,[bp+COUNT]
 jae .footer
 mov bx,8
 mov dx,di
 cmp word [bp+S_CONFIRM],1
 jne .index
 mov bx,4
 mov al,'['
 call character
 add bx,6
 push bx
 xor bx,bx
 mov bl,[ss:bp+si+INDEX]
 mov al,' '
 add bx,bp
 cmp byte [ss:bx+S_MARKS],0
 je .check
 mov al,'x'
.check:
 pop bx
 call character
 add bx,6
 mov al,']'
 call character
 mov bx,26
.index:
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
 cmp word [bp+S_CONFIRM],1
 jne .name_position
 mov bx,50
.name_position:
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
 cmp word [bp+S_CONFIRM],1
 jne .four_end
 cmp di,44
 jb .row
 jmp .footer
.four_end:
 cmp di,54
 jb .row
.footer:
 cmp word [bp+S_CONFIRM],1
 jne .scrollbar
 mov bx,4
 mov dx,46
 mov si,delete_enter_hint-$$
 call text
.scrollbar:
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
 cmp word [bp+S_CONFIRM],1
 jne .keys
 mov si,sounds_selection_keys-$$
.keys:
 call softkeys
 cmp word [bp+S_CONFIRM],2
 jb .flush
 call clear_frame
 mov bx,4
 mov dx,16
 cmp word [bp+S_CONFIRM],3
 je .blocked
 cmp word [bp+S_CONFIRM],4
 je .failed
 mov si,sounds_delete-$$
 mov ax,[bp+S_TOTAL]
 cmp ax,[bp+COUNT]
 jne .question
 mov si,sounds_delete_all-$$
.question:
 call text
 call ui_integer
 mov si,sounds_question-$$
 call text
 mov bx,4
 mov dx,30
 mov si,sounds_preserve-$$
 call text
 mov si,sounds_yesno-$$
 jmp .dialog_keys
.blocked:
 mov si,sounds_stop-$$
 call text
 mov si,sounds_retry-$$
 jmp .dialog_keys
.failed:
 mov si,sounds_failed-$$
 call text
 mov si,sounds_back-$$
.dialog_keys:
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
 mov si,ax
 call pitch_pointer
 mov ax,[ss:bx]
 add ax,si
 jmp pitch_store_ui
pitch_pointer:
 cmp word [bp+COUNT],0
 jne .sound
 mov word [bp+C_TUNE],0
 lea bx,[bp+C_TUNE]
 ret
.sound:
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
 call pitch_store
 mov word [bp+DIGITS],0
.done:
 ret
pitch_store_ui:
 call pitch_store
 call pitch_fast_draw
 jmp input_wait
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
 mov bx,184
 mov dx,46
 mov si,bpm_pitch_label-$$
 call text
 call pitch_pointer
 mov ax,[ss:bx]
 cmp word [bp+FIELD],3
 jne .value
 cmp word [bp+DIGITS],0
 je .value
 mov ax,[bp+DRAFT]
 cmp ax,120
 jbe .draft_ok
 mov ax,120
.draft_ok:
.value:
 mov dx,46
 mov bx,216
 call pitch_display
 RESTORE
 ret
edge_previous:
 call edge_commit_pending
 cmp word [bp+FIELD],1
 jne .dec
 mov word [bp+FIELD],4
.dec:
 dec word [bp+FIELD]
 jmp edge_field
edge_next:
 call edge_commit_pending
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
 call edge_follow_boundary
 jmp chop_refresh

actions_title: db 'EDIT SOUND / ACTIONS',0
actions_trim: db 'F1  TRIM',0
actions_sounds: db 'F2  SOUNDS',0
actions_chop: db 'F3  CHOP',0
actions_footer: db 'TRIM',0,'SOUNDS',0,'CHOP',0,'BACK',0
sounds_title: db 'SOUND LIBRARY',0
sounds_footer: db 'EDIT',0,'DELETE',0,'RENAME',0,'BACK',0
sounds_select: db 'DELETE SOUNDS',0
sounds_sel: db 'SEL:',0
sounds_selection_keys: db 'ALL',0,'NONE',0,'DELETE',0,'BACK',0
sounds_delete: db 'DELETE ',0
sounds_delete_all: db 'DELETE ALL ',0
sounds_question: db ' SOUNDS?',0
sounds_preserve: db 'UNSELECTED SOUNDS ARE KEPT',0
sounds_yesno: db 'YES',0,'',0,'',0,'BACK',0
sounds_retry: db 'RETRY',0,'',0,'',0,'BACK',0
sounds_back: db '',0,'',0,'',0,'BACK',0
sounds_failed: db 'DELETE FAILED - LIST UPDATED',0
sounds_progress: db 'DELETING ',0
sounds_wait: db 'PLEASE WAIT',0

sounds_unmark:
 SAVE
 mov ax,ss
 mov es,ax
 lea di,[bp+S_MARKS]
 xor ax,ax
 mov cx,64
 rep stosw
 RESTORE
 ret
sounds_toggle:
 SAVE
 mov si,[bp+SELECT]
 xor bx,bx
 mov bl,[ss:bp+si+INDEX]
 add bx,bp
 xor byte [ss:bx+S_MARKS],1
 RESTORE
 ret
sounds_count:
 push si
 push bx
 xor ax,ax
 xor si,si
.next:
 cmp si,[bp+COUNT]
 jae .done
 xor bx,bx
 mov bl,[ss:bp+si+INDEX]
 add bx,bp
 cmp byte [ss:bx+S_MARKS],0
 je .skip
 inc ax
.skip:
 inc si
 jmp .next
.done:
 pop bx
 pop si
 ret
sounds_delete_progress:
 SAVE
 call clear_frame
 mov bx,4
 mov dx,16
 mov si,sounds_progress-$$
 call text
 mov ax,[bp+S_DONE]
 call ui_integer
 mov al,'/'
 call character
 add bx,6
 mov ax,[bp+S_TOTAL]
 call ui_integer
 mov bx,4
 mov dx,30
 mov si,sounds_wait-$$
 call text
 call flush
 RESTORE
 ret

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
 mov word [bp+S_ID],0
 mov word [bp+S_DONE],0
.next:
 mov bx,[bp+S_ID]
 add bx,bp
 cmp byte [ss:bx+S_MARKS],0
 je .skip
 call sounds_delete_progress
 cmp word [bp+LCDERR],0
 jne .failed
 xor ax,ax
 push ax
 push ax
 push word [bp+S_ID]
 call 0xd0c0:0x0b19
 add sp,6
 cmp ax,0
 jl .failed
 inc word [bp+S_DONE]
.skip:
 inc word [bp+S_ID]
 cmp word [bp+S_ID],128
 jb .next
 xor ax,ax
 jmp .unlock
.failed:
 mov ax,2
.unlock:
 push ax

 cmp word [bp+S_DONE],0
 je .restore_play
 call 0xd0c0:0x0c9c
.restore_play:
 call 0xd1f7:0x00e3
 dec byte [0x9757]
 call 0xd1f7:0x012f
 pop ax
 ret
.unlock_busy:
 dec byte [0x9757]
 call 0xd1f7:0x012f
.busy:
 mov ax,1
 ret
sounds_stop: db 'STOP PLAYBACK BEFORE DELETE',0

rename_native_input:
 pushf
 cli
 SAVE
 call input_tokens_normalize
 mov byte [0xd7ca],0x47
 RESTORE
 popf
 ret
rename_input:
.next:
 call rename_focus_name
 mov ax,0x84
 push ax
 call 0xb060:0x035d
 add sp,2
 push ax
 push es
 mov ax,CACHE_SEG
 mov es,ax
 cmp byte [es:6],1
 pop es
 pop ax
 jne .legacy
 cmp al,0x78
 je .copy
 cmp al,0x79
 je .paste
 cmp al,0x7a
 jne .return
 mov ax,0x78
 retf
.copy:
 push di
 xor di,di
 jmp .clipboard
.paste:
 push di
 mov di,1
.clipboard:
 call rename_clipboard
 pop di
 xor ax,ax
 retf
.legacy:
 cmp al,0x79
 je .next
 cmp al,0x7a
 je .next
.return:
 retf
rename_clipboard:
 SAVE
 mov ax,0x77fe
 mov es,ax
 mov si,bp
 sub si,20
 mov bx,2
 mov cx,16
 or di,di
 jz .copy
 cmp word [es:0],0x5043
 jne .done
.paste:
 mov al,[es:bx]
 mov [ss:si],al
 inc bx
 inc si
 loop .paste
 mov byte [ss:si],0
 jmp .done
.copy:
 mov al,[ss:si]
 mov [es:bx],al
 inc bx
 inc si
 loop .copy
 mov byte [es:bx],0
 mov word [es:0],0x5043
.done:
 RESTORE
 ret
rename_focus_name:
 SAVE
 mov ax,CACHE_SEG
 mov es,ax
 cmp word [es:0],0x5756
 jne .done
 cmp word [es:2],0x3035
 jne .done
 cmp byte [es:6],1
 jne .done
 xor ax,ax
 mov al,[0xd7ca]
 push ax
 mov al,[0xd7cb]
 push ax
 call 0xb060:0x028f
 add sp,4
 cmp ax,65
 jae .focus
 mov bx,ax
 mov byte [bx+0x85df],1
.focus:
 mov byte [0x7d7a],1
.done:
 RESTORE
 ret

rename_field_input:
 les bx,[0x7d7b]
 cmp byte [es:bx],0
 je .ready
 call 0xb060:0x021c
 pushf
 SAVE
 cmp byte [0xd7ca],0x47
 jne .done
 mov ax,CACHE_SEG
 mov es,ax
 cmp word [es:0],0x5756
 jne .done
 cmp word [es:2],0x3035
 jne .done
 cmp byte [es:6],1
 jne .done
 cmp byte [0x7d79],1
 jne .done
 mov ax,ss
 cmp [0x7d43],ax
 jne .done
 mov bx,[ss:bp]
 sub bx,20
 cmp [0x7d41],bx
 jne .done

 cmp word [0x12be],0
 je .activate
 mov bx,[0x12c0]
 cmp bx,8
 jae .done
 mov al,[bx+0x12c4]
 cmp al,0x75
 je .done
 cmp al,0x78
 jb .activate
 cmp al,0x7a
 jbe .done
.activate:
 push word [0x7d43]
 push word [0x7d41]
 call 0xb060:0x08e6
 add sp,4

 xor bx,bx
 mov bl,[0x7d73]
 mov al,[bx+0x7d4a]
 mov [0x1d67],al
.done:
 RESTORE
 popf
.ready:
 mov byte [bp-2],1
 jmp 0xb060:0x03b7
rename_footer:
 SAVE
 mov si,rename_keys-$$
 mov ax,CACHE_SEG
 mov es,ax
 cmp byte [es:6],1
 jne .next
 mov si,rename_clip_keys-$$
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
rename_clip_keys: db '<Copy>    <Paste>   <Rename>  <Back>',0

pitch_box_width:
 push ax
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
 cmp ax,100
 jb .done
 add cx,6
.done:
 pop ax
 ret

pitch_display:
 push ax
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

bpm_pitch_label: db 'PITCH',0

delete_enter_hint: db 'ENTER: SELECT / DESELECT',0

actions_fx: db '4. EFFECTS (ENTER)',0

fx_progress_far:
 SAVE
 mov ax,[0xd69f]
 sub ax,[bp+C_LAST_PROGRESS]
 cmp ax,4
 jb .done
 mov ax,[0xd69f]
 mov [bp+C_LAST_PROGRESS],ax
 call clear_frame
 xor si,si
.pad:
 mov ax,si
 and ax,3
 mov cx,10
 mul cx
 mov bx,ax
 add bx,100
 mov ax,si
 mov cl,2
 shr ax,cl
 mov cx,7
 mul cx
 add ax,14
 mov dx,ax
 mov cx,7
 mov di,5
 cmp si,[bp+C_PROGRESS]
 jne .outline
 dec bx
 dec dx
 add cx,2
 add di,2
.outline:
 call outline
 inc si
 cmp si,16
 jb .pad
 inc word [bp+C_PROGRESS]
 and word [bp+C_PROGRESS],15
 mov bx,90
 mov dx,46
 mov si,waiting-$$
 call text
 mov bx,180
 mov dx,55
 mov cx,60
 mov di,9
 call outline
 mov bx,184
 mov dx,56
 mov si,fx_cancel-$$
 call text
 call flush
.done:
 RESTORE
 retf

fx_cancel: db 'CANCEL',0
