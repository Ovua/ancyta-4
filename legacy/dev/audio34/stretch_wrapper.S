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
 mov word ptr es:[di+2258],1
 mov ax,di
 sub ax,bp
 add ax,2260
 mov word ptr [bp-7980],ax
 add ax,12
 mov word ptr [bp-7978],ax
 cmp word ptr [bp-62],0
 jne stereo
 add ax,2560
 mov word ptr [bp-7976],ax
 mov word ptr [bp-7974],ax
 jmp ready
stereo:
 add ax,1536
 mov word ptr [bp-7976],ax
 add ax,1024
 mov word ptr [bp-7974],ax
ready:
 pop es
 popa
 lcall 0xb99a,0x803
 pusha
 push es
 lcall 0xfbb0,0x220
 mov word ptr es:[di+2258],0
 lcall 0xf080,0x598
 pop es
 popa
 retf
unavailable:
 pop es
 popa
 mov ax,-26
 retf
