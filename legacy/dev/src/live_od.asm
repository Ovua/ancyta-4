live_od_gate:
 pushf
 pusha
 push es
 xor ax,ax
 mov es,ax
 les di,[es:0x10c]
 cmp word [es:di+3],MODSEG
 jne .native
 cmp word [es:di+5],0x414d
 jne .native
 cmp word [es:di+ACTIVE],0
 je .native
 cmp byte [0x9208],0
 jne .native
 cmp byte [0xa75d],0
 jne .native
 cmp byte [es:di+4218],0
 je .native
 mov byte [es:di+4216],1
 pop es
 popa
 popf
 jmp 0xdca2:0x0230
.native:
 pop es
 popa
 popf
 cmp byte [0xa7b3],0
 jmp 0xdca2:0x022e
