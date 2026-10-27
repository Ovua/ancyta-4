%define W_MAGIC 0x2600
%define W_OWNER 0x2602
%define W_AGE 0x2604
%define W_OLD6 0x2606
%define W_LIMIT 500
times 0x2400-($-$$) db 0
watch_install70:
 jmp watch_install_body70
times 0x2408-($-$$) db 0x90
watch_remove70:
 jmp watch_remove_body70
times 0x2410-($-$$) db 0x90
watch_progress70:
 pushf
 push ax
 push ds
 mov ax,0x6c00
 mov ds,ax
 cmp word [W_MAGIC],0x7070
 jne .done
 mov ax,ss
 cmp ax,[W_OWNER]
 jne .done
 cmp word [W_AGE],0
 je .done
 mov word [W_AGE],0
.done:
 pop ds
 pop ax
 popf
 retf

watch_install_body70:
 pushf
 cli
 push ax
 push ds
 push es
 mov ax,0x6c00
 mov ds,ax
 xor ax,ax
 mov es,ax

 cmp word [es:0x20],8
 jne .done
 cmp word [es:0x22],0xd52a
 jne .done
 mov ax,[es:0x18]
 mov [W_OLD6],ax
 mov ax,[es:0x1a]
 mov [W_OLD6+2],ax
 mov [W_OWNER],ss
 mov word [W_AGE],0
 mov word [cs:0x2610],0
 mov word [W_MAGIC],0x7070
 mov word [es:0x18],watch_ud6_70
 mov [es:0x1a],cs
 mov word [es:0x20],watch_irq70
 mov [es:0x22],cs
.done:
 pop es
 pop ds
 pop ax
 popf
 retf

watch_remove_body70:
 pushf
 cli
 push ax
 push ds
 push es
 mov ax,0x6c00
 mov ds,ax
 cmp word [W_MAGIC],0x7070
 jne .done
 mov word [W_MAGIC],0
 xor ax,ax
 mov es,ax
 mov ax,cs
 cmp [es:0x22],ax
 jne .vector6
 cmp word [es:0x20],watch_irq70
 jne .vector6
 mov word [es:0x20],8
 mov word [es:0x22],0xd52a
.vector6:
 cmp [es:0x1a],ax
 jne .done
 cmp word [es:0x18],watch_ud6_70
 jne .done
 mov ax,[W_OLD6]
 mov [es:0x18],ax
 mov ax,[W_OLD6+2]
 mov [es:0x1a],ax
.done:
 pop es
 pop ds
 pop ax
 popf
 retf

watch_irq70:
 pushf
 push ax
 push ds
 mov ax,0x6c00
 mov ds,ax
 cmp word [W_MAGIC],0x7070
 jne .chain
 mov ax,ss
 cmp ax,[W_OWNER]
 jne .chain
 inc word [W_AGE]
 cmp word [W_AGE],W_LIMIT
 jae .stalled
.chain:
 pop ds
 pop ax
 popf
 jmp 0xd52a:8
.stalled:
 pop ds
 pop ax
 popf

 mov [cs:0x2612],ax
 mov [cs:0x2614],bx
 mov [cs:0x2616],cx
 mov [cs:0x2618],dx
 mov [cs:0x261a],si
 mov [cs:0x261c],di
 mov [cs:0x261e],es
 mov word [cs:0x2610],0x7171

 mov ax,0xfe
 jmp 0xf000:0x3ecb
watch_ud6_70:
 cli
 mov ax,6
 jmp 0xf000:0x3ecb
watch_end70:
