short_preview_duration:
 push bx
 push cx
 push es
 or dx,dx
 jnz .original
 cmp ax,30
 ja .original

 push ax
 les bx,[bp-4]
 mov ax,[es:bx+0x14]
 mov cx,[es:bx+0x16]
 add ax,[bp-0x18]
 adc cx,[bp-0x16]
 jc .empty
 cmp cx,[es:bx+0x1a]
 jb .positive
 ja .empty
 cmp ax,[es:bx+0x18]
 jae .empty
.positive:
 pop ax
 or ax,ax
 jnz .return
 inc ax
 jmp .return
.empty:
 pop ax
.original:
 sub ax,30
 sbb dx,0
.return:
 pop es
 pop cx
 pop bx
 jmp 0xcfc6:0x06a3

volume_adjust:
 mov word [bp+DIGITS],0
 mov ax,[0xd69a]
 or ax,ax
 jnz .repeat
 inc ax
.repeat:
 cmp ax,200
 jbe .bounded
 mov ax,200
.bounded:
 imul si
 mov si,ax
 call volume_value
 add ax,si
 call volume_store
 call volume_fast_draw
 jmp input_wait
volume_commit:
 cmp word [bp+DIGITS],0
 je .done
 mov ax,[bp+DRAFT]
 call volume_store
 mov word [bp+DIGITS],0
.done:
 ret
volume_value:
 push es
 push bx
 mov ax,0xa2ae
 mov es,ax
 mov bx,[bp+DESC]
 xor ax,ax
 mov al,[es:bx+17]
 pop bx
 pop es
 ret
volume_store:
 cmp ax,200
 jle .low
 mov ax,200
.low:
 or ax,ax
 jns .store
 xor ax,ax
.store:
 push es
 push bx
 push dx
 mov dx,0xa2ae
 mov es,dx
 mov bx,[bp+DESC]
 cmp bx,0x4800
 jb .done
 cmp bx,0x59dc
 ja .done
 mov [es:bx+17],al
.done:
 pop dx
 pop bx
 pop es
 ret
draw_volume:
 SAVE
 mov bx,144
 mov dx,1
 mov si,volume_label-$$
 call text
 call volume_value
 cmp word [bp+PAGE],0
 jne .value
 cmp word [bp+FIELD],4
 jne .value
 cmp word [bp+DIGITS],0
 je .value
 mov ax,[bp+DRAFT]
 cmp ax,200
 jbe .value
 mov ax,200
.value:
 call ui_integer
 RESTORE
 ret
volume_box:
 SAVE
 mov bx,155
 xor dx,dx
 mov cx,20
 mov di,9
 call outline
 RESTORE
 ret
volume_fast_draw:
 SAVE
 cmp word [bp+PENDING],0
 je .ready
 cmp word [bp+APPROX],0
 je .done
.ready:
 mov bx,144
 xor dx,dx
 mov cx,32
 mov di,9
 call ui_clear_rect
 call draw_volume
 call volume_box
 mov si,18
 mov bx,4
 mov di,9
 call ui_flush_rows
.done:
 RESTORE
 ret
volume_label: db 'V:',0

draw_scale:
 SAVE
 cmp word [bp+PAGE],0
 jne .eligible
 cmp word [bp+FIELD],5
 je .done
.eligible:
 cmp word [bp+DISPLAY_SCALE],1
 je .done
 mov bx,176
 mov dx,1
 mov si,units_ten-$$
 cmp word [bp+DISPLAY_SCALE],10
 je .text
 mov si,units_hundred-$$
.text:
 call text
.done:
 RESTORE
 ret

defaults_pointer:
 cmp ax,128
 jae .invalid
 mov cx,ax
 and cx,7
 xor dx,dx
 mov dl,1
 shl dl,cl
 mov cl,3
 shr ax,cl
 mov bx,ax
 add bx,0x7fec
 mov ax,CACHE_SEG
 mov es,ax
 cmp word [es:0],0x5756
 jne .invalid
 cmp word [es:2],0x3035
 jne .invalid
 clc
 ret
.invalid:
 stc
 ret
defaults_forget:
 pushf
 SAVE
 call defaults_pointer
 jc .done
 not dl
 and [es:bx],dl
.done:
 RESTORE
 popf
 ret
defaults_mark:
 pushf
 SAVE
 call defaults_pointer
 jc .done
 or [es:bx],dl
.done:
 RESTORE
 popf
 ret
ensure_sound_defaults:
 pushf
 SAVE
 mov si,ax
 call defaults_pointer
 jc .done
 test [es:bx],dl
 jnz .done
 mov di,bx
 push dx
 mov ax,si
 mov bx,36
 mul bx
 mov bx,ax
 add bx,0x4800
 mov ax,0xa2ae
 mov es,ax
 cmp byte [es:bx],0
 je .invalid
 mov ax,[es:bx+0x1c]
 mov dx,[es:bx+0x1e]
 cmp dx,0x100
 jae .invalid
 mov cx,ax
 or cx,dx
 jz .invalid

 push ax
 push dx
 mov ax,[es:bx+0x20]
 mov dx,[es:bx+0x22]
 add ax,[es:bx+0x1c]
 adc dx,[es:bx+0x1e]
 jc .range_invalid
 cmp byte [es:bx+0x13],0
 je .capacity
 add ax,[es:bx+0x1c]
 adc dx,[es:bx+0x1e]
 jc .range_invalid
.capacity:
 mov si,[0xfacc]
 or si,si
 jz .range_invalid
 cmp si,16
 ja .range_invalid
 shl si,1
 shl si,1
 shl si,1
 shl si,1
 cmp dx,si
 ja .range_invalid
 jb .fits
 or ax,ax
 jnz .range_invalid
.fits:
 pop dx
 pop ax
 pop cx
 pushf
 cli
 mov word [es:bx+0x14],0
 mov word [es:bx+0x16],0
 mov [es:bx+0x18],ax
 mov [es:bx+0x1a],dx
 mov byte [es:bx+0x12],0
 mov ax,CACHE_SEG
 mov es,ax
 or [es:di],cl
 popf
 jmp .done
.range_invalid:
 add sp,4
.invalid:
 pop cx
.done:
 RESTORE
 popf
 ret

native_sound_defaults:
 pushf
 push ax
 xor ax,ax
 mov al,[bp-0x5c]
 call ensure_sound_defaults
 pop ax
 popf
 mov al,0xff
 mov [bp-0x5a],al
 jmp 0xcfc6:0x03e0
