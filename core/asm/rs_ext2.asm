bits 16
cpu 186
org 0x1d20
jmp strict near show
jmp strict near idle
jmp strict near close
jmp strict near scope
jmp strict near advance_mode
jmp strict near scope_sync
jmp strict near owner_epoch
jmp strict near observe_live_punch
jmp strict near live_complete
jmp strict near live_retry
jmp strict near step_poll
%define JOURNAL 64
%define OLDMAP 3136
%define PENDING 4928
%define REQUESTS 40
%define JSLOT 46
%define NOTICE 42
%define UDSEG 0x6dd4
%define OWNERS 6336
%macro SAVE 0
 pushf
 pusha
 push ds
 push es
 mov ax,0x8010
 mov ds,ax
 cld
%endmacro
%macro RESTORE 0
 pop es
 pop ds
 popa
 popf
 retf
%endmacro
show:
 SAVE
 mov ax,0x6ff8
 mov es,ax
 test byte [es:4],0x80
 jz .step
 mov si,text_undo
 call draw
 jmp .shown
.step:
 call 0x7000:0x29c9
.shown:
 mov byte [cs:notice],1
 mov ax,[0xd69f]
 mov [cs:tick],ax
 RESTORE
idle:
 SAVE
 mov ax,0x06df
 mov es,ax
 cmp byte [es:4],1
 jne .notice
 mov al,[0xa7af]
 and al,0x3f
 cmp al,4
 je .notice
 cmp al,0x10
 je .notice
 mov [es:3],al
.notice:
 cmp byte [cs:notice],0
 je .done
 mov ax,[0xd69f]
 sub ax,[cs:tick]
 cmp ax,40
 jb .done
 mov byte [cs:notice],0
 mov ax,0x6ff8
 mov es,ax
 test byte [es:4],0x80
 jz .done
 xor si,si
 call draw
.done:
 RESTORE
close:
 mov byte [cs:notice],0
 retf

scope:
 push ax
 push bx
 mov bl,[0xa7af]
 jmp 0xdca2:0x03e8
advance_mode:
 retf
draw:
 push bp
 mov bp,sp
 sub sp,4
 push ss
 lea ax,[bp-2]
 push ax
 push ss
 lea ax,[bp-1]
 push ax
 call 0xb1b1:0x81
 add sp,8
 or si,si
 jz .original
 push word 35
 push word 0
 call 0xb1b1:0x26
 add sp,4
 push cs
 push si
 call 0xb1b1:0x5b
 add sp,4
 jmp .cursor
.original:
 call 0xc303:0x10a3
.cursor:
 xor ax,ax
 mov al,[ss:bp-2]
 push ax
 mov al,[ss:bp-1]
 push ax
 call 0xb1b1:0x26
 add sp,4
 mov sp,bp
 pop bp
 ret
notice: db 0
tick: dw 0
text_undo: db 'UNDO',0
%include "scope_sync.inc"
%include "owner_epoch.inc"

observe_live_punch:
 jmp 0x7000:0x29c3

live_complete:
 SAVE
 mov ax,0x6ff8
 mov es,ax
 cmp byte [es:0x3a],0x90
 je .clear_previous
 cmp byte [es:0x3a],0x80
 jne .done
 mov al,[0x8c8c]
 cmp al,[cs:live_sequence]
 jne .clear_previous
 mov ax,UDSEG
 mov es,ax
 mov word [es:62],1
 call live_retry_inner
 jmp .done
.clear_previous:
 mov al,[0x8c8c]
 mov [cs:live_sequence],al
 mov ax,UDSEG
 mov es,ax
 mov word [es:62],0
.done:
 RESTORE
live_retry:
 SAVE
 mov ax,UDSEG
 mov es,ax
 cmp word [es:62],0
 je .done
 call live_retry_inner
.done:
 RESTORE
live_retry_inner:
 mov ax,0x06df
 mov es,ax
 cmp byte [es:4],1
 jne .done
 push es
 mov ax,0x6ff8
 mov es,ax
 xor bx,bx
 mov bl,[es:0x3c]
 pop es
 cmp bx,128
 jae .abandon
 call 0x07df:0x1d32
 cmp ax,[es:0]
 jne .abandon
 mov byte [es:5],0
 call 0x06df:0x0140
 cmp byte [es:5],0
 je .done
 mov ax,UDSEG
 mov es,ax
 cmp word [es:38],0
 jne .done
 jmp .clear
.abandon:
 mov ax,UDSEG
 mov es,ax
.clear:
 mov word [es:62],0
.done:
 ret

step_poll:
 jmp 0x7000:0x29c6
live_sequence: db 0xff
