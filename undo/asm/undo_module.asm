bits 16
cpu 186
org 0
%define MODSEG 0x06DF
%define UDSEG 0x6DD4
%define ACTIVE 8
%define VALID 10
%define NEXTID 32
%define QHEAD 34
%define QTAIL 36
%define QOVER 38
%define REQUESTS 40
%define NOTICE 42
%define NOTICETIME 44
%define JSLOT 46
%define JSEQ 48
%define REQUESTSEQ 56
%define JOURNAL 64
%define OLDMAP 3136
%define PENDING 4928
%define QUEUE 5184
%define QEPOCH 6208
%define OWNERS 6336
%define BEFORE 6592

producer_epoch: dw 1
producer_mode: db 0
last_request: db 0
lifetime: db 0
times 96-($-$$) db 0x90
jmp strict near new_note_hook
times 112-($-$$) db 0x90
jmp strict near old_note_hook
times 128-($-$$) db 0x90
jmp strict near complete_note_hook
times 144-($-$$) db 0x90
jmp strict near short_note_hook
times 160-($-$$) db 0x90
jmp strict near copy_old_hook
times 176-($-$$) db 0x90
jmp strict near copy_direct_hook
times 192-($-$$) db 0x90
jmp strict near move_hook
times 256-($-$$) db 0x90
jmp strict near idle_gate
times 272-($-$$) db 0x90
jmp strict near close_gate
times 288-($-$$) db 0x90
jmp strict near input_gate
times 304-($-$$) db 0x90
jmp strict near enter_gate
times 320-($-$$) db 0x90
jmp strict near live_note_hook
times 336-($-$$) db 0x90
jmp strict near copy_old_done
times 352-($-$$) db 0x90
jmp strict near before_note_hook

%macro SAVE 1
 pushf
 pusha
 push ds
 push es
 mov di,ax
 mov dx,%1
 call private_run
%endmacro
%macro RESTORE 0
 pop es
 pop ds
 popa
 popf
 retf
%endmacro

idle_gate:
 SAVE 0
 pop es
 pop ds
 popa
 popf
 call 0x07df:0x1d23
 retf
close_gate:
 SAVE 1
 pop es
 pop ds
 popa
 popf
 call 0x07df:0x1d26
 retf
event_gate:
 SAVE 2
 RESTORE
enter_gate:
 SAVE 3
 RESTORE

private_run:
 mov cx,ss
 mov bx,sp
 pushf
 pop si
 cli
 mov ax,UDSEG
 mov ss,ax
 mov sp,0x2000
 push cx
 push bx
 push si
 popf
 cld
 xor bp,bp
 mov ax,0x8010
 mov ds,ax
 cmp dx,1
 je .close
 cmp dx,3
 jne .ordinary
 cmp byte [cs:lifetime],1
 jne .init
 cmp word [bp+ACTIVE],1
 je .return
 jmp .init
.ordinary:
 cmp byte [cs:lifetime],0
 je .native
 cmp word [bp+ACTIVE],1
 je .ready
 cmp dx,2
 je .native
.init:
 mov word [bp+ACTIVE],0
 push ss
 pop es
 push di
 xor di,di
 xor ax,ax
 mov cx,3360
 cld
 rep stosw
 mov di,BEFORE
 mov cx,128
 mov al,0xff
 rep stosb
 pop di
 mov word [cs:producer_epoch],1
 mov word [bp+52],1
 mov byte [cs:lifetime],1
 mov word [bp+ACTIVE],1
 mov byte [bp+60],1
.ready:
 cmp dx,2
 je .key
 mov cx,64
.drain:
 push cx
 call journal_idle
 pop cx
 mov ax,[bp+QHEAD]
 cmp ax,[bp+QTAIL]
 je .undo
 loop .drain
 jmp .return
.undo:
 call undo_idle
 jmp .return
.close:

 jmp .return
.key:
 mov ax,[cs:producer_epoch]
 mov [bp+54],ax
 mov word [bp+4],0
 xor ax,ax
 mov al,[0x8c8c]
 cmp ax,[bp+REQUESTSEQ]
 je .request_same_sequence
 mov word [bp+REQUESTS],0
 mov [bp+REQUESTSEQ],ax
.request_same_sequence:
 cmp word [bp+REQUESTS],64
 jae .return
 inc word [bp+REQUESTS]
 jmp .return
.native:
 mov word [bp+4],1
.return:
 cli
 pop bx
 pop cx
 mov ss,cx
 mov sp,bx
 ret

input_gate:
 cmp word [ss:bp+4],0xC303
 je .accepted
 cmp word [ss:bp+4],0xCC81
 jne .original
.accepted:
 cmp byte [ss:bp-1],0x48
 jne .other
.key:
 push ax
 xor ax,ax
 mov al,[ss:bp-1]
 call MODSEG:event_gate

 call MODSEG:0x0100
 push es
 mov ax,UDSEG
 mov es,ax
 cmp word [es:4],0
 pop es
 pop ax
 jne .original
 call 0x07df:0x1d20
 xor si,si
 cmp word [ss:bp+4],0xCC81
 je .step_refresh
 jmp 0xB060:0x06AD
.step_refresh:
 jmp 0xB060:0x06F5
.original:
 cmp byte [ss:bp-1],0x48
 jne .other
 jmp 0xB060:0x0428
.other:
 jmp 0xB060:0x0459

%include "journal_hooks_port.asm"
%include "journal_with_live.asm"

journal_live:
 mov ax,[ss:si+4]
 mov dx,[ss:si+6]
 call linear
 call find_alias
 or di,di
 jz .new
 push si
 push di
 push cx
 push es
 push ss
 pop es
 add si,8
 add di,24
 mov cx,5
 ss repe cmpsb
 pop es
 pop cx
 pop di
 pop si
 jne .new
 xor bx,bx
 mov bl,[ss:si+2]
 shl bx,1
 add bx,bp
 mov ax,[ss:di+4]
 mov [ss:bx+PENDING],ax
 jmp journal_idle.advance
.new:
 mov byte [ss:si+3],0xff
 jmp journal_idle.new
