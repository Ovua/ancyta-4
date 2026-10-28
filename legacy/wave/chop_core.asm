chop_partition:
 SAVE
 mov ax,[bp+C_PARTS]
 dec ax
 cmp ax,63
 ja .bad
 mov ax,[bp+END]
 mov dx,[bp+END+2]
 sub ax,[bp+START]
 sbb dx,[bp+START+2]
 jc .bad
 or dx,dx
 jnz .divide
 cmp ax,[bp+C_PARTS]
 jb .bad
.divide:
 mov cx,[bp+C_PARTS]
 call divide32
 mov [bp+C_QUOT],ax
 mov [bp+C_QUOT+2],di
 mov [bp+C_REM],dx
 mov word [bp+C_ACC],0
 mov ax,[bp+START]
 mov dx,[bp+START+2]
 lea si,[bp+C_BOUND]
 inc cx
.boundary:
 mov [ss:si],ax
 mov [ss:si+2],dx
 add si,4
 add ax,[bp+C_QUOT]
 adc dx,[bp+C_QUOT+2]
 mov bx,[bp+C_REM]
 add [bp+C_ACC],bx
 mov bx,[bp+C_PARTS]
 cmp [bp+C_ACC],bx
 jb .next
 sub [bp+C_ACC],bx
 add ax,1
 adc dx,0
.next:
 loop .boundary
 RESTORE
 xor ax,ax
 ret
.bad:
 RESTORE
 mov ax,1
 ret

chop_measure:
 SAVE
 mov ax,[bp+C_PARTS]
 dec ax
 cmp ax,63
 ja .bad
 mov ax,[bp+START]
 mov dx,[bp+START+2]
 cmp [bp+C_BOUND],ax
 jne .bad
 cmp [bp+C_BOUND+2],dx
 jne .bad
 mov word [bp+C_TOTAL],0
 mov word [bp+C_TOTAL+2],0
 lea si,[bp+C_BOUND]
 mov cx,[bp+C_PARTS]
.part:
 mov ax,[ss:si+4]
 mov dx,[ss:si+6]
 sub ax,[ss:si]
 sbb dx,[ss:si+2]
 jc .bad
 or dx,dx
 jnz .size
 or ax,ax
 jz .bad
 cmp ax,441
 jae .size
 mov ax,441
.size:
 add [bp+C_TOTAL],ax
 adc [bp+C_TOTAL+2],dx
 jc .bad
 add si,4
 loop .part
 mov ax,[bp+END]
 mov dx,[bp+END+2]
 cmp [ss:si],ax
 jne .bad
 cmp [ss:si+2],dx
 jne .bad
 cmp word [bp+STEREO],0
 je .done
 shl word [bp+C_TOTAL],1
 rcl word [bp+C_TOTAL+2],1
.done:
 RESTORE
 xor ax,ax
 ret
.bad:
 RESTORE
 mov ax,1
 ret

chop_destinations:
 SAVE
 mov ax,[bp+C_BANK]
 cmp ax,3
 ja .bad
 mov cx,16
 mul cx
 add ax,[bp+C_PAD]
 mov si,ax
 add ax,[bp+C_PARTS]
 cmp ax,64
 ja .bad
 cmp word [bp+C_PAD],15
 ja .bad
 mov ax,[0xe5f9]
 mov dx,[0xe5fb]
 mov [bp+C_PROG],ax
 mov [bp+C_PROG+2],dx
 or ax,dx
 jz .bad
 xor di,di
.pad:
 push si
 call 0xd9f2:0x000c
 add sp,2
 and ax,255
 cmp ax,35
 jb .bad
 cmp ax,98
 ja .bad
 xor bx,bx
.unique:
 cmp bx,di
 je .store
 push si
 lea si,[bp+C_NOTES]
 add si,bx
 cmp [ss:si],al
 pop si
 je .bad
 inc bx
 jmp .unique
.store:
 lea bx,[bp+C_NOTES]
 add bx,di
 mov [ss:bx],al
 inc si
 inc di
 cmp di,[bp+C_PARTS]
 jb .pad
 RESTORE
 xor ax,ax
 ret
.bad:
 RESTORE
 mov ax,1
 ret

chop_name:
 SAVE
 inc word [bp+C_SERIAL]
 cmp word [bp+C_SERIAL],999
 ja .bad
 mov ax,ss
 mov es,ax
 lea di,[bp+C_NAME]
 xor ax,ax
 mov cx,17
 rep stosb
 mov ax,0xa2ae
 mov es,ax
 mov si,[bp+DESC]
 lea di,[bp+C_NAME]
 mov cx,8
.prefix:
 mov al,[es:si]
 or al,al
 jz .trim
 mov [ss:di],al
 inc si
 inc di
 loop .prefix
.trim:
 lea bx,[bp+C_NAME]
.trim_loop:
 cmp di,bx
 jbe .suffix
 cmp byte [ss:di-1],' '
 jne .suffix
 dec di
 jmp .trim_loop
.suffix:
 mov word [ss:di],0x635f
 mov word [ss:di+2],0x6f68
 mov byte [ss:di+4],'p'
 add di,5
 mov ax,[bp+C_SERIAL]
 mov bx,100
 xor dx,dx
 div bx
 or ax,ax
 jz .tens
 add al,'0'
 mov [ss:di],al
 inc di
.tens:
 mov ax,dx
 mov bx,10
 xor dx,dx
 div bx
 cmp word [bp+C_SERIAL],100
 jae .write_ten
 or ax,ax
 jz .ones
.write_ten:
 add al,'0'
 mov [ss:di],al
 inc di
.ones:
 add dl,'0'
 mov [ss:di],dl
 push ss
 lea ax,[bp+C_NAME]
 push ax
 call 0xd0c0:0x0d17
 add sp,4
 cmp ax,-4
 je .done
 RESTORE
 jmp chop_name
.done:
 RESTORE
 xor ax,ax
 ret
.bad:
 RESTORE
 mov ax,1
 ret

chop_cancel_check:
 SAVE
 cmp word [0x12be],0
 jne .key
 cmp byte [0xd6ab],0
 je .done
.key:
 push ds
 mov ax,0xd69a
 push ax
 call 0xd6e0:0x001b
 add sp,4
 cmp al,'M'
 je .cancel
 cmp al,0x75
 jne .done
.cancel:
 mov word [bp+C_ABORT],1
.done:
 RESTORE
 ret

chop_create:
 SAVE
 mov word [bp+C_MESSAGE],0
 mov word [bp+C_MADE],0
 mov word [bp+C_LOCK],0
 mov word [bp+C_ABORT],0
 mov word [bp+C_SERIAL],0
 cmp word [bp+COUNT],0
 je .regions
 cmp word [bp+STATUS],0
 jne .regions
 call chop_measure
 or ax,ax
 jnz .regions
 call chop_destinations
 or ax,ax
 jnz .pads
 cmp byte [0xa7ae],0
 jne .busy
 test byte [0xa7af],0x3f
 jnz .busy
 cmp byte [0x9757],0
 jne .busy
 call 0xcfc6:0x0d75
 or ax,ax
 jnz .busy
 call 0xcfc6:0x0d93
 call 0xd1f7:0x0126
 or ax,ax
 jnz .busy
 mov word [bp+C_LOCK],1
 inc byte [0x9757]
 cmp byte [0xa7ae],0
 jne .busy
 test byte [0xa7af],0x3f
 jnz .busy
 call 0xcfc6:0x0d75
 or ax,ax
 jnz .busy
 call 0xd0c0:0x086f
 call 0xd0c0:0x084d
 cmp ax,[bp+C_PARTS]
 jb .slots
 call 0xd0c0:0x0236
 cmp dx,[bp+C_TOTAL+2]
 jb .memory
 ja .part
 cmp ax,[bp+C_TOTAL]
 jb .memory
.part:
 mov word [bp+C_PROGRESS_MODE],1
 call loading_draw
 call chop_cancel_check
 cmp word [bp+C_ABORT],0
 jne .cancelled
 call chop_name
 or ax,ax
 jnz .names
 mov si,[bp+C_MADE]
 shl si,1
 shl si,1
 add si,bp
 mov ax,[ss:si+C_BOUND+4]
 mov dx,[ss:si+C_BOUND+6]
 sub ax,[ss:si+C_BOUND]
 sbb dx,[ss:si+C_BOUND+2]
 mov [bp+C_LEN],ax
 mov [bp+C_LEN+2],dx
 or dx,dx
 jnz .allocate
 cmp ax,441
 jae .allocate
 mov ax,441
