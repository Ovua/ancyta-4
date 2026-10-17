times 0x1000-($-$$) db 0xff
jmp near live_event
nop
jmp near live_cleanup
nop
jmp near live_event
nop
jmp near live_event
nop
live_event:
 xor ax,ax
 retf
live_cleanup:
 call 0xf100:88
 mov word [bp+LSTATE],0
 xor ax,ax
 retf

times 0x1040-($-$$) db 0xff
jmp near cache_load
nop
jmp near cache_save
nop
jmp near allocation_done
nop

cache_ptr:
 cmp ax,128
 jae .bad
 push ax
 call 0xfbb0:544
 pop ax
 jc .bad
 shl ax,4
 add di,208
 add di,ax
 clc
 ret
.bad:
 stc
 ret

cache_load:
 pusha
 push es
 mov ax,[bp+SID]
 call cache_ptr
 jc .done
 cmp word [bp+PTYPE],5
 je .comp
 cmp word [bp+PTYPE],4
 je .sat
 cmp word [bp+PTYPE],2
 jne .done
 test byte [es:di],4
 jz .done
 mov ax,[es:di+14]
 mov [bp+PVAL],ax
 mov [bp+SPRIOR],ax
 mov si,[bp+SID]
 shl si,1
 mov [ss:bp+si+SPERCENT],ax
 jmp .done
.comp:
 test byte [es:di],1
 jz .done
 mov ax,[es:di+2]
 mov [bp+PVAL],ax
 mov ax,[es:di+4]
 mov [bp+PRATIO],ax
 mov ax,[es:di+6]
 mov [bp+PATTACK],ax
 mov ax,[es:di+8]
 mov [bp+PRELEASE],ax
 jmp .done
.sat:
 test byte [es:di],2
 jz .done
 xor ax,ax
 mov al,[es:di+10]
 mov [bp+PVAL],ax
 mov al,[es:di+11]
 mov [bp+PMIX],ax
 mov al,[es:di+12]
 mov [bp+POUTPUT],ax
.done:
 pop es
 popa
 retf

cache_save:
 pusha
 push es
 mov ax,[bp+SID]
 call cache_ptr
 jc .done
 cmp word [bp+PTYPE],5
 je .comp
 cmp word [bp+PTYPE],4
 je .sat
 cmp word [bp+PTYPE],2
 jne .done
 mov ax,[bp+PVAL]
 mov [es:di+14],ax
 or byte [es:di],4
 jmp .done
.comp:
 mov ax,[bp+PVAL]
 mov [es:di+2],ax
 mov ax,[bp+PRATIO]
 mov [es:di+4],ax
 mov ax,[bp+PATTACK]
 mov [es:di+6],ax
 mov ax,[bp+PRELEASE]
 mov [es:di+8],ax
 or byte [es:di],1
 jmp .done
.sat:
 mov ax,[bp+PVAL]
 mov [es:di+10],al
 mov ax,[bp+PMIX]
 mov [es:di+11],al
 mov ax,[bp+POUTPUT]
 mov [es:di+12],al
 or byte [es:di],2
.done:
 pop es
 popa
 retf

allocation_done:
 mov ax,[bp-2]
 pushf
 pusha
 push es
 call cache_ptr
 jc .done
 mov word [es:di],0
.done:
 pop es
 popa
 popf
 pop di
 pop si
 leave
 retf

times 0x1180-($-$$) db 0xff

loading_sprite:
 pusha
 mov ax,[bp+LOADINGTICK]
 shr ax,4
 and ax,1
 mov si,robot_a
 or ax,ax
 jz .position
 mov si,robot_b
.position:
 mov di,FB+24*30+14
 add di,bp
 mov cx,8
.row:
 mov ax,[cs:si]
 mov [ss:di],ax
 mov [ss:di+30],ax
 add di,60
 add si,2
 loop .row
 mov word [bp+FB+43*30+13],0x1111
 mov word [bp+FB+43*30+15],0x1111
 popa
 retf
robot_a dw 0x03c0,0x0ff0,0x1ff8,0x1998,0x1ff8,0x0660,0x0c30,0x1818
robot_b dw 0x03c0,0x0ff0,0x1ff8,0x1998,0x1ff8,0x0660,0x0660,0x03c0
