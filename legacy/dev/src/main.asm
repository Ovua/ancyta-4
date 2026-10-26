bits 16
cpu 186
org 0
%define MODSEG 0xfbb0
%define ACTIVE 8
%define VALID 10
%define OLDVEC 12
%define EXITKEY 16
%define FOCUS 20
%define SHADOW 32
%define FB 352
%define PREV 2272
%define SIZE 8192
%define NEXTID 4192
%define QHEAD 4194
%define QTAIL 4196
%define QOVER 4198
%define REQUESTS 4200
%define NOTICE 4202
%define NOTICETIME 4204
%define JSLOT 4206
%define JSEQ 4208
%define JOURNAL 4224
%define OLDMAP 4992
%define PENDING 6784
%define QUEUE 7040
jmp entry
times 16-($-$$) db 0x90
jmp poll_hook
times 32-($-$$) db 0x90
jmp lcd_gate
times 48-($-$$) db 0x90
jmp int43_hook
times 64-($-$$) db 0x90
jmp idle0
times 80-($-$$) db 0x90
jmp idle1
times 96-($-$$) db 0x90
jmp new_note_hook
times 112-($-$$) db 0x90
jmp old_note_hook
times 128-($-$$) db 0x90
jmp complete_note_hook
times 144-($-$$) db 0x90
jmp short_note_hook
times 160-($-$$) db 0x90
jmp copy_old_hook
times 176-($-$$) db 0x90
jmp copy_direct_hook
times 192-($-$$) db 0x90
jmp move_hook
times 208-($-$$) db 0x90
jmp help_key
times 224-($-$$) db 0x90
jmp live_od_gate
times 240-($-$$) db 0x90
jmp application_entry
times 256-($-$$) db 0x90
jmp application_int43
times 272-($-$$) db 0x90
jmp extra_input
times 288-($-$$) db 0x90
jmp extra_footer
times 304-($-$$) db 0x90
jmp mixer_menu
times 320-($-$$) db 0x90
jmp mixer_dispatch
times 336-($-$$) db 0x90
jmp mute_pad_gate
times 352-($-$$) db 0x90
jmp groups_entry
times 368-($-$$) db 0x90
jmp group_allocate
times 384-($-$$) db 0x90
jmp pad_select_mode
times 400-($-$$) db 0x90
jmp preview_capture
times 416-($-$$) db 0x90
jmp preview_stop
times 432-($-$$) db 0x90
jmp preview_active
times 448-($-$$) db 0x90
jmp preview_position
times 464-($-$$) db 0x90
jmp native_page
times 480-($-$$) db 0x90
jmp preview_position_live
times 496-($-$$) db 0x90
jmp custom_page_mode
times 512-($-$$) db 0x90
jmp filter_context_mode
times 528-($-$$) db 0x90
jmp preview_filter_init

times 544-($-$$) db 0x90
call group_context
retf

entry:
 call 0xf000:0x0d5a
 push bp
 sub sp,SIZE
 mov bp,sp
 pusha
 push ds
 push es
 push ss
 pop es
 mov di,bp
 xor ax,ax
 mov cx,SIZE/2
 cld
 rep stosw
 mov byte [bp+4220],1
 mov byte [bp+4218],1
 mov byte [bp],0xea
 mov word [bp+1],48
 mov word [bp+3],MODSEG
 mov word [bp+5],0x414d
 xor ax,ax
 mov es,ax
 mov ax,[es:0x10c]
 mov [bp+OLDVEC],ax
 mov ax,[es:0x10e]
 mov [bp+OLDVEC+2],ax
 push es
 les di,[bp+OLDVEC]
 cmp word [es:di+3],MODSEG
 jne .settings_done
 cmp word [es:di+5],0x4143
 jne .settings_done
 mov al,[es:di+16]
 mov [bp+4218],al
 mov al,[es:di+17]
 mov [bp+4220],al
.settings_done:
 pop es
 pushf
 cli
 mov [es:0x10c],bp
 mov [es:0x10e],ss
 popf
 call 0xc303:0x0004
 mov [bp+EXITKEY],ax
 call restore_text
 xor ax,ax
 mov es,ax
 pushf
 cli
 mov ax,[bp+OLDVEC]
 mov [es:0x10c],ax
 mov ax,[bp+OLDVEC+2]
 mov [es:0x10e],ax
 popf
 pop es
 pop ds
 popa
 mov ax,[bp+EXITKEY]
 lea sp,[bp+SIZE]
 pop bp
 retf

