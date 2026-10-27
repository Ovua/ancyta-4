.intel_syntax noprefix
.code16
.arch i186
.section .text
.global diag_install68,diag_remove68,diag_divide68,diag_undefined68
.global diag_capture68,diag_fatal_stop68
.extern diag_report_from_record68

.equ D_SEG,0x6c00
.equ D_REC,0x1cc4
.equ D_MAGIC,D_REC
.equ D_STAGE,D_REC+2
.equ D_OLD0,D_REC+4
.equ D_OLD122,D_REC+8
.equ D_VECTOR,D_REC+12
.equ D_IP,D_REC+14
.equ D_CS,D_REC+16
.equ D_FLAGS,D_REC+18
.equ D_SS,D_REC+20
.equ D_SP,D_REC+22
.equ D_BP,D_REC+24
.equ D_DS,D_REC+26
.equ D_LATCH,D_REC+28
.equ D_STACK_TOP,0x4000

diag_install68:
 pushf
 cli
 pusha
 push ds
 push es
 mov ax,D_SEG
 mov ds,ax
 cmp word ptr [D_MAGIC],0xd068
 je di_done68
 xor ax,ax
 mov es,ax
 mov ax,es:[0]
 mov [D_OLD0],ax
 mov ax,es:[2]
 mov [D_OLD0+2],ax
 mov ax,es:[0x1e8]
 mov [D_OLD122],ax
 mov ax,es:[0x1ea]
 mov [D_OLD122+2],ax
 mov word ptr [D_LATCH],0
 mov word ptr [D_STAGE],0
 mov word ptr [D_MAGIC],0xd068
 mov word ptr es:[0],offset diag_divide68
 mov es:[2],cs
 mov word ptr es:[0x1e8],offset diag_undefined68
 mov es:[0x1ea],cs
di_done68:
 pop es
 pop ds
 popa
 popf
 retf

diag_remove68:
 pushf
 cli
 pusha
 push ds
 push es
 mov ax,D_SEG
 mov ds,ax
 cmp word ptr [D_MAGIC],0xd068
 jne dr_done68
 xor ax,ax
 mov es,ax
 mov ax,cs
 cmp es:[2],ax
 jne 1f
 cmp word ptr es:[0],offset diag_divide68
 jne 1f
 mov ax,[D_OLD0]
 mov es:[0],ax
 mov ax,[D_OLD0+2]
 mov es:[2],ax
1:mov ax,cs
 cmp es:[0x1ea],ax
 jne 2f
 cmp word ptr es:[0x1e8],offset diag_undefined68
 jne 2f
 mov ax,[D_OLD122]
 mov es:[0x1e8],ax
 mov ax,[D_OLD122+2]
 mov es:[0x1ea],ax
2:mov word ptr [D_MAGIC],0
dr_done68:
 pop es
 pop ds
 popa
 popf
 retf

diag_divide68:
 cli
 xor ax,ax
 jmp diag_capture68
diag_undefined68:
 cli
 mov ax,122
diag_capture68:
 mov bx,sp
 mov cx,D_SEG
 mov es,cx
 mov es:[D_VECTOR],ax
 mov es:[D_SS],ss
 mov es:[D_SP],bx
 mov es:[D_BP],bp
 mov es:[D_DS],ds
 mov ax,ss:[bx]
 mov es:[D_IP],ax
 mov ax,ss:[bx+2]
 mov es:[D_CS],ax
 mov ax,ss:[bx+4]
 mov es:[D_FLAGS],ax
 mov word ptr es:[D_LATCH],0xfa68

 mov ax,D_SEG
 mov ss,ax
 mov sp,D_STACK_TOP
 xor bp,bp
 mov di,D_REC
 cld
 jmp diag_report_from_record68
diag_fatal_stop68:
 cli
 hlt
 jmp diag_fatal_stop68
