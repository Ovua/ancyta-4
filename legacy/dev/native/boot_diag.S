.intel_syntax noprefix
.code16
.arch i186
.global _start

.section .diag_entry,"ax",@progbits
_start:
 lcall 0xf000,0x07d8
 lcall 0xd470,0x0948
 lcall 0xf000,0x07e0
 retf
.macro MARK number
 push ax
 mov al,\number
 call marker
 pop ax
 retf
.endm
MARK 1
MARK 2

.section .diag_stages,"ax",@progbits
MARK 3
MARK 4
MARK 5
MARK 6
MARK 7
show_failure:
 call marker
 retf
MARK 8

.section .diag_marker,"ax",@progbits
marker:
 pushf
 pusha
 push ds
 push es
 sub sp,42
 mov bp,sp
 xor ah,ah
 mov bx,ax
 shl bx,1
 mov si,cs:[bx+messages]
 push ss
 pop es
 mov di,bp
 mov cx,20
 mov ax,0x2020
 cld
 rep stosw
 mov byte ptr es:[di],0
 push cs
 pop ds
 mov di,bp
copy_text:
 lodsb
 or al,al
 jz text_ready
 stosb
 jmp copy_text
text_ready:
 mov ax,0x8010
 mov ds,ax
 push 0
 push 7
 lcall 0xb1b1,0x26
 add sp,4
 push ss
 push bp
 lcall 0xb1b1,0x5b
 add sp,4
 add sp,42
 pop es
 pop ds
 popa
 popf
 ret

.section .diag_verify,"ax",@progbits

verify_modules:
 push bx
 push cx
 push dx
 push si
 push di
 push bp
 push ds
 push es
 xor bp,bp
 mov di,offset checksums
 cld
next_module:
 mov ax,cs:[di]
 mov ds,ax
 mov cx,cs:[di+2]
 xor si,si
 mov dx,0xffff
next_byte:
 lodsb
 xor dh,al
 mov bl,8
next_bit:
 shl dx,1
 jnc bit_done
 xor dx,0x1021
bit_done:
 dec bl
 jnz next_bit
 loop next_byte
 cmp dx,cs:[di+4]
 jne verify_failed
 inc bp
 add di,6
 cmp bp,6
 jb next_module
 xor ax,ax
 jmp verify_return
verify_failed:
 mov ax,bp
 add ax,9
verify_return:
 pop es
 pop ds
 pop bp
 pop di
 pop si
 pop dx
 pop cx
 pop bx
 or ax,ax
 jz verify_good
 stc
 retf
verify_good:
 clc
 retf
checksums:
.include "diag_crc.inc"

.section .diag_table,"ax",@progbits
messages:
 .word msg1,msg1,msg2,msg3,msg4,msg5,msg6,msg7,msg8
 .word err1,err2,err3,err4,err5,err6
.section .diag_text1,"ax",@progbits
msg1: .asciz "D72 D1: SCSI SCAN <F4 CANCEL>"
msg2: .asciz "D72 D2: SCSI RETURN / AUTOLOAD"
msg3: .asciz "D72 D3: APP ENTRY"
.section .diag_text2,"ax",@progbits
msg4: .asciz "D72 D4: COPY/CHECK RAM"
msg5: .asciz "D72 D5: RAM CHECK OK"
msg6: .asciz "D72 D6: DISPATCHER"
msg7: .asciz "D72 D7: MAIN ENTRY"
.section .diag_errors1,"ax",@progbits
err1: .asciz "D72 E1: CORE CRC"
err2: .asciz "D72 E2: FX CRC"
err3: .asciz "D72 E3: WORKFLOW CRC"
msg8: .asciz "D72 D8: COPY DONE / CRC"
.section .diag_errors2,"ax",@progbits
err4: .asciz "D72 E4: SAMPLE CRC"
err5: .asciz "D72 E5: DISPLAY CRC"
err6: .asciz "D72 E6: EDIT CRC"
