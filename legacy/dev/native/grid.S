.equ GCOL,0
.equ GROW,2
.equ GPHASE,4
.equ GVALID,6
.equ GDIRTY,8
.equ GKEY,10
.equ GOPTIONS,12
.equ GBITS,32
.equ GTEMP,200
.equ GSHADOW,240
.equ GFB,352
.equ GPREV,2272
.equ GSIZE,4352
.equ GPTR,0x1ff8
.equ GSEG,0x1ffa
.org 0x1080
grid_check_track:
 push ax
 push bx
 xor bx,bx
 mov bl,[0x8c89]
 test byte ptr [bx+0x92ae],4
 pop bx
 pop ax
 jnz grid_entry_body

 ljmp 0xcc81,6
.org 0x1100
grid_entry:
 jmp grid_check_track
grid_entry_body:
 push bp
 sub sp,GSIZE
 mov bp,sp
 pusha
 push ds
 push es
 push ss
 pop es
 mov di,bp
 xor ax,ax
 mov cx,GSIZE/2
 cld
 rep stosw
 mov cs:[GPTR],bp
 mov cs:[GSEG],ss
 mov word ptr ss:[bp+GROW],35
 mov word ptr ss:[bp+GPHASE],3
 mov word ptr ss:[bp+GDIRTY],1
 mov al,[0x81cf]
 mov ss:[bp+GOPTIONS],al
 mov ax,[0x81d2]
 mov ss:[bp+GOPTIONS+1],ax
 mov al,[0x81d4]
 mov ss:[bp+GOPTIONS+3],al
 mov byte ptr [0x81cf],7
 mov word ptr [0x81d2],0
 mov byte ptr [0x81d4],0
 mov ax,1
 lcall 0xfbb0,496
 lcall 0x7800,0x50
 mov al,[0x8c89]
 mov [0x8c88],al
 lcall 0xcc81,6
 mov ss:[bp+GKEY],ax

 lcall 0xda43,2
 lcall 0xdd8a,0xe
 mov al,ss:[bp+GOPTIONS]
 mov [0x81cf],al
 mov ax,ss:[bp+GOPTIONS+1]
 mov [0x81d2],ax
 mov al,ss:[bp+GOPTIONS+3]
 mov [0x81d4],al
 xor ax,ax
 mov cs:[GPTR],ax
 lcall 0xfbb0,496
 int 0x43
 pop es
 pop ds
 popa
 mov ax,ss:[bp+GKEY]
 add sp,GSIZE
 pop bp
 retf

.org 0x11c0
grid_poll:
 cmp word ptr cs:[GPTR],0
 jne grid_poll_active
 ljmp 0xb060,0x35d
grid_poll_active:
 push bp
 mov bp,sp
 pusha
 push ds
 push es
 mov bp,cs:[GPTR]

 cmp word ptr ss:[bp+30],0
 je grid_navigation_checked
 mov word ptr ss:[bp+30],0
 mov ax,[0x923e]
 cmp ax,ss:[bp+26]
 jne grid_navigation_checked
 mov ax,[0x9240]
 cmp ax,ss:[bp+28]
 jne grid_navigation_checked
 cmp word ptr ss:[bp+GPHASE],0
 jne grid_move_clamped
 cmp word ptr ss:[bp+GCOL],0
 je grid_move_clamped
 dec word ptr ss:[bp+GCOL]
 mov ax,ss:[bp+GCOL]
 cmp ss:[bp+20],ax
 jbe grid_scan_clamped
 mov ss:[bp+20],ax
grid_scan_clamped:
 mov word ptr ss:[bp+GPHASE],1
 jmp grid_navigation_checked
grid_move_clamped:
 mov word ptr ss:[bp+GPHASE],3
 call grid_clear_bits
grid_navigation_checked:
 cmp word ptr ss:[bp+GPHASE],5
 jne grid_initial_position
 cmp word ptr ss:[bp+24],0
 je grid_jump_done
 dec word ptr ss:[bp+24]
 mov ax,ss:[bp+22]
 jmp grid_result
