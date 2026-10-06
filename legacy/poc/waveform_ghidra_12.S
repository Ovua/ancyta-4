.intel_syntax noprefix
.code16
.section .text
.global waveform_view

.equ GFX_BASE,      0x1000
.equ DMA_BUF,       0xE75E

.equ L_CALLER_BP,   -0x02
.equ L_REC_OFF,     -0x04
.equ L_REC_SEG,     -0x06
.equ L_SOUND_ID,    -0x08
.equ L_LEN_LO,      -0x0A
.equ L_LEN_HI,      -0x0C
.equ L_SRC_LO,      -0x0E
.equ L_SRC_HI,      -0x10
.equ L_STEP_LO,     -0x12
.equ L_STEP_HI,     -0x14
.equ L_COUNT,       -0x16
.equ L_START_LO,    -0x18
.equ L_START_HI,    -0x1A
.equ L_END_LO,      -0x1C
.equ L_END_HI,      -0x1E
.equ L_MIN,         -0x20
.equ L_MAX,         -0x22
.equ L_START_X,     -0x24
.equ L_END_X,       -0x26
.equ L_COLS,        -0x28
.equ L_SELECT,      -0x2A

waveform_view:
    push bp
    mov  bp, sp
    sub  sp, 0x2a
    push ax
    push bx
    push cx
    push dx
    push si
    push di
    push es

    mov  si, word ptr ss:[bp]
    mov  word ptr ss:[bp+L_CALLER_BP], si

    mov  ax, word ptr ss:[si-0x3c]
    mov  word ptr ss:[bp+L_REC_OFF], ax
    mov  ax, word ptr ss:[si-0x3a]
    mov  word ptr ss:[bp+L_REC_SEG], ax

    xor  ax, ax
    mov  al, byte ptr ss:[si-0x02]
    mov  dx, si
    sub  dx, 0x00bc
    add  dx, ax
    mov  bx, dx
    xor  ax, ax
    mov  al, byte ptr ss:[bx]
    mov  word ptr ss:[bp+L_SOUND_ID], ax

    mov  bx, word ptr ss:[bp+L_REC_OFF]
    mov  ax, word ptr ss:[bp+L_REC_SEG]
    mov  es, ax

    mov  ax, word ptr es:[bx+0x1c]
    mov  word ptr ss:[bp+L_LEN_LO], ax
    mov  ax, word ptr es:[bx+0x1e]
    mov  word ptr ss:[bp+L_LEN_HI], ax

    mov  ax, word ptr es:[bx+0x20]
    mov  word ptr ss:[bp+L_SRC_LO], ax
    mov  ax, word ptr es:[bx+0x22]
    mov  word ptr ss:[bp+L_SRC_HI], ax

    mov  ax, word ptr es:[bx+0x14]
    mov  word ptr ss:[bp+L_START_LO], ax
    mov  ax, word ptr es:[bx+0x16]
    mov  word ptr ss:[bp+L_START_HI], ax

    mov  ax, word ptr es:[bx+0x18]
    mov  word ptr ss:[bp+L_END_LO], ax
    mov  ax, word ptr es:[bx+0x1a]
    mov  word ptr ss:[bp+L_END_HI], ax

    mov  bx, 240
    xor  dx, dx
    mov  ax, word ptr ss:[bp+L_LEN_HI]
    div  bx
    mov  word ptr ss:[bp+L_STEP_HI], ax
    mov  ax, word ptr ss:[bp+L_LEN_LO]
    div  bx
    mov  word ptr ss:[bp+L_STEP_LO], ax

    mov  ax, word ptr ss:[bp+L_STEP_LO]
    or   ax, word ptr ss:[bp+L_STEP_HI]
    jnz  step_ok
    mov  word ptr ss:[bp+L_STEP_LO], 1
    mov  word ptr ss:[bp+L_STEP_HI], 0
step_ok:

    mov  word ptr ss:[bp+L_COLS], 240
    cmp  word ptr ss:[bp+L_LEN_HI], 0
    jne  cols_ok
    mov  ax, word ptr ss:[bp+L_LEN_LO]
    cmp  ax, 240
    jae  cols_ok
    mov  word ptr ss:[bp+L_COLS], ax
cols_ok:

    cmp  word ptr ss:[bp+L_STEP_HI], 0
    jne  dma_cap
    mov  ax, word ptr ss:[bp+L_STEP_LO]
    cmp  ax, 800
    ja   dma_cap
    mov  word ptr ss:[bp+L_COUNT], ax
    jmp  dma_count_ok
dma_cap:
    mov  word ptr ss:[bp+L_COUNT], 800
dma_count_ok:

    mov  word ptr ss:[bp+L_START_X], 0
    mov  word ptr ss:[bp+L_END_X], 239
    cmp  word ptr ss:[bp+L_STEP_HI], 0
    jne  marker_done
    mov  bx, word ptr ss:[bp+L_STEP_LO]
    or   bx, bx
    jz   marker_done

    mov  dx, word ptr ss:[bp+L_START_HI]
    mov  ax, word ptr ss:[bp+L_START_LO]
    div  bx
    cmp  ax, 239
    jbe  start_x_ok
    mov  ax, 239
start_x_ok:
    mov  word ptr ss:[bp+L_START_X], ax

    mov  dx, word ptr ss:[bp+L_END_HI]
    mov  ax, word ptr ss:[bp+L_END_LO]
    div  bx
    cmp  ax, 239
    jbe  end_x_ok
    mov  ax, 239
end_x_ok:
    mov  word ptr ss:[bp+L_END_X], ax
marker_done:

    mov  word ptr ss:[bp+L_SELECT], 0

    mov  ax, 0x0012
    call lcd_write
    mov  ax, 0x0107
    call lcd_write
    mov  ax, 0x021d
    call lcd_write
    mov  ax, 0x031f
    call lcd_write

    mov  ax, 0x0800
    call lcd_write
    mov  ax, 0x0910
    call lcd_write

    mov  ax, GFX_BASE
    call lcd_cursor
    mov  cx, 1920
clear_gfx:
    mov  ax, 0x0c00
    call lcd_write
    loop clear_gfx

    mov  bx, word ptr ss:[bp+L_REC_OFF]
    mov  ax, word ptr ss:[bp+L_REC_SEG]
    mov  es, ax
    xor  di, di
name_loop:
    cmp  di, 16
    jae  name_done
    mov  al, byte ptr es:[bx+di]
    push bx
    mov  bx, di
    mov  dx, bx
    shl  bx, 1
    shl  bx, 1
    add  bx, dx
    add  bx, di
    mov  dx, 1
    call draw_char
    pop  bx
    inc  di
    jmp  name_loop
name_done:

    xor  bx, bx
axis_pixels:
    cmp  bx, 240
    jae  axis_done
    mov  dx, 30
    call lcd_set_pixel
    inc  bx
    jmp  axis_pixels
axis_done:

    xor  di, di
wave_col:
    cmp  di, word ptr ss:[bp+L_COLS]
    jae  wave_done

    push 1
    push 0
    push word ptr ss:[bp+L_COUNT]
    push word ptr ss:[bp+L_SRC_HI]
    push word ptr ss:[bp+L_SRC_LO]
    push ds
    push DMA_BUF
    .byte 0x9a
    .word 0x000c
    .word 0xcf92
    add  sp, 14

    mov  word ptr ss:[bp+L_MIN], 127
    mov  word ptr ss:[bp+L_MAX], -128
    mov  si, DMA_BUF
    mov  cx, word ptr ss:[bp+L_COUNT]

scan:
    mov  ax, word ptr ds:[si]
    mov  al, ah
    cbw
    cmp  ax, word ptr ss:[bp+L_MIN]
    jge  min_ok
    mov  word ptr ss:[bp+L_MIN], ax
min_ok:
    cmp  ax, word ptr ss:[bp+L_MAX]
    jle  max_ok
    mov  word ptr ss:[bp+L_MAX], ax
max_ok:
    add  si, 2
    loop scan

    mov  ax, word ptr ss:[bp+L_MAX]
    sar  ax, 1
    sar  ax, 1
    sar  ax, 1
    mov  si, 30
    sub  si, ax
    cmp  si, 14
    jge  top_lo_ok
    mov  si, 14
top_lo_ok:
    cmp  si, 46
    jle  top_ok
    mov  si, 46
top_ok:

    mov  ax, word ptr ss:[bp+L_MIN]
    sar  ax, 1
    sar  ax, 1
    sar  ax, 1
    mov  dx, 30
    sub  dx, ax
    cmp  dx, 14
    jge  bot_lo_ok
    mov  dx, 14
