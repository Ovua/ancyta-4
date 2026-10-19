.include "stretch_state.inc"
.equ stretch_read,0x340
.equ stretch_wrapper,0x460
.global _start
_start:
stretch_entry:
jmp stretch_wrapper
stretch_body:
mov word ptr [bp+SALLOC],0
mov word ptr [bp+PCANCEL],0
mov ax,[bp+EN]
mov dx,[bp+EN+2]
sub ax,[bp+ST]
sbb dx,[bp+ST+2]
add ax,1
adc dx,0
mov [bp+SLEN],ax
mov [bp+SLEN+2],dx
mov [bp+PFRAMES],ax
mov [bp+PFRAMES+2],dx
call stretch_scale
or dx,dx
jnz stretch_body_length_ok
cmp ax,441
jb stretch_body_short
stretch_body_length_ok:
push ax
push dx
lcall 0xd0c0,0x084d
mov bx,ax
pop dx
pop ax
or bx,bx
jz stretch_body_slots
mov [bp+SWORK],ax
mov [bp+SWORK+2],dx
lcall 0xf100,88
mov ax,[bp+BASE]
mov dx,[bp+BASE+2]
add ax,[bp+ST]
adc dx,[bp+ST+2]
mov [bp+PINBASE],ax
mov [bp+PINBASE+2],dx
stretch_body_allocate:
mov ax,[bp+SWORK]
mov dx,[bp+SWORK+2]
mov [bp+PFRAMES],ax
mov [bp+PFRAMES+2],dx
lcall 0xf100,64
or ax,ax
js stretch_body_failed
mov [bp+POUT],ax
mov word ptr [bp+SALLOC],1
mov word ptr [bp+PBUSY],1

xor ax,ax
mov [bp+SSTART],ax
mov [bp+SSTART+2],ax
mov [bp+SOUTSTART],ax
mov [bp+SOUTSTART+2],ax
mov [bp+PDONE],ax
mov [bp+PDONE+2],ax
mov ax,[bp+SLEN]
mov dx,[bp+SLEN+2]
mov [bp+SEND],ax
mov [bp+SEND+2],dx
mov ax,[bp+PFRAMES]
mov dx,[bp+PFRAMES+2]
mov [bp+SOUTEND],ax
mov [bp+SOUTEND+2],dx
mov word ptr [bp+SHOP],1024
mov word ptr [bp+SSHAPE],3
cmp word ptr [bp+STEREO],0
je stretch_body_hop_ready
mov word ptr [bp+SHOP],512
mov word ptr [bp+SSHAPE],2
stretch_body_hop_ready:
mov ax,[bp+SSTART]
mov dx,[bp+SSTART+2]
mov [bp+SBEST],ax
mov [bp+SBEST+2],dx
stretch_body_hop:
mov ax,[bp+SOUTEND]
mov dx,[bp+SOUTEND+2]
sub ax,[bp+PDONE]
sbb dx,[bp+PDONE+2]
or dx,dx
jnz stretch_body_nonempty
or ax,ax
jz stretch_body_next_segment
stretch_body_nonempty:
mov ax,[bp+PDONE]
mov dx,[bp+PDONE+2]
sub ax,[bp+SOUTSTART]
sbb dx,[bp+SOUTSTART+2]
mov bx,ax
or bx,dx
jz stretch_body_render
mov cx,[bp+SPRIOR]
cmp [bp+PVAL],cx
jne stretch_body_search
add ax,[bp+SSTART]
adc dx,[bp+SSTART+2]
mov [bp+SBEST],ax
mov [bp+SBEST+2],dx
jmp stretch_body_render
stretch_body_search:
mov cx,[bp+PVAL]
lcall 0xf100,72
mov cx,[bp+SPRIOR]
lcall 0xf100,76
add ax,[bp+SSTART]
adc dx,[bp+SSTART+2]
call stretch_search
or ax,ax
js stretch_body_failed
stretch_body_render:
mov word ptr [bp+SCHAN],0
stretch_body_channel:
mov ax,[bp+SBEST]
mov dx,[bp+SBEST+2]
mov [bp+SRPOS],ax
mov [bp+SRPOS+2],dx
mov cx,[bp+SHOP]
mov si,[bp+SWINPTR]
call stretch_read
mov ax,[bp+PDONE]
mov dx,[bp+PDONE+2]
sub ax,[bp+SOUTSTART]
sbb dx,[bp+SOUTSTART+2]
or ax,dx
jz stretch_body_write
mov cx,[bp+SPRIOR]
cmp [bp+PVAL],cx
je stretch_body_write
mov di,[bp+STAILLPTR]
cmp word ptr [bp+SCHAN],0
je stretch_body_blend_start
mov di,[bp+STAILRPTR]
stretch_body_blend_start:
xor bx,bx
mov si,[bp+SWINPTR]
stretch_body_blend:
push bx
mov cx,[bp+SSHAPE]
shr bx,cl
shl bx,1
mov cx,cs:[bx+0x1480]
pop bx
mov ax,ss:[bp+si]
imul cx
push dx
push ax
neg cx
add cx,1024
mov ax,ss:[bp+di]
imul cx
pop cx
add ax,cx
pop cx
adc dx,cx

