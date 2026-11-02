bits 16
cpu 8086
org 0

%include 'chop.inc'
%include 'wave51_state.inc'

%define EXITKEY -16
%define SELECT -18
%define COUNT -20
%define DESC -22
%define FIELD -24
%define STATUS -26
%define STEREO -28
%define COLUMN -30
%define MINIMUM -32
%define MAXIMUM -34
%define LENGTH -38
%define START -42
%define END -46
%define BASE -50
%define POSITION -54
%define BOUNDARY -58
%define QUOTIENT -62
%define REMAINDER -64
%define ERRORACC -66
%define BLOCK -68
%define CHANNEL -70
%define DIGITS -72
%define SAVEMODE -74
%define SAVEPAGE -76
%define LCDERR -78
%define SCANKEY -80
%define MINY -82
%define MAXY -84
%define BPM_REQUEST -86
%define BPM_MANUAL -88
%define NUMBER -96
%define DRAFT -104
%define TEMPO_BEATS -100
%define TEMPO_BPM -98
%define PENDING -108
%define CACHE_SLOT -110
%define GROUP -112
%define PREV_TOP -114
%define PREV_BOTTOM -116
%define SHORT_INDEX -118
%define SHORT_FRAC -120
%define SHORT_STEP -122
%define SHORT_FIRST -124
%define SHORT_SECOND -126
%define VIEW_START -260
%define VIEW_LENGTH -264
%define ZOOM -266
%define MARK_START -268
%define MARK_END -270
%define DISPLAY_SCALE -272
%define DISPLAY_DIGITS -274
%define ZOOM_MODE -276
%define APPROX -278
%define PAGE -280
%define OVERVIEW_SLOT -282
%define ZOOM_DUE -284
%define PLOT_COLS 236
%define PLOT_X 2
%define PLOT_ZERO 26
%define CACHE_SEG 0x7800
%define CACHE_START 0x40
%define CACHE_SLOTS 64
%define CACHE_BYTES 508
%define INDEX -256
%define POINTERS -800
%define PEAKS -1280
%define FRAME -3200
%define PLAY_X -808
%define PLAY_TICK -806
%define PLAY_NEXT -804
%define PLAY_VOICE -802

%macro SAVE 0
 push ax
 push bx
 push cx
 push dx
 push si
 push di
 push es
%endmacro
%macro RESTORE 0
 pop es
 pop di
 pop si
 pop dx
 pop cx
 pop bx
 pop ax
%endmacro

entry:

 push ax
 push ds
 mov ax,0x8010
 mov ds,ax
 cmp word [0x8e2a],0x7fde
 jne .unreserved
 cmp word [0x8e2c],0x6c00
 jne .unreserved
 pop ds
 pop ax
 jmp .reserved
.unreserved:
 pop ds
 pop ax
 mov ax,0
 retf
 nop
.reserved:

 cmp sp,5500
 jae .space
 mov ax,0
 retf
 nop
.space:
 push bp
 mov bp,sp
 push ds
 push es
 push bx
 push cx
 push dx
 push si
 push di
 sub sp,3218
 cld
 mov ax,ss
 mov es,ax
 lea di,[bp+FRAME]
 xor ax,ax
 mov cx,(3200-14)/2
 rep stosw
 mov ax,0x8010
 mov ds,ax
 mov al,[0x7664]
 mov [bp+SAVEMODE],al
 mov al,[0xd7ca]
 mov [bp+SAVEPAGE],al
 mov byte [0x7664],1
 mov byte [0xd7ca],6

 call wheel_enable
 mov ax,CACHE_SEG
 mov es,ax
 cmp byte [es:8],1
 je .record_ready
 call editor_record_off
.record_ready:

 xor ax,ax
 push ax
 push ss
 lea ax,[bp+POINTERS]
 push ax
 push ss
 lea ax,[bp+INDEX]
 push ax
 call 0xb99a:0x27f2
 add sp,10
 cmp ax,128
 jbe .count
 xor ax,ax
.count:
 mov [bp+COUNT],ax
 mov bx,[0xe40a]
 cmp bx,ax
 jb .selection
 xor bx,bx
.selection:
 mov [bp+SELECT],bx
 mov word [bp+FIELD],1
 mov word [bp+GROUP],2
 mov ax,CACHE_SEG
 mov es,ax
 cmp byte [es:8],1
 jne .wave_entry
 call graphics
 jmp groups_open
.wave_entry:
 call load_sound
 call order_selected
 call graphics
 call redraw
 cmp word [bp+LCDERR],0
 jne main_exit
input_wait:
 call bank_poll
 call cursor_poll
 cmp word [bp+PAGE],1
 jne .not_chop
 call chop_poll
.not_chop:

 cmp word [0x12be],0
 jne read_key
 cmp byte [0xd6ab],0
 jne read_key
 cmp word [bp+LCDERR],0
 jne main_exit
 cmp word [bp+PAGE],3
 jae key_poll
 cmp word [bp+PENDING],0
 je key_poll

 cmp word [bp+APPROX],0
 je .exact

 mov ax,[0xd69f]
 sub ax,[bp+ZOOM_DUE]
 js key_poll
.exact:
 call try_wave
 cmp word [bp+SCANKEY],0
 jne scan_exit
key_poll:
 cmp word [0x12be],0
 jne read_key
 cmp byte [0xd6ab],0
 jne read_key
 jmp input_wait
read_key:

 push ds
 mov ax,0xd69a
 push ax
 call 0xd6e0:0x001b
 add sp,4
 and ax,255
 or ax,ax
 jz input_wait
dispatch_key:
 push ax
 mov ax,[0xd69f]
 add ax,50
 mov [bp+ZOOM_DUE],ax
 pop ax
 cmp ax,0xf3
 jne .notification
 mov word [bp+PLAY_VOICE],0xffff
 cmp word [bp+PAGE],0
 je physical_pad_select
 cmp word [bp+PAGE],3
 je physical_pad_select
 mov ax,'D'
 jmp .input
.notification:
 cmp ax,'D'
 jne .input

 cmp byte [0xa7ae],0
 jne input_wait
 test byte [0xa7af],0x3f
 jnz input_wait
 mov word [bp+PLAY_VOICE],0xffff
.input:
 cmp word [bp+PAGE],0
 je .native_keys
 cmp al,'A'
 jb .native_keys
 cmp al,'O'
 ja .native_keys
 cmp al,'D'
 je .native_keys
 cmp al,'H'
 je .native_keys
 cmp al,'N'
 je .native_keys
 cmp al,'M'
 je main_exit
 mov [bp+EXITKEY],ax
 jmp leave_wave
.native_keys:
 cmp al,0x64
 je editor_bank
 cmp al,0x23
 je editor_stop
 cmp al,0x58
 je editor_stop
 cmp word [bp+PAGE],6
 je fx_key
 cmp word [bp+PAGE],5
 je tempo_key
 cmp word [bp+PAGE],3
 je sounds_key
 cmp word [bp+PAGE],4
 je actions_key
 cmp word [bp+PAGE],2
 je groups_key
 cmp word [bp+PAGE],0
 jne chop_key
 cmp ax,0x78
 je select_start
 cmp ax,0x79
 je select_end
 cmp ax,0x7a
 je play_sound
 cmp ax,0x75
 je actions_open
 cmp ax,'M'
 je main_exit
 cmp ax,'h'
 je input_wait
 cmp ax,'H'
 je zoom_toggle
 cmp ax,'T'
 je bpm_request
 cmp ax,'P'
 je input_wait
 cmp ax,'N'
 je input_wait
 cmp ax,0xf1
 je increment
 cmp ax,0xf2
 je decrement
 cmp ax,'^'
 je field_previous
 cmp ax,'!'
 je field_next
 cmp ax,'<'
 je group_previous
 cmp ax,'>'
 je group_next
 cmp ax,0x1c
 je keypad_plus
 cmp ax,0x1d
 je keypad_minus
 cmp ax,'+'
 je keypad_plus
 cmp ax,'-'
 je keypad_minus
 cmp ax,'0'
 jb .not_digit
 cmp ax,'9'
 jbe digit
.not_digit:
 cmp ax,13
 je end_number
 cmp ax,'D'
 je pad_select

 mov [bp+EXITKEY],ax
 jmp leave_wave

scan_exit:
 mov ax,[bp+SCANKEY]
 cmp ah,1
 jne .exit
 xor ah,ah
 push ax
 mov word [bp+SCANKEY],0
 call cache_fetch
 call redraw
 pop ax
 jmp dispatch_key
.exit:
 mov [bp+EXITKEY],ax
 jmp leave_wave
main_exit:
 mov word [bp+EXITKEY],'M'
 jmp leave_wave
select_start:
 call commit_number
 mov word [bp+FIELD],1
 jmp field_changed
select_end:
 call commit_number
 mov word [bp+FIELD],2
 jmp field_changed
