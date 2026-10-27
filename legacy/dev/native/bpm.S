.intel_syntax noprefix
.code16
.arch i186
.section .text
.include "bpm.inc"
.include "ui_symbols.inc"
.global _start
_start:
 cmp ax,0
 je worker
 cmp ax,1
 je get_bpm
 cmp ax,2
 je manual
 cmp ax,3
 je header
 cmp ax,4
 je derived
 cmp ax,5
 je invalidate
 cmp ax,6
 je editor_poll
 cmp ax,7
 je root_delta
 cmp ax,8
 je root_numeric
 cmp ax,10
 je ensure_ready
 cmp ax,12
 je save_metadata
 cmp ax,13
 je load_metadata
 cmp ax,14
 je commit_stretch_number
 cmp ax,15
 je physical_pad_sound
 cmp ax,9
 je parameter_manual
 xor ax,ax
 retf
meta:
 and bx,127
 shl bx,4
 add bx,di
 add bx,TABLE
 ret
get_bpm:
 cmp bx,128
 jae absent
 call meta
 mov ax,es:[bx+10]
 xor dx,dx
 mov dl,es:[bx+8]
 retf
absent:
 xor ax,ax
 xor dx,dx
 retf
manual:
 mov dx,5
 jmp set_value
derived:
 mov dx,6
set_value:
 cmp bx,128
 jae absent
 cmp cx,20
 jb absent
 cmp cx,300
 ja absent
 push dx
 push cx
 call sync_record
 pop cx
 pop dx
 mov es:[bx+10],cx
 cmp dx,6
 je keep_origin
 cmp byte ptr es:[bx+8],6
 je keep_origin
 mov es:[bx+12],cx
keep_origin:
 mov es:[bx+8],dl
 inc word ptr es:[di+REV]
 mov ax,cx
 retf
sync_record:

 push ds
 push bx
 mov ax,0xa2ae
 mov ds,ax
 imul si,bx,36
 add si,0x4800
 call meta
 mov ax,[si+32]
 mov es:[bx],ax
 mov ax,[si+34]
 mov es:[bx+2],ax
 mov ax,[si+28]
 mov es:[bx+4],ax
 mov ax,[si+30]
 mov es:[bx+6],ax
 xor ax,ax
 mov al,[si+19]
 mov es:[bx+14],ax
 pop si
 pop ds
 ret
invalidate:
 cmp bx,128
 jae absent
 cmp bx,es:[di+JOB]
 jne 1f
 mov word ptr es:[di+PHASE],0
1:call meta
 mov word ptr es:[bx+8],0
 mov word ptr es:[bx+10],0
 mov word ptr es:[bx+12],0
 mov word ptr es:[bx+4],0
 mov word ptr es:[bx+6],0
 inc word ptr es:[di+REV]
 xor ax,ax
 retf
worker:
 call work
 xor ax,ax
 retf
work:
 cmp word ptr es:[di+GUARD],0
 jne work_exit
 cmp word ptr es:[di+FORCEJOB],0
 jne work_capture_ok
 cmp byte ptr [0xd0ac],0
 jne work_exit
work_capture_ok:
 cmp word ptr [0xa7ae],0
 jne work_exit
 cmp word ptr es:[di+2258],0
 jne work_exit
 push es
 push di
 lcall 0xd09d,5
 pop di
 pop es
 test ax,ax
 jnz work_exit
 mov word ptr es:[di+GUARD],1
 call monitor
 mov ax,es:[di+PHASE]
 cmp ax,1
 je envelope
 cmp ax,2
 je correlation

 mov si,es:[di+FORCEJOB]
 test si,si
 jz normal_pending
 dec si
 mov bx,si
 call meta
 cmp byte ptr es:[bx+8],1
 je begin_job
 jmp unlock
normal_pending:

 mov bx,di
 add bx,TABLE
 xor si,si
find_pending:
 cmp byte ptr es:[bx+8],1
 je begin_job
 add bx,16
 inc si
 cmp si,128
 jb find_pending
 jmp unlock
work_exit:
 ret
unlock:
 mov word ptr es:[di+GUARD],0
 ret
