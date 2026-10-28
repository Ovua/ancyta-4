%define G_GROUP -390
%define G_BANK -388
%define G_PAD -386
%define G_FOCUS -384
%define G_CONFIRM -382
%define G_UNDO -380
%define G_PROGRAM -378
%define G_SNAPSHOT -800
%define GROUP_OWNERS 0x7f40

group_voice_hook:
 push bp
 mov bp,sp
 pushf
 SAVE
 mov ax,CACHE_SEG
 mov es,ax
 cmp word [es:0],0x5756
 jne .native
 cmp word [es:2],0x3035
 jne .native
 cmp byte [bp+14],0xff
 jne .native
 mov ax,[bp+10]
 dec ax
 cmp ax,15
 ja .native
 xor si,si
.voice:
 mov bx,si
 shl bx,1
 cmp word [bx+0xe450],0
 je .next
 mov bx,si
 shl bx,1
 shl bx,1
 add bx,si
 add bx,GROUP_OWNERS
 mov ax,[0xe5f9]
 cmp ax,[es:bx]
 jne .next
 mov ax,[0xe5fb]
 cmp ax,[es:bx+2]
 jne .next
 mov al,[bp+10]
 cmp al,[es:bx+4]
 jne .next
 push si
 push es
 push si
 call 0xd21f:0x0008
 add sp,2
 pop es
 pop si
.next:
 inc si
 cmp si,32
 jb .voice
.native:
 RESTORE
 popf
 push word [bp+14]
 push word [bp+12]
 push word [bp+10]
 push word [bp+8]
 push word [bp+6]
 call 0xcf37:0x0002
 lea sp,[bp]
 pushf
 SAVE
 mov si,ax
 cmp si,32
 jae .done
 mov ax,CACHE_SEG
 mov es,ax
 cmp word [es:0],0x5756
 jne .done
 cmp word [es:2],0x3035
 jne .done
 mov bx,si
 shl bx,1
 shl bx,1
 add bx,si
 add bx,GROUP_OWNERS
 mov ax,[0xe5f9]
 mov [es:bx],ax
 mov ax,[0xe5fb]
 mov [es:bx+2],ax
 mov ax,[bp+10]
 cmp ax,1
 jb .off
 cmp ax,16
 jbe .store
.off:
 xor ax,ax
.store:
 mov [es:bx+4],al
.done:
 RESTORE
 popf
 pop bp
 retf

groups_open:

 cmp word [bp+PAGE],1
 jne .not_chop
 call chop_stop
.not_chop:
 call pad_gate_off
 mov word [bp+DIGITS],0
 mov word [bp+PAGE],2
 mov word [bp+G_GROUP],1
 mov word [bp+G_BANK],0
 mov word [bp+G_PAD],0
 mov word [bp+G_FOCUS],0
 mov word [bp+G_CONFIRM],0
 mov word [bp+G_UNDO],0
 mov word [bp+DIGITS],0
 mov ax,[0xe5f9]
 mov dx,[0xe5fb]
 mov [bp+G_PROGRAM],ax
 mov [bp+G_PROGRAM+2],dx
 jmp chop_refresh

groups_key:
 cmp al,'h'
 je input_wait
 cmp al,'H'
 je input_wait
 cmp al,'P'
 je input_wait
 cmp al,'N'
 je input_wait
 cmp al,'M'
 je groups_main
 cmp al,0x75
 je groups_back
 mov dx,[0xe5f9]
 cmp dx,[bp+G_PROGRAM]
 jne groups_back
 mov dx,[0xe5fb]
 cmp dx,[bp+G_PROGRAM+2]
 jne groups_back
 or dx,[bp+G_PROGRAM]
 jz input_wait
 cmp word [bp+G_CONFIRM],0
 jne .confirm
 cmp al,'D'
 je .pad
 cmp al,0x78
 je .all
 cmp al,0x79
 je .clear
 cmp al,0x7a
 je .undo
 cmp al,13
 je .enter
 cmp al,'>'
 je .right
 cmp al,'<'
 je .left
 cmp al,'^'
 je .up
 cmp al,'!'
 je .down
 cmp al,'+'
 je .plus
 cmp al,0x1c
 je .plus
 cmp al,0xf1
 je .plus
 cmp al,'-'
 je .minus
 cmp al,0x1d
 je .minus
 cmp al,0xf2
 je .minus
 cmp al,'0'
 jb input_wait
 cmp al,'9'
 ja input_wait
 cmp word [bp+G_FOCUS],0
 jne input_wait
 cmp word [bp+DIGITS],2
 jae input_wait
 sub al,'0'
 xor ah,ah
 mov si,ax
 xor ax,ax
 cmp word [bp+DIGITS],0
 je .digit
 mov ax,[bp+DRAFT]