context:
 xor di,di
 mov es,di
 les di,[es:0x10c]
 cmp word [es:di+3],MODSEG
 jne .bad
 cmp word [es:di+5],0x414d
 jne .bad
 mov ax,es
 mov bx,ss
 cmp ax,bx
 jne .bad
 clc
 ret
.bad:
 stc
 ret

poll_hook:
 pushf
 pusha
 push ds
 push es
 call context
 jc .done
 mov bp,di
 call render
.done:
 pop es
 pop ds
 popa
 popf
 cmp word [bp-2],0
 jne .exit
 jmp 0xc303:0x02b0
.exit:
 jmp 0xc303:0x0bc6

context_lcd:
 xor di,di
 mov es,di
 les di,[es:0x10c]
 cmp word [es:di+3],MODSEG
 jne .bad
 cmp word [es:di+5],0x414d
 jne .bad
 clc
 ret
.bad:
 stc
 ret

lcd_gate:
 pushf
 pusha
 push es
 call group_context
 jc .main
 cmp byte [es:di+200],1
 je .suppressed
.main:
 call context_lcd
 jc .native
 cmp word [es:di+ACTIVE],0
 je .native
.suppressed:
 pop es
 popa
 popf
 jmp 0xf800:0x1874
.native:
 pop es
 popa
 popf
 push ax
.wait:
 in al,0xe2
 and al,0x80
 jnz .wait
 jmp 0xf800:0x1861

idle0:
 call idle_render
 test word [es:bx+2],0xffff
 jmp 0xd6e0:0x000e
idle1:
 call idle_render
 test word [es:bx+2],0xffff
 jmp 0xd6e0:0x002f
idle_render:
 pushf
 pusha
 push ds
 push es
 call group_context
 jc .done
 call 0x7800:0x40
 call context
 jc .done
 cmp word [es:di+ACTIVE],0
 je .done
 call 0x6c00:0x12c0
 jc .done
 mov bp,di

 call journal_idle
 call help_idle
 call undo_idle
 call render
.done:
 pop es
 pop ds
 popa
 popf
 ret

int43_hook:
 sti
 pushf
 pusha
 push ds
 push es
 mov si,ax
 call context
 jc .done

 cmp si,5
 je .save
 cmp si,6
 je .return_saved
 jmp .done
.save:
 cmp word [es:di+24],0
 jne .nested
 cmp word [es:di+ACTIVE],0
 je .done
.nested:
 inc word [es:di+24]
 jmp .restore
.return_saved:
 pop es
 pop ds
 popa
 popf
 pushf
 call 0xf800:0x16aa
 pushf
 pusha
 push ds
 push es
 call context
 jc .saved_done
 cmp word [es:di+24],0
 je .saved_done
 dec word [es:di+24]
 jnz .saved_done
 mov bp,di
 call render
.saved_done:
 pop es
 pop ds
 popa
 popf
 iret
.restore:
 mov bp,di
 call restore_text
.done:
 pop es
 pop ds
 popa
 popf
 jmp 0xf800:0x16aa

restore_text:
 pusha
 push ds
 cmp word [bp+ACTIVE],0
 je .done
 mov word [bp+ACTIVE],0
 mov word [bp+VALID],0
 mov ax,0x003c
 call lcd_write
 mov ax,0x0175
 call lcd_write
 mov ax,0x0227
 call lcd_write
 mov ax,0x033f
 call lcd_write
 mov ax,0x0407
 call lcd_write
 mov ax,0x0800
 call lcd_write
 mov ax,0x0900
 call lcd_write
 mov ax,0x0a00
 call lcd_write
 mov ax,0x0b00
 call lcd_write
 mov ax,0x0040
 mov ds,ax
 mov si,0x662b
 mov cx,320
.text:
 lodsb
 mov ah,0x0c
 call lcd_write
 loop .text
 mov ax,[0x68ab]
 mov ah,0x0a
 call lcd_write
 mov ax,[0x68ab]
 mov al,ah
 mov ah,0x0b
 call lcd_write
 mov byte [0x68af],0xff
