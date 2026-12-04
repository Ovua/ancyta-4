journal_clear:
 push es
 push ss
 pop es
 lea di,[bp+JOURNAL]
 xor ax,ax
 mov cx,(QUEUE-JOURNAL)/2
 cld
 rep stosw
 mov word [bp+JSLOT],0
 mov word [bp+REQUESTS],0
 pop es
 ret

linear:
 push bx
 push cx
 mov bx,dx
 mov cl,12
 shr dx,cl
 shl bx,4
 add ax,bx
 adc dx,0
 pop cx
 pop bx
 ret

find_alias:
 push si
 push cx
 lea di,[bp+JOURNAL]
 mov cx,64
.entry:
 cmp byte [ss:di],0
 je .next
 lea si,[di+8]
 push cx
 mov cx,4
.alias:
 cmp [ss:si],ax
 jne .advance
 cmp [ss:si+2],dx
 je .found
.advance:
 add si,4
 loop .alias
 pop cx
.next:
 add di,48
 loop .entry
 xor di,di
 jmp .done
.found:
 pop cx
.done:
 pop cx
 pop si
 ret

find_id:
 push cx
 lea di,[bp+JOURNAL]
 mov cx,64
.loop:
 cmp byte [ss:di],0
 je .next
 cmp [ss:di+4],ax
 je .done
.next:
 add di,48
 loop .loop
 xor di,di
.done:
 pop cx
 ret

add_alias:
 push bx
 push cx
 push si
 lea si,[di+8]
 mov cx,4
.loop:
 cmp [ss:si],ax
 jne .next
 cmp [ss:si+2],dx
 je .done
.next:
 add si,4
 loop .loop
 xor bx,bx
 mov bl,[ss:di+39]
 inc byte [ss:di+39]
 and byte [ss:di+39],3
 shl bx,2
 mov [ss:di+bx+8],ax
 mov [ss:di+bx+10],dx
.done:
 pop si
 pop cx
 pop bx
 ret

invalidate_alias:
 push di
 push cx
 lea di,[bp+JOURNAL+8]
 mov cx,64
.entry:
 push cx
 mov cx,4
.alias:
 cmp [ss:di],ax
 jne .next
 cmp [ss:di+2],dx
 jne .next
 mov word [ss:di],0
 mov word [ss:di+2],0
.next:
 add di,4
 loop .alias
 add di,32
 pop cx
 loop .entry
 pop cx
 pop di
 ret

journal_idle:
 call 0x07df:0x1d2f
 mov ax,0x8010
 mov ds,ax
 cmp word [bp+QOVER],0
 je .sequence
 call journal_clear
 mov ax,[bp+QHEAD]
 mov [bp+QTAIL],ax
 mov word [bp+QOVER],0
 mov word [bp+NOTICE],3
.sequence:
 xor ax,ax
 mov al,[0x8c8c]
 cmp [bp+JSEQ],ax
 je .consume
 push ax

 mov cx,[bp+REQUESTS]
 cmp ax,[bp+REQUESTSEQ]
 je .request_current_sequence
 xor cx,cx
.request_current_sequence:
 push cx
 call journal_clear
 pop cx
 pop ax
 mov [bp+REQUESTS],cx
 mov [bp+JSEQ],ax
.consume:
 mov bx,[bp+QTAIL]
 cmp bx,[bp+QHEAD]
 je .done
 push bx
 shl bx,1
 mov dx,[ss:bx+QEPOCH]
 pop bx
 shl bx,4
 lea si,[bp+QUEUE]
 add si,bx
 mov al,[ss:si+1]
 cmp al,[0x8c8c]
 jne .advance
 cmp dx,[bp+52]
 jne .old_epoch
 mov al,[ss:si]
 cmp al,8
 je journal_live
 cmp al,1
 je .new
 cmp al,2
 je .old
 cmp al,3
 je .complete
 cmp al,4
 je .short
 cmp al,5
 je .copy_old
 cmp al,6
 je .direct
 cmp al,7
 je .move
.advance:
 inc word [bp+QTAIL]
 and word [bp+QTAIL],63
