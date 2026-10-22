.intel_syntax noprefix
.code16
.arch i186
.section .text
.include "bridge.inc"
.include "stub_symbols.inc"
.global _start
_start:
 jmp init36
.org 16
 jmp dispatch
init36:
 mov word ptr [bp+PBUSY],1
 mov word ptr [bp+PCANCEL],0
 mov word ptr [bp+PDONE],0
 mov word ptr [bp+PDONE+2],0
 mov word ptr [bp-6830],0
 lcall 0xb99a,ST_gate_draw
 mov ax,[0xd69f]
 mov [bp-7452],ax

 mov ax,[bp+STEREO]
 mov [bp+INSTEREO],ax
 mov ax,[bp+PFRAMES]
 mov dx,[bp+PFRAMES+2]
 mov [bp+OUTLEN],ax
 mov [bp+OUTLEN+2],dx
 mov ax,[bp+POUTBASE]
 mov dx,[bp+POUTBASE+2]
 mov [bp+OUTBASE],ax
 mov [bp+OUTBASE+2],dx
 mov ax,[bp+PRI]
 mov bx,[bp+TGT]
 or ax,ax
 jz invalid
 or bx,bx
 jz invalid
 mov cx,ax
 shl cx,1
 cmp bx,cx
 ja invalid
 shl bx,1
 cmp bx,ax
 jb invalid
 mov ax,[bp+EN]
 mov dx,[bp+EN+2]
 sub ax,[bp+ST]
 sbb dx,[bp+ST+2]
 add ax,1
 adc dx,0
 mov [bp+INLEN],ax
 mov [bp+INLEN+2],dx
 or dx,dx
 jnz 1f
 cmp ax,441
 jb invalid
1: mov cx,[bp+PRI]
 lcall 0xb99a,ST_gate_mul
 mov cx,[bp+TGT]
 lcall 0xb99a,ST_gate_div
 cmp dx,63
 ja invalid

 test dx,dx
 jnz .output_length_valid
 cmp ax,441
 jb invalid
.output_length_valid:
 mov [bp+OUTLEN],ax
 mov [bp+OUTLEN+2],dx
 mov [bp+PFRAMES],ax
 mov [bp+PFRAMES+2],dx
 mov ax,[bp+STEREO]
 mov [bp+INSTEREO],ax
 lcall 0xb99a,ST_gate_alloc
 or ax,ax
 js fail_ax
 mov [bp+OUTID],ax
 mov [bp+POUT],ax
 mov ax,[bp+POUTBASE]
 mov dx,[bp+POUTBASE+2]
 mov [bp+OUTBASE],ax
 mov [bp+OUTBASE+2],dx
 mov ax,[bp+PINBASE]
 mov dx,[bp+PINBASE+2]
 mov [bp+INBASE],ax
 mov [bp+INBASE+2],dx
 mov ax,[bp+OUTLEN]
 mov dx,[bp+OUTLEN+2]
 cmp word ptr [bp+INSTEREO],0
 je 2f
 shl ax,1
 rcl dx,1
