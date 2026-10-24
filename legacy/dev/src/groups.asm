group_context:
 xor ax,ax
 mov es,ax
 les di,[es:0x10c]
 cmp word [es:di+3],MODSEG
 jne .bad
 cmp word [es:di+5],0x414d
 jne .app
 les di,[es:di+OLDVEC]
.app:
 cmp word [es:di+3],MODSEG
 jne .bad
 cmp word [es:di+5],0x4143
 jne .bad
 clc
 ret
.bad:
 stc
 ret

group_allocate:
 push bp
 mov bp,sp
 pushf
 pusha
 push ds
 push es

 cmp byte [bp+14],0xff
 jne .native
 mov ax,[bp+10]
 cmp ax,1
 jb .native
 cmp ax,16
 ja .native
 call group_context
 jc .native
 xor si,si
.voice:
 mov bx,si
 shl bx,2
 add bx,di
 mov ax,[0xe5f9]
 cmp ax,[es:bx+32]
 jne .next
 mov ax,[0xe5fb]
 cmp ax,[es:bx+34]
 jne .next
 xor ax,ax
 mov al,[si+0xe599]
 cmp ax,35
 jb .next
 cmp ax,98
 ja .next
 mov bx,di
 add bx,si
 mov al,[es:bx+160]
 cmp al,[bp+10]
 jne .next
 push es
 push di
 push si
 call 0xd21f:0x0008
 add sp,2
 pop di
 pop es
.next:
 inc si
 cmp si,32
 jb .voice
.native:
 pop es
 pop ds
 popa
 popf
 push word [bp+14]
 push word [bp+12]
 push word [bp+10]
 push word [bp+8]
 push word [bp+6]
 call 0xcf37:0x0002
 lea sp,[bp]
 pushf
 pusha
 push es
 mov si,ax
 cmp si,32
 jae .done
 call group_context
 jc .done
 mov bx,si
 shl bx,2
 add bx,di
 mov ax,[0xe5f9]
 mov [es:bx+32],ax
 mov ax,[0xe5fb]
 mov [es:bx+34],ax
 mov bx,di
 add bx,si
 mov ax,[bp+10]
 cmp ax,1
 jb .no_group
 cmp ax,16
 jbe .group_saved
.no_group:
 xor ax,ax
.group_saved:
 mov [es:bx+160],al

 mov cx,si
 and cx,15
 mov dx,1
 shl dx,cl
 mov bx,si
 shr bx,4
 shl bx,1
 add bx,di
 not dx
 and [es:bx+194],dx
 not dx
 cmp byte [es:di+192],1
 jne .done
 or [es:bx+194],dx
.done:
 pop es
 popa
 popf
 pop bp
 retf

group_note:
 push ax
 push dx
 mov dx,24
 mul dx
 les bx,[0xe5f9]
 add bx,ax
 sub bx,0x30a
 pop dx
 pop ax
 ret

groups_entry:
 push bp
 mov bp,sp
 sub sp,64
 pusha
 push ds
 push es
 mov ax,0x8010
 mov ds,ax
 mov word [bp-22],0
 mov word [bp-24],0
 mov word [bp-26],0
 mov word [bp-2],1
 mov word [bp-4],1
 mov word [bp-20],0
 mov word [bp-6],35
 mov word [bp-8],0
 mov word [bp-10],0
 xor ax,ax
 mov al,[0x7664]
 mov [bp-14],ax
 mov byte [0x7664],0
 call group_context
 jc .leave_main
 mov byte [es:di+18],0
.draw:
 call group_draw
.wait:
 push word -1
 call 0xbde3:0x000e
 add sp,2
 push ax
 xor ax,ax
 mov al,[0xd6a2]
 cmp ax,[bp-18]
 je .same_bank
 call group_draw
.same_bank:
 pop ax
 cmp word [bp-8],0
 jne .confirm
 cmp al,'N'
 je .wait
 cmp al,'D'
 je .select_pad
 cmp al,'0'
 jb .not_digit
 cmp al,'9'
 jbe .digit