field_previous:
 call commit_number
 cmp word [bp+FIELD],0
 jne .dec
 mov word [bp+FIELD],6
.dec:
 dec word [bp+FIELD]
 cmp word [bp+FIELD],5
 jne .ready
 call bpm_visible
 or ax,ax
 jnz .ready
 dec word [bp+FIELD]
.ready:
 jmp field_changed
field_next:
 call commit_number
 inc word [bp+FIELD]
 cmp word [bp+FIELD],5
 jne .valid
 call bpm_visible
 or ax,ax
 jnz .valid
 inc word [bp+FIELD]
.valid:
 cmp word [bp+FIELD],6
 jb field_changed
 mov word [bp+FIELD],0
 jmp field_changed
group_previous:
 call commit_number
 cmp word [bp+FIELD],5
 je header_name
 cmp word [bp+FIELD],4
 jne .not_volume
 call bpm_visible
 or ax,ax
 jz header_name
 jmp header_bpm
.not_volume:
 cmp word [bp+FIELD],3
 je .last
 cmp word [bp+FIELD],0
 je header_volume
 call first_group
 cmp [bp+GROUP],ax
 je .previous_field
 dec word [bp+GROUP]
 jmp field_changed
.previous_field:
 dec word [bp+FIELD]
 mov word [bp+GROUP],2
 jmp field_changed
.last:
 mov word [bp+FIELD],2
 mov word [bp+GROUP],2
 jmp field_changed
group_next:
 call commit_number
 cmp word [bp+FIELD],5
 je header_volume
 cmp word [bp+FIELD],4
 je header_name
 cmp word [bp+FIELD],3
 je .first
 cmp word [bp+FIELD],0
 je header_bpm
 cmp word [bp+GROUP],2
 je .next_field
 inc word [bp+GROUP]
 jmp field_changed
.next_field:
 inc word [bp+FIELD]
 cmp word [bp+FIELD],4
 jb .first_group
 mov word [bp+FIELD],0
.first_group:
 call first_group
 mov [bp+GROUP],ax
 jmp field_changed
.first:
 mov word [bp+FIELD],1
 call first_group
 mov [bp+GROUP],ax
 jmp field_changed
header_bpm:
 call bpm_visible
 or ax,ax
 jz header_volume
 mov word [bp+FIELD],5
 jmp field_changed
header_name:
 mov word [bp+FIELD],0
 jmp field_changed
header_volume:
 mov word [bp+FIELD],4
 jmp field_changed
header_pitch:
 mov word [bp+FIELD],3
 jmp field_changed
field_changed:
 mov word [bp+DIGITS],0
 call follow_cursor
 call redraw
 jmp input_wait

keypad_plus:
 cmp word [bp+ZOOM_MODE],0
 je increment
 mov si,1
 jmp zoom_change
keypad_minus:
 cmp word [bp+ZOOM_MODE],0
 je decrement
 mov si,-1
 jmp zoom_change
increment:
 mov si,1
 jmp adjust
decrement:
 mov si,-1
adjust:
 call commit_number
 mov word [bp+DIGITS],0
 cmp word [bp+COUNT],0
 je input_wait
 cmp word [bp+FIELD],0
 jne .trim
 mov ax,[bp+SELECT]
 add ax,si
 jns .positive
 mov ax,[bp+COUNT]
 dec ax
.positive:
 cmp ax,[bp+COUNT]
 jb .new
 xor ax,ax
.new:
 mov [bp+SELECT],ax
 mov [0xe40a],ax
 call load_sound
 call redraw
 jmp input_wait
.trim:
 cmp word [bp+FIELD],5
 je bpm_adjust
 cmp word [bp+FIELD],4
 je volume_adjust
 cmp word [bp+FIELD],3
 je pitch_adjust
 cmp word [bp+STATUS],0
 jne input_wait
 mov cx,[0xd69a]
 or cx,cx
 jnz .repeat
 inc cx
.repeat:
 cmp cx,1024
 jbe .bounded
 mov cx,1024
.bounded:
 mov ax,cx
 call wheel_delta
 mov cx,ax
 mov di,dx
 call selected_pointer
 mov ax,[ss:bx]
 mov dx,[ss:bx+2]
 cmp si,0
 jl .subtract
 add ax,cx
 adc dx,di
 jmp .apply
.subtract:
 sub ax,cx
 sbb dx,di
 jnc .apply
 xor ax,ax
 xor dx,dx
.apply:
 call clamp_store
 call follow_cursor
 call redraw
 jmp input_wait

wheel_delta:
 push bx
 push cx
 push di
 xor dx,dx
 cmp word [bp+GROUP],2
 je .done
 mov cx,1000
 mul cx
 cmp word [bp+GROUP],1
 je .done
 mov di,dx
 mul cx
 mov bx,dx
 push ax
 mov ax,di
 mul cx
 add bx,ax
 pop ax
 mov dx,bx
.done:
 call scale_value
 pop di
 pop cx
 pop bx
 ret

digit:
 cmp word [bp+STATUS],0
 jne input_wait
 cmp word [bp+COUNT],0
 je input_wait
 cmp word [bp+FIELD],0
 je input_wait
 sub ax,'0'
 mov si,ax
 mov cx,3
 cmp word [bp+FIELD],3
 jae .limit
 cmp word [bp+GROUP],0
 jne .limit
 mov cx,[bp+DISPLAY_DIGITS]
 sub cx,6
.limit:
 cmp [bp+DIGITS],cx
 jae input_wait
 xor ax,ax
 cmp word [bp+DIGITS],0
 je .append
 mov ax,[bp+DRAFT]
.append:
 mov cx,10
 mul cx
 add ax,si
 mov [bp+DRAFT],ax
 mov word [bp+DRAFT+2],0
 inc word [bp+DIGITS]
 call redraw
 jmp input_wait
end_number:
 cmp word [bp+FIELD],5
 jne .normal
 cmp word [bp+DIGITS],0
 je tempo_open
.normal:
 call commit_number
 call follow_cursor
 call redraw
 jmp input_wait

compose_number:
 push bx
 push cx
 push si
 push di
 push es
 call selected_pointer
 mov ax,[ss:bx]
 mov dx,[ss:bx+2]
 mov cx,[bp+DISPLAY_SCALE]
 call divide32
 push dx
 mov dx,di
 mov cx,1000
 call divide32

 mov bx,dx
 cmp word [bp+GROUP],2
 jne .thousands
 mov bx,[bp+DRAFT]
 jmp .join
.thousands:
 mov dx,di
 call divide32

 cmp word [bp+GROUP],0
 jne .replace_thousands
 mov ax,[bp+DRAFT]
 jmp .middle
.replace_thousands:
 mov dx,[bp+DRAFT]
.middle:
 mov si,dx
 mul cx
 add ax,si
 adc dx,0
 mov di,dx
.join:
 mov si,ax
 mov ax,di
 mul cx
 mov di,ax
 mov ax,si
 mul cx
 add dx,di
 add ax,bx
 adc dx,0
 call scale_value
 pop cx
 add ax,cx
 adc dx,0
 pop es
 pop di
 pop si
 pop cx
 pop bx
 ret

divide32:
 push bx
 mov bx,ax
 mov ax,dx
 xor dx,dx
 div cx
 mov di,ax
 mov ax,bx
 div cx
 pop bx
 ret

commit_number:
 cmp word [bp+FIELD],5
 je bpm_commit
 cmp word [bp+FIELD],4
 je volume_commit
 cmp word [bp+FIELD],3
 je pitch_commit
 cmp word [bp+DIGITS],0
 je .done
 call compose_number
 call clamp_store
 mov word [bp+DIGITS],0
.done:
 ret

update_format:
 SAVE
 mov word [bp+DISPLAY_SCALE],1
 mov word [bp+DISPLAY_DIGITS],6
 cmp word [bp+LENGTH+2],15
 ja .long
 jb .group
 cmp word [bp+LENGTH],16959
 jbe .group
.long:
 cmp word [bp+ZOOM],0
 jne .zoom
 mov word [bp+DISPLAY_SCALE],10
 cmp word [bp+LENGTH+2],152
 jb .group
 ja .hundred
 cmp word [bp+LENGTH],38527
 jbe .group
.hundred:
 mov word [bp+DISPLAY_SCALE],100
 jmp .group
.zoom:
 mov word [bp+DISPLAY_DIGITS],7
 cmp word [bp+LENGTH+2],152
 jb .group
 ja .eight
 cmp word [bp+LENGTH],38527
 jbe .group
.eight:
 mov word [bp+DISPLAY_DIGITS],8
.group:
 call first_group
 cmp [bp+GROUP],ax
 jae .done
 mov [bp+GROUP],ax
.done:
 RESTORE
 ret

first_group:
 mov ax,1
 cmp word [bp+DISPLAY_DIGITS],6
 je .done
 xor ax,ax
.done:
 ret

