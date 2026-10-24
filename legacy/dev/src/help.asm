help_key:

 cmp word [bp+4],0x7400
 je .main_audio
 cmp word [bp+4],0x7e00
 jne help_native
.main_audio:
 jmp 0x7e00:0x1e00
help_native:

 test word [bp+6],0x40
 jnz .panel

 cmp byte [bp-1],'D'
 je .pad_audio_only
 cmp byte [bp-1],'N'
 jne .panel
.pad_audio_only:
 test word [bp+6],0x80
 jz .ignore_pad
 xor ax,ax
 mov al,[bp-1]
 mov si,ax
 jmp 0xb060:0x06e2
.ignore_pad:
 xor si,si
 jmp 0xb060:0x06ad
.panel:
 pushf
 pusha
 push ds
 push es
 mov si,bp
 call context
 jc .done
 mov bp,di
 cmp byte [bp+4220],0
 je .done
 mov ax,0x8010
 mov ds,ax
 cmp byte [ss:si-1],0x48
 je .down
 cmp byte [ss:si-1],0x68
 jne .done
 cmp byte [bp+28],2
 jne .tap_release
 mov byte [bp+28],3
 jmp .done
.tap_release:
 cmp byte [bp+28],1
 jne .release
 cmp word [bp+REQUESTS],16
 jae .release
 inc word [bp+REQUESTS]
.release:
 mov byte [bp+28],0
 jmp .done
.down:
 cmp byte [bp+28],3
 jne .held
 mov byte [bp+28],0
 jmp .swallow
.held:
 cmp byte [bp+28],4
 je .done
 cmp byte [bp+28],2
 jne .first_down
 mov byte [bp+28],4
 jmp .done
.first_down:
 cmp word [bp+ACTIVE],0
 je .done
 cmp byte [bp+28],1
 je .swallow
 mov byte [bp+28],1
 mov ax,[0xd69f]
 mov [bp+30],ax
.swallow:
 mov byte [ss:si-1],0
.done:
 pop es
 pop ds
 popa
 popf
 cmp byte [bp-1],0x48
 jne .other
 jmp 0xb060:0x0428
.other:
 jmp 0xb060:0x0459

help_idle:
 cmp byte [bp+28],1
 jne .notice
 mov ax,[0xd69f]
 sub ax,[bp+30]
 cmp ax,50
 jb .notice
 cmp word [0x12be],0
 jne .notice
 mov byte [bp+28],2
 push word 0x48
 call 0xd6e0:0x0075
 add sp,2
.notice:
 cmp word [bp+NOTICE],0
 je .done
 mov ax,[0xd69f]
 sub ax,[bp+NOTICETIME]
 cmp ax,150
 jb .done
 mov word [bp+NOTICE],0
.done:
 ret
