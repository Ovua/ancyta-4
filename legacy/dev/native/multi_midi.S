multi_menu_poll:
 push bp
 mov bp,sp
 push word ptr [bp+6]
 lcall 0xfbb0,272
 add sp,2
 cmp ax,0x75
 jne 1f
 call multi_page
1:pop bp
 retf
multi_menu_footer:
 pusha
 push es
 mov si,offset multi_extra_keys
 call footer_text
 pop es
 popa
 retf
multi_extra_keys: .asciz "DO IT     QUICK     ANCYTA    MULTI"

multi_page:
 push bp
 mov bp,sp
 sub sp,4
 pusha
 push es
 lcall 0xe704,7
 lcall 0xb060,0xd
 lcall 0x6c00,0xe0
 lcall 0xb1b1,2
 mov byte ptr [0xd7ca],0
 mov byte ptr [0xd7cb],0x4f
 mov bx,0
 mov si,offset multi_title
 call multi_line
 mov bx,0x0200
 mov si,offset multi_bad
 cmp byte ptr [0x9208],0xff
 je multi_not_ready
 xor bx,bx
 mov bl,[0x8c89]
 cmp bl,1
 jb multi_reject
 cmp bl,99
 ja multi_reject
 test byte ptr [bx+0x92ae],4
 jnz multi_reject
 test byte ptr [bx+0x9312],0x80
 jnz multi_reject
 lcall 0x7800,0xa0
 jc multi_reject
 mov cs:[multi_track],bl
 mov al,[0x8c8c]
 mov cs:[multi_sequence],al
 mov al,[0x8374]
 mov ss:[bp-1],al
 mov byte ptr [0x8374],0
 mov byte ptr cs:[multi_active],1
 mov bx,0x0200
 mov si,offset multi_ready
 call multi_line
 mov bx,0x0300
 mov si,offset multi_record_help
 call multi_line
 mov bx,0x0500
 mov si,offset multi_edit_help
 call multi_line
 mov bx,0x0400
 mov si,offset multi_format_help
 call multi_line
 jmp multi_page_keys
multi_reject:
 mov bx,0x0200
multi_not_ready:
 call multi_line
multi_page_keys:
 mov si,offset multi_exit_keys
 call footer_text
 lcall 0xfbb0,464
multi_page_wait:
 push 4
 lcall 0xb060,0x35d
 add sp,2
 cmp ax,0x75
 je multi_page_back

 cmp ax,0x4d
 jne 1f
 cmp byte ptr cs:[multi_active],1
 jne 1f
 cmp word ptr [0xa7ae],0
 jne multi_page_wait
1:
 cmp ax,0x41
 jb multi_page_wait
 cmp ax,0x4f
 ja multi_page_wait
 cmp ax,0x44
 je multi_page_wait
 cmp ax,0x4e
 je multi_page_wait
 jmp multi_page_exit
multi_page_back:
 mov ax,0x4d
multi_page_exit:
 mov ss:[bp-4],ax
 lcall 0xe704,7
 cmp byte ptr cs:[multi_active],0
 je 1f
 mov al,ss:[bp-1]
 mov [0x8374],al
1:mov byte ptr cs:[multi_active],0
 lcall 0x6c00,0xf0
 pop es
 popa
 mov ax,ss:[bp-4]
 mov sp,bp
 pop bp
 ret
multi_line:
 xor ax,ax
 mov al,bl
 push ax
 mov al,bh
 push ax
 lcall 0xb1b1,0x26
 add sp,4
 push cs
 push si
 lcall 0xb1b1,0x5b
 add sp,4
 ret
multi_title: .asciz "MULTI MIDI / ONE TRACK - EXPERIMENTAL"
multi_bad: .asciz "Select MIDI track + MIDI output in MAIN"
multi_ready: .asciz "16 channels -> current MIDI track"
multi_record_help: .asciz "REC+PLAY START: record. STOP: finish."
multi_edit_help: .asciz "Raw events / native note edit excluded"
multi_format_help: .asciz "Save: MPC SEQ. MIDI export unsupported."
multi_exit_keys: .asciz "                              MAIN"

multi_input:
 cmp byte ptr cs:[multi_active],1
 jne multi_input_native
 cmp byte ptr [0xa75d],0
 jne multi_input_native
 push ax
 mov al,[0x8c8c]
 cmp al,cs:[multi_sequence]
 jne multi_input_skip
 mov al,[0x8c88]
 cmp al,cs:[multi_track]
 jne multi_input_skip
 pop ax
 push bp
 mov bp,sp
 push es
 push bx
 les bx,[bp+6]
 cmp byte ptr es:[bx],0x80
 jb multi_input_not_channel
 cmp byte ptr es:[bx],0xe0
 ja multi_input_not_channel
 pop bx
 pop es
 sub sp,16
 pusha
 push es
 les bx,[bp+6]
 mov byte ptr ss:[bp-16],0xf0
 mov al,cs:[multi_track]
 mov ss:[bp-15],al
 mov word ptr ss:[bp-14],0x417d
 mov word ptr ss:[bp-12],0x434e
 mov byte ptr ss:[bp-10],1
 mov al,es:[bx+1]
 and al,0x7f
 mov ss:[bp-9],al
 mov al,es:[bx+2]
 mov ss:[bp-8],al
 xor al,al
 cmp word ptr [bp+10],4
 jb 1f
 mov al,es:[bx+3]
1:mov ss:[bp-7],al
 lea si,[bp-16]
 call multi_record_event

 push 2
 push ss
 lea ax,[bp-16]
 push ax
 call multi_emit
 add sp,6
 pop es
 popa
 mov sp,bp
 pop bp
 retf
multi_input_not_channel:
 pop bx
 pop es
 pop bp
 jmp multi_input_native
multi_input_skip:
 pop ax
multi_input_native:
 push bp
 mov bp,sp
 sub sp,8
 ljmp 0xda43,0x362

multi_play:
 push bp
 mov bp,sp
 push es
 push bx
 cmp word ptr [bp+10],10
 jne multi_play_fallback
 les bx,[bp+6]
 cmp byte ptr es:[bx],0xf0
 jne multi_play_fallback
 cmp word ptr es:[bx+2],0x417d
 jne multi_play_fallback
 cmp word ptr es:[bx+4],0x434e
 jne multi_play_fallback
 cmp byte ptr es:[bx+6],1
 jne multi_play_fallback
 cmp byte ptr es:[bx+7],0x70
 jae multi_play_fallback
 push 0
 push es
 push bx
 call multi_emit
 add sp,6
 pop bx
 pop es
 pop bp
 retf
multi_play_fallback:
 pop bx
 pop es
 pop bp
 push bp
 mov bp,sp
 push es
 push si
 ljmp 0xdce4,0x11

multi_emit:
 push bp
 mov bp,sp
 sub sp,8
 pusha
 push es
 les bx,[bp+4]
 mov al,es:[bx+7]
 mov ah,al
 and al,0x70
 or al,0x80
 mov ss:[bp-8],al
 mov al,es:[bx+1]
 mov ss:[bp-7],al
 mov dx,es:[bx+8]
 mov ss:[bp-6],dx
 mov byte ptr ss:[bp-4],64
 mov dl,ah
 and dl,15
 mov ss:[bp-3],dl

 lcall 0xdc3a,0x181
 mov dl,ss:[bp-3]
 test al,0x80
 jnz 1f
 and al,0x30
 or al,dl
1:test ah,0x80
 jnz 2f
 and ah,0x30
 or ah,dl
2:mov cx,4
 cmp byte ptr ss:[bp-8],0xc0
 je 3f
 cmp byte ptr ss:[bp-8],0xd0
 jne 4f
3:dec cx
4:cmp byte ptr ss:[bp-8],0x90
 jne 5f
 inc cx
5:push word ptr ss:[bp+8]
 push ax
 push cx
 push ss
 lea ax,[bp-8]
 push ax
 lcall 0xdc3a,0x3b
 add sp,10
 pop es
 popa
 mov sp,bp
 pop bp
 ret

multi_stop:
 push bp
 mov bp,sp
 sub sp,10
 pusha
 push es
 cmp byte ptr cs:[multi_active],1
 jne multi_stop_done
 cmp byte ptr [0xa7ae],8
 jb multi_stop_done
 mov byte ptr ss:[bp-10],0xf0
 mov al,cs:[multi_track]
 mov ss:[bp-9],al
 mov word ptr ss:[bp-8],0x417d
 mov word ptr ss:[bp-6],0x434e
 mov byte ptr ss:[bp-4],1
 mov byte ptr ss:[bp-3],0x30
 mov byte ptr ss:[bp-1],0
multi_stop_channel:
 mov byte ptr ss:[bp-2],64
 call multi_stop_record
 mov byte ptr ss:[bp-2],123
 call multi_stop_record
 inc byte ptr ss:[bp-3]
 cmp byte ptr ss:[bp-3],0x40
 jb multi_stop_channel
multi_stop_done:
 pop es
 popa
 mov sp,bp
 pop bp
 lcall 0xda43,2
 retf
multi_stop_record:
 lea si,[bp-10]
 call multi_record_event
 ret

multi_record_event:
 push bp
 mov bp,sp
 sub sp,10
 pusha
 push es
 xor bx,bx
 lea di,[bp-10]
1:mov al,[bx+0xe75e]
 mov ss:[bx+di],al
 mov al,ss:[bx+si]
 mov [bx+0xe75e],al
 inc bx
 cmp bx,10
 jb 1b
 push 10
 push ds
 push 0xe75e
 lcall 0xdd46,0xb
 add sp,6
 xor bx,bx
 lea di,[bp-10]
2:mov al,ss:[bx+di]
 mov [bx+0xe75e],al
 inc bx
 cmp bx,10
 jb 2b
 pop es
 popa
 mov sp,bp
 pop bp
 ret
