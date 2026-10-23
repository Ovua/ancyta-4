.org 0x1000
trim_highlight:
 pusha
 cmp word ptr ss:[bp-10],0
 je trim_page_ok
 cmp word ptr ss:[bp-10],13
 je trim_page_ok
 cmp word ptr ss:[bp-10],16
 jne trim_done
trim_page_ok:
 mov si,ss:[bp-8]
 cmp si,1
 ja trim_done
 shl si,2
 neg si
 mov ax,ss:[bp+si-24]
 mov dx,ss:[bp+si-22]
 cmp word ptr ss:[bp-3356],0
 je trim_position
 mov ax,ss:[bp-3354]
 mov dx,ss:[bp-3352]
trim_position:
 lcall 0xf100,0x2ff0
 mov bx,ax
 sub bx,2
 mov dx,13
 mov cx,5
 mov ax,27
 lcall 0xf100,24
trim_done:
 popa
 retf
