cursor_poll:
 SAVE
 cmp word [bp+PAGE],0
 je .wave_page
 cmp word [bp+PAGE],1
 jne .done
 cmp word [bp+C_VIEW],2
 jne .done
.wave_page:
 cmp word [bp+PENDING],0
 je .cursor
 cmp word [bp+APPROX],0
 jne .cursor
 call waiting_poll
 jmp .done
.cursor:
 mov ax,[0xd69f]
 sub ax,[bp+PLAY_TICK]
 cmp ax,4
 jb .done
 mov ax,[0xd69f]
 mov [bp+PLAY_TICK],ax
 mov word [bp+PLAY_NEXT],0xffff
 cmp word [bp+STATUS],0
 jne .paint
 cmp word [bp+COUNT],0
 je .paint
 cmp byte [0x9757],0
 jne .done

 pushf
 cli
 mov ax,0xfb00
 mov es,ax
 les bx,[es:0x0846]
 cmp word [es:bx],1
 jb .locked
 cmp word [es:bx+2],0xffff
 jne .locked
 call 0xd1f7:0x0126
 popf
 or ax,ax
 jnz .done

 mov si,[bp+PLAY_VOICE]
 cmp si,32
 jae .search
 call cursor_voice
 jnc .found
.search:
 xor si,si
 mov bx,0xffff
 mov cx,bx
 mov di,bx
.voice:
 call cursor_voice
 jc .next
 cmp dx,cx
 ja .next
 jb .earlier
 cmp ax,di
 jae .next
.earlier:
 mov bx,si
 mov di,ax
 mov cx,dx
.next:
 inc si
 cmp si,32
 jb .voice
 cmp bx,32
 jae .none
 mov si,bx
 mov ax,di
 mov dx,cx
 jmp .found
.none:
 mov word [bp+PLAY_VOICE],0xffff
 jmp .release
.found:
 mov [bp+PLAY_VOICE],si
 sub ax,[bp+VIEW_START]
 sbb dx,[bp+VIEW_START+2]
 jc .release
 cmp dx,[bp+VIEW_LENGTH+2]
 ja .release
 jb .visible
 cmp ax,[bp+VIEW_LENGTH]
 jae .release
.visible:
 add ax,[bp+VIEW_START]
 adc dx,[bp+VIEW_START+2]
 call coordinate
 mov [bp+PLAY_NEXT],bx
.release:
 call 0xd1f7:0x012f
.paint:
 mov bx,[bp+PLAY_X]
 cmp bx,[bp+PLAY_NEXT]
 je .done
 xor di,di
 call cursor_column
 mov bx,[bp+PLAY_NEXT]
 mov di,1
 call cursor_column
 mov [bp+PLAY_X],bx
.done:
 RESTORE
 ret
.locked:
 popf
 jmp .done

cursor_voice:
 push bx
 push cx
 push di

 mov bx,si
 shl bx,1
 cmp word [bx+0xe450],0
 jne .allocated
 cmp byte [si+0xe599],0xff
 je .absent
.allocated:

 mov di,2
.read:
 pushf
 cli
 mov ax,si
 out 0x60,ax
 in ax,0x64
 mov dx,ax
 in ax,0x66
 test ax,0x100
 jz .inactive
 and ax,255
 mov bx,ax
 in ax,0x62
 push ax
 in ax,0x64
 cmp ax,dx
 jne .retry
 in ax,0x66
 and ax,255
 cmp ax,bx
 jne .retry
 pop ax
 popf
 mov cx,12
.shift:
 clc
 rcr dx,1
 rcr ax,1
 loop .shift
 mov cl,4
 shl bl,cl
 or dl,bl
 sub ax,[bp+BASE]
 sbb dx,[bp+BASE+2]
 jc .absent
 cmp dx,[bp+LENGTH+2]
 jb .present
 ja .right_channel
 cmp ax,[bp+LENGTH]
 jb .present
.right_channel:
 cmp word [bp+STEREO],1
 jne .absent
 sub ax,[bp+LENGTH]
 sbb dx,[bp+LENGTH+2]
 cmp dx,[bp+LENGTH+2]
 jb .present
 ja .absent
 cmp ax,[bp+LENGTH]
 jae .absent
.present:
 clc
 jmp .return
.inactive:
 popf
 jmp .absent
.retry:
 pop ax
 popf
 dec di
 jnz .read
.absent:
 stc
.return:
 pop di
 pop cx
 pop bx
 ret

cursor_column:
 SAVE
 cmp bx,PLOT_X
 jb .done
 cmp bx,PLOT_X+PLOT_COLS
 jae .done
 mov cx,bx
 and cx,7
 mov dx,1
 shl dx,cl
 or di,di
 jnz .mask
 xor dx,dx
.mask:
 mov cl,3
 shr bx,cl
 add bx,300
 mov cx,33
.row:
 mov ax,bx
 mov ah,10
 call lcd
 mov ax,bx
 mov al,ah
 mov ah,11
 call lcd
 mov si,bx
 add si,bp
 mov al,[ss:si+FRAME]
 xor al,dl
 mov ah,12
 call lcd
 cmp word [bp+LCDERR],0
 jne .done
 add bx,30
 loop .row
.done:
 RESTORE
 ret
