mixer_menu:
 push cs
 push word msg_mixer_menu
 call 0xb1b1:0x005b
 add sp,4
 retf
mixer_dispatch:
 cmp bx,5
 jne .native
 call track_mute
 mov dl,al
 jmp 0xc4c8:0x0094
.native:
 cmp bx,4
 ja .return
 jmp 0xc4c8:0x0062
.return:
 jmp 0xc4c8:0x0094

track_mute:
 push bp
 mov bp,sp
 sub sp,64
 pusha
 push ds
 push es
 mov ax,0x8010
 mov ds,ax
 xor ax,ax
 mov al,[0xa7b4]
 mov [bp-8],ax
 mov al,[0x7664]
 mov [bp-10],ax
 call 0x6c00:0xe0
 mov word [bp-4],0
 mov ax,1
 mov [bp-6],ax
 call 0xb060:0x000d
 mov byte [0x7664],0
 call settings_context
 jc .draw
 mov byte [es:di+18],1
.draw:
 call mute_draw
.wait:
 push word -1
 call 0xbde3:0x000e
 add sp,2
 cmp al,'D'
 je .pad
 cmp al,0x7a
 je .previous
 cmp al,0x75
 je .next
 cmp al,0x79
 je .solo
 cmp al,0x78
 je .draw
 cmp al,'<'
 je .previous
 cmp al,'>'
 je .next
 cmp al,0x4d
 je .exit
 cmp al,0x41
 jb .wait
 cmp al,0x4f
 ja .wait
 jmp .exit
.pad:
 xor ax,ax
 mov al,[0xd6ac]
 and ax,15
 mov bx,[bp-4]
 shl bx,4
 add ax,bx
 inc ax
 cmp ax,99
 ja .wait
 mov [bp-6],ax
 call mute_slot
 jc .draw
 xor byte [bx+0x92ae],1
 jmp .draw
.previous:
 cmp word [bp-4],0
 je .wait
 dec word [bp-4]
 jmp .draw
.next:
 cmp word [bp-4],6
 jae .wait
 inc word [bp-4]
 jmp .draw
.solo:
 mov ax,[bp-6]
 call mute_slot
 jc .wait
 mov [0x8c87],al
 mov [0x8c89],bl
 xor byte [0xa75b],1
 jmp .draw
.exit:
 mov [bp-2],ax
 call settings_context
 jc .restore
 mov byte [es:di+18],0
.restore:
 call 0x6c00:0xf0
 mov ax,[bp-8]
 mov [0xa7b4],al
 mov ax,[bp-10]
 mov [0x7664],al
 pop es
 pop ds
 popa
 mov ax,[bp-2]
 leave
 ret

mute_slot:
 cmp ax,1
 jb .bad
 cmp ax,99
 ja .bad
 mov bx,ax
 mov bl,[bx+0x924a]
 xor bh,bh
 cmp bx,1
 jb .bad
 cmp bx,99
 ja .bad
 cmp byte [0x9208],0
 jl .bad
 clc
 ret
.bad:
 stc
 ret

mute_draw:
 pusha
 push es
 mov ax,1
 int 0x43
 mov bx,0x0001
 mov si,msg_mute_title
 call settings_text
 mov bx,0x0010
 mov ax,3
 int 0x43
 xor ax,ax
 mov al,[0x8c8c]
 call mute_number
 mov bx,0x0015
 mov si,msg_mute_page
 call settings_text
 mov bx,0x001a
 mov ax,3
 int 0x43
 mov ax,[bp-4]
 add al,'1'
 mov bl,al
 mov ax,4
 int 0x43
 mov bx,0x001b
 mov si,msg_seven
 call settings_text
 xor di,di
.cell:
 mov ax,di
 xor dx,dx
 mov cx,4
 div cx
 inc ax
 mov bh,al
 mov ax,dx
 mov cl,10
 mul cl
 inc ax
 mov bl,al
 mov ax,3
 int 0x43
 mov ax,[bp-4]
 shl ax,4
 add ax,di
 inc ax
 cmp ax,99
 ja .unused
 push ax
 call mute_number
 mov bl,':'
 mov ax,4
 int 0x43
 pop ax
 call mute_slot
 jc .unused
 mov si,msg_on
 test byte [bx+0x92ae],1
 jz .state
 mov si,msg_off
.state:
 call mute_string
 jmp .next_cell
.unused:
 mov si,msg_absent
 call mute_string
.next_cell:
 inc di
 cmp di,16
 jb .cell
 mov bx,0x0501
 mov si,msg_selected
 call settings_text
 mov bx,0x0508
 mov ax,3
 int 0x43
 mov ax,[bp-6]
 call mute_number
 mov ax,[bp-6]
 call mute_slot
 jc .no_name
 push ss
 lea ax,[bp-48]
 push ax
 push bx
 xor ax,ax
 mov al,[0x8c8c]
 push ax
 call 0xe4d6:0x000d
 add sp,8
 mov bx,0x050b
 mov ax,3
 int 0x43
 lea si,[bp-48]
 mov cx,16
.name:
 mov bl,[ss:si]
 cmp bl,32
 jae .print_name
 mov bl,32
.print_name:
 mov ax,4
 int 0x43
 inc si
 loop .name
.no_name:
 mov bx,0x0601
 mov si,msg_switch_now
 call settings_text
 mov bx,0x0615
 mov si,msg_mute_solo
 call settings_text
 mov bx,0x061a
 mov si,msg_off
 cmp byte [0xa75b],0
 je .solo_label
 mov si,msg_on
.solo_label:
 call settings_text
 mov bx,0x0700
 mov si,msg_mute_footer
 call settings_text
 call 0xfbb0:464
 pop es
 popa
 ret
mute_string:
 push ax
 push bx
 push si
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
mute_number:
 push ax
 push bx
 push dx
 xor dx,dx
 mov bx,10
 div bx
 push dx
 add al,'0'
 mov bl,al
 mov ax,4
 int 0x43
 pop bx
 add bl,'0'
 mov ax,4
 int 0x43
 pop dx
 pop bx
 pop ax
 ret
msg_mixer_menu: db '1.Stereo out mixer',10,'2.Individual outs / FX',10,'3.All mix data (text)',10,'4.Source / automation',10,'5.Effects  6.Track mute  7.ALL mix',0
msg_mute_title: db 'TRACK MUTE SEQ:',0
msg_mute_page: db 'PAGE:',0
msg_seven: db '/7',0
msg_absent: db '--',0
msg_selected: db 'SELECT:',0
msg_switch_now: db 'SWITCH:NOW',0
msg_mute_solo: db 'SOLO:',0
msg_mute_footer: db 'MODE      SOLO      PREV      NEXT',0

mute_pad_gate:
 cmp word [bp+12],1
 jne .original
 push ax
 push di
 push es
 call settings_context
 jc .native
 cmp byte [es:di+18],1
 jne .native
 pop es
 pop di
 pop ax
 jmp 0xdc2d:0x0026
.native:
 pop es
 pop di
 pop ax
.original:
 cmp byte [0xa7b4],0
 jmp 0xdc2d:0x0012
