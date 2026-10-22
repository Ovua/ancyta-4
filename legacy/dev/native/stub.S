.intel_syntax noprefix
.code16
.arch i186
.section .text
.include "bridge.inc"
.global _start,gate_dma,gate_alloc,gate_delete,gate_refresh,gate_mul,gate_div,gate_poll,gate_draw,engine_gate,engine_resume,final_return,map_full,map_wrapper,unmap_all,map_bank
_start:
 jmp 0x460
entry36:
 push es
 pusha
 mov word ptr [bp+STATUS],0
 mov word ptr [bp+MODE],0
 mov word ptr [bp+BACKED],0
 mov word ptr [bp+TMPID],-1
 mov word ptr [bp+OUTID],-1
 mov dx,0xff08
 lea si,[bp+MAPSAVE]
 mov cx,25
1: in ax,dx
 mov ss:[si],ax
 add si,2
 add dx,2
 loop 1b
 call map_wrapper
 ljmp 0x7000,0
map_wrapper:
 pushf
 cli
 mov dx,0xff38
 mov ax,4
 out dx,ax
 popf
 ret
map_full:
 pushf
 cli
 mov dx,0xff08
 xor ax,ax
 mov cx,4
1: out dx,ax
 inc ax
 add dx,2
 loop 1b
 mov ax,0xec
 mov cx,20
2: out dx,ax
 inc ax
 add dx,2
 loop 2b
 mov ax,4
 out dx,ax
 popf
 ret
unmap_all:
 pushf
 cli
 mov dx,0xff08
 lea si,[bp+MAPSAVE]
 mov cx,25
1: mov ax,ss:[si]
 out dx,ax
 add si,2
 add dx,2
 loop 1b
 popf
 ret

map_bank:
 pushf
 cli
 shl ax,2
 add ax,0xec
 mov dx,0xff10
 mov cx,4
1: out dx,ax
 inc ax
 add dx,2
 loop 1b
 popf
 ret
.macro GATE name,seg,off
\name:
 mov word ptr [bp+GPTR],\off
 mov word ptr [bp+GPTR+2],\seg
 jmp native_gate
.endm
GATE gate_dma,0xcf92,0x000c
GATE gate_alloc,0xf100,64
GATE gate_delete,0xd0c0,0x0b19
GATE gate_refresh,0xf100,80
GATE gate_mul,0xf100,72
GATE gate_div,0xf100,76
GATE gate_poll,0xf100,56
GATE gate_draw,0xf100,60
native_gate:
 pop word ptr ss:[bp+GRET]
 pop word ptr ss:[bp+GRET+2]
 pusha
 call unmap_all
 popa
 lcall ss:[bp+GPTR]
 pushf
 pusha
 call map_wrapper
 popa
 popf
 push word ptr ss:[bp+GRET+2]
 push word ptr ss:[bp+GRET]
 retf

engine_gate:
 mov ax,sp
 mov bx,bp
 mov cx,[0x20]
 mov di,[0x22]
 mov dx,[0x24]
 cli
 mov ss,cx
 mov sp,dx
 mov bp,di
 mov [bp+ESP_SAVE],ax
 mov [bp+EBP_SAVE],bx
 push ss
 pop es
 mov si,0x100
 lea di,[bp+REQUEST]
 mov cx,12
 cld
 rep movsw
 mov ax,[0x118]
 mov dx,[0x11a]
 mov [bp+RESULT],ax
 mov [bp+RESULT+2],dx
 mov ax,0x8010
 mov ds,ax
 call unmap_all
 call map_wrapper
 sti
 ljmp 0x7000,16
engine_resume:
 mov word ptr [bp+MODE],1
 call map_full
 mov ax,[bp+RESULT]
 mov dx,[bp+RESULT+2]
 mov bx,[bp+ESP_SAVE]
 mov si,[bp+EBP_SAVE]
 mov cx,0x2000
 cli
 mov ds,cx
 mov ss,cx
 mov sp,bx
 mov bp,si
 sti
 retf
final_return:
 call unmap_all
 popa
 pop es
 mov ax,[bp+STATUS]
 retf
.global far_mapbank,far_original,far_full
far_mapbank:
 call map_bank
 retf
far_original:
 call unmap_all
 call map_wrapper
 retf
far_full:
 call map_full
 retf
