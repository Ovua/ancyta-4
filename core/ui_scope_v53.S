        .code16
        .section .entry,"ax"
        .global _start
_start:
        .byte 0xE9
        .word e_show - (. + 2)
        .byte 0xE9
        .word e_idle - (. + 2)
        .byte 0xE9
        .word e_close - (. + 2)
        .byte 0xE9
        .word e_scope - (. + 2)
        .byte 0xE9
        .word e_ret - (. + 2)
        .byte 0xE9
        .word e_ret - (. + 2)
        .byte 0xE9
        .word e_owner - (. + 2)
        .byte 0xE9
        .word e_punch - (. + 2)
        .byte 0xE9
        .word e_complete - (. + 2)
        .byte 0xE9
        .word e_retry - (. + 2)
        .byte 0xE9
        .word e_step - (. + 2)

        .text
c_entry:
        pushfw
        pushaw
        pushw   %ds
        pushw   %es
        movw    %cs, %ax
        movw    %ax, %ds
        cld
        call    *%bx
        popw    %es
        popw    %ds
        popaw
        popfw
        lret

e_show: pushw   %bx
        movw    $scope_show, %bx
        jmp     c_call
e_idle: pushw   %bx
        movw    $scope_idle, %bx
        jmp     c_call
e_close:
        pushw   %bx
        movw    $scope_close, %bx
        jmp     c_call
e_complete:
        pushw   %bx
        movw    $scope_live_complete, %bx
        jmp     c_call
e_retry:
        pushw   %bx
        movw    $scope_live_retry, %bx
c_call: pushfw
        pushaw
        pushw   %ds
        pushw   %es
        movw    %cs, %ax
        movw    %ax, %ds
        cld
        call    *%bx
        popw    %es
        popw    %ds
        popaw
        popfw
        popw    %bx
        lret

e_scope:
        pushw   %ax
        pushw   %bx
        movb    0xA7AF, %bl
        ljmp    $0xDCA2, $0x03E8
e_ret:  lret
e_punch:
        ljmp    $0x7000, $0x29C3
e_step: ljmp    $0x7000, $0x29C6

e_owner:
        pushw   %bx
        pushw   %cx
        pushw   %dx
        pushw   %si
        pushw   %di
        pushw   %ds
        pushw   %es
        movw    %cs, %ax
        movw    %ax, %ds
        cld
        pushw   %bx
        call    scope_owner_epoch
        addw    $2, %sp
        popw    %es
        popw    %ds
        popw    %di
        popw    %si
        popw    %dx
        popw    %cx
        popw    %bx
        lret

os_enter:
        popw    %ax
        pushw   %bx
        pushw   %cx
        pushw   %dx
        pushw   %si
        pushw   %di
        pushw   %ds
        pushw   %es
        pushw   %ax
        movw    $0x8010, %ax
        movw    %ax, %ds
        ret
os_leave:
        popw    %ax
        popw    %es
        popw    %ds
        popw    %di
        popw    %si
        popw    %dx
        popw    %cx
        popw    %bx
        popw    %bp
        ret

        .global os_draw_at
os_draw_at:
        pushw   %bp
        movw    %sp, %bp
        call    os_enter
        pushw   6(%bp)
        pushw   4(%bp)
        lcall   $0xB1B1, $0x0026
        addw    $4, %sp
        pushw   %cs
        pushw   8(%bp)
        lcall   $0xB1B1, $0x005B
        addw    $4, %sp
        call    os_leave

        .global os_draw_solo
os_draw_solo:
        pushw   %bp
        movw    %sp, %bp
        call    os_enter
        lcall   $0xC303, $0x10A3
        call    os_leave

        .global os_draw_counter
os_draw_counter:
        pushw   %bp
        movw    %sp, %bp
        call    os_enter
        lcall   $0x7000, $0x29C9
        call    os_leave

        .global os_live_register
os_live_register:
        pushw   %bp
        movw    %sp, %bp
        call    os_enter
        lcall   $0x06DF, $0x0140
        call    os_leave

        .global os_cursor_save
os_cursor_save:
        pushw   %bp
        movw    %sp, %bp
        call    os_enter
        pushw   %cs
        pushw   $cur_col
        pushw   %cs
        pushw   $cur_row
        lcall   $0xB1B1, $0x0081
        addw    $8, %sp
        call    os_leave

        .global os_cursor_restore
os_cursor_restore:
        pushw   %bp
        movw    %sp, %bp
        call    os_enter
        xorw    %ax, %ax
        movb    %cs:cur_col, %al
        pushw   %ax
        movb    %cs:cur_row, %al
        pushw   %ax
        lcall   $0xB1B1, $0x0026
        addw    $4, %sp
        call    os_leave

        .data
cur_row: .byte 0
cur_col: .byte 0
