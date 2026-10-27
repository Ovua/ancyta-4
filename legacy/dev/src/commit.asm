process_replace:
 push ax
 mov ax,[bp+SID]
 call 0x6c00:0x70
 pop ax
 call stop_preview
 mov ax,[bp+POUT]
 cmp ax,128
 jae .invalid
 cmp ax,[bp+SID]
 je .invalid
 mov cx,36
 mul cx
 mov di,ax
 add di,0x4800
 mov si,[bp+REC]
 mov ax,0xa2ae
 mov es,ax
 cmp byte [es:di],0
 je .invalid
 cmp byte [es:si],0
 je .invalid

 xor bx,bx
 xor dx,dx
.owner_check:
 mov al,[bx+0xd849]
 cmp al,[bp+SID]
 jne .check_output
 or dx,1
.check_output:
 cmp al,[bp+POUT]
 jne .check_next
 or dx,2
.check_next:
 add bx,10
 cmp bx,3000
 jb .owner_check
 cmp dx,3
 jne .invalid
 cmp word [bp+PTYPE],2
 je .resize
 call .copy_region
 jmp .release
.resize:
 call .swap
.release:
 push 1
 push 0
 push word [bp+POUT]
 call 0xd0c0:0x0b19
 add sp,6
 or ax,ax
 js .rollback
 mov word [bp+POUT],-1
 cmp word [bp+PTYPE],2
 jne .loaded_percent
 mov si,[bp+SID]
 shl si,1
 mov ax,[bp+PVAL]
 mov [ss:bp+si+SPERCENT],ax
 mov [bp+SPRIOR],ax
 mov cx,ax
 mov bx,[bp+SID]
 mov ax,4
 call 0xb99a:0x9c0
.loaded_percent:
 call load_record
 mov ax,[bp+ST]
 mov dx,[bp+ST+2]
 mov [bp+ORIGST],ax
 mov [bp+ORIGST+2],dx
 mov ax,[bp+EN]
 mov dx,[bp+EN+2]
 mov [bp+ORIGEN],ax
 mov [bp+ORIGEN+2],dx
 cmp word [bp-8030],0
 jne .private_done
 call full_view
 call scan_wave
 call process_refresh
 mov word [bp+NMARK],0
.private_done:
 xor ax,ax
 ret
.rollback:

 cmp word [bp+PTYPE],2
 jne .invalid
 call .swap
.invalid:
 mov word [bp+ERR],-23
 mov ax,-1
 ret
.swap:
 pusha
 push es
 mov ax,0xa2ae
 mov es,ax
 mov ax,[bp+POUT]
 mov cx,36
 mul cx
 mov di,ax
 add di,0x4800
 mov si,[bp+REC]
 mov bx,20
.record:
 mov ax,[es:si+20]
 xchg ax,[es:di+20]
 mov [es:si+20],ax
 add si,2
 add di,2
 add bx,2
 cmp bx,36
 jb .record
 xor bx,bx
.owners:
 mov al,[bx+0xd849]
 cmp al,[bp+SID]
 jne .output
 mov al,[bp+POUT]
 jmp .write
.output:
 cmp al,[bp+POUT]
 jne .next
 mov al,[bp+SID]
.write:
 mov [bx+0xd849],al
.next:
 add bx,10
 cmp bx,3000
 jb .owners
 pop es
 popa
 ret

.copy_region:
 mov ax,[bp+POUTBASE]
 mov dx,[bp+POUTBASE+2]
 mov [bp+SRC],ax
 mov [bp+SRC+2],dx
 mov ax,[bp+BASE]
 mov dx,[bp+BASE+2]
 add ax,[bp+ST]
 adc dx,[bp+ST+2]
 mov [bp+DEST],ax
 mov [bp+DEST+2],dx
 mov ax,[bp+PFRAMES]
 mov dx,[bp+PFRAMES+2]
 mov [bp+COPYLEN],ax
 mov [bp+COPYLEN+2],dx
 call copy_audio
 cmp word [bp+STEREO],0
 je .copied
 mov ax,[bp+PFRAMES]
 mov dx,[bp+PFRAMES+2]
 add [bp+SRC],ax
 adc [bp+SRC+2],dx
 mov ax,[bp+LEN]
 mov dx,[bp+LEN+2]
 add [bp+DEST],ax
 adc [bp+DEST+2],dx
 call copy_audio
.copied:
 ret
