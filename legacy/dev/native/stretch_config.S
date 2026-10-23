.intel_syntax noprefix
.code16
.arch i186
.section .text

_start:
 mov ax,ss:[bp-6970]
 mov es:[0x1a0],ax
 mov ax,ss:[bp-6972]
 mov es:[0x1a2],ax
 mov ax,ss:[bp-6974]
 mov es:[0x1a4],ax
 lcall 0xb99a,0x9bc
 ret
