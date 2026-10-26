program_assign_entry:
 call 0xc887:0x0108
 cmp al,0x79
 je program_assign_entry
 cmp al,0x7a
 je program_assign_entry
 cmp al,0x75
 jne .return
 mov ax,'M'
.return:
 retf
times 0x20-($-$$) db 0xff
pad_parameters_entry:
 call 0xc887:0x09d5
 cmp al,0x79
 je .groups
 cmp al,0x7a
 je pad_parameters_entry
 cmp al,0x75
 jne .return
 mov ax,'M'
.return:
 retf
.groups:
 push word [0xd6ad]
 mov ax,1
 call 0xfbb0:496
 call 0xfbb0:352
 push ax
 xor ax,ax
 call 0xfbb0:496
 int 0x43
 pop ax
 pop dx
 mov [0xd6ad],dl
 or ax,ax
 jz pad_parameters_entry
 retf

times 0x80-($-$$) db 0xff

assign_footer:
 pusha
 push es
 mov si,assign_keys
 call pa_text
 pop es
 popa
 retf
pa_text:
 mov bl,[cs:si]
 inc si
 or bl,bl
 jz .done
 mov ax,4
 int 0x43
 jmp pa_text
.done:
 ret
assign_keys db '[Play]                        [Back]',0

times 0x100-($-$$) db 0xff
filter_footer:
 pusha
 mov si,filter_plain_keys
 jmp .print
.print:
 call pa_text
 popa
 retf
filter_plain_keys db '[Play]                        [Back]',0
filter_keys db '[Play]                        [Back]',0

times 0x160-($-$$) db 0xff

saturation_pointer66:
 push ax
 push bx
 push cx
 push dx
 push si
 call 0xf080:0x598
 call 0xfbb0:0x220
 add di,2688
 pop si
 pop dx
 pop cx
 pop bx
 pop ax
 ret

times 0x200-($-$$) db 0xff

assign_return:
 mov al,[bp-6]
 mov [0xd6ad],al
 mov ax,[bp-2]
 pop di
 pop si
 leave
 retf

times 0x220-($-$$) db 0xff
saturation_table:
 pusha
 push es
 mov ax,[bp+PVAL]
 cmp ax,[bp+SATDRIVE]
 jne .build
 mov ax,[bp+PMIX]
 cmp ax,[bp+SATMIX]
 jne .build
 mov ax,[bp+POUTPUT]
 cmp ax,[bp+SATOUT]
 je .done
.build:
 mov si,0x8000
 call saturation_pointer66
 mov cx,2048
.loop:
 mov ax,si
 push cx
 push si
 push di
 call 0xf100:40
 pop di
 pop si
 pop cx
 mov [es:di],ax
 add di,2
 add si,32
 loop .loop
 mov ax,32767
 push di
 call 0xf100:40
 pop di
 mov [es:di],ax
 mov ax,[bp+PVAL]
 mov [bp+SATDRIVE],ax
 mov ax,[bp+PMIX]
 mov [bp+SATMIX],ax
 mov ax,[bp+POUTPUT]
 mov [bp+SATOUT],ax
.done:
 pop es
 popa
 retf

times 0x300-($-$$) db 0xff
resolve_pad:
 mov al,[0xd6ad]
 cmp al,35
 jb .none
 cmp al,98
 ja .none
 push ss
 lea ax,[bp+IDS]
 push ax
 xor ax,ax
 mov al,[0xd6ad]
 push ax
 call 0xc887:0x093b
 add sp,6
 xor ah,ah
 or al,al
 jz .none
 dec ax
 cmp ax,[bp+NS]
 jae .none
 push ax
 xor ax,ax
 mov al,[0xd6ad]
 mov [bp+PADNOTE],ax
 pop ax
 mov word [bp+PADMODE],1
 clc
 retf
.none:
 stc
 retf

times 0x400-($-$$) db 0xff
 call filter_ptr
 retf
filter_ptr:
 mov ax,[bp+PADNOTE]
 cmp ax,35
 jb .scan
 cmp ax,98
 ja .scan
 call .check
 jnc .found
.scan:
 mov ax,35
.loop:
 call .check
 jnc .found
 inc ax
 cmp ax,98
 jbe .loop
 stc
 ret
.check:
 push ax
 mov cx,24
 mul cx
 les bx,[0xe5f9]
 add bx,ax
 add bx,0xfcf6
 mov al,[bp+SID]
 cmp [es:bx],al
 pop ax
 je .match
 stc
 ret
.match:
 clc
 ret
.found:
 mov [bp+PADNOTE],ax
 add bx,14
 clc
 ret

times 0x500-($-$$) db 0xff
 call process_defaults
 retf
process_defaults:
 call 0xb99a:0x1004
 or ax,ax
 jns .clear
 ret
.clear:
 mov word [bp+SATDRIVE],0
 mov word [bp+PEDIT],0
 mov word [bp+NUMCOUNT],0
 mov word [bp+PFILTER],1
 mov word [bp+PRATIO],4
 mov word [bp+PMIX],100
 mov word [bp+POUTPUT],100
 mov word [bp+PATTACK],1
 mov word [bp+PRELEASE],100
 mov word [bp+PDIRTY],1
 mov word [bp+ERR],0
 mov word [bp+PAB],0
 mov word [bp+PAUX],0
 mov ax,[bp+PTYPE]
 mov word [bp+PVAL],100
 cmp ax,1
 je .done
 cmp ax,2
 jne .filter
 call stretch_restore
 mov [bp+PVAL],ax
 jmp .done
.filter:
 mov word [bp+PVAL],50
 cmp ax,3
 je .done
 mov word [bp+PVAL],2
 cmp ax,4
 je .done
 mov word [bp+PVAL],20
.done:
 ret

times 0x600-($-$$) db 0xff
native_filter_scoped:
 mov ax,1
 call 0xfbb0:512
 call 0xc887:0x0ef3
 push ax
 xor ax,ax
 call 0xfbb0:512
 pop ax
 retf

times 0x680-($-$$) db 0xff
 call process_refresh
 retf
process_refresh:
 call 0xd0c0:0x086f
 push 0
 push ss
 lea ax,[bp+NAMES]
 push ax
 push ss
 lea ax,[bp+IDS]
 push ax
 call 0xb99a:0x27f2
 add sp,10
 mov [bp+NS],ax
 xor si,si
.find:
 cmp si,ax
 jae .done
 xor bx,bx
 mov bl,[ss:bp+si+IDS]
 cmp bx,[bp+SID]
 je .index
 inc si
 jmp .find
.index:
 mov [0xe40a],si
.done:
 ret

times 0x700-($-$$) db 0xff
 call stretch_restore
 retf
stretch_restore:
 mov bx,[bp+SID]
 mov ax,1
 call 0xb99a:0x9c0
 mov [bp+SPRIOR],ax
 ret

times 0x740-($-$$) db 0xff

 dw 413,463,519,583,654,734,823,924,1036,1163,1305,1464,1642,1843,2068,2320,2603,2920,3277,3677,4125,4629,5193,5827,6538,7336,8231,9235,10362,11627,13045,14637,16423,18427,20675,23198,26029,29205,32768,32768,32768
