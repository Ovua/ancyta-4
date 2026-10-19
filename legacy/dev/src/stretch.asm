%define SEXPECTED -6956
%define SLEN -5354
%define SSTART -5358
%define SEND -5362
%define SOUTSTART -5366
%define SOUTEND -5370
%define SRPOS -5374
%define SSEARCH -5378
%define SBEST -5382
%define SBESTC -5386
%define SCOST -5390
%define SHOP -5392
%define SSHIFT -5394
%define SREF -5396
%define SCHAN -5398
%define SNMARK -5400
%define SMIDX -5402
%define SQUIET -5404
%define SGATE -5406
%define SCAND -5408
%define SLOOP -5410
%define SREADCOUNT -5412
%define SBUFPTR -5414
%define SWORK -5418
%define SALLOC -5420
%define SERROR -5422
%define SMARK -12000
%define SWIN -10900
%define STAILL -9200
%define STAILR -8176
stretch_entry:
 mov word [bp+SALLOC],0
 mov word [bp+PCANCEL],0
 mov ax,[bp+EN]
 mov dx,[bp+EN+2]
 sub ax,[bp+ST]
 sbb dx,[bp+ST+2]
 add ax,1
 adc dx,0
 mov [bp+SLEN],ax
 mov [bp+SLEN+2],dx
 mov [bp+PFRAMES],ax
 mov [bp+PFRAMES+2],dx
 call stretch_scale
 or dx,dx
 jnz .length_ok
 cmp ax,441
 jb .short
.length_ok:
 push ax
 push dx
 call 0xd0c0:0x084d
 mov bx,ax
 pop dx
 pop ax
 or bx,bx
 jz .slots
 mov [bp+SWORK],ax
 mov [bp+SWORK+2],dx
 call 0xf100:88
 mov cx,[bp+SPRIOR]
 cmp [bp+PVAL],cx
 je .identity
 call 0xf100:84
 or ax,ax
 js .failed
 mov ax,[bp+PNORMPEAK]
 shr ax,4
 cmp ax,32
 jae .gate
 mov ax,32
.gate:
 mov [bp+SGATE],ax
 call stretch_markers
 or ax,ax
 js .failed
 jmp .allocate
.identity:
 mov word [bp+SNMARK],1
 mov word [bp+SMARK],0
 mov word [bp+SMARK+2],0
 mov ax,[bp+SLEN]
 mov dx,[bp+SLEN+2]
 mov [bp+SMARK+4],ax
 mov [bp+SMARK+6],dx
.allocate:
 mov ax,[bp+SWORK]
 mov dx,[bp+SWORK+2]
 mov [bp+PFRAMES],ax
 mov [bp+PFRAMES+2],dx
 call 0xf100:64
 or ax,ax
 js .failed
 mov [bp+POUT],ax
 mov word [bp+SALLOC],1
 mov word [bp+PBUSY],1
 mov word [bp+SMIDX],0
.segment:
 mov si,[bp+SMIDX]
 shl si,2
 mov ax,[ss:bp+si+SMARK]
 mov dx,[ss:bp+si+SMARK+2]
 mov [bp+SSTART],ax
 mov [bp+SSTART+2],dx
 call stretch_scale
 mov [bp+SOUTSTART],ax
 mov [bp+SOUTSTART+2],dx
 mov [bp+PDONE],ax
 mov [bp+PDONE+2],dx
 mov si,[bp+SMIDX]
 shl si,2
 mov ax,[ss:bp+si+SMARK+4]
 mov dx,[ss:bp+si+SMARK+6]
 mov [bp+SEND],ax
 mov [bp+SEND+2],dx
 call stretch_scale
 mov [bp+SOUTEND],ax
 mov [bp+SOUTEND+2],dx
 mov ax,[bp+SEND]
 mov dx,[bp+SEND+2]
 sub ax,[bp+SSTART]
 sbb dx,[bp+SSTART+2]
 mov word [bp+SHOP],512
 mov word [bp+SSHIFT],9
 or dx,dx
 jnz .hop_ready
 cmp ax,32
 jae .regular_hop
 mov ax,[bp+SOUTEND]
 sub ax,[bp+SOUTSTART]
 mov [bp+SHOP],ax
 jmp .hop_ready
