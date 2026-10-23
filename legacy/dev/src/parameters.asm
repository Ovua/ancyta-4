parameter_table:
 cmp word [bp+PTYPE],2
 jne .ordinary
 call 0x7900:0
 ret
.ordinary:
 push cs
 pop es
 mov bx,[bp+PTYPE]
 dec bx
 shl bx,1
 mov cx,[cs:bx+parameter_counts]
 mov bx,[cs:bx+parameter_tables]
 ret
selected_parameter:
 call parameter_table
 mov ax,[bp+PAUX]
 shl ax,3
 add bx,ax
 mov si,[es:bx+2]
 ret
parameter_counts dw 1,2,1,3,4,0
parameter_tables dw params_normalize,params_normalize,params_hp,params_sat,params_comp,params_normalize
params_normalize dw msg_param_peak,PVAL,1,100
params_hp dw msg_param_filter,PVAL,1,160
params_sat dw msg_param_sat,PVAL,1,16,msg_mix,PMIX,0,100,msg_output,POUTPUT,0,100
params_comp dw msg_param_comp,PVAL,0,40,msg_ratio,PRATIO,1,20,msg_attack,PATTACK,1,100,msg_release,PRELEASE,10,500

draw_parameters:
 cmp word [bp+PTYPE],2
 jne .ordinary
 call 0x7900:0x10
 ret
.ordinary:
 call parameter_table
 xor di,di
.row:
 push cx
 push bx
 mov ax,di
 imul ax,ax,10
 add ax,14
 mov dx,ax
 mov si,[cs:bx]
 mov bx,3
 call text
 pop bx
 push bx
 mov si,[cs:bx+2]
 mov ax,[ss:bp+si]
 cmp word [bp+NUMCOUNT],0
 je .stored
 cmp di,[bp+PAUX]
 jne .stored
 mov ax,[bp+NUMVALUE]
 cmp word [bp+PTYPE],5
 jne .value
 or di,di
 jnz .value
 cmp word [bp+NUMSIGN],0
 je .value
 neg ax
 jmp .value
.stored:
 cmp word [bp+PTYPE],3
 jne .threshold
 imul ax,ax,100
.threshold:
 cmp word [bp+PTYPE],5
 jne .value
 or di,di
 jnz .value
 sub ax,20
.value:
 mov bx,144
 test ax,ax
 jns .number
 push ax
 mov ax,'-'
 call character
 pop ax
 neg ax
 add bx,6
.number:
 cmp word [bp+PTYPE],2
 jne .known
 cmp di,1
 jne .known
 or ax,ax
 jnz .known
 mov ax,45
 call character
 add bx,6
 call character
 jmp .focus
.known:
 push di
 mov di,dx
 xor dx,dx
 call number
 mov dx,di
 pop di
.focus:
 cmp di,[bp+PAUX]
 jne .next
 dec dx
 mov bx,143
 mov cx,44
 mov ax,9
 call invert_rect
.next:
 pop bx
 add bx,8
 pop cx
 inc di
 dec cx
 jnz .row
 ret