2: shl ax,1
 rcl dx,1
 add ax,0x8000
 adc dx,2
 mov [bp+TMPLEN],ax
 mov [bp+TMPLEN+2],dx
 mov [bp+PFRAMES],ax
 mov [bp+PFRAMES+2],dx
 mov word ptr [bp+STEREO],0
 lcall 0xb99a,ST_gate_alloc
 or ax,ax
 js fail_ax
 mov [bp+TMPID],ax
 mov ax,[bp+POUTBASE]
 mov dx,[bp+POUTBASE+2]
 mov [bp+TMPBASE],ax
 mov [bp+TMPBASE+2],dx
 add ax,0x8000
 adc dx,2
 mov [bp+HBASE],ax
 mov [bp+HBASE+2],dx
 mov ax,[bp+HBASE]
 mov dx,[bp+HBASE+2]
 mov [bp+RBASE],ax
 mov [bp+RBASE+2],dx
 mov ax,[bp+PINBASE]
 mov dx,[bp+PINBASE+2]
 mov [bp+INBASE],ax
 mov [bp+INBASE+2],dx
 call refresh_output_base
 call restore_output_fields
 mov word ptr [bp+PBUSY],1
 mov word ptr [bp+PCANCEL],0
 mov word ptr [bp+PDONE],0
 mov word ptr [bp+PDONE+2],0
 mov word ptr [bp+REQUEST],0
 call backup_memory
 mov word ptr [bp+BACKED],1

 xor ax,ax
 lcall 0xb99a,ST_far_mapbank
 mov ax,0x2000
 mov es,ax
 xor ax,ax
 xor di,di
 mov cx,2048
 cld
 rep stosw
 mov ax,ss
 mov es:[0x20],ax
 mov es:[0x22],bp
 mov es:[0x24],sp
 mov [bp+ORIGSP],sp
 mov ax,[bp+INLEN]
 mov dx,[bp+INLEN+2]
 mov es:[0x40],ax
 mov es:[0x42],dx
 mov ax,[bp+OUTLEN]
 mov dx,[bp+OUTLEN+2]
 mov es:[0x44],ax
 mov es:[0x46],dx
 mov ax,[bp+INSTEREO]
 inc ax
 mov es:[0x48],ax
 mov ax,[bp+PRI]
 mov es:[0x4c],ax
 mov ax,[bp+TGT]
 mov es:[0x50],ax
 mov ax,[bp+INBASE]
 mov dx,[bp+INBASE+2]
 mov es:[384],ax
 mov es:[386],dx
 mov ax,[bp+OUTBASE]
 mov dx,[bp+OUTBASE+2]
 mov es:[388],ax
 mov es:[390],dx
 mov ax,[bp+TMPBASE]
 mov dx,[bp+TMPBASE+2]
 mov es:[392],ax
 mov es:[394],dx
 mov ax,[bp+RBASE]
 mov dx,[bp+RBASE+2]
 mov es:[396],ax
 mov es:[398],dx
 mov ax,[bp+LEN]
 mov dx,[bp+LEN+2]
 mov es:[400],ax
 mov es:[402],dx
 lcall 0xb99a,ST_far_full
 mov ax,0x2000
 cli
 mov ds,ax
 mov ss,ax
 mov sp,0xff00
 xor bp,bp
 sti
 ljmp 0x1000,0x100
invalid:
 mov ax,-9
fail_ax:
 mov [bp+STATUS],ax
 jmp cleanup
refresh_output_base:
 mov ax,[bp+OUTID]
 cmp ax,128
 jae .base_done
 mov cx,36
 mul cx
 mov bx,ax
 add bx,0x4800
 mov ax,0xa2ae
 mov es,ax
 mov ax,es:[bx+32]
 mov dx,es:[bx+34]
 mov [bp+OUTBASE],ax
 mov [bp+OUTBASE+2],dx
.base_done:
 ret
restore_output_fields:
 mov ax,[bp+INSTEREO]
 mov [bp+STEREO],ax
 mov ax,[bp+OUTLEN]
 mov dx,[bp+OUTLEN+2]
 mov [bp+PFRAMES],ax
 mov [bp+PFRAMES+2],dx
 mov ax,[bp+OUTBASE]
 mov dx,[bp+OUTBASE+2]
 mov [bp+POUTBASE],ax
 mov [bp+POUTBASE+2],dx
 mov ax,[bp+OUTID]
 mov [bp+POUT],ax
 ret

backup_memory:
 mov word ptr [bp+BKBANK],0
.bank:
 mov word ptr [bp+BKOFF],0
.chunk:
 cmp word ptr [bp+REQUEST],0
 jne .restore
 mov ax,[bp+BKBANK]
 lcall 0xb99a,ST_far_mapbank
 push ds
 mov ax,0x2000
 mov ds,ax
 push ss
 pop es
 mov si,ss:[bp+BKOFF]
 shl si,1
 lea di,[bp+IO_BUFFER]
 mov cx,1024
 cld
 rep movsw
 pop ds
 lcall 0xb99a,ST_far_original
 call backup_dma
 jmp .advance
.restore:
 call backup_dma
 mov ax,[bp+BKBANK]
 lcall 0xb99a,ST_far_mapbank
 push ds
 push ss
 pop ds
 mov ax,0x2000
 mov es,ax
 lea si,[bp+IO_BUFFER]
 mov di,[bp+BKOFF]
 shl di,1
 mov cx,1024
 cld
 rep movsw
 pop ds
 lcall 0xb99a,ST_far_original
