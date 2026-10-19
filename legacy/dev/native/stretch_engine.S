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
mov cx,[bp+SPRIOR]
cmp [bp+PVAL],cx
je stretch_body_identity
lcall 0xf100,84
or ax,ax
js stretch_body_failed
mov ax,[bp+PNORMPEAK]
shr ax,4
cmp ax,32
jae stretch_body_gate
mov ax,32
stretch_body_gate:
mov [bp+SGATE],ax
call stretch_markers
or ax,ax
js stretch_body_failed
jmp stretch_body_allocate
stretch_body_identity:
mov word ptr [bp+SNMARK],1
mov bx,[bp+SMARKPTR]
add bx,bp
mov word ptr ss:[bx],0
mov word ptr ss:[bx+2],0
mov ax,[bp+SLEN]
mov dx,[bp+SLEN+2]
mov ss:[bx+4],ax
mov ss:[bx+6],dx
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
mov word ptr [bp+SMIDX],0
stretch_body_segment:
mov si,[bp+SMIDX]
shl si,2
add si,[bp+SMARKPTR]
mov ax,ss:[bp+si]
mov dx,ss:[bp+si+2]
mov [bp+SSTART],ax
mov [bp+SSTART+2],dx
call stretch_scale
mov [bp+SOUTSTART],ax
mov [bp+SOUTSTART+2],dx
mov [bp+PDONE],ax
mov [bp+PDONE+2],dx
mov si,[bp+SMIDX]
shl si,2
add si,[bp+SMARKPTR]
mov ax,ss:[bp+si+4]
mov dx,ss:[bp+si+6]
mov [bp+SEND],ax
mov [bp+SEND+2],dx
call stretch_scale
mov [bp+SOUTEND],ax
mov [bp+SOUTEND+2],dx
mov ax,[bp+SEND]
mov dx,[bp+SEND+2]
sub ax,[bp+SSTART]
sbb dx,[bp+SSTART+2]
mov word ptr [bp+SHOP],512
mov word ptr [bp+SSHIFT],9
or dx,dx
jnz stretch_body_hop_ready
cmp ax,32
jae stretch_body_regular_hop
mov ax,[bp+SOUTEND]
sub ax,[bp+SOUTSTART]
mov [bp+SHOP],ax
jmp stretch_body_hop_ready
stretch_body_regular_hop:
shr ax,2
stretch_body_hop_size:
cmp [bp+SHOP],ax
jbe stretch_body_hop_ready
cmp word ptr [bp+SHOP],8
je stretch_body_hop_ready
shr word ptr [bp+SHOP],1
dec word ptr [bp+SSHIFT]
jmp stretch_body_hop_size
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
mov ax,ss:[bp+si]
imul bx
push dx
push ax
mov ax,ss:[bp+di]
mov cx,[bp+SHOP]
sub cx,bx
imul cx
pop cx
add ax,cx
pop cx
adc dx,cx
mov cx,[bp+SSHIFT]
stretch_body_shift:
sar dx,1
rcr ax,1
loop stretch_body_shift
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
inc word ptr [bp+SMIDX]
mov ax,[bp+SMIDX]
cmp ax,[bp+SNMARK]
jb stretch_body_segment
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
stretch_markers:
mov word ptr [bp+PBUSY],1
mov word ptr [bp+PDONE],0
mov word ptr [bp+PDONE+2],0
mov word ptr [bp+SNMARK],1
mov bx,[bp+SMARKPTR]
add bx,bp
mov word ptr ss:[bx],0
mov word ptr ss:[bx+2],0
mov word ptr [bp+SQUIET],441
stretch_markers_chunk:
mov ax,[bp+SLEN]
mov dx,[bp+SLEN+2]
sub ax,[bp+PDONE]
sbb dx,[bp+PDONE+2]
or dx,dx
jnz stretch_markers_full
cmp ax,256
jbe stretch_markers_count
stretch_markers_full:
mov ax,256
stretch_markers_count:
mov [bp+PCOUNT],ax
mov si,PLBUF
xor di,di
lcall 0xf100,48
cmp word ptr [bp+STEREO],0
je stretch_markers_samples
mov si,PRBUF
mov di,1
lcall 0xf100,48
stretch_markers_samples:
xor si,si
xor di,di
stretch_markers_sample:
mov ax,ss:[bp+si+PLBUF]
test ax,0x8000
jz stretch_markers_left_abs
neg ax
stretch_markers_left_abs:
cmp word ptr [bp+STEREO],0
je stretch_markers_level
mov bx,ss:[bp+si+PRBUF]
test bx,0x8000
jz stretch_markers_right_abs
neg bx
stretch_markers_right_abs:
cmp ax,bx
jae stretch_markers_level
mov ax,bx
stretch_markers_level:
cmp ax,[bp+SGATE]
jb stretch_markers_quiet
cmp word ptr [bp+SQUIET],441
jb stretch_markers_active
mov ax,[bp+PDONE]
mov dx,[bp+PDONE+2]
add ax,di
adc dx,0
mov bx,[bp+SNMARK]
dec bx
shl bx,2
add bx,bp
add bx,[bp+SMARKPTR]
push ax
push dx
sub ax,ss:[bx]
sbb dx,ss:[bx+2]
or dx,dx
jnz stretch_markers_new_mark
cmp ax,441
jae stretch_markers_new_mark
pop dx
pop ax
jmp stretch_markers_active
stretch_markers_new_mark:
pop dx
pop ax
cmp word ptr [bp+SNMARK],256
jae stretch_markers_too_many
add bx,4
mov ss:[bx],ax
mov ss:[bx+2],dx
inc word ptr [bp+SNMARK]
stretch_markers_active:
mov word ptr [bp+SQUIET],0
jmp stretch_markers_next
stretch_markers_quiet:
cmp word ptr [bp+SQUIET],441
jae stretch_markers_next
inc word ptr [bp+SQUIET]
stretch_markers_next:
add si,2
inc di
cmp di,[bp+PCOUNT]
jb stretch_markers_sample
mov ax,[bp+PCOUNT]
add [bp+PDONE],ax
adc word ptr [bp+PDONE+2],0
call stretch_poll
or ax,ax
js stretch_markers_done
mov ax,[bp+PDONE]
mov dx,[bp+PDONE+2]
cmp dx,[bp+SLEN+2]
jb stretch_markers_chunk
cmp ax,[bp+SLEN]
jb stretch_markers_chunk
mov bx,[bp+SNMARK]
shl bx,2
add bx,bp
add bx,[bp+SMARKPTR]
mov ss:[bx],ax
mov ss:[bx+2],dx
xor ax,ax
stretch_markers_done:
ret
stretch_markers_too_many:
mov ax,-25
ret
stretch_search:
mov [bp+SEXPECTED],ax
mov [bp+SRPOS],ax
mov [bp+SRPOS+2],dx
sub ax,256
sbb dx,0
mov bx,[bp+SBEST]
mov cx,[bp+SBEST+2]
add bx,1
adc cx,0
jc stretch_search_floor
test dx,0x8000
jnz stretch_search_floor
cmp dx,cx
jb stretch_search_floor
ja stretch_search_base
cmp ax,bx
jae stretch_search_base
stretch_search_floor:
mov ax,bx
mov dx,cx
stretch_search_base:
push ax
push dx
mov bx,[bp+SEND]
mov cx,[bp+SEND+2]
sub bx,[bp+SHOP]
sbb cx,0
sub bx,[bp+SHOP]
sbb cx,0
pop dx
pop ax
cmp dx,cx
jb stretch_search_base_ready
ja stretch_search_end_floor
cmp ax,bx
jbe stretch_search_base_ready
stretch_search_end_floor:
mov ax,bx
mov dx,cx
stretch_search_base_ready:
mov [bp+SSEARCH],ax
mov [bp+SSEARCH+2],dx
mov word ptr [bp+SCHAN],0
mov ax,[bp+STAILLPTR]
mov [bp+SREF],ax
cmp word ptr [bp+STEREO],0
je stretch_search_reference
mov di,[bp+STAILLPTR]
mov si,[bp+STAILRPTR]
xor bx,bx
xor dx,dx
stretch_search_energy:
mov ax,ss:[bp+di]
test ax,0x8000
jz stretch_search_el
neg ax
stretch_search_el:
shr ax,6
add bx,ax
mov ax,ss:[bp+si]
test ax,0x8000
jz stretch_search_er
neg ax
stretch_search_er:
shr ax,6
add dx,ax
add si,16
add di,16
mov ax,[bp+SHOP]
shl ax,1
add ax,[bp+STAILRPTR]
cmp si,ax
jb stretch_search_energy
cmp dx,bx
jbe stretch_search_reference
mov word ptr [bp+SCHAN],1
mov ax,[bp+STAILRPTR]
mov [bp+SREF],ax
stretch_search_reference:
mov word ptr [bp+SBESTC],0xffff
mov word ptr [bp+SBESTC+2],0xffff
mov ax,[bp+SRPOS]
mov dx,[bp+SRPOS+2]
cmp dx,[bp+SSEARCH+2]
jb stretch_search_initial_floor
ja stretch_search_initial
cmp ax,[bp+SSEARCH]
jae stretch_search_initial
stretch_search_initial_floor:
mov ax,[bp+SSEARCH]
mov dx,[bp+SSEARCH+2]
stretch_search_initial:
mov [bp+SRPOS],ax
mov [bp+SRPOS+2],dx
mov cx,[bp+SHOP]
mov si,[bp+SWINPTR]
call stretch_read
xor bx,bx
call stretch_score
mov word ptr [bp+SLOOP],0
stretch_search_coarse_window:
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
stretch_search_coarse:
call stretch_score
add bx,16
cmp bx,256
jbe stretch_search_coarse
call stretch_poll
or ax,ax
js stretch_search_return
add word ptr [bp+SLOOP],256
cmp word ptr [bp+SLOOP],512
jb stretch_search_coarse_window
mov ax,[bp+SBEST]
mov dx,[bp+SBEST+2]
sub ax,15
sbb dx,0
cmp dx,[bp+SSEARCH+2]
jb stretch_search_fine_floor
ja stretch_search_fine_start
cmp ax,[bp+SSEARCH]
jae stretch_search_fine_start
stretch_search_fine_floor:
mov ax,[bp+SSEARCH]
mov dx,[bp+SSEARCH+2]
stretch_search_fine_start:
mov [bp+SRPOS],ax
mov [bp+SRPOS+2],dx
mov cx,[bp+SHOP]
add cx,30
mov si,[bp+SWINPTR]
call stretch_read
xor bx,bx
stretch_search_fine:
call stretch_score
inc bx
cmp bx,30
jbe stretch_search_fine
xor ax,ax
stretch_search_return:
ret
stretch_score:
pusha
mov ax,[bp+SRPOS]
mov dx,[bp+SRPOS+2]
add ax,bx
adc dx,0
push ax
sub ax,[bp+SEXPECTED]
jns stretch_score_distance
neg ax
stretch_score_distance:
mov [bp+SCAND],ax
pop ax
add ax,[bp+SHOP]
adc dx,0
add ax,[bp+SHOP]
adc dx,0
cmp dx,[bp+SEND+2]
ja stretch_score_outside
jb stretch_score_within
cmp ax,[bp+SEND]
jbe stretch_score_within
stretch_score_outside:
popa
ret
stretch_score_within:
mov si,bx
shl si,1
add si,[bp+SWINPTR]
mov di,[bp+SREF]
mov ax,[bp+SCAND]
mov cx,[bp+SGATE]
shr cx,1
mul cx
mov [bp+SCOST],ax
mov [bp+SCOST+2],dx
mov cx,[bp+SHOP]
nop
nop
stretch_score_sample:
mov ax,ss:[bp+si]
mov bx,ss:[bp+di]
xor ax,0x8000
xor bx,0x8000
cmp ax,bx
jae stretch_score_subtract
xchg ax,bx
stretch_score_subtract:
sub ax,bx
add [bp+SCOST],ax
adc word ptr [bp+SCOST+2],0
add si,2
add di,2
loop stretch_score_sample
mov ax,[bp+SCOST]
mov dx,[bp+SCOST+2]
cmp dx,[bp+SBESTC+2]
jb stretch_score_better
ja stretch_score_done
cmp ax,[bp+SBESTC]
jae stretch_score_done
stretch_score_better:
mov [bp+SBESTC],ax
mov [bp+SBESTC+2],dx
popa
mov ax,[bp+SRPOS]
mov dx,[bp+SRPOS+2]
add ax,bx
adc dx,0
mov [bp+SBEST],ax
mov [bp+SBEST+2],dx
ret
stretch_score_done:
popa
ret