grid_jump_done:
 mov word ptr ss:[bp+GCOL],0
 mov word ptr ss:[bp+20],0
 mov word ptr ss:[bp+GPHASE],0
grid_initial_position:
 cmp word ptr ss:[bp+GPHASE],3
 jne grid_seek_start

 mov ax,[0x923e]
 mov bl,ah
 xor bh,bh
 dec bx
 shl bx,2
 xor ah,ah
 mov cl,24
 div cl
 xor ah,ah
 add ax,bx
 and ax,15
 mov ss:[bp+20],ax
 mov ss:[bp+GCOL],ax
 mov word ptr ss:[bp+GPHASE],4
grid_seek_start:
 cmp word ptr ss:[bp+GPHASE],4
 jne grid_collect_ready
 cmp word ptr ss:[bp+GCOL],0
 je grid_seek_done
 dec word ptr ss:[bp+GCOL]
 mov ax,0x7b
 jmp grid_result
grid_seek_done:
 mov word ptr ss:[bp+GPHASE],0
grid_collect_ready:
 call grid_collect
 cmp word ptr ss:[bp+GPHASE],2
 je grid_interactive
 cmp word ptr ss:[bp+GPHASE],0
 jne grid_scan_back
 cmp word ptr ss:[bp+GCOL],15
 je grid_scan_turn
 inc word ptr ss:[bp+GCOL]
 mov ax,0x7d
 jmp grid_result
grid_scan_turn:
 mov word ptr ss:[bp+GPHASE],1
grid_scan_back:
 mov ax,ss:[bp+20]
 cmp ss:[bp+GCOL],ax
 je grid_scan_done
 dec word ptr ss:[bp+GCOL]
 mov ax,0x7b
 jmp grid_result
grid_scan_done:
 mov word ptr ss:[bp+GPHASE],2
 mov word ptr ss:[bp+GDIRTY],1
grid_interactive:
 call grid_draw
 push 0x74
 lcall 0xb060,0x35d
 add sp,2
 or ax,ax
 jz grid_result
 mov ss:[bp+18],ax
 mov word ptr ss:[bp+GDIRTY],1
 cmp ax,0x5e
 je grid_up
 cmp ax,0x21
 je grid_down
 cmp ax,0x5b
 je grid_bar
 cmp ax,0x3c
 je grid_previous
 cmp ax,0x5d
 je grid_bar
 cmp ax,0x3e
 je grid_next
 cmp ax,0x2b
 je grid_next
 cmp ax,0x1c
 je grid_next
 cmp ax,0x2d
 je grid_previous
 cmp ax,0x1d
 je grid_previous
 cmp ax,0x7b
 je grid_previous
 cmp ax,0x7d
 je grid_next
 cmp ax,0x78
 je grid_toggle
 cmp ax,13
 je grid_toggle
 cmp ax,0x79
 je grid_consumed
 cmp ax,0x7a
 je grid_audition
 cmp ax,0x75
 je grid_options
 cmp ax,0x44
 jne grid_result

 push 16
 push ss
 lea ax,[bp+GTEMP+24]
 push ax
 push 5
 lcall 0xd8bc,0x1c
 add sp,8
 cmp ax,3
 jb grid_consumed
 mov al,ss:[bp+GTEMP+24]
 and al,0xf0
 cmp al,0x90
 jne grid_consumed
 cmp byte ptr ss:[bp+GTEMP+26],0
 je grid_consumed
 xor ax,ax
 mov al,ss:[bp+GTEMP+25]
 cmp ax,35
 jb grid_consumed
 cmp ax,98
 ja grid_consumed
 mov ss:[bp+GROW],ax
 jmp grid_toggle

grid_up:
 cmp word ptr ss:[bp+GROW],35
 jbe grid_consumed
 dec word ptr ss:[bp+GROW]
 jmp grid_consumed
grid_down:
 cmp word ptr ss:[bp+GROW],98
 jae grid_consumed
 inc word ptr ss:[bp+GROW]
 jmp grid_consumed