shr ax,10
shl dx,6
or ax,dx
mov ss:[bp+si],ax
add si,2
add di,2
inc bx
cmp bx,[bp+SHOP]
jb stretch_body_blend
stretch_body_write:
mov ax,[bp+SOUTEND]
mov dx,[bp+SOUTEND+2]
sub ax,[bp+PDONE]
sbb dx,[bp+PDONE+2]
or dx,dx
jnz stretch_body_whole
cmp ax,[bp+SHOP]
jbe stretch_body_write_count
stretch_body_whole:
mov ax,[bp+SHOP]
stretch_body_write_count:
mov [bp+PCOUNT],ax
mov si,[bp+SWINPTR]
mov di,[bp+SCHAN]
lcall 0xf100,52
mov ax,[bp+SBEST]
mov dx,[bp+SBEST+2]
add ax,[bp+SHOP]
adc dx,0
mov [bp+SRPOS],ax
mov [bp+SRPOS+2],dx
mov si,[bp+STAILLPTR]
cmp word ptr [bp+SCHAN],0
je stretch_body_tail
mov si,[bp+STAILRPTR]
stretch_body_tail:
mov cx,[bp+SHOP]
call stretch_read
cmp word ptr [bp+STEREO],0
je stretch_body_advance
inc word ptr [bp+SCHAN]
cmp word ptr [bp+SCHAN],2
jb stretch_body_channel
stretch_body_advance:
mov ax,[bp+PCOUNT]
add [bp+PDONE],ax
adc word ptr [bp+PDONE+2],0
call stretch_poll
or ax,ax
js stretch_body_failed
jmp stretch_body_hop
stretch_body_next_segment:
mov word ptr [bp+PBUSY],0
xor ax,ax
retf
stretch_body_short:
mov ax,-9
jmp stretch_body_failed
stretch_body_slots:
mov ax,-3
stretch_body_failed:
mov [bp+SERROR],ax
cmp word ptr [bp+SALLOC],0
je stretch_body_return_error
push 1
push 0
push word ptr [bp+POUT]
lcall 0xd0c0,0x0b19
add sp,6
or ax,ax
jns stretch_body_clean
mov word ptr [bp+SERROR],-23
jmp stretch_body_return_error
stretch_body_clean:
mov word ptr [bp+POUT],-1
lcall 0xf100,80
stretch_body_return_error:
mov word ptr [bp+PBUSY],0
mov ax,[bp+SERROR]
retf
stretch_scale:
mov cx,[bp+SPRIOR]
lcall 0xf100,72
mov cx,[bp+PVAL]
lcall 0xf100,76
ret
stretch_poll:
lcall 0xf100,56
cmp al,0x75
je stretch_poll_cancel
cmp al,'A'
jb stretch_poll_transport
cmp al,'O'
ja stretch_poll_transport
mov [bp+PCANCEL],ax
jmp stretch_poll_cancel
stretch_poll_transport:
cmp word ptr [0xa7ae],0
jne stretch_poll_cancel
xor ax,ax
ret
stretch_poll_cancel:
mov ax,-22
ret
stretch_search:
mov word ptr [bp+SGATE],0
mov [bp+SEXPECTED],ax
mov [bp+SEXPECTED+2],dx

push ax
push dx
mov ax,[bp+SHOP]
xor dx,dx
mov cx,[bp+PVAL]
lcall 0xf100,72
mov cx,[bp+SPRIOR]
lcall 0xf100,76
shr ax,2
jnz min_advance
inc ax
min_advance:
add ax,[bp+SBEST]
adc dx,[bp+SBEST+2]
mov [bp+SFLOOR],ax
mov [bp+SFLOOR+2],dx
pop dx
pop ax
sub ax,256
sbb dx,0
js floor_candidate
cmp dx,[bp+SFLOOR+2]
jb floor_candidate
ja floor_ready
cmp ax,[bp+SFLOOR]
jae floor_ready
floor_candidate:
mov ax,[bp+SFLOOR]
mov dx,[bp+SFLOOR+2]
floor_ready:

cmp dx,[bp+SEXPECTED+2]
jb base_ready
ja use_expected
cmp ax,[bp+SEXPECTED]
jbe base_ready
use_expected:
mov ax,[bp+SEXPECTED]
mov dx,[bp+SEXPECTED+2]
mov [bp+SFLOOR],ax
mov [bp+SFLOOR+2],dx
base_ready:
mov [bp+SSEARCH],ax
mov [bp+SSEARCH+2],dx
mov word ptr [bp+SCHAN],0
mov ax,[bp+STAILLPTR]
mov [bp+SREF],ax

cmp word ptr [bp+STEREO],0
je reference_ready
mov di,[bp+STAILLPTR]
mov si,[bp+STAILRPTR]
xor bx,bx
mov word ptr [bp+SQUIET],0
mov cx,[bp+SHOP]
shr cx,3
energy_loop:
mov al,ss:[bp+di+1]
cbw
cwd
xor ax,dx
sub ax,dx
add bx,ax
mov al,ss:[bp+si+1]
cbw
push bx
cwd
xor ax,dx
sub ax,dx
pop bx
add [bp+SQUIET],ax
add si,16
add di,16
loop energy_loop
cmp bx,[bp+SQUIET]
jae reference_ready
mov word ptr [bp+SCHAN],1
mov ax,[bp+STAILRPTR]
mov [bp+SREF],ax
reference_ready:
mov word ptr [bp+SBESTC],0xffff
mov ax,[bp+SEXPECTED]
mov dx,[bp+SEXPECTED+2]
mov [bp+SBEST],ax
mov [bp+SBEST+2],dx
mov [bp+SRPOS],ax
mov [bp+SRPOS+2],dx
mov cx,[bp+SHOP]
mov si,[bp+SWINPTR]
call stretch_read
mov word ptr [bp+SSTRIDE],8
xor bx,bx
call stretch_score
mov word ptr [bp+SLOOP],0
coarse_window:
mov ax,[bp+SSEARCH]
mov dx,[bp+SSEARCH+2]
add ax,[bp+SLOOP]
adc dx,0
mov [bp+SRPOS],ax
mov [bp+SRPOS+2],dx
mov cx,[bp+SHOP]
add cx,256
mov si,[bp+SWINPTR]
call stretch_read
xor bx,bx
coarse_candidate:
call stretch_score
add bx,32
cmp bx,256
jbe coarse_candidate
call stretch_poll
or ax,ax
js search_return
add word ptr [bp+SLOOP],256
cmp word ptr [bp+SLOOP],512
jb coarse_window
mov ax,[bp+SBEST]
mov dx,[bp+SBEST+2]
sub ax,31
sbb dx,0
cmp dx,[bp+SSEARCH+2]
jb fine_floor
ja fine_start
cmp ax,[bp+SSEARCH]
jae fine_start
fine_floor:
mov ax,[bp+SSEARCH]
mov dx,[bp+SSEARCH+2]
fine_start:
mov [bp+SRPOS],ax
mov [bp+SRPOS+2],dx
mov cx,[bp+SHOP]
add cx,62
mov si,[bp+SWINPTR]
call stretch_read
mov word ptr [bp+SBESTC],0xffff

mov word ptr [bp+SSTRIDE],4
xor bx,bx
middle_candidate:
call stretch_score
add bx,4
cmp bx,60
jbe middle_candidate

mov ax,[bp+SBEST]
sub ax,[bp+SRPOS]
mov bx,ax
add ax,3
cmp ax,62
jbe limit_ready
mov ax,62
limit_ready:
mov [bp+SLOOP],ax
sub bx,3
jnc fine_ready
xor bx,bx
fine_ready:
mov word ptr [bp+SBESTC],0xffff
mov word ptr [bp+SSTRIDE],1
fine_candidate:
call stretch_score
inc bx
cmp bx,[bp+SLOOP]
jbe fine_candidate
xor ax,ax
search_return:
ret
stretch_score:
pusha
mov ax,[bp+SRPOS]
mov dx,[bp+SRPOS+2]
add ax,bx
adc dx,0

