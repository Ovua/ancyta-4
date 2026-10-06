.intel_syntax noprefix
.code16
.section .text
.global _start

.equ SRC_LO,       -0x10
.equ SRC_HI,       -0x12
.equ MIN_SAMP,     -0x14
.equ MAX_SAMP,     -0x16
.equ EVT_OFF,      -0x18

.equ DMA_BUF,       0xE75E
.equ DMA_COUNT,     0x016F

_start:
    push bp
    mov  bp, sp
    sub  sp, 0x18
    push bx
    push cx
    push dx
    push si
    push di
    push es

    mov  word ptr ss:[bp+SRC_LO], 0x07D0
    mov  word ptr ss:[bp+SRC_HI], 0x0001

    mov  ax, 0x0032
    call lcd_write
    mov  ax, 0x0107
    call lcd_write
    mov  ax, 0x021d
    call lcd_write
    mov  ax, 0x033f
    call lcd_write
    mov  ax, 0x0800
    call lcd_write
    mov  ax, 0x0900
    call lcd_write

    xor  ax, ax
    call lcd_cursor
    mov  cx, 1920
clear_gfx:
    mov  ax, 0x0c00
    call lcd_write
    loop clear_gfx

    mov  ax, 930
    call lcd_cursor
    mov  cx, 30
axis_loop:
    mov  ax, 0x0cff
    call lcd_write
    loop axis_loop

    xor  di, di

wave_loop:

    push 1
    push 0
    push DMA_COUNT
    push word ptr ss:[bp+SRC_HI]
    push word ptr ss:[bp+SRC_LO]
    push ds
    push DMA_BUF
    .byte 0x9a
    .word 0x000c
    .word 0xcf92
    add  sp, 14

    mov  word ptr ss:[bp+MIN_SAMP], 127
    mov  word ptr ss:[bp+MAX_SAMP], -128
    mov  si, DMA_BUF
    mov  cx, DMA_COUNT

scan_bucket:
    mov  ax, word ptr ds:[si]
    mov  al, ah
    cbw

    cmp  ax, word ptr ss:[bp+MIN_SAMP]
    jge  min_ok
    mov  word ptr ss:[bp+MIN_SAMP], ax
min_ok:
    cmp  ax, word ptr ss:[bp+MAX_SAMP]
    jle  max_ok
    mov  word ptr ss:[bp+MAX_SAMP], ax
max_ok:
    add  si, 2
    loop scan_bucket

    mov  ax, word ptr ss:[bp+MAX_SAMP]
    sar  ax, 1
    sar  ax, 1
    mov  si, 31
    sub  si, ax
    cmp  si, 0
    jge  top_nonneg
    xor  si, si
top_nonneg:
    cmp  si, 63
    jle  top_ok
    mov  si, 63
top_ok:

    mov  ax, word ptr ss:[bp+MIN_SAMP]
    sar  ax, 1
    sar  ax, 1
    mov  dx, 31
    sub  dx, ax
    cmp  dx, 0
    jge  bot_nonneg
    xor  dx, dx
bot_nonneg:
    cmp  dx, 63
    jle  bot_ok
    mov  dx, 63
bot_ok:

    cmp  si, dx
    jle  vertical_ready
    xchg si, dx
vertical_ready:
    mov  cx, dx

vertical_loop:
    mov  dx, si
    mov  bx, di
    call lcd_set_pixel
    cmp  si, cx
    je   column_done
    inc  si
    jmp  vertical_loop

column_done:

    add  word ptr ss:[bp+SRC_LO], DMA_COUNT
    adc  word ptr ss:[bp+SRC_HI], 0

    inc  di
    cmp  di, 240
    jb   wave_loop

wait_key:
    push 2
    .byte 0x9a
    .word 0x035d
    .word 0xb060
    add  sp, 2
    or   ax, ax
    jz   wait_key
    mov  word ptr ss:[bp+EVT_OFF], ax

    mov  ax, 0x003c
    call lcd_write
    mov  ax, 0x0175
    call lcd_write
    mov  ax, 0x0227
    call lcd_write
    mov  ax, 0x033f
    call lcd_write
    mov  ax, 0x0407
    call lcd_write
    mov  ax, 0x0800
    call lcd_write
    mov  ax, 0x0900
    call lcd_write

    .byte 0x9a
    .word 0x0002
    .word 0xb1b1

    mov  ax, word ptr ss:[bp+EVT_OFF]
    pop  es
    pop  di
    pop  si
    pop  dx
    pop  cx
    pop  bx
    mov  sp, bp
    pop  bp
    retf

lcd_write:
    push ax
lcd_busy:
    in   al, 0xe2
    and  al, 0x80
    jnz  lcd_busy
    pop  ax
    push ax
    mov  al, ah
    out  0xe2, al
    nop
    nop
    nop
    nop
    pop  ax
    out  0xe0, al
    nop
    nop
    ret

lcd_cursor:
    push bx
    mov  bx, ax
    mov  al, bl
    mov  ah, 0x0a
    call lcd_write
    mov  al, bh
    mov  ah, 0x0b
    call lcd_write
    pop  bx
    ret

lcd_set_pixel:
    push ax
    push bx
    push cx
    push dx
    push si

    mov  si, bx
    and  si, 7
    mov  cl, 1
    shr  bx, cl
    shr  bx, cl
    shr  bx, cl

    mov  ax, dx
    mov  cx, 30
    mul  cx
    add  ax, bx
    call lcd_cursor

    mov  ax, si
    mov  ah, 0x0f
    call lcd_write

    pop  si
    pop  dx
    pop  cx
    pop  bx
    pop  ax
    ret