.not_digit:
 cmp al,13
 je .numeric_enter
 mov word [bp-22],0
 cmp al,'<'
 je .left
 cmp al,'>'
 je .right
 cmp al,'^'
 je .up
 cmp al,'!'
 je .down
 cmp al,0x1c
 je .plus
 cmp al,0x1d
 je .minus
 cmp al,'+'
 je .plus
 cmp al,'-'
 je .minus
 cmp al,0x78
 je .all
 cmp al,0x79
 je .clear
 cmp al,0x7a
 je .undo
 cmp al,0x75
 je .back
 cmp al,'M'
 je .leave_main
 cmp al,'A'
 jb .wait
 cmp al,'O'
 ja .wait
 jmp .exit
.select_pad:
 xor ax,ax
 mov al,[0xd6ac]
 and ax,15
 mov [bp-20],ax
 jmp .draw
.digit:
 cmp word [bp-22],2
 jae .wait
 sub al,'0'
 xor ah,ah
 mov dx,ax
 mov ax,[bp-24]
 cmp word [bp-22],0
 jne .append
 xor ax,ax
.append:
 imul ax,ax,10
 add ax,dx
 mov [bp-24],ax
 inc word [bp-22]
 jmp .draw
.numeric_enter:
 cmp word [bp-22],0
 je .pad
 mov word [bp-22],0
 mov ax,[bp-24]
 cmp ax,1
 jb .draw
 cmp ax,16
 ja .draw
 mov [bp-2],ax
 jmp .draw
.confirm:
 cmp al,0x75
 je .cancel
 cmp al,'M'
 je .leave_main
 cmp al,13
 jne .wait
 cmp word [bp-8],2
 je .clear_yes
 mov word [bp-8],0
 jmp .set_group
.cancel:
 mov word [bp-8],0
 jmp .draw
.pad:
 xor ax,ax
 mov al,[0xd6a2]
 add ax,[bp-20]
 push ax
 call 0xd9f2:0x000c
 add sp,2
 cmp ax,35
 jb .wait
 cmp ax,98
 ja .wait
 mov [bp-6],ax
 call group_note
 mov al,[es:bx+7]
 cmp al,35
 jb .toggle
 mov word [bp-8],1
 jmp .draw
.toggle:
 cmp al,[bp-2]
 jne .set_group
 mov dx,34
 jmp .write
.set_group:
 mov dx,[bp-2]
.write:
 mov word [bp-26],0
 mov ax,[bp-6]
 call group_note
 mov [bp-10],ax
 mov al,[es:bx+7]
 mov [bp-12],al
 mov [es:bx+7],dl
 jmp .draw
.plus:
 cmp word [bp-2],16
 jae .wait
 inc word [bp-2]
 jmp .draw
.minus:
 cmp word [bp-2],1
 jbe .wait
 dec word [bp-2]
 jmp .draw
.left: mov ax,-1
 jmp .move
.right: mov ax,1
 jmp .move
.up: mov ax,4
 jmp .move
.down: mov ax,-4
.move:
 add ax,[bp-20]
 cmp ax,15
 ja .wait
 mov [bp-20],ax
 jmp .draw
.clear:
 mov word [bp-8],2
 jmp .draw
.clear_yes:
 mov ax,35
.clear_loop:
 call group_note
 mov dl,[bp-2]
 cmp [es:bx+7],dl
 jne .clear_next
 mov byte [es:bx+7],34
.clear_next:
 inc ax
 cmp ax,98
 jbe .clear_loop
 mov word [bp-10],0
 mov word [bp-8],0
 jmp .draw
.all:
 call 0xb99a:0x1320
 jmp .draw
.undo:
 cmp word [bp-26],0
 je .single_undo
 call 0xb99a:0x13e0
 jmp .draw
.single_undo:
 mov ax,[bp-10]
 or ax,ax
 jz .wait
 call group_note
 mov al,[bp-12]
 mov [es:bx+7],al
 mov word [bp-10],0
 jmp .draw
.back:
 xor ax,ax
 jmp .exit
.leave_main:
 mov ax,'M'
.exit:
 mov [bp-16],ax
 xor ax,ax
 int 0x43
 call group_context
 jc .restore
 mov byte [es:di+18],0
.restore:
 mov ax,[bp-14]
 mov [0x7664],al
 pop es
 pop ds
 popa
 mov ax,[bp-16]
 leave
 retf

group_draw:
 pusha
 push es
 xor ax,ax
 mov al,[0xd6a2]
 mov [bp-18],ax
 mov ax,1
 int 0x43
 mov bx,0x0001
 mov si,msg_groups
 call settings_text
 mov bx,0x0012
 mov si,msg_group_label
 call settings_text
 mov ax,[bp-2]
 cmp word [bp-22],0
 je .number_ready
 mov ax,[bp-24]
