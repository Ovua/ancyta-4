        bits 16
        cpu 186
%include 'dsk.inc'
        org 0x2238
        call 0x11DF:FXDPREV
        ret
        call DPVDEL
        retf