.done:
 ret

.old_epoch:
 cmp dx,[cs:producer_epoch]
 jne .older_record
 call 0x07df:0x1d2f
 jmp .consume
.older_record:
 cmp byte [ss:si],2
 jne .advance
 mov ax,[ss:si+4]
 mov dx,[ss:si+6]
 call linear
 xor cx,cx
 jmp .old_noid

.old:
 mov ax,[ss:si+4]
 mov dx,[ss:si+6]
 call linear
 call find_alias
 xor cx,cx
 or di,di
 jz .old_noid
 mov cx,[ss:di+4]
.old_noid:
 xor bx,bx
 mov bl,[ss:si+2]
 imul bx,14
 add bx,bp
 add bx,OLDMAP
 mov [ss:bx],cx
 mov [ss:bx+2],ax
 mov [ss:bx+4],dx
 push si
 push es
 push ss
 pop es
 lea di,[bx+6]
 add si,8
 mov cx,7
 ss rep movsb
 pop es
 pop si
 mov byte [ss:bx+13],1
 jmp .advance

.new:
 mov ax,[ss:si+4]
 mov dx,[ss:si+6]
 call linear
 call invalidate_alias
 mov bx,[bp+JSLOT]
 imul bx,48
 lea di,[bp+JOURNAL]
 add di,bx
 push di
 push ax
 push dx
 push es
 push ss
 pop es
 xor ax,ax
 mov cx,24
 rep stosw
 pop es
 pop dx
 pop ax
 pop di
 mov byte [ss:di],1
 mov cl,[ss:si+1]
 mov [ss:di+1],cl
 mov cl,[ss:si+2]
 mov [ss:di+2],cl
 mov cl,[ss:si+9]
 mov [ss:di+3],cl
 inc word [bp+NEXTID]
 jnz .generation

 call journal_clear
 inc word [bp+NEXTID]
 jmp .advance
.generation:
 mov cx,[bp+NEXTID]
 mov [ss:di+4],cx
 xor bx,bx
 mov bl,[ss:si+2]
 shl bx,1
 add bx,bp
 mov [ss:bx+PENDING],cx
 call add_alias
 push di
 push si
 push es
 push ss
 pop es
 add di,24
 add si,8
 mov cx,7
 ss rep movsb
 pop es
 pop si
 pop di
 xor bx,bx
 mov bl,[ss:si+2]
 imul bx,14
 add bx,bp
 add bx,OLDMAP

 cmp byte [ss:si+3],0xff
 jne .native_before_exists
 mov byte [ss:bx+13],0
 jmp .no_before
.native_before_exists:
 cmp byte [ss:bx+13],0
 je .no_before
 mov ax,[ss:bx]
 mov [ss:di+6],ax
 mov byte [ss:di+38],1
 push si
 push di
 push es
 push ss
 pop es
 lea si,[bx+6]
 add di,31
 mov cx,7
 ss rep movsb
 pop es
 pop di
 pop si
 mov byte [ss:bx+13],0
.no_before:
 inc word [bp+JSLOT]
 and word [bp+JSLOT],63
 jmp .advance

.complete:
 call .pending
 or di,di
 jz .advance
 mov al,[ss:si+8]
 mov [ss:di+28],al
 jmp .duration
.short:
 call .pending
 or di,di
 jz .advance
.duration:
 mov ax,[ss:si+9]
 mov [ss:di+29],ax
 mov byte [ss:di],2
 mov word [ss:bx+PENDING],0
 jmp .advance
.pending:
 xor bx,bx
 mov bl,[ss:si+2]
 shl bx,1
 add bx,bp
 mov ax,[ss:bx+PENDING]
 call find_id
 ret

.copy_old:
 xor bx,bx
 mov bl,[ss:si+2]
 imul bx,14
 add bx,bp
 add bx,OLDMAP
 mov ax,[ss:bx]
 mov byte [ss:bx+13],0
 call find_id
 or di,di
 jz .advance
 mov ax,[ss:si+4]
 mov dx,[ss:si+6]
 call linear
 call invalidate_alias
 call add_alias
 jmp .advance
