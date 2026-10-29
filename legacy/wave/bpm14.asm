bpm_visible:
 push dx
 mov ax,[bp+END]
 mov dx,[bp+END+2]
 sub ax,[bp+START]
 sbb dx,[bp+START+2]
 jc .no
 cmp dx,1
 jb .no
 ja .yes
 cmp ax,22664
 jb .no
.yes:
 mov ax,1
 pop dx
 ret
.no:
 xor ax,ax
 pop dx
 ret
header_hint_position:
 mov bx,204
 cmp word [bp+ZOOM_MODE],0
 je .done
 cmp word [bp+ZOOM],7
 jb .done
 mov bx,198
.done:
 ret

bpm_adjust:
 call bpm_visible
 or ax,ax
 jz input_wait
 cmp word [bp+COUNT],0
 je input_wait
 cmp word [bp+STATUS],0
 jne input_wait
 mov word [bp+DIGITS],0
 mov ax,CACHE_SEG
 mov es,ax
 xor ax,ax
 mov al,[es:11]
 add ax,si
 cmp ax,40
 jae .positive
 cmp si,0
 jg .minimum
 xor ax,ax
 jmp .store
.minimum:
 mov ax,40
.positive:
 cmp ax,240
 jbe .store
 mov ax,240
.store:
 call bpm_store
 call bpm_fast_draw
 jmp input_wait
bpm_commit:
 call bpm_visible
 or ax,ax
 jz .done
 cmp word [bp+DIGITS],0
 je .done
 mov ax,[bp+DRAFT]
 call bpm_store
 mov word [bp+DIGITS],0
.done:
 ret
bpm_store:
 push ax
 call bpm_visible
 or ax,ax
 pop ax
 jz .done
 cmp word [bp+COUNT],0
 je .done
 or ax,ax
 jz .value
 cmp ax,40
 jae .maximum
 mov ax,40
.maximum:
 cmp ax,240
 jbe .value
 mov ax,240
.value:
 SAVE
 mov dx,CACHE_SEG
 mov es,dx
 mov [es:11],al
 mov word [bp+BPM_MANUAL],0
 or ax,ax
 jz .update
 mov word [bp+BPM_MANUAL],1
.update:
 mov si,[bp+DESC]
 mov di,CACHE_START
 mov cx,CACHE_SLOTS
.entry:
 mov ax,[es:di]
 and ax,0x7fff
 cmp ax,si
 jne .next
 mov ax,di
 call bpm_side_pointer
 mov al,[es:11]
 mov [es:bx],al
 and word [es:di],0x7fff
 cmp word [bp+BPM_MANUAL],0
 je .next
 or word [es:di],0x8000
.next:
 add di,CACHE_BYTES
 loop .entry
 cmp word [bp+BPM_MANUAL],0
 jne .restore
 call zoom_reset
 mov word [bp+PENDING],1
 mov word [bp+APPROX],1
.restore:
 RESTORE
.done:
 ret
bpm_box:
 SAVE
 call bpm_visible
 or ax,ax
 jz .done
 mov bx,97
 xor dx,dx
 mov cx,46
 mov di,9
 call outline
.done:
 RESTORE
 ret
bpm_fast_draw:
 SAVE
 mov bx,96
 xor dx,dx
 mov cx,48
 mov di,9
 call ui_clear_rect
 call bpm_draw
 call bpm_box
 mov si,12
 mov bx,6
 mov di,9
 call ui_flush_rows
 RESTORE
 ret