monitor:
 mov bx,es:[di+MONITOR]
 inc word ptr es:[di+MONITOR]
 and word ptr es:[di+MONITOR],127
 push ds
 mov ax,0xa2ae
 mov ds,ax
 mov ax,bx
 imul si,bx,36
 add si,0x4800
 call meta
 cmp byte ptr [si],0
 je empty_record
 cmp word ptr [si+30],0x100
 jae empty_record
 mov dx,[si+28]
 or dx,[si+30]
 jz empty_record
 mov dx,[si+32]
 cmp dx,es:[bx]
 jne changed_record
 mov dx,[si+34]
 cmp dx,es:[bx+2]
 jne changed_record
 mov dx,[si+28]
 cmp dx,es:[bx+4]
 jne changed_record
 mov dx,[si+30]
 cmp dx,es:[bx+6]
 jne changed_record
 xor dx,dx
 mov dl,[si+19]
 cmp dx,es:[bx+14]
 je monitor_done
changed_record:
 cmp ax,es:[di+JOB]
 jne 1f
 mov word ptr es:[di+PHASE],0
1:mov dx,[si+32]
 mov es:[bx],dx
 mov dx,[si+34]
 mov es:[bx+2],dx
 mov dx,[si+28]
 mov es:[bx+4],dx
 mov dx,[si+30]
 mov es:[bx+6],dx
 xor dx,dx
 mov dl,[si+19]
 mov es:[bx+14],dx
 mov word ptr es:[bx+8],1
 mov word ptr es:[bx+10],0
 mov word ptr es:[bx+12],0
 inc word ptr es:[di+REV]
 jmp monitor_done
empty_record:
 cmp word ptr es:[bx+4],0
 jne do_empty
 cmp word ptr es:[bx+6],0
 je monitor_done
do_empty:
 cmp ax,es:[di+JOB]
 jne 1f
 mov word ptr es:[di+PHASE],0
1:mov word ptr es:[bx+4],0
 mov word ptr es:[bx+6],0
 mov word ptr es:[bx+8],0
 mov word ptr es:[bx+10],0
 mov word ptr es:[bx+12],0
 inc word ptr es:[di+REV]
monitor_done:
 pop ds
 ret
begin_job:
 lcall 0x7400,0xd0
 mov es:[di+JOB],si
 mov ax,es:[bx]
 mov es:[di+JOBBASE],ax
 mov ax,es:[bx+2]
 mov es:[di+JOBBASE+2],ax
 mov ax,es:[bx+14]
 mov es:[di+JOBSTEREO],ax
 mov ax,es:[bx+4]
 mov dx,es:[bx+6]
 mov es:[di+JOBLEN],ax
 mov es:[di+JOBLEN+2],dx

 cmp dx,10
 ja cap_duration
 jb divide_duration
 cmp ax,50240
 jbe divide_duration
cap_duration:
 mov ax,50240
 mov dx,10
divide_duration:
 mov cx,es:[di+9020]
 div cx
 cmp ax,NMAX
 jbe 1f
 mov ax,NMAX
1:mov es:[di+NENV],ax
 cmp ax,200
 jb unknown
 mov byte ptr es:[bx+8],2
 mov word ptr es:[di+EPOS],0
 mov word ptr es:[di+PREVENG],0
 mov word ptr es:[di+ENERGY],0
 mov word ptr es:[di+ENERGY+2],0
 mov word ptr es:[di+ACTIVECOUNT],0
 mov word ptr es:[di+BEST],0
 mov word ptr es:[di+JOBPOS],0
 mov word ptr es:[di+JOBPOS+2],0
 mov word ptr es:[di+PHASE],1
 inc word ptr es:[di+RUNS]
 adc word ptr es:[di+RUNS+2],0
 jmp unlock
envelope:
 mov ax,es:[di+JOBBASE]
 mov dx,es:[di+JOBBASE+2]
 add ax,es:[di+JOBPOS]
 adc dx,es:[di+JOBPOS+2]
 call read_energy
 jc unknown
 mov es:[di+TMPENG],ax
 cmp word ptr es:[di+JOBSTEREO],0
 je energy_ready
 mov ax,es:[di+JOBBASE]
 mov dx,es:[di+JOBBASE+2]
 add ax,es:[di+JOBPOS]
 adc dx,es:[di+JOBPOS+2]
 add ax,es:[di+JOBLEN]
 adc dx,es:[di+JOBLEN+2]
 call read_energy
 jc unknown
 add ax,es:[di+TMPENG]
 shr ax,1
energy_ready:
 mov bx,ax
 sub ax,es:[di+PREVENG]
 mov es:[di+PREVENG],bx
 jbe no_onset

 shr bx,3
 sub ax,bx
 jbe no_onset
 jmp onset
no_onset:
 xor ax,ax
onset:
 cmp ax,es:[di+BEST]
 jbe 1f
 mov es:[di+BEST],ax