scale_value:
 push bx
 push cx
 push di
 mov cx,[bp+DISPLAY_SCALE]
 mov di,dx
 mul cx
 mov bx,dx
 push ax
 mov ax,di
 mul cx
 add bx,ax
 pop ax
 mov dx,bx
 pop di
 pop cx
 pop bx
 ret

selected_pointer:
 lea bx,[bp+START]
 cmp word [bp+FIELD],2
 jne .done
 lea bx,[bp+END]
.done:
 ret

zoom_toggle:
 call commit_number
 xor word [bp+ZOOM_MODE],1
 cmp word [bp+ZOOM_MODE],0
 jne .draw
 call zoom_reset
.draw:
 call redraw
 jmp input_wait
zoom_change:
 call commit_number
 cmp word [bp+STATUS],0
 jne input_wait
 cmp word [bp+COUNT],0
 je input_wait
 mov ax,[bp+ZOOM]
 add ax,si
 cmp ax,8
 ja input_wait
 mov [bp+ZOOM],ax
 mov ax,[bp+LENGTH]
 mov dx,[bp+LENGTH+2]
 mov cx,[bp+ZOOM]
 jcxz .set
.halve:
 add ax,1
 adc dx,0
 shr dx,1
 rcr ax,1
 loop .halve
.set:
 mov [bp+VIEW_LENGTH],ax
 mov [bp+VIEW_LENGTH+2],dx
 call center_view
 call view_changed
 call redraw
 jmp input_wait

follow_cursor:
 SAVE
 cmp word [bp+ZOOM],0
 je .done
 cmp word [bp+FIELD],0
 je .done
 cmp word [bp+FIELD],3
 jae .done
 call selected_pointer
 mov ax,[ss:bx]
 mov dx,[ss:bx+2]
 sub ax,[bp+VIEW_START]
 sbb dx,[bp+VIEW_START+2]
 jc .move
 mov si,[bp+VIEW_LENGTH]
 mov di,[bp+VIEW_LENGTH+2]
 mov cx,3
.margin:
 shr di,1
 rcr si,1
 loop .margin
 cmp dx,di
 jb .move
 ja .upper
 cmp ax,si
 jb .move
.upper:
 mov cx,[bp+VIEW_LENGTH]
 mov bx,[bp+VIEW_LENGTH+2]
 sub cx,si
 sbb bx,di
 cmp dx,bx
 ja .move
 jb .done
 cmp ax,cx
 jbe .done
.move:
 call center_view
 call view_changed
.done:
 RESTORE
 ret

center_view:
 SAVE
 call selected_pointer
 mov ax,[ss:bx]
 mov dx,[ss:bx+2]
 mov si,[bp+VIEW_LENGTH]
 mov di,[bp+VIEW_LENGTH+2]
 shr di,1
 rcr si,1
 sub ax,si
 sbb dx,di
 jnc .upper
 xor ax,ax
 xor dx,dx
.upper:
 mov si,[bp+LENGTH]
 mov di,[bp+LENGTH+2]
 sub si,[bp+VIEW_LENGTH]
 sbb di,[bp+VIEW_LENGTH+2]
 cmp dx,di
 jb .store
 ja .clamp
 cmp ax,si
 jbe .store
.clamp:
 mov ax,si
 mov dx,di
.store:
 mov [bp+VIEW_START],ax
 mov [bp+VIEW_START+2],dx
 RESTORE
 ret

view_changed:
 SAVE
 mov ax,[0xd69f]
 add ax,15
 mov [bp+ZOOM_DUE],ax
 mov ax,ss
 mov es,ax
 lea di,[bp+PEAKS]
 mov ax,0x1a1a
 mov cx,PLOT_COLS
 rep stosw
 call cache_fetch
 RESTORE
 ret

clamp_store:
 cmp word [bp+FIELD],1
 jne .end
 cmp dx,[bp+END+2]
 jb .start_ok
 ja .start_clamp
 cmp ax,[bp+END]
 jbe .start_ok
.start_clamp:
 mov ax,[bp+END]
 mov dx,[bp+END+2]
.start_ok:
 mov [bp+START],ax
 mov [bp+START+2],dx
 mov di,0x14
 jmp .store
.end:
 cmp dx,[bp+LENGTH+2]
 jb .low_limit
 ja .high_clamp
 cmp ax,[bp+LENGTH]
 jbe .low_limit
.high_clamp:
 mov ax,[bp+LENGTH]
 mov dx,[bp+LENGTH+2]
.low_limit:
 cmp dx,[bp+START+2]
 ja .end_ok
 jb .low_clamp
 cmp ax,[bp+START]
 jae .end_ok
.low_clamp:
 mov ax,[bp+START]
 mov dx,[bp+START+2]
.end_ok:
 mov [bp+END],ax
 mov [bp+END+2],dx
 mov di,0x18
.store:
 push es
 mov cx,0xa2ae
 mov es,cx
 mov bx,[bp+DESC]
 add bx,di

 pushf
 cli
 mov [es:bx],ax
 mov [es:bx+2],dx
 popf
 pop es
 ret

play_sound:
 call commit_number
 cmp word [bp+COUNT],0
 je input_wait
 cmp word [bp+STATUS],0
 jne input_wait
 cmp byte [0xa7ae],0
 jne .start
 test byte [0xa7af],0x3f
 jnz .start
 call 0xcfc6:0x0d75
 or ax,ax
 jz .start
 call 0xcfc6:0x0d93
 jmp input_wait
.start:
 mov word [bp+PLAY_VOICE],0xffff
 mov si,[bp+SELECT]
 xor ax,ax
 mov al,[ss:bp+si+INDEX]
 push ax
 call 0xcfc6:0x0ce9
 add sp,2
 jmp input_wait

physical_pad_select:
 push es
 mov ax,CACHE_SEG
 mov es,ax
 xor dx,dx
 mov dl,[es:10]
 pop es
 jmp pad_select_note
pad_select:
 xor dx,dx
 mov dl,[0xd6ad]
pad_select_note:
 push dx
 call commit_number
 pop dx
 cmp word [bp+COUNT],0
 je input_wait

 push ss
 lea ax,[bp+INDEX]
 push ax
 push dx
 call 0xc887:0x093b
 add sp,6
 and ax,255
 or ax,ax
 jz input_wait
 dec ax
 cmp ax,[bp+COUNT]
 jae input_wait
 cmp ax,[bp+SELECT]
 je input_wait
 mov [bp+SELECT],ax
 mov [0xe40a],ax
 call load_sound
 call redraw
 jmp input_wait

leave_wave:
 cmp word [bp+PAGE],6
 jne .ordinary
 call 0xb99a:16
 or ax,ax
 jz .ordinary
 call redraw
 jmp input_wait
.ordinary:
 cmp word [bp+PAGE],1
 jne .modal
 call chop_stop
.modal:
 cmp word [bp+PAGE],0
 je .wave
 mov word [bp+PAGE],0
 mov word [bp+DIGITS],0
.wave:
 call commit_number
 call native_alpha_selection
 call wheel_disable
 mov al,[bp+SAVEMODE]
 mov [0x7664],al
 mov al,[bp+SAVEPAGE]
 mov [0xd7ca],al

 xor ax,ax
 int 0x43
 mov ax,[bp+EXITKEY]
 push ax
 mov ax,CACHE_SEG
 mov es,ax
 cmp byte [es:8],1
 pop ax
 je .return

 push ax
 call 0xde5c:0x000e
 add sp,2
 or ax,ax
 jnz .return
 mov byte [0x7664],1
 mov byte [0xd7ca],6
 call wheel_enable
 call load_sound
 call graphics
 call redraw
 jmp input_wait
.return:
 lea sp,[bp-14]
 pop di
 pop si
 pop dx
 pop cx
 pop bx
 pop es
 pop ds
 pop bp
 retf

load_sound:
 SAVE
 call bpm_clear_current
 mov word [bp+C_PROGRESS_MODE],0
 mov word [bp+PLAY_VOICE],0xffff
 mov word [bp+ZOOM],0
 mov word [bp+VIEW_START],0
 mov word [bp+VIEW_START+2],0
 mov word [bp+STATUS],1
 mov word [bp+PENDING],0
 mov word [bp+SCANKEY],0
 mov ax,ss
 mov es,ax
 lea di,[bp+PEAKS]
 mov ax,0x1a1a
 mov cx,PLOT_COLS
 rep stosw
 cmp word [bp+COUNT],0
 je .done
 mov si,[bp+SELECT]
 xor ax,ax
 mov al,[ss:bp+si+INDEX]
 mov cx,36
 mul cx
 add ax,0x4800
 mov [bp+DESC],ax
 mov bx,ax
 mov ax,0xa2ae
 mov es,ax
 mov ax,[es:bx+0x1c]
 mov dx,[es:bx+0x1e]
 mov [bp+LENGTH],ax
 mov [bp+LENGTH+2],dx
 mov [bp+VIEW_LENGTH],ax
 mov [bp+VIEW_LENGTH+2],dx
 mov cx,ax
 or cx,dx
 jz .done

 cmp dx,0x100
 jae .done
 mov ax,[es:bx+0x20]
 mov dx,[es:bx+0x22]
 cmp dx,0x100
 jae .done
 mov [bp+BASE],ax
 mov [bp+BASE+2],dx
 xor cx,cx
 cmp byte [es:bx+0x13],0
 je .mono
 inc cx
