.equ MAIN_BARS,4222
.org 0x1a00
main_bars_register:
 pusha
 push es
 lcall 0xfbb0,0x28d0
 jc main_bars_register_done
 mov ax,[0x9238]
 mov es:[di+MAIN_BARS],ax
 push es
 push di
 push 17
 push 2
 lcall 0xb1b1,0x26
 add sp,4
 pop di
 pop es
 push 0
 push 999
 push 1
 push 3
 push es
 lea ax,[di+MAIN_BARS]
 push ax
 push cs
 push offset main_bars_empty
 lcall 0xb354,0x3b1
 add sp,16
main_bars_register_done:
 pop es
 popa
 lcall 0xc303,0xfd2
 retf
main_bars_empty: .byte 0

main_bars_poll:

 pusha
 push es
 lcall 0xfbb0,0x28d0
 jc main_bars_pre_done
 mov bp,di
 call main_bars_length
 cmp ax,ss:[bp+MAIN_BARS]
 je main_bars_pre_done
 mov ss:[bp+MAIN_BARS],ax
 push 19
 lcall 0xb060,0xad9
 add sp,2
main_bars_pre_done:
 pop es
 popa
 push 4
 lcall 0xb060,0x35d
 add sp,2
 push ax
 pusha
 push es
 lcall 0xfbb0,0x28d0
 jc main_bars_done
 mov bp,di
 cmp byte ptr [0x7d79],19
 jne main_bars_sync
 call main_bars_length
 mov dx,ax
 mov ax,ss:[bp+MAIN_BARS]
 cmp ax,dx
 je main_bars_done

 cmp byte ptr [0x9208],0xff
 je main_bars_transport
 cmp ax,dx
 jb main_bars_restore
main_bars_transport:
 cmp word ptr [0xa7ae],0
 jne main_bars_restore
 cmp ax,999
 ja main_bars_restore
 cmp byte ptr [0x9208],0xff
 jne main_bars_append
 push word ptr [0x846d]
 mov [0x846d],ax
 push ds
 push 0xf802
 xor ax,ax
 mov al,[0x8c87]
 push ax
 mov al,[0x8c8c]
 push ax
 lcall 0xc303,0xc0e
 add sp,8
 pop word ptr [0x846d]
 jmp main_bars_changed
main_bars_append:
 push word ptr [0x9240]
 push word ptr [0x923e]
 lcall 0x7800,0xa0
 jnc 2f
 add sp,4
 jmp main_bars_restore
2:
 sub ax,[0x9238]
 mov si,ax
 xor ax,ax
 mov al,[0x9245]
 push ax
 mov al,[0x9244]
 push ax
 mov ax,[0x9238]
 inc ax
 push ax
 push si
 lcall 0xe2f9,0xa
 add sp,8
 mov di,ax
 or ax,ax
 js 1f

 lcall 0xe566,0xa
1:add sp,4
 mov ax,di
main_bars_changed:
 or ax,ax
 jns main_bars_success
 push ax
 lcall 0xb3c7,7
 add sp,2
 jmp main_bars_restore
main_bars_success:
 lcall 0xfbb0,0x28e0
 push 0
 lcall 0xea97,0xe
 add sp,2
main_bars_restore:
 call main_bars_length
 mov ss:[bp+MAIN_BARS],ax
 push 19
 lcall 0xb060,0xad9
 add sp,2
 jmp main_bars_done
main_bars_sync:
 call main_bars_length
 cmp ax,ss:[bp+MAIN_BARS]
 jne main_bars_restore
main_bars_done:
 pop es
 popa
 pop ax
 retf

main_bars_key_filter:
 mov al,ss:[bp-1]
 mov ah,[0x7d79]
 cmp ah,19
 je main_bars_key_inside
 cmp al,0x21
 jne main_bars_key_up
 cmp ah,1
 je main_bars_key_enter
 cmp ah,2
 je main_bars_key_enter
 jmp grid_key_native
main_bars_key_up:
 cmp al,0x5e
 jne main_bars_key_left
 cmp ah,9
 je main_bars_key_enter
 jmp grid_key_native
main_bars_key_left:
 cmp al,0x3c
 jne main_bars_key_right
 cmp ah,6
 je main_bars_key_enter
 jmp grid_key_native
main_bars_key_right:
 cmp al,0x3e
 jne grid_key_native
 cmp ah,5
 jne grid_key_native
main_bars_key_enter:
 mov di,19
 jmp main_bars_key_select
main_bars_key_inside:
 mov di,1
 cmp al,0x5e
 je main_bars_key_select
 mov di,9
 cmp al,0x21
 je main_bars_key_select
 mov di,6
 cmp al,0x3e
 je main_bars_key_select
 cmp al,0x3c
 jne grid_key_native
 mov di,5
 cmp byte ptr [0x9208],0xff
 jne main_bars_key_select
 mov di,1
main_bars_key_select:
 lcall 0xb060,0x715
 xor si,si
 or ax,ax
 jz 1f
 mov si,0x8000
1:mov ax,di
 mov [0x7d7a],al
 ljmp 0xb060,0x6c4

main_bars_length:
 mov ax,[0x9238]
 cmp byte ptr [0x9208],0xff
 jne 1f
 mov ax,[0x846d]
1:ret

.org 0x1c00
refine_harmonic:
 mov es:[di+LCOUNT],bx
 mov word ptr es:[di+TMPENG],1
 cmp word ptr es:[di+GOOD],20
 jb refine_harmonic_done
 mov ax,bx
 mov cx,3
 mul cx
 cmp ax,147
 jbe refine_find_peak
 mov ax,bx
 mov cx,2
 mul cx
 cmp ax,147
 ja refine_harmonic_done
refine_find_peak:
 push bx
 push cx
 mov bx,ax
 sub bx,2
 mov cx,5
 xor dx,dx
 mov ax,bx
refine_peak_loop:
 mov si,bx
 shl si,1
 add si,di
 cmp dx,es:[si+SCORES]
 jae 1f
 mov dx,es:[si+SCORES]
 mov ax,bx
1:inc bx
 loop refine_peak_loop
 pop cx
 pop bx
 mov si,es:[di+BEST]
 shr si,1
 cmp dx,si
 jb refine_harmonic_done
 mov es:[di+LCOUNT],ax
 mov es:[di+TMPENG],cx
 mov bx,ax
refine_harmonic_done:
 ret