1:mov si,es:[di+EPOS]
 shl si,1
 add si,di
 mov es:[si+ENV],ax
 lcall 0x7400,0xe0
 inc word ptr es:[di+EPOS]
 mov ax,es:[di+EPOS]
 cmp ax,es:[di+NENV]
 jb unlock

 cmp word ptr es:[di+BEST],8
 jb unknown
 mov cx,es:[di+NENV]
 lea si,[di+ENV]
normalize_envelope:
 mov ax,es:[si]
 mov bx,255
 mul bx
 div word ptr es:[di+BEST]
 mov es:[si],ax
 cmp ax,3
 jb 1f
 inc word ptr es:[di+ACTIVECOUNT]
1:mul ax
 add es:[di+ENERGY],ax
 adc es:[di+ENERGY+2],dx
 add si,2
 loop normalize_envelope
 cmp word ptr es:[di+ACTIVECOUNT],4
 jb unknown
 mov ax,es:[di+ENERGY]
 mov dx,es:[di+ENERGY+2]
 div word ptr es:[di+NENV]
 cmp ax,1
 jbe unknown
 mov es:[di+AVGENG],ax
 mov word ptr es:[di+LAG],24
 mov word ptr es:[di+BEST],0
 mov word ptr es:[di+BESTLAG],0
 mov word ptr es:[di+SCORESUM],0
 mov word ptr es:[di+SCORESUM+2],0
 mov word ptr es:[di+PHASE],2
 jmp unlock
read_energy:

 push ax
 push es
 mov ax,0x6c00
 mov es,ax
 cmp word ptr es:[0x1d00],3
 jne 8f
 cmp word ptr es:[0x1d06],1
 jne 8f
 mov word ptr es:[0x1d06],2
 mov ax,11
 lcall 0x6c00,0x260
8:pop es
 pop ax

 push es
 push di
 push 1
 push 0
 push word ptr es:[di+9020]
 push dx
 push ax
 push es
 lea ax,[di+PCM]
 push ax
 lcall 0x6c00,0x1300
 jc energy_io_failed65
 add sp,14
 pop di
 pop es
 inc word ptr es:[di+READS]
 adc word ptr es:[di+READS+2],0
 lea si,[di+PCM]
 mov cx,es:[di+9020]
 xor bx,bx
 xor dx,dx
energy_loop:
 mov ax,es:[si]
 test ax,ax
 jns 1f
 neg ax
1:shr ax,3
 add bx,ax
 adc dx,0
 add si,2
 loop energy_loop
 mov ax,bx
 mov cx,es:[di+9020]
 div cx
 clc
 ret
energy_io_failed65:
 add sp,14
 pop di
 pop es
 stc
 ret
correlation:
 mov si,es:[di+LAG]
 mov cx,es:[di+NENV]
 sub cx,si
 mov es:[di+LCOUNT],cx
 shl si,1
 lea bx,[di+ENV]
 add si,bx
 push di
 xor di,di
 xor dx,dx

 push 0
corr_loop:
 push dx
 mov ax,es:[si]
 mul word ptr es:[bx]
 add di,ax
 pop ax
 adc dx,ax
 add bx,2
 add si,2
 loop corr_loop
 pop ax
 mov ax,di
 pop di
 div word ptr es:[di+LCOUNT]
 mov bx,es:[di+LAG]
 shl bx,1
 add bx,di
 mov es:[bx+SCORES],ax
 add es:[di+SCORESUM],ax
 adc word ptr es:[di+SCORESUM+2],0

 cmp ax,es:[di+BEST]
 jbe corr_next
 mov es:[di+BEST],ax
 mov ax,es:[di+LAG]
 mov es:[di+BESTLAG],ax
corr_next:
 inc word ptr es:[di+LAG]
 cmp word ptr es:[di+LAG],151
 jbe unlock
 jmp finish
finish:

 mov bx,di
 add bx,SCORES+50
 mov dx,es:[bx-2]
 mov cx,126
smooth_lags:
 mov ax,es:[bx]
 mov si,ax
 shr dx,2
 shr ax,1
 add ax,dx
 mov dx,es:[bx+2]
 shr dx,2
 add ax,dx
 mov es:[bx],ax
 mov dx,si
 add bx,2
 loop smooth_lags
 mov word ptr es:[di+9008],0
 mov word ptr es:[di+9010],0
 mov word ptr es:[di+BEST],0
 mov cx,25
