rs_keep_dialog:
 pusha
 push es
 lcall 0xcfc6,0xd93
 lcall 0xb1b1,2
 push 0
 push 0
 lcall 0xb1b1,0x26
 add sp,4
 push cs
 push offset rs_keep_title
 lcall 0xb1b1,0x5b
 add sp,4
 push 1
 push 2
 lcall 0xb1b1,0x26
 add sp,4
 push 16
 push cs
 push R_NAME
 push cs
 push offset rs_name_label
 lcall 0xb354,9
 add sp,10
 push 1
 push 4
 lcall 0xb1b1,0x26
 add sp,4
 push 10
 push cs
 push offset rs_dest_names
 push cs
 push R_KEEP_MODE
 push cs
 push offset rs_dest_label
 lcall 0xb354,0x1c6
 add sp,14
 push 1
 push 5
 lcall 0xb1b1,0x26
 add sp,4
 push 3
 push cs
 push offset rs_pad_names
 push cs
 push R_PAD
 push cs
 push offset rs_pad_label
 lcall 0xb354,0x1c6
 add sp,14
 push 0
 push 7
 lcall 0xb1b1,0x26
 add sp,4
 push cs
 push offset rs_keep_keys
 lcall 0xb1b1,0x5b
 add sp,4
 mov word ptr cs:[0x3350],0xffff
rs_keep_loop:
 call rs_native_lcd
 push 4
 lcall 0xb060,0x35d
 add sp,2
 cmp al,0x78
 je rs_keep_save
 cmp al,0x79
 je rs_keep_library
 cmp al,0x7a
 je rs_keep_pad
 cmp al,'D'
 je rs_keep_select_pad
 cmp al,0x75
 je rs_keep_back
 cmp al,'A'
 jb rs_keep_loop
 cmp al,'O'
 ja rs_keep_loop
 cmp al,'N'
 je rs_keep_loop
 mov cs:[R_EXIT],ax
 jmp rs_keep_back
rs_keep_library:
 mov word ptr cs:[R_KEEP_MODE],0
 jmp rs_keep_refresh
rs_keep_select_pad:
 xor ax,ax
 mov al,[0xd6ac]
 and ax,15
 add al,[0xd6a2]
 mov cs:[R_PAD],ax
 push 2
 lcall 0xb060,0xad9
 add sp,2
rs_keep_pad:
 mov word ptr cs:[R_KEEP_MODE],1
rs_keep_refresh:
 push 1
 lcall 0xb060,0xad9
 add sp,2
 jmp rs_keep_loop
rs_keep_save:

 push 16
 push cs
 push R_NAME
 lcall 0xd0c0,0x1317
 add sp,6
 cmp byte ptr cs:[R_NAME],0
 je rs_keep_bad
 push cs
 push R_NAME
 lcall 0xd0c0,0xd17
 add sp,4
 cmp ax,cs:[R_OUT]
 je 1f
 test ax,ax
 jns rs_keep_bad
1:mov bx,cs:[R_OUT]
 call record_ptr
 xor si,si
2:mov al,cs:[si+R_NAME]
 mov es:[di],al
 inc si
 inc di
 test al,al
 jz 3f
 cmp si,16
 jb 2b
 mov byte ptr es:[di],0
3:cmp word ptr cs:[R_KEEP_MODE],0
 je rs_keep_success
 les bx,[0xe5f9]
 mov ax,es
 test ax,ax
 jz rs_keep_bad
 mov si,cs:[R_PAD]
 xor ax,ax
 mov al,es:[bx+si+0x73e]
 cmp ax,35
 jb rs_keep_bad
 cmp ax,98
 ja rs_keep_bad
 imul ax,ax,24
 add bx,ax
 sub bx,0x30a
 mov ax,cs:[R_OUT]
 mov es:[bx],al
 mov byte ptr es:[bx+1],0
 xor ax,ax
 mov al,[0xe60e]
 push ax
 lcall 0xc887,0x1be8
 add sp,2
rs_keep_success:
 mov word ptr cs:[R_ERROR],0
 pop es
 popa
 mov ax,1
 ret
rs_keep_bad:
 push 1
 push 6
 lcall 0xb1b1,0x26
 add sp,4
 push cs
 push offset rs_keep_error
 lcall 0xb1b1,0x5b
 add sp,4
 jmp rs_keep_loop
rs_keep_back:
 pop es
 popa
 xor ax,ax
 ret
rs_native_lcd:
 pusha
 push es
 xor ax,ax
 mov es,ax
 mov si,0x6a2b
 mov di,TEXTBUF
 mov dx,8
1:mov cx,40
2:mov al,es:[si]
 mov cs:[di],al
 inc si
 inc di
 loop 2b
 mov byte ptr cs:[di],0
 inc di
 dec dx
 jnz 1b
 xor ax,ax
 mov al,[0x7d79]
 add ax,6
 mov cs:[0x3350],ax
 call text_lcd
 pop es
 popa
 ret
rs_keep_title:.asciz "KEEP RESAMPLED SOUND"
rs_name_label:.asciz "NAME:"
rs_dest_label:.asciz "KEEP AS:"
rs_pad_label:.asciz "PAD:"
rs_keep_keys:.asciz "SAVE      NEW SOUND TO PAD    BACK      "
rs_keep_error:.asciz "CHECK NAME / PAD (NAME MUST BE UNIQUE)"
rs_dest_names:.word rs_dest_new,0x7400,rs_dest_pad,0x7400,0,0
rs_dest_new:.asciz "NEW SAMPLE"
rs_dest_pad:.asciz "ADD TO PAD"
.include "pad_names55.S"
