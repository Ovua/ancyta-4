        bits 16
        cpu 186
        org 0
entry:  jmp near song_page
        jmp near undo_norm
        jmp near undo_take
        jmp near undo_pos
        jmp near undo_find
        jmp near undo_valid
        jmp near stop_hook
        jmp near now_hook
        jmp near rec_arm
        jmp near rec_pb3
        jmp near rec_pb1
        db 'RKSONG02'
%include "undo_fix.inc"
%include "song_core.inc"