choose_comb:
 mov bx,cx
 shl bx,1
 add bx,di
 mov ax,es:[bx+SCORES]
 cmp ax,es:[bx+SCORES-2]
 jb next_comb
 cmp ax,es:[bx+SCORES+2]
 jbe next_comb
 push ax
 xor dx,dx
 mov si,cx
 shl si,1
 cmp si,150
 ja comb_ready
 call harmonic_peak
 shr bx,1
 add ax,bx
 adc dx,0
 add si,cx
 cmp si,150
 ja comb_ready
 call harmonic_peak
 shr bx,2
 add ax,bx
 adc dx,0
comb_ready:
 pop bx

 call octave_margin
 jc next_comb
 cmp dx,es:[di+9010]
 jb next_comb
 ja better_comb
 cmp ax,es:[di+9008]
 jbe next_comb
better_comb:
 mov es:[di+9008],ax
 mov es:[di+9010],dx
 mov es:[di+BEST],bx
 mov es:[di+BESTLAG],cx
next_comb:
 inc cx
 cmp cx,150
 jbe choose_comb
 mov ax,es:[di+BEST]
 cmp ax,1
 jbe unknown
 mov cx,100
 mul cx
 div word ptr es:[di+AVGENG]
 cmp ax,12
 jb unknown
 cmp ax,20
 jae confidence_ok
 cmp word ptr es:[di+ACTIVECOUNT],8
 jb unknown
 push ax
 mov ax,es:[di+BESTLAG]
 shl ax,2
 cmp ax,es:[di+NENV]
 pop ax
 ja unknown
confidence_ok:
 cmp ax,100
 jbe 1f
 mov ax,100
1:mov es:[di+GOOD],ax
 mov ax,es:[di+SCORESUM]
 mov dx,es:[di+SCORESUM+2]
 mov cx,128
 div cx
 mov dx,ax
 shr dx,1
 add ax,dx
 cmp es:[di+BEST],ax
 jbe unknown
 mov bx,es:[di+BESTLAG]
 cmp bx,25
 jb unknown
 cmp bx,150
 ja unknown
 mov ax,bx
 mov cx,3
 mul cx
 cmp ax,es:[di+NENV]
 ja unknown
 call refine_harmonic
 shl bx,1
 add bx,di
 mov ax,es:[bx+SCORES+2]
 sub ax,es:[bx+SCORES-2]
 mov cx,128
 imul cx
 push dx
 push ax
 mov cx,es:[bx+SCORES]
 shl cx,1
 sub cx,es:[bx+SCORES-2]
 sub cx,es:[bx+SCORES+2]
 pop ax
 pop dx
 jcxz no_refine
 idiv cx
 cmp ax,128
 jle 1f
 mov ax,128
1:cmp ax,-128
 jge refined
 mov ax,-128
 jmp refined
no_refine:
 xor ax,ax
refined:
 mov cx,es:[di+LCOUNT]
 shl cx,8
 add cx,ax
 mov ax,cx
 xor dx,dx
 div word ptr es:[di+TMPENG]
 mov cx,ax
 mov ax,cx
 shr ax,1
 xor dx,dx
 add ax,0x7000
 adc dx,0x17

 div cx
 cmp ax,20
 jb unknown
 cmp ax,300
 ja unknown
 mov cx,ax
 mov bx,es:[di+JOB]
 call meta

 cmp byte ptr es:[bx+8],2
 jne finish_clear
 mov es:[bx+10],cx
 mov es:[bx+12],cx
 mov byte ptr es:[bx+8],3
 mov ax,es:[di+GOOD]
 mov es:[bx+9],al
 jmp finish_clear
unknown:
 mov bx,es:[di+JOB]
 call meta
 cmp byte ptr es:[bx+8],5
 je finish_clear
 cmp byte ptr es:[bx+8],6
 je finish_clear
 mov word ptr es:[bx+8],4
 mov word ptr es:[bx+10],0
finish_clear:
 mov word ptr es:[di+PHASE],0
 inc word ptr es:[di+REV]
 jmp unlock
harmonic_peak:
 push si
 shl si,1
 add si,di
 mov bx,es:[si+SCORES]
 cmp bx,es:[si+SCORES-2]
 jae 1f
 mov bx,es:[si+SCORES-2]
1:cmp bx,es:[si+SCORES+2]
 jae 2f
 mov bx,es:[si+SCORES+2]
2:pop si
 ret
editor_poll:
 cmp word ptr ss:[bp-5342],0
 jne editor_unchanged
 mov bx,ss:[bp-4]
 cmp bx,128
 jae editor_unchanged
 cmp byte ptr [0xd0ac],0
 jne editor_poll_cached
 cmp word ptr ss:[bp-10],9
 je editor_poll_cached
 cmp word ptr ss:[bp-10],10
 je editor_poll_cached

 cmp word ptr es:[di+PHASE],0
 je 2f
 cmp es:[di+JOB],bx
 je 2f
 push bx
 mov bx,es:[di+JOB]
 call meta
 cmp byte ptr es:[bx+8],2
 jne 1f
 mov byte ptr es:[bx+8],1
1:mov word ptr es:[di+PHASE],0
 pop bx
2:push word ptr es:[di+MONITOR]
 mov es:[di+MONITOR],bx
 inc bx
 mov es:[di+FORCEJOB],bx
 call work
 mov word ptr es:[di+FORCEJOB],0
 pop word ptr es:[di+MONITOR]
editor_poll_cached:
 mov bx,ss:[bp-4]
 cmp bx,128
 jae editor_unchanged
 call meta
 mov ax,es:[bx+10]
 xor dx,dx
 mov dl,es:[bx+8]
 cmp word ptr ss:[bp-3356],0
 jne no_sync_source
 cmp word ptr ss:[bp-5298],2
 jne no_sync_source

no_sync_source:
 cmp ax,ss:[bp-8020]
 jne editor_changed
 cmp dx,ss:[bp-8022]
 je editor_unchanged
editor_changed:
 mov ss:[bp-8020],ax
 mov ss:[bp-8022],dx
 mov ax,1
 retf
editor_unchanged:
 xor ax,ax
 retf
root_delta:

 mov bx,ss:[bp-4]
 call meta
 mov ax,es:[bx+10]
 cmp si,1
 jne 1f
 shr ax,1
 jmp root_bound
1:cmp si,2
 jne 2f
 shl ax,1
 jmp root_bound
2:add ax,cx
root_bound:
 cmp ax,20
 jge 1f
 mov ax,20
1:cmp ax,300
 jle 2f
 mov ax,300
2:mov cx,ax
 mov bx,ss:[bp-4]
 jmp manual
parameter_manual:
 cmp word ptr ss:[bp-5298],2
 jne absent
 cmp si,-5476
 jne absent
 mov bx,ss:[bp-4]
 mov cx,ss:[bp-5476]
 cmp word ptr ss:[bp-5300],0
 jne parameter_manual_ready
 mov ss:[bp-5300],cx
parameter_manual_ready:
 mov ax,1
 retf
root_numeric:
 mov ax,cx
 jmp root_bound
header:
 mov bx,ss:[bp-4]
 cmp bx,128
 jae absent
 call meta
 mov cx,es:[bx+10]
 xor dx,dx
 mov dl,es:[bx+8]
 push dx
 push cx
 mov si,offset label_bpm
 mov bx,108
 mov dx,2
 call text
 pop ax
 cmp word ptr ss:[bp-8],11
 jne stored_number
 cmp word ptr ss:[bp-3356],0
 je stored_number
 mov ax,ss:[bp-3354]
stored_number:
 test ax,ax
 jz no_number
 call number
 jmp draw_state
no_number:
 mov si,offset unavailable
 call text
draw_state:
 pop ax
 cmp word ptr ss:[bp-3302],0
 jne header_focus
 mov bx,162
 mov si,offset pending
 cmp ax,3
 je state_auto
 cmp ax,5
 je state_manual
 cmp ax,6
 je state_target
 cmp ax,4
 je state_unknown
 cmp ax,0
 je state_unknown
 jmp state_print
state_auto:
 mov si,offset automatic
 push bx
 mov bx,ss:[bp-4]
 call meta
 cmp byte ptr es:[bx+9],20
 pop bx
 jae state_print
 mov si,offset estimated
 jmp state_print
state_manual:mov si,offset manual_s
 jmp state_print
state_target:mov si,offset target_s
 jmp state_print
state_unknown:mov si,offset unavailable
state_print:
 mov dx,2
 call text
header_focus:
 cmp word ptr ss:[bp-8],11
 jne header_return

 mov bx,108
 mov dx,1
 mov cx,54
 mov ax,9
 lcall 0xf100,UI_INVERT
header_return:
 xor ax,ax
 retf
text:
 mov al,cs:[si]
 inc si
 test al,al
 jz text_done
 call glyph
 add bx,6
 jmp text
text_done:ret
number:
 mov cx,10
 xor dx,dx
 div cx
 push dx
 xor dx,dx
 div cx
 test ax,ax
 jz num_tens
 push dx
 add al,48
 mov dx,2
 call glyph
 add bx,6
 pop dx