grid_bar:
 mov bx,16
 cmp ax,0x5b
 je grid_bar_back
 mov dx,[0x9238]
 cmp [0x9240],dx
 jae grid_wrap
 sub bx,ss:[bp+GCOL]
 mov ax,0x7d
 jmp grid_bar_start
grid_bar_back:
 cmp word ptr [0x9240],1
 jne grid_bar_prior_page
 xor bx,bx
grid_bar_prior_page:
 add bx,ss:[bp+GCOL]
 mov ax,0x7b
grid_bar_start:
 mov ss:[bp+22],ax
 mov ss:[bp+24],bx
 call grid_clear_bits
 mov word ptr ss:[bp+GPHASE],5
 jmp grid_consumed
grid_previous:
 cmp word ptr [0x9240],1
 jne grid_previous_allowed
 cmp word ptr [0x923e],0x0100
 je grid_consumed
grid_previous_allowed:
 cmp word ptr ss:[bp+GCOL],0
 je grid_shift_left
 dec word ptr ss:[bp+GCOL]
 jmp grid_previous_key
grid_shift_left:
 mov word ptr ss:[bp+GCOL],15
 mov word ptr ss:[bp+20],15
 mov word ptr ss:[bp+GPHASE],4
 call grid_clear_bits
grid_previous_key:
 mov ax,0x7b
 jmp grid_result
grid_next:
 mov dx,[0x9238]
 cmp [0x9240],dx
 jb grid_next_allowed

 mov ax,[0x923e]
 mov bx,ax
 and bx,255
 mov al,ah
 xor ah,ah
 dec ax
 mul word ptr [0x9248]
 add ax,bx
 add ax,24
 cmp ax,[0x9246]
 jae grid_wrap
grid_next_allowed:
 cmp word ptr ss:[bp+GCOL],15
 je grid_shift_right
 inc word ptr ss:[bp+GCOL]
 jmp grid_next_key
grid_shift_right:
 mov word ptr ss:[bp+GCOL],0
 mov word ptr ss:[bp+20],0
 mov word ptr ss:[bp+GPHASE],0
 call grid_clear_bits
grid_next_key:
 mov ax,0x7d
 jmp grid_result
grid_wrap:

 lcall 0xcc81,0x7c1
 lcall 0xda38,2
 push 1
 push 0x0100
 lcall 0xe566,0xa
 add sp,4
 mov ax,[0x923e]
 mov [0xfa63],ax
 mov ax,[0x9240]
 mov [0xfa65],ax
 lcall 0xda43,2
 lcall 0xcc81,0x5f7
 mov word ptr [0xfa61],1
 push 1
 lcall 0xcc81,0x4f2
 add sp,2
 mov word ptr ss:[bp+30],0
 mov word ptr ss:[bp+GPHASE],3
 call grid_clear_bits
 jmp grid_consumed

grid_toggle:
 mov si,ss:[bp+GROW]
 sub si,35
 shl si,1
 mov cx,ss:[bp+GCOL]
 mov ax,1
 shl ax,cl
 test ss:[bp+si+GBITS],ax
 jnz grid_erase
grid_add:
 mov word ptr ss:[bp+16],1
 call grid_make_note
 lcall 0xcc81,0x7c1
 push 0
 push 7
 push ss
 lea ax,[bp+GTEMP]
 push ax
 lcall 0xdb28,0xd
 add sp,8

 xor bx,bx
 mov bl,[0x8c89]
 or byte ptr [bx+0x92ae],2
 jmp grid_refresh_native
grid_audition:
 call grid_make_note
 push 7
 push ss
 lea ax,[bp+GTEMP]
 push ax
 lcall 0xdce4,0xc
 add sp,6
 lcall 0xdd8a,0xe
 jmp grid_consumed
