pitch_fast_draw:
 SAVE
 cmp word [bp+PAGE],1
 jne .ready
 cmp word [bp+C_MESSAGE],0
 je .ready
 mov word [bp+C_MESSAGE],0
 call redraw
 jmp .done
.ready:

.page:
 cmp word [bp+PAGE],0
 je .header
 cmp word [bp+C_VIEW],2
 je .header
 mov bx,149
 cmp word [bp+C_MODE],1
 jne .bottom_origin
 mov bx,169
.bottom_origin:
 mov dx,44
 mov cx,240
 sub cx,bx
 mov di,11
 call ui_clear_rect
 inc bx
 mov dx,46
 mov si,chop_pitch-$$
 call text
 mov ax,[bp+C_TUNE]
 call pitch_display
 mov bx,185
 cmp word [bp+C_MODE],1
 jne .box_bottom
 mov bx,205
.box_bottom:
 mov ax,[bp+C_TUNE]
 call pitch_box_width
 mov dx,44
 mov di,11
 call outline
 mov si,18
 mov bx,12
 cmp word [bp+C_MODE],1
 jne .flush_bottom
 mov si,21
 mov bx,9
.flush_bottom:
 add si,1320
 mov di,11
 call ui_flush_rows
 jmp .done
.header:
 mov bx,185
 mov dx,44
 mov cx,55
 mov di,11
 call ui_clear_rect
 call draw_pitch
 mov bx,215
 mov ax,[bp+C_TUNE]
 call pitch_box_width
 mov dx,44
 mov di,11
 call outline
 mov si,1343
 mov bx,7
 mov di,11
 call ui_flush_rows
.done:
 RESTORE
 ret
ui_clear_rect:
 SAVE
.row:
 push bx
 push cx
.col:
 call clear_pixel
 inc bx
 loop .col
 pop cx
 pop bx
 inc dx
 dec di
 jnz .row
 RESTORE
 ret

ui_flush_rows:
 SAVE
.row:
 mov ax,si
 mov ah,10
 call lcd
 mov ax,si
 mov al,ah
 mov ah,11
 call lcd
 mov cx,bx
 push si
.byte:
 push si
 add si,bp
 mov al,[ss:si+FRAME]
 pop si
 mov ah,12
 call lcd
 inc si
 loop .byte
 pop si
 add si,30
 dec di
 jnz .row
 RESTORE
 ret

order_index:
 SAVE
 cmp word [bp+COUNT],1
 jbe .done
 mov ax,ss
 mov es,ax
 lea di,[bp+POINTERS]
 mov ax,0xffff
 mov cx,64
 rep stosw
 mov bx,[0xe5f9]
 mov dx,[0xe5fb]
 or dx,dx
 jz .sort
 mov es,dx
 xor si,si
.pad:
 mov di,bx
 add di,si
 xor ax,ax
 mov al,[es:di+0x73e]
 cmp ax,35
 jb .next_pad
 cmp ax,98
 ja .next_pad
 mov cx,24
 mul cx
 mov di,bx
 add di,ax
 xor ax,ax
 mov al,[es:di-0x30a]
 cmp ax,128
 jae .next_pad
 mov di,ax
 add di,bp
 cmp byte [ss:di+POINTERS],0xff
 jne .next_pad
 mov ax,si
 mov [ss:di+POINTERS],al
.next_pad:
 inc si
 cmp si,64
 jb .pad
.sort:

 mov di,1
.item:
 mov si,di
 dec si
.compare:
 call order_compare
 or ax,ax
 jz .next_item
 mov al,[ss:bp+si+INDEX]
 mov ah,[ss:bp+si+INDEX+1]
 mov [ss:bp+si+INDEX],ah
 mov [ss:bp+si+INDEX+1],al
 or si,si
 jz .next_item
 dec si
 jmp .compare
.next_item:
 inc di
 cmp di,[bp+COUNT]
 jb .item
.done:
 RESTORE
 ret

order_compare:
 push bx
 push cx
 push dx
 push si
 push di
 push es
 mov dl,[ss:bp+si+INDEX]
 mov dh,[ss:bp+si+INDEX+1]
 xor ax,ax
 mov al,dl
 mov si,ax
 add si,bp
 mov al,[ss:si+POINTERS]
 xor ah,ah
 mov cl,dh
 xor ch,ch
 mov si,cx
 add si,bp
 cmp al,[ss:si+POINTERS]
 ja .greater
 jb .equal
 mov al,dl
 xor ah,ah
 push dx
 mov cx,36
 mul cx
 add ax,0x4800
 mov si,ax
 pop dx
 mov al,dh
 xor ah,ah
 mul cx
 add ax,0x4800
 mov di,ax
 mov bx,si
 add bx,16
 mov dx,di
 add dx,16
 mov ax,0xa2ae
 mov es,ax