cmp dx,[bp+SEND+2]
ja score_done
jb within_end
cmp ax,[bp+SEND]
jae score_done
within_end:
cmp dx,[bp+SFLOOR+2]
jb score_done
ja within_floor
cmp ax,[bp+SFLOOR]
jb score_done
within_floor:
sub ax,[bp+SEXPECTED]
sbb dx,[bp+SEXPECTED+2]
jns positive_distance
neg ax
adc dx,0
neg dx
positive_distance:
or dx,dx
jnz score_done
cmp ax,256
ja score_done
mov [bp+SCAND],ax

mov ax,[bp+SSTRIDE]
cmp ax,[bp+SGATE]
je energy_cached
mov [bp+SGATE],ax
push bx
mov bx,ax
mov ax,[bp+SHOP]
xor dx,dx
div bx
mov cx,ax
shl bx,1
mov si,[bp+SREF]
xor di,di
xor dx,dx
reference_energy:
mov al,ss:[bp+si+1]
imul al
add di,ax
adc dx,0
add si,bx
loop reference_energy
mov [bp+SCOST],di
mov [bp+SCOST+2],dx
pop bx
energy_cached:
mov si,bx
shl si,1
add si,[bp+SWINPTR]
mov di,[bp+SREF]
xor ax,ax
mov [bp+SNUMERATOR],ax
mov [bp+SNUMERATOR+2],ax
mov ax,[bp+SCOST]
mov dx,[bp+SCOST+2]
mov [bp+SDENOM],ax
mov [bp+SDENOM+2],dx
mov ax,[bp+SHOP]
xor dx,dx
mov bx,[bp+SSTRIDE]
div bx
mov cx,ax
shl bx,1
score_loop:
mov al,ss:[bp+si+1]
mov ah,ss:[bp+di+1]
imul ah
cwd
add [bp+SNUMERATOR],ax
adc [bp+SNUMERATOR+2],dx
mov al,ss:[bp+si+1]
imul al
add [bp+SDENOM],ax
adc word ptr [bp+SDENOM+2],0
add si,bx
add di,bx
loop score_loop

mov ax,[bp+SNUMERATOR]
mov dx,[bp+SNUMERATOR+2]
shl ax,1
rcl dx,1
mov bx,[bp+SDENOM]
mov cx,[bp+SDENOM+2]
sub bx,ax
sbb cx,dx
mov [bp+SNUMERATOR],bx
mov [bp+SNUMERATOR+2],cx

normalize_again:
cmp word ptr [bp+SDENOM+2],0
jne normalize_shift
cmp word ptr [bp+SDENOM],32767
jbe normalized
normalize_shift:
shr word ptr [bp+SDENOM+2],1
rcr word ptr [bp+SDENOM],1
shr word ptr [bp+SNUMERATOR+2],1
rcr word ptr [bp+SNUMERATOR],1
jmp normalize_again
normalized:
mov ax,[bp+SNUMERATOR]
mov cx,[bp+SDENOM]
or cx,cx
jz silence_score
mov bx,1024
mul bx
div cx
silence_score:
mov bx,[bp+SCAND]
shr bx,3
add ax,bx
cmp ax,[bp+SBESTC]
jae score_done
mov [bp+SBESTC],ax
popa
mov ax,[bp+SRPOS]
mov dx,[bp+SRPOS+2]
add ax,bx
adc dx,0
mov [bp+SBEST],ax
mov [bp+SBEST+2],dx
ret
score_done:
popa
ret

wave_quantize16:
pusha
push es
push ss
pop es
lea di,[bp-624]
mov ax,[bp-3310]
or ax,[bp-3308]
jnz wave_present
xor ax,ax
mov cx,240
cld
rep stosw
jmp wave_done
wave_present:
lea si,[bp-7940]
cmp word ptr [bp-3302],0
jne wave_peak
mov cx,480
wave_overview:
mov ax,ss:[si]
mov es:[di],ah
add si,2
inc di
loop wave_overview
jmp wave_done
wave_peak:
xor bx,bx
mov cx,480
wave_peak_loop:
mov ax,ss:[si]
add si,2
or ax,ax
jns wave_abs
neg ax
wave_abs:
cmp ax,bx
jbe wave_peak_next
mov bx,ax
wave_peak_next:
loop wave_peak_loop
or bx,bx
jnz wave_gain
mov bx,1
wave_gain:
lea si,[bp-7940]
mov cx,480
wave_scale_loop:
mov ax,ss:[si]
add si,2
push ax
or ax,ax
jns wave_scale_abs
neg ax
wave_scale_abs:
push cx
mov cx,127
mul cx
div bx
pop cx
pop dx
or dx,dx
jns wave_positive
neg ax
wave_positive:
mov es:[di],al
inc di
loop wave_scale_loop
wave_done:
pop es
popa
retf