grid_make_note:
 mov byte ptr ss:[bp+GTEMP],0x98
 mov al,[0x8c89]
 mov [0x8c88],al
 mov ss:[bp+GTEMP+1],al
 mov ax,ss:[bp+GROW]
 mov ss:[bp+GTEMP+2],al
 mov word ptr ss:[bp+GTEMP+3],0x407f
 mov word ptr ss:[bp+GTEMP+5],23
 ret
grid_erase:
 mov al,[0x8c89]
 mov [0x8c88],al
 mov word ptr ss:[bp+16],0
 mov byte ptr ss:[bp+GTEMP],0x98
 mov ax,ss:[bp+GROW]
 mov ss:[bp+GTEMP+2],al
 lcall 0xcc81,0x7c1
 push ss
 lea ax,[bp+GTEMP]
 push ax
 lcall 0xdb28,0x1e1
 add sp,4
grid_refresh_native:
 mov word ptr [0xfa61],1
 push 1
 lcall 0xcc81,0x4f2
 add sp,2
 cmp word ptr ss:[bp+16],1
 jne grid_consumed
 cmp word ptr ss:[bp+18],0x44
 je grid_audition
grid_consumed:
 xor ax,ax
 jmp grid_result
grid_options:
 xor ax,ax
 lcall 0xfbb0,496
 int 0x43
 mov word ptr ss:[bp+GVALID],0
 mov ax,0x75
grid_result:
 mov ss:[bp+GKEY],ax
 cmp ax,0x7b
 je grid_remember_position
 cmp ax,0x7d
 jne grid_return_registers
grid_remember_position:
 mov word ptr ss:[bp+30],1
 mov ax,[0x923e]
 mov ss:[bp+26],ax
 mov ax,[0x9240]
 mov ss:[bp+28],ax
grid_return_registers:
 pop es
 pop ds
 popa
 pop bp
 push bp
 mov bp,cs:[GPTR]
 mov ax,ss:[bp+GKEY]
 pop bp
 retf

grid_collect:
 pusha

 mov cx,ss:[bp+GCOL]
 mov dx,1
 shl dx,cl
 mov bx,35
 xor si,si
grid_collect_loop:
 mov ax,ss:[bp+si+GBITS]
 push dx
 not dx
 and ax,dx
 pop dx
 cmp byte ptr [bx+0xfcb6],0xff
 je grid_collect_selected
 or ax,dx
grid_collect_selected:
 cmp word ptr [0x95e2],7
 jne grid_collect_save
 mov cl,[0xe75e]
 and cl,0xf8
 cmp cl,0x98
 jne grid_collect_save
 cmp bl,[0xe760]
 jne grid_collect_save
 or ax,dx
grid_collect_save:
 cmp ax,ss:[bp+si+GBITS]
 je grid_collect_unchanged
 mov word ptr ss:[bp+GDIRTY],1
 mov ss:[bp+si+GBITS],ax
grid_collect_unchanged:
 add si,2
 inc bx
 cmp bx,99
 jb grid_collect_loop
 popa
 ret

grid_clear_bits:
 push es
 push ss
 pop es
 lea di,[bp+GBITS]
 xor ax,ax
 mov cx,64
 cld
 rep stosw
 pop es
 ret

grid_draw:
 cmp word ptr ss:[bp+GDIRTY],0
 jne grid_redraw
 ret
grid_redraw:
 pusha
 push es
 mov ax,1
 lcall 0xfbb0,496
 mov byte ptr [0x81cf],7
 mov byte ptr [0x81d4],0
 mov word ptr [0x81d2],0
 push ss
 pop es
 lea di,[bp+GFB]
 xor ax,ax
 mov cx,960
 cld
 rep stosw
 mov bx,2
 mov dx,2
 mov si,offset grid_title
 call grid_text

 mov ax,0x40
 mov es,ax
 mov si,0x662b+250
 mov bx,158
 mov dx,2
 mov cx,9
grid_now:
 mov al,es:[si]
 call grid_char
 inc si
 add bx,6
 loop grid_now
 mov si,offset grid_steps
 mov bx,80
 mov dx,9
 call grid_text
 mov ax,ss:[bp+GROW]
 sub ax,35
 and ax,0xfffc
 add ax,35
 mov ss:[bp+GTEMP+12],ax
 mov word ptr ss:[bp+GTEMP+14],0
