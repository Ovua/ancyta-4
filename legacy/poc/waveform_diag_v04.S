.intel_syntax noprefix
.code16
.section .text
.global _start

.equ IDS_OFF,      -0x84
.equ NAMES_OFF,    -0x288
.equ TMP_OFF,      -0x28A
.equ LEN_LO,       -0x28C
.equ LEN_HI,       -0x28E
.equ SRC_LO,       -0x290
.equ SRC_HI,       -0x292
.equ STEP_LO,      -0x294
.equ STEP_HI,      -0x296
.equ EVT_OFF,      -0x298
.equ PROBE_LO,     -0x29A
.equ PROBE_HI,     -0x29C
.equ SUBSTEP_LO,   -0x29E
.equ SUBSTEP_HI,   -0x2A0
.equ MIN_SAMP,     -0x2A2
.equ MAX_SAMP,     -0x2A4

_start:
    push bp
    mov  bp, sp
    sub  sp, 0x2A4
    push bx
    push cx
    push dx
    push si
    push di
    push es

    push 0
    push ss
    lea  ax, [bp+NAMES_OFF]
    push ax
    push ss
    lea  ax, [bp+IDS_OFF]
    push ax
    .byte 0x9a
    .word 0x27f2
    .word 0xb99a
    add  sp, 10
    mov  si, ax
    cmp  si, 0xffff
    je   no_sound
    or   si, si
    jz   no_sound

    xor  ax, ax
    mov  al, byte ptr ds:[0xe40a]
    cmp  ax, si
    jb   sel_ok
    xor  ax, ax
sel_ok:
    lea  bx, [bp+IDS_OFF]
    add  bx, ax
    mov  al, byte ptr ss:[bx]
    xor  ah, ah
    mov  cx, 0x24
    imul cx
    mov  bx, ax
    mov  ax, 0xa2ae
    mov  es, ax

    mov  ax, word ptr es:[bx+0x481c]
    mov  word ptr ss:[bp+LEN_LO], ax
    mov  ax, word ptr es:[bx+0x481e]
    mov  word ptr ss:[bp+LEN_HI], ax
    mov  ax, word ptr es:[bx+0x4820]
    mov  word ptr ss:[bp+SRC_LO], ax
    mov  ax, word ptr es:[bx+0x4822]
    mov  word ptr ss:[bp+SRC_HI], ax

    mov  word ptr ss:[bp+LEN_LO], 0xB110
    mov  word ptr ss:[bp+LEN_HI], 0x0002
    mov  word ptr ss:[bp+SRC_LO], 0x0FA0
    mov  word ptr ss:[bp+SRC_HI], 0x0002

    push 0
    push 240
    push word ptr ss:[bp+LEN_HI]
    push word ptr ss:[bp+LEN_LO]
    .byte 0x9a
    .word 0x20fa
    .word 0xf800
    mov  word ptr ss:[bp+STEP_LO], ax
    mov  word ptr ss:[bp+STEP_HI], dx

    and  word ptr ss:[bp+STEP_LO], 0xfffe
    mov  ax, word ptr ss:[bp+STEP_LO]
    or   ax, word ptr ss:[bp+STEP_HI]
    jnz  have_step
    mov  word ptr ss:[bp+STEP_LO], 2
    mov  word ptr ss:[bp+STEP_HI], 0
have_step:

    mov  ax, word ptr ss:[bp+STEP_LO]
    mov  dx, word ptr ss:[bp+STEP_HI]
    mov  cx, 4
subshift:
    shr  dx, 1
    rcr  ax, 1
    loop subshift
    and  ax, 0xfffe
    mov  bx, ax
    or   bx, dx
    jnz  have_substep
    mov  ax, 2
    xor  dx, dx
have_substep:
    mov  word ptr ss:[bp+SUBSTEP_LO], ax
    mov  word ptr ss:[bp+SUBSTEP_HI], dx
    jmp  enter_graphics

no_sound:
    mov  word ptr ss:[bp+LEN_LO], 0
    mov  word ptr ss:[bp+LEN_HI], 0

enter_graphics:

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

    mov  ax, word ptr ss:[bp+LEN_LO]
    or   ax, word ptr ss:[bp+LEN_HI]
    jz   wait_key

    xor  di, di
wave_loop:

    mov  ax, word ptr ss:[bp+SRC_LO]
    mov  word ptr ss:[bp+PROBE_LO], ax
    mov  ax, word ptr ss:[bp+SRC_HI]
    mov  word ptr ss:[bp+PROBE_HI], ax

    mov  word ptr ss:[bp+MIN_SAMP], 127
    mov  word ptr ss:[bp+MAX_SAMP], -128
    mov  cx, 16

probe_loop:

    push cx
    push 1
    push 0
    push 2
    push word ptr ss:[bp+PROBE_HI]
    push word ptr ss:[bp+PROBE_LO]
    push ss
    lea  ax, [bp+TMP_OFF]
    push ax
    .byte 0x9a
    .word 0x000c
    .word 0xcf92
    add  sp, 14
    pop  cx

    mov  ax, word ptr ss:[bp+TMP_OFF]
    mov  al, ah
    cbw

    cmp  ax, word ptr ss:[bp+MIN_SAMP]
    jge  not_new_min
    mov  word ptr ss:[bp+MIN_SAMP], ax
not_new_min:
    cmp  ax, word ptr ss:[bp+MAX_SAMP]
    jle  not_new_max
    mov  word ptr ss:[bp+MAX_SAMP], ax
not_new_max:

    mov  ax, word ptr ss:[bp+SUBSTEP_LO]
    add  word ptr ss:[bp+PROBE_LO], ax
    mov  ax, word ptr ss:[bp+SUBSTEP_HI]
    adc  word ptr ss:[bp+PROBE_HI], ax

    loop probe_loop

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

    mov  ax, word ptr ss:[bp+STEP_LO]
    add  word ptr ss:[bp+SRC_LO], ax
    mov  ax, word ptr ss:[bp+STEP_HI]
    adc  word ptr ss:[bp+SRC_HI], ax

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