.direct:
 mov ax,[ss:si+8]
 mov dx,[ss:si+10]
 call linear
 call find_alias
 or di,di
 jz .advance
 mov ax,[ss:si+4]
 mov dx,[ss:si+6]
 call linear
 call invalidate_alias
 call add_alias
 jmp .advance
.move:

 call journal_move
 jmp .advance

journal_move:
 sub sp,16
 mov bx,sp
 mov ax,[ss:si+4]
 mov dx,[ss:si+6]
 call linear
 mov [ss:bx],ax
 mov [ss:bx+2],dx
 mov ax,[ss:si+8]
 mov dx,[ss:si+10]
 call linear
 mov [ss:bx+4],ax
 mov [ss:bx+6],dx
 mov ax,[ss:si+12]
 mov dx,[ss:si+14]
 mov [ss:bx+8],ax
 mov [ss:bx+10],dx
 lea di,[bp+JOURNAL+8]
 mov cx,64
.entry:
 push cx
 mov cx,4
.alias:
 mov ax,[ss:di]
 mov dx,[ss:di+2]
 or ax,dx
 jz .next
 mov ax,[ss:di]
 sub ax,[ss:bx]
 sbb dx,[ss:bx+2]
 jc .destination
 cmp dx,[ss:bx+10]
 ja .destination
 jb .source
 cmp ax,[ss:bx+8]
 jae .destination
.source:

 push ax
 push dx
 add ax,7
 adc dx,0
 cmp dx,[ss:bx+10]
 ja .partial
 jb .whole
 cmp ax,[ss:bx+8]
 ja .partial
.whole:
 pop dx
 pop ax
 add ax,[ss:bx+4]
 adc dx,[ss:bx+6]
 mov [ss:di],ax
 mov [ss:di+2],dx
 jmp .next
.partial:
 pop dx
 pop ax
 jmp .clear
.destination:
 mov ax,[ss:di]
 mov dx,[ss:di+2]
 sub ax,[ss:bx+4]
 sbb dx,[ss:bx+6]
 jc .next
 cmp dx,[ss:bx+10]
 ja .next
 jb .clear
 cmp ax,[ss:bx+8]
 jae .next
.clear:
 mov word [ss:di],0
 mov word [ss:di+2],0
.next:
 add di,4
 dec cx
 jnz .alias
 add di,32
 pop cx
 dec cx
 jnz .entry
 add sp,16
 ret

undo_idle:
 cmp word [bp+REQUESTS],0
 je .done
 mov ax,[cs:producer_epoch]
 cmp ax,[bp+52]
 jne .done
 mov ax,[bp+QHEAD]
 cmp ax,[bp+QTAIL]
 jne .done
 cmp word [bp+QOVER],0
 jne .done
 inc word [0x9757]
 mov ax,[bp+QHEAD]
 cmp ax,[bp+QTAIL]
 jne .unlock

 mov si,0xa6d4
 mov cx,128
.pending_input:
 cmp byte [si],0x80
 jb .unlock
 inc si
 loop .pending_input

.scan_start:
 xor dx,dx
 xor bx,bx
 lea di,[bp+JOURNAL]
 mov cx,64
.scan:
 cmp byte [ss:di],0
 je .next
 mov ax,[ss:di+4]
 cmp ax,dx
 jbe .next
 mov dx,ax
 mov bx,di
.next:
 add di,48
 loop .scan
 or bx,bx
 jz .empty
 cmp byte [ss:bx],2
 jne .unlock

 mov di,bx
 xor cx,cx
 xor dx,dx
 push di
 lea si,[di+8]
 mov cx,4
.validate:
 push cx
 push si
 call validate_note
 pop si
 pop cx
 jc .invalid
 inc dx
 jmp .valid_next
.invalid:
 mov word [ss:si],0
 mov word [ss:si+2],0
.valid_next:
 add si,4
 loop .validate
 pop di
 or dx,dx
 jz .stale

 push di
 lea si,[di+8]
 mov cx,4