.mono:
 mov [bp+STEREO],cx
 add ax,[bp+LENGTH]
 adc dx,[bp+LENGTH+2]
 jcxz .range
 add ax,[bp+LENGTH]
 adc dx,[bp+LENGTH+2]
.range:

 mov cx,[0xfacc]
 or cx,cx
 jz .architectural_limit
 cmp cx,16
 ja .architectural_limit
 shl cx,1
 shl cx,1
 shl cx,1
 shl cx,1
 jmp .capacity
.architectural_limit:
 mov cx,0x100
.capacity:
 cmp dx,cx
 ja .done
 jb .valid
 or ax,ax
 jnz .done
.valid:
 mov ax,[bp+DESC]
 sub ax,0x4800
 xor dx,dx
 mov cx,36
 div cx
 call ensure_sound_defaults
 mov bx,[bp+DESC]
 mov ax,[es:bx+0x14]
 mov dx,[es:bx+0x16]
 mov [bp+START],ax
 mov [bp+START+2],dx
 mov ax,[es:bx+0x18]
 mov dx,[es:bx+0x1a]
 mov [bp+END],ax
 mov [bp+END+2],dx
 cmp dx,[bp+LENGTH+2]
 ja .done
 jb .ordered
 cmp ax,[bp+LENGTH]
 ja .done
.ordered:
 cmp dx,[bp+START+2]
 jb .done
 ja .ok
 cmp ax,[bp+START]
 jb .done
.ok:
 mov word [bp+STATUS],0
 call cache_fetch
 cmp word [bp+PAGE],0
 jne .done
 cmp word [bp+FIELD],5
 jne .done
 call bpm_visible
 or ax,ax
 jnz .done
 mov word [bp+FIELD],0
.done:
 RESTORE
 ret

cache_clear:
 SAVE
 mov ax,CACHE_SEG
 mov es,ax
 mov di,CACHE_START
 mov cx,CACHE_SLOTS
.entry:
 mov word [es:di],0xffff
 add di,CACHE_BYTES
 loop .entry
 mov word [es:0],0x5756
 mov word [es:2],0x3035
 mov word [es:4],0
 mov word [es:6],0
 mov word [es:8],0
 mov word [es:10],0
 mov di,0x7f40
 xor ax,ax
 mov cx,80
 rep stosw
 mov di,0x7fec
 mov cx,8
 rep stosw
 RESTORE
 ret

cache_fetch:
 SAVE
 mov word [bp+PENDING],1
 mov word [bp+APPROX],0
 mov word [bp+OVERVIEW_SLOT],0xffff
 mov ax,CACHE_SEG
 mov es,ax
 mov di,CACHE_START
 mov cx,CACHE_SLOTS
.entry:
 mov ax,[bp+DESC]
 mov dx,[es:di]
 and dx,0x7fff
 cmp dx,ax
 jne .next
 mov si,[bp+DESC]
 push cx
 push di
 push ds
 mov ax,0xa2ae
 mov ds,ax
 add di,2
 mov cx,8
.name:
 mov ax,[si]
 cmp [es:di],ax
 jne .different
 add si,2
 add di,2
 loop .name
 mov ax,[bp+LENGTH]
 cmp [es:di],ax
 jne .different
 mov ax,[bp+LENGTH+2]
 cmp [es:di+2],ax
 jne .different
 mov ax,[bp+BASE]
 cmp [es:di+4],ax
 jne .different
 mov ax,[bp+BASE+2]
 cmp [es:di+6],ax
 jne .different
 mov ax,[bp+STEREO]
 cmp [es:di+8],ax
 jne .different

 cmp word [es:di+10],0
 jne .view
 cmp word [es:di+12],0
 jne .view
 mov ax,[bp+LENGTH]
 cmp [es:di+14],ax
 jne .view
 mov ax,[bp+LENGTH+2]
 cmp [es:di+16],ax
 jne .view
 mov [bp+OVERVIEW_SLOT],di
.view:
 mov ax,[bp+VIEW_START]
 cmp [es:di+10],ax
 jne .different
 mov ax,[bp+VIEW_START+2]
 cmp [es:di+12],ax
 jne .different
 mov ax,[bp+VIEW_LENGTH]
 cmp [es:di+14],ax
 jne .different
 mov ax,[bp+VIEW_LENGTH+2]
 cmp [es:di+16],ax
 jne .different
 pop ds
 pop di
 pop cx
 call bpm_cache_fetch
 add di,36
 lea si,[bp+PEAKS]
 mov cx,PLOT_COLS
.copy:
 mov ax,[es:di]
 mov [ss:si],ax
 add di,2
 add si,2
 loop .copy
 mov word [bp+PENDING],0
 jmp .done
.different:
 pop ds
 pop di
 pop cx
.next:
 add di,CACHE_BYTES
 dec cx
 jnz .entry
 cmp word [bp+OVERVIEW_SLOT],0xffff
 je .done
 call cache_overview
.done:
 RESTORE
 ret

cache_overview:
 SAVE
 mov di,[bp+OVERVIEW_SLOT]
 sub di,18
 call bpm_cache_fetch
 add di,18

 push word [bp+VIEW_START]
 push word [bp+VIEW_START+2]
 push word [bp+VIEW_LENGTH]
 push word [bp+VIEW_LENGTH+2]
 mov ax,[bp+VIEW_START]
 mov dx,[bp+VIEW_START+2]
 mov si,[bp+VIEW_LENGTH]
 mov di,[bp+VIEW_LENGTH+2]
 mov word [bp+VIEW_START],0
 mov word [bp+VIEW_START+2],0
 push ax
 mov ax,[bp+LENGTH]
 mov [bp+VIEW_LENGTH],ax
 mov ax,[bp+LENGTH+2]
 mov [bp+VIEW_LENGTH+2],ax
 pop ax
 call coordinate
 sub bx,PLOT_X
 push bx
 add ax,si
 adc dx,di
 call coordinate
 sub bx,PLOT_X
 pop si
 sub bx,si
 mov di,bx
 xor cx,cx
.column:
 mov ax,cx
 mul di
 mov bx,PLOT_COLS-1
 div bx
 add ax,si
 shl ax,1
 mov bx,[bp+OVERVIEW_SLOT]
 add bx,18
 add bx,ax
 mov ax,[es:bx]
 mov bx,cx
 shl bx,1
 add bx,bp
 mov [ss:bx+PEAKS],ax
 inc cx
 cmp cx,PLOT_COLS
 jb .column
 pop word [bp+VIEW_LENGTH+2]
 pop word [bp+VIEW_LENGTH]
 pop word [bp+VIEW_START+2]
 pop word [bp+VIEW_START]
 mov word [bp+APPROX],1
 RESTORE
 ret

cache_store:
 SAVE
 mov ax,CACHE_SEG
 mov es,ax

 mov di,CACHE_START
 mov cx,CACHE_SLOTS
.same:
 mov ax,[es:di]
 cmp ax,0xffff
 je .next_same
 and ax,0x7fff
 cmp ax,[bp+DESC]
 jne .next_same
 mov ax,[bp+VIEW_START]
 cmp ax,[es:di+28]
 jne .next_same
 mov ax,[bp+VIEW_START+2]
 cmp ax,[es:di+30]
 jne .next_same
 mov ax,[bp+VIEW_LENGTH]
 cmp ax,[es:di+32]
 jne .next_same
 mov ax,[bp+VIEW_LENGTH+2]
 cmp ax,[es:di+34]
 jne .next_same
 jmp .slot
.next_same:
 add di,CACHE_BYTES
 loop .same

 mov di,CACHE_START
 mov cx,CACHE_SLOTS
.free:
 cmp word [es:di],0xffff
 je .slot
 add di,CACHE_BYTES
 loop .free
 mov ax,[es:4]
 cmp ax,CACHE_SLOTS
 jb .index
 xor ax,ax
.index:

 mov cx,CACHE_SLOTS
.search_zoom_slot:
 push ax
 mov dx,CACHE_BYTES
 mul dx
 add ax,CACHE_START
 mov di,ax
 pop ax
 cmp word [es:di],0xffff
 je .address
 cmp word [es:di+28],0
 jne .address
 cmp word [es:di+30],0
 jne .address
 mov dx,[es:di+18]
 cmp dx,[es:di+32]
 jne .address
 mov dx,[es:di+20]
 cmp dx,[es:di+34]
 jne .address
 inc ax
 cmp ax,CACHE_SLOTS
 jb .next_zoom_slot
 xor ax,ax
