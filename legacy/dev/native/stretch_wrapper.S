.intel_syntax noprefix
.code16
.arch i186
.section .text
.global _start
_start:
 pusha
 push es
 lcall 0xf080,0x598
 lcall 0xfbb0,0x220
 jc unavailable
 mov word ptr es:[di+6878],1
 mov ax,di
 sub ax,bp
 add ax,2256
 mov word ptr [bp-7980],ax
 add ax,1028
 mov word ptr [bp-7978],ax
 add ax,1536
 mov word ptr [bp-7976],ax
 add ax,1024
 mov word ptr [bp-7974],ax
 pop es
 popa
 lcall 0xb99a,0x803
 pusha
 push es
 lcall 0xfbb0,0x220
 mov word ptr es:[di+6878],0
 lcall 0xf080,0x598
 pop es
 popa
 retf
unavailable:
 pop es
 popa
 mov ax,-26
 retf
