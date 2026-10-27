.equ D_TRACE_EN69,0x1d0c
.equ D_TRACE_PHASE69,0x1d0e
.equ D_TRACE_FLAGS69,0x1d10
.equ D_TRACE_TICK69,0x1d12
.equ D_TRACE_KEY69,0x1d14

diag_arm_input69:
 pushf
 push ax
 mov word ptr cs:[D_TRACE_EN69],0
 cmp word ptr ss:[bp+UI_FXMODE],0
 jne 1f
 mov word ptr cs:[D_TRACE_EN69],1
1:
 mov word ptr cs:[D_TRACE_PHASE69],0
 mov word ptr cs:[D_TRACE_FLAGS69],0
 mov word ptr cs:[D_TRACE_KEY69],0
 mov ax,[0xd69f]
 mov cs:[D_TRACE_TICK69],ax
 pop ax
 popf
 retf

diag_drawn69:
 pushf
 pusha
 cmp word ptr cs:[D_TRACE_EN69],1
 jne dt_drawn_done69
 cmp word ptr cs:[D_TRACE_PHASE69],0
 jne dt_drawn_done69
 mov bx,sp
 mov dx,ss:[bx+16]
 mov cs:[D_TRACE_FLAGS69],dx
 mov ax,19
 call diag_trace_show69
dt_drawn_done69:
 popa
 popf
 retf

diag_wait69:
 pushf
 pusha
 cmp word ptr cs:[D_TRACE_EN69],1
 jne dt_wait_done69
 cmp word ptr cs:[D_TRACE_PHASE69],19
 jne dt_wait_done69
 mov bx,sp
 mov dx,ss:[bx+16]
 mov cs:[D_TRACE_FLAGS69],dx
 mov ax,20
 call diag_trace_show69
dt_wait_done69:
 popa
 popf
 retf

diag_key_return69:
 pushf
 pusha
 cmp word ptr cs:[D_TRACE_EN69],1
 jne dt_key_done69
 mov cs:[D_TRACE_KEY69],ax
 mov dx,ax
 mov ax,22
 call diag_trace_show69
dt_key_done69:
 popa
 popf
 retf

diag_idle_input69:
 pushf
 pusha
 cmp word ptr cs:[D_TRACE_EN69],1
 jne dt_idle_done69
 cmp word ptr cs:[D_TRACE_PHASE69],20
 je dt_first_idle69
 cmp word ptr cs:[D_TRACE_PHASE69],21
 jne dt_idle_done69
 mov dx,[0xd69f]
 cmp dx,cs:[D_TRACE_TICK69]
 je dt_idle_done69
 mov ax,23
 call diag_trace_show69
 jmp dt_idle_done69
dt_first_idle69:
 mov dx,[0xd69f]
 mov cs:[D_TRACE_TICK69],dx
 mov ax,21
 call diag_trace_show69
dt_idle_done69:
 popa
 popf
 ret

diag_trace_show69:
 mov cs:[D_TRACE_PHASE69],ax
 mov cs:[D_COUNT68],dx
 lcall 0x6c00,0x260
 ret
