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
        jmp near play_gate
        jmp near wproc
        jmp near wkey
        jmp near wdraw
        jmp near wprev
        jmp near walloc
        db 'RKSONG04'
%include "undo_fix.inc"
%include "c3_data.inc"
%include "old_seq.inc"
%include "c3_model.inc"
%include "old_ts.inc"
%include "old_render.inc"
%include "old_enc.inc"
%include "c3_persist.inc"
%include "c3_gfx.inc"
%include "c3_ui.inc"
%include "c3_page.inc"
%include "c3_hooks.inc"
%include "c4_wave.inc"
%if ($-$$) > 0x4000
%error "codice oltre 0x4000"
%endif
