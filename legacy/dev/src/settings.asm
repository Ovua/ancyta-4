application_entry:
 call 0xf000:0x0d3a
 push bp
 sub sp,16
 mov bp,sp
 pusha
 push ds
 push es
 call 0xf000:0x0d42
 call 0xb99a:0x9d0
 call 0xf000:0x0d66
 call 0xf000:0x3f42
 jnc .ram_checked
 call 0xf000:0x0d62
.bad_ram:
 sti
 hlt
 jmp .bad_ram
.ram_checked:
 call 0xf000:0x0d4a
 mov ax,0x6a52
 mov es,ax
 xor di,di
 xor ax,ax
 mov cx,3440
 cld
 rep stosw
 mov byte [es:0],0xea
 mov word [es:1],256
 mov word [es:3],MODSEG
 mov word [es:5],0x4143
 mov word [es:16],0x0101
 xor ax,ax
 mov es,ax
 mov ax,[es:0x10c]
 mov [bp+8],ax
 mov ax,[es:0x10e]
 mov [bp+10],ax
 pushf
 cli
 mov word [es:0x10c],0
 mov word [es:0x10e],0x6a52
 popf
 call 0xf000:0x0d52
 call 0xc425:0x0009
 mov [bp+12],ax
 xor ax,ax
 mov es,ax
 pushf
 cli
 mov ax,[bp+8]
 mov [es:0x10c],ax
 mov ax,[bp+10]
 mov [es:0x10e],ax
 popf
 pop es
 pop ds
 popa
 mov ax,[bp+12]
 lea sp,[bp+16]
 pop bp
 retf
application_int43:
 jmp 0xf800:0x16aa
settings_context:
 xor ax,ax
 mov es,ax
 les di,[es:0x10c]
 cmp word [es:di+3],MODSEG
 jne .bad
 cmp word [es:di+5],0x4143
 jne .bad
 clc
 ret
.bad:
 stc
 ret
extra_input:
 push bp
 mov bp,sp
 push word [bp+6]
 call 0xb060:0x035d
 add sp,2
 cmp ax,0x7a
 jne .not_settings
 call settings_menu
 jmp .done
.not_settings:
 cmp ax,0x79
 jne .done
 call quick_menu
.done:
 pop bp
 retf
extra_footer:
 push cs
 push word msg_extra_footer
 call 0xb1b1:0x005b
 add sp,4
 retf
settings_menu:
 push bp
 push bx
 push cx
 push dx
 push si
 push di
 push ds
 push es
 call settings_context
 jc .unavailable
 mov bp,di
 call 0xb1b1:0x004f
 call 0x6c00:0xe0
.draw:
 mov ax,1
 int 0x43
 mov bx,0x0001
 mov si,msg_settings
 call settings_text
 mov bx,0x0201
 mov si,msg_help_option
 call settings_text
 mov si,msg_classic
 cmp byte [es:bp+17],0
 je .help_value
 mov si,msg_tap_undo
.help_value:
 mov bx,0x0216
 call settings_text
 mov bx,0x0401
 mov si,msg_live_option
 call settings_text
 mov si,msg_off
 cmp byte [es:bp+16],0
 je .live_value
 mov si,msg_on
.live_value:
 mov bx,0x0416
 call settings_text
 call 0x6c00:0x1c60
 mov bx,0x0601
 mov si,msg_session
 call settings_text
 mov bx,0x0700
 mov si,msg_settings_footer
 call settings_text
 call 0xfbb0:464
.wait:
 call 0xd6e0:0x0000
 cmp ax,0x78
 je .help_toggle
 cmp ax,0x79
 je .live_toggle
 cmp ax,0x7a
 je .display_toggle65
 cmp ax,0x75
 je .back
 cmp ax,0x4d
 je .exit_command
 cmp ax,0x41
 jb .wait
 cmp ax,0x4f
 ja .wait
 jmp .exit_command
.help_toggle:
 xor byte [es:bp+17],1
 jmp .draw
.live_toggle:
 xor byte [es:bp+16],1
 jmp .draw
.display_toggle65:
 xor byte [es:bp+203],1
 jmp .draw
.back:
 xor ax,ax
.exit_command:
 push ax
 call 0x6c00:0xf0
 call 0xb1b1:0x0055
 pop ax
 jmp .return
.unavailable:
 xor ax,ax
.return:
 pop es
 pop ds
 pop di
 pop si
 pop dx
 pop cx
 pop bx
 pop bp
 ret
settings_text:
 push ax
 push bx
 push si
 mov ax,3
 int 0x43
.next:
 mov bl,[cs:si]
 inc si
 or bl,bl
 jz .done
 mov ax,4
 int 0x43
 jmp .next
.done:
 pop si
 pop bx
 pop ax
 ret
msg_extra_footer: db '<Do it>   <Quick>    <Ancyta>',0
msg_settings: db 'ANCYTA / CONTROLS',0
msg_help_option: db 'HELP in Main:',0
msg_classic: db 'CLASSIC',0
msg_tap_undo: db 'TAP UNDO',0
msg_live_option: db 'Live Overdub:',0
msg_on: db 'ON',0
msg_off: db 'OFF',0
msg_session: db 'Session settings / reset on power-off',0
msg_settings_footer: db 'UNDO      LIVE OD   DISPLAY   BACK',0
