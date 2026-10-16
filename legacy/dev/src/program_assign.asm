program_assign_entry:
 push bp
 mov bp,sp
 sub sp,64
 pusha
 push es
 xor ax,ax
 mov al,[0xd6ad]
 cmp ax,35
 jb .default
 cmp ax,98
 jbe .note
.default:
 mov ax,35
.note:
 mov [bp-2],ax
 mov word [bp-4],0
 mov word [bp-8],0
 mov al,[0x7664]
 mov [bp-10],al
 mov byte [0x7664],0
 mov ax,1
 call 0xfbb0:384
 mov ax,1
 int 0x43
.draw:
 call program_assign_draw
.wait:
 push -1
 call 0xbde3:0x000e
 add sp,2
 cmp al,0x78
 je .play
 cmp al,0x79
 je .group
 cmp al,0x7a
 je .assign
 cmp al,0x75
 je .more
 cmp al,'D'
 je .pad
 cmp al,'A'
 jb .bank
 cmp al,'O'
 jbe .exit
.bank:
 mov al,[0xd6a2]
 cmp al,[bp-6]
 jne .draw
 jmp .wait
.pad:
 xor ax,ax
 mov al,[0xd6ad]
 cmp ax,35
 jb .wait
 cmp ax,98
 ja .wait
 mov [bp-2],ax
 jmp .draw
.play:
 xor word [bp-4],1
 mov ax,[bp-4]
 xor ax,1
 call 0xfbb0:384
 jmp .draw
.group:
 mov word [bp-8],1
 jmp .leave
.assign:
 mov word [bp-8],2
 jmp .leave
.more:
 call pa_more
 cmp ax,1
 je .native_more
 cmp ax,2
 je .batch
 or ax,ax
 jz .draw
 jmp .exit
.batch:
 mov ax,1
 call 0xfbb0:384
 call batch_entry
 push ax
 mov ax,[bp-4]
 xor ax,1
 call 0xfbb0:384
 pop ax
 or ax,ax
 jz .draw
 jmp .exit
.native_more:
 mov word [bp-8],3
.leave:
 mov ax,'M'
.exit:
 mov [bp-12],ax
 xor ax,ax
 call 0xfbb0:384
 mov al,[bp-10]
 mov [0x7664],al
 mov ax,[bp-8]
 cmp ax,1
 jne .not_group
 call 0xfbb0:352
 mov [bp-12],ax
.not_group:
 cmp word [bp-8],2
 jne .not_assign
 call 0xc887:0x0108
 mov [bp-12],ax
.not_assign:
 cmp word [bp-8],3
 jne .done
 call 0xc887:0x09d5
 mov [bp-12],ax
.done:
 pop es
 popa
 mov ax,[bp-12]
 leave
 retf

pa_text:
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
pa_at:
 mov ax,3
 int 0x43
 ret
pa_char:
 mov bl,al
 mov ax,4
 int 0x43
 ret
pa_two:
 push ax
 mov cl,10
 div cl
 push ax
 add al,'0'
 call pa_char
 pop ax
 mov al,ah
 add al,'0'
 call pa_char
 pop ax
 ret
pa_note:
 mov ax,[bp-2]
 mov cx,24
 mul cx
 les bx,[0xe5f9]
 add bx,ax
 sub bx,0x30a
 ret
program_assign_draw:
 pusha
 push es
 mov ax,1
 int 0x43
 mov bx,0x0001
 call pa_at
 mov si,pa_title
 call pa_text
 mov bx,0x001f
 call pa_at
 xor ax,ax
 mov al,[0xe60e]
 inc ax
 call pa_two
 mov bx,0x0101
 call pa_at
 mov si,pa_program
 call pa_text
 les si,[0xe5f9]
 mov cx,16
.name:
 mov al,[es:si]
 inc si
 push cx
 call pa_char
 pop cx
 loop .name
 mov bx,0x0201
 call pa_at
 mov si,pa_bank
 call pa_text
 mov al,[0xd6a2]
 mov [bp-6],al
 shr al,4
 add al,'A'
 call pa_char
 mov si,pa_pad
 call pa_text
 xor ax,ax
 mov al,[0xd6ac]
 and ax,15
 inc ax
 call pa_two
 mov si,pa_note_label
 call pa_text
 mov ax,[bp-2]
 call pa_two
 mov bx,0x0301
 call pa_at
 mov si,pa_sound
 call pa_text
 call pa_note
 xor ax,ax
 mov al,[es:bx]
 cmp ax,128
 jae .empty
 mov cx,36
 mul cx
 mov si,ax
 add si,0x4800
 mov ax,0xa2ae
 mov es,ax
 cmp byte [es:si],0
 je .empty
 mov cx,16
.sound_name:
 mov al,[es:si]
 inc si
 push cx
 call pa_char
 pop cx
 loop .sound_name
 jmp .group
.empty:
 mov si,pa_none
 call pa_text
.group:
 mov bx,0x0401
 call pa_at
 mov si,pa_group
 call pa_text
 call pa_note
 xor ax,ax
 mov al,[es:bx+7]
 cmp ax,1
 jb .off
 cmp ax,16
 ja .off
 call pa_two
 jmp .mode
.off:
 mov si,pa_off
 call pa_text
.mode:
 mov bx,0x0501
 call pa_at
 mov si,pa_select
 cmp word [bp-4],0
 je .hint
 mov si,pa_play
.hint:
 call pa_text
 mov bx,0x0601
 call pa_at
 mov si,pa_advanced
 call pa_text
 mov bx,0x0700
 call pa_at
 mov si,pa_keys
 cmp word [bp-4],0
 je .keys
 mov si,pa_playkeys
.keys:
 call pa_text
 pop es
 popa
 ret
pa_title db 'PROGRAM ASSIGN           PGM:',0
pa_program db 'NAME: ',0
pa_bank db 'BANK: ',0
pa_pad db '   PAD: ',0
pa_note_label db '   NOTE: ',0
pa_sound db 'SOUND: ',0
pa_none db '-- UNASSIGNED --',0
pa_group db 'MUTE GROUP: ',0
pa_off db 'OFF',0
pa_select db 'SELECT: TAP PAD / NO AUDIO',0
pa_play db 'PLAY: TAP PAD TO AUDITION',0
pa_advanced db 'MORE: ENVELOPE / VELOCITY / TUNE',0
pa_keys db ' Play      Group     Assign    More',0
pa_playkeys db ' Select    Group     Assign    More',0

pa_more:
 mov ax,1
 int 0x43
 mov bx,0x0001
 call pa_at
 mov si,pa_more_title
 call pa_text
 mov bx,0x0201
 call pa_at
 mov si,pa_more_one
 call pa_text
 mov bx,0x0401
 call pa_at
 mov si,pa_more_two
 call pa_text
 mov bx,0x0700
 call pa_at
 mov si,pa_more_keys
 call pa_text
.wait:
 push -1
 call 0xbde3:0x000e
 add sp,2
 cmp al,0x78
 je .one
 cmp al,0x79
 je .two
 cmp al,0x75
 je .back
 cmp al,'A'
 jb .wait
 cmp al,'O'
 ja .wait
 ret
.one: mov ax,1
 ret
.two: mov ax,2
 ret
.back: xor ax,ax
 ret
pa_more_title db 'PROGRAM / MORE',0
pa_more_one db 'F1 PAD PARAMETERS / ORIGINAL EDITOR',0
pa_more_two db 'F2 GROUP ASSIGN / BATCH PARAMETERS',0
pa_more_keys db '[Params]  [Batch]             [Back]',0
%include "batch.asm"
