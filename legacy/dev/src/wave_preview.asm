preview_wave:
 call 0xf080:0x590
 jnc .cached
 call clear_wave
 mov word [bp+WAVEPREVIEW],2
 ret
.cached:
 mov word [bp+WAVEPREVIEW],1
 cmp word [bp+ZOOM],0
 je .done
 pusha
 push es
 push ds
 push ss
 pop es
 push ss
 pop ds
 lea si,[bp+PEAKS]
 lea di,[bp+PLBUF]
 mov cx,240
 rep movsw
 pop ds
 xor si,si
.column:
 mov ax,si
 xor dx,dx
 push word [bp+VIEWLEN+2]
 push word [bp+VIEWLEN]
 push dx
 push ax
 call 0xf800:0x1ed4

 pop es
 popa
.done:
 ret
