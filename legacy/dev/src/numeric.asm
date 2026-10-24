numeric_positive:
 mov word [bp+NUMSIGN],0
 jmp redraw
numeric_negative:
 mov word [bp+NUMSIGN],1
 jmp redraw
numeric_field_commit:
 cmp word [bp+FOCUS],11
 jne .other_field
 mov cx,ax
 mov ax,8
 call 0xb99a:0x9c0
 jmp redraw
.other_field:
 cmp word [bp+FOCUS],12
 jne .ordinary
 sub ax,[bp+CHOPBEATS]
 mov di,ax
 jmp edit_beats
.ordinary:
 mov bx,[bp+FOCUS]
 cmp bx,4
 jne .small
 mov si,[bp+SEL]
 shl si,2
 sub ax,[ss:bp+si+MARK]
 sbb dx,[ss:bp+si+MARK+2]
 jmp edit_marker
.small:
 or dx,dx
 jnz .cap
 cmp ax,32767
 jbe .bounded
.cap:
 mov ax,32767
.bounded:
 cmp bx,2
 jne .unsigned
 cmp ax,120
 jbe .pitch
 mov ax,120
.pitch:
 cmp word [bp+NUMSIGN],0
 je .positive
 neg ax
.positive:
 jmp edit_pitch.save
.unsigned:
 cmp bx,9
 jne .lookup

 mov cx,4
 xor di,di
.division:
 cmp ax,cx
 je .division_found
 shl cx,1
 inc di
 cmp di,4
 jbe .division
 jmp redraw
.division_found:
 sub di,[bp+DIVISION]
 jmp edit_division
.lookup:
 shl bx,1
 mov si,[cs:bx+numeric_offsets]
 sub ax,[ss:bp+si]
 mov di,ax
 jmp word [cs:bx+numeric_setters]
numeric_offsets dw ST,EN,TUNE,PARTS,0,SENS,0,LEVEL,TEMPO,DIVISION,MINGAP
numeric_setters dw redraw,redraw,redraw,edit_parts,redraw,edit_sensitivity,redraw,edit_level,edit_tempo,edit_division,edit_gap

numeric_display:
 cmp word [bp+NUMCOUNT],0
 je .done
 cmp [bp+FOCUS],cx
 jne .done
 mov ax,[bp+NUMVALUE]
 mov dx,[bp+NUMVALUE+2]
.done:
 ret
numeric_pitch_display:
 cmp word [bp+NUMCOUNT],0
 je .done
 cmp word [bp+FOCUS],2
 jne .done
 mov ax,[bp+NUMVALUE]
 cmp word [bp+NUMVALUE+2],0
 jne .cap
 cmp ax,120
 jbe .bounded
.cap:
 mov ax,120
.bounded:
 cmp word [bp+NUMSIGN],0
 je .done
 neg ax
.done:
 ret

numeric_program:
 or dx,dx
 jnz redraw
 cmp ax,1
 jb redraw
 cmp ax,24
 ja redraw
 dec ax
 sub ax,[bp+DESTPGM]
 mov di,ax
 jmp assignment_delta