.next_zoom_slot:
 loop .search_zoom_slot

 cmp word [bp+ZOOM],0
 jne .uncached_detail
 mov dx,[bp+VIEW_START]
 or dx,[bp+VIEW_START+2]
 jnz .uncached_detail
 mov dx,[bp+VIEW_LENGTH]
 cmp dx,[bp+LENGTH]
 jne .uncached_detail
 mov dx,[bp+VIEW_LENGTH+2]
 cmp dx,[bp+LENGTH+2]
 je .address
.uncached_detail:
 RESTORE
 ret
.address:
 mov [es:4],ax
 inc word [es:4]
 cmp word [es:4],CACHE_SLOTS
 jb .head_ready
 mov word [es:4],0
.head_ready:
 mov cx,CACHE_BYTES
 mul cx
 add ax,CACHE_START
 mov di,ax
.slot:
 mov [bp+CACHE_SLOT],di
 mov word [es:di],0xffff
 add di,2
 mov si,[bp+DESC]
 push ds
 mov ax,0xa2ae
 mov ds,ax
 mov cx,8
.name:
 mov ax,[si]
 stosw
 add si,2
 loop .name
 pop ds
 mov ax,[bp+LENGTH]
 stosw
 mov ax,[bp+LENGTH+2]
 stosw
 mov ax,[bp+BASE]
 stosw
 mov ax,[bp+BASE+2]
 stosw
 mov ax,[bp+STEREO]
 stosw
 mov ax,[bp+VIEW_START]
 stosw
 mov ax,[bp+VIEW_START+2]
 stosw
 mov ax,[bp+VIEW_LENGTH]
 stosw
 mov ax,[bp+VIEW_LENGTH+2]
 stosw
 lea si,[bp+PEAKS]
 mov cx,PLOT_COLS
.copy:
 mov ax,[ss:si]
 stosw
 add si,2
 loop .copy
 call bpm_cache_store
 mov di,[bp+CACHE_SLOT]
 mov ax,[bp+DESC]
 cmp word [bp+BPM_MANUAL],0
 je .tempo_flagged
 or ax,0x8000
.tempo_flagged:
 mov [es:di],ax
.done:
 RESTORE
 ret

try_wave:
 SAVE
 cmp word [bp+STATUS],0
 jne .done
 cmp word [bp+PENDING],0
 je .done
 cmp byte [0x9757],0
 jne .done
 cmp byte [0xa7ae],0
 jne .done
 test byte [0xa7af],0x3f
 jnz .done
 call 0xcfc6:0x0d75
 or ax,ax
 jnz .done

 call 0xcfc6:0x0d93
 call 0xd1f7:0x0126
 or ax,ax
 jnz .done

 call 0xcfc6:0x0d75
 or ax,ax
 jnz .unlock
 cmp byte [0x9757],0
 jne .unlock
 cmp byte [0xa7ae],0
 jne .unlock
 test byte [0xa7af],0x3f
 jnz .unlock
 inc byte [0x9757]
 call scan_wave

 cmp word [bp+SCANKEY],0
 jne .restore_play
 cmp word [bp+LCDERR],0
 jne .restore_play
 cmp word [bp+COLUMN],PLOT_COLS
 jne .restore_play
 cmp word [bp+BPM_REQUEST],1
 jne .no_bpm_finish
 call bpm_finish
.no_bpm_finish:
 cmp word [bp+SCANKEY],0
 jne .restore_play
 call cache_store
 mov word [bp+PENDING],0
 mov word [bp+APPROX],0
.restore_play:
 mov word [bp+BPM_REQUEST],0

 call 0xd1f7:0x00e3
 dec byte [0x9757]
 call 0xd1f7:0x012f
 cmp word [bp+SCANKEY],0
 jne .done
 cmp word [bp+LCDERR],0
 jne .done
 cmp word [bp+COLUMN],PLOT_COLS
 jne .done
 call chop_wave_ready
 call redraw
 jmp .done
.unlock:
 call 0xd1f7:0x012f
.done:
 RESTORE
 ret

scan_wave_native:
 jmp wave_scan51
scan_wave_raw51:
 SAVE
 call bpm_begin
 cmp word [bp+STATUS],0
 jne .done
 cmp word [bp+VIEW_LENGTH+2],0
 jne .long
 cmp word [bp+VIEW_LENGTH],PLOT_COLS
 ja .long
 call scan_short
 jmp .done
 .long:

 mov word [bp+SHORT_INDEX],0
 mov word [bp+SHORT_FRAC],0
 mov word [bp+COLUMN],0
 mov word [bp+POSITION],0
 mov word [bp+POSITION+2],0
 mov word [bp+BOUNDARY],0
 mov word [bp+BOUNDARY+2],0
 mov word [bp+ERRORACC],0
 mov ax,[bp+VIEW_LENGTH+2]
 xor dx,dx
 mov cx,PLOT_COLS
 div cx
 mov [bp+QUOTIENT+2],ax
 mov ax,[bp+VIEW_LENGTH]
 div cx
 mov [bp+QUOTIENT],ax
 mov [bp+REMAINDER],dx
.column:
 mov word [bp+SHORT_SECOND],0
 mov word [bp+MINIMUM],32767
 mov word [bp+MAXIMUM],-32768
 mov ax,[bp+QUOTIENT]
 mov dx,[bp+QUOTIENT+2]
 add [bp+BOUNDARY],ax
 adc [bp+BOUNDARY+2],dx
 mov ax,[bp+REMAINDER]
 add [bp+ERRORACC],ax
 cmp word [bp+ERRORACC],PLOT_COLS
 jb .block
 sub word [bp+ERRORACC],PLOT_COLS
 add word [bp+BOUNDARY],1
 adc word [bp+BOUNDARY+2],0
.block:
 mov ax,[bp+BOUNDARY]
 mov dx,[bp+BOUNDARY+2]
 sub ax,[bp+POSITION]
 sbb dx,[bp+POSITION+2]
 mov cx,ax
 or cx,dx
 jz .draw_column
 cmp word [bp+SHORT_INDEX],0
 je .refill
 or dx,dx
 jnz .available
 cmp ax,[bp+SHORT_INDEX]
 jbe .size
.available:
 mov ax,[bp+SHORT_INDEX]
.size:
 mov [bp+BLOCK],ax
 mov word [bp+CHANNEL],0
.samples_channel:
 cmp word [bp+BPM_REQUEST],1
 jne .without_bpm
 call bpm_block
.without_bpm:
 push ds
 mov ax,0xa2ae
 mov ds,ax
 mov si,[bp+SHORT_FRAC]
 cmp word [bp+CHANNEL],0
 je .sample_at
 add si,0x3000
.sample_at:
 mov cx,[bp+BLOCK]
 mov bx,[bp+MINIMUM]
 mov di,[bp+MAXIMUM]
 mov dx,cx
 and dx,7
 shr cx,1
 shr cx,1
 shr cx,1
 jcxz .tail51
.unroll51:
 lodsw
 cmp ax,bx
 jl .low0_51
.resume0_51:
 cmp ax,di
 jg .high0_51
.next0_51:
 lodsw
 cmp ax,bx
 jl .low1_51
.resume1_51:
 cmp ax,di
 jg .high1_51
.next1_51:
 lodsw
 cmp ax,bx
 jl .low2_51
.resume2_51:
 cmp ax,di
 jg .high2_51
.next2_51:
 lodsw
 cmp ax,bx
 jl .low3_51
.resume3_51:
 cmp ax,di
 jg .high3_51
.next3_51:
 lodsw
 cmp ax,bx
 jl .low4_51
.resume4_51:
 cmp ax,di
 jg .high4_51
.next4_51:
 lodsw
 cmp ax,bx
 jl .low5_51
.resume5_51:
 cmp ax,di
 jg .high5_51
.next5_51:
 lodsw
 cmp ax,bx
 jl .low6_51
.resume6_51:
 cmp ax,di
 jg .high6_51
.next6_51:
 lodsw
 cmp ax,bx
 jl .low7_51
.resume7_51:
 cmp ax,di
 jg .high7_51
.next7_51:
 loop .unroll51
.tail51:
 mov cx,dx
 jcxz .samples_done51
.tail_sample51:
 lodsw
 cmp ax,bx
 jl .lowtail_51
.resumetail_51:
 cmp ax,di
 jg .hightail_51
.nexttail_51:
 loop .tail_sample51
 jmp .samples_done51
.low0_51:
 mov bx,ax
 jmp .resume0_51
.high0_51:
 mov di,ax
 jmp .next0_51
.low1_51:
 mov bx,ax
 jmp .resume1_51
.high1_51:
 mov di,ax
 jmp .next1_51
.low2_51:
 mov bx,ax
 jmp .resume2_51
.high2_51:
 mov di,ax
 jmp .next2_51
.low3_51:
 mov bx,ax
 jmp .resume3_51
.high3_51:
 mov di,ax
 jmp .next3_51
