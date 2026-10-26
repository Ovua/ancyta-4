.include "pgr64.inc"
.equ MAP_DIRTY65,-8174
.org 0x2a00
save_pages65:
 pushf
 cli
 mov word ptr ss:[bp+MAP_DIRTY65],0
 mov dx,0xff08
 lea si,[bp-7600]
 mov cx,25
1:lcall 0xb99a,PGR64_READ_PAGE64
 mov ss:[si],ax
 add si,2
 add dx,2
 loop 1b
 push cs
 call map_engine65
 popf
 retf
write_preserve65:
 push ax
 lcall 0xb99a,PGR64_WRITE_PAGE64
 pop ax
 ret
.org 0x2a50
map_engine65:
 pushf
 cli
 mov dx,0xff38
 mov ax,4
 call write_preserve65
 popf
 retf
.org 0x2a70
map_work65:
 pushf
 cli
 mov word ptr ss:[bp+MAP_DIRTY65],1
 mov dx,0xff08
 xor ax,ax
 mov cx,4
1:call write_preserve65
 inc ax
 add dx,2
 loop 1b
 mov ax,0xec
 mov cx,20
2:call write_preserve65
 inc ax
 add dx,2
 loop 2b
 mov ax,4
 call write_preserve65
 popf
 retf
.org 0x2ab0
restore_pages65:
 pushf
 cli
 mov dx,0xff38
 lea si,[bp-7552]
 mov cx,1
 cmp word ptr ss:[bp+MAP_DIRTY65],0
 je 1f
 mov dx,0xff08
 lea si,[bp-7600]
 mov cx,25
 mov word ptr ss:[bp+MAP_DIRTY65],0
1:mov ax,ss:[si]
 call write_preserve65
 add si,2
 add dx,2
 loop 1b
 popf
 retf
.org 0x2af0
map_bank65:
 pushf
 cli
 mov word ptr ss:[bp+MAP_DIRTY65],1
 shl ax,2
 add ax,0xec
 mov dx,0xff10
 mov cx,4
1:call write_preserve65
 inc ax
 add dx,2
 loop 1b
 popf
 retf
