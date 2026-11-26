        bits 16
        cpu 186
        org 0x21D0
live:   push 3
        push ds
        push 0x20
        push ds
        push 0x8634
        push cs
        push l_live
        call 0xB354:0x01C6
        add sp,14
        retf
l_live: db 'Live sampling:',0