.low4_51:
 mov bx,ax
 jmp .resume4_51
.high4_51:
 mov di,ax
 jmp .next4_51
.low5_51:
 mov bx,ax
 jmp .resume5_51
.high5_51:
 mov di,ax
 jmp .next5_51
.low6_51:
 mov bx,ax
 jmp .resume6_51
.high6_51:
 mov di,ax
 jmp .next6_51
.low7_51:
 mov bx,ax
 jmp .resume7_51
.high7_51:
 mov di,ax
 jmp .next7_51
.lowtail_51:
 mov bx,ax
 jmp .resumetail_51
.hightail_51:
 mov di,ax
 jmp .nexttail_51
.samples_done51:
 mov [bp+MINIMUM],bx
 mov [bp+MAXIMUM],di
 pop ds
 cmp word [bp+CHANNEL],0
 jne .advance
 cmp word [bp+STEREO],0
 je .advance
 inc word [bp+CHANNEL]
 jmp .samples_channel
.advance:
 mov ax,[bp+SHORT_SECOND]
 sub ax,[bp+BLOCK]
 and ax,7
 mov [bp+SHORT_SECOND],ax
 mov ax,[bp+BLOCK]
 sub [bp+SHORT_INDEX],ax
 add [bp+POSITION],ax
 adc word [bp+POSITION+2],0
 shl ax,1
 add [bp+SHORT_FRAC],ax
 jmp .block
.refill:
 mov ax,[bp+VIEW_LENGTH]
 mov dx,[bp+VIEW_LENGTH+2]
 sub ax,[bp+POSITION]
 sbb dx,[bp+POSITION+2]
 or dx,dx
 jnz .full
 cmp ax,2048
 jbe .fill_size
.full:
 mov ax,2048
.fill_size:
 mov [bp+BLOCK],ax
 mov [bp+SHORT_INDEX],ax
 mov word [bp+SHORT_FRAC],0
 mov word [bp+CHANNEL],0
.read:
 mov ax,1
 push ax
 xor ax,ax
 push ax
 push word [bp+BLOCK]
 mov ax,[bp+BASE]
 mov dx,[bp+BASE+2]
 add ax,[bp+POSITION]
 adc dx,[bp+POSITION+2]
 add ax,[bp+VIEW_START]
 adc dx,[bp+VIEW_START+2]
 cmp word [bp+CHANNEL],0
 je .address
 add ax,[bp+LENGTH]
 adc dx,[bp+LENGTH+2]
.address:
 push dx
 push ax
 mov ax,0xa2ae
 push ax
 xor ax,ax
 cmp word [bp+CHANNEL],0
 je .destination
 mov ax,0x3000
.destination:
 push ax
 call 0xf800:0x2ff0
 add sp,14
 mov ax,[bp+CHANNEL]
 cmp ax,[bp+STEREO]
 jae .poll
 inc word [bp+CHANNEL]
 jmp .read
.poll:
 call scan_keyboard
 cmp word [bp+SCANKEY],0
 jne .done
 jmp .block
.draw_column:
 mov ax,[bp+MAXIMUM]
 call sample_to_y
 mov si,[bp+COLUMN]
 shl si,1
 mov [ss:bp+si+PEAKS],al
 mov ax,[bp+MINIMUM]
 call sample_to_y
 mov [ss:bp+si+PEAKS+1],al
 inc word [bp+COLUMN]
 cmp word [bp+COLUMN],PLOT_COLS
 jb .column
.done:
 RESTORE
 ret

wave_scan51_ready:
 mov [bp+W_SEG51],ax
 xor ax,ax
 mov [bp+W_VALID51],ax
 mov [bp+W_VALID51+2],ax
wave_scan51_scan:
 call scan_wave_raw51
 cmp byte [bp+W_ACTIVE51],1
 jne .restore
 call 0xb99a:0x172b
 mov byte [bp+W_ACTIVE51],0
.restore:
 pop word [bp-558]
 pop word [bp-600]
 pop ax
 ret

sample_to_y:
 push cx
 push dx
 push si
 xor si,si
 test ax,0x8000
 jz .positive
 inc si
 neg ax
.positive:
 mov cx,15
 mul cx
 add ax,16384
 adc dx,0
 mov cx,32768
 div cx
 or si,si
 jnz .negative
 neg ax
.negative:
 add ax,PLOT_ZERO
 pop si
 pop dx
 pop cx
 ret

sample_to_fixed:
 push cx
 push dx
 mov cx,15
 imul cx
 mov cx,128
 idiv cx
 neg ax
 add ax,PLOT_ZERO*256
 pop dx
 pop cx
 ret

scan_short:
 SAVE
 mov word [bp+COLUMN],0
 mov word [bp+CHANNEL],0
.channel:
 mov ax,1
 push ax
 xor ax,ax
 push ax
 push word [bp+VIEW_LENGTH]
 mov ax,[bp+BASE]
 mov dx,[bp+BASE+2]
 add ax,[bp+VIEW_START]
 adc dx,[bp+VIEW_START+2]
 cmp word [bp+CHANNEL],0
 je .address
 add ax,[bp+LENGTH]
 adc dx,[bp+LENGTH+2]
.address:
 push dx
 push ax
 mov ax,0xa2ae
 push ax
 xor ax,ax
 cmp word [bp+CHANNEL],0
 je .destination
 mov ax,[bp+VIEW_LENGTH]
 shl ax,1
.destination:
 push ax
 call 0xcf92:0x000c
 add sp,14
 call scan_keyboard
 cmp word [bp+SCANKEY],0
 jne .done
 mov ax,[bp+CHANNEL]
 cmp ax,[bp+STEREO]
 jae .interpolate
 inc word [bp+CHANNEL]
 jmp .channel
.interpolate:
 mov ax,0xa2ae
 mov es,ax
 mov ax,[bp+VIEW_LENGTH]
 dec ax
 mov [bp+SHORT_STEP],ax
 mov word [bp+SHORT_INDEX],0
 mov word [bp+SHORT_FRAC],0
.column:
 xor di,di
 call short_y
 mov [bp+SHORT_FIRST],ax
 mov [bp+SHORT_SECOND],ax
 cmp word [bp+STEREO],0
 je .store
 mov di,[bp+VIEW_LENGTH]
 shl di,1
 call short_y
 cmp ax,[bp+SHORT_FIRST]
 jae .lower
 mov [bp+SHORT_FIRST],ax
.lower:
 cmp ax,[bp+SHORT_SECOND]
 jbe .store
 mov [bp+SHORT_SECOND],ax
.store:
 mov si,[bp+COLUMN]
 shl si,1
 mov ax,[bp+SHORT_FIRST]
 mov [ss:bp+si+PEAKS],al
 mov ax,[bp+SHORT_SECOND]
 mov [ss:bp+si+PEAKS+1],al
 inc word [bp+COLUMN]
 cmp word [bp+COLUMN],PLOT_COLS
 jae .done
 mov ax,[bp+SHORT_STEP]
 add [bp+SHORT_FRAC],ax
 cmp word [bp+SHORT_FRAC],PLOT_COLS-1
 jb .poll
 sub word [bp+SHORT_FRAC],PLOT_COLS-1
 inc word [bp+SHORT_INDEX]
.poll:
 test word [bp+COLUMN],31
 jnz .column
 call scan_keyboard
 cmp word [bp+SCANKEY],0
 je .column
.done:
 RESTORE
 ret

short_y:
 push bx
 push cx
 push dx
 push si
 mov bx,[bp+SHORT_INDEX]
 shl bx,1
 add bx,di
 mov ax,[es:bx]
 call sample_to_fixed
 mov si,ax
 cmp word [bp+SHORT_FRAC],0
 je .round
 mov ax,[es:bx+2]
 call sample_to_fixed
 sub ax,si
 mov cx,[bp+SHORT_FRAC]
 imul cx
 mov cx,PLOT_COLS-1
 idiv cx
 add si,ax
.round:
 mov ax,si
 add ax,128
 mov cl,8
 shr ax,cl
 pop si
 pop dx
 pop cx
 pop bx
 ret

scan_keyboard:
 SAVE
 cmp word [bp+PAGE],0
 jne .chop_progress
 cmp word [bp+PENDING],0
 je .chop_progress
 cmp word [bp+APPROX],0
 jne .chop_progress
 call waiting_poll
.chop_progress:
 cmp word [bp+C_PROGRESS_MODE],2
 jne .keyboard
 call loading_tick
.keyboard:
 cmp word [0x12be],0
 je .done
 push ds
 mov ax,0xd69a
 push ax
 call 0xd6e0:0x001b
 add sp,4
 cmp al,'M'
 je .exit
 cmp al,0x75
 je .main
 cmp word [bp+PAGE],1
 jne .zoom_level
 cmp word [bp+C_VIEW],2
 je .detail_keys
.zoom_level:
 cmp word [bp+ZOOM],0
 je .global_keys
