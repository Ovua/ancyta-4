.intel_syntax noprefix
.code16
.arch i186
.section .text
.equ FB,352
.equ FOCUS,20
native_page56:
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
mov word ptr [bp+FOCUS],0xffff
mov ax,2
lcall 0xfbb0,512
cmp ax,1
je native_page56.have_focus
mov ax,0x7800
mov es,ax
cmp byte ptr es:[0xd80],2
jne native_page56.no_focus
native_page56.have_focus:
les di,[0x7d7b]
mov ax,es:[di+1]
mov [bp+FOCUS],ax
mov ax,es:[di+3]
mov [bp+FOCUS+2],ax
native_page56.no_focus:
xor ax,ax
mov es,ax
mov di,0x6a2b
xor dx,dx
native_page56.row:
xor bx,bx
mov cx,40
native_page56.cell:
mov al,es:[di]
mov ah,6
lcall 0xfbb0,0x2880
push di
sub di,0x6a2b
inc dx
call native_field_cell56
dec dx
pop di
inc di
add bx,6
loop native_page56.cell
add dx,8
cmp dx,56
jb native_page56.row
xor bx,bx
native_page56.button:
mov dx,55
mov cx,59
mov si,9
lcall 0xfbb0,0x28a0
push bx
add bx,3
mov dx,56
mov cx,9
native_page56.caption:
mov al,es:[di]
cmp al,60
je native_page56.blank
cmp al,62
je native_page56.blank
cmp al,91
je native_page56.blank
cmp al,93
jne native_page56.glyph
native_page56.blank:
mov al,32
native_page56.glyph:
mov ah,5
lcall 0xfbb0,0x2880
inc di
add bx,6
loop native_page56.caption
inc di
pop bx
add bx,60
cmp bx,240
jb native_page56.button
mov ax,0x0032
lcall 0xfbb0,0x28b0
mov ax,0x0107
lcall 0xfbb0,0x28b0
mov ax,0x021d
lcall 0xfbb0,0x28b0
mov ax,0x033f
lcall 0xfbb0,0x28b0
mov ax,0x0800
lcall 0xfbb0,0x28b0
mov ax,0x0900
lcall 0xfbb0,0x28b0
mov ax,0x0a00
lcall 0xfbb0,0x28b0
mov ax,0x0b00
lcall 0xfbb0,0x28b0
xor di,di
mov cx,1920
native_page56.flush:
mov al,ss:[bp+di+FB]
mov ah,0x0c
lcall 0xfbb0,0x28b0
inc di
loop native_page56.flush
pop es
popa
add sp,2272
pop bp
retf
native_field_cell56:
pusha
mov ax,di
mov cl,40
div cl
cmp al,[bp+FOCUS]
jne native_field_cell56.done
cmp ah,[bp+FOCUS+1]
jb native_field_cell56.done
sub ah,[bp+FOCUS+1]
cmp ah,[bp+FOCUS+3]
jae native_field_cell56.done
dec dx
push bp
add bp,3612
mov cx,6
mov ax,8
lcall 0xf100,24
pop bp
native_field_cell56.done:
popa
ret

native_box_enter56:
 push ax
 mov ax,1
 lcall 0xfbb0,496
 pop ax
 retf
native_box_leave56:
 push ax
 xor ax,ax
 lcall 0xfbb0,496
 int 0x43
 pop ax
 retf
