tempo_open:
 call bpm_visible
 or ax,ax
 jz input_wait
 cmp word [bp+COUNT],0
 je input_wait
 cmp word [bp+STATUS],0
 jne input_wait
 mov word [bp+TEMPO_BEATS],4
 mov word [bp+PAGE],5
 mov word [bp+DIGITS],0
 call tempo_compute
 jmp chop_refresh
tempo_key:
 cmp al,0x75
 je tempo_back
 cmp al,0x7a
 je .apply
 cmp al,13
 je .commit
 cmp al,0x78
 je .minus
 cmp al,0x79
 je .plus
 cmp al,'+'
 je .plus
 cmp al,0xf1
 je .plus
 cmp al,0x1c
 je .plus
 cmp al,'-'
 je .minus
 cmp al,0xf2
 je .minus
 cmp al,0x1d
 je .minus
 cmp al,'>'
 je .plus
 cmp al,'!'
 je .plus
 cmp al,'<'
 je .minus
 cmp al,'^'
 je .minus
 cmp al,'0'
 jb .other
 cmp al,'9'
 ja .other
 cmp word [bp+DIGITS],3
 jae input_wait
 sub al,'0'
 xor ah,ah
 mov si,ax
 xor ax,ax
 cmp word [bp+DIGITS],0
 je .append
 mov ax,[bp+DRAFT]
.append:
 mov cx,10
 mul cx
 add ax,si
 mov [bp+DRAFT],ax
 inc word [bp+DIGITS]
 jmp .value
.plus:
 mov si,1
 jmp .adjust
.minus:
 mov si,-1
.adjust:
 mov word [bp+DIGITS],0
 mov ax,[bp+TEMPO_BEATS]
 add ax,si
.value:
 cmp ax,1
 jge .maximum
 mov ax,1
.maximum:
 cmp ax,128
 jbe .store
 mov ax,128
.store:
 mov [bp+TEMPO_BEATS],ax
 call tempo_compute
 jmp chop_refresh
.commit:
 mov word [bp+DIGITS],0
 jmp chop_refresh
.apply:
 mov ax,[bp+TEMPO_BPM]
 or ax,ax
 jz input_wait
 call bpm_store
 jmp tempo_back
.other:
 cmp al,'H'
 je input_wait
 cmp al,'h'
 je input_wait
 cmp al,'D'
 je input_wait
 cmp al,'N'
 je input_wait
 cmp al,'P'
 je input_wait
 mov [bp+EXITKEY],ax
 jmp leave_wave
tempo_back:
 mov word [bp+PAGE],0
 mov word [bp+DIGITS],0
 call rebuild_list
 jmp chop_refresh

tempo_compute:
 SAVE
 mov word [bp+TEMPO_BPM],0
 cmp word [bp+TEMPO_BEATS],1
 jb .done
 cmp word [bp+TEMPO_BEATS],128
 ja .done
 mov ax,[bp+END]
 mov dx,[bp+END+2]
 sub ax,[bp+START]
 sbb dx,[bp+START+2]
 jc .done
 mov [bp+C_LEN],ax
 mov [bp+C_LEN+2],dx
 or ax,dx
 jz .done
 mov ax,(44100*60)&65535
 mul word [bp+TEMPO_BEATS]
 mov [bp+C_TOTAL],ax
 mov [bp+C_TOTAL+2],dx
 mov ax,(44100*60)>>16
 mul word [bp+TEMPO_BEATS]
 add [bp+C_TOTAL+2],ax
 mov word [bp+C_DST],0xffff
 mov word [bp+C_DST+2],0xffff
 mov si,40
.candidate:
 mov ax,[bp+C_LEN]
 mul si
 mov cx,ax
 mov bx,dx
 mov ax,[bp+C_LEN+2]
 mul si
 add bx,ax
 mov ax,cx
 mov dx,bx
 cmp si,40
 jne .last
 cmp dx,[bp+C_TOTAL+2]
 ja .done
 jb .last
 cmp ax,[bp+C_TOTAL]
 ja .done
.last:
 cmp si,240
 jne .difference
 cmp dx,[bp+C_TOTAL+2]
 jb .invalid
 ja .difference
 cmp ax,[bp+C_TOTAL]
 jb .invalid
.difference:
 sub ax,[bp+C_TOTAL]
 sbb dx,[bp+C_TOTAL+2]
 jnc .absolute
 not ax
 not dx
 add ax,1
 adc dx,0
.absolute:
 cmp dx,[bp+C_DST+2]
 ja .next
 jb .best
 cmp ax,[bp+C_DST]
 jae .next
.best:
 mov [bp+C_DST],ax
 mov [bp+C_DST+2],dx
 mov [bp+TEMPO_BPM],si
.next:
 inc si
 cmp si,240
 jbe .candidate
 jmp .done
.invalid:
 mov word [bp+TEMPO_BPM],0
.done:
 RESTORE
 ret

tempo_draw:
 SAVE
 call clear_frame
 mov bx,2
 mov dx,1
 mov si,tempo_title-$$
 call text
 mov bx,2
 mov dx,16
 mov si,tempo_beats_label-$$
 call text
 mov ax,[bp+TEMPO_BEATS]
 call ui_integer
 mov bx,43
 mov dx,14
 mov cx,26
 mov di,11
 call outline
 mov bx,2
 mov dx,29
 mov si,tempo_bpm_label-$$
 call text
 mov ax,[bp+TEMPO_BPM]
 or ax,ax
 jz .invalid
 call ui_integer
 jmp .hint
.invalid:
 mov si,tempo_invalid-$$
 call text
.hint:
 mov bx,2
 mov dx,43
 mov si,tempo_explain-$$
 call text
 mov si,tempo_footer-$$
 call softkeys
 call flush
 RESTORE
 ret
tempo_hint: db 'ENT:BEAT',0
tempo_title: db 'BPM FROM LOOP LENGTH',0
tempo_beats_label: db 'BEATS: ',0
tempo_bpm_label: db 'BPM: ',0
tempo_invalid: db 'OUT OF RANGE',0
tempo_explain: db 'SET BEATS IN THE TRIMMED LOOP',0
tempo_footer: db '- BEAT',0,'+ BEAT',0,'APPLY',0,'BACK',0
