bits 16
cpu 186
org 0
%include "editor_state.inc"
make_grid:
 pusha
 mov ax,[bp+EN]
 mov dx,[bp+EN+2]
 sub ax,[bp+ST]
 sbb dx,[bp+ST+2]
 add ax,1
 adc dx,0
 mov cx,[bp+PARTS]
 or dx,dx
 jnz .countok
 cmp ax,cx
 jae .countok
 mov cx,ax
.countok:
 mov [bp+NMARK],cx
 call helper_div32
 mov [bp+TEMP],ax
 mov [bp+TEMP+2],dx
 mov [bp+REM],bx
 mov word [bp+ACC],0
 mov ax,[bp+ST]
 mov dx,[bp+ST+2]
 xor si,si
.loop:
 mov [ss:bp+si+MARK],ax
 mov [ss:bp+si+MARK+2],dx
 add ax,[bp+TEMP]
 adc dx,[bp+TEMP+2]
 mov bx,[bp+REM]
 add [bp+ACC],bx
 mov bx,[bp+NMARK]
 cmp [bp+ACC],bx
 jb .next
 sub [bp+ACC],bx
 add ax,1
 adc dx,0
.next: add si,4
 loop .loop
 mov ax,[bp+EN]
 mov dx,[bp+EN+2]
 add ax,1
 adc dx,0
 mov [ss:bp+si+MARK],ax
 mov [ss:bp+si+MARK+2],dx
 mov word [bp+SEL],1
 popa
 retf
helper_div32:
 push si
 mov bx,ax
 mov ax,dx
 xor dx,dx
 div cx
 mov si,ax
 mov ax,bx
 div cx
 mov bx,dx
 mov dx,si
 pop si
 ret

times 0x100-($-$$) db 0xff

chop_name:
 xor si,si
.copy:
 mov al,[es:bx+si]
 cmp al,32
 jb .trim
 mov [ss:bp+si+NAME],al
 inc si
 cmp si,12
 jb .copy
.trim:
 or si,si
 jz .suffix
 cmp byte [ss:bp+si+NAME-1],32
 jne .suffix
 dec si
 jmp .trim
.suffix:
 mov byte [ss:bp+si+NAME],'_'
 inc si
 mov ax,[bp+SERIAL]
 dec ax
 xor dx,dx
 mov cx,99
 div cx
 add al,'a'
 mov [ss:bp+si+NAME],al
 inc si
 mov ax,dx
 inc ax
.digits:
 mov cl,10
 div cl
 add ax,0x3030
 mov [ss:bp+si+NAME],al
 mov [ss:bp+si+NAME+1],ah
 mov byte [ss:bp+si+NAME+2],0
 retf

times 0x200-($-$$) db 0xff

loading_pads:
 pusha
 mov dx,[bp+LOADINGTICK]
 shr dx,4
 and dx,15
 xor bx,bx
 mov di,FB+16*30+13
 add di,bp
.pad:
 mov al,0x41
 cmp bx,dx
 jne .pattern
 mov al,0x7f
.pattern:
 mov byte [ss:di],0x7f
 mov byte [ss:di+180],0x7f
 mov [ss:di+30],al
 mov [ss:di+60],al
 mov [ss:di+90],al
 mov [ss:di+120],al
 mov [ss:di+150],al
 inc di
 inc bx
 test bx,3
 jnz .next
 add di,236
.next:
 cmp bx,16
 jb .pad
 popa
 retf

times 0x300-($-$$) db 0xff
refresh_names:
 pusha
 push ax
 push 0
 push ss
 lea ax,[bp+NAMES]
 push ax
 push ss
 lea ax,[bp+IDS]
 push ax
 call 0xb99a:0x27f2
 add sp,10
 mov [bp+NS],ax
 pop dx
 xor si,si
.find:
 mov al,[ss:bp+si+IDS]
 cmp al,dl
 jne .current
 mov [bp+LISTIDX],si
.current:
 cmp al,[bp+SID]
 jne .next
 mov [0xe40a],si
.next:
 inc si
 cmp si,[bp+NS]
 jb .find
 popa
 retf

times 0x400-($-$$) db 0xff

current_pad:
 push dx
 push bx
 push cx
 push es
 mov ax,[bp+PADNOTE]
 cmp ax,35
 jb .none
 cmp ax,98
 ja .none
 mov cx,24
 mul cx
 les bx,[0xe5f9]
 add bx,ax
 mov al,[bp+SID]
 cmp [es:bx-0x30a],al
 jne .none
 xor ax,ax
 mov al,[0xd6ac]
 mov bx,ax
 cmp byte [0x8375],0
 jne .global
 les bx,[0xe5f9]
 add bx,ax
 mov cl,[es:bx+0x73e]
 jmp .check
.global:
 mov cl,[bx+0x8376]
.check:
 cmp cl,[bp+PADNOTE]
 jne .none
 clc
 jmp .done
.none:
 stc
.done:
 pop es
 pop cx
 pop bx
 pop dx
 retf

times 0x480-($-$$) db 0xff

lazy_cut_valid:
 pusha
 sub ax,[ss:bp+si+MARK-4]
 sbb dx,[ss:bp+si+MARK-2]
 jc .bad
 or dx,dx
 jnz .right
 cmp ax,441
 jb .bad
.right:
 popa
 pusha
 mov bx,[ss:bp+si+MARK]
 mov cx,[ss:bp+si+MARK+2]
 sub bx,ax
 sbb cx,dx
 jc .bad
 or cx,cx
 jnz .ok
 cmp bx,441
 jb .bad
.ok:
 popa
 clc
 retf
.bad:
 popa
 stc
 retf

times 0x500-($-$$) db 0xff
rename_footer:
 pusha
 mov si,.text
.next:
 mov bl,[cs:si]
 inc si
 or bl,bl
 jz .done
 mov ax,4
 int 0x43
 jmp .next
.done:
 popa
 retf
.text db '[Rename]                      [Back]',0

times 0x580-($-$$) db 0xff
rename_input:
 push word 4
 call 0xb060:0x035d
 add sp,2
 retf