.regular_hop:
 shr ax,2
.hop_size:
 cmp [bp+SHOP],ax
 jbe .hop_ready
 cmp word [bp+SHOP],8
 je .hop_ready
 shr word [bp+SHOP],1
 dec word [bp+SSHIFT]
 jmp .hop_size
.hop_ready:
 mov ax,[bp+SSTART]
 mov dx,[bp+SSTART+2]
 mov [bp+SBEST],ax
 mov [bp+SBEST+2],dx
.hop:
 mov ax,[bp+SOUTEND]
 mov dx,[bp+SOUTEND+2]
 sub ax,[bp+PDONE]
 sbb dx,[bp+PDONE+2]
 or dx,dx
 jnz .nonempty
 or ax,ax
 jz .next_segment
.nonempty:
 mov ax,[bp+PDONE]
 mov dx,[bp+PDONE+2]
 sub ax,[bp+SOUTSTART]
 sbb dx,[bp+SOUTSTART+2]
 mov bx,ax
 or bx,dx
 jz .render
 mov cx,[bp+SPRIOR]
 cmp [bp+PVAL],cx
 jne .search
 add ax,[bp+SSTART]
 adc dx,[bp+SSTART+2]
 mov [bp+SBEST],ax
 mov [bp+SBEST+2],dx
 jmp .render
.search:
 mov cx,[bp+PVAL]
 call 0xf100:72
 mov cx,[bp+SPRIOR]
 call 0xf100:76
 add ax,[bp+SSTART]
 adc dx,[bp+SSTART+2]
 call stretch_search
 or ax,ax
 js .failed
.render:
 mov word [bp+SCHAN],0
.channel:
 mov ax,[bp+SBEST]
 mov dx,[bp+SBEST+2]
 mov [bp+SRPOS],ax
 mov [bp+SRPOS+2],dx
 mov cx,[bp+SHOP]
 mov si,SWIN
 call stretch_read
 mov ax,[bp+PDONE]
 mov dx,[bp+PDONE+2]
 sub ax,[bp+SOUTSTART]
 sbb dx,[bp+SOUTSTART+2]
 or ax,dx
 jz .write
 mov cx,[bp+SPRIOR]
 cmp [bp+PVAL],cx
 je .write
 mov di,STAILL
 cmp word [bp+SCHAN],0
 je .blend_start
 mov di,STAILR
.blend_start:
 xor bx,bx
 xor si,si
.blend:
 mov ax,[ss:bp+si+SWIN]
 imul bx
 push dx
 push ax
 mov ax,[ss:bp+di]
 mov cx,[bp+SHOP]
 sub cx,bx
 imul cx
 pop cx
 add ax,cx
 pop cx
 adc dx,cx
 mov cx,[bp+SSHIFT]
.shift:
 sar dx,1
 rcr ax,1
 loop .shift
 mov [ss:bp+si+SWIN],ax
 add si,2
 add di,2
 inc bx
 cmp bx,[bp+SHOP]
 jb .blend
.write:
 mov ax,[bp+SOUTEND]
 mov dx,[bp+SOUTEND+2]
 sub ax,[bp+PDONE]
 sbb dx,[bp+PDONE+2]
 or dx,dx
 jnz .whole
 cmp ax,[bp+SHOP]
 jbe .write_count
.whole:
 mov ax,[bp+SHOP]
.write_count:
 mov [bp+PCOUNT],ax
 mov si,SWIN
 mov di,[bp+SCHAN]
 call 0xf100:52
 mov ax,[bp+SBEST]
 mov dx,[bp+SBEST+2]
 add ax,[bp+SHOP]
 adc dx,0
 mov [bp+SRPOS],ax
 mov [bp+SRPOS+2],dx
 mov si,STAILL
 cmp word [bp+SCHAN],0
 je .tail
 mov si,STAILR
