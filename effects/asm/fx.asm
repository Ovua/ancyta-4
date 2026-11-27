        bits 16
        cpu 186
        org 0
        jmp near tsproc
        db 'RKFX02'
        jmp near fxsel
        jmp near playhook
        jmp near bpmshow
lpfsc:  db 0
        jmp near lpfedit

%include "ts.inc"
%include "fx2.inc"
%include "lpfx.inc"
%include "dskp.inc"