grid_row_loop:
 mov ax,ss:[bp+GTEMP+14]
 imul ax,ax,10
 add ax,17
 mov ss:[bp+GTEMP+16],ax
 mov ax,ss:[bp+GTEMP+12]
 mov cx,24
 mul cx
 les di,[0xe5f9]
 add di,ax
 sub di,0x30a
 xor ax,ax
 mov al,es:[di]
 cmp ax,128
 jae grid_no_sound
 mov cx,36
 mul cx
 add ax,0x4800
 mov si,ax
 mov ax,0xa2ae
 mov es,ax
 mov bx,2
 mov dx,ss:[bp+GTEMP+16]
 mov cx,12
grid_name:
 mov al,es:[si]
 cmp al,32
 jae grid_name_char
 mov al,32
grid_name_char:
 call grid_char
 inc si
 add bx,6
 loop grid_name
 jmp grid_cells
grid_no_sound:
 mov bx,2
 mov dx,ss:[bp+GTEMP+16]
 mov al,78
 call grid_char
 mov ax,ss:[bp+GTEMP+12]
 mov cl,10
 div cl
 push ax
 add al,48
 add bx,6
 call grid_char
 pop ax
 mov al,ah
 add al,48
 add bx,6
 call grid_char
 mov bx,25
 mov dx,ss:[bp+GTEMP+16]
 mov si,offset grid_empty
 call grid_text
grid_cells:
 mov ax,ss:[bp+GTEMP+12]
 cmp ax,ss:[bp+GROW]
 jne grid_row_not_selected
 push bp
 add bp,3612
 mov bx,1
 mov dx,ss:[bp+GTEMP+16-3612]
 mov cx,76
 mov ax,7
 lcall 0xf100,24
 pop bp
grid_row_not_selected:
 mov si,ss:[bp+GTEMP+12]
 sub si,35
 shl si,1
 mov di,ss:[bp+si+GBITS]
 mov word ptr ss:[bp+GTEMP+18],0
grid_cell:
 mov ax,ss:[bp+GTEMP+18]
 imul ax,ax,10
 add ax,79
 mov bx,ax
 mov dx,ss:[bp+GTEMP+16]
 dec dx
 mov cx,9
 mov si,9
 lcall 0xfbb0,0x28a0
 test di,1
 jz grid_cell_empty
 push bx
 push dx
 add bx,2
 add dx,2
 mov cx,5
 mov si,5
grid_fill_row:
 push cx
 push bx
grid_fill_col:
 lcall 0xfbb0,0x2890
 inc bx
 loop grid_fill_col
 pop bx
 pop cx
 inc dx
 dec si
 jnz grid_fill_row
 pop dx
 pop bx
grid_cell_empty:
 mov ax,ss:[bp+GTEMP+12]
 cmp ax,ss:[bp+GROW]
 jne grid_cell_next
 mov ax,ss:[bp+GTEMP+18]
 cmp ax,ss:[bp+GCOL]
 jne grid_cell_next

 push bp
 add bp,3612
 inc bx
 inc dx
 mov cx,7
 mov ax,7
 lcall 0xf100,24
 pop bp
grid_cell_next:
 shr di,1
 inc word ptr ss:[bp+GTEMP+18]
 cmp word ptr ss:[bp+GTEMP+18],16
 jb grid_cell
 inc word ptr ss:[bp+GTEMP+12]
 inc word ptr ss:[bp+GTEMP+14]
 cmp word ptr ss:[bp+GTEMP+14],4
 jb grid_row_loop
 lcall 0x7800,0x58
 mov bx,3
 mov dx,57
 mov si,offset grid_footer
 call grid_text
 cmp word ptr ss:[bp+GVALID],0
 jne grid_flush
 mov ax,0x0032
 call grid_lcd
 mov ax,0x0107
 call grid_lcd
 mov ax,0x021d
 call grid_lcd
 mov ax,0x033f
 call grid_lcd
 mov ax,0x0800
 call grid_lcd
 mov ax,0x0900
 call grid_lcd