.tail:
 mov cx,[bp+SHOP]
 call stretch_read
 cmp word [bp+STEREO],0
 je .advance
 inc word [bp+SCHAN]
 cmp word [bp+SCHAN],2
 jb .channel
.advance:
 mov ax,[bp+PCOUNT]
 add [bp+PDONE],ax
 adc word [bp+PDONE+2],0
 call stretch_poll
 or ax,ax
 js .failed
 jmp .hop
.next_segment:
 inc word [bp+SMIDX]
 mov ax,[bp+SMIDX]
 cmp ax,[bp+SNMARK]
 jb .segment
 mov word [bp+PBUSY],0
 xor ax,ax
 retf
.short:
 mov ax,-9
 jmp .failed
.slots:
 mov ax,-3
.failed:
 mov [bp+SERROR],ax
 cmp word [bp+SALLOC],0
 je .return_error
 push 1
 push 0
 push word [bp+POUT]
 call 0xd0c0:0x0b19
 add sp,6
 or ax,ax
 jns .clean
 mov word [bp+SERROR],-23
 jmp .return_error
.clean:
 mov word [bp+POUT],-1
 call 0xf100:80
.return_error:
 mov word [bp+PBUSY],0
 mov ax,[bp+SERROR]
 retf
stretch_scale:
 mov cx,[bp+SPRIOR]
 call 0xf100:72
 mov cx,[bp+PVAL]
 call 0xf100:76
 ret
stretch_poll:
 call 0xf100:56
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
 xor ax,ax
 ret
.cancel:
 mov ax,-22
 ret

stretch_read:
 pusha
 push es
 mov [bp+SREADCOUNT],cx
 mov [bp+SBUFPTR],si
 push ss
 pop es
 lea di,[bp+si]
 xor ax,ax
 rep stosw
 mov ax,[bp+SRPOS]
 mov dx,[bp+SRPOS+2]
 cmp dx,[bp+SEND+2]
 jae .check_end
 jmp .remaining
.check_end:
 ja .done
 cmp ax,[bp+SEND]
 jae .done
.remaining:
 mov cx,[bp+SEND]
 mov bx,[bp+SEND+2]
 sub cx,ax
 sbb bx,dx
 or bx,bx
 jnz .full
 cmp cx,[bp+SREADCOUNT]
 jbe .count
.full:
 mov cx,[bp+SREADCOUNT]
.count:
 add ax,[bp+PINBASE]
 adc dx,[bp+PINBASE+2]
 cmp word [bp+SCHAN],0
 je .dma
 add ax,[bp+LEN]
 adc dx,[bp+LEN+2]
.dma:
 push 1
 push 0
 push cx
 push dx
 push ax
 push ss
 mov ax,[bp+SBUFPTR]
 add ax,bp
 push ax
 call 0xcf92:0x000c
 add sp,14
.done:
 pop es
 popa
 ret
stretch_markers:
 mov word [bp+PBUSY],1
 mov word [bp+PDONE],0
 mov word [bp+PDONE+2],0
 mov word [bp+SNMARK],1
 mov word [bp+SMARK],0
 mov word [bp+SMARK+2],0
 mov word [bp+SQUIET],441
.chunk:
 mov ax,[bp+SLEN]
 mov dx,[bp+SLEN+2]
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
 call 0xf100:48
 cmp word [bp+STEREO],0
 je .samples
 mov si,PRBUF
 mov di,1
 call 0xf100:48
.samples:
 xor si,si
 xor di,di
.sample:
 mov ax,[ss:bp+si+PLBUF]
 test ax,0x8000
 jz .left_abs
 neg ax
.left_abs:
 cmp word [bp+STEREO],0
 je .level
 mov bx,[ss:bp+si+PRBUF]
 test bx,0x8000
 jz .right_abs
 neg bx
