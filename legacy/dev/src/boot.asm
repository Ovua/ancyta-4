bits 16
cpu 186
org 0x000e

    push bp
    mov bp,sp
    push cs
    push domain
    call 0xb509:0x2289
    add sp,4
    push byte 15
    push byte 3
    call 0xb1b1:0x0026
    add sp,4
    push cs
    push version
    call 0xb1b1:0x005b
    add sp,4
    call 0xb77c:0x20c5
    push byte 50
    call 0xb060:0x0000
    add sp,2
    pop bp
    retf
domain db 'rnklabs.com',0
version db 'ANCYTA 4.0',0
