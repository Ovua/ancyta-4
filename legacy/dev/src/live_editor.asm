process_wait:
 call 0x6c00:0x90
 mov ax,6
 call 0xb99a:0x9c0
 or ax,ax
 jz .bpm_same
 call draw
.bpm_same:
 call 0xf080:0x760
 jnc .input
 xor ax,ax
 ret
.input:
 cmp word [bp+LSTATE],2
 je .stream
 push -1
 call 0xbde3:0x000e
 add sp,2
 ret
.stream:
 call 0xb99a:0x1000
 cmp word [bp+LSTATE],0
 jne .done
 push ax
 call draw
 pop ax
.done:
 ret

process_live_toggle:
 cmp word [bp+PAGE],9
 je process_options
 cmp word [bp+PTYPE],6
 je play_key.allowed
 cmp word [bp+REC],0
 je wait_event
 cmp word [bp+NUMCOUNT],0
 je .confirmed
 cmp word [bp+PTYPE],2
 jne process_commit_number
 mov ax,14
 call 0xb99a:0x9c0
.confirmed:
 mov word [bp+PCOMMIT],5
 mov word [bp+LAUTOPLAY],0
 jmp process_render
process_live_play:
 cmp word [bp+REC],0
 je wait_event
 cmp word [bp+PAGE],9
 je play_key.allowed
 cmp word [bp+PTYPE],6
 je play_key.allowed
 cmp word [bp+PTYPE],2
 je play_key.allowed
 cmp word [bp+PEDIT],0
 je play_key.allowed
 cmp word [bp+POUT],-1
 je .render
 cmp word [bp+PDIRTY],0
 je process_ab
.render:
 mov word [bp+LAUTOPLAY],1
 jmp process_render

live_chunk:

 mov ax,[bp+PFRAMES]
 mov dx,[bp+PFRAMES+2]
 sub ax,[bp+PDONE]
 sbb dx,[bp+PDONE+2]
 or dx,dx
 jnz .full
 cmp ax,256
 jbe .count
.full:
 mov ax,256
.count:
 mov [bp+PCOUNT],ax
 mov si,PLBUF
 xor di,di
 call process_read
 cmp word [bp+STEREO],0
 je .coefficients
 mov si,PRBUF
 mov di,1
 call process_read
.coefficients:
 cmp word [bp+LDRY],0
 jne .write
 cmp word [bp+PTYPE],4
 je .sat_coefficients
 cmp word [bp+PTYPE],5
 je .compressor_coefficients
 cmp word [bp+PTYPE],3
 jne .coefficient_ready
 mov bx,[bp+PVAL]
 dec bx
 shl bx,1
 mov ax,[cs:bx+filter_coefficients]
 mov [bp+PCOEF],ax
 jmp .coefficient_ready
.compressor_coefficients:
 mov bx,[bp+PVAL]
 shl bx,1
 push es
 mov ax,0xb99a
 mov es,ax
 mov ax,[es:bx+0x740]
 pop es
 mov [bp+PCOEF],ax
 mov bx,[bp+PATTACK]
 call time_coefficient
 mov [bp+PATTCOEF],ax
 mov bx,[bp+PRELEASE]
 call time_coefficient
 mov [bp+PRELCOEF],ax
 jmp .coefficient_ready
.sat_coefficients:
 mov ax,[bp+PMIX]
 call percent_coefficient
 mov [bp+PMIXCOEF],ax
 mov ax,[bp+POUTPUT]
 call percent_coefficient
 mov [bp+POUTCOEF],ax
 call 0xb99a:0x220
.coefficient_ready:
 cmp word [bp+PTYPE],1
 jne .samples
 mov ax,32767
 mul word [bp+PVAL]
 mov cx,100
 div cx
 mov [bp+PNORMTARGET],ax
.samples:
 mov ax,[bp+PCOUNT]
 shl ax,1
 mov [bp+LEND],ax
 xor si,si
 cmp word [bp+PTYPE],5
 je .compress
 mov ax,saturator_lookup
 cmp word [bp+PTYPE],4
 je .function
 mov ax,process_sample_inner.filter
 cmp word [bp+PTYPE],3
 je .function
 mov ax,process_sample_inner.normalize
.function:
 mov [bp+LPROC],ax
.sample:
 mov ax,[ss:bp+si+PLBUF]
 mov di,PSTATE_L
 call word [bp+LPROC]
 mov [ss:bp+si+PLBUF],ax
 cmp word [bp+STEREO],0
 je .next
 mov ax,[ss:bp+si+PRBUF]
 mov di,PSTATE_R
 call word [bp+LPROC]
 mov [ss:bp+si+PRBUF],ax
.next:
 add si,2
 cmp si,[bp+LEND]
 jb .sample
 jmp .write
.compress:
 call process_compressor_inner
 add si,2
 cmp si,[bp+LEND]
 jb .compress
.write:
 mov si,PLBUF
 xor di,di
 call process_write
 cmp word [bp+STEREO],0
 je .advance
 mov si,PRBUF
 mov di,1
 call process_write
.advance:
 mov ax,[bp+PCOUNT]
 add [bp+PDONE],ax
 adc word [bp+PDONE+2],0
 ret

process_create:
 cmp word [bp+PTYPE],6
 jne wait_event
 mov word [bp+LAUTOPLAY],0
 jmp process_render

tools_back:
 mov ax,[bp+TOOLSPARENT]
 jmp contextual_back
sounds_back:
 mov ax,[bp+SOUNDSPARENT]
contextual_back:
 mov [bp+PAGE],ax
 call stop_preview
 jmp redraw

saturator_mix:
 push ax
 call process_sample_inner.saturate
 pop bx
 cmp word [bp+PMIX],100
 je .output
 cmp word [bp+PMIX],0
 jne .mix
 mov ax,bx
 jmp .output
.mix:
 imul word [bp+PMIXCOEF]
 push dx
 push ax
 mov cx,32767
 sub cx,[bp+PMIXCOEF]
 mov ax,bx
 imul cx
 pop cx
 add ax,cx
 pop cx
 adc dx,cx
 shl ax,1
 rcl dx,1
 mov ax,dx
.output:
 cmp word [bp+POUTPUT],100
 je .done
 imul word [bp+POUTCOEF]
 shl ax,1
 rcl dx,1
 mov ax,dx
.done:
 ret

saturator_lookup:
 cmp word [bp+PMIX],0
 je saturator_mix.output
 mov bx,ax
 add bx,0x8000
 mov cx,bx
 and cx,31
 shr bx,4
 and bx,0xfffe
 call 0xb99a:0x1a0
 sub dx,ax
 push ax
 mov ax,dx
 mul cx
 shr ax,5
 shl dx,11
 or ax,dx
 pop bx
 add ax,bx
 ret