.advance:
 add word ptr [bp+BKOFF],1024
 cmp word ptr [bp+BKOFF],0x8000
 jb .chunk
 inc word ptr [bp+BKBANK]
 cmp word ptr [bp+BKBANK],5
 jb .bank
 ret
backup_dma:
 mov ax,[bp+BKBANK]
 xor dx,dx
 mov bx,ax
 shr dx,1
 shr bx,1
 shl ax,15
 mov dx,bx
 add ax,[bp+BKOFF]
 adc dx,0
 add ax,[bp+TMPBASE]
 adc dx,[bp+TMPBASE+2]
 push word ptr [bp+REQUEST]
 push 0
 push 1024
 push dx
 push ax
 push ss
 lea ax,[bp+IO_BUFFER]
 push ax
 lcall 0xb99a,ST_gate_dma
 add sp,14
 ret

dispatch:
 cmp word ptr [bp+REQUEST],9
 je engine_done
 cmp word ptr [bp+REQUEST],3
 je poll_request
 mov ax,[bp+ARGS]
 cmp ax,4
 ja bad_io
 cmp word ptr [bp+ARGS+2],0
 jne bad_io
 mov bx,[bp+ARGS+4]
 cmp bx,[bp+INSTEREO]
 ja bad_io
 mov cx,[bp+ARGS+12]
 or cx,cx
 jz bad_io
 cmp cx,512
 ja bad_io
 cmp word ptr [bp+ARGS+14],0
 jne bad_io
 mov si,[bp+ARGS+16]
 cmp si,15872
 ja bad_io

 mov ax,[bp+ARGS+8]
 mov dx,[bp+ARGS+10]
 cmp word ptr [bp+ARGS],4
 je .cache_stride
 cmp word ptr [bp+ARGS],2
 jae .out_stride
 mov si,[bp+INLEN]
 mov di,[bp+INLEN+2]
 jmp .bounds
.cache_stride:
 xor si,si
 mov di,1
 jmp .bounds
.out_stride:
 mov si,[bp+OUTLEN]
 mov di,[bp+OUTLEN+2]
.bounds:
 add ax,cx
 adc dx,0
 cmp dx,di
 ja bad_io
 jb .valid
 cmp ax,si
 ja bad_io
.valid:
 mov ax,[bp+ARGS+8]
 mov dx,[bp+ARGS+10]
 cmp word ptr [bp+ARGS],0
 jne .stride_ready
 mov si,[bp+LEN]
 mov di,[bp+LEN+2]
.stride_ready:
 or bx,bx
 jz .channel_ready
 add ax,si
 adc dx,di
.channel_ready:
 mov bx,[bp+ARGS]
 cmp bx,0
 je .source_address
 cmp bx,3
 je .dest_address
 shl ax,1
 rcl dx,1
 cmp bx,1
 je .harm_address
 cmp bx,4
 jne .residual_address
 mov si,[bp+OUTLEN]
 mov di,[bp+OUTLEN+2]
 cmp word ptr [bp+INSTEREO],0
 je .cache_mono
 shl si,1
 rcl di,1
.cache_mono:
 shl si,1
 rcl di,1
 add ax,si
 adc dx,di
.residual_address:
 add ax,[bp+RBASE]
 adc dx,[bp+RBASE+2]
 jmp .address_ready
.harm_address:
 add ax,[bp+HBASE]
 adc dx,[bp+HBASE+2]
 jmp .address_ready
.source_address:
 add ax,[bp+INBASE]
 adc dx,[bp+INBASE+2]
 jmp .address_ready
.dest_address:
 add ax,[bp+OUTBASE]
 adc dx,[bp+OUTBASE+2]
.address_ready:
 mov [bp+PERCENT],ax
 mov [bp+PERCENT+2],dx
 cmp word ptr [bp+REQUEST],1
 je read_request
 cmp word ptr [bp+REQUEST],2
 jne bad_io
 cmp word ptr [bp+ARGS],0
 je bad_io

 xor ax,ax
 lcall 0xb99a,ST_far_mapbank
 push ds
 mov ax,0x2000
 mov ds,ax
 push ss
 pop es
 mov si,ss:[bp+ARGS+16]
 shl si,2
 lea di,[bp+IO_BUFFER]
 mov cx,ss:[bp+ARGS+12]
 cmp word ptr ss:[bp+ARGS],3
 jne .write32