.number_ready:
 call mute_number
 mov bx,0x0020
 mov si,msg_group_bank
 call settings_text
 mov al,[0xd6a2]
 shr al,4
 add al,'A'
 mov bl,al
 mov ax,4
 int 0x43
 mov bx,0x0101
 mov si,msg_group_assign
 cmp word [bp-4],0
 je .mode
 mov si,msg_group_play
.mode:
 call settings_text
 xor di,di
.cell:

 mov ax,di
 xor dx,dx
 mov cx,4
 div cx
 mov bh,5
 sub bh,al
 mov ax,dx
 mov cl,10
 mul cl
 inc ax
 mov bl,al
 mov ax,3
 int 0x43
 mov bl,' '
 cmp di,[bp-20]
 jne .cursor
 mov bl,'>'
.cursor:
 mov ax,4
 int 0x43
 mov ax,di
 inc ax
 call mute_number
 mov bl,':'
 mov ax,4
 int 0x43
 xor ax,ax
 mov al,[0xd6a2]
 add ax,di
 push ax
 call 0xd9f2:0x000c
 add sp,2
 cmp ax,35
 jb .empty
 cmp ax,98
 ja .empty
 call group_note
 xor ax,ax
 mov al,[es:bx+7]
 cmp ax,1
 jb .off
 cmp ax,16
 ja .off
 cmp al,[bp-2]
 jne .number
 mov bl,' '
 push ax
 mov ax,4
 int 0x43
 pop ax
.number:
 call mute_number
 jmp .next
.off:
 mov si,msg_group_off
 call mute_string
 jmp .next
.empty:
 mov si,msg_absent
 call mute_string
.next:
 inc di
 cmp di,16
 jb .cell
 mov bx,0x0601
 mov si,msg_group_hint
 call settings_text
 mov bx,0x0700
 mov si,msg_group_footer
 cmp word [bp-4],0
 je .footer
 mov si,msg_group_editfooter
.footer:
 call settings_text
 cmp word [bp-8],0
 je .done
 mov bx,0x0600
 mov si,msg_group_replace
 cmp word [bp-8],1
 je .question
 mov si,msg_group_clear
.question:
 call settings_text
 mov bx,0x0700
 mov si,msg_group_confirm
 call settings_text
.done:
 call 0xfbb0:464
 pop es
 popa
 ret
msg_groups: db 'MUTE GROUPS',0
msg_group_label: db 'GROUP:',0
msg_group_bank: db 'BANK:',0
msg_group_assign: db 'EDIT: TAP PADS TO ADD/REMOVE',0
msg_group_play: db 'PAD: SELECT/PLAY  ENTER: ADD/REMOVE',0
msg_group_off: db '--',0
msg_group_hint: db 'WHEEL: GROUP  ENTER: MEMBER',0
msg_group_footer: db 'ALL       CLEAR     UNDO      BACK',0
msg_group_editfooter: db 'ALL       CLEAR     UNDO      BACK',0
msg_group_replace: db 'Replace legacy Cutoff 1 on this pad.   ',0
msg_group_clear: db 'Remove all members of this group.     ',0
msg_group_confirm: db 'ENTER: CONFIRM                [Cancel]',0

quick_menu:
 push bp
 mov bp,sp
 push bx
 push si
 call 0xb1b1:0x004f
 call 0x6c00:0xe0
 mov ax,1
 int 0x43
 mov bx,0x0001
 mov si,msg_quick_title
 call settings_text
 mov bx,0x0201
 mov si,msg_quick_groups
 call settings_text
 mov bx,0x0301
 mov si,msg_quick_chop
 call settings_text
 mov bx,0x0401
 mov si,msg_quick_assign
 call settings_text
 mov bx,0x0501
 mov si,msg_quick_disk
 call settings_text
 mov bx,0x0700
 mov si,msg_quick_footer
 call settings_text
 call 0xfbb0:464
.wait:
 push word -1
 call 0xbde3:0x000e
 add sp,2
 cmp al,0x78
 je .groups
 cmp al,0x79
 je .chop
 cmp al,0x7a
 je .assign
 cmp al,0x75
 je .disk
 cmp al,'D'
 je .wait
 cmp al,'N'
 je .wait
 cmp al,'A'
 jb .wait
 cmp al,'O'
 ja .wait
 push ax
 call 0x6c00:0xf0
 call 0xb1b1:0x0055
 pop ax
 jmp .done