grid_flush:
 xor di,di
 mov bx,0xffff
 mov cx,1920
grid_flush_byte:
 mov al,ss:[bp+di+GFB]
 cmp word ptr ss:[bp+GVALID],0
 je grid_flush_changed
 cmp al,ss:[bp+di+GPREV]
 je grid_flush_next
grid_flush_changed:
 cmp bx,di
 je grid_flush_write
 mov ax,di
 mov ah,0x0a
 call grid_lcd
 mov ax,di
 mov al,ah
 mov ah,0x0b
 call grid_lcd
 mov bx,di
grid_flush_write:
 mov al,ss:[bp+di+GFB]
 mov ss:[bp+di+GPREV],al
 mov ah,0x0c
 call grid_lcd
 inc bx
grid_flush_next:
 inc di
 loop grid_flush_byte
 mov word ptr ss:[bp+GVALID],1
 mov word ptr ss:[bp+GDIRTY],0
 pop es
 popa
 ret
grid_text:
 pusha
grid_text_loop:
 mov al,cs:[si]
 inc si
 or al,al
 jz grid_text_done
 call grid_char
 add bx,6
 jmp grid_text_loop
grid_text_done:
 popa
 ret
grid_char:
 mov ah,5
 lcall 0xfbb0,0x2880
 ret
grid_lcd:
 lcall 0xfbb0,0x28b0
 ret
grid_title: .asciz "STEP GRID 1/16"
grid_footer: .asciz "ON/OFF              PLAY      OPTIONS"
grid_empty: .asciz "--"
grid_steps: .asciz "01     05    09     13"

.include "mainbars.S"

.org 0x1c80
grid_navigation_audio:
 cmp word ptr cs:[GPTR],0
 jne grid_navigation_silent
 ljmp 0xda20,0xc
grid_navigation_silent:
 retf

.org 0x1e00
grid_key_filter:
 cmp word ptr cs:[GPTR],0
 jne 8f
 ljmp 0x7400,0x110
8:
 mov al,ss:[bp-1]
 cmp al,13
 je grid_key_direct
 cmp al,0x3c
 je grid_key_direct
 cmp al,0x3e
 je grid_key_direct
 cmp al,0x2b
 je grid_key_direct
 cmp al,0x2d
 je grid_key_direct
 cmp al,0x1c
 je grid_key_direct
 cmp al,0x1d
 je grid_key_direct
grid_key_native:
 ljmp 0xfbb0,0x28c0
grid_key_direct:
 xor ah,ah
 pop di
 pop si
 leave
 retf

.org 0x1e40
main_key_fallback:
 jmp main_bars_key_filter

.org 0x1e50
octave_margin:
 push si
 push bx
 push ax
 push dx
 mov si,es:[di+BESTLAG]
 shl si,1
 sub si,cx
 add si,2
 cmp si,4
 jbe octave_near
 mov si,es:[di+BESTLAG]
 imul si,si,3
 sub si,cx
 add si,2
 cmp si,4
 ja octave_accept
octave_near:
 mov ax,es:[di+9008]
 mov dx,es:[di+9010]
 mov bx,ax
 mov si,dx
 shr si,1
 rcr bx,1
 shr si,1
 rcr bx,1
 shr si,1
 rcr bx,1
 add ax,bx
 adc dx,si
 pop si
 pop bx
 cmp si,dx
 ja octave_accept_popped
 jb octave_reject_popped
 cmp bx,ax
 ja octave_accept_popped
octave_reject_popped:
 mov ax,bx
 mov dx,si
 pop bx
 pop si
 stc
 ret
octave_accept:
 pop dx
 pop ax
 pop bx
 pop si
 clc
 ret
octave_accept_popped:
 mov ax,bx
 mov dx,si
 pop bx
 pop si
 clc
 ret

.org 0x1ff8
 .word 0,0
