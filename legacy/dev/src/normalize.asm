normalize_scan:
 mov word [bp+PBUSY],1
 mov word [bp+PCANCEL],0
 mov word [bp+PNORMPEAK],0
 mov word [bp+PDONE],0
 mov word [bp+PDONE+2],0
 mov ax,32767
 cmp word [bp+PTYPE],1
 jne .target_ready
 mul word [bp+PVAL]
 mov cx,100
 div cx
.target_ready:
 mov [bp+PNORMTARGET],ax
 mov ax,[bp+BASE]
 mov dx,[bp+BASE+2]
 add ax,[bp+ST]
 adc dx,[bp+ST+2]
 mov [bp+PINBASE],ax
 mov [bp+PINBASE+2],dx
.chunk:
 mov ax,[bp+PFRAMES]
 mov dx,[bp+PFRAMES+2]
 sub ax,[bp+PDONE]
 sbb dx,[bp+PDONE+2]
 or dx,dx
 jnz .full
 cmp ax,256
 jbe .count
.full:
 mov ax,256
.count:
 mov [bp+PCOUNT],ax
 mov si,PLBUF
 xor di,di
 call process_read
 call normalize_peak
 cmp word [bp+STEREO],0
 je .advance
 mov si,PRBUF
 mov di,1
 call process_read
 call normalize_peak
.advance:
 mov ax,[bp+PCOUNT]
 add [bp+PDONE],ax
 adc word [bp+PDONE+2],0
 call process_poll
 cmp word [bp+LSTATE],1
 jne .not_live
 cmp al,0x78
 je .cancel
.not_live:
 cmp al,0x75
 je .cancel
 cmp al,'A'
 jb .transport
 cmp al,'O'
 ja .transport
 mov [bp+PCANCEL],ax
 jmp .cancel
.transport:
 cmp word [0xa7ae],0
 jne .cancel
 test word [bp+PDONE],8191
 jnz .progress
 call draw
.progress:
 mov ax,[bp+PDONE]
 mov dx,[bp+PDONE+2]
 cmp dx,[bp+PFRAMES+2]
 jb .chunk
 cmp ax,[bp+PFRAMES]
 jb .chunk
 xor ax,ax
 ret
.cancel:
 mov ax,-22
 ret
normalize_peak:
 mov cx,[bp+PCOUNT]
.sample:
 mov ax,[ss:bp+si]
 test ax,0x8000
 jz .absolute
 neg ax
.absolute:
 cmp ax,[bp+PNORMPEAK]
 jbe .next
 mov [bp+PNORMPEAK],ax
.next:
 add si,2
 loop .sample
 ret
