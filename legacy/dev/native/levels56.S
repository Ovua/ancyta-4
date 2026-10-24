.equ L16_ON,-6880
.equ L16_NATIVE,-6882
.equ L16_VEL,-6884
.equ L16_PADMODE,-6886
.equ L16_NOTE,-6888
.equ L16_VALUE,-6890
levels_scope56:
 pusha
 push es
 test ax,ax
 jnz levels_leave56
 mov al,[0x996e]
 mov ss:[bp+L16_NOTE],al
 mov al,[0x996d]
 mov ss:[bp+L16_VALUE],al
 xor ax,ax
 mov al,[0xd698]
 mov ss:[bp+L16_NATIVE],ax
 mov ss:[bp+L16_ON],ax
 mov word ptr ss:[bp+L16_VEL],127
 mov byte ptr [0xd698],0
 jmp levels_led56
levels_leave56:
 mov ax,ss:[bp+L16_NATIVE]
 mov [0xd698],al
 test ax,ax
 jz levels_led56
 push ax
 mov al,ss:[bp+L16_NOTE]
 mov [0x996e],al
 mov al,ss:[bp+L16_VALUE]
 mov [0x996d],al
 pop ax
levels_led56:
 push ax
 push 14
 lcall 0xd6fa,1
 add sp,4
 pop es
 popa
 retf
levels_prepare56:
 cmp word ptr ss:[bp+L16_ON],0
 je 1f
 mov ax,1
 lcall 0xfbb0,384
1:retf
levels_input56:
 cmp ax,0x62
 je levels_toggle56
 cmp ax,0x44
 jne levels_input_done56
 cmp word ptr ss:[bp+L16_ON],0
 je levels_input_done56
 cmp word ptr ss:[bp-2],0
 je levels_input_ignore56
 xor ax,ax
 mov al,[0xd6ac]
 and ax,15
 inc ax
 shl ax,3
 cmp ax,127
 jbe 1f
 mov ax,127
1:mov ss:[bp+L16_VEL],ax
 mov ax,0x7e
 retf
levels_toggle56:
 cmp word ptr ss:[bp-2],0
 je levels_input_ignore56
 pusha
 push es
 xor word ptr ss:[bp+L16_ON],1
 cmp word ptr ss:[bp+L16_ON],0
 je levels_disable56
 lcall 0xfbb0,544
 jc 1f
 xor ax,ax
 mov al,es:[di+18]
 mov ss:[bp+L16_PADMODE],ax
1:mov ax,1
 jmp levels_mode56
levels_disable56:
 mov ax,ss:[bp+L16_PADMODE]

 cmp word ptr ss:[bp-10],1
 je 1f
 cmp word ptr ss:[bp-10],8
 je 1f
 cmp word ptr ss:[bp-10],15
 je 1f
 cmp word ptr ss:[bp-10],16
 jne levels_mode56
1:mov ax,1
levels_mode56:
 lcall 0xfbb0,384
 mov ax,ss:[bp+L16_ON]
 push ax
 push 14
 lcall 0xd6fa,1
 add sp,4
 pop es
 popa
 mov ax,0x7f
 retf
levels_input_ignore56:
 xor ax,ax
levels_input_done56:
 retf

levels_header56:
 cmp word ptr ss:[bp+L16_ON],0
 je levels_header_done56
 cmp word ptr ss:[bp-110],0
 jne levels_header_done56
 pusha
 mov di,14
 mov cx,11
1:push cx
 mov cx,16
2:mov byte ptr ss:[bp+di-3260],0
 inc di
 loop 2b
 add di,14
 pop cx
 loop 1b
 mov bx,114
 mov dx,2
 mov si,offset levels_label56
 call chop_text55
 mov ax,ss:[bp+L16_VEL]
 mov word ptr cs:[draw_y55],2
 call chop_number55
 popa
levels_header_done56:
 retf
levels_label56:.asciz "16 LEVELS V:"

levels_preview56:
 mov ax,127
 cmp word ptr ss:[bp+L16_ON],0
 je 1f
 mov ax,ss:[bp+L16_VEL]
1:push bp
 mov bp,sp
 sub sp,0x24
 mov ss:[bp-7],al
 mov ax,ss:[bp+6]
 imul ax,ax,36
 mov bx,ax
 mov ax,0xa2ae
 mov es,ax
 mov ax,es:[bx+0x4816]
 mov dx,es:[bx+0x4814]
 cmp ax,es:[bx+0x481a]
 jl 2f
 jne levels_preview_done56
 cmp dx,es:[bx+0x4818]
 jae levels_preview_done56
2:mov word ptr ss:[bp-10],0x90
 mov byte ptr ss:[bp-8],0
 mov byte ptr ss:[bp-6],0x40
 push ss
 lea ax,[bp-0x24]
 push ax
 lcall 0xfbb0,0x210
 add sp,4
 mov al,ss:[bp+6]
 mov ss:[bp-0x24],al
 push ss
 lea ax,[bp-4]
 push ax
 lcall 0xcf55,0x254
 add sp,4
 push 0
 push ss
 lea ax,[bp-4]
 push ax
 push ss
 push ax
 push ss
 lea ax,[bp-0x24]
 push ax
 push ss
 lea ax,[bp-10]
 push ax
 push 98
 lcall 0xcfc6,0x39e
 add sp,20
levels_preview_done56:
 leave
 retf