.allocate:
 mov [bp+C_ALLOC],ax
 mov [bp+C_ALLOC+2],dx
 push word [bp+STEREO]
 push dx
 push ax
 push ss
 lea ax,[bp+C_NAME]
 push ax
 call 0xd0c0:0x0611
 add sp,10
 or ax,ax
 js .memory
 mov si,[bp+C_MADE]
 add si,bp
 mov [ss:si+C_IDS],al
 inc word [bp+C_MADE]
 mov cx,36
 mul cx
 add ax,0x4800
 mov [bp+C_DEST],ax
 mov word [bp+C_CHANNEL],0
.channel:

 mov ax,0xa2ae
 mov es,ax
 mov bx,[bp+DESC]
 mov ax,[es:bx+0x20]
 mov dx,[es:bx+0x22]
 mov si,[bp+C_MADE]
 dec si
 shl si,1
 shl si,1
 add si,bp
 add ax,[ss:si+C_BOUND]
 adc dx,[ss:si+C_BOUND+2]
 cmp word [bp+C_CHANNEL],0
 je .src
 add ax,[bp+LENGTH]
 adc dx,[bp+LENGTH+2]
.src:
 mov [bp+C_SRC],ax
 mov [bp+C_SRC+2],dx
 mov bx,[bp+C_DEST]
 mov ax,[es:bx+0x20]
 mov dx,[es:bx+0x22]
 cmp word [bp+C_CHANNEL],0
 je .dst
 add ax,[bp+C_ALLOC]
 adc dx,[bp+C_ALLOC+2]
.dst:
 mov [bp+C_DST],ax
 mov [bp+C_DST+2],dx
 mov ax,[bp+C_LEN]
 mov dx,[bp+C_LEN+2]
 mov [bp+C_REMAIN],ax
 mov [bp+C_REMAIN+2],dx
 mov word [bp+C_POS],0
 mov word [bp+C_POS+2],0
.copy_chunk:
 call chop_cancel_check
 cmp word [bp+C_ABORT],0
 jne .cancelled
 mov ax,0x2400
 cmp word [bp+C_REMAIN+2],0
 jne .chunk_size
 cmp [bp+C_REMAIN],ax
 jae .chunk_size
 mov ax,[bp+C_REMAIN]
.chunk_size:
 mov [bp+C_COPY_SIZE],ax
 xor dx,dx
 push dx
 push ax
 mov ax,[bp+C_DST]
 mov dx,[bp+C_DST+2]
 add ax,[bp+C_POS]
 adc dx,[bp+C_POS+2]
 push dx
 push ax
 mov ax,[bp+C_SRC]
 mov dx,[bp+C_SRC+2]
 add ax,[bp+C_POS]
 adc dx,[bp+C_POS+2]
 push dx
 push ax
 call 0xd0c0:0x0e50
 add sp,12
 mov ax,[bp+C_COPY_SIZE]
 add [bp+C_POS],ax
 adc word [bp+C_POS+2],0
 sub [bp+C_REMAIN],ax
 sbb word [bp+C_REMAIN+2],0
 mov ax,[bp+C_REMAIN]
 or ax,[bp+C_REMAIN+2]
 jnz .copy_chunk

 mov ax,[bp+C_ALLOC]
 mov dx,[bp+C_ALLOC+2]
 sub ax,[bp+C_LEN]
 sbb dx,[bp+C_LEN+2]
 or ax,dx
 jz .channel_done
 mov cx,ax
 mov bx,ax
 mov ax,0xa2ae
 mov es,ax
 xor di,di
 xor ax,ax
 rep stosw
 push ax
 push ax
 push bx
 mov ax,[bp+C_DST]
 mov dx,[bp+C_DST+2]
 add ax,[bp+C_LEN]
 adc dx,[bp+C_LEN+2]
 push dx
 push ax
 mov ax,0xa2ae
 push ax
 xor ax,ax
 push ax
 call 0xcf92:0x000c
 add sp,14