.detail_keys:
 cmp al,'P'
 je .done
 cmp al,'N'
 je .done
 cmp al,'h'
 je .done

 mov ah,1
 mov [bp+SCANKEY],ax
 jmp .done
.global_keys:

 cmp al,'L'
 je .exit
 cmp al,'S'
 jne .done
.main:
 mov al,'M'
.exit:
 xor ah,ah
 mov [bp+SCANKEY],ax
.done:
 RESTORE
 ret

graphics:
 SAVE
 mov ax,0x0012
 call lcd
 mov ax,0x0107
 call lcd
 mov ax,0x021d
 call lcd
 mov ax,0x033f
 call lcd
 mov ax,0x0800
 call lcd
 mov ax,0x0900
 call lcd
 RESTORE
 ret

lcd:
 push ax
 push bx
 push cx
 mov bx,ax
 mov cx,4096
.wait:
 in al,0xe2
 test al,0x80
 jz .ready
 loop .wait
 mov word [bp+LCDERR],1
 jmp .done
.ready:
 pushf
 cli
 in al,0xe2
 test al,0x80
 jnz .retry
 mov al,bh
 out 0xe2,al
 times 6 nop
 mov al,bl
 out 0xe0,al
 times 6 nop
 popf
 jmp .done
.retry:
 popf
 loop .wait
 mov word [bp+LCDERR],1
.done:
 pop cx
 pop bx
 pop ax
 ret

flush:
 SAVE
 mov word [bp+PLAY_X],0xffff
 cmp word [bp+LCDERR],0
 jne .done
 mov ax,0x0a00
 call lcd
 mov ax,0x0b00
 call lcd
 lea si,[bp+FRAME]
 mov cx,1920
.write:
 mov al,[ss:si]
 mov ah,12
 call lcd
 cmp word [bp+LCDERR],0
 jne .done
 inc si
 loop .write
 mov ax,0x0032
 call lcd
.done:
 RESTORE
 ret

pixel:
 push ax
 push bx
 push cx
 push dx
 push si
 cmp bx,240
 jae .done
 cmp dx,64
 jae .done
 mov si,bx
 and bx,7
 mov cx,bx
 mov bl,1
 shl bl,cl
 mov ax,dx
 mov cx,30
 mul cx
 mov cl,3
 shr si,cl
 add si,ax
 add si,bp
 or [ss:si+FRAME],bl
.done:
 pop si
 pop dx
 pop cx
 pop bx
 pop ax
 ret

clear_pixel:
 SAVE
 cmp bx,240
 jae .done
 cmp dx,64
 jae .done
 mov si,bx
 mov cx,bx
 and cx,7
 mov al,1
 shl al,cl
 not al
 push ax
 mov ax,dx
 mov cx,30
 mul cx
 mov cl,3
 shr si,cl
 add si,ax
 add si,bp
 pop ax
 and [ss:si+FRAME],al
.done:
 RESTORE
 ret

character:
 call 0xf800:0x7f44
 ret

text:

 push ax
.next:
 cmp bx,236
 jae .done
 mov al,[cs:si]
 inc si
 or al,al
 jz .done
 call character
 add bx,6
 jmp .next
.done:
 pop ax
 ret

number:

 SAVE
 mov cx,[bp+DISPLAY_SCALE]
 push ax
 mov ax,dx
 xor dx,dx
 div cx
 mov si,ax
 pop ax
 div cx
 mov dx,si
 lea di,[bp+NUMBER-1]
 mov cx,[bp+DISPLAY_DIGITS]
 add di,cx
.digit:
 push cx
 push ax
 mov ax,dx
 xor dx,dx
 mov cx,10
 div cx
 mov si,ax
 pop ax
 div cx
 add dl,'0'
 mov [ss:di],dl
 dec di
 mov dx,si
 pop cx
 loop .digit
 lea si,[bp+NUMBER]
 mov cx,[bp+DISPLAY_DIGITS]
 mov dx,46
.draw:
 mov al,[ss:si]
 call character
 add bx,6
 inc si
 cmp cx,7
 je .separator
 cmp cx,4
 jne .next
.separator:
 mov al,'.'
 call character
 add bx,6
.next:
 loop .draw
 RESTORE
 ret

redraw:
 cmp word [bp+PAGE],6
 je fx_draw
 cmp word [bp+PAGE],5
 je tempo_draw
 cmp word [bp+PAGE],3
 je sounds_draw
 cmp word [bp+PAGE],4
 je actions_draw
 cmp word [bp+PAGE],2
 je groups_draw
 cmp word [bp+PAGE],0
 jne chop_redraw
 call draw_frame
 call flush
 ret
draw_frame:
 SAVE
 call update_format
 mov ax,ss
 mov es,ax
 lea di,[bp+FRAME]
 xor ax,ax
 mov cx,960
 rep stosw
 cmp word [bp+COUNT],0
 je .normal
 cmp word [bp+PENDING],0
 je .normal
 cmp word [bp+APPROX],0
 jne .normal
 cmp byte [0xa7ae],0
 jne .normal
 test byte [0xa7af],0x3f
 jnz .normal
 call waiting_draw
 jmp .flush
.normal:
 call wave_frame
 xor bx,bx
 mov dx,1
 cmp word [bp+COUNT],0
 jne .name
 mov si,empty_header-$$
 call text
 jmp .name_done
.name:
 mov si,[bp+DESC]
 mov ax,0xa2ae
 mov es,ax
 mov cx,16
.name_char:
 mov al,[es:si]
 or al,al
 jz .name_done
 call character
 add bx,6
 inc si
 loop .name_char
.name_done:
 call bpm_draw
 call header_hint_position
 mov dx,1
 mov si,help_zoom_label-$$
 cmp word [bp+APPROX],0
 je .help_exact
 mov si,approx_help_label-$$
.help_exact:
 cmp word [bp+ZOOM_MODE],0
 je .zoom_hint
 mov si,active_zoom_label-$$
 cmp word [bp+APPROX],0
 je .zoom_hint
 mov si,approx_zoom_label-$$
.zoom_hint:
 cmp word [bp+PAGE],0
 jne .hint_ready
 cmp word [bp+FIELD],5
 jne .hint_ready
 cmp word [bp+ZOOM_MODE],0
 jne .hint_ready
 mov si,tempo_hint-$$
 mov bx,192
.hint_ready:
 call text
 cmp word [bp+ZOOM_MODE],0
 je .no_scale_header
 mov si,[bp+ZOOM]
 shl si,1
 shl si,1
 add si,zoom_values-$$
 call text
.no_scale_header:
.zoom_state:
 cmp word [bp+ZOOM_MODE],0
 je .pitch_header
 call header_hint_position
 dec bx
 xor dx,dx
 mov cx,240
 sub cx,bx
 mov di,9
 call invert_rect
.pitch_header:
 cmp word [bp+COUNT],0
 je .labels
 call draw_volume
 call draw_scale
 cmp word [bp+PENDING],0
 je .wave
 cmp word [bp+APPROX],0
 jne .wave

 mov bx,1
 mov dx,PLOT_ZERO
 mov cx,238
.clear_zero:
 call clear_pixel
 inc bx
 loop .clear_zero
 cmp byte [0xa7ae],0
 jne .deferred
 test byte [0xa7af],0x3f
 jnz .deferred
 call waiting_draw
 jmp .labels
.deferred:
 call wave_deferred_draw
 jmp .labels
.wave:
 mov bx,PLOT_X
.column:
 mov si,bx
 sub si,PLOT_X
 shl si,1
 mov dl,[ss:bp+si+PEAKS]
 xor dh,dh
 mov ax,[bp+PREV_TOP]
 call connect_curve
 mov [bp+PREV_TOP],dx
 mov dl,[ss:bp+si+PEAKS+1]
 xor dh,dh
 mov ax,[bp+PREV_BOTTOM]
 call connect_curve
 mov [bp+PREV_BOTTOM],dx
 mov ax,[bp+PREV_TOP]
 call vertical_segment
 inc bx
 cmp bx,PLOT_X+PLOT_COLS
 jb .column
.markers:

 mov ax,[bp+START]
 mov dx,[bp+START+2]
 call coordinate
 mov [bp+MARK_START],bx
 mov ax,[bp+END]
 mov dx,[bp+END+2]
 call coordinate
 mov [bp+MARK_END],bx
 mov cx,[bp+MARK_START]
 dec cx
 mov bx,1
 mov dx,10
 mov di,33
 call invert_rect
 mov bx,[bp+MARK_END]
 inc bx
 mov cx,239
 sub cx,bx
 call invert_rect
 mov ax,[bp+START]
 mov dx,[bp+START+2]
 call marker
 mov ax,[bp+END]
 mov dx,[bp+END+2]
 call marker
.labels:
 xor bx,bx
 mov dx,46
 mov si,start_label-$$
 call text
 mov bx,31
 mov ax,[bp+START]
 mov dx,[bp+START+2]
 cmp word [bp+DIGITS],0
 je .start_number
 cmp word [bp+FIELD],1
 jne .start_number
 call compose_number
