.include "diagnostic_traps68.S"
.section .report,"ax"
.global diag_report_from_record68
diag_report_from_record68:
 cli
 cld
 mov si,offset diag_lcd_init68
 mov cx,9
1:mov ax,cs:[si]
 add si,2
 call diag_lcd_pair68
 jc diag_fatal_stop68
 loop 1b

 mov cx,320
2:mov al,' '
 call diag_putc68
 loop 2b
 xor ax,ax
 call diag_row68
 mov si,offset diag_msg_fault68
 call diag_puts68
 mov ax,es:[D_VECTOR]
 call diag_hex_byte68
 mov si,offset diag_msg_pc68
 call diag_puts68
 mov ax,es:[D_CS]
 call diag_hex_word68
 mov al,':'
 call diag_putc68
 mov ax,es:[D_IP]
 call diag_hex_word68
 mov ax,40
 call diag_row68
 mov si,offset diag_msg_stage68
 call diag_puts68
 mov ax,es:[D_STAGE]
 call diag_hex_word68
 mov si,offset diag_msg_stack68
 call diag_puts68
 mov ax,es:[D_SS]
 call diag_hex_word68
 mov al,':'
 call diag_putc68
 mov ax,es:[D_SP]
 call diag_hex_word68
 mov ax,80
 call diag_row68
 mov si,offset diag_msg_flags68
 call diag_puts68
 mov ax,es:[D_FLAGS]
 call diag_hex_word68
 mov si,offset diag_msg_bp68
 call diag_puts68
 mov ax,es:[D_BP]
 call diag_hex_word68
 mov si,offset diag_msg_ds68
 call diag_puts68
 mov ax,es:[D_DS]
 call diag_hex_word68

 lcall 0x6c00,0x2700
 jmp diag_fatal_stop68

diag_row68:
 push bx
 mov bx,ax
 mov ah,0x0a
 call diag_lcd_pair68
 jc diag_fatal_stop68
 mov al,bh
 mov ah,0x0b
 call diag_lcd_pair68
 jc diag_fatal_stop68
 pop bx
 ret
diag_puts68:
 mov al,cs:[si]
 inc si
 test al,al
 jz 1f
 call diag_putc68
 jmp diag_puts68
1:ret
diag_putc68:
 mov ah,0x0c
 call diag_lcd_pair68
 jc diag_fatal_stop68
 ret
diag_hex_word68:
 push bx
 push cx
 mov bx,ax
 mov cx,4
 jmp diag_hex_loop68
diag_hex_byte68:
 push bx
 push cx
 mov bx,ax
 shl bx,8
 mov cx,2
diag_hex_loop68:
 rol bx,4
 mov ax,bx
 and al,15
 add al,'0'
 cmp al,'9'
 jbe 1f
 add al,7
1:call diag_putc68
 loop diag_hex_loop68
 pop cx
 pop bx
 ret

.global diag_far_row71,diag_far_hex71,diag_far_putc71
diag_far_row71:
 call diag_row68
 retf
diag_far_hex71:
 call diag_hex_word68
 retf
diag_far_putc71:
 call diag_putc68
 retf

.section .aux,"ax"

diag_lcd_pair68:
 push ax
 push cx
 mov cx,0xffff
1:in al,0xe2
 test al,0x80
 jz 2f
 loop 1b
 pop cx
 pop ax
 stc
 ret
2:pop cx
 mov al,ah
 out 0xe2,al
 .fill 6,1,0x90
 pop ax
 out 0xe0,al
 .fill 6,1,0x90
 clc
 ret
diag_lcd_init68:
 .word 0x003c,0x0175,0x0227,0x033f,0x0407,0x0800,0x0900,0x0a00,0x0b00
diag_msg_fault68:.asciz "D71 FAULT "
diag_msg_pc68:.asciz " CS:IP "
diag_msg_stage68:.asciz "STG "
diag_msg_stack68:.asciz " SS:SP "
diag_msg_flags68:.asciz "FLAGS "
diag_msg_bp68:.asciz " BP "
diag_msg_ds68:.asciz " DS "
