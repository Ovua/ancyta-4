chop_warm_all:
 SAVE
 mov word [bp+C_PROGRESS_MODE],2
 mov word [bp+C_WARM],0

 mov si,-50
.save:
 push word [ss:bp+si]
 add si,2
 cmp si,-20
 jb .save
 push word [bp+ZOOM]
 push word [bp+VIEW_START]
 push word [bp+VIEW_START+2]
 push word [bp+VIEW_LENGTH]
 push word [bp+VIEW_LENGTH+2]
 mov word [bp+ZOOM],0
 mov word [bp+VIEW_START],0
 mov word [bp+VIEW_START+2],0
.sound:
 call chop_warm_descriptor
 mov word [bp+STATUS],0
 mov word [bp+SCANKEY],0
 mov word [bp+C_LAST_PROGRESS],0xffff
 call loading_draw
 call scan_wave
 cmp word [bp+SCANKEY],0
 jne .cancel
 cmp word [bp+LCDERR],0
 jne .cancel
 cmp word [bp+COLUMN],PLOT_COLS
 jne .cancel
 call bpm_finish
 cmp word [bp+SCANKEY],0
 jne .cancel
 call cache_store
 inc word [bp+C_WARM]
 mov ax,[bp+C_WARM]
 cmp ax,[bp+C_PARTS]
 jb .sound

 mov word [bp+C_WARM],0
.verify:
 call chop_warm_descriptor
 call cache_fetch
 cmp word [bp+PENDING],0
 jne .cancel
 inc word [bp+C_WARM]
 mov ax,[bp+C_WARM]
 cmp ax,[bp+C_PARTS]
 jb .verify
 jmp .restore
.cancel:
 mov word [bp+C_ABORT],1
.restore:
 pop word [bp+VIEW_LENGTH+2]
 pop word [bp+VIEW_LENGTH]
 pop word [bp+VIEW_START+2]
 pop word [bp+VIEW_START]
 pop word [bp+ZOOM]
 mov si,-22
.pop:
 pop word [ss:bp+si]
 sub si,2
 cmp si,-50
 jge .pop
 mov word [bp+SCANKEY],0
 RESTORE
 ret

chop_warm_descriptor:
 mov ax,0xa2ae
 mov es,ax
 mov si,[bp+C_WARM]
 xor ax,ax
 mov al,[ss:bp+si+C_IDS]
 mov cx,36
 mul cx
 add ax,0x4800
 mov [bp+DESC],ax
 mov bx,ax
 mov ax,[es:bx+0x1c]
 mov dx,[es:bx+0x1e]
 mov [bp+LENGTH],ax
 mov [bp+LENGTH+2],dx
 mov [bp+VIEW_LENGTH],ax
 mov [bp+VIEW_LENGTH+2],dx
 mov [bp+END],ax
 mov [bp+END+2],dx
 mov word [bp+START],0
 mov word [bp+START+2],0
 mov ax,[es:bx+0x20]
 mov dx,[es:bx+0x22]
 mov [bp+BASE],ax
 mov [bp+BASE+2],dx
 xor ax,ax
 cmp byte [es:bx+0x13],0
 je .mono
 inc ax
.mono:
 mov [bp+STEREO],ax
 ret

loading_draw:
 SAVE
 mov ax,ss
 mov es,ax
 lea di,[bp+FRAME]
 xor ax,ax
 mov cx,960
 rep stosw
 mov bx,72
 mov dx,4
 mov si,loading_copy-$$
 cmp word [bp+C_PROGRESS_MODE],2
 jne .title
 mov si,loading_waves-$$
.title:
 call text
 xor si,si
.pad:
 mov ax,si
 and ax,3
 mov cx,10
 mul cx
 mov bx,ax
 add bx,101
 mov ax,si
 mov cl,2
 shr ax,cl
 mov cx,7
 mul cx
 add ax,17
 mov dx,ax
 mov cx,7
 mov di,5
 call outline
 inc si
 cmp si,16
 jb .pad
 mov bx,84
 mov dx,47
 mov si,loading_count-$$
 call text
 mov ax,[bp+C_MADE]
 cmp word [bp+C_PROGRESS_MODE],2
 jne .index
 mov ax,[bp+C_WARM]
.index:
 inc ax
 call chop_small_number
 mov al,'/'
 call character
 add bx,6
 mov ax,[bp+C_PARTS]
 call chop_small_number
 xor bx,bx
 mov dx,57
 mov si,loading_cancel-$$
 call text
 call flush
 RESTORE
 ret

loading_tick:
 SAVE
 mov ax,[bp+COLUMN]
 xor dx,dx
 mov cx,15
 div cx
 cmp ax,15
 jbe .bounded
 mov ax,15
.bounded:
 cmp ax,[bp+C_LAST_PROGRESS]
 je .done
 mov [bp+C_LAST_PROGRESS],ax
 mov si,ax
 and ax,3
 mov cx,10
 mul cx
 mov bx,ax
 add bx,102
 mov ax,si
 mov cl,2
 shr ax,cl
 mov cx,7
 mul cx
 add ax,18
 mov dx,ax
 mov cx,5
 mov di,3
 call invert_rect

 mov si,510
 mov di,28
.row:
 mov bx,si
 add bx,12
 mov ax,bx
 mov ah,10
 call lcd
 mov ax,bx
 mov al,ah
 mov ah,11
 call lcd
 mov cx,6
.byte:
 push si
 mov si,bx
 add si,bp
 mov al,[ss:si+FRAME]
 pop si
 mov ah,12
 call lcd
 inc bx
 loop .byte
 add si,30
 dec di
 jnz .row
.done:
 RESTORE
 ret
loading_copy: db 'COPYING SAMPLES',0
loading_waves: db 'PREPARING WAVES',0
loading_count: db 'PAD ',0
loading_cancel: db 'MAIN / F4: CANCEL',0

waiting_draw:
 SAVE
 xor si,si
.pad:
 mov ax,si
 and ax,3
 mov cx,7
 mul cx
 mov bx,ax
 add bx,107
 mov ax,si
 mov cl,2
 shr ax,cl
 mov cx,6
 mul cx
 add ax,13
 mov dx,ax
 mov cx,5
 mov di,5
 call outline
 inc bx
 inc dx
 mov cx,3
 mov di,3
 push bx
 mov ax,[0xd69f]
 mov cl,4
 shr ax,cl
 and ax,15
 pop bx
 cmp ax,si
 jne .clear
 mov cx,3
 call invert_rect
 jmp .next
.clear:
 mov di,3
.row:
 mov cx,3
.col:
 call clear_pixel
 inc bx
 loop .col
 sub bx,3
 inc dx
 dec di
 jnz .row
.next:
 inc si
 cmp si,16
 jb .pad
 mov bx,90
 mov dx,40
 mov si,waiting-$$
 call text
 RESTORE
 ret
waiting_poll:
 SAVE
 cmp byte [0xa7ae],0
 jne .done
 test byte [0xa7af],0x3f
 jnz .done
 mov ax,[0xd69f]
 sub ax,[bp+PLAY_TICK]
 cmp ax,16
 jb .done
 mov ax,[0xd69f]
 mov [bp+PLAY_TICK],ax

 mov dx,13
.clear_row:
 mov bx,107
.clear_col:
 call clear_pixel
 inc bx
 cmp bx,133
 jb .clear_col
 inc dx
 cmp dx,36
 jb .clear_row
 call waiting_draw

 mov si,403
 mov di,23
.row:
 mov ax,si
 mov ah,10
 call lcd
 mov ax,si
 mov al,ah
 mov ah,11
 call lcd
 mov cx,4
 mov bx,si
.byte:
 push si
 mov si,bx
 add si,bp
 mov al,[ss:si+FRAME]
 pop si
 mov ah,12
 call lcd
 inc bx
 loop .byte
 add si,30
 dec di
 jnz .row
.done:
 RESTORE
 ret

wave_deferred_draw:
 SAVE
 mov bx,78
 mov dx,15
 mov si,wave_not_ready-$$
 call text
 mov bx,60
 mov dx,30
 mov si,wave_after_stop-$$
 call text
 RESTORE
 ret
wave_not_ready: db 'WAVE NOT READY',0
wave_after_stop: db 'READ WHEN AUDIO STOPS',0