.write16:
 movsw
 add si,2
 loop .write16
 jmp .write_copied
.write32:
 shl cx,1
 rep movsw
.write_copied:
 pop ds
 lcall 0xb99a,ST_far_original
 mov bx,0
 call request_dma
 jmp request_ok
read_request:
 cmp word ptr [bp+ARGS],3
 je bad_io
 mov bx,1
 call request_dma
 xor ax,ax
 lcall 0xb99a,ST_far_mapbank
 push ds
 push ss
 pop ds
 mov ax,0x2000
 mov es,ax
 lea si,[bp+IO_BUFFER]
 mov di,[bp+ARGS+16]
 shl di,2
 mov cx,[bp+ARGS+12]
 cmp word ptr [bp+ARGS],0
 jne .read32
.read16:
 lodsw
 mov bx,ax
 shl ax,8
 sar bx,8
 stosw
 mov ax,bx
 stosw
 loop .read16
 jmp .read_copied
.read32:
 shl cx,1
 rep movsw
.read_copied:
 pop ds
 lcall 0xb99a,ST_far_original
request_ok:
 mov word ptr [bp+RESULT],0
 mov word ptr [bp+RESULT+2],0
 ljmp 0xb99a,ST_engine_resume
bad_io:
 mov word ptr [bp+RESULT],-31
 mov word ptr [bp+RESULT+2],-1
 ljmp 0xb99a,ST_engine_resume
request_dma:
 mov cx,[bp+ARGS+12]
 cmp word ptr [bp+ARGS],0
 je 1f
 cmp word ptr [bp+ARGS],3
 je 1f
 shl cx,1
1: push bx
 push 0
 push cx
 push word ptr [bp+PERCENT+2]
 push word ptr [bp+PERCENT]
 push ss
 lea ax,[bp+IO_BUFFER]
 push ax
 lcall 0xb99a,ST_gate_dma
 add sp,14
 ret
poll_request:
 mov ax,[bp+OUTLEN]
 mov dx,[bp+OUTLEN+2]
 mov cx,[bp+ARGS]
 lcall 0xb99a,ST_gate_mul
 mov cx,1000
 lcall 0xb99a,ST_gate_div
 mov [bp+PDONE],ax
 mov [bp+PDONE+2],dx

 mov ax,[0xd69f]
 mov dx,ax
 sub ax,[bp-7452]
 cmp ax,10
 jb .poll_without_forced_redraw
 mov [bp-7452],dx
 or word ptr [bp-6830],7
.poll_without_forced_redraw:
 lcall 0xb99a,ST_gate_poll
 cmp al,0x75
 je poll_cancel
 cmp al,'A'
 jb .check_transport
 cmp al,'O'
 ja .check_transport
 mov [bp+PCANCEL],ax
 jmp poll_cancel
.check_transport:
 cmp word ptr [0xa7ae],0
 jne poll_cancel
 jmp request_ok
poll_cancel:
 mov word ptr [bp+RESULT],-22
 mov word ptr [bp+RESULT+2],-1
 ljmp 0xb99a,ST_engine_resume
engine_done:
 mov ax,[bp+RESULT]
 mov [bp+STATUS],ax
cleanup:
 cmp word ptr [bp+BACKED],0
 je .delete_temp
 mov word ptr [bp+REQUEST],1
 call backup_memory
 mov word ptr [bp+BACKED],0
.delete_temp:
 cmp word ptr [bp+TMPID],-1
 je .maybe_output
 push 1
 push 0
 push word ptr [bp+TMPID]
 lcall 0xb99a,ST_gate_delete
 add sp,6
 or ax,ax
 jns .maybe_output
 mov word ptr [bp+STATUS],-23
.maybe_output:
 call refresh_output_base
 call restore_output_fields
 cmp word ptr [bp+STATUS],0
 je .finish
 cmp word ptr [bp+OUTID],-1
 je .finish
 push 1
 push 0
 push word ptr [bp+OUTID]
 lcall 0xb99a,ST_gate_delete
 add sp,6
 or ax,ax
 jns .clear_out
 mov word ptr [bp+STATUS],-23
.clear_out:
 mov word ptr [bp+POUT],-1
.finish:
 mov word ptr [bp+PBUSY],0
 lcall 0xb99a,ST_gate_refresh
 ljmp 0xb99a,ST_final_return
