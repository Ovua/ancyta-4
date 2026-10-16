batch_entry:
 push bp
 mov bp,sp
 sub sp,256
 pusha
 push es
 mov word [bp-2],35
 mov word [bp-4],1
 mov word [bp-6],3
 mov word [bp-8],0
 mov word [bp-10],0
 mov ax,[0xe5f9]
 mov [bp-14],ax
 mov ax,[0xe5fb]
 mov [bp-12],ax
.draw:
 call batch_draw
.wait:
 push -1
 call 0xbde3:0x000e
 add sp,2
 push ax
 mov ax,[0xe5f9]
 cmp ax,[bp-14]
 jne .changed
 mov ax,[0xe5fb]
 cmp ax,[bp-12]
 jne .changed
 pop ax
 cmp al,0x75
 je .back
 cmp al,0x78
 je .mode
 cmp al,0x79
 je .undo
 cmp al,0x7a
 je .apply
 cmp al,'D'
 je .source
 cmp al,'+'
 je .plus
 cmp al,0x1c
 je .plus
 cmp al,'-'
 je .minus
 cmp al,0x1d
 je .minus
 cmp al,'A'
 jb .wait
 cmp al,'O'
 ja .wait
 jmp .exit
.changed:
 pop ax
 mov ax,'M'
 jmp .exit
.source:
 xor ax,ax
 mov al,[0xd6ad]
 cmp ax,35
 jb .wait
 cmp ax,98
 ja .wait
 mov [bp-2],ax
 jmp .reset
.mode:
 inc word [bp-6]
 cmp word [bp-6],3
 jbe .reset
 mov word [bp-6],1
 jmp .reset
.plus:
 cmp word [bp-4],16
 jae .wait
 inc word [bp-4]
 jmp .reset
.minus:
 cmp word [bp-4],1
 jbe .wait
 dec word [bp-4]
.reset:
 mov word [bp-8],0
 jmp .draw
.apply:
 cmp word [bp-8],0
 jne .confirmed
 mov word [bp-8],1
 jmp .draw
.confirmed:
 call pa_note
 cmp byte [es:bx],128
 jae .reset
 mov al,[es:bx+9]
 mov [bp-16],al
 mov al,[es:bx+14]
 mov [bp-15],al
 xor si,si
 mov di,35
.copy:
 mov ax,di
 call batch_note
 mov byte [ss:bp+si-208],0
 cmp byte [es:bx],128
 jae .next
 mov al,[bp-4]
 cmp [es:bx+7],al
 jne .next
 mov al,[es:bx+9]
 mov [ss:bp+si-207],al
 mov al,[es:bx+14]
 mov [ss:bp+si-206],al
 mov al,[bp-6]
 mov [ss:bp+si-208],al
 call batch_write
.next:
 add si,3
 inc di
 cmp di,98
 jbe .copy
 mov word [bp-10],1
 jmp .reset
.undo:
 cmp word [bp-10],0
 je .wait
 xor si,si
 mov di,35
.restore:
 mov ax,di
 call batch_note
 mov al,[ss:bp+si-207]
 mov [bp-16],al
 mov al,[ss:bp+si-206]
 mov [bp-15],al
 call batch_write
 add si,3
 inc di
 cmp di,98
 jbe .restore
 mov word [bp-10],0
 jmp .reset
.back:
 xor ax,ax
.exit:
 mov [bp-18],ax
 pop es
 popa
 mov ax,[bp-18]
 leave
 ret
batch_note:
 mov cx,24
 mul cx
 les bx,[0xe5f9]
 add bx,ax
 sub bx,0x30a
 ret
batch_write:
 pushf
 cli
 test byte [ss:bp+si-208],1
 jz .filter
 mov al,[bp-16]
 mov [es:bx+9],al
.filter:
 test byte [ss:bp+si-208],2
 jz .done
 mov al,[bp-15]
 mov [es:bx+14],al
.done:
 popf
 ret
batch_draw:
 mov ax,1
 int 0x43
 mov bx,0x0001
 call pa_at
 mov si,batch_title
 call pa_text
 mov bx,0x0201
 call pa_at
 mov si,pa_group
 call pa_text
 mov ax,[bp-4]
 call pa_two
 mov bx,0x0301
 call pa_at
 mov si,batch_source
 call pa_text
 mov ax,[bp-2]
 call pa_two
 mov bx,0x0401
 call pa_at
 mov si,batch_tune
 cmp word [bp-6],1
 je .mode
 mov si,batch_filter
 cmp word [bp-6],2
 je .mode
 mov si,batch_both
.mode:
 call pa_text
 mov bx,0x0501
 call pa_at
 mov si,batch_hint
 cmp word [bp-8],0
 je .hint
 mov si,batch_confirm
.hint:
 call pa_text
 mov bx,0x0700
 call pa_at
 mov si,batch_keys
 call pa_text
 call 0xfbb0:464
 ret
batch_title db 'GROUP ASSIGN / COPY PAD PARAMETERS',0
batch_source db 'SOURCE NOTE: ',0
batch_tune db 'COPY: TUNE',0
batch_filter db 'COPY: FILTER',0
batch_both db 'COPY: TUNE + FILTER',0
batch_hint db 'WHEEL: GROUP / PAD: SOURCE',0
batch_confirm db 'APPLY AGAIN TO REPLACE PARAMETERS',0
batch_keys db '[Field]   [Undo]    [Apply]    [Back]',0
