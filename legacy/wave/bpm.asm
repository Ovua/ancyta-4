%define B_ACTIVE 0x2000
%define B_N 0x2002
%define B_LAG 0x2004
%define B_BEST 0x2006
%define B_HITS 0x2008
%define B_MAX 0x2010
%define B_THR 0x2012
%define B_TEST 0x2016
%define B_EXACT 0x2018
%define B_SUM 0x201a
%define B_CURRENT_SUM 0x201c
bpm_clear_current:
 SAVE
 mov ax,CACHE_SEG
 mov es,ax
 mov byte [es:11],0
 RESTORE
 ret
bpm_begin:
 SAVE
 mov ax,0xa2ae
 mov es,ax
 mov word [es:B_ACTIVE],0
 cmp word [bp+ZOOM],0
 jne .done
 cmp word [bp+VIEW_START],0
 jne .done
 cmp word [bp+VIEW_START+2],0
 jne .done
 call bpm_clear_current
 mov ax,[bp+LENGTH]
 mov dx,[bp+LENGTH+2]
 or dx,dx
 jnz .length
 cmp ax,44100
 jb .done
.length:
 cmp dx,13
 ja .limit
 jb .divide
 cmp ax,30032
 jae .limit
.divide:
 mov cx,441
 div cx
 or dx,dx
 jz .bins
 inc ax
 jmp .bins
.limit:
 mov ax,2000
.bins:
 mov [es:B_N],ax
 mov word [es:B_ACTIVE],1
 mov di,0x1000
 mov cx,1000
 xor ax,ax
 rep stosw
 mov word [es:B_HITS],0
 mov word [es:B_BEST],0
 mov word [es:B_EXACT],0
 mov word [es:B_MAX],0
.done:
 RESTORE
 ret
bpm_block:
 SAVE
 mov ax,0xa2ae
 mov es,ax
 cmp word [es:B_ACTIVE],1
 jne .done
 mov ax,[bp+POSITION]
 mov dx,[bp+POSITION+2]
 cmp dx,14
 jae .done
 mov cx,441
 div cx
 mov bx,ax
 mov di,441
 sub di,dx
 xor si,si
 mov cx,[bp+BLOCK]
.sample:
 cmp bx,[es:B_N]
 jae .done
 jcxz .done
 mov ax,[es:si]
 test ax,0x8000
 jz .magnitude
 neg ax
.magnitude:
 mov al,ah
 cmp al,[es:bx+0x1000]
 jbe .next
 mov [es:bx+0x1000],al
.next:
 cmp cx,8
 jbe .done
 sub cx,8
 add si,16
 sub di,8
 jg .sample
 add di,441
 inc bx
 jmp .sample
.done:
 RESTORE
 ret
bpm_finish:
 SAVE
 mov ax,0xa2ae
 mov es,ax
 cmp word [es:B_ACTIVE],1
 jne .done
 mov word [es:B_ACTIVE],0
 xor si,si
 xor dx,dx
 xor bx,bx
 xor cx,cx
 xor di,di
.rise:
 xor ax,ax
 mov al,[es:si+0x1000]

 push ax
 cmp ax,cx
 jae .previous_two
 mov ax,cx
.previous_two:
 cmp ax,di
 jae .held
 mov ax,di
.held:
 mov di,cx
 pop cx
 push ax
 sub ax,dx
 jnc .positive
 xor ax,ax
.positive:
 pop dx
 mov [es:si+0x1000],al
 cmp ax,bx
 jbe .rise_next
 mov bx,ax
.rise_next:
 inc si
 cmp si,[es:B_N]
 jb .rise
 cmp bx,3
 jb .done
 mov ax,bx
 xor dx,dx
 mov cx,3
 div cx
 cmp ax,3
 jae .threshold
 mov ax,3
.threshold:
 mov [es:B_THR],ax
 xor si,si
 xor di,di
.events:
 xor ax,ax
 mov al,[es:si+0x1000]
 mov byte [es:si+0x1000],0
 or di,di
 jz .eligible
 dec di
 jmp .event_next
.eligible:
 cmp ax,[es:B_THR]
 jb .event_next
 mov byte [es:si+0x1000],1
 inc word [es:B_HITS]
 mov di,7
.event_next:
 inc si
 cmp si,[es:B_N]
 jb .events
 cmp word [es:B_HITS],4
 jb .done
 mov word [es:B_TEST],25
.lag:
 call scan_keyboard
 cmp word [bp+SCANKEY],0
 jne .done
 mov ax,0xa2ae
 mov es,ax
 mov si,[es:B_TEST]
 xor bx,bx
 xor di,di
 xor dx,dx
 mov word [es:B_CURRENT_SUM],0
.correlate:
 cmp byte [es:si+0x1000],0
 je .advance
 cmp byte [es:di+0x1000],0
 jne .exact_match
 or di,di
 jz .plus_one
 cmp byte [es:di+0x0fff],0
 jne .previous_match
.plus_one:
 cmp byte [es:di+0x1001],0
 je .advance
 mov ax,[es:B_TEST]
 dec ax
 jmp .match
.previous_match:
 mov ax,[es:B_TEST]
 inc ax
 jmp .match
.exact_match:
 mov ax,[es:B_TEST]
 inc dx
.match:
 add [es:B_CURRENT_SUM],ax
 inc bx
.advance:
 inc si
 inc di
 cmp si,[es:B_N]
 jb .correlate
 cmp bx,[es:B_BEST]
 jb .next_lag
 ja .better
 cmp dx,[es:B_EXACT]
 jbe .next_lag
.better:
 mov ax,[es:B_CURRENT_SUM]
 mov [es:B_SUM],ax
 mov [es:B_EXACT],dx
 mov [es:B_BEST],bx
 mov ax,[es:B_TEST]
 mov [es:B_LAG],ax
.next_lag:
 inc word [es:B_TEST]
 cmp word [es:B_TEST],150
 jbe .lag
 mov ax,[es:B_BEST]
 cmp ax,3
 jb .done

 shl ax,1
 cmp ax,[es:B_HITS]
 jb .done

 mov ax,6000
 mul word [es:B_BEST]
 mov cx,[es:B_SUM]
 mov bx,cx
 shr bx,1
 add ax,bx
 adc dx,0
 div cx
 cmp ax,40
 jb .done
 cmp ax,240
 ja .done
 mov dx,CACHE_SEG
 mov es,dx
 mov [es:11],al
.done:
 RESTORE
 ret

bpm_side_pointer:
 push dx
 push cx
 sub ax,CACHE_START
 xor dx,dx
 mov cx,CACHE_BYTES
 div cx
 mov bx,ax
 cmp bx,52
 jae .tail
 add bx,12
 jmp .done
.tail:
 sub bx,52
 add bx,0x7fe0
.done:
 pop cx
 pop dx
 ret
bpm_cache_store:
 SAVE
 mov ax,[bp+CACHE_SLOT]
 call bpm_side_pointer
 mov al,[es:11]
 mov [es:bx],al
 RESTORE
 ret
bpm_cache_fetch:
 SAVE
 mov ax,di
 call bpm_side_pointer
 mov al,[es:bx]
 mov [es:11],al
 RESTORE
 ret
bpm_draw:
 SAVE
 mov bx,78
 mov dx,1
 mov si,bpm_label-$$
 call text
 mov ax,CACHE_SEG
 mov es,ax
 xor ax,ax
 mov al,[es:11]
 or ax,ax
 jz .unknown
 mov si,bpm_estimate-$$
 call text
 call ui_integer
 jmp .done
.unknown:
 mov si,bpm_unknown-$$
 call text
.done:
 RESTORE
 ret
bpm_label: db 'BPM',0
bpm_estimate: db '~',0
bpm_unknown: db ':---',0
bpm_end:
