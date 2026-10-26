chop_text55:
 mov al,cs:[si]
 inc si
 test al,al
 jz 1f
 lcall 0xf100,0x98
 add bx,6
 jmp chop_text55
1:ret
chop_number55:
 push cx
 push dx
 push si
 xor cx,cx
 mov si,10
1:xor dx,dx
 div si
 push dx
 inc cx
 test ax,ax
 jnz 1b
2:pop ax
 add al,'0'
 mov dx,cs:[draw_y55]
 lcall 0xf100,0x98
 add bx,6
 loop 2b
 pop si
 pop dx
 pop cx
 ret
chop_value55:
 cmp word ptr ss:[bp-3356],0
 je 1f
 cmp ss:[bp-8],cx
 jne 1f
 mov ax,ss:[bp-3354]
1:push bx
 call chop_number55
 pop si
 cmp ss:[bp-8],cx
 jne 2f
 pusha
 mov cx,bx
 sub cx,si
 add cx,2
 mov bx,si
 dec bx
 mov dx,43
 mov ax,9
 lcall 0xf100,24
 popa
2:ret
chop_header55:
 pusha
 mov word ptr cs:[draw_y55],2
 mov bx,108
 mov dx,2
 mov si,offset bpm_label55
 call chop_text55
 push bx
 mov bx,ss:[bp-4]
 mov ax,1
 lcall 0xb99a,0x9c0
 pop bx
 test ax,ax
 jz 1f
 call chop_number55
 jmp 2f
1:mov si,offset unknown55
 mov dx,2
 call chop_text55
2:mov bx,174
 mov ax,ss:[bp-14]
 call chop_number55
 mov al,'/'
 mov dx,2
 lcall 0xf100,0x98
 add bx,6
 mov ax,ss:[bp-72]
 call chop_number55
 popa
 retf
chop_fields55:
 pusha
 mov word ptr cs:[draw_y55],44
 mov bx,3
 mov dx,44
 cmp word ptr ss:[bp-3272],0
 je 1f
 mov si,offset limit55
 call chop_text55
 jmp fields_pitch55
1:cmp word ptr ss:[bp-10],15
 jne 2f
 mov si,offset lazy55
 call chop_text55
 jmp fields_pitch55
2:cmp word ptr ss:[bp-8],4
 je fields_cut55
 cmp word ptr ss:[bp-3266],3
 je fields_bpm55
 cmp word ptr ss:[bp-3266],1
 je fields_transient55
 cmp word ptr ss:[bp-3266],2
 jne fields_cut55
 mov si,offset regions55
 call chop_text55
 mov ax,ss:[bp-12]
 mov cx,3
 call chop_value55
 jmp fields_pitch55
fields_cut55:
 mov si,offset cut55
 call chop_text55
 mov si,ss:[bp-14]
 shl si,2
 mov ax,ss:[bp+si-3618]
 mov dx,ss:[bp+si-3616]
 cmp word ptr ss:[bp-3356],0
 je 1f
 cmp word ptr ss:[bp-8],4
 jne 1f
 mov ax,ss:[bp-3354]
 mov dx,ss:[bp-3352]
1:mov di,44
 lcall 0xf100,0x90
 cmp word ptr ss:[bp-8],4
 jne fields_pitch55
 mov bx,26
 mov dx,43
 mov cx,62
 mov ax,9
 lcall 0xf100,24
 jmp fields_pitch55
fields_bpm55:
 mov si,offset bars55
 call chop_text55
 mov ax,ss:[bp-3268]
 mov cx,8
 call chop_value55
 mov bx,51
 mov si,offset beats55
 call chop_text55
 mov ax,ss:[bp-3812]
 mov cx,12
 call chop_value55
 mov bx,105
 mov si,offset div55
 call chop_text55
 mov ax,4
 mov cx,ss:[bp-3270]
 shl ax,cl
 mov cx,9
 call chop_value55
 jmp fields_pitch55
fields_transient55:
 mov si,offset sens55
 call chop_text55
 mov ax,ss:[bp-16]
 mov cx,5
 call chop_value55
 mov bx,57
 mov si,offset gap55
 call chop_text55
 mov ax,ss:[bp-5292]
 mov cx,10
 call chop_value55
 mov si,offset ms55
 call chop_text55
fields_pitch55:
 mov bx,165
 mov dx,44
 mov si,offset pitch55
 call chop_text55
 mov ax,ss:[bp-66]
 cmp word ptr ss:[bp-8],2
 jne 1f
 cmp word ptr ss:[bp-3356],0
 je 1f
 mov ax,ss:[bp-3354]
 cmp word ptr ss:[bp-5474],0
 je 1f
 neg ax