.start_number:
 call number
.end_label:
 mov bx,96
 mov dx,46
 mov si,end_label-$$
.end_text:
 call text
 mov bx,120
 mov ax,[bp+END]
 mov dx,[bp+END+2]
.end_value:
 cmp word [bp+DIGITS],0
 je .end_number
 cmp word [bp+FIELD],2
 jne .end_number
 call compose_number
.end_number:
 call number
 call draw_pitch
 xor bx,bx
 mov dx,56
 mov si,wave_footer-$$
 call softkeys
 cmp word [bp+FIELD],3
 jne .not_pitch_box
 mov bx,215
 mov dx,44
 mov ax,[bp+C_TUNE]
 cmp word [bp+DIGITS],0
 je .pitch_width
 mov ax,[bp+DRAFT]
.pitch_width:
 call pitch_box_width
 mov di,11
 call outline
 jmp .flush
.not_pitch_box:
 cmp word [bp+FIELD],5
 jne .not_bpm_box
 call bpm_box
 jmp .flush
.not_bpm_box:
 cmp word [bp+FIELD],4
 jne .trim_box
 call volume_box
 jmp .flush
.trim_box:

 mov bx,31
 cmp word [bp+FIELD],1
 je .value_highlight
 mov bx,120
 cmp word [bp+FIELD],2
 je .value_highlight
 xor bx,bx
 xor dx,dx
 mov cx,96
 call invert
 jmp .flush
.value_highlight:
 mov cx,18
 mov ax,[bp+DISPLAY_DIGITS]
 sub ax,6
 jz .ordinary_group
 mov cx,6
 mul cx
 cmp word [bp+GROUP],0
 jne .prefix
 mov cx,ax
 jmp .value_y
.prefix:
 add bx,ax
 add bx,6
.ordinary_group:
 mov ax,[bp+GROUP]
 dec ax
 mov cx,24
 mul cx
 add bx,ax
 mov cx,18
.value_y:
 dec bx
 add cx,2
 mov dx,44
 mov di,11
 call outline
.flush:
 RESTORE
 ret

outline:
 SAVE
 push dx
 push di
 dec cx
 add cx,bx
.top_bottom:
 call pixel
 add dx,di
 dec dx
 call pixel
 sub dx,di
 inc dx
 inc bx
 cmp bx,cx
 jbe .top_bottom
 pop di
 pop dx
 RESTORE
 SAVE
 dec di
 add di,dx
.sides:
 call pixel
 add bx,cx
 dec bx
 call pixel
 sub bx,cx
 inc bx
 inc dx
 cmp dx,di
 jbe .sides
 RESTORE
 ret

coordinate:
 push ax
 push cx
 push dx
 push si
 push di
 mov bx,PLOT_X
 mov cx,[bp+VIEW_LENGTH]
 or cx,[bp+VIEW_LENGTH+2]
 jz .done
 sub ax,[bp+VIEW_START]
 sbb dx,[bp+VIEW_START+2]
 jc .done
 cmp dx,[bp+VIEW_LENGTH+2]
 ja .right
 jb .ratio
 cmp ax,[bp+VIEW_LENGTH]
 jb .ratio
.right:
 mov bx,PLOT_X+PLOT_COLS-1
 jmp .done
.ratio:

 mov [bp+MINY],ax
 mov [bp+MAXY],dx
 xor si,si
 xor di,di
 xor bx,bx
 mov cx,PLOT_COLS-1
.scale:
 add si,[bp+MINY]
 adc di,[bp+MAXY]
 cmp di,[bp+VIEW_LENGTH+2]
 jb .next
 ja .subtract
 cmp si,[bp+VIEW_LENGTH]
 jb .next
.subtract:
 sub si,[bp+VIEW_LENGTH]
 sbb di,[bp+VIEW_LENGTH+2]
 inc bx
.next:
 loop .scale
 add bx,PLOT_X
.done:
 pop di
 pop si
 pop dx
 pop cx
 pop ax
 ret

marker:
 SAVE
 sub ax,[bp+VIEW_START]
 sbb dx,[bp+VIEW_START+2]
 jc .done
 cmp dx,[bp+VIEW_LENGTH+2]
 ja .done
 jb .visible
 cmp ax,[bp+VIEW_LENGTH]
 ja .done
.visible:
 add ax,[bp+VIEW_START]
 adc dx,[bp+VIEW_START+2]
 call coordinate
 mov dx,10
.line:
 dec bx
 call clear_pixel
 add bx,2
 call clear_pixel
 dec bx
 call pixel
 inc dx
 cmp dx,43
 jb .line
.done:
 RESTORE
 ret

wave_frame:
 SAVE
 xor bx,bx
.horizontal:
 mov dx,9
 call pixel
 mov dx,43
 call pixel
 inc bx
 cmp bx,240
 jb .horizontal
 mov dx,10
.vertical:
 xor bx,bx
 call pixel
 mov bx,239
 call pixel
 inc dx
 cmp dx,43
 jb .vertical
 mov bx,1
 mov dx,PLOT_ZERO
.zero:
 call pixel
 inc bx
 cmp bx,239
 jb .zero
 RESTORE
 ret

connect_curve:
 SAVE
 cmp bx,PLOT_X
 je .first
 mov di,dx
 mov si,ax
 add ax,dx
 shr ax,1
 mov cx,ax
 dec bx
 mov dx,si
 call vertical_segment
 inc bx
 mov dx,cx
 mov ax,di
 call vertical_segment
 jmp .done
.first:
 call pixel
.done:
 RESTORE
 ret

vertical_segment:
 call 0xf800:0x2f6a
 ret

invert:
 push di
 mov di,8
 call invert_rect
 pop di
 ret

invert_rect:
 SAVE
 or cx,cx
 jz .done
 or di,di
 jz .done
.row:
 push bx
 push cx
.column:

 push ax
 push cx
 push dx
 push si
 cmp bx,240
 jae .skip
 cmp dx,64
 jae .skip
 mov si,bx
 mov cx,bx
 and cx,7
 mov al,1
 shl al,cl
 push ax
 mov ax,dx
 mov cx,30
 mul cx
 mov cl,3
 shr si,cl
 add si,ax
 add si,bp
 pop ax
 xor [ss:si+FRAME],al
.skip:
 pop si
 pop dx
 pop cx
 pop ax
 inc bx
 loop .column
 pop cx
 pop bx
 inc dx
 dec di
 jnz .row
.done:
 RESTORE
 ret

%include 'ui10.asm'
%include 'ui11.asm'
%include 'edge_nav.asm'
%include 'chop13.asm'
%include 'bpm.asm'
%include 'lazy14.asm'
%include 'tempo14.asm'
%include 'fx_bridge.asm'
%include 'manual41.asm'
%include 'tempo_request53.asm'
rom_bank_end:
times 0xb210-($-$$) db 0xff
%include 'bpm14.asm'
%include 'persistent.asm'
%include 'input.asm'
%include 'cursor.asm'
%include 'chop_core.asm'
%include 'chop_ui.asm'
%include 'loading.asm'
%include 'groups.asm'
%include 'chop_extra.asm'
%include 'manual24.asm'
%include 'integration.asm'
wave_scan51:
 push ax
 mov word [bp+W_ACTIVE51],0
 push word [bp-600]
 push word [bp-558]
 cmp word [bp+VIEW_LENGTH+2],0
 jne .borrow
 cmp word [bp+VIEW_LENGTH],32768
 jb wave_scan51_scan
.borrow:
 call 0xb99a:0x1728
 or ax,ax
 jnz wave_scan51_scan
 mov byte [bp+W_ACTIVE51],1
 mov ax,0x4000
 cmp word [bp-558],1
 je wave_scan51_ready
 mov ax,0x5200
 jmp wave_scan51_ready

%include 'fx_leaf.asm'
%include 'sounds.asm'

title: db 'WAVE R11A',0
zoom_label: db 'x',0
zoom_mode_label: db 'ZOOM +/-',0
overview_label: db 'OVERVIEW',0
sample_units: db 'SMP',0
units_ten: db 'x10',0
units_hundred: db 'x100',0
zoom_values: db '1',0,0,0,'2',0,0,0,'4',0,0,0,'8',0,0,0,'16',0,0,'32',0,0,'64',0,0,'128',0,'256',0
waiting: db 'PROCESSING',0
no_sound: db 'NO SOUND - LOAD A SAMPLE',0
start_label: db 'START',0
end_label: db 'END',0
keys: db ' START      END       PLAY      MENU',0
font: incbin 'font.bin'
module_end:

help_zoom_label: db 'H:ZOOM',0
active_zoom_label: db '+/-x',0

empty_header: db 'NO SOUND',0

approx_help_label: db 'H~ZOOM',0
approx_zoom_label: db '+/-~',0