.write:
 mov ax,[ss:si]
 mov dx,[ss:si+2]
 or ax,dx
 jz .write_next
 push si
 push cx
 push di
 mov ax,[ss:si+2]
 shl ax,12
 mov es,ax
 mov ax,[ss:si]
 mov si,di
 mov di,ax
 cmp byte [ss:si+38],0
 je .nop
 add si,31
 mov cx,7
 ss rep movsb
 jmp .written
.nop:
 mov al,0x88
 stosb
 xor ax,ax
 mov cx,6
 rep stosb
.written:
 pop di
 pop cx
 pop si
.write_next:
 add si,4
 loop .write
 pop di
 call undo_old_buffer

 mov ax,[ss:di+6]
 mov bx,di
 or ax,ax
 jz .removed
 call find_id
 or di,di
 jz .removed
 push si
 lea si,[bx+8]
 mov cx,4
.merge_parent:
 mov ax,[ss:si]
 mov dx,[ss:si+2]
 push ax
 or ax,dx
 pop ax
 jz .merge_next
 call add_alias
.merge_next:
 add si,4
 loop .merge_parent
 pop si
.removed:
 mov byte [ss:bx],0
 mov word [bp+NOTICE],1
 jmp .consumed
.stale:
 mov byte [ss:di],0
 jmp .scan_start
.empty:
 mov word [bp+NOTICE],2
.consumed:
 dec word [bp+REQUESTS]
 mov ax,[0xd69f]
 mov [bp+NOTICETIME],ax
 mov word [bp+VALID],0
.unlock:
 dec word [0x9757]
.done:
 ret

validate_note:
 push ax
 push bx
 push cx
 push dx
 push si
 push di
 push es
 mov ax,[ss:si]
 mov dx,[ss:si+2]
 cmp dx,8
 jae .bad
 cmp ax,0xfff9
 ja .bad
 push ax
 push dx
 mov ax,[0x9212]
 mov dx,[0x9214]
 call linear
 mov bx,ax
 mov cx,dx
 pop dx
 pop ax
 cmp dx,cx
 jb .bad
 ja .upper
 cmp ax,bx
 jb .bad
.upper:
 push ax
 push dx
 mov ax,[0x920e]
 mov dx,[0x9210]
 call linear
 mov bx,ax
 mov cx,dx
 pop dx
 pop ax
 add ax,7
 adc dx,0
 cmp dx,cx
 ja .bad
 jb .inside
 cmp ax,bx
 ja .bad
.inside:
 mov ax,[ss:si+2]
 shl ax,12
 mov es,ax
 mov ax,[ss:si]
 lea si,[di+24]
 mov di,ax
 mov cx,7
 cld
 ss repe cmpsb
 jne .bad
 clc
 jmp .done
.bad:
 stc
.done:
 pop es
 pop di
 pop si
 pop dx
 pop cx
 pop bx
 pop ax
 ret

undo_old_buffer:
 push ax
 push bx
 push cx
 push si
 push di
 push es
 xor bx,bx
 mov bl,[ss:di+2]
 mov si,bx
 imul si,14
 add si,bp
 add si,OLDMAP
 cmp byte [ss:si+13],0
 je .done
 mov ax,[ss:si]
 cmp ax,[ss:di+4]
 jne .done
 cmp byte [ss:di+38],0
 jne .restore
 mov byte [ss:si+13],0
 mov byte [bx+0xa154],0xff
 cmp byte [bx+0xa6d4],0xfd
 jne .done
 mov byte [bx+0xa6d4],0xff
 jmp .done
.restore:
 mov al,[ss:di+31]
 and al,7
 mov [bx+0x9f54],al
 mov al,[ss:di+34]
 mov [bx+0xa154],al
 mov al,[ss:di+35]
 mov [bx+0xa0d4],al
 shl bx,1
 mov ax,[ss:di+36]
 mov [bx+0x9fd4],ax
 mov ax,[ss:di+6]
 mov [ss:si],ax
 push ss
 pop es
 xchg si,di
 add di,6
 add si,31
 mov cx,7
 ss rep movsb
.done:
 pop es
 pop di
 pop si
 pop cx
 pop bx
 pop ax
 ret