.done:
 pop ds
 popa
 ret

render:
 pusha
 push ds
 push es
 call group_context
 jc .graphics65
 cmp byte [es:di+203],0
 je .graphics65
 call restore_text
 jmp .done
.graphics65:
 mov ax,0x7400
 mov es,ax
 cmp word [es:0x3a5c],1
 je .done
 mov ax,0x8010
 mov ds,ax
 les di,[0x7d7b]
 mov ax,[es:di+1]
 mov dx,[es:di+3]
 call 0x6c00:0x1200
 xor bx,bx
 cmp ax,[bp+FOCUS]
 jne .changed
 cmp dx,[bp+FOCUS+2]
 je .focus
.changed:
 inc bx
.focus:
 mov [bp+FOCUS],ax
 mov [bp+FOCUS+2],dx
 mov al,[0x974f]
 cmp al,[bp+26]
 je .status_same
 inc bx
.status_same:
 mov [bp+26],al
 mov al,[0x81cf]
 cmp al,[bp+27]
 je .tc_same
 inc bx
.tc_same:
 mov [bp+27],al
 xor ax,ax
 cmp byte [bp+4216],0
 je .live_status
 mov al,[0xa7af]
 and al,0x3f
 cmp al,0x10
 jne .live_off
 cmp byte [0xa7ae],10
 jne .live_off
 mov al,1
 jmp .live_status
.live_off:
 xor ax,ax
.live_status:
 cmp al,[bp+4214]
 je .live_same
 inc bx
.live_same:
 mov [bp+4214],al
 mov ax,[bp+NOTICE]
 cmp ax,[bp+4212]
 je .notice_same
 inc bx
.notice_same:
 mov [bp+4212],ax
 mov ax,0x40
 mov ds,ax
 mov si,0x662b
 lea di,[bp+SHADOW]
 push ss
 pop es
 mov cx,320
.copy:
 lodsb
 cmp al,[es:di]
 je .same
 inc bx
.same:
 stosb
 loop .copy
 cmp word [bp+ACTIVE],0
 je .redraw
 or bx,bx
 jnz .redraw
 jmp .done
.redraw:
 lea di,[bp+FB]
 xor ax,ax
 mov cx,960
 rep stosw
 mov bx,0
 mov dx,0
 mov cx,240
 mov si,24
 call rectangle
 mov bx,0
 mov dx,25
 mov cx,240
 mov si,29
 call rectangle
 mov bx,3
 mov dx,2
 mov si,msg_title
 mov ah,5
 call text
 xor bx,bx
 mov bl,[bp+27]
 cmp bx,9
 jbe .tc_valid
 mov bx,10
.tc_valid:
 shl bx,1
 mov si,[cs:bx+tc_labels]
 mov bx,99
 call text
 mov bx,[bp+NOTICE]
 or bx,bx
 jz .record_status
 cmp bx,3
 ja .record_status
 dec bx
 shl bx,1
 mov si,[cs:bx+notice_labels]
 mov bx,177
 call text
 jmp .track_heading
.record_status:
 cmp byte [bp+4214],0
 je .ready_status
 mov bx,177
 mov si,msg_live_od
 call text
 jmp .track_heading
.ready_status:
 cmp byte [bp+26],0
 je .track_heading
 mov bx,177
 mov si,msg_ready
 call text
.track_heading:
 mov bx,3
 mov dx,27
 mov si,msg_track
 mov ah,5
 call text

 mov si,runs
.run:
 mov di,[cs:si]
 cmp di,0xffff
 je .footer
 xor cx,cx
 mov cl,[cs:si+2]
 xor bx,bx
 mov bl,[cs:si+3]
 xor dx,dx
 mov dl,[cs:si+4]
 mov ah,[cs:si+5]
 push si
.cell:
 mov al,[ss:bp+di+SHADOW]
 call character
 call field_cell
 inc di
 add bx,6
 loop .cell
 pop si
 add si,6
 jmp .run
.footer:
 mov bx,0
 mov dx,55
 mov cx,59
 mov si,9
 call rectangle
 mov bx,60
 call rectangle
 mov bx,120
 call rectangle
 mov bx,180
 call rectangle
 mov bx,3
 mov dx,57
 mov si,msg_track_on
 mov ah,5
 call text
 mov bx,66
 mov si,msg_solo
 call text
 mov bx,96
 mov di,298
 mov cx,3