1:push ax
 mov al,'+'
 test ah,0x80
 jz 2f
 mov al,'-'
2:lcall 0xf100,0x98
 add bx,6
 pop ax
 test ax,ax
 jns 3f
 neg ax
3:call chop_number55
 cmp word ptr ss:[bp-8],2
 jne 4f
 mov bx,200
 mov dx,43
 mov cx,31
 mov ax,9
 lcall 0xf100,24
4:popa
 retf

chop_input55:
 cmp word ptr ss:[bp-10],1
 je input_chop55
 cmp word ptr ss:[bp-10],15
 jne input_done55
input_chop55:
 cmp al,'^'
 je input_up55
 cmp al,'!'
 je input_down55
 cmp al,'<'
 je input_left55
 cmp al,'>'
 je input_right55
 cmp word ptr ss:[bp-8],2
 jne input_done55
 cmp al,'0'
 jb input_pitch_key55
 cmp al,'9'
 ja input_pitch_key55
 cmp word ptr ss:[bp-3356],3
 jae input_draw55
 sub al,'0'
 xor ah,ah
 mov bx,ax
 cmp word ptr ss:[bp-3356],0
 jne 1f
 mov word ptr ss:[bp-3354],0
 mov word ptr ss:[bp-5474],0
1:mov ax,ss:[bp-3354]
 imul ax,ax,10
 add ax,bx
 mov ss:[bp-3354],ax
 inc word ptr ss:[bp-3356]
 jmp input_draw55
input_pitch_key55:
 cmp al,13
 je input_commit55
 mov di,1
 cmp al,'+'
 je input_delta55
 cmp al,0x1c
 je input_wheel55
 mov di,-1
 cmp al,'-'
 je input_delta55
 cmp al,0x1d
 jne input_done55
input_wheel55:
 mov ax,[0xd69a]
 cmp ax,240
 jbe 1f
 mov ax,240
1:test ax,ax
 jnz 2f
 inc ax
2:imul di
 mov di,ax
input_delta55:
 cmp word ptr ss:[bp-3356],0
 je 1f
 xor ax,ax
 test di,di
 jns 2f
 inc ax
2:mov ss:[bp-5474],ax
 jmp input_draw55
1:mov ax,ss:[bp-66]
 add ax,di
 jmp input_save55
input_commit55:
 cmp word ptr ss:[bp-3356],0
 je input_draw55
 mov ax,ss:[bp-3354]
 cmp ax,120
 jbe 1f
 mov ax,120
1:cmp word ptr ss:[bp-5474],0
 je input_save55
 neg ax
input_save55:
 cmp ax,-120
 jge 1f
 mov ax,-120
1:cmp ax,120
 jle 2f
 mov ax,120
2:mov dx,ax
 sub dx,ss:[bp-66]
 mov ss:[bp-66],ax
 push es
 mov bx,ss:[bp-2]
 mov cx,0xa2ae
 mov es,cx
 mov es:[bx+18],al
 pop es
 cmp word ptr ss:[bp-6852],0
 je input_changed55
 xor si,si
input_shift55:
 mov al,ss:[bp+si-3810]
 cmp al,128
 je 4f
 cbw
 add ax,dx
 cmp ax,-120
 jge 3f
 mov ax,-120
3:cmp ax,120
 jle 5f
 mov ax,120
5:mov ss:[bp+si-3810],al
4:inc si
 cmp si,64
 jb input_shift55
 jmp input_changed55
input_up55:
 mov ax,2
 cmp word ptr ss:[bp-10],15
 je input_focus55
 mov ax,2
 cmp word ptr ss:[bp-3266],0
 je input_focus55
 mov ax,5
 cmp word ptr ss:[bp-3266],1
 je input_focus55
 mov ax,3
 cmp word ptr ss:[bp-3266],2
 je input_focus55
 mov ax,8
 jmp input_focus55
input_down55:
 mov ax,4
 jmp input_focus55
input_left55:
 mov di,-1
 jmp input_horizontal55
input_right55:
 mov di,1
input_horizontal55:
 cmp word ptr ss:[bp-8],4
 je input_done55
 mov si,offset order_manual55
 cmp word ptr ss:[bp-3266],1
 jne 1f
 mov si,offset order_transient55
1:cmp word ptr ss:[bp-3266],2
 jne 2f
 mov si,offset order_regions55
2:cmp word ptr ss:[bp-3266],3
 jne 3f
 mov si,offset order_bpm55
3:mov bx,si
4:mov al,cs:[si]
 test al,al
 jz input_done55
 xor ah,ah
 cmp ax,ss:[bp-8]
 je 5f
 inc si
 jmp 4b
5:test di,di
 jns 6f
 cmp si,bx
 je input_draw55
 dec si
 jmp 7f
6:inc si
 cmp byte ptr cs:[si],0
 je input_draw55
7:xor ax,ax
 mov al,cs:[si]
input_focus55:
 mov ss:[bp-8],ax
input_changed55:
 mov word ptr ss:[bp-3356],0
input_draw55:
 lcall 0xf100,0x3c
 xor ax,ax
input_done55:
 retf
order_bpm55:.byte 8,12,9,2,0
order_regions55:.byte 3,2,0
order_transient55:.byte 5,10,2,0
order_manual55:.byte 2,0
bpm_label55:.asciz "BPM:"
unknown55:.asciz "---"
bars55:.asciz "BARS:"
beats55:.asciz "BEATS:"
div55:.asciz "DIV:1/"
pitch55:.asciz "PITCH:"
regions55:.asciz "REGIONS:"
cut55:.asciz "CUT:"
sens55:.asciz "SENS:"
gap55:.asciz "GAP:"
ms55:.asciz "ms"
lazy55:.asciz "PAD:START / TAP TO CUT"
limit55:.asciz "LIMIT:64 REGIONS"
draw_y55:.word 2

chop_lineage55:
 pusha
 mov bx,ss:[bp-4]
 mov ax,1
 lcall 0xb99a,0x9c0
 mov cx,ax
 mov bx,ss:[bp-102]
 mov ax,4
 lcall 0xb99a,0x9c0
 call wave_prepare55
 popa
 retf
chop_preview55:
 cmp word ptr ss:[bp-3302],0
 jne 9f
 pusha
 push ds
 push es
 mov ax,ss:[bp-4]
 mov bx,ax
 and bx,63
 imul bx,bx,136
 add bx,0x1e00
 inc ax
 cmp cs:[bx],ax
 jne 8f
 mov ax,ss:[bp-20]
 cmp cs:[bx+2],ax
 jne 8f
 mov ax,ss:[bp-18]
 cmp cs:[bx+4],ax
 jne 8f
 add bx,8
 push cs
 pop ds
 push ss
 pop es
 lea di,[bp-624]
 xor si,si
1:mov ax,si
 mov cx,64
 mul cx
 mov cx,240
 div cx
 shl ax,1
 push bx
 add bx,ax
 mov ax,[bx]
 pop bx
 stosw
 inc si
 cmp si,240
 jb 1b
 mov word ptr ss:[bp-6878],1
 pop es
 pop ds
 popa
 retf
8:pop es
 pop ds
 popa
9:
 lcall 0xb99a,0xef0
 retf

wave_prepare55:
 push es
 mov ax,ss:[bp-102]
 cmp ax,128
 jae wc_abort66
 mov bx,ax
 and bx,63
 imul bx,bx,136
 add bx,0x1e00
 mov cs:[wc_slot],bx

 mov word ptr cs:[bx],0
 imul di,ax,36
 add di,0x4800
 mov ax,0xa2ae
 mov es,ax
 mov ax,es:[di+28]
 mov dx,es:[di+30]
 mov cs:[bx+2],ax
 mov cs:[bx+4],dx
 mov cs:[wc_len],ax
 mov cs:[wc_len+2],dx
 test dx,dx
 jnz 1f
 cmp ax,64
 jb wc_abort66
1:
 mov ax,es:[di+32]
 mov dx,es:[di+34]
 mov cs:[wc_base],ax
 mov cs:[wc_base+2],dx
 xor ax,ax
 mov al,es:[di+19]
 mov cs:[wc_stereo],ax
 mov word ptr cs:[wc_channel],0
wc_channel_loop:
 mov word ptr cs:[wc_pos],0
 mov word ptr cs:[wc_pos+2],0
 mov word ptr cs:[wc_buffered],0
 mov word ptr cs:[wc_acc],0
 mov word ptr cs:[wc_column],0
 mov ax,cs:[wc_len]
 mov dx,cs:[wc_len+2]
 mov cx,64
 lcall 0xf100,0xa0
 mov cs:[wc_step],ax
 mov cs:[wc_step+2],dx
 mov cs:[wc_rem],bx