.groups:
 call 0x6c00:0xf0
 call 0xb1b1:0x0055
 call 0xf100:32
 jmp .done
.chop:
 call 0x6c00:0xf0
 call 0xb1b1:0x0055
 call 0xf100:0
 jmp .done
.assign:
 call 0x6c00:0xf0
 call 0xb1b1:0x0055
 call 0x7800:0x70
 jmp .done
.disk:
 call 0x6c00:0xf0
 call 0xb1b1:0x0055
 mov ax,'F'
.done:
 pop si
 pop bx
 pop bp
 ret
msg_quick_title: db 'QUICK TOOLS / ANCYTA',0
msg_quick_groups: db 'F1  PROGRAM / PAD ASSIGN',0
msg_quick_chop: db 'F2  WAVEFORM / CHOP',0
msg_quick_assign: db 'F3  LINKED PATTERNS',0
msg_quick_disk: db 'F4  DISK LOAD / SAVE',0
msg_quick_footer: db 'PROGRAM   CHOP      PATTERN   DISK',0

pad_select_mode:
 pushf
 pusha
 push es
 mov dx,ax
 call group_context
 jc .done
 mov [es:di+18],dl
.done:
 pop es
 popa
 popf
 retf

preview_capture:
 pusha
 push es
 mov dx,ax
 call group_context
 jc .done
 mov [es:di+192],dl
 mov byte [es:di+202],0
 cmp dl,1
 jne .done
 mov ax,[ss:bp-5466]
 cmp ax,35
 jb .done
 cmp ax,98
 ja .done
 mov dx,ax
 push es
 push di
 call group_note
 mov al,[ss:bp-4]
 cmp [es:bx],al
 pop di
 pop es
 jne .done
 mov [es:di+202],dl
.done:
 pop es
 popa
 retf
preview_stop:
 pusha
 push es
 call group_context
 jc .done
 xor si,si
.loop:
 call preview_test_voice
 jz .next
 push es
 push di
 push si
 call 0xd21f:8
 add sp,2
 pop di
 pop es
.next:
 inc si
 cmp si,32
 jb .loop
 mov word [es:di+194],0
 mov word [es:di+196],0
.done:
 pop es
 popa
 retf
preview_active:
 push bx
 push cx
 push dx
 push si
 push di
 push es
 call group_context
 jc .none
 xor si,si
.loop:
 cmp byte [si+0xe599],255
 je .next
 call preview_test_voice
 jnz .yes
.next:
 inc si
 cmp si,32
 jb .loop
.none:
 xor ax,ax
 jmp .done
.yes:
 mov ax,1
.done:
 pop es
 pop di
 pop si
 pop dx
 pop cx
 pop bx
 retf
preview_test_voice:
 mov cx,si
 and cx,15
 mov dx,1
 shl dx,cl
 mov bx,si
 shr bx,4
 shl bx,1
 add bx,di
 test [es:bx+194],dx
 ret

preview_position:
 push bp
 xor bp,bp
 jmp preview_position_common
preview_position_live:
 push bp
 mov bp,1
preview_position_common:
 push bx
 push cx
 push si
 push di
 push es
 call group_context
 jc .none
 xor si,si
 or bp,bp
 jz .voice
 mov si,31
.voice:
 cmp byte [si+0xe599],255
 je .next
 call preview_test_voice
 jnz .read
.next:
 or bp,bp
 jnz .reverse
 inc si
 cmp si,32
 jb .voice
 jmp .none
.reverse:
 dec si
 jns .voice
.none:
 stc
 jmp .done
.read:
 pushf
 cli
 mov ax,si
 out 0x60,ax
 mov di,3
.retry:
 in ax,0x64
 mov bx,ax
 in ax,0x66
 and ax,15
 mov cx,ax
 in ax,0x62
 mov si,ax
 in ax,0x64
 cmp ax,bx
 je .stable
 dec di
 jnz .retry
.stable:

 mov dx,cx
 mov ax,bx
 mov cx,4
.shift:
 shl ax,1
 rcl dx,1
 loop .shift
 mov cl,12
 shr si,cl
 or ax,si
 popf
 clc
.done:
 pop es
 pop di
 pop si
 pop cx
 pop bx
 pop bp
 retf
