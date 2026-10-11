.intel_syntax noprefix
.code16
.section .text
.global _start
_start:
 cli
 cld
 mov ax, 0xf000
 mov ds, ax

 mov dx, 0xe2
 xor al, al
 out dx, al
 mov dx, 0xe0
 out dx, al

 mov dx, 0xe2
 mov al, 1
 out dx, al
 mov dx, 0xe0
 mov al, 0x75
 out dx, al

 mov dx, 0xe2
 mov al, 2
 out dx, al
 mov dx, 0xe0
 mov al, 39
 out dx, al

 mov dx, 0xe2
 mov al, 3
 out dx, al
 mov dx, 0xe0
 mov al, 31
 out dx, al

 mov dx, 0xe2
 mov al, 8
 out dx, al
 mov dx, 0xe0
 xor al, al
 out dx, al
 mov dx, 0xe2
 mov al, 9
 out dx, al
 mov dx, 0xe0
 xor al, al
 out dx, al

 mov dx, 0xe2
 mov al, 10
 out dx, al
 mov dx, 0xe0
 xor al, al
 out dx, al
 mov dx, 0xe2
 mov al, 11
 out dx, al
 mov dx, 0xe0
 xor al, al
 out dx, al

 mov dx, 0xe2
 mov al, 12
 out dx, al
 mov dx, 0xe0
 mov si, OFFSET FLAT:framebuffer
 mov cx, 2560
 rep outsb

 mov dx, 0xe2
 xor al, al
 out dx, al
 mov dx, 0xe0
 mov al, 0x32
 out dx, al
.halt:
 jmp .halt
framebuffer:
.incbin "lcd_controller_bytes.bin"
.org 0xfff0,0xff
.byte 0xea
.word 0x0000
.word 0xf000
.org 0x10000,0xff
