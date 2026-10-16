times 0x1000-($-$$) db 0xff
jmp near live_event
nop
jmp near live_cleanup
nop
jmp near live_start
nop
jmp near live_service
nop

live_event:
.loop:
 call 0xf100:56
 or al,al
 jnz .return
 call live_service_inner
 cmp word [bp+LSTATE],2
 je .loop
 xor ax,ax
.return:
 retf
live_service:
 pusha
 push es
 call live_service_inner
 pop es
 popa
 retf
live_service_inner:
 cmp word [bp+LSTATE],2
 jne .return
 call 0xfbb0:480
 jc .ended
 mov [bp+LRAW],ax
 mov [bp+LRAW+2],dx
 sub ax,[bp+POUTBASE]
 sbb dx,[bp+POUTBASE+2]

 cmp dx,[bp+PFRAMES+2]
 jb .position
 ja .right_plane
 cmp ax,[bp+PFRAMES]
 jb .position
.right_plane:
 sub ax,[bp+PFRAMES]
 sbb dx,[bp+PFRAMES+2]
.position:
 mov [bp+LPOS],ax
 mov [bp+LPOS+2],dx
 mov bx,[bp+PDONE]
 mov cx,[bp+PDONE+2]
 cmp cx,[bp+PFRAMES+2]
 jne .lead
 cmp bx,[bp+PFRAMES]
 jae .return
.lead:
 sub bx,ax
 sbb cx,dx
 js .underrun
 or cx,cx
 jnz .return
 cmp bx,256
 jbe .underrun
 cmp bx,4096
 jae .return
 call 0xf100:92
 ret
.underrun:
 call 0xf100:88
 mov word [bp+ERR],-26
.ended:
 mov ax,[bp+PDONE]
 mov dx,[bp+PDONE+2]
 cmp dx,[bp+PFRAMES+2]
 jne .incomplete
 cmp ax,[bp+PFRAMES]
 jae .finished
.incomplete:
 mov word [bp+ERR],-26
.finished:
 mov word [bp+LSTATE],0
 xor ax,ax
.return:
 ret

live_cleanup:
 call 0xf100:88
 mov word [bp+LSTATE],0
 cmp word [bp+LALLOC],0
 je .done
 push 1
 push 0
 push word [bp+LSID]
 call 0xd0c0:0x0b19
 add sp,6
 or ax,ax
 js .failed
 mov word [bp+LALLOC],0
 call 0xf100:80
.done:
 xor ax,ax
 retf
.failed:
 mov word [bp+ERR],-23
 retf

live_start:
 cmp word [bp+ERR],-23
 jne .begin
 call 0xb99a:0x1004
 or ax,ax
 js .failed
.begin:
 call 0xf100:88
 mov word [bp+LSTATE],0
 mov word [bp+ERR],0
 cmp word [bp+LALLOC],0
 jne .reset
 cmp word [0xa7ae],0
 jne .transport
 mov ax,[bp+EN]
 mov dx,[bp+EN+2]
 sub ax,[bp+ST]
 sbb dx,[bp+ST+2]
 add ax,1
 adc dx,0
 mov [bp+PFRAMES],ax
 mov [bp+PFRAMES+2],dx
 or dx,dx
 jnz .allocate
 cmp ax,441
 jb .short
.allocate:
 call 0xf100:64
 or ax,ax
 js .failed
 mov [bp+LSID],ax
 mov word [bp+LALLOC],1
 mov word [bp+LSTATE],1
 mov word [bp+LDRY],1
 call .reset_position
 call 0xf100:60

.initialize:
 call 0xf100:92
 call 0xf100:56
 cmp al,0x78
 je .cancel
 cmp al,0x75
 je .cancel
 cmp al,'A'
 jb .continue
 cmp al,'O'
 jbe .cancel
.continue:
 mov ax,[bp+PDONE]
 mov dx,[bp+PDONE+2]
 cmp dx,[bp+PFRAMES+2]
 jb .initialize
 cmp ax,[bp+PFRAMES]
 jb .initialize
 cmp word [bp+PTYPE],1
 jne .reset
 call 0xf100:84
 mov word [bp+PBUSY],0
 or ax,ax
 js .scan_failed
.reset:
 mov word [bp+LSTATE],1
 mov word [bp+LDRY],0
 call .reset_position
 mov word [bp+PSTATE_L],0
 mov word [bp+PSTATE_R],0
 mov word [bp+PFRACL],0
 mov word [bp+PFRACR],0
 mov word [bp+PENV],0
.prefill:
 call 0xf100:92
 cmp word [bp+PDONE+2],0
 jne .play
 mov ax,[bp+PDONE]
 cmp ax,4096
 jae .play
 cmp word [bp+PFRAMES+2],0
 jne .prefill
 cmp ax,[bp+PFRAMES]
 jb .prefill
.play:
 push word [bp+LSID]
 mov ax,1
 call 0xfbb0:400
 call 0xcfc6:0x0ce9
 add sp,2
 xor ax,ax
 call 0xfbb0:400
 mov word [bp+LSTATE],2
 xor ax,ax
 retf
.reset_position:
 mov word [bp+PDONE],0
 mov word [bp+PDONE+2],0
 ret
.transport:
 mov ax,-20
 jmp .failed
.short:
 mov ax,-9
.failed:
 mov [bp+ERR],ax
 xor ax,ax
 retf
.scan_failed:
 mov ax,[bp+PCANCEL]
.cancel:
 push ax
 call 0xb99a:0x1004
 pop ax
 retf
