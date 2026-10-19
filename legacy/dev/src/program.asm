bits 16
cpu 186
org 0

times 2 db 0x90
%include "editor_state.inc"
%include "program_assign.asm"

times 0x800-($-$$) db 0xff
%include "stretch.asm"

%include "live.asm"

times 0x11e0-($-$$) db 0xff
%include "transient28.asm"
times 0x1260-($-$$) db 0xff

bank_sound:
 les bx,[0xe5f9]
 cmp byte [0x8375],0
 je .program
 mov al,[si+0x8376]
 jmp .note
.program:
 mov al,[es:bx+si+0x73e]
.note:
 cmp al,35
 jb .none
 cmp al,98
 ja .none
 xor ah,ah
 mov cx,24
 mul cx
 add bx,ax
 sub bx,0x30a
 mov al,[es:bx]
 xor ah,ah
 retf
.none:
 mov ax,0xffff
 retf

times 0x12c0-($-$$) db 0xff
parameters_footer:
 pusha
 mov si,parameters_keys
 call pa_text
 popa
 retf
parameters_keys db '[Play]    [Groups]             [Back]',0
times 0x1300-($-$$) db 0xff
parameters_return:
 mov al,[bp-3]
 mov [0xd6ad],al
 mov al,[bp-1]
 cbw
 leave
 retf
times 0x1320-($-$$) db 0xff
group_all:
 pusha
 push es
 xor si,si
.loop:
 mov di,si
 shl di,1
 add di,bp
 mov byte [ss:di-64],255
 xor ax,ax
 mov al,[0xd6a2]
 add ax,si
 push ax
 call 0xd9f2:0x000c
 add sp,2
 cmp ax,35
 jb .next
 cmp ax,98
 ja .next
 mov [ss:di-64],al
 push ax
 mov cx,24
 mul cx
 les bx,[0xe5f9]
 add bx,ax
 sub bx,0x30a
 pop ax
 cmp byte [es:bx],128
 jb .valid
 mov byte [ss:di-64],255
 jmp .next
.valid:
 mov al,[es:bx+7]
 mov [ss:di-63],al
 mov dl,[bp-2]
 cmp al,dl
 jne .write
 mov dl,34
.write:
 mov [es:bx+7],dl
.next:
 inc si
 cmp si,16
 jb .loop
 mov word [bp-26],1
 mov word [bp-10],0
 pop es
 popa
 retf
times 0x13e0-($-$$) db 0xff
group_all_undo:
 pusha
 push es
 mov si,15
.loop:
 mov di,si
 shl di,1
 add di,bp
 xor ax,ax
 mov al,[ss:di-64]
 cmp ax,98
 ja .next
 mov cx,24
 mul cx
 les bx,[0xe5f9]
 add bx,ax
 sub bx,0x30a
 mov al,[ss:di-63]
 mov [es:bx+7],al
.next:
 dec si
 jns .loop
 mov word [bp-26],0
 pop es
 popa
 retf

times 0x1480-($-$$) db 0xff
cosine_weights:
dw 0,0,1,1,2,4,6,8,10,12,15,19
dw 22,26,30,34,39,44,49,55,60,67,73,79
dw 86,93,101,108,116,124,133,141,150,159,168,178
dw 187,197,207,217,228,238,249,260,271,282,293,305
dw 316,328,340,351,363,375,388,400,412,424,437,449
dw 462,474,487,499,512,525,537,550,562,575,587,600
dw 612,624,636,649,661,673,684,696,708,719,731,742
dw 753,764,775,786,796,807,817,827,837,846,856,865
dw 874,883,891,900,908,916,923,931,938,945,951,957
dw 964,969,975,980,985,990,994,998,1002,1005,1009,1012
dw 1014,1016,1018,1020,1022,1023,1023,1024,1024
