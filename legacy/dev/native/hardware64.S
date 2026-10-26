.intel_syntax noprefix
.code16
.arch i186
.section .text
.global _start
_start:

guarded_dma:
 push bp
 mov bp,sp
 push ds
 push ax
 mov ax,0x8010
 mov ds,ax
 inc byte ptr [0x9757]
 pop ax
 push word ptr ss:[bp+18]
 push word ptr ss:[bp+16]
 push word ptr ss:[bp+14]
 push word ptr ss:[bp+12]
 push word ptr ss:[bp+10]
 push word ptr ss:[bp+8]
 push word ptr ss:[bp+6]
 lcall 0xcf92,0xc
 add sp,14
 pushf
 dec byte ptr [0x9757]
 popf
 pop ds
 pop bp
 retf
.org 0x40

lcd_pair:
 pushf
 push ax
 push cx
 mov cx,0xffff
1:in al,0xe2
 test al,0x80
 jz 2f
 loop 1b
 pop cx
 pop ax
 popf
 stc
 retf
2:cli
 pop cx
 mov al,ah
 out 0xe2,al
 .fill 6,1,0x90
 pop ax
 out 0xe0,al
 .fill 6,1,0x90
 popf
 clc
 retf
