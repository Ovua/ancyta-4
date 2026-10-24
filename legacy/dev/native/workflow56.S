filter_reset56:
 pusha
 push es
 xor si,si
1:
 mov al,cs:[si+filter_defaults56]
 mov bx,bp
 sub bx,si
 mov ss:[bx-4],al
 mov cs:[si+filter_old],al
 mov dl,al
 xor ax,ax
 mov al,ss:[bp-3]
 mov cx,1
 cmp byte ptr cs:[filter_all],0
 je 2f
 mov ax,35
 mov cx,64
2:
 imul ax,ax,24
 les bx,[0xe5f9]
 add bx,ax
 sub bx,0x30a
 xor ax,ax
 mov al,cs:[si+filter_offsets]
 add bx,ax
3:
 mov es:[bx],dl
 add bx,24
 loop 3b
 inc si
 cmp si,6
 jb 1b
 mov ax,ss:[bp-3]
 mov cs:[filter_identity],ax
 mov byte ptr cs:[filter_valid],1
 mov si,2
4:
 push si
 lcall 0xb060,0xad9
 add sp,2
 inc si
 cmp si,8
 jb 4b
 pop es
 popa
 ret
filter_defaults56: .byte 100,0,0,0,0,0

grid_boxes56:
 pusha
 xor bx,bx
1:
 mov dx,55
 mov cx,59
 mov si,9
 lcall 0xfbb0,0x28a0
 add bx,60
 cmp bx,240
 jb 1b
 popa
 retf

grid_loading56:
 pusha
 push es
 push ss
 pop es
 lea di,[bp+352]
 xor ax,ax
 mov cx,960
 cld
 rep stosw
 mov bx,87
 mov dx,20
 mov si,offset grid_loading_title56
 call grid_label56
 mov bx,87
 mov dx,32
 mov si,offset grid_loading_text56
 call grid_label56
 mov ax,0x0032
 lcall 0xfbb0,0x28b0
 mov ax,0x0107
 lcall 0xfbb0,0x28b0
 mov ax,0x021d
 lcall 0xfbb0,0x28b0
 mov ax,0x033f
 lcall 0xfbb0,0x28b0
 mov ax,0x0800
 lcall 0xfbb0,0x28b0
 mov ax,0x0900
 lcall 0xfbb0,0x28b0
 mov ax,0x0a00
 lcall 0xfbb0,0x28b0
 mov ax,0x0b00
 lcall 0xfbb0,0x28b0
 lea si,[bp+352]
 mov cx,1920
1:
 mov al,ss:[si]
 mov ah,0x0c
 lcall 0xfbb0,0x28b0
 inc si
 loop 1b
 pop es
 popa
 retf
grid_label56:
 mov al,cs:[si]
 inc si
 test al,al
 jz 1f
 mov ah,5
 lcall 0xfbb0,0x2880
 add bx,6
 jmp grid_label56
1:ret
grid_loading_title56: .asciz "STEP EDIT"
grid_loading_text56: .asciz "LOADING..."

filter_idle56:
 cmp byte ptr cs:[filter_active56],0
 je filter_idle_done56
 pusha
 push ds
 push es
 mov ax,0x8010
 mov ds,ax
 les di,[0x7d7b]
 mov ax,es:[di+1]
 mov dx,es:[di+3]
 xor bx,bx
 cmp ax,cs:[filter_focus56]
 jne 1f
 cmp dx,cs:[filter_focus56+2]
 je 2f
1:inc bx
2:mov cs:[filter_focus56],ax
 mov cs:[filter_focus56+2],dx
 xor ax,ax
 mov es,ax
 xor si,si
3:mov al,es:[si+0x6a2b]
 cmp al,cs:[si+filter_shadow56]
 je 4f
 inc bx
4:mov cs:[si+filter_shadow56],al
 inc si
 cmp si,320
 jb 3b
 test bx,bx
 jnz 5f
 cmp byte ptr cs:[filter_render_valid56],1
 je 6f
5:mov byte ptr cs:[filter_render_valid56],1
 lcall 0xfbb0,464
6:pop es
 pop ds
 popa
filter_idle_done56:
 retf
.org 0xd80
filter_active56:.byte 0
filter_render_valid56:.byte 0
filter_focus56:.space 4,0
filter_shadow56:.space 320,0
