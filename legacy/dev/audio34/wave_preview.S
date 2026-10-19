.include "stretch_state.inc"
.equ WPVIEW,-6878
.equ WVBASE,-6882
.global _start
_start:
 pusha
 push es
 lcall 0xf080,0x590
 jnc cached
 lcall 0xf080,0x160
 mov word ptr [bp+WPVIEW],2
 jmp done
cached:
 mov word ptr [bp+WPVIEW],1
 cmp word ptr [bp+ZOOM],0
 je done
 push ds
 push ss
 pop es
 push ss
 pop ds
 lea si,[bp+PEAKS]
 lea di,[bp+PLBUF]
 mov cx,240
 cld
 rep movsw
 pop ds
 mov ax,[bp+VIEWSTART]
 mov dx,[bp+VIEWSTART+2]
 mov cx,240
 lcall 0xf100,72
 mov [bp+WVBASE],ax
 mov [bp+WVBASE+2],dx
 xor si,si
column:
 mov cx,si
 shr cx,1
 mov ax,[bp+VIEWLEN]
 mov dx,[bp+VIEWLEN+2]
 lcall 0xf100,72
 add ax,[bp+WVBASE]
 adc dx,[bp+WVBASE+2]
 push word ptr [bp+LEN+2]
 push word ptr [bp+LEN]
 push dx
 push ax
 lcall 0xf800,0x20fa
 cmp ax,239
 jbe inrange
 mov ax,239
inrange:
 shl ax,1
 mov di,ax
 mov ax,ss:[bp+di+PLBUF]
 mov ss:[bp+si+PEAKS],ax
 add si,2
 cmp si,480
 jb column
done:
 pop es
 popa
 retf