num_tens:
 mov al,dl
 add al,48
 mov dx,2
 call glyph
 add bx,6
 pop ax
 add al,48
 call glyph
 add bx,6
 ret
glyph:
 pusha
 push es
 mov si,0xf100
 mov es,si
 and ax,255
 sub ax,32
 imul si,ax,7
 add si,UI_FONT
 mov cx,7
row:
 push cx
 mov al,es:[si]
 inc si
 mov cx,5
 push bx
bitloop:
 test al,16
 jz no_pixel
 push ax
 push si
 push cx
 mov si,bx
 and si,7
 mov cx,si
 mov ah,1
 shl ah,cl
 mov si,bx
 shr si,3
 push ax
 imul ax,dx,30
 add si,ax
 pop ax
 add si,bp
 or ss:[si-3260],ah
 pop cx
 pop si
 pop ax
no_pixel:
 shl al,1
 inc bx
 loop bitloop
 pop bx
 inc dx
 pop cx
 loop row
 pop es
 popa
 ret
label_bpm:.asciz "BPM:"
unavailable:.asciz "--"
pending:.asciz "SCAN"
automatic:.asciz "AUTO"
estimated:.asciz "EST"
manual_s:.asciz "MAN"
target_s:.asciz "SET"

ensure_ready:
 jmp get_bpm
 cmp bx,128
 jae absent
 cmp word ptr [0xa7ae],0
 jne get_bpm
 cmp word ptr es:[di+GUARD],0
 jne get_bpm
 push bp
 mov bp,sp
 sub sp,8
 mov ss:[bp-2],bx
 mov ss:[bp-4],cx
 mov word ptr ss:[bp-6],0
 mov word ptr ss:[bp-8],1900

 push word ptr es:[di+MONITOR]
 mov es:[di+MONITOR],bx
 call monitor
 pop word ptr es:[di+MONITOR]
 mov bx,ss:[bp-2]
 call meta
 mov al,es:[bx+8]
 cmp al,1
 je ensure_work
 cmp al,2
 jne ensure_done
ensure_work:

 cmp word ptr es:[di+PHASE],0
 je ensure_prioritized
 mov ax,es:[di+JOB]
 cmp ax,ss:[bp-2]
 je ensure_prioritized
 mov bx,ax
 call meta
 cmp byte ptr es:[bx+8],2
 jne 1f
 mov byte ptr es:[bx+8],1
1:mov word ptr es:[di+PHASE],0
ensure_prioritized:
 mov ax,ss:[bp-2]
 inc ax
 mov es:[di+FORCEJOB],ax

 pusha
 push es
 lcall 0xd09f,3
 pop es
 popa
ensure_loop:
 call work
 mov bx,ss:[bp-2]
 call meta
 cmp byte ptr es:[bx+8],1
 je ensure_next
 cmp byte ptr es:[bx+8],2
 jne ensure_complete
ensure_next:
 cmp word ptr ss:[bp-4],0
 je ensure_no_overlay
 mov ax,ss:[bp-8]
 test ax,31
 jnz ensure_no_overlay
 mov word ptr ss:[bp-6],1
 call progress_overlay
ensure_no_overlay:
 dec word ptr ss:[bp-8]
 jnz ensure_loop
ensure_complete:
 mov word ptr es:[di+FORCEJOB],0
ensure_done:
 mov bx,ss:[bp-2]
 call meta
 mov ax,es:[bx+10]
 xor dx,dx
 mov dl,es:[bx+8]
 cmp word ptr ss:[bp-6],0
 je ensure_return
 mov dx,0x8000
ensure_return:
 mov sp,bp
 pop bp
 retf

progress_overlay:
 pusha
 push ds
 push es
 mov ax,0x7a00
 mov es,ax
 mov di,3840
 xor ax,ax
 mov cx,960
 cld
 rep stosw
 xor bx,bx
 mov di,4183
 mov cx,16
pad_icon:
 push cx
 push di
 mov dl,0x7f
 mov ax,es:[PROGRESS_TICK]
 and ax,15
 cmp ax,bx
 je pad_fill
 mov dl,0x41
pad_fill:
 mov byte ptr es:[di],0x7f
 add di,30
 mov cx,5
pad_middle:
 mov es:[di],dl
 add di,30
 loop pad_middle
 mov byte ptr es:[di],0x7f
 pop di
 inc bx
 inc di
 test bx,3
 jnz pad_next
 add di,236
pad_next:
 pop cx
 loop pad_icon
 inc word ptr es:[PROGRESS_TICK]

 mov ax,0xf100
 mov ds,ax
 mov si,offset progress_label
 mov bx,90
progress_char:
 mov al,cs:[si]
 inc si
 test al,al
 jz progress_send
 push si
 and ax,255
 sub ax,32
 imul si,ax,7
 add si,UI_FONT
 mov dx,44
 mov cx,7
progress_row:
 push cx
 mov al,[si]
 inc si
 push bx
 mov cx,5
progress_bit:
 test al,16
 jz progress_nextbit
 push ax
 push cx
 mov di,bx
 shr di,3
 mov ax,dx
 imul ax,ax,30
 add di,ax
 add di,3840
 mov cx,bx
 and cx,7
 mov al,1
 shl al,cl
 or es:[di],al
 pop cx
 pop ax
progress_nextbit:
 shl al,1
 inc bx
 loop progress_bit
 pop bx
 inc dx
 pop cx
 loop progress_row
 pop si
 add bx,6
 jmp progress_char
progress_send:
 call progress_g_tail
 call lcd_byte
 mov ax,0x0107
 call lcd_byte
 mov ax,0x021d
 call lcd_byte
 mov ax,0x033f
 call lcd_byte
 mov ax,0x0800
 call lcd_byte
 mov ax,0x0900
 call lcd_byte
 mov ax,0x0a00
 call lcd_byte
 mov ax,0x0b00
 call lcd_byte
 mov di,3840
 mov cx,1920
progress_send_byte:
 mov al,es:[di]
 mov ah,0x0c
 call lcd_byte
 inc di
 loop progress_send_byte
 pop es
 pop ds
 popa
 ret
lcd_byte:
 lcall 0xb99a,0xfc8
 ret
progress_label:.asciz "Processing"

save_metadata:
 push cx
 call sync_record
 pop cx
 mov dx,cx
 mov si,bx
 mov word ptr es:[TRAILER+0],0x4e41
 mov word ptr es:[TRAILER+2],0x5943
 mov word ptr es:[TRAILER+4],0x5042
 mov word ptr es:[TRAILER+6],0x314d
 mov ax,es:[si+10]
 mov es:[TRAILER+8],ax
 mov ax,es:[si+12]
 mov es:[TRAILER+10],ax
 mov ax,es:[si+8]
 mov es:[TRAILER+12],ax
 mov ax,es:[si+14]
 mov es:[TRAILER+14],ax
 mov ax,es:[si+4]
 mov es:[TRAILER+16],ax
 mov ax,es:[si+6]
 mov es:[TRAILER+18],ax
 call trailer_crc
 mov es:[TRAILER+20],ax
 mov word ptr es:[TRAILER+22],0xa55a
 push 24
 push dx
 push es
 push TRAILER
 lcall 0xcf0c,0x96
 add sp,8
 retf
load_metadata:
 push cx
 push bx
 push es
 push di
 push 24
 push cx
 push es
 push TRAILER
 lcall 0xcf0c,0x73
 add sp,8
 pop di
 pop es
 pop bx
 pop cx
 test ax,ax
 jnz load_legacy
 lcall 0x7400,0x70
 cmp word ptr es:[TRAILER+0],0x4e41
 jne load_legacy
 cmp word ptr es:[TRAILER+2],0x5943
 jne load_legacy
 cmp word ptr es:[TRAILER+4],0x5042
 jne load_legacy
 cmp word ptr es:[TRAILER+6],0x314d
 jne load_legacy
 cmp word ptr es:[TRAILER+22],0xa55a
 jne load_legacy
 push bx
 call trailer_crc
 pop bx
 cmp ax,es:[TRAILER+20]
 jne load_legacy
 push bx
 call sync_record
 mov ax,es:[bx+4]
 cmp ax,es:[TRAILER+16]
 jne load_invalid
 mov ax,es:[bx+6]
 cmp ax,es:[TRAILER+18]
 jne load_invalid
 mov ax,es:[bx+14]
 cmp ax,es:[TRAILER+14]
 jne load_invalid
 mov ax,es:[TRAILER+12]
 cmp ah,100
 ja load_invalid
 cmp al,3
 jb load_invalid
 cmp al,6
 ja load_invalid

 cmp al,3
 je load_invalid
 mov cx,es:[TRAILER+8]
 cmp al,4
 je load_unknown
 cmp cx,20
 jb load_invalid
 cmp cx,300
 ja load_invalid
 jmp load_origin
load_unknown:
 test cx,cx
 jnz load_invalid

 jmp load_invalid
load_origin:
 mov dx,es:[TRAILER+10]
 test dx,dx
 jz load_accept
 cmp dx,20
 jb load_invalid
 cmp dx,300
 ja load_invalid
