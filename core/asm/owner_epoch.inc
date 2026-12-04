owner_epoch:
 push bx
 push es
 shl bx,1
 mov ax,UDSEG
 mov es,ax
 mov ax,[es:OWNERS+bx]
 or ax,ax
 jnz .done
 mov ax,0x06df
 mov es,ax
 mov ax,[es:0]
.done:
 pop es
 pop bx
 retf
