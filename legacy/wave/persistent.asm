cache_boot:
 call 0xfb93:0x000c
 pushf
 SAVE

 sub word [0x8e2a],0x8020
 sub word [0x8e2c],0x0400
 mov ax,0x73fe
 mov es,ax
 mov word [es:0],0
 call cache_clear
 RESTORE
 popf
 retf

cache_dma_hook:
 push bp
 mov bp,sp
 sub sp,14
 pushf
 cmp word [bp+0x12],0
 jne .native
 SAVE
 mov ax,CACHE_SEG
 mov es,ax
 cmp word [es:0],0x5756
 jne .done
 cmp word [es:2],0x3035
 jne .done
 mov di,CACHE_START
 mov cx,CACHE_SLOTS
.entry:
 cmp word [es:di],0xffff
 je .next
 mov ax,[es:di+18]
 mov dx,[es:di+20]
 cmp word [es:di+26],0
 je .mono
 shl ax,1
 rcl dx,1
.mono:
 add ax,[es:di+22]
 adc dx,[es:di+24]
 cmp dx,[bp+0x0c]
 jb .next
 ja .end_after
 cmp ax,[bp+0x0a]
 jbe .next
.end_after:
 mov ax,[bp+0x0e]
 mov dx,[bp+0x10]
 mov bx,ax
 or bx,dx
 jz .done
 add ax,[bp+0x0a]
 adc dx,[bp+0x0c]
 cmp dx,[es:di+24]
 jb .next
 ja .overlap
 cmp ax,[es:di+22]
 jbe .next
.overlap:
 mov word [es:di],0xffff
.next:
 add di,CACHE_BYTES
 loop .entry
.done:
 RESTORE
.native:
 popf
 jmp 0xcf92:0x0012

cache_alloc_hook:
 mov ax,[bp-2]
 pushf
 SAVE
 mov cx,36
 mul cx
 add ax,0x4800
 mov bx,ax
 mov ax,CACHE_SEG
 mov es,ax
 cmp word [es:0],0x5756
 jne .done
 cmp word [es:2],0x3035
 jne .done
 mov ax,[bp-2]
 call defaults_forget
 mov di,CACHE_START
 mov cx,CACHE_SLOTS
.entry:
 mov ax,[es:di]
 and ax,0x7fff
 cmp ax,bx
 jne .next
 mov word [es:di],0xffff
.next:
 add di,CACHE_BYTES
 loop .entry
.done:
 RESTORE
 popf
 pop di
 pop si
 jmp 0xd0c0:0x07c7