.digit:
 mov cx,10
 mul cx
 add ax,si
 mov [bp+DRAFT],ax
 inc word [bp+DIGITS]
 cmp ax,1
 jb input_wait
 cmp ax,16
 ja input_wait
 mov [bp+G_GROUP],ax
 jmp chop_refresh
.pad:
 mov al,[0xd6ac]
 and ax,15
 mov [bp+G_PAD],ax
 xor ax,ax
 mov al,[0xd6a2]
 mov cl,4
 shr ax,cl
 and ax,3
 mov [bp+G_BANK],ax
 mov word [bp+G_FOCUS],2
 jmp chop_refresh
.plus:
 mov si,1
 jmp .adjust
.minus:
 mov si,-1
.adjust:
 mov word [bp+DIGITS],0
 lea bx,[bp+G_GROUP]
 mov cx,16
 mov dx,1
 cmp word [bp+G_FOCUS],1
 jne .value
 lea bx,[bp+G_BANK]
 mov cx,3
 xor dx,dx
.value:
 mov ax,[ss:bx]
 add ax,si
 cmp ax,dx
 jl input_wait
 cmp ax,cx
 jg input_wait
 mov [ss:bx],ax
 jmp chop_refresh
.right:
 mov si,1
 jmp .horizontal
.left:
 mov si,-1
.horizontal:
 mov word [bp+DIGITS],0
 cmp word [bp+G_FOCUS],2
 je .move
 mov word [bp+G_FOCUS],0
 jmp chop_refresh
.up:
 mov word [bp+DIGITS],0
 cmp word [bp+G_FOCUS],2
 jne input_wait
 cmp word [bp+G_PAD],12
 jae .header
 mov si,4
 jmp .move
.down:
 mov word [bp+DIGITS],0
 cmp word [bp+G_FOCUS],2
 je .below
 mov word [bp+G_FOCUS],2
 mov word [bp+G_PAD],12
 jmp chop_refresh
.below:
 mov si,-4
.move:
 mov ax,[bp+G_PAD]
 add ax,si
 cmp ax,15
 ja input_wait
 mov [bp+G_PAD],ax
 jmp chop_refresh
.header:
 mov word [bp+G_FOCUS],0
 jmp chop_refresh
.enter:
 cmp word [bp+DIGITS],0
 je .member
 mov word [bp+DIGITS],0
 jmp chop_refresh
.member:
 mov ax,[bp+G_BANK]
 mov cl,4
 shl ax,cl
 add ax,[bp+G_PAD]
 call group_pad_record
 jc input_wait
 cmp byte [es:bx+7],35
 jb .toggle
 mov word [bp+G_CONFIRM],1
 jmp chop_refresh
.toggle:
 call groups_snapshot
 call group_selected_record
 mov al,[bp+G_GROUP]
 cmp [es:bx+7],al
 jne .write
 mov al,34
.write:
 mov [es:bx+7],al
 jmp chop_refresh
.all:
 mov word [bp+G_CONFIRM],2
 xor si,si
.check:
 mov ax,[bp+G_BANK]
 mov cl,4
 shl ax,cl
 add ax,si
 call group_pad_record
 jc input_wait
 cmp byte [es:bx+7],35
 jae chop_refresh
 inc si
 cmp si,16
 jb .check
 jmp .all_yes
.clear:
 mov word [bp+G_CONFIRM],3
 jmp chop_refresh
.confirm:
 cmp al,13
 jne input_wait
 cmp word [bp+G_CONFIRM],2
 je .all_yes
 cmp word [bp+G_CONFIRM],3
 je .clear_yes
 mov word [bp+G_CONFIRM],0
 call groups_snapshot
 call group_selected_record
 mov al,[bp+G_GROUP]
 jmp .write
.all_yes:
 mov word [bp+G_CONFIRM],0
 call groups_snapshot
 xor si,si
.fill:
 mov ax,[bp+G_BANK]
 mov cl,4
 shl ax,cl
 add ax,si
 call group_pad_record
 jc .next_fill
 mov al,[bp+G_GROUP]
 mov [es:bx+7],al
.next_fill:
 inc si
 cmp si,16
 jb .fill
 jmp chop_refresh
.clear_yes:
 mov word [bp+G_CONFIRM],0
 call groups_snapshot
 mov si,35
.remove:
 mov ax,si
 call group_note_record
 mov al,[bp+G_GROUP]
 cmp [es:bx+7],al
 jne .next_remove
 mov byte [es:bx+7],34
.next_remove:
 inc si
 cmp si,99
 jb .remove
 jmp chop_refresh
.undo:
 cmp word [bp+G_UNDO],0
 je input_wait
 xor si,si
.restore:
 mov ax,si
 add ax,35
 call group_note_record
 mov al,[ss:bp+si+G_SNAPSHOT]
 mov [es:bx+7],al
 inc si
 cmp si,64
 jb .restore
 mov word [bp+G_UNDO],0
 jmp chop_refresh

