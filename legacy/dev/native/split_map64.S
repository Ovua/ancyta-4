.intel_syntax noprefix
.code16
.arch i186
.section .text
.include "pgr64.inc"
.global _start
_start:
save_pages64:
 pushf
 cli
 mov dx,0xff08
 lea si,[bp-7600]
 mov cx,25
1:lcall 0xb99a,PGR64_READ_PAGE64
 mov ss:[si],ax
 add si,2
 add dx,2
 loop 1b
 call map_engine64
 popf
 ret
write_preserve64:
 push ax
 lcall 0xb99a,PGR64_WRITE_PAGE64
 pop ax
 ret
map_engine64:
 pushf
 cli
 mov dx,0xff38
 mov ax,4
 call write_preserve64
 popf
 ret
map_work64:
 pushf
 cli
 mov dx,0xff08
 xor ax,ax
 mov cx,4
1:call write_preserve64
 inc ax
 add dx,2
 loop 1b
 mov ax,0xec
 mov cx,20
2:call write_preserve64
 inc ax
 add dx,2
 loop 2b
 mov ax,4
 call write_preserve64
 popf
 ret
restore_pages64:
 pushf
 cli
 mov dx,0xff08
 lea si,[bp-7600]
 mov cx,25
1:mov ax,ss:[si]
 call write_preserve64
 add si,2
 add dx,2
 loop 1b
 popf
 ret
map_bank64:
 pushf
 cli
 shl ax,2
 add ax,0xec
 mov dx,0xff10
 mov cx,4
1:call write_preserve64
 inc ax
 add dx,2
 loop 1b
 popf
 ret