.channel_done:
 inc word [bp+C_CHANNEL]
 mov ax,[bp+C_CHANNEL]
 cmp ax,[bp+STEREO]
 jbe .channel
 mov ax,0xa2ae
 mov es,ax
 mov bx,[bp+DESC]
 mov ax,[es:bx+0x11]
 mov bx,[bp+C_DEST]
 mov [es:bx+0x11],ax
 call chop_effective_tune
 mov [es:bx+0x12],al
 mov word [es:bx+0x14],0
 mov word [es:bx+0x16],0
 mov ax,[bp+C_LEN]
 mov dx,[bp+C_LEN+2]
 mov [es:bx+0x18],ax
 mov [es:bx+0x1a],dx
 mov ax,[bp+C_DEST]
 sub ax,0x4800
 xor dx,dx
 mov cx,36
 div cx
 call defaults_mark
 mov ax,[bp+C_MADE]
 cmp ax,[bp+C_PARTS]
 jb .part
 call chop_cancel_check
 cmp word [bp+C_ABORT],0
 jne .cancelled
 call chop_warm_all
 cmp word [bp+C_ABORT],0
 jne .cancelled
 cmp word [bp+LCDERR],0
 jne .cancelled

 mov ax,[0xe5f9]
 cmp ax,[bp+C_PROG]
 jne .pads
 mov ax,[0xe5fb]
 cmp ax,[bp+C_PROG+2]
 jne .pads
 pushf
 cli
 mov es,ax
 xor si,si
.assign:
 lea bx,[bp+C_NOTES]
 add bx,si
 xor ax,ax
 mov al,[ss:bx]
 mov cx,24
 mul cx
 sub ax,0x30a
 add ax,[bp+C_PROG]
 mov bx,ax
 lea di,[bp+C_IDS]
 add di,si
 mov al,[ss:di]
 mov [es:bx],al
 inc si
 cmp si,[bp+C_PARTS]
 jb .assign
 popf
 jmp .unlock
.regions:
 mov ax,chop_bad_regions-$$
 jmp .error
.pads:
 mov ax,chop_bad_pads-$$
 jmp .error
.busy:
 mov ax,chop_busy-$$
 jmp .error
.slots:
 mov ax,chop_no_slots-$$
 jmp .error
.memory:
 mov ax,chop_no_ram-$$
 jmp .error
.names:
 mov ax,chop_no_names-$$
 jmp .error
.cancelled:
 mov ax,chop_cancelled-$$
.error:
 mov [bp+C_MESSAGE],ax
.rollback:
 cmp word [bp+C_MADE],0
 je .unlock
 dec word [bp+C_MADE]
 xor ax,ax
 push ax
 push ax
 mov si,[bp+C_MADE]
 add si,bp
 mov al,[ss:si+C_IDS]
 push ax
 call 0xd0c0:0x0b19
 add sp,6
 jmp .rollback
.unlock:
 cmp word [bp+C_LOCK],0
 je .done
 call 0xd1f7:0x00e3
 dec byte [0x9757]
 call 0xd1f7:0x012f
 mov word [bp+C_LOCK],0
.done:

 cmp word [bp+COUNT],0
 je .return
 mov ax,0xa2ae
 mov es,ax
 mov bx,[bp+DESC]
 mov ax,[es:bx+0x20]
 mov dx,[es:bx+0x22]
 mov [bp+BASE],ax
 mov [bp+BASE+2],dx
.return:
 mov word [bp+C_PROGRESS_MODE],0

 cmp word [bp+C_MESSAGE],0
 je .clean
 call view_changed
.clean:
 RESTORE
 mov ax,[bp+C_MESSAGE]
 ret

chop_bad_regions: db 'INVALID REGIONS',0
chop_bad_pads: db 'CHECK PAD RANGE / NOTE MAP',0
chop_busy: db 'STOP PLAYBACK BEFORE ADD',0
chop_no_slots: db 'NOT ENOUGH SOUND SLOTS',0
chop_no_ram: db 'NOT ENOUGH SAMPLE RAM',0
chop_no_names: db 'CANNOT CREATE UNIQUE NAMES',0
chop_cancelled: db 'CANCELLED - PADS UNCHANGED',0