.right_abs:
 cmp ax,bx
 jae .level
 mov ax,bx
.level:
 cmp ax,[bp+SGATE]
 jb .quiet
 cmp word [bp+SQUIET],441
 jb .active
 mov ax,[bp+PDONE]
 mov dx,[bp+PDONE+2]
 add ax,di
 adc dx,0
 mov bx,[bp+SNMARK]
 dec bx
 shl bx,2
 add bx,bp
 push ax
 push dx
 sub ax,[ss:bx+SMARK]
 sbb dx,[ss:bx+SMARK+2]
 or dx,dx
 jnz .new_mark
 cmp ax,441
 jae .new_mark
 pop dx
 pop ax
 jmp .active
.new_mark:
 pop dx
 pop ax
 cmp word [bp+SNMARK],256
 jae .too_many
 add bx,4
 mov [ss:bx+SMARK],ax
 mov [ss:bx+SMARK+2],dx
 inc word [bp+SNMARK]
.active:
 mov word [bp+SQUIET],0
 jmp .next
.quiet:
 cmp word [bp+SQUIET],441
 jae .next
 inc word [bp+SQUIET]
.next:
 add si,2
 inc di
 cmp di,[bp+PCOUNT]
 jb .sample
 mov ax,[bp+PCOUNT]
 add [bp+PDONE],ax
 adc word [bp+PDONE+2],0
 call stretch_poll
 or ax,ax
 js .done
 mov ax,[bp+PDONE]
 mov dx,[bp+PDONE+2]
 cmp dx,[bp+SLEN+2]
 jb .chunk
 cmp ax,[bp+SLEN]
 jb .chunk
 mov bx,[bp+SNMARK]
 shl bx,2
 add bx,bp
 mov [ss:bx+SMARK],ax
 mov [ss:bx+SMARK+2],dx
 xor ax,ax
.done:
 ret
.too_many:
 mov ax,-25
 ret

stretch_search:
 mov [bp+SEXPECTED],ax
 mov [bp+SRPOS],ax
 mov [bp+SRPOS+2],dx
 sub ax,256
 sbb dx,0
 mov bx,[bp+SBEST]
 mov cx,[bp+SBEST+2]
 add bx,1
 adc cx,0
 jc .floor
 test dx,0x8000
 jnz .floor
 cmp dx,cx
 jb .floor
 ja .base
 cmp ax,bx
 jae .base
.floor:
 mov ax,bx
 mov dx,cx
.base:
 push ax
 push dx
 mov bx,[bp+SEND]
 mov cx,[bp+SEND+2]
 sub bx,[bp+SHOP]
 sbb cx,0
 sub bx,[bp+SHOP]
 sbb cx,0
 pop dx
 pop ax
 cmp dx,cx
 jb .base_ready
 ja .end_floor
 cmp ax,bx
 jbe .base_ready
.end_floor:
 mov ax,bx
 mov dx,cx
.base_ready:
 mov [bp+SSEARCH],ax
 mov [bp+SSEARCH+2],dx

 mov word [bp+SCHAN],0
 mov word [bp+SREF],STAILL
 cmp word [bp+STEREO],0
 je .reference
 xor si,si
 xor bx,bx
 xor dx,dx
.energy:
 mov ax,[ss:bp+si+STAILL]
 test ax,0x8000
 jz .el
 neg ax
.el:
 shr ax,6
 add bx,ax
 mov ax,[ss:bp+si+STAILR]
 test ax,0x8000
 jz .er
 neg ax
.er:
 shr ax,6
 add dx,ax
 add si,16
 mov ax,[bp+SHOP]
 shl ax,1
 cmp si,ax
 jb .energy
 cmp dx,bx
 jbe .reference
 mov word [bp+SCHAN],1
 mov word [bp+SREF],STAILR