load_accept:
 mov es:[bx+8],ax
 mov es:[bx+10],cx
 mov es:[bx+12],dx
 inc word ptr es:[REV]
 pop bx
 xor ax,ax
 retf
load_invalid:

 mov word ptr es:[bx+8],1
 mov word ptr es:[bx+10],0
 mov word ptr es:[bx+12],0
 pop bx
load_legacy:

 xor cx,cx
 jmp ensure_ready
trailer_crc:
 push bx
 push cx
 push dx
 push si
 mov ax,0xffff
 mov si,TRAILER
 mov bx,20
crc_byte:
 mov dl,es:[si]
 xor ah,dl
 mov cx,8
crc_bit:
 shl ax,1
 jnc crc_next
 xor ax,0x1021
crc_next:
 loop crc_bit
 inc si
 dec bx
 jnz crc_byte
 pop si
 pop dx
 pop cx
 pop bx
 ret

native_keep:

 lcall 0xd0c0,0x086f
 pusha
 push ds
 push es
 xor bx,bx
 mov bl,[0x563d]
 mov ax,5
 lcall 0xb99a,0x09c0
 pop es
 pop ds
 popa
 retf
native_save_entry:
 push bp
 mov bp,sp
 sub sp,0x20
 pusha
 push ds
 push es
 mov bx,ss:[bp+6]
 xor cx,cx
 mov ax,10
 lcall 0xb99a,0x09c0
 pop es
 pop ds
 popa
 ljmp 0xe905,0x004f
native_save_close:
 push bp
 mov bp,sp
 sub sp,2
 push bx
 push cx
 push dx
 push si
 push di
 push es
 push ds
 mov si,ss:[bp]
 mov bx,ss:[si+6]
 mov cx,ss:[bp+6]
 mov ax,12
 lcall 0xb99a,0x09c0
 mov ss:[bp-2],ax
 test ax,ax
 jnz 1f
 mov bx,ss:[si+6]
 mov cx,ss:[bp+6]
 lcall 0x7400,0x60
 mov ss:[bp-2],ax
1:
 push word ptr ss:[bp+6]
 lcall 0xcee6,0x86
 add sp,2
 cmp word ptr ss:[bp-2],0
 je save_close_ok
 mov ax,ss:[bp-2]
save_close_ok:
 pop ds
 pop es
 pop di
 pop si
 pop dx
 pop cx
 pop bx
 leave
 retf
native_load_success:
 pusha
 push ds
 push es
 mov bx,ss:[bp-2]
 mov cx,ss:[bp+0xa]
 mov ax,13
 lcall 0xb99a,0x09c0
 pop es
 pop ds
 popa
 xor ax,ax
 pop di
 pop si
 leave
 retf

commit_stretch_number:
 mov ax,ss:[bp-3354]
 cmp ax,20
 jge 1f
 mov ax,20
1:cmp ax,300
 jle 2f
 mov ax,300
2:mov word ptr ss:[bp-3356],0
 mov word ptr ss:[bp-92],0
 mov word ptr ss:[bp-5340],1
 cmp word ptr ss:[bp-5302],1
 je commit_source_number
 mov ss:[bp-5300],ax
 mov word ptr ss:[bp-5462],1
 retf
commit_source_number:
 mov ss:[bp-5476],ax
 cmp word ptr ss:[bp-5300],0
 jne 3f
 mov ss:[bp-5300],ax
3:mov word ptr ss:[bp-5462],1
 retf

physical_pad_sound:
 xor ax,ax
 mov al,[0xd6ac]
 and ax,15
 xor dx,dx
 mov dl,[0xd6a2]
 add ax,dx
 push ax
 lcall 0xd9f2,0x000c
 add sp,2
 cmp ax,35
 jb physical_pad_none
 cmp ax,98
 ja physical_pad_none
 push ax
 push ss
 lea dx,[bp-1340]
 push dx
 push ax
 lcall 0xc887,0x093b
 add sp,6
 pop dx
 and ax,255
 jz physical_pad_none
 dec ax
 cmp ax,ss:[bp-6]
 jae physical_pad_none
 mov ss:[bp-5466],dx
 mov word ptr ss:[bp-3300],1

 mov bx,bp
 add bx,ax
 xor dx,dx
 mov dl,ss:[bx-1340]
 retf
physical_pad_none:
 mov ax,0xffff
 retf

progress_g_tail:
 or byte ptr es:[3840+51*30+18],14
 mov ax,0x0032
 ret
.include "trim.S"

.include "grid.S"
