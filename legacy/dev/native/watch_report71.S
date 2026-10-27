.include "watch71_rom.inc"
.include "watch71_crc.inc"
.org 0x2700
watch_report71:
 cmp word ptr es:[0x1cd0],0xfe
 jne watch_report_return71
 cmp word ptr cs:[0x2610],0x7171
 jne watch_report_return71

 push ds
 mov ax,0x7e00
 mov ds,ax
 xor si,si
 xor dx,dx
 mov cx,0x1ff8
watch_sum71:
 rol dx,1
 xor ax,ax
 lodsb
 xor dx,ax
 loop watch_sum71
 mov cs:[0x2620],dx
 pop ds
 mov ax,120
 lcall 0xf000,W_DIAG_FAR_ROW71
 mov si,offset watch_names71
 mov bx,0x2612
 mov cx,4
 call watch_regs71
 mov ax,160
 lcall 0xf000,W_DIAG_FAR_ROW71
 mov cx,3
 call watch_regs71
 mov ax,200
 lcall 0xf000,W_DIAG_FAR_ROW71
 mov si,offset watch_code_label71
 call watch_text71
 push ds
 mov ax,es:[0x1cd4]
 mov ds,ax
 mov bx,es:[0x1cd2]
 mov cx,6
 call watch_words71
 pop ds
 mov ax,240
 lcall 0xf000,W_DIAG_FAR_ROW71
 mov si,offset watch_stack_label71
 call watch_text71
 push ds
 mov ax,es:[0x1cd8]
 mov ds,ax
 mov bx,es:[0x1cda]
 add bx,6
 mov cx,6
 call watch_words71
 pop ds
 mov ax,280
 lcall 0xf000,W_DIAG_FAR_ROW71
 mov si,offset watch_sum_label71
 call watch_text71
 mov ax,cs:[0x2620]
 lcall 0xf000,W_DIAG_FAR_HEX71
 mov si,offset watch_expected71
 call watch_text71
 mov ax,W_CORE_SUM71
 lcall 0xf000,W_DIAG_FAR_HEX71
watch_report_return71:
 retf
watch_regs71:
 call watch_text71
 mov ax,cs:[bx]
 lcall 0xf000,W_DIAG_FAR_HEX71
 mov al,' '
 lcall 0xf000,W_DIAG_FAR_PUTC71
 add bx,2
 loop watch_regs71
 ret
watch_words71:
 mov ax,[bx]
 lcall 0xf000,W_DIAG_FAR_HEX71
 mov al,' '
 lcall 0xf000,W_DIAG_FAR_PUTC71
 add bx,2
 loop watch_words71
 ret
watch_text71:
 mov al,cs:[si]
 inc si
 test al,al
 jz 1f
 lcall 0xf000,W_DIAG_FAR_PUTC71
 jmp watch_text71
1:ret
watch_names71:
 .asciz "AX "
 .asciz "BX "
 .asciz "CX "
 .asciz "DX "
 .asciz "SI "
 .asciz "DI "
 .asciz "ES "
watch_code_label71:.asciz "CODE "
watch_stack_label71:.asciz "STACK "
watch_sum_label71:.asciz "CORE "
watch_expected71:.asciz " EXPECT "
watch_report_end71:
