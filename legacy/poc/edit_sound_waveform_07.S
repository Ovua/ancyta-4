.intel_syntax noprefix
.code16
.section .text
.global compression_stub
.global edit_waveform

compression_stub:
    xor ax, ax
    retf

edit_waveform:
    push bp
    mov  bp, sp
    sub  sp, 0x20
    push bx
    push cx
    push dx
    push si
    push di
    push es

    les  bx, dword ptr ds:[0xf83c]

    mov  ax, word ptr es:[bx+0x1c]
    mov  word ptr ss:[bp-0x02], ax
    mov  ax, word ptr es:[bx+0x1e]
    mov  word ptr ss:[bp-0x04], ax

    mov  ax, word ptr es:[bx+0x20]
    mov  word ptr ss:[bp-0x06], ax
    mov  ax, word ptr es:[bx+0x22]
    mov  word ptr ss:[bp-0x08], ax

    mov  ax, word ptr es:[bx+0x14]
    mov  word ptr ss:[bp-0x10], ax
    mov  ax, word ptr es:[bx+0x16]
    mov  word ptr ss:[bp-0x12], ax

    mov  ax, word ptr es:[bx+0x18]
    mov  word ptr ss:[bp-0x14], ax
    mov  ax, word ptr es:[bx+0x1a]
    mov  word ptr ss:[bp-0x16], ax

    mov  bx, 240
    xor  dx, dx
    mov  ax, word ptr ss:[bp-0x04]
    div  bx
    mov  word ptr ss:[bp-0x0c], ax
    mov  ax, word ptr ss:[bp-0x02]
    div  bx
    mov  word ptr ss:[bp-0x0a], ax

    mov  ax, word ptr ss:[bp-0x0a]
    or   ax, word ptr ss:[bp-0x0c]
    jnz  step_ok
    mov  word ptr ss:[bp-0x0a], 1
    mov  word ptr ss:[bp-0x0c], 0
step_ok:

    mov  word ptr ss:[bp-0x20], 240
    cmp  word ptr ss:[bp-0x04], 0
    jne  columns_ok
    mov  ax, word ptr ss:[bp-0x02]
    cmp  ax, 240
    jae  columns_ok
    mov  word ptr ss:[bp-0x20], ax
columns_ok:

    cmp  word ptr ss:[bp-0x0c], 0
    jne  count_cap
    mov  ax, word ptr ss:[bp-0x0a]
    cmp  ax, 800
    ja   count_cap
    mov  word ptr ss:[bp-0x0e], ax
    jmp  count_ok
count_cap:
    mov  word ptr ss:[bp-0x0e], 800
count_ok:

    mov  word ptr ss:[bp-0x1c], 0
    mov  word ptr ss:[bp-0x1e], 239
    cmp  word ptr ss:[bp-0x0c], 0
    jne  markers_done
    mov  bx, word ptr ss:[bp-0x0a]
    or   bx, bx
    jz   markers_done

    mov  dx, word ptr ss:[bp-0x12]
    mov  ax, word ptr ss:[bp-0x10]
    div  bx
    cmp  ax, 239
    jbe  start_marker_ok
    mov  ax, 239
start_marker_ok:
    mov  word ptr ss:[bp-0x1c], ax

    mov  dx, word ptr ss:[bp-0x16]
    mov  ax, word ptr ss:[bp-0x14]
    div  bx
    cmp  ax, 239
    jbe  end_marker_ok
    mov  ax, 239
end_marker_ok:
    mov  word ptr ss:[bp-0x1e], ax
markers_done:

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
    mov  ax, 0x0900
    call lcd_write

    xor  ax, ax
    call lcd_cursor
    mov  cx, 1920
clear_loop:
    mov  ax, 0x0c00
    call lcd_write
    loop clear_loop

    les  bx, dword ptr ds:[0xf83c]
    xor  di, di
name_loop:
    cmp  di, 16
    jae  name_done
    mov  al, byte ptr es:[bx+di]

    push bx
    push dx
    mov  bx, di
    mov  dx, bx
    shl  bx, 1
    shl  bx, 1
    add  bx, dx
    add  bx, di
    mov  dx, 1
    call draw_char
    pop  dx
    pop  bx
    inc  di
    jmp  name_loop
name_done:

    mov  ax, 900
    call lcd_cursor
    mov  cx, 30
axis_loop:
    mov  ax, 0x0cff
    call lcd_write
    loop axis_loop

    xor  di, di

wave_col_loop:
    cmp  di, word ptr ss:[bp-0x20]
    jae  waveform_done

    push 1
    push 0
    push word ptr ss:[bp-0x0e]
    push word ptr ss:[bp-0x08]
    push word ptr ss:[bp-0x06]
    push ds
    push 0xe75e
    .byte 0x9a
    .word 0x000c
    .word 0xcf92
    add  sp, 14

    mov  word ptr ss:[bp-0x18], 127
    mov  word ptr ss:[bp-0x1a], -128
    mov  si, 0xe75e
    mov  cx, word ptr ss:[bp-0x0e]

scan_loop:
    mov  ax, word ptr ds:[si]
    mov  al, ah
    cbw

    cmp  ax, word ptr ss:[bp-0x18]
    jge  min_ok
    mov  word ptr ss:[bp-0x18], ax
min_ok:
    cmp  ax, word ptr ss:[bp-0x1a]
    jle  max_ok
    mov  word ptr ss:[bp-0x1a], ax
max_ok:
    add  si, 2
    loop scan_loop

    mov  ax, word ptr ss:[bp-0x1a]
    sar  ax, 1
    sar  ax, 1
    sar  ax, 1
    mov  si, 30
    sub  si, ax
    cmp  si, 14
    jge  top_low_ok
    mov  si, 14
top_low_ok:
    cmp  si, 46
    jle  top_ok
    mov  si, 46
top_ok:

    mov  ax, word ptr ss:[bp-0x18]
    sar  ax, 1
    sar  ax, 1
    sar  ax, 1
    mov  dx, 30
    sub  dx, ax
    cmp  dx, 14
    jge  bottom_low_ok
    mov  dx, 14
bottom_low_ok:
    cmp  dx, 46
    jle  bottom_ok
    mov  dx, 46
bottom_ok:

    cmp  si, dx
    jle  vertical_ready
    xchg si, dx
vertical_ready:
    mov  cx, dx
vertical_loop:
    mov  bx, di
    mov  dx, si
    call lcd_set_pixel
    cmp  si, cx
    je   vertical_done
    inc  si
    jmp  vertical_loop
vertical_done:

    mov  ax, word ptr ss:[bp-0x0a]
    add  word ptr ss:[bp-0x06], ax
    mov  ax, word ptr ss:[bp-0x0c]
    adc  word ptr ss:[bp-0x08], ax

    inc  di
    jmp  wave_col_loop

waveform_done:

    mov  bx, word ptr ss:[bp-0x1c]
    call draw_marker
    mov  bx, word ptr ss:[bp-0x1e]
    call draw_marker

    mov  si, offset str_start
    mov  bx, 0
    mov  dx, 56
    call draw_string_cs

    mov  si, offset str_end
    mov  bx, 42
    mov  dx, 56
    call draw_string_cs

    mov  si, offset str_play
    mov  bx, 78
    mov  dx, 56
    call draw_string_cs

    mov  si, offset str_pitch
    mov  bx, 120
    mov  dx, 56
    call draw_string_cs

    mov  si, offset str_filter
    mov  bx, 168
    mov  dx, 56
    call draw_string_cs

    mov  ax, 0x0032
    call lcd_write

event_loop:
    push 2
    .byte 0x9a
    .word 0x035d
    .word 0xb060
    add  sp, 2
    or   ax, ax
    jz   event_loop

    cmp  ax, 0x79
    jne  exit_waveform

    .byte 0x9a
    .word 0x0d75
    .word 0xcfc6
    or   ax, ax
    jz   play_sound

    .byte 0x9a
    .word 0x0d93
    .word 0xcfc6
    jmp  event_loop

play_sound:
    xor  ax, ax
    mov  al, byte ptr ds:[0x563d]
    push ax
    .byte 0x9a
    .word 0x0ce9
    .word 0xcfc6
    add  sp, 2
    jmp  event_loop

exit_waveform:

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

    .byte 0x9a
    .word 0x0002
    .word 0xb1b1

    mov  ax, 1

    pop  es
    pop  di
    pop  si
    pop  dx
    pop  cx
    pop  bx
    mov  sp, bp
    pop  bp
    retf

draw_marker:
    push ax
    push bx
    push dx
    mov  dx, 12
marker_loop:
    call lcd_set_pixel
    add  dx, 2
    cmp  dx, 50
    jb   marker_loop
    pop  dx
    pop  bx
    pop  ax
    ret

draw_string_cs:
    push ax
    push bx
    push cx
    push dx
    push si
    push di
    mov  di, bx
string_loop:
    mov  al, byte ptr cs:[si]
    or   al, al
    jz   string_done
    mov  bx, di
    call draw_char
    add  di, 6
    inc  si
    jmp  string_loop
string_done:
    pop  di
    pop  si
    pop  dx
    pop  cx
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
    je   char_index_ready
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
    jmp  char_index_ready
char_digit:
    sub  al, '0'
    add  al, 3
    jmp  char_index_ready
char_dash:
    mov  al, 1
    jmp  char_index_ready
char_dot:
    mov  al, 2
    jmp  char_index_ready
char_space:
    xor  al, al
char_index_ready:
    xor  ah, ah
    mov  si, ax
    mov  di, ax
    shl  si, 1
    shl  si, 1
    add  si, di
    add  si, offset font_table
    xor  di, di

char_col_loop:
    cmp  di, 5
    jae  char_done
    mov  bx, si
    add  bx, di
    mov  al, byte ptr cs:[bx]
    xor  cx, cx

char_row_loop:
    cmp  cx, 7
    jae  char_next_col
    mov  ah, 1
    shl  ah, cl
    test al, ah
    jz   char_row_next

    mov  bx, word ptr ss:[bp-2]
    add  bx, di
    mov  dx, word ptr ss:[bp-4]
    add  dx, cx
    call lcd_set_pixel

char_row_next:
    inc  cx
    jmp  char_row_loop

char_next_col:
    inc  di
    jmp  char_col_loop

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

    mov  ax, 29
    sub  ax, bx
    mov  di, ax

    mov  ax, dx
    mov  cx, 30
    mul  cx
    add  ax, di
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

str_start:  .ascii "START\0"
str_end:    .ascii "END\0"
str_play:   .ascii "PLAY\0"
str_pitch:  .ascii "PITCH\0"
str_filter: .ascii "FILTER\0"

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