group_selected_record:
 mov ax,[bp+G_BANK]
 mov cl,4
 shl ax,cl
 add ax,[bp+G_PAD]
group_pad_record:
 push ax
 call 0xd9f2:0x000c
 add sp,2
 cmp ax,35
 jb .bad
 cmp ax,98
 ja .bad
 call group_note_record
 clc
 ret
.bad:
 stc
 ret
group_note_record:
 push dx
 mov dx,24
 mul dx
 les bx,[bp+G_PROGRAM]
 add bx,ax
 sub bx,0x30a
 pop dx
 ret
groups_snapshot:
 SAVE
 xor si,si
.note:
 mov ax,si
 add ax,35
 call group_note_record
 mov al,[es:bx+7]
 mov [ss:bp+si+G_SNAPSHOT],al
 inc si
 cmp si,64
 jb .note
 mov word [bp+G_UNDO],1
 RESTORE
 ret
groups_back:
 cmp word [bp+G_CONFIRM],0
 je .leave
 mov word [bp+G_CONFIRM],0
 jmp chop_refresh
.leave:
 mov ax,CACHE_SEG
 mov es,ax
 cmp byte [es:8],1
 jne .wave
 mov word [bp+EXITKEY],0x75
 jmp leave_wave
.wave:
 mov word [bp+PAGE],0
 mov word [bp+DIGITS],0
 jmp chop_refresh
groups_main:
 mov word [bp+PAGE],0
 mov word [bp+DIGITS],0
 jmp main_exit

groups_draw:
 SAVE
 call clear_frame
 mov bx,2
 mov dx,1
 mov si,groups_title-$$
 call text
 mov bx,108
 mov si,groups_group-$$
 call text
 mov ax,[bp+G_GROUP]
 call chop_small_number
 mov bx,192
 mov si,groups_bank-$$
 call text
 mov ax,[bp+G_BANK]
 add al,'A'
 call character
 mov bx,2
 mov dx,9
 mov si,groups_help-$$
 call text
 mov ax,[bp+G_PROGRAM]
 or ax,[bp+G_PROGRAM+2]
 jz .footer
 xor di,di
.pad:
 mov ax,di
 and ax,3
 mov cx,60
 mul cx
 mov bx,ax
 add bx,4
 mov ax,di
 mov cl,2
 shr ax,cl
 mov cx,8
 mul cx
 mov dx,ax
 add dx,18
 push bx
 push dx
 mov ax,di
 and ax,3
 mov si,ax
 mov ax,di
 and ax,12
 mov cx,12
 sub cx,ax
 add si,cx
 mov ax,[bp+G_BANK]
 mov cl,4
 shl ax,cl
 add ax,si
 push ax
 inc ax
 call chop_small_number
 mov al,':'
 call character
 add bx,6
 pop ax
 push bx
 push dx
 push si
 call group_pad_record
 mov ax,0
 jc .off
 mov al,[es:bx+7]
 cmp ax,16
 jbe .off
 xor ax,ax
.off:
 pop si
 pop dx
 pop bx
 call chop_small_number
 pop dx
 pop bx
 cmp word [bp+G_FOCUS],2
 jne .next
 cmp si,[bp+G_PAD]
 jne .next
 dec bx
 dec dx
 push di
 mov cx,46
 mov di,9
 call outline
 pop di
.next:
 inc di
 cmp di,16
 jb .pad
 cmp word [bp+G_FOCUS],2
 je .footer
 mov bx,143
 mov cx,14
 cmp word [bp+G_FOCUS],0
 je .outline
 mov bx,221
 mov cx,8
.outline:
 xor dx,dx
 mov di,9
 call outline
.footer:
 mov si,groups_footer-$$
 call softkeys
 cmp word [bp+G_CONFIRM],0
 je .flush

 mov ax,ss
 mov es,ax
 lea di,[bp+FRAME+270]
 xor ax,ax
 mov cx,120
 rep stosw
 mov bx,2
 mov dx,9
 mov si,groups_replace-$$
 cmp word [bp+G_CONFIRM],3
 jne .question
 mov si,groups_clear-$$
.question:
 call text
.flush:
 call flush
 RESTORE
 ret
groups_title: db 'MUTE GROUPS',0
groups_group: db 'GROUP:',0
groups_bank: db 'BANK:',0
groups_help: db 'PAD: PLAY/SELECT  ENTER: MEMBER',0
groups_footer: db 'ALL',0,'CLEAR',0,'UNDO',0,'BACK',0
groups_replace: db 'REPLACE CUTOFF 1? ENTER:YES F4:NO',0
groups_clear: db 'CLEAR GROUP? ENTER:YES F4:NO',0