bot_lo_ok:
    cmp  dx, 46
    jle  bot_ok
    mov  dx, 46
bot_ok:
    cmp  si, dx
    jle  vertical_ready
    xchg si, dx
vertical_ready:
    mov  cx, dx
vertical:
    mov  bx, di
    mov  dx, si
    call lcd_set_pixel
    cmp  si, cx
    je   vertical_done
    inc  si
    jmp  vertical
vertical_done:

    mov  ax, word ptr ss:[bp+L_STEP_LO]
    add  word ptr ss:[bp+L_SRC_LO], ax
    mov  ax, word ptr ss:[bp+L_STEP_HI]
    adc  word ptr ss:[bp+L_SRC_HI], ax

    inc  di
    jmp  wave_col

wave_done:
    mov  bx, word ptr ss:[bp+L_START_X]
    call draw_marker
    mov  bx, word ptr ss:[bp+L_END_X]
    call draw_marker

    mov  si, offset str_pitch
    mov  bx, 6
    mov  dx, 48
    call draw_string_cs

    mov  si, offset str_filter
    mov  bx, 150
    mov  dx, 48
    call draw_string_cs

    mov  si, offset str_start
    mov  bx, 0
    mov  dx, 57
    call draw_string_cs

    mov  si, offset str_end
    mov  bx, 60
    mov  dx, 57
    call draw_string_cs

    mov  si, offset str_back
    mov  bx, 120
    mov  dx, 57
    call draw_string_cs

    mov  si, offset str_play
    mov  bx, 186
    mov  dx, 57
    call draw_string_cs

    mov  ax, 0x0032
    call lcd_write

input_loop:

    push 0x44
    .byte 0x9a
    .word 0x035d
    .word 0xb060
    add  sp, 2
    or   ax, ax
    jz   input_loop

    cmp  ax, 0x75
    je   exit_view
    cmp  ax, 0x7a
    je   preview_toggle
    cmp  ax, 0x78
    je   select_start
    cmp  ax, 0x79
    je   select_end
    jmp  input_loop

select_start:
    mov  word ptr ss:[bp+L_SELECT], 0
    jmp  input_loop

select_end:
    mov  word ptr ss:[bp+L_SELECT], 1
    jmp  input_loop

preview_toggle:
    .byte 0x9a
    .word 0x0d75
    .word 0xcfc6
    or   ax, ax
    jz   preview_start

    .byte 0x9a
    .word 0x0d93
    .word 0xcfc6
    jmp  input_loop

preview_start:
    push word ptr ss:[bp+L_SOUND_ID]
    .byte 0x9a
    .word 0x0ce9
    .word 0xcfc6
    add  sp, 2
    jmp  input_loop

exit_view:

    .byte 0x9a
    .word 0x0d93
    .word 0xcfc6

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

    pop  es
    pop  di
    pop  si
    pop  dx
    pop  cx
    pop  bx
    pop  ax
    mov  sp, bp
    pop  bp
    retf

draw_marker:
    push bx
    push dx
    mov  dx, 12
marker_loop:
    call lcd_set_pixel
    add  dx, 2
    cmp  dx, 48
    jb   marker_loop
    pop  dx
    pop  bx
    ret

draw_string_cs:
    push ax
    push bx
    push dx
    push si
    push di
    mov  di, bx
str_loop:
    mov  al, byte ptr cs:[si]
    or   al, al
    jz   str_done
    mov  bx, di
    call draw_char
    add  di, 6
    inc  si
    jmp  str_loop
str_done:
    pop  di
    pop  si
    pop  dx
    pop  bx
    pop  ax
    ret

draw_char:
    push bp
    mov  bp, sp
    sub  sp, 4
    mov  word ptr ss:[bp-2], bx
    mov  word ptr ss:[bp-4], dx
    push ax
    push bx
    push cx
    push dx
    push si
    push di

    xor  ah, ah
    cmp  al, ' '
    je   char_index
    cmp  al, '-'
    je   char_dash
    cmp  al, '.'
    je   char_dot
    cmp  al, '0'
    jb   char_space
    cmp  al, '9'
    jbe  char_digit
    cmp  al, 'A'
    jb   char_space
    cmp  al, 'Z'
    ja   char_space
    sub  al, 'A'
    add  al, 13
    jmp  char_index