wc_column_loop:
 mov ax,cs:[wc_step]
 mov dx,cs:[wc_step+2]
 mov cx,cs:[wc_rem]
 add cs:[wc_acc],cx
 cmp word ptr cs:[wc_acc],64
 jb 1f
 sub word ptr cs:[wc_acc],64
 add ax,1
 adc dx,0
1:mov cs:[wc_left],ax
 mov cs:[wc_left+2],dx
 mov word ptr cs:[wc_min],32767
 mov word ptr cs:[wc_max],-32768
wc_read:
 cmp word ptr cs:[wc_buffered],0
 jne wc_samples
 mov ax,cs:[wc_len]
 mov dx,cs:[wc_len+2]
 sub ax,cs:[wc_pos]
 sbb dx,cs:[wc_pos+2]
 mov cx,256
 test dx,dx
 jnz 1f
 cmp ax,cx
 jae 1f
 mov cx,ax
1:test cx,cx
 jz wc_abort66
 mov cs:[wc_buffered],cx
 lea si,[bp-6000]
 mov cs:[wc_pointer],si
 mov ax,cs:[wc_base]
 mov dx,cs:[wc_base+2]
 add ax,cs:[wc_pos]
 adc dx,cs:[wc_pos+2]
 add cs:[wc_pos],cx
 adc word ptr cs:[wc_pos+2],0
 push 1
 push 0
 push cx
 push dx
 push ax
 push ss
 push si
 lcall 0x6c00,0x1300
 jc wc_dma_failed66
 add sp,14
wc_samples:
 mov cx,cs:[wc_buffered]
 cmp word ptr cs:[wc_left+2],0
 jne 1f
 cmp cx,cs:[wc_left]
 jbe 1f
 mov cx,cs:[wc_left]
1:sub cs:[wc_buffered],cx
 sub cs:[wc_left],cx
 sbb word ptr cs:[wc_left+2],0
 mov si,cs:[wc_pointer]
 mov bx,cs:[wc_min]
 mov dx,cs:[wc_max]
2:ss lodsw
 cmp ax,bx
 jge 3f
 mov bx,ax
3:cmp ax,dx
 jle 4f
 mov dx,ax
4:loop 2b
 mov cs:[wc_pointer],si
 mov cs:[wc_min],bx
 mov cs:[wc_max],dx
 mov ax,cs:[wc_left]
 or ax,cs:[wc_left+2]
 jnz wc_read
 mov si,cs:[wc_column]
 shl si,1
 add si,cs:[wc_slot]
 mov al,bh
 mov ah,dh
 cmp word ptr cs:[wc_channel],0
 je 5f
 cmp al,cs:[si+8]
 jle 6f
 mov al,cs:[si+8]
6:cmp ah,cs:[si+9]
 jge 5f
 mov ah,cs:[si+9]
5:mov cs:[si+8],ax
 inc word ptr cs:[wc_column]
 cmp word ptr cs:[wc_column],64
 jb wc_column_loop
 mov ax,cs:[wc_len]
 mov dx,cs:[wc_len+2]
 add cs:[wc_base],ax
 adc cs:[wc_base+2],dx
 inc word ptr cs:[wc_channel]
 mov ax,cs:[wc_channel]
 cmp ax,cs:[wc_stereo]
 jbe wc_channel_loop
 mov bx,cs:[wc_slot]
 mov ax,ss:[bp-102]
 inc ax
 mov cs:[bx],ax
wc_abort66:
 pop es
 ret
wc_dma_failed66:
 add sp,14
 jmp wc_abort66
wave_invalidate55:
 push ax
 push bx
 cmp ax,128
 jae 1f
 mov bx,ax
 and bx,63
 imul bx,bx,136
 add bx,0x1e00
 inc ax
 cmp cs:[bx],ax
 jne 1f
 mov word ptr cs:[bx],0
1:pop bx
 pop ax
 retf
wc_slot:.word 0
wc_base:.long 0
wc_len:.long 0
wc_pos:.long 0
wc_step:.long 0
wc_left:.long 0
wc_rem:.word 0
wc_acc:.word 0
wc_stereo:.word 0
wc_channel:.word 0
wc_buffered:.word 0
wc_pointer:.word 0
wc_column:.word 0
wc_min:.word 0
wc_max:.word 0
.include "levels56.S"
 .include "fx58_helpers.S"
.include "hardware65.S"
.org 0x1e00
.space 0x2200,0
