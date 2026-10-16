native_page:
 push bp
 sub sp,2272
 mov bp,sp
 pusha
 push es
 push ss
 pop es
 lea di,[bp+FB]
 xor ax,ax
 mov cx,960
 rep stosw
 mov es,ax
 mov di,0x6a2b
 xor dx,dx
.row:
 xor bx,bx
 mov cx,40
.cell:
 mov al,[es:di]
 mov ah,6
 call character
 inc di
 add bx,6
 loop .cell
 add dx,8
 cmp dx,56
 jb .row

 xor bx,bx
.button:
 mov dx,55
 mov cx,59
 mov si,9
 call rectangle
 push bx
 add bx,3
 mov dx,57
 mov cx,9
.caption:
 mov al,[es:di]
 cmp al,'<'
 je .blank
 cmp al,'>'
 je .blank
 cmp al,'['
 je .blank
 cmp al,']'
 jne .glyph
.blank:
 mov al,' '
.glyph:
 mov ah,5
 call character
 inc di
 add bx,6
 loop .caption
 inc di
 pop bx
 add bx,60
 cmp bx,240
 jb .button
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
 mov ax,0x0a00
 call lcd_write
 mov ax,0x0b00
 call lcd_write
 xor di,di
 mov cx,1920
.flush:
 mov al,[ss:bp+di+FB]
 mov ah,0x0c
 call lcd_write
 inc di
 loop .flush
 pop es
 popa
 add sp,2272
 pop bp
 retf