char_digit:
    sub  al, '0'
    add  al, 3
    jmp  char_index
char_dash:
    mov  al, 1
    jmp  char_index
char_dot:
    mov  al, 2
    jmp  char_index
char_space:
    xor  al, al
char_index:
    xor  ah, ah
    mov  si, ax
    mov  di, ax
    shl  si, 1
    shl  si, 1
    add  si, di
    add  si, offset font_table
    xor  di, di

char_col:
    cmp  di, 5
    jae  char_done
    mov  bx, si
    add  bx, di
    mov  al, byte ptr cs:[bx]
    xor  cx, cx
char_row:
    cmp  cx, 7
    jae  next_col
    mov  ah, 1
    shl  ah, cl
    test al, ah
    jz   next_row
    mov  bx, word ptr ss:[bp-2]
    add  bx, di
    mov  dx, word ptr ss:[bp-4]
    add  dx, cx
    call lcd_set_pixel
next_row:
    inc  cx
    jmp  char_row
next_col:
    inc  di
    jmp  char_col

char_done:
    pop  di
    pop  si
    pop  dx
    pop  cx
    pop  bx
    pop  ax
    mov  sp, bp
    pop  bp
    ret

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
    push di

    mov  si, bx
    and  si, 7
    mov  cl, 1
    shr  bx, cl
    shr  bx, cl
    shr  bx, cl
    mov  di, bx

    mov  ax, dx
    mov  cx, 30
    mul  cx
    add  ax, di
    add  ax, GFX_BASE
    call lcd_cursor

    mov  ax, si
    mov  ah, 0x0f
    call lcd_write

    pop  di
    pop  si
    pop  dx
    pop  cx
    pop  bx
    pop  ax
    ret

str_pitch:  .ascii "PITCH\0"
str_filter: .ascii "FILTER\0"
str_start:  .ascii "START\0"
str_end:    .ascii "END\0"
str_back:   .ascii "BACK\0"
str_play:   .ascii "PLAY\0"

font_table:
    .byte 0x00,0x00,0x00,0x00,0x00,0x08,0x08,0x08,0x08,0x08,0x00,0x60,0x60,0x00,0x00,0x3e,0x51,0x49,0x45,0x3e
    .byte 0x00,0x42,0x7f,0x40,0x00,0x42,0x61,0x51,0x49,0x46,0x21,0x41,0x45,0x4b,0x31,0x18,0x14,0x12,0x7f,0x10
    .byte 0x27,0x45,0x45,0x45,0x39,0x3c,0x4a,0x49,0x49,0x30,0x01,0x71,0x09,0x05,0x03,0x36,0x49,0x49,0x49,0x36
    .byte 0x06,0x49,0x49,0x29,0x1e,0x7e,0x11,0x11,0x11,0x7e,0x7f,0x49,0x49,0x49,0x36,0x3e,0x41,0x41,0x41,0x22
    .byte 0x7f,0x41,0x41,0x22,0x1c,0x7f,0x49,0x49,0x49,0x41,0x7f,0x09,0x09,0x09,0x01,0x3e,0x41,0x49,0x49,0x7a
    .byte 0x7f,0x08,0x08,0x08,0x7f,0x00,0x41,0x7f,0x41,0x00,0x20,0x40,0x41,0x3f,0x01,0x7f,0x08,0x14,0x22,0x41
    .byte 0x7f,0x40,0x40,0x40,0x40,0x7f,0x02,0x0c,0x02,0x7f,0x7f,0x04,0x08,0x10,0x7f,0x3e,0x41,0x41,0x41,0x3e
    .byte 0x7f,0x09,0x09,0x09,0x06,0x3e,0x41,0x51,0x21,0x5e,0x7f,0x09,0x19,0x29,0x46,0x46,0x49,0x49,0x49,0x31
    .byte 0x01,0x01,0x7f,0x01,0x01,0x3f,0x40,0x40,0x40,0x3f,0x1f,0x20,0x40,0x20,0x1f,0x3f,0x40,0x38,0x40,0x3f
    .byte 0x63,0x14,0x08,0x14,0x63,0x07,0x08,0x70,0x08,0x07,0x61,0x51,0x49,0x45,0x43