.solo:
 mov al,[ss:bp+di+SHADOW]
 call character
 inc di
 add bx,6
 loop .solo
 mov bx,132
 mov si,msg_previous
 call text
 mov bx,192
 mov si,msg_next
 call text
 cmp word [bp+ACTIVE],0
 jne .flush
 mov word [bp+ACTIVE],1
 mov ax,0x0032
 call lcd_write
 mov ax,0x0107
 call lcd_write
 mov ax,0x021d
 call lcd_write
 mov ax,0x033f
 call lcd_write
 mov ax,0x0800
 call lcd_write
 mov ax,0x0900
 call lcd_write
.flush:
 xor di,di
 mov bx,0xffff
 mov cx,1920
.byte:
 mov al,[ss:bp+di+FB]
 cmp word [bp+VALID],0
 je .different
 cmp al,[ss:bp+di+PREV]
 je .next
.different:
 cmp bx,di
 je .write
 mov ax,di
 mov ah,0x0a
 call lcd_write
 mov ax,di
 mov al,ah
 mov ah,0x0b
 call lcd_write
 mov bx,di
.write:
 mov al,[ss:bp+di+FB]
 mov ah,0x0c
 call lcd_write
 jc .lcd_failed
 mov [ss:bp+di+PREV],al
 inc bx
.next:
 inc di
 loop .byte
 mov word [bp+VALID],1
 jmp .done
.lcd_failed:
 mov word [bp+VALID],0
 mov word [bp+ACTIVE],0
.done:
 pop es
 pop ds
 popa
 ret

field_cell:
 pusha
 mov ax,di
 mov cl,40
 div cl
 cmp al,[bp+FOCUS]
 jne .done
 cmp ah,[bp+FOCUS+1]
 jb .done
 sub ah,[bp+FOCUS+1]
 cmp ah,[bp+FOCUS+3]
 jae .done
 dec dx
 mov si,8
.row:
 push bx
 mov cx,6
.col:
 call invert_pixel
 inc bx
 loop .col
 pop bx
 inc dx
 dec si
 jnz .row
.done:
 popa
 ret

rectangle:
 pusha
 push dx
 push bx
.h:
 call pixel
 add dx,si
 dec dx
 call pixel
 sub dx,si
 inc dx
 inc bx
 loop .h
 pop bx
 pop dx
 popa
 pusha
.v:
 call pixel
 add bx,cx
 dec bx
 call pixel
 sub bx,cx
 inc bx
 inc dx
 dec si
 jnz .v
 popa
 ret

text:
 pusha
.next:
 mov al,[cs:si]
 inc si
 or al,al
 jz .done
 call character
 add bx,6
 jmp .next
.done:
 popa
 ret
character:
 pusha
 cmp al,'a'
 jb .case_ok
 cmp al,'z'
 ja .case_ok
 sub al,32
.case_ok:
 cmp al,32
 jb .done
 cmp al,126
 ja .done
 mov cl,ah
 xor ah,ah
 sub ax,32
 mov si,6
 push dx
 mul si
 pop dx
 mov si,ax
 mov di,6
 cmp cl,5
 jne .row
 add si,570
 dec di
.row:
 mov al,[cs:si+font]
 inc si
 push bx
 mov cx,5
.bit:
 test al,16
 jz .skip
 call pixel
.skip:
 shl al,1
 inc bx
 loop .bit
 pop bx
 inc dx
 dec di
 jnz .row
.done:
 popa
 ret
pixel:
 pusha
 cmp bx,240
 jae .done
 cmp dx,64
 jae .done
 mov si,bx
 and bx,7
 mov cx,bx
 mov bl,1
 shl bl,cl
 shr si,3
 mov ax,dx
 mov cx,30
 mul cx
 add si,ax
 or [ss:bp+si+FB],bl
.done:
 popa
 ret
invert_pixel:
 pusha
 cmp bx,240
 jae .done
 cmp dx,64
 jae .done
 mov si,bx
 and bx,7
 mov cx,bx
 mov bl,1
 shl bl,cl
 shr si,3
 mov ax,dx
 mov cx,30
 mul cx
 add si,ax
 xor [ss:bp+si+FB],bl