.char:
 cmp si,bx
 jb .left
 cmp di,dx
 jae .equal
 mov cl,' '
 jmp .right
.left:
 mov cl,[es:si]
 or cl,cl
 jnz .right
 mov cl,' '
.right:
 mov ch,' '
 cmp di,dx
 jae .fold
 mov ch,[es:di]
 or ch,ch
 jnz .fold
 mov ch,' '
.fold:
 cmp cl,'a'
 jb .right_fold
 cmp cl,'z'
 ja .right_fold
 sub cl,32
.right_fold:
 cmp ch,'a'
 jb .digits
 cmp ch,'z'
 ja .digits
 sub ch,32
.digits:
 cmp cl,'0'
 jb .letters
 cmp cl,'9'
 ja .letters
 cmp ch,'0'
 jb .letters
 cmp ch,'9'
 ja .letters
 call order_number
 push ax
 xchg si,di
 xchg bx,dx
 call order_number
 xchg si,di
 xchg bx,dx
 pop cx
 cmp cx,ax
 ja .greater
 jb .equal
 jmp .char
.letters:
 cmp cl,ch
 ja .greater
 jb .equal
 cmp si,bx
 jae .inc_right
 inc si
.inc_right:
 cmp di,dx
 jae .char
 inc di
 jmp .char
.greater:
 mov ax,1
 jmp .return
.equal:
 xor ax,ax
.return:
 pop es
 pop di
 pop si
 pop dx
 pop cx
 pop bx
 ret
order_number:
 push cx
 push dx
 xor cx,cx
.digit:
 cmp si,bx
 jae .done
 xor ax,ax
 mov al,[es:si]
 cmp al,'0'
 jb .done
 cmp al,'9'
 ja .done
 sub ax,'0'
 cmp cx,6553
 ja .saturate
 push ax
 mov ax,cx
 mov cx,10
 mul cx
 pop cx
 add ax,cx
 jc .saturate
 mov cx,ax
 jmp .next
.saturate:
 mov cx,65535
.next:
 inc si
 jmp .digit
.done:
 mov ax,cx
 pop dx
 pop cx
 ret

order_selected:
 SAVE
 call order_index
 mov ax,[bp+DESC]
 sub ax,0x4800
 xor dx,dx
 mov cx,36
 div cx
 xor si,si
.find:
 cmp si,[bp+COUNT]
 jae .first
 cmp [ss:bp+si+INDEX],al
 je .set
 inc si
 jmp .find
.first:
 xor si,si
.set:
 mov [bp+SELECT],si
 mov [0xe40a],si
 RESTORE
 ret

bpm_sqrt: db 0,8,11,13,16,17,19,21,22,24,25,26,27,28,29,30,32,32,33,34,35,36,37,38,39,40,40,41,42,43,43,44,45,45,46,47,48,48,49,49,50,51,51,52,53,53,54,54,55,56,56,57,57,58,58,59,59,60,60,61,61,62,62,63,64,64,64,65,65,66,66,67,67,68,68,69,69,70,70,71,71,72,72,72,73,73,74,74,75,75,75,76,76,77,77,77,78,78,79,79,80,80,80,81,81,81,82,82,83,83,83,84,84,85,85,85,86,86,86,87,87,88,88,88,89,89,89,90,90

native_alpha_selection:
 SAVE
 xor di,di
 cmp word [bp+COUNT],0
 je .set

 mov bx,[bp+DESC]
 cmp bx,0x4800
 jb .preserve
 cmp bx,0x5a00
 jae .preserve
 mov ax,0xa2ae
 mov es,ax
 cmp byte [es:bx],0
 je .preserve
 xor si,si
.next:
 mov ax,si
 mov cx,36
 mul cx
 add ax,0x4800
 mov bx,ax
 cmp bx,[bp+DESC]
 je .advance
 mov ax,0xa2ae
 mov es,ax
 cmp byte [es:bx],0
 je .advance
 mov ax,16
 push ax
 push es
 push word [bp+DESC]
 push es
 push bx
 call 0xf800:0x274a
 add sp,10
 cmp ax,0
 jl .count
 jne .advance

 mov ax,si
 mov cx,36
 mul cx
 add ax,0x4800
 cmp ax,[bp+DESC]
 jae .advance
.count:
 inc di
.advance:
 inc si
 cmp si,128
 jb .next
 jmp .set
.preserve:
 mov di,[0xe40a]
 cmp di,[bp+COUNT]
 jb .set
 xor di,di
.set:
 mov [0xe40a],di
 RESTORE
 ret