.reference:
 mov word [bp+SBESTC],0xffff
 mov word [bp+SBESTC+2],0xffff

 mov ax,[bp+SRPOS]
 mov dx,[bp+SRPOS+2]
 cmp dx,[bp+SSEARCH+2]
 jb .initial_floor
 ja .initial
 cmp ax,[bp+SSEARCH]
 jae .initial
.initial_floor:
 mov ax,[bp+SSEARCH]
 mov dx,[bp+SSEARCH+2]
.initial:
 mov [bp+SRPOS],ax
 mov [bp+SRPOS+2],dx
 mov cx,[bp+SHOP]
 mov si,SWIN
 call stretch_read
 xor bx,bx
 call stretch_score
 mov word [bp+SLOOP],0
.coarse_window:
 mov ax,[bp+SSEARCH]
 mov dx,[bp+SSEARCH+2]
 add ax,[bp+SLOOP]
 adc dx,0
 mov [bp+SRPOS],ax
 mov [bp+SRPOS+2],dx
 mov cx,[bp+SHOP]
 add cx,256
 mov si,SWIN
 call stretch_read
 xor bx,bx
.coarse:
 call stretch_score
 add bx,16
 cmp bx,256
 jbe .coarse
 call stretch_poll
 or ax,ax
 js .return
 add word [bp+SLOOP],256
 cmp word [bp+SLOOP],512
 jb .coarse_window
 mov ax,[bp+SBEST]
 mov dx,[bp+SBEST+2]
 sub ax,15
 sbb dx,0
 cmp dx,[bp+SSEARCH+2]
 jb .fine_floor
 ja .fine_start
 cmp ax,[bp+SSEARCH]
 jae .fine_start
.fine_floor:
 mov ax,[bp+SSEARCH]
 mov dx,[bp+SSEARCH+2]
.fine_start:
 mov [bp+SRPOS],ax
 mov [bp+SRPOS+2],dx
 mov cx,[bp+SHOP]
 add cx,30
 mov si,SWIN
 call stretch_read
 xor bx,bx
.fine:
 call stretch_score
 inc bx
 cmp bx,30
 jbe .fine
 xor ax,ax
.return:
 ret
stretch_score:
 pusha
 mov ax,[bp+SRPOS]
 mov dx,[bp+SRPOS+2]
 add ax,bx
 adc dx,0
 push ax
 sub ax,[bp+SEXPECTED]
 jns .distance
 neg ax
.distance:
 mov [bp+SCAND],ax
 pop ax
 add ax,[bp+SHOP]
 adc dx,0
 add ax,[bp+SHOP]
 adc dx,0
 cmp dx,[bp+SEND+2]
 ja .outside
 jb .within
 cmp ax,[bp+SEND]
 jbe .within
.outside:
 popa
 ret
.within:
 mov si,bx
 shl si,1
 add si,SWIN
 mov di,[bp+SREF]
 mov ax,[bp+SCAND]
 mov cx,[bp+SGATE]
 shr cx,2
 mul cx
 mov [bp+SCOST],ax
 mov [bp+SCOST+2],dx
 mov cx,[bp+SHOP]
 shr cx,1
.sample:
 mov ax,[ss:bp+si]
 mov bx,[ss:bp+di]
 xor ax,0x8000
 xor bx,0x8000
 cmp ax,bx
 jae .subtract
 xchg ax,bx
.subtract:
 sub ax,bx
 add [bp+SCOST],ax
 adc word [bp+SCOST+2],0
 add si,4
 add di,4
 loop .sample
 mov ax,[bp+SCOST]
 mov dx,[bp+SCOST+2]
 cmp dx,[bp+SBESTC+2]
 jb .better
 ja .done
 cmp ax,[bp+SBESTC]
 jae .done
.better:
 mov [bp+SBESTC],ax
 mov [bp+SBESTC+2],dx
 popa
 mov ax,[bp+SRPOS]
 mov dx,[bp+SRPOS+2]
 add ax,bx
 adc dx,0
 mov [bp+SBEST],ax
 mov [bp+SBEST+2],dx
 ret
.done:
 popa
 ret