.done:
 popa
 ret
lcd_write:
 call 0xb99a:0xfc8
 ret

tc_labels dw tc_off,tc_off,tc_off,tc_4,tc_4t,tc_8,tc_8t,tc_16,tc_16t,tc_32,tc_unknown
tc_off db 'TC:OFF',0
tc_4 db 'TC:1/4',0
tc_4t db 'TC:1/4T',0
tc_8 db 'TC:1/8',0
tc_8t db 'TC:1/8T',0
tc_16 db 'TC:1/16',0
tc_16t db 'TC:1/16T',0
tc_32 db 'TC:1/32',0
tc_unknown db 'TC:--',0
msg_ready db 'REC READY',0
msg_title db 'PLAY/RECORD',0
msg_track db 'TRACK DATA',0
msg_track_on db 'TK ON/OFF',0
msg_solo db 'SOLO:',0
msg_previous db 'TRACK-',0
msg_next db 'TRACK+',0
runs:
 dw 40
 db 23,3,8,6
 dw 64
 db 9,147,8,6
 dw 74
 db 5,207,8,6
 dw 80
 db 9,3,16,6
 dw 92
 db 8,69,16,6
 dw 104
 db 15,147,16,6
 dw 145
 db 15,150,27,5
 dw 160
 db 23,3,33,6
 dw 184
 db 9,141,33,6
 dw 194
 db 6,201,33,6
 dw 200
 db 23,3,40,6
 dw 224
 db 8,141,40,6
 dw 233
 db 7,195,40,6
 dw 246
 db 13,3,47,5
 dw 261
 db 11,165,47,5
 dw 0xffff
font: incbin 'mainfont.bin'

%include 'journal_hooks.asm'
%include 'journal.asm'
%include 'help.asm'

notice_labels: dw msg_undone,msg_no_undo,msg_history_reset
msg_undone: db "UNDONE",0
msg_no_undo: db "NO UNDO",0
msg_history_reset: db "UNDO RESET",0

msg_live_od: db "LIVE OD:ON",0
%include 'live_od.asm'
%include 'settings.asm'

%include 'track_mute.asm'

%include "groups.asm"

%include "native_page.asm"

custom_page_mode:
 push dx
 push es
 push di
 mov dx,ax
 call group_context
 jc .done
 mov [es:di+200],dl
.done:
 pop di
 pop es
 pop dx
 retf

filter_context_mode:
 push dx
 push es
 push di
 mov dx,ax
 call settings_context
 jc .absent
 cmp dx,2
 je .read
 mov [es:di+201],dl
.read:
 xor ax,ax
 mov al,[es:di+201]
 jmp .done
.absent:
 xor ax,ax
.done:
 pop di
 pop es
 pop dx
 retf

preview_filter_init:
 push bp
 mov bp,sp
 push word [bp+8]
 push word [bp+6]
 call 0xcf55:0x01d9
 add sp,4
 pushf
 pusha
 push ds
 push es
 call group_context
 jc .done
 cmp byte [es:di+192],1
 jne .done
 xor ax,ax
 mov al,[es:di+202]
 cmp ax,35
 jb .done
 cmp ax,98
 ja .done
 mov cx,24
 mul cx
 les si,[0xe5f9]
 add si,ax
 add si,0xfcf6
 lds di,[ss:bp+6]
 mov bx,14
 mov cx,5
.copy:
 mov al,[es:bx+si]
 mov [bx+di],al
 inc bx
 loop .copy
 mov al,[es:si+22]
 mov [di+22],al
.done:
 pop es
 pop ds
 popa
 popf
 pop bp
 retf

times 0x2880-($-$$) db 0xff
call character
retf
times 0x2890-($-$$) db 0xff
call pixel
retf
times 0x28a0-($-$$) db 0xff
call rectangle
retf
times 0x28b0-($-$$) db 0xff
call lcd_write
retf
times 0x28c0-($-$$) db 0xff
jmp help_native

times 0x28d0-($-$$) db 0xff
call context
retf
times 0x28e0-($-$$) db 0xff
call journal_clear
mov word [bp+QHEAD],0
mov word [bp+QTAIL],0
mov word [bp+QOVER],0
retf
