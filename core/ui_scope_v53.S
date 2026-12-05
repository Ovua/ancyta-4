        .code16
        .section .entry,"ax"
        .global _start
_start:
        .byte 0xE9
        .word eshow - (. + 2)
        .byte 0xE9
        .word eidle - (. + 2)
        .byte 0xE9
        .word eclose - (. + 2)
        .byte 0xE9
        .word escp - (. + 2)
        .byte 0xE9
        .word eret - (. + 2)
        .byte 0xE9
        .word eret - (. + 2)
        .byte 0xE9
        .word eown - (. + 2)
        .byte 0xE9
        .word epunch - (. + 2)
        .byte 0xE9
        .word edone - (. + 2)
        .byte 0xE9
        .word ertry - (. + 2)
        .byte 0xE9
        .word estep - (. + 2)

        .text
cent:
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

eshow: pushw   %bx
        movw    $scpshow, %bx
        jmp     ccall
eidle: pushw   %bx
        movw    $scpidle, %bx
        jmp     ccall
eclose:
        pushw   %bx
        movw    $scpclose, %bx
        jmp     ccall
edone:
        pushw   %bx
        movw    $scplivedone, %bx
        jmp     ccall
ertry:
        pushw   %bx
        movw    $scplivertry, %bx
ccall: pushfw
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

escp:
        pushw   %ax
        pushw   %bx
        movb    0xA7AF, %bl
        ljmp    $0xDCA2, $0x03E8
eret:  lret
epunch:
        ljmp    $0x7000, $0x29C3
estep: ljmp    $0x7000, $0x29C6

eown:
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
        call    scpownep
        addw    $2, %sp
        popw    %es
        popw    %ds
        popw    %di
        popw    %si
        popw    %dx
        popw    %cx
        popw    %bx
        lret

osenter:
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
osleave:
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

        .global osdrwat
osdrwat:
        pushw   %bp
        movw    %sp, %bp
        call    osenter
        pushw   6(%bp)
        pushw   4(%bp)
        lcall   $0xB1B1, $0x0026
        addw    $4, %sp
        pushw   %cs
        pushw   8(%bp)
        lcall   $0xB1B1, $0x005B
        addw    $4, %sp
        call    osleave

        .global osdrwsolo
osdrwsolo:
        pushw   %bp
        movw    %sp, %bp
        call    osenter
        lcall   $0xC303, $0x10A3
        call    osleave

        .global osdrwcntr
osdrwcntr:
        pushw   %bp
        movw    %sp, %bp
        call    osenter
        lcall   $0x7000, $0x29C9
        call    osleave

        .global oslivereg
oslivereg:
        pushw   %bp
        movw    %sp, %bp
        call    osenter
        lcall   $0x06DF, $0x0140
        call    osleave

        .global oscursv
oscursv:
        pushw   %bp
        movw    %sp, %bp
        call    osenter
        pushw   %cs
        pushw   $curcol
        pushw   %cs
        pushw   $currow
        lcall   $0xB1B1, $0x0081
        addw    $8, %sp
        call    osleave

        .global oscurrestore
oscurrestore:
        pushw   %bp
        movw    %sp, %bp
        call    osenter
        xorw    %ax, %ax
        movb    %cs:curcol, %al
        pushw   %ax
        movb    %cs:currow, %al
        pushw   %ax
        lcall   $0xB1B1, $0x0026
        addw    $4, %sp
        call    osleave

        .data
currow: .byte 0
curcol: .byte 0
