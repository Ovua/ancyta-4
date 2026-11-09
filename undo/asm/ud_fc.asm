        bits 16
        cpu 186
%include "ud_common.inc"
        org FC_OFF
log_add:
        push bx
        cmp byte [es:D_NEWP],0
        je .k
        mov byte [es:D_NEWP],0
        mov byte [es:D_NLOG],0
.k:     mov al,[es:D_NLOG]
        cmp al,LOG_MAX
        jae .x
        mov ah,6
        mul ah
        mov bx,ax
        mov ax,[es:D_GBAR]
        mov [es:bx+D_LOG],ax
        mov ax,[es:D_GBT]
        mov [es:bx+D_LOG+2],ax
        mov ax,[es:si+D_PEND]
        mov [es:bx+D_LOG+4],ax
        inc byte [es:D_NLOG]
.x:     pop bx
        retf
