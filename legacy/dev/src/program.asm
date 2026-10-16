bits 16
cpu 186
org 0

times 2 db 0x90
%include "editor_state.inc"
%include "program_assign.asm"

times 0x800-($-$$) db 0xff
%include "stretch.asm"

%include "live.asm"

times 0x12c0-($-$$) db 0xff
incbin "mainfont.bin",570,570
