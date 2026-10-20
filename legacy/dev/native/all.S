.intel_syntax noprefix
.code16
.arch i186
.section .text
.global _start
_start:
call f_run
jmp finish_core
f_ab:
push bp
mov bp,sp
sub sp,0
mov ax,word ptr [bp+4]
mov dx,word ptr [bp+6]
push dx
push ax
mov ax,0
mov dx,0
pop bx
pop cx
cmp cx,dx
jl .L4
jg .L5
cmp bx,ax
jb .L4
jmp .L5
.L4:
mov ax,1
jmp .L6
.L5:
xor ax,ax
.L6:
xor dx,dx
or ax,dx
jz .L2
mov ax,word ptr [bp+4]
mov dx,word ptr [bp+6]
neg ax
adc dx,0
neg dx
jmp .L3
.L2:
mov ax,word ptr [bp+4]
mov dx,word ptr [bp+6]
.L3:
jmp .L1
xor ax,ax
xor dx,dx
.L1:
mov sp,bp
pop bp
ret
f_mn:
push bp
mov bp,sp
sub sp,0
mov ax,word ptr [bp+4]
mov dx,word ptr [bp+6]
push dx
push ax
mov ax,word ptr [bp+8]
mov dx,word ptr [bp+10]
pop bx
pop cx
cmp cx,dx
jl .L10
jg .L11
cmp bx,ax
jb .L10
jmp .L11
.L10:
mov ax,1
jmp .L12
.L11:
xor ax,ax
.L12:
xor dx,dx
or ax,dx
jz .L8
mov ax,word ptr [bp+4]
mov dx,word ptr [bp+6]
jmp .L9
.L8:
mov ax,word ptr [bp+8]
mov dx,word ptr [bp+10]
.L9:
jmp .L7
xor ax,ax
xor dx,dx
.L7:
mov sp,bp
pop bp
ret
f_mx:
push bp
mov bp,sp
sub sp,0
mov ax,word ptr [bp+4]
mov dx,word ptr [bp+6]
push dx
push ax
mov ax,word ptr [bp+8]
mov dx,word ptr [bp+10]
pop bx
pop cx
cmp cx,dx
jl .L17
jg .L16
cmp bx,ax
ja .L16
jmp .L17
.L16:
mov ax,1
jmp .L18
.L17:
xor ax,ax
.L18:
xor dx,dx
or ax,dx
jz .L14
mov ax,word ptr [bp+4]
mov dx,word ptr [bp+6]
jmp .L15
.L14:
mov ax,word ptr [bp+8]
mov dx,word ptr [bp+10]
.L15:
jmp .L13
xor ax,ax
xor dx,dx
.L13:
mov sp,bp
pop bp
ret
f_wrap:
push bp
mov bp,sp
sub sp,0
mov ax,word ptr [bp+4]
mov dx,word ptr [bp+6]
push dx
push ax
mov ax,65535
mov dx,255
pop bx
pop cx
and ax,bx
and dx,cx
mov word ptr [bp+4],ax
mov word ptr [bp+6],dx
mov ax,word ptr [bp+4]
mov dx,word ptr [bp+6]
push dx
push ax
mov ax,0
mov dx,128
pop bx
pop cx
cmp cx,dx
jl .L23
jg .L22
cmp bx,ax
jae .L22
jmp .L23
.L22:
mov ax,1
jmp .L24
.L23:
xor ax,ax
.L24:
xor dx,dx
or ax,dx
jz .L20
mov ax,word ptr [bp+4]
mov dx,word ptr [bp+6]
push dx
push ax
mov ax,0
mov dx,256
pop bx
pop cx
sub bx,ax
sbb cx,dx
mov ax,bx
mov dx,cx
jmp .L21
.L20:
mov ax,word ptr [bp+4]
mov dx,word ptr [bp+6]
.L21:
jmp .L19
xor ax,ax
xor dx,dx
.L19:
mov sp,bp
pop bp
ret
f_hann_reference:
push bp
mov bp,sp
sub sp,0
mov ax,32767
mov dx,0
push dx
push ax
mov ax,word ptr [bp+4]
mov dx,word ptr [bp+6]
push dx
push ax
mov ax,0
mov dx,1
push dx
push ax
mov ax,word ptr [bp+8]
mov dx,word ptr [bp+10]
pop bx
pop cx
call __sdiv32
pop bx
pop cx
call __mul32
push dx
push ax
mov ax,16384
mov dx,0
pop bx
pop cx
add ax,bx
adc dx,cx
push dx
push ax
mov ax,65535
mov dx,0
pop bx
pop cx
and ax,bx
and dx,cx
push dx
push ax
call f_sine
add sp,4
pop bx
pop cx
sub bx,ax
sbb cx,dx
mov ax,bx
mov dx,cx
push dx
push ax
mov ax,2
mov dx,0
pop bx
pop cx
call __sdiv32
jmp .L25
xor ax,ax
xor dx,dx
.L25:
mov sp,bp
pop bp
ret
f_mirror:
push bp
mov bp,sp
sub sp,0
.L27:
mov ax,word ptr [bp+4]
mov dx,word ptr [bp+6]
push dx
push ax
mov ax,0
mov dx,0
pop bx
pop cx
cmp cx,dx
jl .L32
jg .L33
cmp bx,ax
jb .L32
jmp .L33
.L32:
mov ax,1
jmp .L34
.L33:
xor ax,ax
.L34:
xor dx,dx
or ax,dx
jnz .L30
mov ax,word ptr [bp+4]
mov dx,word ptr [bp+6]
push dx
push ax
mov ax,word ptr [bp+8]
mov dx,word ptr [bp+10]
pop bx
pop cx
cmp cx,dx
jl .L36
jg .L35
cmp bx,ax
jae .L35
jmp .L36
.L35:
mov ax,1
jmp .L37
.L36:
xor ax,ax
.L37:
xor dx,dx
or ax,dx
jnz .L30
mov ax,0
jmp .L31
.L30:
mov ax,1
.L31:
xor dx,dx
or ax,dx
jz .L28
mov ax,word ptr [bp+4]
mov dx,word ptr [bp+6]
push dx
push ax
mov ax,0
mov dx,0
pop bx
pop cx
cmp cx,dx
jl .L40
jg .L41
cmp bx,ax
jb .L40
jmp .L41
.L40:
mov ax,1
jmp .L42
.L41:
xor ax,ax
.L42:
xor dx,dx
or ax,dx
jz .L38
mov ax,word ptr [bp+4]
mov dx,word ptr [bp+6]
neg ax
adc dx,0
neg dx
mov word ptr [bp+4],ax
mov word ptr [bp+6],dx
jmp .L39
.L38:
.L39:
mov ax,word ptr [bp+4]
mov dx,word ptr [bp+6]
push dx
push ax
mov ax,word ptr [bp+8]
mov dx,word ptr [bp+10]
pop bx
pop cx
cmp cx,dx
jl .L46
jg .L45
cmp bx,ax
jae .L45
jmp .L46
.L45:
mov ax,1
jmp .L47
.L46:
xor ax,ax
.L47:
xor dx,dx
or ax,dx
jz .L43
mov ax,2
mov dx,0
push dx
push ax
mov ax,word ptr [bp+8]
mov dx,word ptr [bp+10]
push dx
push ax
mov ax,1
mov dx,0
pop bx
pop cx
sub bx,ax
sbb cx,dx
mov ax,bx
mov dx,cx
pop bx
pop cx
call __mul32
push dx
push ax
mov ax,word ptr [bp+4]
mov dx,word ptr [bp+6]
pop bx
pop cx
sub bx,ax
sbb cx,dx
mov ax,bx
mov dx,cx
mov word ptr [bp+4],ax
mov word ptr [bp+6],dx
jmp .L44
.L43:
.L44:
.L29:
jmp .L27
.L28:
mov ax,word ptr [bp+4]
mov dx,word ptr [bp+6]
jmp .L26
xor ax,ax
xor dx,dx
.L26:
mov sp,bp
pop bp
ret
f_pos_reset:
push bp
mov bp,sp
sub sp,0
mov ax,0
mov dx,0
mov word ptr [0x102c],ax
mov word ptr [0x102e],dx
mov ax,0
mov dx,0
mov word ptr [0x1030],ax
mov word ptr [0x1032],dx
mov ax,0
mov dx,0
mov word ptr [0x1034],ax
mov word ptr [0x1036],dx
mov ax,word ptr [bp+4]
mov dx,word ptr [bp+6]
push dx
push ax
mov ax,word ptr [0x1010]
mov dx,word ptr [0x1012]
pop bx
pop cx
call __mul32
push dx
push ax
mov ax,word ptr [0x100c]
mov dx,word ptr [0x100e]
pop bx
pop cx
call __sdiv32
mov word ptr [0x1038],ax
mov word ptr [0x103a],dx
mov ax,word ptr [bp+4]
mov dx,word ptr [bp+6]
push dx
push ax
mov ax,word ptr [0x1010]
mov dx,word ptr [0x1012]
pop bx
pop cx
call __mul32
push dx
push ax
mov ax,word ptr [0x100c]
mov dx,word ptr [0x100e]
pop bx
pop cx
call __smod32
mov word ptr [0x103c],ax
mov word ptr [0x103e],dx
mov ax,0
mov dx,0
jmp .L48
xor ax,ax
xor dx,dx
.L48:
mov sp,bp
pop bp
ret
f_pos_next:
push bp
mov bp,sp
sub sp,0
mov ax,word ptr [0x102c]
mov dx,word ptr [0x102e]
mov word ptr [0x1034],ax
mov word ptr [0x1036],dx
mov ax,word ptr [0x102c]
mov dx,word ptr [0x102e]
push dx
push ax
mov ax,word ptr [0x1038]
mov dx,word ptr [0x103a]
pop bx
pop cx
add ax,bx
adc dx,cx
mov word ptr [0x102c],ax
mov word ptr [0x102e],dx
mov ax,word ptr [0x1030]
mov dx,word ptr [0x1032]
push dx
push ax
mov ax,word ptr [0x103c]
mov dx,word ptr [0x103e]
pop bx
pop cx
add ax,bx
adc dx,cx
mov word ptr [0x1030],ax
mov word ptr [0x1032],dx
mov ax,word ptr [0x1030]
mov dx,word ptr [0x1032]
push dx
push ax
mov ax,word ptr [0x100c]
mov dx,word ptr [0x100e]
pop bx
pop cx
cmp cx,dx
jl .L53
jg .L52
cmp bx,ax
jae .L52
jmp .L53
.L52:
mov ax,1
jmp .L54
.L53:
xor ax,ax
.L54:
xor dx,dx
or ax,dx
jz .L50
mov ax,word ptr [0x102c]
mov dx,word ptr [0x102e]
add word ptr [0x102c],1
adc word ptr [0x102e],0
mov ax,word ptr [0x1030]
mov dx,word ptr [0x1032]
push dx
push ax
mov ax,word ptr [0x100c]
mov dx,word ptr [0x100e]
pop bx
pop cx
sub bx,ax
sbb cx,dx
mov ax,bx
mov dx,cx
mov word ptr [0x1030],ax
mov word ptr [0x1032],dx
jmp .L51
.L50:
.L51:
mov ax,0
mov dx,0
jmp .L49
xor ax,ax
xor dx,dx
.L49:
mov sp,bp
pop bp
ret
f_pos_rounded:
push bp
mov bp,sp
sub sp,4
mov ax,word ptr [0x102c]
mov dx,word ptr [0x102e]
mov word ptr [bp-4],ax
mov word ptr [bp-2],dx
mov ax,word ptr [0x1030]
mov dx,word ptr [0x1032]
push dx
push ax
mov ax,2
mov dx,0
pop bx
pop cx
call __mul32
push dx
push ax
mov ax,word ptr [0x100c]
mov dx,word ptr [0x100e]
pop bx
pop cx
cmp cx,dx
jl .L61
jg .L60
cmp bx,ax
ja .L60
jmp .L61
.L60:
mov ax,1
jmp .L62
.L61:
xor ax,ax
.L62:
xor dx,dx
or ax,dx
jnz .L58
mov ax,word ptr [0x1030]
mov dx,word ptr [0x1032]
push dx
push ax
mov ax,2
mov dx,0
pop bx
pop cx
call __mul32
push dx
push ax
mov ax,word ptr [0x100c]
mov dx,word ptr [0x100e]
pop bx
pop cx
cmp cx,dx
jne .L66
cmp bx,ax
je .L65
jmp .L66
.L65:
mov ax,1
jmp .L67
.L66:
xor ax,ax
.L67:
xor dx,dx
or ax,dx
jz .L63
mov ax,word ptr [bp-4]
mov dx,word ptr [bp-2]
push dx
push ax
mov ax,1
mov dx,0
pop bx
pop cx
and ax,bx
and dx,cx
or ax,dx
jz .L63
mov ax,1
jmp .L64
.L63:
mov ax,0
.L64:
xor dx,dx
or ax,dx
jnz .L58
mov ax,0
jmp .L59
.L58:
mov ax,1
.L59:
xor dx,dx
or ax,dx
jz .L56
mov ax,word ptr [bp-4]
mov dx,word ptr [bp-2]
add word ptr [bp-4],1
adc word ptr [bp-2],0
jmp .L57
.L56:
.L57:
mov ax,word ptr [bp-4]
mov dx,word ptr [bp-2]
jmp .L55
xor ax,ax
xor dx,dx
.L55:
mov sp,bp
pop bp
ret
f_invalidate:
push bp
mov bp,sp
sub sp,0
mov ax,1
mov dx,0
neg ax
adc dx,0
neg dx
mov word ptr [0x1014],ax
mov word ptr [0x1016],dx
mov ax,1
mov dx,0
neg ax
adc dx,0
neg dx
mov word ptr [0x1018],ax
mov word ptr [0x101a],dx
mov ax,1
mov dx,0
neg ax
adc dx,0
neg dx
mov word ptr [0x101c],ax
mov word ptr [0x101e],dx
mov ax,1
mov dx,0
neg ax
adc dx,0
neg dx
mov word ptr [0x1020],ax
mov word ptr [0x1022],dx
mov ax,1
mov dx,0
neg ax
adc dx,0
neg dx
mov word ptr [0x1024],ax
mov word ptr [0x1026],dx
mov ax,1
mov dx,0
neg ax
adc dx,0
neg dx
mov word ptr [0x1028],ax
mov word ptr [0x102a],dx
mov ax,0
mov dx,0
jmp .L68
xor ax,ax
xor dx,dx
.L68:
mov sp,bp
pop bp
ret
f_sample:
push bp
mov bp,sp
sub sp,24
mov ax,word ptr [bp+4]
mov dx,word ptr [bp+6]
push dx
push ax
mov ax,2
mov dx,0
pop bx
pop cx
cmp cx,dx
jne .L73
cmp bx,ax
je .L72
jmp .L73
.L72:
mov ax,1
jmp .L74
.L73:
xor ax,ax
.L74:
xor dx,dx
or ax,dx
jz .L70
mov ax,word ptr [0x1004]
mov dx,word ptr [0x1006]
jmp .L71
.L70:
mov ax,word ptr [0x1000]
mov dx,word ptr [0x1002]
.L71:
mov word ptr [bp-4],ax
mov word ptr [bp-2],dx
mov ax,word ptr [bp-4]
mov dx,word ptr [bp-2]
push dx
push ax
mov ax,word ptr [bp+12]
mov dx,word ptr [bp+14]
push dx
push ax
call f_mirror
add sp,8
mov word ptr [bp+12],ax
mov word ptr [bp+14],dx
mov ax,word ptr [bp+4]
mov dx,word ptr [bp+6]
push dx
push ax
mov ax,0
mov dx,0
pop bx
pop cx
cmp cx,dx
jne .L78
cmp bx,ax
je .L77
jmp .L78
.L77:
mov ax,1
jmp .L79
.L78:
xor ax,ax
.L79:
xor dx,dx
or ax,dx
jz .L75
mov ax,word ptr [0x1014]
mov dx,word ptr [0x1016]
jmp .L76
.L75:
mov ax,word ptr [bp+4]
mov dx,word ptr [bp+6]
push dx
push ax
mov ax,1
mov dx,0
pop bx
pop cx
cmp cx,dx
jne .L83
cmp bx,ax
je .L82
jmp .L83
.L82:
mov ax,1
jmp .L84
.L83:
xor ax,ax
.L84:
xor dx,dx
or ax,dx
jz .L80
mov ax,word ptr [0x1018]
mov dx,word ptr [0x101a]
jmp .L81
.L80:
mov ax,word ptr [0x101c]
mov dx,word ptr [0x101e]
.L81:
.L76:
mov word ptr [bp-8],ax
mov word ptr [bp-6],dx
mov ax,word ptr [bp+4]
mov dx,word ptr [bp+6]
push dx
push ax
mov ax,0
mov dx,0
pop bx
pop cx
cmp cx,dx
jne .L88
cmp bx,ax
je .L87
jmp .L88
.L87:
mov ax,1
jmp .L89
.L88:
xor ax,ax
.L89:
xor dx,dx
or ax,dx
jz .L85
mov ax,word ptr [0x1020]
mov dx,word ptr [0x1022]
jmp .L86
.L85:
mov ax,word ptr [bp+4]
mov dx,word ptr [bp+6]
push dx
push ax
mov ax,1
mov dx,0
pop bx
pop cx
cmp cx,dx
jne .L93
cmp bx,ax
je .L92
jmp .L93
.L92:
mov ax,1
jmp .L94
.L93:
xor ax,ax
.L94:
xor dx,dx
or ax,dx
jz .L90
mov ax,word ptr [0x1024]
mov dx,word ptr [0x1026]
jmp .L91
.L90:
mov ax,word ptr [0x1028]
mov dx,word ptr [0x102a]
.L91:
.L86:
mov word ptr [bp-12],ax
mov word ptr [bp-10],dx
mov ax,2048
mov dx,0
push dx
push ax
mov ax,word ptr [bp+4]
mov dx,word ptr [bp+6]
push dx
push ax
mov ax,512
mov dx,0
pop bx
pop cx
call __mul32
pop bx
pop cx
add ax,bx
adc dx,cx
mov word ptr [bp-16],ax
mov word ptr [bp-14],dx
mov ax,word ptr [bp-12]
mov dx,word ptr [bp-10]
push dx
push ax
mov ax,word ptr [bp+8]
mov dx,word ptr [bp+10]
pop bx
pop cx
cmp cx,dx
jne .L103
cmp bx,ax
jne .L103
jmp .L104
.L103:
mov ax,1
jmp .L105
.L104:
xor ax,ax
.L105:
xor dx,dx
or ax,dx
jnz .L101
mov ax,word ptr [bp-8]
mov dx,word ptr [bp-6]
push dx
push ax
mov ax,0
mov dx,0
pop bx
pop cx
cmp cx,dx
jl .L106
jg .L107
cmp bx,ax
jb .L106
jmp .L107
.L106:
mov ax,1
jmp .L108
.L107:
xor ax,ax
.L108:
xor dx,dx
or ax,dx
jnz .L101
mov ax,0
jmp .L102
.L101:
mov ax,1
.L102:
xor dx,dx
or ax,dx
jnz .L99
mov ax,word ptr [bp+12]
mov dx,word ptr [bp+14]
push dx
push ax
mov ax,word ptr [bp-8]
mov dx,word ptr [bp-6]
pop bx
pop cx
cmp cx,dx
jl .L109
jg .L110
cmp bx,ax
jb .L109
jmp .L110
.L109:
mov ax,1
jmp .L111
.L110:
xor ax,ax
.L111:
xor dx,dx
or ax,dx
jnz .L99
mov ax,0
jmp .L100
.L99:
mov ax,1
.L100:
xor dx,dx
or ax,dx
jnz .L97
mov ax,word ptr [bp+12]
mov dx,word ptr [bp+14]
push dx
push ax
mov ax,word ptr [bp-8]
mov dx,word ptr [bp-6]
push dx
push ax
mov ax,512
mov dx,0
pop bx
pop cx
add ax,bx
adc dx,cx
pop bx
pop cx
cmp cx,dx
jl .L113
jg .L112
cmp bx,ax
jae .L112
jmp .L113
.L112:
mov ax,1
jmp .L114
.L113:
xor ax,ax
.L114:
xor dx,dx
or ax,dx
jnz .L97
mov ax,0
jmp .L98
.L97:
mov ax,1
.L98:
xor dx,dx
or ax,dx
jz .L95
mov ax,word ptr [bp+12]
mov dx,word ptr [bp+14]
push dx
push ax
mov ax,512
mov dx,0
pop bx
pop cx
call __sdiv32
push dx
push ax
mov ax,512
mov dx,0
pop bx
pop cx
call __mul32
mov word ptr [bp-20],ax
mov word ptr [bp-18],dx
mov ax,word ptr [bp-4]
mov dx,word ptr [bp-2]
push dx
push ax
mov ax,word ptr [bp-20]
mov dx,word ptr [bp-18]
pop bx
pop cx
sub bx,ax
sbb cx,dx
mov ax,bx
mov dx,cx
push dx
push ax
mov ax,512
mov dx,0
push dx
push ax
call f_mn
add sp,8
mov word ptr [bp-24],ax
mov word ptr [bp-22],dx
mov ax,word ptr [bp-16]
mov dx,word ptr [bp-14]
push dx
push ax
mov ax,word ptr [bp-24]
mov dx,word ptr [bp-22]
push dx
push ax
mov ax,word ptr [bp-20]
mov dx,word ptr [bp-18]
push dx
push ax
mov ax,word ptr [bp+8]
mov dx,word ptr [bp+10]
push dx
push ax
mov ax,word ptr [bp+4]
mov dx,word ptr [bp+6]
push dx
push ax
call f_load
add sp,20
push dx
push ax
mov ax,0
mov dx,0
pop bx
pop cx
cmp cx,dx
jl .L117
jg .L118
cmp bx,ax
jb .L117
jmp .L118
.L117:
mov ax,1
jmp .L119
.L118:
xor ax,ax
.L119:
xor dx,dx
or ax,dx
jz .L115
mov ax,31
mov dx,0
neg ax
adc dx,0
neg dx
mov word ptr [0x1044],ax
mov word ptr [0x1046],dx
jmp .L116
.L115:
.L116:
mov ax,word ptr [bp-20]
mov dx,word ptr [bp-18]
mov word ptr [bp-8],ax
mov word ptr [bp-6],dx
mov ax,word ptr [bp+4]
mov dx,word ptr [bp+6]
push dx
push ax
mov ax,0
mov dx,0
pop bx
pop cx
cmp cx,dx
jne .L123
cmp bx,ax
je .L122
jmp .L123
.L122:
mov ax,1
jmp .L124
.L123:
xor ax,ax
.L124:
xor dx,dx
or ax,dx
jz .L120
mov ax,word ptr [bp-20]
mov dx,word ptr [bp-18]
mov word ptr [0x1014],ax
mov word ptr [0x1016],dx
mov ax,word ptr [bp+8]
mov dx,word ptr [bp+10]
mov word ptr [0x1020],ax
mov word ptr [0x1022],dx
jmp .L121
.L120:
.L121:
mov ax,word ptr [bp+4]
mov dx,word ptr [bp+6]
push dx
push ax
mov ax,1
mov dx,0
pop bx
pop cx
cmp cx,dx
jne .L128
cmp bx,ax
je .L127
jmp .L128
.L127:
mov ax,1
jmp .L129
.L128:
xor ax,ax
.L129:
xor dx,dx
or ax,dx
jz .L125
mov ax,word ptr [bp-20]
mov dx,word ptr [bp-18]
mov word ptr [0x1018],ax
mov word ptr [0x101a],dx
mov ax,word ptr [bp+8]
mov dx,word ptr [bp+10]
mov word ptr [0x1024],ax
mov word ptr [0x1026],dx
jmp .L126
.L125:
.L126:
mov ax,word ptr [bp+4]
mov dx,word ptr [bp+6]
push dx
push ax
mov ax,2
mov dx,0
pop bx
pop cx
cmp cx,dx
jne .L133
cmp bx,ax
je .L132
jmp .L133
.L132:
mov ax,1
jmp .L134
.L133:
xor ax,ax
.L134:
xor dx,dx
or ax,dx
jz .L130
mov ax,word ptr [bp-20]
mov dx,word ptr [bp-18]
mov word ptr [0x101c],ax
mov word ptr [0x101e],dx
mov ax,word ptr [bp+8]
mov dx,word ptr [bp+10]
mov word ptr [0x1028],ax
mov word ptr [0x102a],dx
jmp .L131
.L130:
.L131:
jmp .L96
.L95:
.L96:
mov ax,word ptr [bp-16]
mov dx,word ptr [bp-14]
push dx
push ax
mov ax,word ptr [bp+12]
mov dx,word ptr [bp+14]
pop bx
pop cx
add ax,bx
adc dx,cx
push dx
push ax
mov ax,word ptr [bp-8]
mov dx,word ptr [bp-6]
pop bx
pop cx
sub bx,ax
sbb cx,dx
mov ax,bx
mov dx,cx
push dx
push ax
mov ax,0
mov dx,0
push dx
push ax
call f_rd
add sp,8
jmp .L69
xor ax,ax
xor dx,dx
.L69:
mov sp,bp
pop bp
ret
f_frame_reference:
push bp
mov bp,sp
sub sp,4
mov ax,0
mov dx,0
mov word ptr [bp-4],ax
mov word ptr [bp-2],dx
.L136:
mov ax,word ptr [bp-4]
mov dx,word ptr [bp-2]
push dx
push ax
mov ax,word ptr [bp+20]
mov dx,word ptr [bp+22]
pop bx
pop cx
cmp cx,dx
jl .L139
jg .L140
cmp bx,ax
jb .L139
jmp .L140
.L139:
mov ax,1
jmp .L141
.L140:
xor ax,ax
.L141:
xor dx,dx
or ax,dx
jz .L137
mov ax,word ptr [bp+20]
mov dx,word ptr [bp+22]
push dx
push ax
mov ax,word ptr [bp-4]
mov dx,word ptr [bp-2]
push dx
push ax
call f_hann
add sp,8
push dx
push ax
mov ax,word ptr [bp+16]
mov dx,word ptr [bp+18]
push dx
push ax
mov ax,word ptr [bp+20]
mov dx,word ptr [bp+22]
push dx
push ax
mov ax,2
mov dx,0
pop bx
pop cx
call __sdiv32
pop bx
pop cx
sub bx,ax
sbb cx,dx
mov ax,bx
mov dx,cx
push dx
push ax
mov ax,word ptr [bp-4]
mov dx,word ptr [bp-2]
pop bx
pop cx
add ax,bx
adc dx,cx
push dx
push ax
mov ax,word ptr [bp+12]
mov dx,word ptr [bp+14]
push dx
push ax
mov ax,word ptr [bp+4]
mov dx,word ptr [bp+6]
push dx
push ax
call f_sample
add sp,12
push dx
push ax
call f_qmul
add sp,8
push dx
push ax
mov ax,word ptr [bp-4]
mov dx,word ptr [bp-2]
push dx
push ax
mov ax,word ptr [bp+8]
mov dx,word ptr [bp+10]
push dx
push ax
call f_wr
add sp,12
mov ax,0
mov dx,0
push dx
push ax
mov ax,4096
mov dx,0
push dx
push ax
mov ax,word ptr [bp-4]
mov dx,word ptr [bp-2]
pop bx
pop cx
add ax,bx
adc dx,cx
push dx
push ax
mov ax,word ptr [bp+8]
mov dx,word ptr [bp+10]
push dx
push ax
call f_wr
add sp,12
.L138:
mov ax,word ptr [bp-4]
mov dx,word ptr [bp-2]
add word ptr [bp-4],1
adc word ptr [bp-2],0
jmp .L136
.L137:
mov ax,0
mov dx,0
push dx
push ax
mov ax,word ptr [bp+20]
mov dx,word ptr [bp+22]
push dx
push ax
mov ax,word ptr [bp+8]
mov dx,word ptr [bp+10]
push dx
push ax
call f_fft
add sp,12
mov ax,0
mov dx,0
jmp .L135
xor ax,ax
xor dx,dx
.L135:
mov sp,bp
pop bp
ret
f_magrd:
push bp
mov bp,sp
sub sp,4
mov ax,word ptr [bp+4]
mov dx,word ptr [bp+6]
push dx
push ax
mov ax,31
mov dx,0
pop bx
pop cx
call __smod32
push dx
push ax
mov ax,1025
mov dx,0
pop bx
pop cx
call __mul32
push dx
push ax
mov ax,word ptr [bp+8]
mov dx,word ptr [bp+10]
pop bx
pop cx
add ax,bx
adc dx,cx
mov word ptr [bp-4],ax
mov word ptr [bp-2],dx
mov ax,word ptr [bp-4]
mov dx,word ptr [bp-2]
push dx
push ax
mov ax,16383
mov dx,0
pop bx
pop cx
and ax,bx
and dx,cx
push dx
push ax
mov ax,2
mov dx,0
push dx
push ax
mov ax,word ptr [bp-4]
mov dx,word ptr [bp-2]
mov bx,dx
shl bx,2
shr ax,14
sar dx,14
or ax,bx
pop bx
pop cx
add ax,bx
adc dx,cx
push dx
push ax
call f_rd
add sp,8
jmp .L142
xor ax,ax
xor dx,dx
.L142:
mov sp,bp
pop bp
ret
f_magwr:
push bp
mov bp,sp
sub sp,4
mov ax,word ptr [bp+4]
mov dx,word ptr [bp+6]
push dx
push ax
mov ax,31
mov dx,0
pop bx
pop cx
call __smod32
push dx
push ax
mov ax,1025
mov dx,0
pop bx
pop cx
call __mul32
push dx
push ax
mov ax,word ptr [bp+8]
mov dx,word ptr [bp+10]
pop bx
pop cx
add ax,bx
adc dx,cx
mov word ptr [bp-4],ax
mov word ptr [bp-2],dx
mov ax,word ptr [bp+12]
mov dx,word ptr [bp+14]
push dx
push ax
mov ax,word ptr [bp-4]
mov dx,word ptr [bp-2]
push dx
push ax
mov ax,16383
mov dx,0
pop bx
pop cx
and ax,bx
and dx,cx
push dx
push ax
mov ax,2
mov dx,0
push dx
push ax
mov ax,word ptr [bp-4]
mov dx,word ptr [bp-2]
mov bx,dx
shl bx,2
shr ax,14
sar dx,14
or ax,bx
pop bx
pop cx
add ax,bx
adc dx,cx
push dx
push ax
call f_wr
add sp,12
mov ax,0
mov dx,0
jmp .L143
xor ax,ax
xor dx,dx
.L143:
mov sp,bp
pop bp
ret
f_magnitude_frame:
push bp
mov bp,sp
sub sp,12
mov ax,0
mov dx,0
mov word ptr [bp-4],ax
mov word ptr [bp-2],dx
.L145:
mov ax,word ptr [bp-4]
mov dx,word ptr [bp-2]
push dx
push ax
mov ax,word ptr [0x1008]
mov dx,word ptr [0x100a]
pop bx
pop cx
cmp cx,dx
jl .L148
jg .L149
cmp bx,ax
jb .L148
jmp .L149
.L148:
mov ax,1
jmp .L150
.L149:
xor ax,ax
.L150:
xor dx,dx
or ax,dx
jz .L146
mov ax,2048
mov dx,0
push dx
push ax
mov ax,word ptr [bp+4]
mov dx,word ptr [bp+6]
push dx
push ax
mov ax,256
mov dx,0
pop bx
pop cx
call __mul32
push dx
push ax
mov ax,word ptr [bp-4]
mov dx,word ptr [bp-2]
push dx
push ax
mov ax,1
mov dx,0
push dx
push ax
mov ax,0
mov dx,0
push dx
push ax
call f_frame
add sp,20
mov ax,0
mov dx,0
mov word ptr [bp-8],ax
mov word ptr [bp-6],dx
.L151:
mov ax,word ptr [bp-8]
mov dx,word ptr [bp-6]
push dx
push ax
mov ax,1025
mov dx,0
pop bx
pop cx
cmp cx,dx
jl .L154
jg .L155
cmp bx,ax
jb .L154
jmp .L155
.L154:
mov ax,1
jmp .L156
.L155:
xor ax,ax
.L156:
xor dx,dx
or ax,dx
jz .L152
mov ax,word ptr [bp-8]
mov dx,word ptr [bp-6]
push dx
push ax
mov ax,4096
mov dx,0
pop bx
pop cx
add ax,bx
adc dx,cx
push dx
push ax
mov ax,1
mov dx,0
push dx
push ax
call f_rd
add sp,8
push dx
push ax
mov ax,word ptr [bp-8]
mov dx,word ptr [bp-6]
push dx
push ax
mov ax,1
mov dx,0
push dx
push ax
call f_rd
add sp,8
push dx
push ax
call f_hypotq
add sp,8
mov word ptr [bp-12],ax
mov word ptr [bp-10],dx
mov ax,word ptr [bp-4]
mov dx,word ptr [bp-2]
or ax,dx
jz .L157
mov ax,word ptr [bp-12]
mov dx,word ptr [bp-10]
push dx
push ax
mov ax,7500
mov dx,0
push dx
push ax
mov ax,word ptr [bp-8]
mov dx,word ptr [bp-6]
pop bx
pop cx
add ax,bx
adc dx,cx
push dx
push ax
mov ax,0
mov dx,0
push dx
push ax
call f_rd
add sp,8
push dx
push ax
call f_hypotq
add sp,8
mov word ptr [bp-12],ax
mov word ptr [bp-10],dx
jmp .L158
.L157:
.L158:
mov ax,word ptr [bp-12]
mov dx,word ptr [bp-10]
push dx
push ax
mov ax,7500
mov dx,0
push dx
push ax
mov ax,word ptr [bp-8]
mov dx,word ptr [bp-6]
pop bx
pop cx
add ax,bx
adc dx,cx
push dx
push ax
mov ax,0
mov dx,0
push dx
push ax
call f_wr
add sp,12
.L153:
mov ax,word ptr [bp-8]
mov dx,word ptr [bp-6]
add word ptr [bp-8],1
adc word ptr [bp-6],0
jmp .L151
.L152:
.L147:
mov ax,word ptr [bp-4]
mov dx,word ptr [bp-2]
add word ptr [bp-4],1
adc word ptr [bp-2],0
jmp .L145
.L146:
mov ax,0
mov dx,0
mov word ptr [bp-8],ax
mov word ptr [bp-6],dx
.L159:
mov ax,word ptr [bp-8]
mov dx,word ptr [bp-6]
push dx
push ax
mov ax,1025
mov dx,0
pop bx
pop cx
cmp cx,dx
jl .L162
jg .L163
cmp bx,ax
jb .L162
jmp .L163
.L162:
mov ax,1
jmp .L164
.L163:
xor ax,ax
.L164:
xor dx,dx
or ax,dx
jz .L160
mov ax,7500
mov dx,0
push dx
push ax
mov ax,word ptr [bp-8]
mov dx,word ptr [bp-6]
pop bx
pop cx
add ax,bx
adc dx,cx
push dx
push ax
mov ax,0
mov dx,0
push dx
push ax
call f_rd
add sp,8
push dx
push ax
mov ax,word ptr [bp-8]
mov dx,word ptr [bp-6]
push dx
push ax
mov ax,word ptr [bp+4]
mov dx,word ptr [bp+6]
push dx
push ax
call f_magwr
add sp,12
.L161:
mov ax,word ptr [bp-8]
mov dx,word ptr [bp-6]
add word ptr [bp-8],1
adc word ptr [bp-6],0
jmp .L159
.L160:
mov ax,0
mov dx,0
jmp .L144
xor ax,ax
xor dx,dx
.L144:
mov sp,bp
pop bp
ret
f_fraction15:
push bp
mov bp,sp
sub sp,8
mov ax,0
mov dx,0
mov word ptr [bp-4],ax
mov word ptr [bp-2],dx
mov ax,word ptr [bp+8]
mov dx,word ptr [bp+10]
push dx
push ax
mov ax,0
mov dx,0
pop bx
pop cx
cmp cx,dx
jl .L168
jg .L169
cmp bx,ax
jbe .L168
jmp .L169
.L168:
mov ax,1
jmp .L170
.L169:
xor ax,ax
.L170:
xor dx,dx
or ax,dx
jz .L166
mov ax,0
mov dx,0
jmp .L165
jmp .L167
.L166:
.L167:
mov ax,word ptr [bp+4]
mov dx,word ptr [bp+6]
push dx
push ax
mov ax,word ptr [bp+8]
mov dx,word ptr [bp+10]
pop bx
pop cx
cmp cx,dx
jl .L174
jg .L173
cmp bx,ax
jae .L173
jmp .L174
.L173:
mov ax,1
jmp .L175
.L174:
xor ax,ax
.L175:
xor dx,dx
or ax,dx
jz .L171
mov ax,32768
mov dx,0
jmp .L165
jmp .L172
.L171:
.L172:
mov ax,0
mov dx,0
mov word ptr [bp-8],ax
mov word ptr [bp-6],dx
.L176:
mov ax,word ptr [bp-8]
mov dx,word ptr [bp-6]
push dx
push ax
mov ax,15
mov dx,0
pop bx
pop cx
cmp cx,dx
jl .L179
jg .L180
cmp bx,ax
jb .L179
jmp .L180
.L179:
mov ax,1
jmp .L181
.L180:
xor ax,ax
.L181:
xor dx,dx
or ax,dx
jz .L177
mov ax,word ptr [bp+4]
mov dx,word ptr [bp+6]
push dx
push ax
mov ax,2
mov dx,0
pop bx
pop cx
call __mul32
mov word ptr [bp+4],ax
mov word ptr [bp+6],dx
mov ax,word ptr [bp-4]
mov dx,word ptr [bp-2]
push dx
push ax
mov ax,2
mov dx,0
pop bx
pop cx
call __mul32
mov word ptr [bp-4],ax
mov word ptr [bp-2],dx
mov ax,word ptr [bp+4]
mov dx,word ptr [bp+6]
push dx
push ax
mov ax,word ptr [bp+8]
mov dx,word ptr [bp+10]
pop bx
pop cx
cmp cx,dx
jl .L185
jg .L184
cmp bx,ax
jae .L184
jmp .L185
.L184:
mov ax,1
jmp .L186
.L185:
xor ax,ax
.L186:
xor dx,dx
or ax,dx
jz .L182
mov ax,word ptr [bp+4]
mov dx,word ptr [bp+6]
push dx
push ax
mov ax,word ptr [bp+8]
mov dx,word ptr [bp+10]
pop bx
pop cx
sub bx,ax
sbb cx,dx
mov ax,bx
mov dx,cx
mov word ptr [bp+4],ax
mov word ptr [bp+6],dx
mov ax,word ptr [bp-4]
mov dx,word ptr [bp-2]
add word ptr [bp-4],1
adc word ptr [bp-2],0
jmp .L183
.L182:
.L183:
.L178:
mov ax,word ptr [bp-8]
mov dx,word ptr [bp-6]
add word ptr [bp-8],1
adc word ptr [bp-6],0
jmp .L176
.L177:
mov ax,word ptr [bp-4]
mov dx,word ptr [bp-2]
jmp .L165
xor ax,ax
xor dx,dx
.L165:
mov sp,bp
pop bp
ret
f_softmask:
push bp
mov bp,sp
sub sp,4
.L188:
mov ax,word ptr [bp+4]
mov dx,word ptr [bp+6]
push dx
push ax
mov ax,16383
mov dx,0
pop bx
pop cx
cmp cx,dx
jl .L194
jg .L193
cmp bx,ax
ja .L193
jmp .L194
.L193:
mov ax,1
jmp .L195
.L194:
xor ax,ax
.L195:
xor dx,dx
or ax,dx
jnz .L191
mov ax,word ptr [bp+8]
mov dx,word ptr [bp+10]
push dx
push ax
mov ax,16383
mov dx,0
pop bx
pop cx
cmp cx,dx
jl .L197
jg .L196
cmp bx,ax
ja .L196
jmp .L197
.L196:
mov ax,1
jmp .L198
.L197:
xor ax,ax
.L198:
xor dx,dx
or ax,dx
jnz .L191
mov ax,0
jmp .L192
.L191:
mov ax,1
.L192:
xor dx,dx
or ax,dx
jz .L189
mov ax,word ptr [bp+4]
mov dx,word ptr [bp+6]
sar dx,1
rcr ax,1
mov word ptr [bp+4],ax
mov word ptr [bp+6],dx
mov ax,word ptr [bp+8]
mov dx,word ptr [bp+10]
sar dx,1
rcr ax,1
mov word ptr [bp+8],ax
mov word ptr [bp+10],dx
.L190:
jmp .L188
.L189:
mov ax,word ptr [bp+4]
mov dx,word ptr [bp+6]
push dx
push ax
mov ax,word ptr [bp+4]
mov dx,word ptr [bp+6]
pop bx
pop cx
call __mul32
mov word ptr [bp+4],ax
mov word ptr [bp+6],dx
mov ax,word ptr [bp+8]
mov dx,word ptr [bp+10]
push dx
push ax
mov ax,word ptr [bp+8]
mov dx,word ptr [bp+10]
pop bx
pop cx
call __mul32
mov word ptr [bp+8],ax
mov word ptr [bp+10],dx
mov ax,word ptr [bp+4]
mov dx,word ptr [bp+6]
push dx
push ax
mov ax,word ptr [bp+8]
mov dx,word ptr [bp+10]
pop bx
pop cx
add ax,bx
adc dx,cx
mov word ptr [bp-4],ax
mov word ptr [bp-2],dx
mov ax,word ptr [bp-4]
mov dx,word ptr [bp-2]
or ax,dx
jz .L199
mov ax,word ptr [bp-4]
mov dx,word ptr [bp-2]
push dx
push ax
mov ax,word ptr [bp+4]
mov dx,word ptr [bp+6]
push dx
push ax
call f_fraction15
add sp,8
jmp .L200
.L199:
mov ax,0
mov dx,0
.L200:
jmp .L187
xor ax,ax
xor dx,dx
.L187:
mov sp,bp
pop bp
ret
f_hpss_mask_reference:
push bp
mov bp,sp
sub sp,24
mov ax,0
mov dx,0
mov word ptr [bp-4],ax
mov word ptr [bp-2],dx
.L202:
mov ax,word ptr [bp-4]
mov dx,word ptr [bp-2]
push dx
push ax
mov ax,1025
mov dx,0
pop bx
pop cx
cmp cx,dx
jl .L205
jg .L206
cmp bx,ax
jb .L205
jmp .L206
.L205:
mov ax,1
jmp .L207
.L206:
xor ax,ax
.L207:
xor dx,dx
or ax,dx
jz .L203
mov ax,0
mov dx,0
mov word ptr [bp-8],ax
mov word ptr [bp-6],dx
.L208:
mov ax,word ptr [bp-8]
mov dx,word ptr [bp-6]
push dx
push ax
mov ax,31
mov dx,0
pop bx
pop cx
cmp cx,dx
jl .L211
jg .L212
cmp bx,ax
jb .L211
jmp .L212
.L211:
mov ax,1
jmp .L213
.L212:
xor ax,ax
.L213:
xor dx,dx
or ax,dx
jz .L209
mov ax,word ptr [bp+4]
mov dx,word ptr [bp+6]
push dx
push ax
mov ax,word ptr [bp-8]
mov dx,word ptr [bp-6]
pop bx
pop cx
add ax,bx
adc dx,cx
push dx
push ax
mov ax,15
mov dx,0
pop bx
pop cx
sub bx,ax
sbb cx,dx
mov ax,bx
mov dx,cx
push dx
push ax
mov ax,word ptr [bp+8]
mov dx,word ptr [bp+10]
push dx
push ax
mov ax,1
mov dx,0
pop bx
pop cx
sub bx,ax
sbb cx,dx
mov ax,bx
mov dx,cx
push dx
push ax
call f_mn
add sp,8
push dx
push ax
mov ax,0
mov dx,0
push dx
push ax
call f_mx
add sp,8
mov word ptr [bp-12],ax
mov word ptr [bp-10],dx
mov ax,word ptr [bp-4]
mov dx,word ptr [bp-2]
push dx
push ax
mov ax,word ptr [bp-8]
mov dx,word ptr [bp-6]
pop bx
pop cx
add ax,bx
adc dx,cx
push dx
push ax
mov ax,15
mov dx,0
pop bx
pop cx
sub bx,ax
sbb cx,dx
mov ax,bx
mov dx,cx
push dx
push ax
mov ax,1024
mov dx,0
push dx
push ax
call f_mn
add sp,8
push dx
push ax
mov ax,0
mov dx,0
push dx
push ax
call f_mx
add sp,8
mov word ptr [bp-16],ax
mov word ptr [bp-14],dx
mov ax,word ptr [bp-4]
mov dx,word ptr [bp-2]
push dx
push ax
mov ax,word ptr [bp-12]
mov dx,word ptr [bp-10]
push dx
push ax
call f_magrd
add sp,8
push dx
push ax
mov ax,4200
mov dx,0
push dx
push ax
mov ax,word ptr [bp-8]
mov dx,word ptr [bp-6]
pop bx
pop cx
add ax,bx
adc dx,cx
push dx
push ax
mov ax,0
mov dx,0
push dx
push ax
call f_wr
add sp,12
mov ax,word ptr [bp-16]
mov dx,word ptr [bp-14]
push dx
push ax
mov ax,word ptr [bp+4]
mov dx,word ptr [bp+6]
push dx
push ax
call f_magrd
add sp,8
push dx
push ax
mov ax,4240
mov dx,0
push dx
push ax
mov ax,word ptr [bp-8]
mov dx,word ptr [bp-6]
pop bx
pop cx
add ax,bx
adc dx,cx
push dx
push ax
mov ax,0
mov dx,0
push dx
push ax
call f_wr
add sp,12
.L210:
mov ax,word ptr [bp-8]
mov dx,word ptr [bp-6]
add word ptr [bp-8],1
adc word ptr [bp-6],0
jmp .L208
.L209:
mov ax,31
mov dx,0
push dx
push ax
mov ax,4200
mov dx,0
push dx
push ax
call f_median
add sp,8
mov word ptr [bp-20],ax
mov word ptr [bp-18],dx
mov ax,31
mov dx,0
push dx
push ax
mov ax,4240
mov dx,0
push dx
push ax
call f_median
add sp,8
mov word ptr [bp-24],ax
mov word ptr [bp-22],dx
mov ax,word ptr [bp-24]
mov dx,word ptr [bp-22]
push dx
push ax
mov ax,word ptr [bp-20]
mov dx,word ptr [bp-18]
push dx
push ax
call f_softmask
add sp,8
push dx
push ax
mov ax,9000
mov dx,0
push dx
push ax
mov ax,word ptr [bp-4]
mov dx,word ptr [bp-2]
pop bx
pop cx
add ax,bx
adc dx,cx
push dx
push ax
mov ax,0
mov dx,0
push dx
push ax
call f_wr
add sp,12
.L204:
mov ax,word ptr [bp-4]
mov dx,word ptr [bp-2]
add word ptr [bp-4],1
adc word ptr [bp-2],0
jmp .L202
.L203:
mov ax,0
mov dx,0
jmp .L201
xor ax,ax
xor dx,dx
.L201:
mov sp,bp
pop bp
ret
f_clear_accum_reference:
push bp
mov bp,sp
sub sp,4
mov ax,0
mov dx,0
mov word ptr [bp-4],ax
mov word ptr [bp-2],dx
.L215:
mov ax,word ptr [bp-4]
mov dx,word ptr [bp-2]
push dx
push ax
mov ax,12288
mov dx,0
pop bx
pop cx
cmp cx,dx
jl .L218
jg .L219
cmp bx,ax
jb .L218
jmp .L219
.L218:
mov ax,1
jmp .L220
.L219:
xor ax,ax
.L220:
xor dx,dx
or ax,dx
jz .L216
mov ax,0
mov dx,0
push dx
push ax
mov ax,word ptr [bp-4]
mov dx,word ptr [bp-2]
push dx
push ax
mov ax,4
mov dx,0
push dx
push ax
call f_wr
add sp,12
.L217:
mov ax,word ptr [bp-4]
mov dx,word ptr [bp-2]
add word ptr [bp-4],1
adc word ptr [bp-2],0
jmp .L215
.L216:
mov ax,0
mov dx,0
jmp .L214
xor ax,ax
xor dx,dx
.L214:
mov sp,bp
pop bp
ret
f_add_fft_reference:
push bp
mov bp,sp
sub sp,16
mov ax,1
mov dx,0
push dx
push ax
mov ax,word ptr [bp+16]
mov dx,word ptr [bp+18]
push dx
push ax
mov ax,word ptr [bp+4]
mov dx,word ptr [bp+6]
push dx
push ax
call f_fft
add sp,12
mov ax,0
mov dx,0
mov word ptr [bp-4],ax
mov word ptr [bp-2],dx
.L222:
mov ax,word ptr [bp-4]
mov dx,word ptr [bp-2]
push dx
push ax
mov ax,word ptr [bp+16]
mov dx,word ptr [bp+18]
pop bx
pop cx
cmp cx,dx
jl .L225
jg .L226
cmp bx,ax
jb .L225
jmp .L226
.L225:
mov ax,1
jmp .L227
.L226:
xor ax,ax
.L227:
xor dx,dx
or ax,dx
jz .L223
mov ax,word ptr [bp+12]
mov dx,word ptr [bp+14]
push dx
push ax
mov ax,word ptr [bp-4]
mov dx,word ptr [bp-2]
pop bx
pop cx
add ax,bx
adc dx,cx
push dx
push ax
mov ax,4095
mov dx,0
pop bx
pop cx
and ax,bx
and dx,cx
mov word ptr [bp-8],ax
mov word ptr [bp-6],dx
mov ax,word ptr [bp+16]
mov dx,word ptr [bp+18]
push dx
push ax
mov ax,word ptr [bp-4]
mov dx,word ptr [bp-2]
push dx
push ax
call f_hann
add sp,8
mov word ptr [bp-16],ax
mov word ptr [bp-14],dx
mov ax,word ptr [bp-16]
mov dx,word ptr [bp-14]
push dx
push ax
mov ax,word ptr [bp-4]
mov dx,word ptr [bp-2]
push dx
push ax
mov ax,word ptr [bp+4]
mov dx,word ptr [bp+6]
push dx
push ax
call f_rd
add sp,8
push dx
push ax
call f_qmul
add sp,8
mov word ptr [bp-12],ax
mov word ptr [bp-10],dx
mov ax,word ptr [bp+8]
mov dx,word ptr [bp+10]
push dx
push ax
mov ax,4096
mov dx,0
pop bx
pop cx
call __mul32
push dx
push ax
mov ax,word ptr [bp-8]
mov dx,word ptr [bp-6]
pop bx
pop cx
add ax,bx
adc dx,cx
push dx
push ax
mov ax,4
mov dx,0
push dx
push ax
call f_rd
add sp,8
push dx
push ax
mov ax,word ptr [bp-12]
mov dx,word ptr [bp-10]
pop bx
pop cx
add ax,bx
adc dx,cx
push dx
push ax
mov ax,word ptr [bp+8]
mov dx,word ptr [bp+10]
push dx
push ax
mov ax,4096
mov dx,0
pop bx
pop cx
call __mul32
push dx
push ax
mov ax,word ptr [bp-8]
mov dx,word ptr [bp-6]
pop bx
pop cx
add ax,bx
adc dx,cx
push dx
push ax
mov ax,4
mov dx,0
push dx
push ax
call f_wr
add sp,12
mov ax,word ptr [bp+8]
mov dx,word ptr [bp+10]
push dx
push ax
mov ax,0
mov dx,0
pop bx
pop cx
cmp cx,dx
jne .L231
cmp bx,ax
je .L230
jmp .L231
.L230:
mov ax,1
jmp .L232
.L231:
xor ax,ax
.L232:
xor dx,dx
or ax,dx
jz .L228
mov ax,8192
mov dx,0
push dx
push ax
mov ax,word ptr [bp-8]
mov dx,word ptr [bp-6]
pop bx
pop cx
add ax,bx
adc dx,cx
push dx
push ax
mov ax,4
mov dx,0
push dx
push ax
call f_rd
add sp,8
push dx
push ax
mov ax,word ptr [bp-16]
mov dx,word ptr [bp-14]
push dx
push ax
mov ax,word ptr [bp-16]
mov dx,word ptr [bp-14]
push dx
push ax
call f_qmul
add sp,8
pop bx
pop cx
add ax,bx
adc dx,cx
push dx
push ax
mov ax,8192
mov dx,0
push dx
push ax
mov ax,word ptr [bp-8]
mov dx,word ptr [bp-6]
pop bx
pop cx
add ax,bx
adc dx,cx
push dx
push ax
mov ax,4
mov dx,0
push dx
push ax
call f_wr
add sp,12
jmp .L229
.L228:
.L229:
.L224:
mov ax,word ptr [bp-4]
mov dx,word ptr [bp-2]
add word ptr [bp-4],1
adc word ptr [bp-2],0
jmp .L222
.L223:
mov ax,0
mov dx,0
jmp .L221
xor ax,ax
xor dx,dx
.L221:
mov sp,bp
pop bp
ret
f_flush:
push bp
mov bp,sp
sub sp,32
mov ax,word ptr [bp+8]
mov dx,word ptr [bp+10]
push dx
push ax
mov ax,word ptr [bp+16]
mov dx,word ptr [bp+18]
pop bx
pop cx
sub bx,ax
sbb cx,dx
mov ax,bx
mov dx,cx
push dx
push ax
mov ax,0
mov dx,0
push dx
push ax
call f_mx
add sp,8
mov word ptr [bp-28],ax
mov word ptr [bp-26],dx
mov ax,word ptr [bp+20]
mov dx,word ptr [bp+22]
push dx
push ax
mov ax,word ptr [bp+12]
mov dx,word ptr [bp+14]
push dx
push ax
mov ax,word ptr [bp+16]
mov dx,word ptr [bp+18]
pop bx
pop cx
sub bx,ax
sbb cx,dx
mov ax,bx
mov dx,cx
push dx
push ax
call f_mn
add sp,8
push dx
push ax
mov ax,word ptr [bp-28]
mov dx,word ptr [bp-26]
pop bx
pop cx
sub bx,ax
sbb cx,dx
mov ax,bx
mov dx,cx
push dx
push ax
mov ax,0
mov dx,0
push dx
push ax
call f_mx
add sp,8
mov word ptr [bp-32],ax
mov word ptr [bp-30],dx
mov ax,0
mov dx,0
mov word ptr [bp-8],ax
mov word ptr [bp-6],dx
.L234:
mov ax,word ptr [bp-8]
mov dx,word ptr [bp-6]
push dx
push ax
mov ax,word ptr [0x1008]
mov dx,word ptr [0x100a]
pop bx
pop cx
cmp cx,dx
jl .L237
jg .L238
cmp bx,ax
jb .L237
jmp .L238
.L237:
mov ax,1
jmp .L239
.L238:
xor ax,ax
.L239:
xor dx,dx
or ax,dx
jz .L235
mov ax,word ptr [bp+8]
mov dx,word ptr [bp+10]
mov word ptr [bp-4],ax
mov word ptr [bp-2],dx
.L240:
mov ax,word ptr [bp-4]
mov dx,word ptr [bp-2]
push dx
push ax
mov ax,word ptr [bp+12]
mov dx,word ptr [bp+14]
pop bx
pop cx
cmp cx,dx
jl .L243
jg .L244
cmp bx,ax
jb .L243
jmp .L244
.L243:
mov ax,1
jmp .L245
.L244:
xor ax,ax
.L245:
xor dx,dx
or ax,dx
jz .L241
mov ax,word ptr [bp-4]
mov dx,word ptr [bp-2]
push dx
push ax
mov ax,4095
mov dx,0
pop bx
pop cx
and ax,bx
and dx,cx
mov word ptr [bp-16],ax
mov word ptr [bp-14],dx
mov ax,word ptr [bp-4]
mov dx,word ptr [bp-2]
push dx
push ax
mov ax,word ptr [bp+16]
mov dx,word ptr [bp+18]
pop bx
pop cx
sub bx,ax
sbb cx,dx
mov ax,bx
mov dx,cx
mov word ptr [bp-12],ax
mov word ptr [bp-10],dx
mov ax,word ptr [bp-12]
mov dx,word ptr [bp-10]
push dx
push ax
mov ax,0
mov dx,0
pop bx
pop cx
cmp cx,dx
jl .L251
jg .L250
cmp bx,ax
jae .L250
jmp .L251
.L250:
mov ax,1
jmp .L252
.L251:
xor ax,ax
.L252:
xor dx,dx
or ax,dx
jz .L248
mov ax,word ptr [bp-12]
mov dx,word ptr [bp-10]
push dx
push ax
mov ax,word ptr [bp+20]
mov dx,word ptr [bp+22]
pop bx
pop cx
cmp cx,dx
jl .L253
jg .L254
cmp bx,ax
jb .L253
jmp .L254
.L253:
mov ax,1
jmp .L255
.L254:
xor ax,ax
.L255:
xor dx,dx
or ax,dx
jz .L248
mov ax,1
jmp .L249
.L248:
mov ax,0
.L249:
xor dx,dx
or ax,dx
jz .L246
mov ax,8192
mov dx,0
push dx
push ax
mov ax,word ptr [bp-16]
mov dx,word ptr [bp-14]
pop bx
pop cx
add ax,bx
adc dx,cx
push dx
push ax
mov ax,4
mov dx,0
push dx
push ax
call f_rd
add sp,8
mov word ptr [bp-24],ax
mov word ptr [bp-22],dx
mov ax,word ptr [bp-24]
mov dx,word ptr [bp-22]
push dx
push ax
mov ax,word ptr [bp-8]
mov dx,word ptr [bp-6]
push dx
push ax
mov ax,4096
mov dx,0
pop bx
pop cx
call __mul32
push dx
push ax
mov ax,word ptr [bp-16]
mov dx,word ptr [bp-14]
pop bx
pop cx
add ax,bx
adc dx,cx
push dx
push ax
mov ax,4
mov dx,0
push dx
push ax
call f_rd
add sp,8
push dx
push ax
call f_norm
add sp,8
mov word ptr [bp-20],ax
mov word ptr [bp-18],dx
mov ax,word ptr [bp+24]
mov dx,word ptr [bp+26]
or ax,dx
jz .L256
mov ax,word ptr [bp-20]
mov dx,word ptr [bp-18]
push dx
push ax
mov ax,word ptr [bp-12]
mov dx,word ptr [bp-10]
push dx
push ax
mov ax,word ptr [bp-8]
mov dx,word ptr [bp-6]
push dx
push ax
mov ax,2
mov dx,0
push dx
push ax
call f_sample
add sp,12
pop bx
pop cx
add ax,bx
adc dx,cx
mov word ptr [bp-20],ax
mov word ptr [bp-18],dx
mov ax,word ptr [bp-20]
mov dx,word ptr [bp-18]
push dx
push ax
call f_ab
add sp,4
push dx
push ax
mov ax,word ptr [0x1040]
mov dx,word ptr [0x1042]
push dx
push ax
call f_mx
add sp,8
mov word ptr [0x1040],ax
mov word ptr [0x1042],dx
jmp .L257
.L256:
.L257:
mov ax,word ptr [bp-20]
mov dx,word ptr [bp-18]
push dx
push ax
mov ax,3584
mov dx,0
push dx
push ax
mov ax,word ptr [bp-12]
mov dx,word ptr [bp-10]
pop bx
pop cx
add ax,bx
adc dx,cx
push dx
push ax
mov ax,word ptr [bp-28]
mov dx,word ptr [bp-26]
pop bx
pop cx
sub bx,ax
sbb cx,dx
mov ax,bx
mov dx,cx
push dx
push ax
mov ax,0
mov dx,0
push dx
push ax
call f_wr
add sp,12
jmp .L247
.L246:
.L247:
mov ax,0
mov dx,0
push dx
push ax
mov ax,word ptr [bp-8]
mov dx,word ptr [bp-6]
push dx
push ax
mov ax,4096
mov dx,0
pop bx
pop cx
call __mul32
push dx
push ax
mov ax,word ptr [bp-16]
mov dx,word ptr [bp-14]
pop bx
pop cx
add ax,bx
adc dx,cx
push dx
push ax
mov ax,4
mov dx,0
push dx
push ax
call f_wr
add sp,12
.L242:
mov ax,word ptr [bp-4]
mov dx,word ptr [bp-2]
add word ptr [bp-4],1
adc word ptr [bp-2],0
jmp .L240
.L241:
mov ax,word ptr [bp-32]
mov dx,word ptr [bp-30]
or ax,dx
jz .L260
mov ax,3584
mov dx,0
push dx
push ax
mov ax,word ptr [bp-32]
mov dx,word ptr [bp-30]
push dx
push ax
mov ax,word ptr [bp-28]
mov dx,word ptr [bp-26]
push dx
push ax
mov ax,word ptr [bp-8]
mov dx,word ptr [bp-6]
push dx
push ax
mov ax,word ptr [bp+4]
mov dx,word ptr [bp+6]
push dx
push ax
call f_store
add sp,20
push dx
push ax
mov ax,0
mov dx,0
pop bx
pop cx
cmp cx,dx
jl .L262
jg .L263
cmp bx,ax
jb .L262
jmp .L263
.L262:
mov ax,1
jmp .L264
.L263:
xor ax,ax
.L264:
xor dx,dx
or ax,dx
jz .L260
mov ax,1
jmp .L261
.L260:
mov ax,0
.L261:
xor dx,dx
or ax,dx
jz .L258
mov ax,31
mov dx,0
neg ax
adc dx,0
neg dx
mov word ptr [0x1044],ax
mov word ptr [0x1046],dx
jmp .L259
.L258:
.L259:
.L236:
mov ax,word ptr [bp-8]
mov dx,word ptr [bp-6]
add word ptr [bp-8],1
adc word ptr [bp-6],0
jmp .L234
.L235:
mov ax,word ptr [bp+8]
mov dx,word ptr [bp+10]
mov word ptr [bp-4],ax
mov word ptr [bp-2],dx
.L265:
mov ax,word ptr [bp-4]
mov dx,word ptr [bp-2]
push dx
push ax
mov ax,word ptr [bp+12]
mov dx,word ptr [bp+14]
pop bx
pop cx
cmp cx,dx
jl .L268
jg .L269
cmp bx,ax
jb .L268
jmp .L269
.L268:
mov ax,1
jmp .L270
.L269:
xor ax,ax
.L270:
xor dx,dx
or ax,dx
jz .L266
mov ax,0
mov dx,0
push dx
push ax
mov ax,8192
mov dx,0
push dx
push ax
mov ax,word ptr [bp-4]
mov dx,word ptr [bp-2]
push dx
push ax
mov ax,4095
mov dx,0
pop bx
pop cx
and ax,bx
and dx,cx
pop bx
pop cx
add ax,bx
adc dx,cx
push dx
push ax
mov ax,4
mov dx,0
push dx
push ax
call f_wr
add sp,12
.L267:
mov ax,word ptr [bp-4]
mov dx,word ptr [bp-2]
add word ptr [bp-4],1
adc word ptr [bp-2],0
jmp .L265
.L266:
mov ax,word ptr [bp+4]
mov dx,word ptr [bp+6]
push dx
push ax
mov ax,1
mov dx,0
pop bx
pop cx
cmp cx,dx
jne .L274
cmp bx,ax
je .L273
jmp .L274
.L273:
mov ax,1
jmp .L275
.L274:
xor ax,ax
.L275:
xor dx,dx
or ax,dx
jz .L271
mov ax,1
mov dx,0
neg ax
adc dx,0
neg dx
mov word ptr [0x1018],ax
mov word ptr [0x101a],dx
jmp .L272
.L271:
.L272:
mov ax,word ptr [bp+4]
mov dx,word ptr [bp+6]
push dx
push ax
mov ax,2
mov dx,0
pop bx
pop cx
cmp cx,dx
jne .L279
cmp bx,ax
je .L278
jmp .L279
.L278:
mov ax,1
jmp .L280
.L279:
xor ax,ax
.L280:
xor dx,dx
or ax,dx
jz .L276
mov ax,1
mov dx,0
neg ax
adc dx,0
neg dx
mov word ptr [0x101c],ax
mov word ptr [0x101e],dx
jmp .L277
.L276:
.L277:
mov ax,0
mov dx,0
jmp .L233
xor ax,ax
xor dx,dx
.L233:
mov sp,bp
pop bp
ret
f_harmonic_pass:
push bp
mov bp,sp
sub sp,36
mov ax,word ptr [0x1000]
mov dx,word ptr [0x1002]
push dx
push ax
mov ax,255
mov dx,0
pop bx
pop cx
add ax,bx
adc dx,cx
push dx
push ax
mov ax,256
mov dx,0
pop bx
pop cx
call __sdiv32
push dx
push ax
mov ax,1
mov dx,0
pop bx
pop cx
add ax,bx
adc dx,cx
mov word ptr [bp-4],ax
mov word ptr [bp-2],dx
mov ax,1
mov dx,0
neg ax
adc dx,0
neg dx
mov word ptr [bp-12],ax
mov word ptr [bp-10],dx
call f_clear_accum
mov ax,0
mov dx,0
mov word ptr [bp-8],ax
mov word ptr [bp-6],dx
.L282:
mov ax,word ptr [bp-8]
mov dx,word ptr [bp-6]
push dx
push ax
mov ax,word ptr [bp-4]
mov dx,word ptr [bp-2]
pop bx
pop cx
cmp cx,dx
jl .L285
jg .L286
cmp bx,ax
jb .L285
jmp .L286
.L285:
mov ax,1
jmp .L287
.L286:
xor ax,ax
.L287:
xor dx,dx
or ax,dx
jz .L283
mov ax,word ptr [bp-8]
mov dx,word ptr [bp-6]
push dx
push ax
mov ax,15
mov dx,0
pop bx
pop cx
add ax,bx
adc dx,cx
push dx
push ax
mov ax,word ptr [bp-4]
mov dx,word ptr [bp-2]
push dx
push ax
mov ax,1
mov dx,0
pop bx
pop cx
sub bx,ax
sbb cx,dx
mov ax,bx
mov dx,cx
push dx
push ax
call f_mn
add sp,8
mov word ptr [bp-16],ax
mov word ptr [bp-14],dx
.L288:
mov ax,word ptr [bp-12]
mov dx,word ptr [bp-10]
push dx
push ax
mov ax,word ptr [bp-16]
mov dx,word ptr [bp-14]
pop bx
pop cx
cmp cx,dx
jl .L291
jg .L292
cmp bx,ax
jb .L291
jmp .L292
.L291:
mov ax,1
jmp .L293
.L292:
xor ax,ax
.L293:
xor dx,dx
or ax,dx
jz .L289
mov ax,word ptr [bp-12]
mov dx,word ptr [bp-10]
add word ptr [bp-12],1
adc word ptr [bp-10],0
mov ax,word ptr [bp-12]
mov dx,word ptr [bp-10]
push dx
push ax
call f_magnitude_frame
add sp,4
mov ax,word ptr [bp-8]
mov dx,word ptr [bp-6]
push dx
push ax
mov ax,350
mov dx,0
pop bx
pop cx
call __mul32
push dx
push ax
mov ax,word ptr [bp-4]
mov dx,word ptr [bp-2]
pop bx
pop cx
call __sdiv32
push dx
push ax
call f_poll
add sp,4
push dx
push ax
mov ax,0
mov dx,0
pop bx
pop cx
cmp cx,dx
jl .L296
jg .L297
cmp bx,ax
jb .L296
jmp .L297
.L296:
mov ax,1
jmp .L298
.L297:
xor ax,ax
.L298:
xor dx,dx
or ax,dx
jz .L294
mov ax,22
mov dx,0
neg ax
adc dx,0
neg dx
jmp .L281
jmp .L295
.L294:
.L295:
.L290:
jmp .L288
.L289:
mov ax,word ptr [bp-4]
mov dx,word ptr [bp-2]
push dx
push ax
mov ax,word ptr [bp-8]
mov dx,word ptr [bp-6]
push dx
push ax
call f_hpss_mask
add sp,8
mov ax,0
mov dx,0
mov word ptr [bp-20],ax
mov word ptr [bp-18],dx
.L299:
mov ax,word ptr [bp-20]
mov dx,word ptr [bp-18]
push dx
push ax
mov ax,word ptr [0x1008]
mov dx,word ptr [0x100a]
pop bx
pop cx
cmp cx,dx
jl .L302
jg .L303
cmp bx,ax
jb .L302
jmp .L303
.L302:
mov ax,1
jmp .L304
.L303:
xor ax,ax
.L304:
xor dx,dx
or ax,dx
jz .L300
mov ax,2048
mov dx,0
push dx
push ax
mov ax,word ptr [bp-8]
mov dx,word ptr [bp-6]
push dx
push ax
mov ax,256
mov dx,0
pop bx
pop cx
call __mul32
push dx
push ax
mov ax,word ptr [bp-20]
mov dx,word ptr [bp-18]
push dx
push ax
mov ax,1
mov dx,0
push dx
push ax
mov ax,0
mov dx,0
push dx
push ax
call f_frame
add sp,20
mov ax,0
mov dx,0
mov word ptr [bp-24],ax
mov word ptr [bp-22],dx
.L305:
mov ax,word ptr [bp-24]
mov dx,word ptr [bp-22]
push dx
push ax
mov ax,2048
mov dx,0
pop bx
pop cx
cmp cx,dx
jl .L308
jg .L309
cmp bx,ax
jb .L308
jmp .L309
.L308:
mov ax,1
jmp .L310
.L309:
xor ax,ax
.L310:
xor dx,dx
or ax,dx
jz .L306
mov ax,9000
mov dx,0
push dx
push ax
mov ax,word ptr [bp-24]
mov dx,word ptr [bp-22]
push dx
push ax
mov ax,1024
mov dx,0
pop bx
pop cx
cmp cx,dx
jl .L313
jg .L314
cmp bx,ax
jbe .L313
jmp .L314
.L313:
mov ax,1
jmp .L315
.L314:
xor ax,ax
.L315:
xor dx,dx
or ax,dx
jz .L311
mov ax,word ptr [bp-24]
mov dx,word ptr [bp-22]
jmp .L312
.L311:
mov ax,2048
mov dx,0
push dx
push ax
mov ax,word ptr [bp-24]
mov dx,word ptr [bp-22]
pop bx
pop cx
sub bx,ax
sbb cx,dx
mov ax,bx
mov dx,cx
.L312:
pop bx
pop cx
add ax,bx
adc dx,cx
push dx
push ax
mov ax,0
mov dx,0
push dx
push ax
call f_rd
add sp,8
mov word ptr [bp-28],ax
mov word ptr [bp-26],dx
mov ax,word ptr [bp-28]
mov dx,word ptr [bp-26]
push dx
push ax
mov ax,word ptr [bp-24]
mov dx,word ptr [bp-22]
push dx
push ax
mov ax,1
mov dx,0
push dx
push ax
call f_rd
add sp,8
push dx
push ax
call f_qmul
add sp,8
push dx
push ax
mov ax,word ptr [bp-24]
mov dx,word ptr [bp-22]
push dx
push ax
mov ax,1
mov dx,0
push dx
push ax
call f_wr
add sp,12
mov ax,word ptr [bp-28]
mov dx,word ptr [bp-26]
push dx
push ax
mov ax,4096
mov dx,0
push dx
push ax
mov ax,word ptr [bp-24]
mov dx,word ptr [bp-22]
pop bx
pop cx
add ax,bx
adc dx,cx
push dx
push ax
mov ax,1
mov dx,0
push dx
push ax
call f_rd
add sp,8
push dx
push ax
call f_qmul
add sp,8
push dx
push ax
mov ax,4096
mov dx,0
push dx
push ax
mov ax,word ptr [bp-24]
mov dx,word ptr [bp-22]
pop bx
pop cx
add ax,bx
adc dx,cx
push dx
push ax
mov ax,1
mov dx,0
push dx
push ax
call f_wr
add sp,12
.L307:
mov ax,word ptr [bp-24]
mov dx,word ptr [bp-22]
add word ptr [bp-24],1
adc word ptr [bp-22],0
jmp .L305
.L306:
mov ax,2048
mov dx,0
push dx
push ax
mov ax,word ptr [bp-8]
mov dx,word ptr [bp-6]
push dx
push ax
mov ax,256
mov dx,0
pop bx
pop cx
call __mul32
push dx
push ax
mov ax,word ptr [bp-20]
mov dx,word ptr [bp-18]
push dx
push ax
mov ax,1
mov dx,0
push dx
push ax
call f_add_fft
add sp,16
.L301:
mov ax,word ptr [bp-20]
mov dx,word ptr [bp-18]
add word ptr [bp-20],1
adc word ptr [bp-18],0
jmp .L299
.L300:
mov ax,0
mov dx,0
push dx
push ax
mov ax,word ptr [0x1000]
mov dx,word ptr [0x1002]
push dx
push ax
mov ax,1024
mov dx,0
push dx
push ax
mov ax,word ptr [bp-8]
mov dx,word ptr [bp-6]
push dx
push ax
mov ax,256
mov dx,0
pop bx
pop cx
call __mul32
push dx
push ax
mov ax,256
mov dx,0
pop bx
pop cx
add ax,bx
adc dx,cx
push dx
push ax
mov ax,word ptr [bp-8]
mov dx,word ptr [bp-6]
push dx
push ax
mov ax,256
mov dx,0
pop bx
pop cx
call __mul32
push dx
push ax
mov ax,1
mov dx,0
push dx
push ax
call f_flush
add sp,24
mov ax,word ptr [bp-8]
mov dx,word ptr [bp-6]
push dx
push ax
mov ax,350
mov dx,0
pop bx
pop cx
call __mul32
push dx
push ax
mov ax,word ptr [bp-4]
mov dx,word ptr [bp-2]
pop bx
pop cx
call __sdiv32
push dx
push ax
call f_poll
add sp,4
push dx
push ax
mov ax,0
mov dx,0
pop bx
pop cx
cmp cx,dx
jl .L320
jg .L321
cmp bx,ax
jb .L320
jmp .L321
.L320:
mov ax,1
jmp .L322
.L321:
xor ax,ax
.L322:
xor dx,dx
or ax,dx
jnz .L318
mov ax,word ptr [0x1044]
mov dx,word ptr [0x1046]
push dx
push ax
mov ax,0
mov dx,0
pop bx
pop cx
cmp cx,dx
jl .L323
jg .L324
cmp bx,ax
jb .L323
jmp .L324
.L323:
mov ax,1
jmp .L325
.L324:
xor ax,ax
.L325:
xor dx,dx
or ax,dx
jnz .L318
mov ax,0
jmp .L319
.L318:
mov ax,1
.L319:
xor dx,dx
or ax,dx
jz .L316
mov ax,word ptr [0x1044]
mov dx,word ptr [0x1046]
push dx
push ax
mov ax,0
mov dx,0
pop bx
pop cx
cmp cx,dx
jl .L328
jg .L329
cmp bx,ax
jb .L328
jmp .L329
.L328:
mov ax,1
jmp .L330
.L329:
xor ax,ax
.L330:
xor dx,dx
or ax,dx
jz .L326
mov ax,word ptr [0x1044]
mov dx,word ptr [0x1046]
jmp .L327
.L326:
mov ax,22
mov dx,0
neg ax
adc dx,0
neg dx
.L327:
jmp .L281
jmp .L317
.L316:
.L317:
.L284:
mov ax,word ptr [bp-8]
mov dx,word ptr [bp-6]
add word ptr [bp-8],1
adc word ptr [bp-6],0
jmp .L282
.L283:
mov ax,1024
mov dx,0
push dx
push ax
mov ax,word ptr [0x1000]
mov dx,word ptr [0x1002]
pop bx
pop cx
add ax,bx
adc dx,cx
mov word ptr [bp-36],ax
mov word ptr [bp-34],dx
mov ax,word ptr [bp-4]
mov dx,word ptr [bp-2]
push dx
push ax
mov ax,256
mov dx,0
pop bx
pop cx
call __mul32
mov word ptr [bp-32],ax
mov word ptr [bp-30],dx
.L331:
mov ax,word ptr [bp-32]
mov dx,word ptr [bp-30]
push dx
push ax
mov ax,word ptr [bp-36]
mov dx,word ptr [bp-34]
pop bx
pop cx
cmp cx,dx
jl .L334
jg .L335
cmp bx,ax
jb .L334
jmp .L335
.L334:
mov ax,1
jmp .L336
.L335:
xor ax,ax
.L336:
xor dx,dx
or ax,dx
jz .L332
mov ax,0
mov dx,0
push dx
push ax
mov ax,word ptr [0x1000]
mov dx,word ptr [0x1002]
push dx
push ax
mov ax,1024
mov dx,0
push dx
push ax
mov ax,word ptr [bp-36]
mov dx,word ptr [bp-34]
push dx
push ax
mov ax,word ptr [bp-32]
mov dx,word ptr [bp-30]
push dx
push ax
mov ax,256
mov dx,0
pop bx
pop cx
add ax,bx
adc dx,cx
push dx
push ax
call f_mn
add sp,8
push dx
push ax
mov ax,word ptr [bp-32]
mov dx,word ptr [bp-30]
push dx
push ax
mov ax,1
mov dx,0
push dx
push ax
call f_flush
add sp,24
.L333:
mov ax,word ptr [bp-32]
mov dx,word ptr [bp-30]
push dx
push ax
mov ax,256
mov dx,0
pop bx
pop cx
add ax,bx
adc dx,cx
mov word ptr [bp-32],ax
mov word ptr [bp-30],dx
jmp .L331
.L332:
call f_invalidate
mov ax,0
mov dx,0
jmp .L281
xor ax,ax
xor dx,dx
.L281:
mov sp,bp
pop bp
ret
f_residual_pass:
push bp
mov bp,sp
sub sp,40
mov ax,word ptr [0x1004]
mov dx,word ptr [0x1006]
push dx
push ax
mov ax,127
mov dx,0
pop bx
pop cx
add ax,bx
adc dx,cx
push dx
push ax
mov ax,128
mov dx,0
pop bx
pop cx
call __sdiv32
push dx
push ax
mov ax,1
mov dx,0
pop bx
pop cx
add ax,bx
adc dx,cx
mov word ptr [bp-4],ax
mov word ptr [bp-2],dx
mov ax,128
mov dx,0
push dx
push ax
call f_pos_reset
add sp,4
call f_clear_accum
mov ax,0
mov dx,0
mov word ptr [bp-8],ax
mov word ptr [bp-6],dx
.L338:
mov ax,word ptr [bp-8]
mov dx,word ptr [bp-6]
push dx
push ax
mov ax,word ptr [bp-4]
mov dx,word ptr [bp-2]
pop bx
pop cx
cmp cx,dx
jl .L341
jg .L342
cmp bx,ax
jb .L341
jmp .L342
.L341:
mov ax,1
jmp .L343
.L342:
xor ax,ax
.L343:
xor dx,dx
or ax,dx
jz .L339
call f_pos_rounded
mov word ptr [bp-28],ax
mov word ptr [bp-26],dx
mov ax,0
mov dx,0
mov word ptr [bp-12],ax
mov word ptr [bp-10],dx
.L344:
mov ax,word ptr [bp-12]
mov dx,word ptr [bp-10]
push dx
push ax
mov ax,word ptr [0x1008]
mov dx,word ptr [0x100a]
pop bx
pop cx
cmp cx,dx
jl .L347
jg .L348
cmp bx,ax
jb .L347
jmp .L348
.L347:
mov ax,1
jmp .L349
.L348:
xor ax,ax
.L349:
xor dx,dx
or ax,dx
jz .L345
mov ax,0
mov dx,0
mov word ptr [bp-16],ax
mov word ptr [bp-14],dx
.L350:
mov ax,word ptr [bp-16]
mov dx,word ptr [bp-14]
push dx
push ax
mov ax,512
mov dx,0
pop bx
pop cx
cmp cx,dx
jl .L353
jg .L354
cmp bx,ax
jb .L353
jmp .L354
.L353:
mov ax,1
jmp .L355
.L354:
xor ax,ax
.L355:
xor dx,dx
or ax,dx
jz .L351
mov ax,word ptr [bp-8]
mov dx,word ptr [bp-6]
push dx
push ax
mov ax,128
mov dx,0
pop bx
pop cx
call __mul32
push dx
push ax
mov ax,word ptr [bp-16]
mov dx,word ptr [bp-14]
pop bx
pop cx
add ax,bx
adc dx,cx
push dx
push ax
mov ax,4095
mov dx,0
pop bx
pop cx
and ax,bx
and dx,cx
mov word ptr [bp-20],ax
mov word ptr [bp-18],dx
mov ax,512
mov dx,0
push dx
push ax
mov ax,word ptr [bp-16]
mov dx,word ptr [bp-14]
push dx
push ax
call f_hann
add sp,8
mov word ptr [bp-36],ax
mov word ptr [bp-34],dx
mov ax,word ptr [bp-28]
mov dx,word ptr [bp-26]
push dx
push ax
mov ax,256
mov dx,0
pop bx
pop cx
sub bx,ax
sbb cx,dx
mov ax,bx
mov dx,cx
push dx
push ax
mov ax,word ptr [bp-16]
mov dx,word ptr [bp-14]
pop bx
pop cx
add ax,bx
adc dx,cx
push dx
push ax
mov ax,word ptr [bp-12]
mov dx,word ptr [bp-10]
push dx
push ax
mov ax,0
mov dx,0
push dx
push ax
call f_sample
add sp,12
push dx
push ax
mov ax,word ptr [bp-28]
mov dx,word ptr [bp-26]
push dx
push ax
mov ax,256
mov dx,0
pop bx
pop cx
sub bx,ax
sbb cx,dx
mov ax,bx
mov dx,cx
push dx
push ax
mov ax,word ptr [bp-16]
mov dx,word ptr [bp-14]
pop bx
pop cx
add ax,bx
adc dx,cx
push dx
push ax
mov ax,word ptr [bp-12]
mov dx,word ptr [bp-10]
push dx
push ax
mov ax,1
mov dx,0
push dx
push ax
call f_sample
add sp,12
pop bx
pop cx
sub bx,ax
sbb cx,dx
mov ax,bx
mov dx,cx
mov word ptr [bp-32],ax
mov word ptr [bp-30],dx
mov ax,word ptr [bp-12]
mov dx,word ptr [bp-10]
push dx
push ax
mov ax,4096
mov dx,0
pop bx
pop cx
call __mul32
push dx
push ax
mov ax,word ptr [bp-20]
mov dx,word ptr [bp-18]
pop bx
pop cx
add ax,bx
adc dx,cx
push dx
push ax
mov ax,4
mov dx,0
push dx
push ax
call f_rd
add sp,8
push dx
push ax
mov ax,word ptr [bp-36]
mov dx,word ptr [bp-34]
push dx
push ax
mov ax,word ptr [bp-32]
mov dx,word ptr [bp-30]
push dx
push ax
call f_qmul
add sp,8
pop bx
pop cx
add ax,bx
adc dx,cx
push dx
push ax
mov ax,word ptr [bp-12]
mov dx,word ptr [bp-10]
push dx
push ax
mov ax,4096
mov dx,0
pop bx
pop cx
call __mul32
push dx
push ax
mov ax,word ptr [bp-20]
mov dx,word ptr [bp-18]
pop bx
pop cx
add ax,bx
adc dx,cx
push dx
push ax
mov ax,4
mov dx,0
push dx
push ax
call f_wr
add sp,12
mov ax,word ptr [bp-12]
mov dx,word ptr [bp-10]
push dx
push ax
mov ax,0
mov dx,0
pop bx
pop cx
cmp cx,dx
jne .L359
cmp bx,ax
je .L358
jmp .L359
.L358:
mov ax,1
jmp .L360
.L359:
xor ax,ax
.L360:
xor dx,dx
or ax,dx
jz .L356
mov ax,8192
mov dx,0
push dx
push ax
mov ax,word ptr [bp-20]
mov dx,word ptr [bp-18]
pop bx
pop cx
add ax,bx
adc dx,cx
push dx
push ax
mov ax,4
mov dx,0
push dx
push ax
call f_rd
add sp,8
push dx
push ax
mov ax,word ptr [bp-36]
mov dx,word ptr [bp-34]
pop bx
pop cx
add ax,bx
adc dx,cx
push dx
push ax
mov ax,8192
mov dx,0
push dx
push ax
mov ax,word ptr [bp-20]
mov dx,word ptr [bp-18]
pop bx
pop cx
add ax,bx
adc dx,cx
push dx
push ax
mov ax,4
mov dx,0
push dx
push ax
call f_wr
add sp,12
jmp .L357
.L356:
.L357:
.L352:
mov ax,word ptr [bp-16]
mov dx,word ptr [bp-14]
add word ptr [bp-16],1
adc word ptr [bp-14],0
jmp .L350
.L351:
.L346:
mov ax,word ptr [bp-12]
mov dx,word ptr [bp-10]
add word ptr [bp-12],1
adc word ptr [bp-10],0
jmp .L344
.L345:
mov ax,0
mov dx,0
push dx
push ax
mov ax,word ptr [0x1004]
mov dx,word ptr [0x1006]
push dx
push ax
mov ax,256
mov dx,0
push dx
push ax
mov ax,word ptr [bp-8]
mov dx,word ptr [bp-6]
push dx
push ax
mov ax,128
mov dx,0
pop bx
pop cx
call __mul32
push dx
push ax
mov ax,128
mov dx,0
pop bx
pop cx
add ax,bx
adc dx,cx
push dx
push ax
mov ax,word ptr [bp-8]
mov dx,word ptr [bp-6]
push dx
push ax
mov ax,128
mov dx,0
pop bx
pop cx
call __mul32
push dx
push ax
mov ax,2
mov dx,0
push dx
push ax
call f_flush
add sp,24
call f_pos_next
mov ax,350
mov dx,0
push dx
push ax
mov ax,word ptr [bp-8]
mov dx,word ptr [bp-6]
push dx
push ax
mov ax,150
mov dx,0
pop bx
pop cx
call __mul32
push dx
push ax
mov ax,word ptr [bp-4]
mov dx,word ptr [bp-2]
pop bx
pop cx
call __sdiv32
pop bx
pop cx
add ax,bx
adc dx,cx
push dx
push ax
call f_poll
add sp,4
push dx
push ax
mov ax,0
mov dx,0
pop bx
pop cx
cmp cx,dx
jl .L365
jg .L366
cmp bx,ax
jb .L365
jmp .L366
.L365:
mov ax,1
jmp .L367
.L366:
xor ax,ax
.L367:
xor dx,dx
or ax,dx
jnz .L363
mov ax,word ptr [0x1044]
mov dx,word ptr [0x1046]
push dx
push ax
mov ax,0
mov dx,0
pop bx
pop cx
cmp cx,dx
jl .L368
jg .L369
cmp bx,ax
jb .L368
jmp .L369
.L368:
mov ax,1
jmp .L370
.L369:
xor ax,ax
.L370:
xor dx,dx
or ax,dx
jnz .L363
mov ax,0
jmp .L364
.L363:
mov ax,1
.L364:
xor dx,dx
or ax,dx
jz .L361
mov ax,word ptr [0x1044]
mov dx,word ptr [0x1046]
push dx
push ax
mov ax,0
mov dx,0
pop bx
pop cx
cmp cx,dx
jl .L373
jg .L374
cmp bx,ax
jb .L373
jmp .L374
.L373:
mov ax,1
jmp .L375
.L374:
xor ax,ax
.L375:
xor dx,dx
or ax,dx
jz .L371
mov ax,word ptr [0x1044]
mov dx,word ptr [0x1046]
jmp .L372
.L371:
mov ax,22
mov dx,0
neg ax
adc dx,0
neg dx
.L372:
jmp .L337
jmp .L362
.L361:
.L362:
.L340:
mov ax,word ptr [bp-8]
mov dx,word ptr [bp-6]
add word ptr [bp-8],1
adc word ptr [bp-6],0
jmp .L338
.L339:
mov ax,256
mov dx,0
push dx
push ax
mov ax,word ptr [0x1004]
mov dx,word ptr [0x1006]
pop bx
pop cx
add ax,bx
adc dx,cx
mov word ptr [bp-40],ax
mov word ptr [bp-38],dx
mov ax,word ptr [bp-4]
mov dx,word ptr [bp-2]
push dx
push ax
mov ax,128
mov dx,0
pop bx
pop cx
call __mul32
mov word ptr [bp-24],ax
mov word ptr [bp-22],dx
.L376:
mov ax,word ptr [bp-24]
mov dx,word ptr [bp-22]
push dx
push ax
mov ax,word ptr [bp-40]
mov dx,word ptr [bp-38]
pop bx
pop cx
cmp cx,dx
jl .L379
jg .L380
cmp bx,ax
jb .L379
jmp .L380
.L379:
mov ax,1
jmp .L381
.L380:
xor ax,ax
.L381:
xor dx,dx
or ax,dx
jz .L377
mov ax,0
mov dx,0
push dx
push ax
mov ax,word ptr [0x1004]
mov dx,word ptr [0x1006]
push dx
push ax
mov ax,256
mov dx,0
push dx
push ax
mov ax,word ptr [bp-40]
mov dx,word ptr [bp-38]
push dx
push ax
mov ax,word ptr [bp-24]
mov dx,word ptr [bp-22]
push dx
push ax
mov ax,128
mov dx,0
pop bx
pop cx
add ax,bx
adc dx,cx
push dx
push ax
call f_mn
add sp,8
push dx
push ax
mov ax,word ptr [bp-24]
mov dx,word ptr [bp-22]
push dx
push ax
mov ax,2
mov dx,0
push dx
push ax
call f_flush
add sp,24
.L378:
mov ax,word ptr [bp-24]
mov dx,word ptr [bp-22]
push dx
push ax
mov ax,128
mov dx,0
pop bx
pop cx
add ax,bx
adc dx,cx
mov word ptr [bp-24],ax
mov word ptr [bp-22],dx
jmp .L376
.L377:
call f_invalidate
mov ax,0
mov dx,0
jmp .L337
xor ax,ax
xor dx,dx
.L337:
mov sp,bp
pop bp
ret
f_phase_pass:
push bp
mov bp,sp
sub sp,104
mov ax,word ptr [0x1004]
mov dx,word ptr [0x1006]
push dx
push ax
mov ax,511
mov dx,0
pop bx
pop cx
add ax,bx
adc dx,cx
push dx
push ax
mov ax,512
mov dx,0
pop bx
pop cx
call __sdiv32
push dx
push ax
mov ax,1
mov dx,0
pop bx
pop cx
add ax,bx
adc dx,cx
mov word ptr [bp-4],ax
mov word ptr [bp-2],dx
mov ax,512
mov dx,0
push dx
push ax
call f_pos_reset
add sp,4
call f_clear_accum
mov ax,0
mov dx,0
mov word ptr [bp-24],ax
mov word ptr [bp-22],dx
mov ax,0
mov dx,0
mov word ptr [0x1040],ax
mov word ptr [0x1042],dx
mov ax,0
mov dx,0
mov word ptr [bp-16],ax
mov word ptr [bp-14],dx
.L383:
mov ax,word ptr [bp-16]
mov dx,word ptr [bp-14]
push dx
push ax
mov ax,2049
mov dx,0
pop bx
pop cx
cmp cx,dx
jl .L386
jg .L387
cmp bx,ax
jb .L386
jmp .L387
.L386:
mov ax,1
jmp .L388
.L387:
xor ax,ax
.L388:
xor dx,dx
or ax,dx
jz .L384
mov ax,0
mov dx,0
push dx
push ax
mov ax,word ptr [bp-16]
mov dx,word ptr [bp-14]
push dx
push ax
mov ax,3
mov dx,0
push dx
push ax
call f_wr
add sp,12
.L385:
mov ax,word ptr [bp-16]
mov dx,word ptr [bp-14]
add word ptr [bp-16],1
adc word ptr [bp-14],0
jmp .L383
.L384:
mov ax,0
mov dx,0
mov word ptr [bp-8],ax
mov word ptr [bp-6],dx
.L389:
mov ax,word ptr [bp-8]
mov dx,word ptr [bp-6]
push dx
push ax
mov ax,word ptr [bp-4]
mov dx,word ptr [bp-2]
pop bx
pop cx
cmp cx,dx
jl .L392
jg .L393
cmp bx,ax
jb .L392
jmp .L393
.L392:
mov ax,1
jmp .L394
.L393:
xor ax,ax
.L394:
xor dx,dx
or ax,dx
jz .L390
call f_pos_rounded
mov word ptr [bp-20],ax
mov word ptr [bp-18],dx
mov ax,word ptr [bp-20]
mov dx,word ptr [bp-18]
push dx
push ax
mov ax,word ptr [bp-24]
mov dx,word ptr [bp-22]
pop bx
pop cx
sub bx,ax
sbb cx,dx
mov ax,bx
mov dx,cx
mov word ptr [bp-28],ax
mov word ptr [bp-26],dx
mov ax,0
mov dx,0
mov word ptr [bp-12],ax
mov word ptr [bp-10],dx
.L395:
mov ax,word ptr [bp-12]
mov dx,word ptr [bp-10]
push dx
push ax
mov ax,word ptr [0x1008]
mov dx,word ptr [0x100a]
pop bx
pop cx
cmp cx,dx
jl .L398
jg .L399
cmp bx,ax
jb .L398
jmp .L399
.L398:
mov ax,1
jmp .L400
.L399:
xor ax,ax
.L400:
xor dx,dx
or ax,dx
jz .L396
mov ax,4096
mov dx,0
push dx
push ax
mov ax,word ptr [bp-20]
mov dx,word ptr [bp-18]
push dx
push ax
mov ax,word ptr [bp-12]
mov dx,word ptr [bp-10]
push dx
push ax
mov ax,1
mov dx,0
push dx
push ax
mov ax,word ptr [bp-12]
mov dx,word ptr [bp-10]
pop bx
pop cx
add ax,bx
adc dx,cx
push dx
push ax
mov ax,1
mov dx,0
push dx
push ax
call f_frame
add sp,20
.L397:
mov ax,word ptr [bp-12]
mov dx,word ptr [bp-10]
add word ptr [bp-12],1
adc word ptr [bp-10],0
jmp .L395
.L396:
mov ax,0
mov dx,0
mov word ptr [bp-52],ax
mov word ptr [bp-50],dx
mov ax,0
mov dx,0
mov word ptr [bp-16],ax
mov word ptr [bp-14],dx
.L401:
mov ax,word ptr [bp-16]
mov dx,word ptr [bp-14]
push dx
push ax
mov ax,2049
mov dx,0
pop bx
pop cx
cmp cx,dx
jl .L404
jg .L405
cmp bx,ax
jb .L404
jmp .L405
.L404:
mov ax,1
jmp .L406
.L405:
xor ax,ax
.L406:
xor dx,dx
or ax,dx
jz .L402
mov ax,word ptr [bp-16]
mov dx,word ptr [bp-14]
push dx
push ax
mov ax,1
mov dx,0
push dx
push ax
call f_rd
add sp,8
mov word ptr [bp-80],ax
mov word ptr [bp-78],dx
mov ax,4096
mov dx,0
push dx
push ax
mov ax,word ptr [bp-16]
mov dx,word ptr [bp-14]
pop bx
pop cx
add ax,bx
adc dx,cx
push dx
push ax
mov ax,1
mov dx,0
push dx
push ax
call f_rd
add sp,8
mov word ptr [bp-84],ax
mov word ptr [bp-82],dx
mov ax,word ptr [bp-84]
mov dx,word ptr [bp-82]
push dx
push ax
mov ax,word ptr [bp-80]
mov dx,word ptr [bp-78]
push dx
push ax
call f_hypotq
add sp,8
mov word ptr [bp-48],ax
mov word ptr [bp-46],dx
mov ax,0
mov dx,0
mov word ptr [bp-32],ax
mov word ptr [bp-30],dx
mov ax,word ptr [bp-84]
mov dx,word ptr [bp-82]
push dx
push ax
mov ax,word ptr [bp-80]
mov dx,word ptr [bp-78]
push dx
push ax
call f_phase
add sp,8
mov word ptr [bp-36],ax
mov word ptr [bp-34],dx
mov ax,word ptr [bp-36]
mov dx,word ptr [bp-34]
push dx
push ax
mov ax,8196
mov dx,0
push dx
push ax
mov ax,word ptr [bp-16]
mov dx,word ptr [bp-14]
pop bx
pop cx
add ax,bx
adc dx,cx
push dx
push ax
mov ax,3
mov dx,0
push dx
push ax
call f_wr
add sp,12
mov ax,word ptr [0x1008]
mov dx,word ptr [0x100a]
push dx
push ax
mov ax,2
mov dx,0
pop bx
pop cx
cmp cx,dx
jne .L410
cmp bx,ax
je .L409
jmp .L410
.L409:
mov ax,1
jmp .L411
.L410:
xor ax,ax
.L411:
xor dx,dx
or ax,dx
jz .L407
mov ax,word ptr [bp-16]
mov dx,word ptr [bp-14]
push dx
push ax
mov ax,2
mov dx,0
push dx
push ax
call f_rd
add sp,8
mov word ptr [bp-96],ax
mov word ptr [bp-94],dx
mov ax,4096
mov dx,0
push dx
push ax
mov ax,word ptr [bp-16]
mov dx,word ptr [bp-14]
pop bx
pop cx
add ax,bx
adc dx,cx
push dx
push ax
mov ax,2
mov dx,0
push dx
push ax
call f_rd
add sp,8
mov word ptr [bp-100],ax
mov word ptr [bp-98],dx
mov ax,word ptr [bp-100]
mov dx,word ptr [bp-98]
push dx
push ax
mov ax,word ptr [bp-96]
mov dx,word ptr [bp-94]
push dx
push ax
call f_hypotq
add sp,8
mov word ptr [bp-72],ax
mov word ptr [bp-70],dx
mov ax,word ptr [bp-100]
mov dx,word ptr [bp-98]
push dx
push ax
mov ax,word ptr [bp-96]
mov dx,word ptr [bp-94]
push dx
push ax
call f_phase
add sp,8
push dx
push ax
mov ax,10245
mov dx,0
push dx
push ax
mov ax,word ptr [bp-16]
mov dx,word ptr [bp-14]
pop bx
pop cx
add ax,bx
adc dx,cx
push dx
push ax
mov ax,3
mov dx,0
push dx
push ax
call f_wr
add sp,12
mov ax,word ptr [bp-72]
mov dx,word ptr [bp-70]
push dx
push ax
mov ax,word ptr [bp-48]
mov dx,word ptr [bp-46]
pop bx
pop cx
cmp cx,dx
jl .L415
jg .L414
cmp bx,ax
ja .L414
jmp .L415
.L414:
mov ax,1
jmp .L416
.L415:
xor ax,ax
.L416:
xor dx,dx
or ax,dx
jz .L412
mov ax,1
mov dx,0
mov word ptr [bp-32],ax
mov word ptr [bp-30],dx
mov ax,10245
mov dx,0
push dx
push ax
mov ax,word ptr [bp-16]
mov dx,word ptr [bp-14]
pop bx
pop cx
add ax,bx
adc dx,cx
push dx
push ax
mov ax,3
mov dx,0
push dx
push ax
call f_rd
add sp,8
mov word ptr [bp-36],ax
mov word ptr [bp-34],dx
jmp .L413
.L412:
.L413:
mov ax,word ptr [bp-72]
mov dx,word ptr [bp-70]
push dx
push ax
mov ax,word ptr [bp-48]
mov dx,word ptr [bp-46]
push dx
push ax
call f_hypotq
add sp,8
mov word ptr [bp-48],ax
mov word ptr [bp-46],dx
jmp .L408
.L407:
.L408:
mov ax,word ptr [bp-48]
mov dx,word ptr [bp-46]
push dx
push ax
mov ax,12294
mov dx,0
push dx
push ax
mov ax,word ptr [bp-16]
mov dx,word ptr [bp-14]
pop bx
pop cx
add ax,bx
adc dx,cx
push dx
push ax
mov ax,3
mov dx,0
push dx
push ax
call f_wr
add sp,12
mov ax,word ptr [bp-48]
mov dx,word ptr [bp-46]
push dx
push ax
mov ax,word ptr [bp-52]
mov dx,word ptr [bp-50]
push dx
push ax
call f_mx
add sp,8
mov word ptr [bp-52],ax
mov word ptr [bp-50],dx
mov ax,word ptr [bp-8]
mov dx,word ptr [bp-6]
or ax,dx
jz .L417
mov ax,word ptr [bp-36]
mov dx,word ptr [bp-34]
push dx
push ax
mov ax,4098
mov dx,0
push dx
push ax
mov ax,word ptr [bp-32]
mov dx,word ptr [bp-30]
push dx
push ax
mov ax,2049
mov dx,0
pop bx
pop cx
call __mul32
pop bx
pop cx
add ax,bx
adc dx,cx
push dx
push ax
mov ax,word ptr [bp-16]
mov dx,word ptr [bp-14]
pop bx
pop cx
add ax,bx
adc dx,cx
push dx
push ax
mov ax,3
mov dx,0
push dx
push ax
call f_rd
add sp,8
pop bx
pop cx
sub bx,ax
sbb cx,dx
mov ax,bx
mov dx,cx
push dx
push ax
mov ax,word ptr [bp-16]
mov dx,word ptr [bp-14]
push dx
push ax
mov ax,4096
mov dx,0
pop bx
pop cx
call __mul32
push dx
push ax
mov ax,word ptr [bp-28]
mov dx,word ptr [bp-26]
pop bx
pop cx
call __mul32
pop bx
pop cx
sub bx,ax
sbb cx,dx
mov ax,bx
mov dx,cx
push dx
push ax
call f_wrap
add sp,4
mov word ptr [bp-40],ax
mov word ptr [bp-38],dx
mov ax,word ptr [bp-16]
mov dx,word ptr [bp-14]
push dx
push ax
mov ax,4096
mov dx,0
pop bx
pop cx
call __mul32
push dx
push ax
mov ax,512
mov dx,0
push dx
push ax
mov ax,word ptr [bp-28]
mov dx,word ptr [bp-26]
pop bx
pop cx
sub bx,ax
sbb cx,dx
mov ax,bx
mov dx,cx
pop bx
pop cx
call __mul32
push dx
push ax
mov ax,word ptr [bp-40]
mov dx,word ptr [bp-38]
push dx
push ax
mov ax,word ptr [bp-28]
mov dx,word ptr [bp-26]
pop bx
pop cx
call __sdiv32
push dx
push ax
mov ax,512
mov dx,0
push dx
push ax
mov ax,word ptr [bp-28]
mov dx,word ptr [bp-26]
pop bx
pop cx
sub bx,ax
sbb cx,dx
mov ax,bx
mov dx,cx
pop bx
pop cx
call __mul32
pop bx
pop cx
add ax,bx
adc dx,cx
push dx
push ax
mov ax,word ptr [bp-40]
mov dx,word ptr [bp-38]
push dx
push ax
mov ax,word ptr [bp-28]
mov dx,word ptr [bp-26]
pop bx
pop cx
call __smod32
push dx
push ax
mov ax,512
mov dx,0
push dx
push ax
mov ax,word ptr [bp-28]
mov dx,word ptr [bp-26]
pop bx
pop cx
sub bx,ax
sbb cx,dx
mov ax,bx
mov dx,cx
pop bx
pop cx
call __mul32
push dx
push ax
mov ax,word ptr [bp-28]
mov dx,word ptr [bp-26]
pop bx
pop cx
call __sdiv32
pop bx
pop cx
add ax,bx
adc dx,cx
mov word ptr [bp-44],ax
mov word ptr [bp-42],dx
mov ax,word ptr [bp-16]
mov dx,word ptr [bp-14]
push dx
push ax
mov ax,3
mov dx,0
push dx
push ax
call f_rd
add sp,8
push dx
push ax
mov ax,word ptr [bp-44]
mov dx,word ptr [bp-42]
pop bx
pop cx
add ax,bx
adc dx,cx
push dx
push ax
call f_wrap
add sp,4
push dx
push ax
mov ax,2049
mov dx,0
push dx
push ax
mov ax,word ptr [bp-16]
mov dx,word ptr [bp-14]
pop bx
pop cx
add ax,bx
adc dx,cx
push dx
push ax
mov ax,3
mov dx,0
push dx
push ax
call f_wr
add sp,12
jmp .L418
.L417:
.L418:
.L403:
mov ax,word ptr [bp-16]
mov dx,word ptr [bp-14]
add word ptr [bp-16],1
adc word ptr [bp-14],0
jmp .L401
.L402:
mov ax,word ptr [bp-8]
mov dx,word ptr [bp-6]
or ax,dx
jz .L419
mov ax,0
mov dx,0
mov word ptr [bp-56],ax
mov word ptr [bp-54],dx
mov ax,1
mov dx,0
mov word ptr [bp-60],ax
mov word ptr [bp-58],dx
mov ax,1
mov dx,0
mov word ptr [bp-16],ax
mov word ptr [bp-14],dx
.L421:
mov ax,word ptr [bp-16]
mov dx,word ptr [bp-14]
push dx
push ax
mov ax,2048
mov dx,0
pop bx
pop cx
cmp cx,dx
jl .L424
jg .L425
cmp bx,ax
jb .L424
jmp .L425
.L424:
mov ax,1
jmp .L426
.L425:
xor ax,ax
.L426:
xor dx,dx
or ax,dx
jz .L422
mov ax,12294
mov dx,0
push dx
push ax
mov ax,word ptr [bp-16]
mov dx,word ptr [bp-14]
pop bx
pop cx
add ax,bx
adc dx,cx
push dx
push ax
mov ax,3
mov dx,0
push dx
push ax
call f_rd
add sp,8
mov word ptr [bp-48],ax
mov word ptr [bp-46],dx
mov ax,word ptr [bp-48]
mov dx,word ptr [bp-46]
push dx
push ax
mov ax,12294
mov dx,0
push dx
push ax
mov ax,word ptr [bp-60]
mov dx,word ptr [bp-58]
pop bx
pop cx
add ax,bx
adc dx,cx
push dx
push ax
mov ax,3
mov dx,0
push dx
push ax
call f_rd
add sp,8
pop bx
pop cx
cmp cx,dx
jl .L430
jg .L429
cmp bx,ax
ja .L429
jmp .L430
.L429:
mov ax,1
jmp .L431
.L430:
xor ax,ax
.L431:
xor dx,dx
or ax,dx
jz .L427
mov ax,word ptr [bp-16]
mov dx,word ptr [bp-14]
mov word ptr [bp-60],ax
mov word ptr [bp-58],dx
jmp .L428
.L427:
.L428:
mov ax,word ptr [bp-48]
mov dx,word ptr [bp-46]
push dx
push ax
mov ax,word ptr [bp-52]
mov dx,word ptr [bp-50]
push dx
push ax
mov ax,10000
mov dx,0
pop bx
pop cx
call __sdiv32
pop bx
pop cx
cmp cx,dx
jl .L445
jg .L444
cmp bx,ax
ja .L444
jmp .L445
.L444:
mov ax,1
jmp .L446
.L445:
xor ax,ax
.L446:
xor dx,dx
or ax,dx
jz .L442
mov ax,word ptr [bp-48]
mov dx,word ptr [bp-46]
push dx
push ax
mov ax,0
mov dx,0
pop bx
pop cx
cmp cx,dx
jl .L448
jg .L447
cmp bx,ax
ja .L447
jmp .L448
.L447:
mov ax,1
jmp .L449
.L448:
xor ax,ax
.L449:
xor dx,dx
or ax,dx
jz .L442
mov ax,1
jmp .L443
.L442:
mov ax,0
.L443:
xor dx,dx
or ax,dx
jz .L440
mov ax,word ptr [bp-48]
mov dx,word ptr [bp-46]
push dx
push ax
mov ax,12294
mov dx,0
push dx
push ax
mov ax,word ptr [bp-16]
mov dx,word ptr [bp-14]
push dx
push ax
mov ax,2
mov dx,0
pop bx
pop cx
sub bx,ax
sbb cx,dx
mov ax,bx
mov dx,cx
push dx
push ax
mov ax,0
mov dx,0
push dx
push ax
call f_mx
add sp,8
pop bx
pop cx
add ax,bx
adc dx,cx
push dx
push ax
mov ax,3
mov dx,0
push dx
push ax
call f_rd
add sp,8
pop bx
pop cx
cmp cx,dx
jl .L451
jg .L450
cmp bx,ax
jae .L450
jmp .L451
.L450:
mov ax,1
jmp .L452
.L451:
xor ax,ax
.L452:
xor dx,dx
or ax,dx
jz .L440
mov ax,1
jmp .L441
.L440:
mov ax,0
.L441:
xor dx,dx
or ax,dx
jz .L438
mov ax,word ptr [bp-48]
mov dx,word ptr [bp-46]
push dx
push ax
mov ax,12294
mov dx,0
push dx
push ax
mov ax,word ptr [bp-16]
mov dx,word ptr [bp-14]
pop bx
pop cx
add ax,bx
adc dx,cx
push dx
push ax
mov ax,1
mov dx,0
pop bx
pop cx
sub bx,ax
sbb cx,dx
mov ax,bx
mov dx,cx
push dx
push ax
mov ax,3
mov dx,0
push dx
push ax
call f_rd
add sp,8
pop bx
pop cx
cmp cx,dx
jl .L454
jg .L453
cmp bx,ax
jae .L453
jmp .L454
.L453:
mov ax,1
jmp .L455
.L454:
xor ax,ax
.L455:
xor dx,dx
or ax,dx
jz .L438
mov ax,1
jmp .L439
.L438:
mov ax,0
.L439:
xor dx,dx
or ax,dx
jz .L436
mov ax,word ptr [bp-48]
mov dx,word ptr [bp-46]
push dx
push ax
mov ax,12294
mov dx,0
push dx
push ax
mov ax,word ptr [bp-16]
mov dx,word ptr [bp-14]
pop bx
pop cx
add ax,bx
adc dx,cx
push dx
push ax
mov ax,1
mov dx,0
pop bx
pop cx
add ax,bx
adc dx,cx
push dx
push ax
mov ax,3
mov dx,0
push dx
push ax
call f_rd
add sp,8
pop bx
pop cx
cmp cx,dx
jl .L457
jg .L456
cmp bx,ax
jae .L456
jmp .L457
.L456:
mov ax,1
jmp .L458
.L457:
xor ax,ax
.L458:
xor dx,dx
or ax,dx
jz .L436
mov ax,1
jmp .L437
.L436:
mov ax,0
.L437:
xor dx,dx
or ax,dx
jz .L434
mov ax,word ptr [bp-48]
mov dx,word ptr [bp-46]
push dx
push ax
mov ax,12294
mov dx,0
push dx
push ax
mov ax,word ptr [bp-16]
mov dx,word ptr [bp-14]
push dx
push ax
mov ax,2
mov dx,0
pop bx
pop cx
add ax,bx
adc dx,cx
push dx
push ax
mov ax,2048
mov dx,0
push dx
push ax
call f_mn
add sp,8
pop bx
pop cx
add ax,bx
adc dx,cx
push dx
push ax
mov ax,3
mov dx,0
push dx
push ax
call f_rd
add sp,8
pop bx
pop cx
cmp cx,dx
jl .L460
jg .L459
cmp bx,ax
jae .L459
jmp .L460
.L459:
mov ax,1
jmp .L461
.L460:
xor ax,ax
.L461:
xor dx,dx
or ax,dx
jz .L434
mov ax,1
jmp .L435
.L434:
mov ax,0
.L435:
xor dx,dx
or ax,dx
jz .L432
mov ax,word ptr [bp-16]
mov dx,word ptr [bp-14]
push dx
push ax
mov ax,5120
mov dx,0
push dx
push ax
mov ax,word ptr [bp-56]
mov dx,word ptr [bp-54]
pop bx
pop cx
add ax,bx
adc dx,cx
push dx
push ax
mov ax,0
mov dx,0
push dx
push ax
call f_wr
add sp,12
mov ax,word ptr [bp-56]
mov dx,word ptr [bp-54]
add word ptr [bp-56],1
adc word ptr [bp-54],0
jmp .L433
.L432:
.L433:
.L423:
mov ax,word ptr [bp-16]
mov dx,word ptr [bp-14]
add word ptr [bp-16],1
adc word ptr [bp-14],0
jmp .L421
.L422:
mov ax,word ptr [bp-56]
mov dx,word ptr [bp-54]
push dx
push ax
mov ax,0
mov dx,0
pop bx
pop cx
cmp cx,dx
jne .L465
cmp bx,ax
je .L464
jmp .L465
.L464:
mov ax,1
jmp .L466
.L465:
xor ax,ax
.L466:
xor dx,dx
or ax,dx
jz .L462
mov ax,word ptr [bp-60]
mov dx,word ptr [bp-58]
push dx
push ax
mov ax,5120
mov dx,0
push dx
push ax
mov ax,0
mov dx,0
push dx
push ax
call f_wr
add sp,12
mov ax,1
mov dx,0
mov word ptr [bp-56],ax
mov word ptr [bp-54],dx
jmp .L463
.L462:
.L463:
mov ax,0
mov dx,0
mov word ptr [bp-68],ax
mov word ptr [bp-66],dx
mov ax,5120
mov dx,0
push dx
push ax
mov ax,0
mov dx,0
push dx
push ax
call f_rd
add sp,8
mov word ptr [bp-60],ax
mov word ptr [bp-58],dx
mov ax,word ptr [bp-56]
mov dx,word ptr [bp-54]
push dx
push ax
mov ax,1
mov dx,0
pop bx
pop cx
cmp cx,dx
jl .L470
jg .L469
cmp bx,ax
ja .L469
jmp .L470
.L469:
mov ax,1
jmp .L471
.L470:
xor ax,ax
.L471:
xor dx,dx
or ax,dx
jz .L467
mov ax,5121
mov dx,0
push dx
push ax
mov ax,0
mov dx,0
push dx
push ax
call f_rd
add sp,8
jmp .L468
.L467:
mov ax,10000
mov dx,0
.L468:
mov word ptr [bp-64],ax
mov word ptr [bp-62],dx
mov ax,0
mov dx,0
mov word ptr [bp-16],ax
mov word ptr [bp-14],dx
.L472:
mov ax,word ptr [bp-16]
mov dx,word ptr [bp-14]
push dx
push ax
mov ax,2049
mov dx,0
pop bx
pop cx
cmp cx,dx
jl .L475
jg .L476
cmp bx,ax
jb .L475
jmp .L476
.L475:
mov ax,1
jmp .L477
.L476:
xor ax,ax
.L477:
xor dx,dx
or ax,dx
jz .L473
.L478:
mov ax,word ptr [bp-68]
mov dx,word ptr [bp-66]
push dx
push ax
mov ax,1
mov dx,0
pop bx
pop cx
add ax,bx
adc dx,cx
push dx
push ax
mov ax,word ptr [bp-56]
mov dx,word ptr [bp-54]
pop bx
pop cx
cmp cx,dx
jl .L483
jg .L484
cmp bx,ax
jb .L483
jmp .L484
.L483:
mov ax,1
jmp .L485
.L484:
xor ax,ax
.L485:
xor dx,dx
or ax,dx
jz .L481
mov ax,word ptr [bp-16]
mov dx,word ptr [bp-14]
push dx
push ax
mov ax,2
mov dx,0
pop bx
pop cx
call __mul32
push dx
push ax
mov ax,word ptr [bp-60]
mov dx,word ptr [bp-58]
push dx
push ax
mov ax,word ptr [bp-64]
mov dx,word ptr [bp-62]
pop bx
pop cx
add ax,bx
adc dx,cx
pop bx
pop cx
cmp cx,dx
jl .L487
jg .L486
cmp bx,ax
ja .L486
jmp .L487
.L486:
mov ax,1
jmp .L488
.L487:
xor ax,ax
.L488:
xor dx,dx
or ax,dx
jz .L481
mov ax,1
jmp .L482
.L481:
mov ax,0
.L482:
xor dx,dx
or ax,dx
jz .L479
mov ax,word ptr [bp-68]
mov dx,word ptr [bp-66]
add word ptr [bp-68],1
adc word ptr [bp-66],0
mov ax,word ptr [bp-64]
mov dx,word ptr [bp-62]
mov word ptr [bp-60],ax
mov word ptr [bp-58],dx
mov ax,word ptr [bp-68]
mov dx,word ptr [bp-66]
push dx
push ax
mov ax,1
mov dx,0
pop bx
pop cx
add ax,bx
adc dx,cx
push dx
push ax
mov ax,word ptr [bp-56]
mov dx,word ptr [bp-54]
pop bx
pop cx
cmp cx,dx
jl .L491
jg .L492
cmp bx,ax
jb .L491
jmp .L492
.L491:
mov ax,1
jmp .L493
.L492:
xor ax,ax
.L493:
xor dx,dx
or ax,dx
jz .L489
mov ax,5121
mov dx,0
push dx
push ax
mov ax,word ptr [bp-68]
mov dx,word ptr [bp-66]
pop bx
pop cx
add ax,bx
adc dx,cx
push dx
push ax
mov ax,0
mov dx,0
push dx
push ax
call f_rd
add sp,8
jmp .L490
.L489:
mov ax,10000
mov dx,0
.L490:
mov word ptr [bp-64],ax
mov word ptr [bp-62],dx
.L480:
jmp .L478
.L479:
mov ax,2049
mov dx,0
push dx
push ax
mov ax,word ptr [bp-60]
mov dx,word ptr [bp-58]
pop bx
pop cx
add ax,bx
adc dx,cx
push dx
push ax
mov ax,3
mov dx,0
push dx
push ax
call f_rd
add sp,8
push dx
push ax
mov ax,word ptr [bp-16]
mov dx,word ptr [bp-14]
push dx
push ax
mov ax,3
mov dx,0
push dx
push ax
call f_wr
add sp,12
.L474:
mov ax,word ptr [bp-16]
mov dx,word ptr [bp-14]
add word ptr [bp-16],1
adc word ptr [bp-14],0
jmp .L472
.L473:
mov ax,0
mov dx,0
push dx
push ax
mov ax,0
mov dx,0
push dx
push ax
mov ax,3
mov dx,0
push dx
push ax
call f_wr
add sp,12
mov ax,0
mov dx,0
push dx
push ax
mov ax,2048
mov dx,0
push dx
push ax
mov ax,3
mov dx,0
push dx
push ax
call f_wr
add sp,12
jmp .L420
.L419:
.L420:
mov ax,0
mov dx,0
mov word ptr [bp-16],ax
mov word ptr [bp-14],dx
.L494:
mov ax,word ptr [bp-16]
mov dx,word ptr [bp-14]
push dx
push ax
mov ax,2049
mov dx,0
pop bx
pop cx
cmp cx,dx
jl .L497
jg .L498
cmp bx,ax
jb .L497
jmp .L498
.L497:
mov ax,1
jmp .L499
.L498:
xor ax,ax
.L499:
xor dx,dx
or ax,dx
jz .L495
mov ax,8196
mov dx,0
push dx
push ax
mov ax,word ptr [bp-16]
mov dx,word ptr [bp-14]
pop bx
pop cx
add ax,bx
adc dx,cx
push dx
push ax
mov ax,3
mov dx,0
push dx
push ax
call f_rd
add sp,8
push dx
push ax
mov ax,4098
mov dx,0
push dx
push ax
mov ax,word ptr [bp-16]
mov dx,word ptr [bp-14]
pop bx
pop cx
add ax,bx
adc dx,cx
push dx
push ax
mov ax,3
mov dx,0
push dx
push ax
call f_wr
add sp,12
mov ax,word ptr [0x1008]
mov dx,word ptr [0x100a]
push dx
push ax
mov ax,2
mov dx,0
pop bx
pop cx
cmp cx,dx
jne .L503
cmp bx,ax
je .L502
jmp .L503
.L502:
mov ax,1
jmp .L504
.L503:
xor ax,ax
.L504:
xor dx,dx
or ax,dx
jz .L500
mov ax,10245
mov dx,0
push dx
push ax
mov ax,word ptr [bp-16]
mov dx,word ptr [bp-14]
pop bx
pop cx
add ax,bx
adc dx,cx
push dx
push ax
mov ax,3
mov dx,0
push dx
push ax
call f_rd
add sp,8
push dx
push ax
mov ax,6147
mov dx,0
push dx
push ax
mov ax,word ptr [bp-16]
mov dx,word ptr [bp-14]
pop bx
pop cx
add ax,bx
adc dx,cx
push dx
push ax
mov ax,3
mov dx,0
push dx
push ax
call f_wr
add sp,12
jmp .L501
.L500:
.L501:
mov ax,word ptr [bp-16]
mov dx,word ptr [bp-14]
push dx
push ax
mov ax,3
mov dx,0
push dx
push ax
call f_rd
add sp,8
mov bx,dx
shl bx,8
shr ax,8
sar dx,8
or ax,bx
push dx
push ax
mov ax,16384
mov dx,0
pop bx
pop cx
add ax,bx
adc dx,cx
push dx
push ax
call f_sine
add sp,4
mov word ptr [bp-88],ax
mov word ptr [bp-86],dx
mov ax,word ptr [bp-16]
mov dx,word ptr [bp-14]
push dx
push ax
mov ax,3
mov dx,0
push dx
push ax
call f_rd
add sp,8
mov bx,dx
shl bx,8
shr ax,8
sar dx,8
or ax,bx
push dx
push ax
call f_sine
add sp,4
mov word ptr [bp-92],ax
mov word ptr [bp-90],dx
mov ax,0
mov dx,0
mov word ptr [bp-12],ax
mov word ptr [bp-10],dx
.L505:
mov ax,word ptr [bp-12]
mov dx,word ptr [bp-10]
push dx
push ax
mov ax,word ptr [0x1008]
mov dx,word ptr [0x100a]
pop bx
pop cx
cmp cx,dx
jl .L508
jg .L509
cmp bx,ax
jb .L508
jmp .L509
.L508:
mov ax,1
jmp .L510
.L509:
xor ax,ax
.L510:
xor dx,dx
or ax,dx
jz .L506
mov ax,word ptr [bp-16]
mov dx,word ptr [bp-14]
push dx
push ax
mov ax,1
mov dx,0
push dx
push ax
mov ax,word ptr [bp-12]
mov dx,word ptr [bp-10]
pop bx
pop cx
add ax,bx
adc dx,cx
push dx
push ax
call f_rd
add sp,8
mov word ptr [bp-80],ax
mov word ptr [bp-78],dx
mov ax,word ptr [bp-16]
mov dx,word ptr [bp-14]
push dx
push ax
mov ax,4096
mov dx,0
pop bx
pop cx
add ax,bx
adc dx,cx
push dx
push ax
mov ax,1
mov dx,0
push dx
push ax
mov ax,word ptr [bp-12]
mov dx,word ptr [bp-10]
pop bx
pop cx
add ax,bx
adc dx,cx
push dx
push ax
call f_rd
add sp,8
mov word ptr [bp-84],ax
mov word ptr [bp-82],dx
mov ax,word ptr [bp-88]
mov dx,word ptr [bp-86]
push dx
push ax
mov ax,word ptr [bp-80]
mov dx,word ptr [bp-78]
push dx
push ax
call f_qmul
add sp,8
push dx
push ax
mov ax,word ptr [bp-92]
mov dx,word ptr [bp-90]
push dx
push ax
mov ax,word ptr [bp-84]
mov dx,word ptr [bp-82]
push dx
push ax
call f_qmul
add sp,8
pop bx
pop cx
sub bx,ax
sbb cx,dx
mov ax,bx
mov dx,cx
mov word ptr [bp-96],ax
mov word ptr [bp-94],dx
mov ax,word ptr [bp-92]
mov dx,word ptr [bp-90]
push dx
push ax
mov ax,word ptr [bp-80]
mov dx,word ptr [bp-78]
push dx
push ax
call f_qmul
add sp,8
push dx
push ax
mov ax,word ptr [bp-88]
mov dx,word ptr [bp-86]
push dx
push ax
mov ax,word ptr [bp-84]
mov dx,word ptr [bp-82]
push dx
push ax
call f_qmul
add sp,8
pop bx
pop cx
add ax,bx
adc dx,cx
mov word ptr [bp-100],ax
mov word ptr [bp-98],dx
mov ax,word ptr [bp-96]
mov dx,word ptr [bp-94]
push dx
push ax
mov ax,word ptr [bp-16]
mov dx,word ptr [bp-14]
push dx
push ax
mov ax,1
mov dx,0
push dx
push ax
mov ax,word ptr [bp-12]
mov dx,word ptr [bp-10]
pop bx
pop cx
add ax,bx
adc dx,cx
push dx
push ax
call f_wr
add sp,12
mov ax,word ptr [bp-100]
mov dx,word ptr [bp-98]
push dx
push ax
mov ax,4096
mov dx,0
push dx
push ax
mov ax,word ptr [bp-16]
mov dx,word ptr [bp-14]
pop bx
pop cx
add ax,bx
adc dx,cx
push dx
push ax
mov ax,1
mov dx,0
push dx
push ax
mov ax,word ptr [bp-12]
mov dx,word ptr [bp-10]
pop bx
pop cx
add ax,bx
adc dx,cx
push dx
push ax
call f_wr
add sp,12
mov ax,word ptr [bp-16]
mov dx,word ptr [bp-14]
push dx
push ax
mov ax,0
mov dx,0
pop bx
pop cx
cmp cx,dx
jl .L516
jg .L515
cmp bx,ax
ja .L515
jmp .L516
.L515:
mov ax,1
jmp .L517
.L516:
xor ax,ax
.L517:
xor dx,dx
or ax,dx
jz .L513
mov ax,word ptr [bp-16]
mov dx,word ptr [bp-14]
push dx
push ax
mov ax,2048
mov dx,0
pop bx
pop cx
cmp cx,dx
jl .L518
jg .L519
cmp bx,ax
jb .L518
jmp .L519
.L518:
mov ax,1
jmp .L520
.L519:
xor ax,ax
.L520:
xor dx,dx
or ax,dx
jz .L513
mov ax,1
jmp .L514
.L513:
mov ax,0
.L514:
xor dx,dx
or ax,dx
jz .L511
mov ax,word ptr [bp-96]
mov dx,word ptr [bp-94]
push dx
push ax
mov ax,4096
mov dx,0
push dx
push ax
mov ax,word ptr [bp-16]
mov dx,word ptr [bp-14]
pop bx
pop cx
sub bx,ax
sbb cx,dx
mov ax,bx
mov dx,cx
push dx
push ax
mov ax,1
mov dx,0
push dx
push ax
mov ax,word ptr [bp-12]
mov dx,word ptr [bp-10]
pop bx
pop cx
add ax,bx
adc dx,cx
push dx
push ax
call f_wr
add sp,12
mov ax,word ptr [bp-100]
mov dx,word ptr [bp-98]
neg ax
adc dx,0
neg dx
push dx
push ax
mov ax,8192
mov dx,0
push dx
push ax
mov ax,word ptr [bp-16]
mov dx,word ptr [bp-14]
pop bx
pop cx
sub bx,ax
sbb cx,dx
mov ax,bx
mov dx,cx
push dx
push ax
mov ax,1
mov dx,0
push dx
push ax
mov ax,word ptr [bp-12]
mov dx,word ptr [bp-10]
pop bx
pop cx
add ax,bx
adc dx,cx
push dx
push ax
call f_wr
add sp,12
jmp .L512
.L511:
.L512:
.L507:
mov ax,word ptr [bp-12]
mov dx,word ptr [bp-10]
add word ptr [bp-12],1
adc word ptr [bp-10],0
jmp .L505
.L506:
.L496:
mov ax,word ptr [bp-16]
mov dx,word ptr [bp-14]
add word ptr [bp-16],1
adc word ptr [bp-14],0
jmp .L494
.L495:
mov ax,0
mov dx,0
mov word ptr [bp-12],ax
mov word ptr [bp-10],dx
.L521:
mov ax,word ptr [bp-12]
mov dx,word ptr [bp-10]
push dx
push ax
mov ax,word ptr [0x1008]
mov dx,word ptr [0x100a]
pop bx
pop cx
cmp cx,dx
jl .L524
jg .L525
cmp bx,ax
jb .L524
jmp .L525
.L524:
mov ax,1
jmp .L526
.L525:
xor ax,ax
.L526:
xor dx,dx
or ax,dx
jz .L522
mov ax,4096
mov dx,0
push dx
push ax
mov ax,word ptr [bp-8]
mov dx,word ptr [bp-6]
push dx
push ax
mov ax,512
mov dx,0
pop bx
pop cx
call __mul32
push dx
push ax
mov ax,word ptr [bp-12]
mov dx,word ptr [bp-10]
push dx
push ax
mov ax,1
mov dx,0
push dx
push ax
mov ax,word ptr [bp-12]
mov dx,word ptr [bp-10]
pop bx
pop cx
add ax,bx
adc dx,cx
push dx
push ax
call f_add_fft
add sp,16
.L523:
mov ax,word ptr [bp-12]
mov dx,word ptr [bp-10]
add word ptr [bp-12],1
adc word ptr [bp-10],0
jmp .L521
.L522:
mov ax,1
mov dx,0
push dx
push ax
mov ax,word ptr [0x1004]
mov dx,word ptr [0x1006]
push dx
push ax
mov ax,2048
mov dx,0
push dx
push ax
mov ax,word ptr [bp-8]
mov dx,word ptr [bp-6]
push dx
push ax
mov ax,512
mov dx,0
pop bx
pop cx
call __mul32
push dx
push ax
mov ax,512
mov dx,0
pop bx
pop cx
add ax,bx
adc dx,cx
push dx
push ax
mov ax,word ptr [bp-8]
mov dx,word ptr [bp-6]
push dx
push ax
mov ax,512
mov dx,0
pop bx
pop cx
call __mul32
push dx
push ax
mov ax,2
mov dx,0
push dx
push ax
call f_flush
add sp,24
mov ax,word ptr [bp-20]
mov dx,word ptr [bp-18]
mov word ptr [bp-24],ax
mov word ptr [bp-22],dx
call f_pos_next
mov ax,500
mov dx,0
push dx
push ax
mov ax,word ptr [bp-8]
mov dx,word ptr [bp-6]
push dx
push ax
mov ax,400
mov dx,0
pop bx
pop cx
call __mul32
push dx
push ax
mov ax,word ptr [bp-4]
mov dx,word ptr [bp-2]
pop bx
pop cx
call __sdiv32
pop bx
pop cx
add ax,bx
adc dx,cx
push dx
push ax
call f_poll
add sp,4
push dx
push ax
mov ax,0
mov dx,0
pop bx
pop cx
cmp cx,dx
jl .L531
jg .L532
cmp bx,ax
jb .L531
jmp .L532
.L531:
mov ax,1
jmp .L533
.L532:
xor ax,ax
.L533:
xor dx,dx
or ax,dx
jnz .L529
mov ax,word ptr [0x1044]
mov dx,word ptr [0x1046]
push dx
push ax
mov ax,0
mov dx,0
pop bx
pop cx
cmp cx,dx
jl .L534
jg .L535
cmp bx,ax
jb .L534
jmp .L535
.L534:
mov ax,1
jmp .L536
.L535:
xor ax,ax
.L536:
xor dx,dx
or ax,dx
jnz .L529
mov ax,0
jmp .L530
.L529:
mov ax,1
.L530:
xor dx,dx
or ax,dx
jz .L527
mov ax,word ptr [0x1044]
mov dx,word ptr [0x1046]
push dx
push ax
mov ax,0
mov dx,0
pop bx
pop cx
cmp cx,dx
jl .L539
jg .L540
cmp bx,ax
jb .L539
jmp .L540
.L539:
mov ax,1
jmp .L541
.L540:
xor ax,ax
.L541:
xor dx,dx
or ax,dx
jz .L537
mov ax,word ptr [0x1044]
mov dx,word ptr [0x1046]
jmp .L538
.L537:
mov ax,22
mov dx,0
neg ax
adc dx,0
neg dx
.L538:
jmp .L382
jmp .L528
.L527:
.L528:
.L391:
mov ax,word ptr [bp-8]
mov dx,word ptr [bp-6]
add word ptr [bp-8],1
adc word ptr [bp-6],0
jmp .L389
.L390:
mov ax,2048
mov dx,0
push dx
push ax
mov ax,word ptr [0x1004]
mov dx,word ptr [0x1006]
pop bx
pop cx
add ax,bx
adc dx,cx
mov word ptr [bp-104],ax
mov word ptr [bp-102],dx
mov ax,word ptr [bp-4]
mov dx,word ptr [bp-2]
push dx
push ax
mov ax,512
mov dx,0
pop bx
pop cx
call __mul32
mov word ptr [bp-76],ax
mov word ptr [bp-74],dx
.L542:
mov ax,word ptr [bp-76]
mov dx,word ptr [bp-74]
push dx
push ax
mov ax,word ptr [bp-104]
mov dx,word ptr [bp-102]
pop bx
pop cx
cmp cx,dx
jl .L545
jg .L546
cmp bx,ax
jb .L545
jmp .L546
.L545:
mov ax,1
jmp .L547
.L546:
xor ax,ax
.L547:
xor dx,dx
or ax,dx
jz .L543
mov ax,1
mov dx,0
push dx
push ax
mov ax,word ptr [0x1004]
mov dx,word ptr [0x1006]
push dx
push ax
mov ax,2048
mov dx,0
push dx
push ax
mov ax,word ptr [bp-104]
mov dx,word ptr [bp-102]
push dx
push ax
mov ax,word ptr [bp-76]
mov dx,word ptr [bp-74]
push dx
push ax
mov ax,512
mov dx,0
pop bx
pop cx
add ax,bx
adc dx,cx
push dx
push ax
call f_mn
add sp,8
push dx
push ax
mov ax,word ptr [bp-76]
mov dx,word ptr [bp-74]
push dx
push ax
mov ax,2
mov dx,0
push dx
push ax
call f_flush
add sp,24
.L544:
mov ax,word ptr [bp-76]
mov dx,word ptr [bp-74]
push dx
push ax
mov ax,512
mov dx,0
pop bx
pop cx
add ax,bx
adc dx,cx
mov word ptr [bp-76],ax
mov word ptr [bp-74],dx
jmp .L542
.L543:
call f_invalidate
mov ax,0
mov dx,0
jmp .L382
xor ax,ax
xor dx,dx
.L382:
mov sp,bp
pop bp
ret
f_export_pass:
push bp
mov bp,sp
sub sp,24
mov ax,32768
mov dx,0
mov word ptr [bp-24],ax
mov word ptr [bp-22],dx
mov ax,word ptr [0x1040]
mov dx,word ptr [0x1042]
push dx
push ax
mov ax,65280
mov dx,127
pop bx
pop cx
cmp cx,dx
jl .L552
jg .L551
cmp bx,ax
ja .L551
jmp .L552
.L551:
mov ax,1
jmp .L553
.L552:
xor ax,ax
.L553:
xor dx,dx
or ax,dx
jz .L549
mov ax,word ptr [0x1040]
mov dx,word ptr [0x1042]
push dx
push ax
mov ax,65024
mov dx,127
push dx
push ax
call f_fraction15
add sp,8
mov word ptr [bp-24],ax
mov word ptr [bp-22],dx
jmp .L550
.L549:
.L550:
mov ax,0
mov dx,0
mov word ptr [bp-4],ax
mov word ptr [bp-2],dx
.L554:
mov ax,word ptr [bp-4]
mov dx,word ptr [bp-2]
push dx
push ax
mov ax,word ptr [0x1004]
mov dx,word ptr [0x1006]
pop bx
pop cx
cmp cx,dx
jl .L557
jg .L558
cmp bx,ax
jb .L557
jmp .L558
.L557:
mov ax,1
jmp .L559
.L558:
xor ax,ax
.L559:
xor dx,dx
or ax,dx
jz .L555
mov ax,word ptr [0x1004]
mov dx,word ptr [0x1006]
push dx
push ax
mov ax,word ptr [bp-4]
mov dx,word ptr [bp-2]
pop bx
pop cx
sub bx,ax
sbb cx,dx
mov ax,bx
mov dx,cx
push dx
push ax
mov ax,512
mov dx,0
push dx
push ax
call f_mn
add sp,8
mov word ptr [bp-16],ax
mov word ptr [bp-14],dx
mov ax,0
mov dx,0
mov word ptr [bp-8],ax
mov word ptr [bp-6],dx
.L560:
mov ax,word ptr [bp-8]
mov dx,word ptr [bp-6]
push dx
push ax
mov ax,word ptr [0x1008]
mov dx,word ptr [0x100a]
pop bx
pop cx
cmp cx,dx
jl .L563
jg .L564
cmp bx,ax
jb .L563
jmp .L564
.L563:
mov ax,1
jmp .L565
.L564:
xor ax,ax
.L565:
xor dx,dx
or ax,dx
jz .L561
mov ax,0
mov dx,0
mov word ptr [bp-12],ax
mov word ptr [bp-10],dx
.L566:
mov ax,word ptr [bp-12]
mov dx,word ptr [bp-10]
push dx
push ax
mov ax,word ptr [bp-16]
mov dx,word ptr [bp-14]
pop bx
pop cx
cmp cx,dx
jl .L569
jg .L570
cmp bx,ax
jb .L569
jmp .L570
.L569:
mov ax,1
jmp .L571
.L570:
xor ax,ax
.L571:
xor dx,dx
or ax,dx
jz .L567
mov ax,word ptr [bp-24]
mov dx,word ptr [bp-22]
push dx
push ax
mov ax,word ptr [bp-4]
mov dx,word ptr [bp-2]
push dx
push ax
mov ax,word ptr [bp-12]
mov dx,word ptr [bp-10]
pop bx
pop cx
add ax,bx
adc dx,cx
push dx
push ax
mov ax,word ptr [bp-8]
mov dx,word ptr [bp-6]
push dx
push ax
mov ax,2
mov dx,0
push dx
push ax
call f_sample
add sp,12
push dx
push ax
call f_qmul
add sp,8
mov word ptr [bp-20],ax
mov word ptr [bp-18],dx
mov ax,word ptr [bp-20]
mov dx,word ptr [bp-18]
push dx
push ax
mov ax,0
mov dx,0
pop bx
pop cx
cmp cx,dx
jl .L574
jg .L575
cmp bx,ax
jb .L574
jmp .L575
.L574:
mov ax,1
jmp .L576
.L575:
xor ax,ax
.L576:
xor dx,dx
or ax,dx
jz .L572
mov ax,word ptr [bp-20]
mov dx,word ptr [bp-18]
neg ax
adc dx,0
neg dx
push dx
push ax
mov ax,128
mov dx,0
pop bx
pop cx
add ax,bx
adc dx,cx
push dx
push ax
mov ax,256
mov dx,0
pop bx
pop cx
call __sdiv32
neg ax
adc dx,0
neg dx
jmp .L573
.L572:
mov ax,word ptr [bp-20]
mov dx,word ptr [bp-18]
push dx
push ax
mov ax,128
mov dx,0
pop bx
pop cx
add ax,bx
adc dx,cx
push dx
push ax
mov ax,256
mov dx,0
pop bx
pop cx
call __sdiv32
.L573:
mov word ptr [bp-20],ax
mov word ptr [bp-18],dx
mov ax,word ptr [bp-20]
mov dx,word ptr [bp-18]
push dx
push ax
mov ax,32767
mov dx,0
push dx
push ax
call f_mn
add sp,8
push dx
push ax
mov ax,32768
mov dx,0
neg ax
adc dx,0
neg dx
push dx
push ax
call f_mx
add sp,8
mov word ptr [bp-20],ax
mov word ptr [bp-18],dx
mov ax,word ptr [bp-20]
mov dx,word ptr [bp-18]
push dx
push ax
mov ax,3584
mov dx,0
push dx
push ax
mov ax,word ptr [bp-12]
mov dx,word ptr [bp-10]
pop bx
pop cx
add ax,bx
adc dx,cx
push dx
push ax
mov ax,0
mov dx,0
push dx
push ax
call f_wr
add sp,12
.L568:
mov ax,word ptr [bp-12]
mov dx,word ptr [bp-10]
add word ptr [bp-12],1
adc word ptr [bp-10],0
jmp .L566
.L567:
mov ax,3584
mov dx,0
push dx
push ax
mov ax,word ptr [bp-16]
mov dx,word ptr [bp-14]
push dx
push ax
mov ax,word ptr [bp-4]
mov dx,word ptr [bp-2]
push dx
push ax
mov ax,word ptr [bp-8]
mov dx,word ptr [bp-6]
push dx
push ax
mov ax,3
mov dx,0
push dx
push ax
call f_store
add sp,20
push dx
push ax
mov ax,0
mov dx,0
pop bx
pop cx
cmp cx,dx
jl .L579
jg .L580
cmp bx,ax
jb .L579
jmp .L580
.L579:
mov ax,1
jmp .L581
.L580:
xor ax,ax
.L581:
xor dx,dx
or ax,dx
jz .L577
mov ax,31
mov dx,0
neg ax
adc dx,0
neg dx
jmp .L548
jmp .L578
.L577:
.L578:
.L562:
mov ax,word ptr [bp-8]
mov dx,word ptr [bp-6]
add word ptr [bp-8],1
adc word ptr [bp-6],0
jmp .L560
.L561:
mov ax,900
mov dx,0
push dx
push ax
mov ax,word ptr [bp-4]
mov dx,word ptr [bp-2]
push dx
push ax
mov ax,100
mov dx,0
pop bx
pop cx
call __mul32
push dx
push ax
mov ax,word ptr [0x1004]
mov dx,word ptr [0x1006]
pop bx
pop cx
call __sdiv32
pop bx
pop cx
add ax,bx
adc dx,cx
push dx
push ax
call f_poll
add sp,4
push dx
push ax
mov ax,0
mov dx,0
pop bx
pop cx
cmp cx,dx
jl .L586
jg .L587
cmp bx,ax
jb .L586
jmp .L587
.L586:
mov ax,1
jmp .L588
.L587:
xor ax,ax
.L588:
xor dx,dx
or ax,dx
jnz .L584
mov ax,word ptr [0x1044]
mov dx,word ptr [0x1046]
push dx
push ax
mov ax,0
mov dx,0
pop bx
pop cx
cmp cx,dx
jl .L589
jg .L590
cmp bx,ax
jb .L589
jmp .L590
.L589:
mov ax,1
jmp .L591
.L590:
xor ax,ax
.L591:
xor dx,dx
or ax,dx
jnz .L584
mov ax,0
jmp .L585
.L584:
mov ax,1
.L585:
xor dx,dx
or ax,dx
jz .L582
mov ax,word ptr [0x1044]
mov dx,word ptr [0x1046]
push dx
push ax
mov ax,0
mov dx,0
pop bx
pop cx
cmp cx,dx
jl .L594
jg .L595
cmp bx,ax
jb .L594
jmp .L595
.L594:
mov ax,1
jmp .L596
.L595:
xor ax,ax
.L596:
xor dx,dx
or ax,dx
jz .L592
mov ax,word ptr [0x1044]
mov dx,word ptr [0x1046]
jmp .L593
.L592:
mov ax,22
mov dx,0
neg ax
adc dx,0
neg dx
.L593:
jmp .L548
jmp .L583
.L582:
.L583:
.L556:
mov ax,word ptr [bp-4]
mov dx,word ptr [bp-2]
push dx
push ax
mov ax,512
mov dx,0
pop bx
pop cx
add ax,bx
adc dx,cx
mov word ptr [bp-4],ax
mov word ptr [bp-2],dx
jmp .L554
.L555:
mov ax,word ptr [bp-24]
mov dx,word ptr [bp-22]
push dx
push ax
mov ax,80
mov dx,0
push dx
push ax
mov ax,0
mov dx,0
push dx
push ax
call f_wr
add sp,12
mov ax,word ptr [0x1040]
mov dx,word ptr [0x1042]
push dx
push ax
mov ax,81
mov dx,0
push dx
push ax
mov ax,0
mov dx,0
push dx
push ax
call f_wr
add sp,12
mov ax,0
mov dx,0
jmp .L548
xor ax,ax
xor dx,dx
.L548:
mov sp,bp
pop bp
ret
f_identity:
push bp
mov bp,sp
sub sp,20
mov ax,0
mov dx,0
mov word ptr [bp-4],ax
mov word ptr [bp-2],dx
.L598:
mov ax,word ptr [bp-4]
mov dx,word ptr [bp-2]
push dx
push ax
mov ax,word ptr [0x1000]
mov dx,word ptr [0x1002]
pop bx
pop cx
cmp cx,dx
jl .L601
jg .L602
cmp bx,ax
jb .L601
jmp .L602
.L601:
mov ax,1
jmp .L603
.L602:
xor ax,ax
.L603:
xor dx,dx
or ax,dx
jz .L599
mov ax,word ptr [0x1000]
mov dx,word ptr [0x1002]
push dx
push ax
mov ax,word ptr [bp-4]
mov dx,word ptr [bp-2]
pop bx
pop cx
sub bx,ax
sbb cx,dx
mov ax,bx
mov dx,cx
push dx
push ax
mov ax,512
mov dx,0
push dx
push ax
call f_mn
add sp,8
mov word ptr [bp-16],ax
mov word ptr [bp-14],dx
mov ax,0
mov dx,0
mov word ptr [bp-8],ax
mov word ptr [bp-6],dx
.L604:
mov ax,word ptr [bp-8]
mov dx,word ptr [bp-6]
push dx
push ax
mov ax,word ptr [0x1008]
mov dx,word ptr [0x100a]
pop bx
pop cx
cmp cx,dx
jl .L607
jg .L608
cmp bx,ax
jb .L607
jmp .L608
.L607:
mov ax,1
jmp .L609
.L608:
xor ax,ax
.L609:
xor dx,dx
or ax,dx
jz .L605
mov ax,3584
mov dx,0
push dx
push ax
mov ax,word ptr [bp-16]
mov dx,word ptr [bp-14]
push dx
push ax
mov ax,word ptr [bp-4]
mov dx,word ptr [bp-2]
push dx
push ax
mov ax,word ptr [bp-8]
mov dx,word ptr [bp-6]
push dx
push ax
mov ax,0
mov dx,0
push dx
push ax
call f_load
add sp,20
mov ax,0
mov dx,0
mov word ptr [bp-12],ax
mov word ptr [bp-10],dx
.L610:
mov ax,word ptr [bp-12]
mov dx,word ptr [bp-10]
push dx
push ax
mov ax,word ptr [bp-16]
mov dx,word ptr [bp-14]
pop bx
pop cx
cmp cx,dx
jl .L613
jg .L614
cmp bx,ax
jb .L613
jmp .L614
.L613:
mov ax,1
jmp .L615
.L614:
xor ax,ax
.L615:
xor dx,dx
or ax,dx
jz .L611
mov ax,3584
mov dx,0
push dx
push ax
mov ax,word ptr [bp-12]
mov dx,word ptr [bp-10]
pop bx
pop cx
add ax,bx
adc dx,cx
push dx
push ax
mov ax,0
mov dx,0
push dx
push ax
call f_rd
add sp,8
push dx
push ax
mov ax,256
mov dx,0
pop bx
pop cx
call __sdiv32
push dx
push ax
mov ax,3584
mov dx,0
push dx
push ax
mov ax,word ptr [bp-12]
mov dx,word ptr [bp-10]
pop bx
pop cx
add ax,bx
adc dx,cx
push dx
push ax
mov ax,0
mov dx,0
push dx
push ax
call f_wr
add sp,12
.L612:
mov ax,word ptr [bp-12]
mov dx,word ptr [bp-10]
add word ptr [bp-12],1
adc word ptr [bp-10],0
jmp .L610
.L611:
mov ax,3584
mov dx,0
push dx
push ax
mov ax,word ptr [bp-16]
mov dx,word ptr [bp-14]
push dx
push ax
mov ax,word ptr [bp-4]
mov dx,word ptr [bp-2]
push dx
push ax
mov ax,word ptr [bp-8]
mov dx,word ptr [bp-6]
push dx
push ax
mov ax,3
mov dx,0
push dx
push ax
call f_store
add sp,20
.L606:
mov ax,word ptr [bp-8]
mov dx,word ptr [bp-6]
add word ptr [bp-8],1
adc word ptr [bp-6],0
jmp .L604
.L605:
mov ax,word ptr [bp-4]
mov dx,word ptr [bp-2]
push dx
push ax
mov ax,1000
mov dx,0
pop bx
pop cx
call __mul32
push dx
push ax
mov ax,word ptr [0x1000]
mov dx,word ptr [0x1002]
pop bx
pop cx
call __sdiv32
push dx
push ax
call f_poll
add sp,4
push dx
push ax
mov ax,0
mov dx,0
pop bx
pop cx
cmp cx,dx
jl .L618
jg .L619
cmp bx,ax
jb .L618
jmp .L619
.L618:
mov ax,1
jmp .L620
.L619:
xor ax,ax
.L620:
xor dx,dx
or ax,dx
jz .L616
mov ax,22
mov dx,0
neg ax
adc dx,0
neg dx
jmp .L597
jmp .L617
.L616:
.L617:
.L600:
mov ax,word ptr [bp-4]
mov dx,word ptr [bp-2]
push dx
push ax
mov ax,512
mov dx,0
pop bx
pop cx
add ax,bx
adc dx,cx
mov word ptr [bp-4],ax
mov word ptr [bp-2],dx
jmp .L598
.L599:
mov ax,0
mov dx,0
jmp .L597
xor ax,ax
xor dx,dx
.L597:
mov sp,bp
pop bp
ret
f_run:
push bp
mov bp,sp
sub sp,0
mov ax,0
mov dx,0
push dx
push ax
call f_cfg
add sp,4
mov word ptr [0x1000],ax
mov word ptr [0x1002],dx
mov ax,1
mov dx,0
push dx
push ax
call f_cfg
add sp,4
mov word ptr [0x1004],ax
mov word ptr [0x1006],dx
mov ax,2
mov dx,0
push dx
push ax
call f_cfg
add sp,4
mov word ptr [0x1008],ax
mov word ptr [0x100a],dx
mov ax,3
mov dx,0
push dx
push ax
call f_cfg
add sp,4
mov word ptr [0x100c],ax
mov word ptr [0x100e],dx
mov ax,4
mov dx,0
push dx
push ax
call f_cfg
add sp,4
mov word ptr [0x1010],ax
mov word ptr [0x1012],dx
mov ax,0
mov dx,0
mov word ptr [0x1044],ax
mov word ptr [0x1046],dx
call f_invalidate
mov ax,word ptr [0x1000]
mov dx,word ptr [0x1002]
push dx
push ax
mov ax,32
mov dx,0
pop bx
pop cx
cmp cx,dx
jl .L638
jg .L639
cmp bx,ax
jb .L638
jmp .L639
.L638:
mov ax,1
jmp .L640
.L639:
xor ax,ax
.L640:
xor dx,dx
or ax,dx
jnz .L636
mov ax,word ptr [0x1004]
mov dx,word ptr [0x1006]
push dx
push ax
mov ax,32
mov dx,0
pop bx
pop cx
cmp cx,dx
jl .L641
jg .L642
cmp bx,ax
jb .L641
jmp .L642
.L641:
mov ax,1
jmp .L643
.L642:
xor ax,ax
.L643:
xor dx,dx
or ax,dx
jnz .L636
mov ax,0
jmp .L637
.L636:
mov ax,1
.L637:
xor dx,dx
or ax,dx
jnz .L634
mov ax,word ptr [0x1008]
mov dx,word ptr [0x100a]
push dx
push ax
mov ax,1
mov dx,0
pop bx
pop cx
cmp cx,dx
jl .L644
jg .L645
cmp bx,ax
jb .L644
jmp .L645
.L644:
mov ax,1
jmp .L646
.L645:
xor ax,ax
.L646:
xor dx,dx
or ax,dx
jnz .L634
mov ax,0
jmp .L635
.L634:
mov ax,1
.L635:
xor dx,dx
or ax,dx
jnz .L632
mov ax,word ptr [0x1008]
mov dx,word ptr [0x100a]
push dx
push ax
mov ax,2
mov dx,0
pop bx
pop cx
cmp cx,dx
jl .L648
jg .L647
cmp bx,ax
ja .L647
jmp .L648
.L647:
mov ax,1
jmp .L649
.L648:
xor ax,ax
.L649:
xor dx,dx
or ax,dx
jnz .L632
mov ax,0
jmp .L633
.L632:
mov ax,1
.L633:
xor dx,dx
or ax,dx
jnz .L630
mov ax,word ptr [0x100c]
mov dx,word ptr [0x100e]
push dx
push ax
mov ax,0
mov dx,0
pop bx
pop cx
cmp cx,dx
jl .L650
jg .L651
cmp bx,ax
jbe .L650
jmp .L651
.L650:
mov ax,1
jmp .L652
.L651:
xor ax,ax
.L652:
xor dx,dx
or ax,dx
jnz .L630
mov ax,0
jmp .L631
.L630:
mov ax,1
.L631:
xor dx,dx
or ax,dx
jnz .L628
mov ax,word ptr [0x1010]
mov dx,word ptr [0x1012]
push dx
push ax
mov ax,0
mov dx,0
pop bx
pop cx
cmp cx,dx
jl .L653
jg .L654
cmp bx,ax
jbe .L653
jmp .L654
.L653:
mov ax,1
jmp .L655
.L654:
xor ax,ax
.L655:
xor dx,dx
or ax,dx
jnz .L628
mov ax,0
jmp .L629
.L628:
mov ax,1
.L629:
xor dx,dx
or ax,dx
jnz .L626
mov ax,word ptr [0x1010]
mov dx,word ptr [0x1012]
push dx
push ax
mov ax,2
mov dx,0
pop bx
pop cx
call __mul32
push dx
push ax
mov ax,word ptr [0x100c]
mov dx,word ptr [0x100e]
pop bx
pop cx
cmp cx,dx
jl .L656
jg .L657
cmp bx,ax
jb .L656
jmp .L657
.L656:
mov ax,1
jmp .L658
.L657:
xor ax,ax
.L658:
xor dx,dx
or ax,dx
jnz .L626
mov ax,0
jmp .L627
.L626:
mov ax,1
.L627:
xor dx,dx
or ax,dx
jnz .L624
mov ax,word ptr [0x1010]
mov dx,word ptr [0x1012]
push dx
push ax
mov ax,word ptr [0x100c]
mov dx,word ptr [0x100e]
push dx
push ax
mov ax,2
mov dx,0
pop bx
pop cx
call __mul32
pop bx
pop cx
cmp cx,dx
jl .L660
jg .L659
cmp bx,ax
ja .L659
jmp .L660
.L659:
mov ax,1
jmp .L661
.L660:
xor ax,ax
.L661:
xor dx,dx
or ax,dx
jnz .L624
mov ax,0
jmp .L625
.L624:
mov ax,1
.L625:
xor dx,dx
or ax,dx
jz .L622
mov ax,9
mov dx,0
neg ax
adc dx,0
neg dx
jmp .L621
jmp .L623
.L622:
.L623:
mov ax,word ptr [0x100c]
mov dx,word ptr [0x100e]
push dx
push ax
mov ax,word ptr [0x1010]
mov dx,word ptr [0x1012]
pop bx
pop cx
cmp cx,dx
jne .L665
cmp bx,ax
je .L664
jmp .L665
.L664:
mov ax,1
jmp .L666
.L665:
xor ax,ax
.L666:
xor dx,dx
or ax,dx
jz .L662
call f_identity
jmp .L621
jmp .L663
.L662:
.L663:
call f_harmonic_pass
mov word ptr [0x1044],ax
mov word ptr [0x1046],dx
mov ax,word ptr [0x1044]
mov dx,word ptr [0x1046]
push dx
push ax
mov ax,0
mov dx,0
pop bx
pop cx
cmp cx,dx
jl .L669
jg .L670
cmp bx,ax
jb .L669
jmp .L670
.L669:
mov ax,1
jmp .L671
.L670:
xor ax,ax
.L671:
xor dx,dx
or ax,dx
jz .L667
mov ax,word ptr [0x1044]
mov dx,word ptr [0x1046]
jmp .L621
jmp .L668
.L667:
.L668:
call f_residual_pass
mov word ptr [0x1044],ax
mov word ptr [0x1046],dx
mov ax,word ptr [0x1044]
mov dx,word ptr [0x1046]
push dx
push ax
mov ax,0
mov dx,0
pop bx
pop cx
cmp cx,dx
jl .L674
jg .L675
cmp bx,ax
jb .L674
jmp .L675
.L674:
mov ax,1
jmp .L676
.L675:
xor ax,ax
.L676:
xor dx,dx
or ax,dx
jz .L672
mov ax,word ptr [0x1044]
mov dx,word ptr [0x1046]
jmp .L621
jmp .L673
.L672:
.L673:
call f_phase_pass
mov word ptr [0x1044],ax
mov word ptr [0x1046],dx
mov ax,word ptr [0x1044]
mov dx,word ptr [0x1046]
push dx
push ax
mov ax,0
mov dx,0
pop bx
pop cx
cmp cx,dx
jl .L679
jg .L680
cmp bx,ax
jb .L679
jmp .L680
.L679:
mov ax,1
jmp .L681
.L680:
xor ax,ax
.L681:
xor dx,dx
or ax,dx
jz .L677
mov ax,word ptr [0x1044]
mov dx,word ptr [0x1046]
jmp .L621
jmp .L678
.L677:
.L678:
call f_export_pass
jmp .L621
xor ax,ax
xor dx,dx
.L621:
mov sp,bp
pop bp
ret
.intel_syntax noprefix
.code16
.arch i186
.section .text

f_fft:
 push bp
 mov bp,sp
 sub sp,48
 push es
 mov ax,[bp+4]
 shl ax,12
 add ax,0x2000
 mov es,ax
 mov ax,[bp+8]
 shl ax,2
 mov [bp-2],ax
 mov ax,[bp+12]
 mov [bp-4],ax
 mov si,4
 xor di,di
.Frev:
 mov bx,[bp-2]
 shr bx,1
.Frevbit:
 test di,bx
 jz .Frevdone
 xor di,bx
 shr bx,1
 jmp .Frevbit
.Frevdone:
 xor di,bx
 cmp si,di
 jae .Frevnext
 mov ax,es:[si]
 xchg ax,es:[di]
 mov es:[si],ax
 mov ax,es:[si+2]
 xchg ax,es:[di+2]
 mov es:[si+2],ax
 mov ax,es:[si+0x4000]
 xchg ax,es:[di+0x4000]
 mov es:[si+0x4000],ax
 mov ax,es:[si+0x4002]
 xchg ax,es:[di+0x4002]
 mov es:[si+0x4002],ax
.Frevnext:
 add si,4
 cmp si,[bp-2]
 jb .Frev
 mov word ptr [bp-6],8
 mov word ptr [bp-14],32768
.Fstage:
 mov ax,[bp-6]
 shr ax,1
 mov [bp-8],ax
 mov word ptr [bp-10],0
 mov word ptr [bp-12],0
.Ftwiddle:
 mov ax,[bp-12]
 add ax,16384
 call sine_reg
 mov [bp-16],ax
 mov ax,[bp-12]
 cmp word ptr [bp-4],0
 jne .Fsin
 neg ax
.Fsin:
 call sine_reg
 mov [bp-18],ax
 mov si,[bp-10]
.Fbutterfly:
 mov di,si
 add di,[bp-8]
 mov ax,es:[di]
 mov dx,es:[di+2]
 mov cx,[bp-16]
 call qmul_reg
 mov [bp-24],ax
 mov [bp-22],dx
 mov ax,es:[di+0x4000]
 mov dx,es:[di+0x4002]
 mov cx,[bp-18]
 call qmul_reg
 sub [bp-24],ax
 sbb [bp-22],dx
 mov ax,es:[di]
 mov dx,es:[di+2]
 mov cx,[bp-18]
 call qmul_reg
 mov [bp-28],ax
 mov [bp-26],dx
 mov ax,es:[di+0x4000]
 mov dx,es:[di+0x4002]
 mov cx,[bp-16]
 call qmul_reg
 add [bp-28],ax
 adc [bp-26],dx
 mov ax,es:[si]
 mov dx,es:[si+2]
 push ax
 push dx
 add ax,[bp-24]
 adc dx,[bp-22]
 cmp word ptr [bp-4],0
 jne .Fsr
 sar dx,1
 rcr ax,1
.Fsr:
 mov es:[si],ax
 mov es:[si+2],dx
 pop dx
 pop ax
 sub ax,[bp-24]
 sbb dx,[bp-22]
 cmp word ptr [bp-4],0
 jne .Fdr
 sar dx,1
 rcr ax,1
.Fdr:
 mov es:[di],ax
 mov es:[di+2],dx
 mov ax,es:[si+0x4000]
 mov dx,es:[si+0x4002]
 push ax
 push dx
 add ax,[bp-28]
 adc dx,[bp-26]
 cmp word ptr [bp-4],0
 jne .Fsi
 sar dx,1
 rcr ax,1
.Fsi:
 mov es:[si+0x4000],ax
 mov es:[si+0x4002],dx
 pop dx
 pop ax
 sub ax,[bp-28]
 sbb dx,[bp-26]
 cmp word ptr [bp-4],0
 jne .Fdi
 sar dx,1
 rcr ax,1
.Fdi:
 mov es:[di+0x4000],ax
 mov es:[di+0x4002],dx
 add si,[bp-6]
 cmp si,[bp-2]
 jb .Fbutterfly
 add word ptr [bp-10],4
 mov ax,[bp-14]
 add [bp-12],ax
 mov ax,[bp-10]
 cmp ax,[bp-8]
 jb .Ftwiddle
 shl word ptr [bp-6],1
 shr word ptr [bp-14],1
 mov ax,[bp-6]
 cmp ax,[bp-2]
 jbe .Fstage
 xor ax,ax
 xor dx,dx
 pop es
 mov sp,bp
 pop bp
 ret

qmul_reg:
 mov word ptr [bp-46],0
 or dx,dx
 jns 1f
 mov word ptr [bp-46],1
 neg ax
 adc dx,0
 neg dx
1: or cx,cx
 jns 2f
 xor word ptr [bp-46],1
 neg cx
2: or dx,dx
 jnz .Qwide
 mul cx
 mov bx,dx
 shr bx,15
 shl dx,1
 shr ax,15
 or ax,dx
 mov dx,bx
 jmp .Qsign
.Qwide:
 mov bx,dx
 mul cx
 mov [bp-42],ax
 mov [bp-44],dx
 mov ax,bx
 mul cx
 add ax,[bp-44]
 adc dx,0
 shl dx,1
 mov bx,ax
 shr bx,15
 or dx,bx
 shl ax,1
 mov bx,[bp-42]
 shr bx,15
 or ax,bx
.Qsign:
 cmp word ptr [bp-46],0
 je 3f
 neg ax
 adc dx,0
 neg dx
3: ret
.intel_syntax noprefix
.code16
.arch i186
.section .text
f_frame:
push bp
mov bp,sp
sub sp,32
mov ax,0
mov dx,0
push dx
push ax
call f_cfg
add sp,4
mov word ptr [bp-4],ax
mov word ptr [bp-2],dx
mov ax,word ptr [bp+16]
mov dx,word ptr [bp+18]
push dx
push ax
mov ax,word ptr [bp+20]
mov dx,word ptr [bp+22]
push dx
push ax
mov ax,2
mov dx,0
pop bx
pop cx
call __sdiv32
pop bx
pop cx
sub bx,ax
sbb cx,dx
mov ax,bx
mov dx,cx
mov word ptr [bp-8],ax
mov word ptr [bp-6],dx
mov ax,0
mov dx,0
mov word ptr [bp-28],ax
mov word ptr [bp-26],dx
.WIN_L2:
mov ax,word ptr [bp-28]
mov dx,word ptr [bp-26]
push dx
push ax
mov ax,word ptr [bp+20]
mov dx,word ptr [bp+22]
pop bx
pop cx
cmp cx,dx
jl .WIN_L5
jg .WIN_L6
cmp bx,ax
jb .WIN_L5
jmp .WIN_L6
.WIN_L5:
mov ax,1
jmp .WIN_L7
.WIN_L6:
xor ax,ax
.WIN_L7:
xor dx,dx
or ax,dx
jz .WIN_L3
mov ax,word ptr [bp-8]
mov dx,word ptr [bp-6]
mov word ptr [bp-12],ax
mov word ptr [bp-10],dx
mov ax,1
mov dx,0
mov word ptr [bp-16],ax
mov word ptr [bp-14],dx
.WIN_L8:
mov ax,word ptr [bp-12]
mov dx,word ptr [bp-10]
push dx
push ax
mov ax,0
mov dx,0
pop bx
pop cx
cmp cx,dx
jl .WIN_L13
jg .WIN_L14
cmp bx,ax
jb .WIN_L13
jmp .WIN_L14
.WIN_L13:
mov ax,1
jmp .WIN_L15
.WIN_L14:
xor ax,ax
.WIN_L15:
xor dx,dx
or ax,dx
jnz .WIN_L11
mov ax,word ptr [bp-12]
mov dx,word ptr [bp-10]
push dx
push ax
mov ax,word ptr [bp-4]
mov dx,word ptr [bp-2]
pop bx
pop cx
cmp cx,dx
jl .WIN_L17
jg .WIN_L16
cmp bx,ax
jae .WIN_L16
jmp .WIN_L17
.WIN_L16:
mov ax,1
jmp .WIN_L18
.WIN_L17:
xor ax,ax
.WIN_L18:
xor dx,dx
or ax,dx
jnz .WIN_L11
mov ax,0
jmp .WIN_L12
.WIN_L11:
mov ax,1
.WIN_L12:
xor dx,dx
or ax,dx
jz .WIN_L9
mov ax,word ptr [bp-12]
mov dx,word ptr [bp-10]
push dx
push ax
mov ax,0
mov dx,0
pop bx
pop cx
cmp cx,dx
jl .WIN_L21
jg .WIN_L22
cmp bx,ax
jb .WIN_L21
jmp .WIN_L22
.WIN_L21:
mov ax,1
jmp .WIN_L23
.WIN_L22:
xor ax,ax
.WIN_L23:
xor dx,dx
or ax,dx
jz .WIN_L19
mov ax,word ptr [bp-12]
mov dx,word ptr [bp-10]
neg ax
adc dx,0
neg dx
mov word ptr [bp-12],ax
mov word ptr [bp-10],dx
mov ax,word ptr [bp-16]
mov dx,word ptr [bp-14]
neg ax
adc dx,0
neg dx
mov word ptr [bp-16],ax
mov word ptr [bp-14],dx
jmp .WIN_L20
.WIN_L19:
.WIN_L20:
mov ax,word ptr [bp-12]
mov dx,word ptr [bp-10]
push dx
push ax
mov ax,word ptr [bp-4]
mov dx,word ptr [bp-2]
pop bx
pop cx
cmp cx,dx
jl .WIN_L27
jg .WIN_L26
cmp bx,ax
jae .WIN_L26
jmp .WIN_L27
.WIN_L26:
mov ax,1
jmp .WIN_L28
.WIN_L27:
xor ax,ax
.WIN_L28:
xor dx,dx
or ax,dx
jz .WIN_L24
mov ax,2
mov dx,0
push dx
push ax
mov ax,word ptr [bp-4]
mov dx,word ptr [bp-2]
push dx
push ax
mov ax,1
mov dx,0
pop bx
pop cx
sub bx,ax
sbb cx,dx
mov ax,bx
mov dx,cx
pop bx
pop cx
call __mul32
push dx
push ax
mov ax,word ptr [bp-12]
mov dx,word ptr [bp-10]
pop bx
pop cx
sub bx,ax
sbb cx,dx
mov ax,bx
mov dx,cx
mov word ptr [bp-12],ax
mov word ptr [bp-10],dx
mov ax,word ptr [bp-16]
mov dx,word ptr [bp-14]
neg ax
adc dx,0
neg dx
mov word ptr [bp-16],ax
mov word ptr [bp-14],dx
jmp .WIN_L25
.WIN_L24:
.WIN_L25:
.WIN_L10:
jmp .WIN_L8
.WIN_L9:
mov ax,word ptr [bp-16]
mov dx,word ptr [bp-14]
push dx
push ax
mov ax,0
mov dx,0
pop bx
pop cx
cmp cx,dx
jl .WIN_L32
jg .WIN_L31
cmp bx,ax
ja .WIN_L31
jmp .WIN_L32
.WIN_L31:
mov ax,1
jmp .WIN_L33
.WIN_L32:
xor ax,ax
.WIN_L33:
xor dx,dx
or ax,dx
jz .WIN_L29
mov ax,word ptr [bp-4]
mov dx,word ptr [bp-2]
push dx
push ax
mov ax,word ptr [bp-12]
mov dx,word ptr [bp-10]
pop bx
pop cx
sub bx,ax
sbb cx,dx
mov ax,bx
mov dx,cx
jmp .WIN_L30
.WIN_L29:
mov ax,word ptr [bp-12]
mov dx,word ptr [bp-10]
push dx
push ax
mov ax,1
mov dx,0
pop bx
pop cx
add ax,bx
adc dx,cx
.WIN_L30:
mov word ptr [bp-20],ax
mov word ptr [bp-18],dx
mov ax,word ptr [bp+20]
mov dx,word ptr [bp+22]
push dx
push ax
mov ax,word ptr [bp-28]
mov dx,word ptr [bp-26]
pop bx
pop cx
sub bx,ax
sbb cx,dx
mov ax,bx
mov dx,cx
mov word ptr [bp-24],ax
mov word ptr [bp-22],dx
mov ax,word ptr [bp-20]
mov dx,word ptr [bp-18]
push dx
push ax
mov ax,word ptr [bp-24]
mov dx,word ptr [bp-22]
pop bx
pop cx
cmp cx,dx
jl .WIN_L37
jg .WIN_L36
cmp bx,ax
ja .WIN_L36
jmp .WIN_L37
.WIN_L36:
mov ax,1
jmp .WIN_L38
.WIN_L37:
xor ax,ax
.WIN_L38:
xor dx,dx
or ax,dx
jz .WIN_L34
mov ax,word ptr [bp-24]
mov dx,word ptr [bp-22]
mov word ptr [bp-20],ax
mov word ptr [bp-18],dx
jmp .WIN_L35
.WIN_L34:
.WIN_L35:
mov ax,word ptr [bp-20]
mov dx,word ptr [bp-18]
push dx
push ax
mov ax,512
mov dx,0
pop bx
pop cx
cmp cx,dx
jl .WIN_L42
jg .WIN_L41
cmp bx,ax
ja .WIN_L41
jmp .WIN_L42
.WIN_L41:
mov ax,1
jmp .WIN_L43
.WIN_L42:
xor ax,ax
.WIN_L43:
xor dx,dx
or ax,dx
jz .WIN_L39
mov ax,512
mov dx,0
mov word ptr [bp-20],ax
mov word ptr [bp-18],dx
jmp .WIN_L40
.WIN_L39:
.WIN_L40:
mov ax,word ptr [bp-16]
mov dx,word ptr [bp-14]
push dx
push ax
mov ax,0
mov dx,0
pop bx
pop cx
cmp cx,dx
jl .WIN_L47
jg .WIN_L46
cmp bx,ax
ja .WIN_L46
jmp .WIN_L47
.WIN_L46:
mov ax,1
jmp .WIN_L48
.WIN_L47:
xor ax,ax
.WIN_L48:
xor dx,dx
or ax,dx
jz .WIN_L44
mov ax,word ptr [bp-12]
mov dx,word ptr [bp-10]
jmp .WIN_L45
.WIN_L44:
mov ax,word ptr [bp-12]
mov dx,word ptr [bp-10]
push dx
push ax
mov ax,word ptr [bp-20]
mov dx,word ptr [bp-18]
pop bx
pop cx
sub bx,ax
sbb cx,dx
mov ax,bx
mov dx,cx
push dx
push ax
mov ax,1
mov dx,0
pop bx
pop cx
add ax,bx
adc dx,cx
.WIN_L45:
mov word ptr [bp-32],ax
mov word ptr [bp-30],dx
mov ax,3584
mov dx,0
push dx
push ax
mov ax,word ptr [bp-20]
mov dx,word ptr [bp-18]
push dx
push ax
mov ax,word ptr [bp-32]
mov dx,word ptr [bp-30]
push dx
push ax
mov ax,word ptr [bp+12]
mov dx,word ptr [bp+14]
push dx
push ax
mov ax,word ptr [bp+4]
mov dx,word ptr [bp+6]
push dx
push ax
call f_load
add sp,20
push dx
push ax
mov ax,0
mov dx,0
pop bx
pop cx
cmp cx,dx
jl .WIN_L51
jg .WIN_L52
cmp bx,ax
jb .WIN_L51
jmp .WIN_L52
.WIN_L51:
mov ax,1
jmp .WIN_L53
.WIN_L52:
xor ax,ax
.WIN_L53:
xor dx,dx
or ax,dx
jz .WIN_L49
mov ax,31
mov dx,0
neg ax
adc dx,0
neg dx
push dx
push ax
mov ax,1041
mov dx,0
push dx
push ax
mov ax,0
mov dx,0
push dx
push ax
call f_wr
add sp,12
mov ax,31
mov dx,0
neg ax
adc dx,0
neg dx
jmp .WIN_L1
jmp .WIN_L50
.WIN_L49:
.WIN_L50:
mov ax,word ptr [bp+20]
mov dx,word ptr [bp+22]
push dx
push ax
mov ax,word ptr [bp-16]
mov dx,word ptr [bp-14]
push dx
push ax
mov ax,word ptr [bp-20]
mov dx,word ptr [bp-18]
push dx
push ax
mov ax,word ptr [bp-16]
mov dx,word ptr [bp-14]
push dx
push ax
mov ax,0
mov dx,0
pop bx
pop cx
cmp cx,dx
jl .WIN_L57
jg .WIN_L56
cmp bx,ax
ja .WIN_L56
jmp .WIN_L57
.WIN_L56:
mov ax,1
jmp .WIN_L58
.WIN_L57:
xor ax,ax
.WIN_L58:
xor dx,dx
or ax,dx
jz .WIN_L54
mov ax,3584
mov dx,0
jmp .WIN_L55
.WIN_L54:
mov ax,3584
mov dx,0
push dx
push ax
mov ax,word ptr [bp-20]
mov dx,word ptr [bp-18]
pop bx
pop cx
add ax,bx
adc dx,cx
push dx
push ax
mov ax,1
mov dx,0
pop bx
pop cx
sub bx,ax
sbb cx,dx
mov ax,bx
mov dx,cx
.WIN_L55:
push dx
push ax
mov ax,word ptr [bp-28]
mov dx,word ptr [bp-26]
push dx
push ax
mov ax,word ptr [bp+8]
mov dx,word ptr [bp+10]
push dx
push ax
call f_window_block
add sp,24
mov ax,word ptr [bp-8]
mov dx,word ptr [bp-6]
push dx
push ax
mov ax,word ptr [bp-20]
mov dx,word ptr [bp-18]
pop bx
pop cx
add ax,bx
adc dx,cx
mov word ptr [bp-8],ax
mov word ptr [bp-6],dx
mov ax,word ptr [bp-28]
mov dx,word ptr [bp-26]
push dx
push ax
mov ax,word ptr [bp-20]
mov dx,word ptr [bp-18]
pop bx
pop cx
add ax,bx
adc dx,cx
mov word ptr [bp-28],ax
mov word ptr [bp-26],dx
.WIN_L4:
jmp .WIN_L2
.WIN_L3:
mov ax,0
mov dx,0
push dx
push ax
mov ax,word ptr [bp+20]
mov dx,word ptr [bp+22]
push dx
push ax
mov ax,word ptr [bp+8]
mov dx,word ptr [bp+10]
push dx
push ax
call f_fft
add sp,12
mov ax,0
mov dx,0
jmp .WIN_L1
xor ax,ax
xor dx,dx
.WIN_L1:
mov sp,bp
pop bp
ret
.intel_syntax noprefix
.code16
.arch i186
.section .text

window_ptr:
 cmp ax,512
 je 1f
 cmp ax,2048
 je 2f
 cmp ax,4096
 jne native_fault
 mov bx,offset window4096
 ret
1: mov bx,offset window512
 ret
2: mov bx,offset window2048
 ret
f_hann:
 push bp
 mov bp,sp
 mov ax,[bp+8]
 call window_ptr
 mov si,[bp+4]
 shl si,1
 mov ax,cs:[bx+si]
 xor dx,dx
 pop bp
 ret
f_clear_accum:
 push es
 mov ax,0x6000
 mov es,ax
 xor di,di
 mov cx,24576
 xor ax,ax
 cld
 rep stosw
 xor dx,dx
 pop es
 ret
f_window_block:
 push bp
 mov bp,sp
 sub sp,48
 push es
 mov ax,[bp+4]
 shl ax,12
 add ax,0x2000
 mov es,ax
 mov ax,[bp+24]
 call window_ptr
 mov [bp-8],bx
 mov ax,[bp+16]
 mov [bp-2],ax
 mov ax,[bp+20]
 shl ax,2
 mov [bp-4],ax
 mov si,[bp+12]
 shl si,2
 mov di,[bp+8]
 shl di,2
.Wblock:
 mov bx,di
 shr bx,1
 add bx,[bp-8]
 mov cx,cs:[bx]
 mov ax,[si]
 mov dx,[si+2]
 call qmul_reg
 mov es:[di],ax
 mov es:[di+2],dx
 mov word ptr es:[di+0x4000],0
 mov word ptr es:[di+0x4002],0
 add si,[bp-4]
 add di,4
 dec word ptr [bp-2]
 jnz .Wblock
 pop es
 mov sp,bp
 pop bp
 xor ax,ax
 xor dx,dx
 ret
f_add_fft:
 push bp
 mov bp,sp
 sub sp,48
 push ds
 push es
 push 0
 push 1
 push word ptr [bp+18]
 push word ptr [bp+16]
 push word ptr [bp+6]
 push word ptr [bp+4]
 call f_fft
 add sp,12
 mov ax,[bp+4]
 shl ax,12
 add ax,0x2000
 mov es,ax
 mov ax,[bp+16]
 mov [bp-2],ax
 call window_ptr
 mov [bp-8],bx
 mov ax,[bp+8]
 shl ax,14
 mov [bp-4],ax
 mov ax,0x6000
 mov ds,ax
 xor si,si
 mov di,[bp+12]
 and di,4095
 shl di,2
.Wadd:
 mov bx,si
 shr bx,1
 add bx,[bp-8]
 mov cx,cs:[bx]
 mov [bp-10],cx
 mov ax,es:[si]
 mov dx,es:[si+2]
 call qmul_reg
 mov bx,[bp-4]
 add [bx+di],ax
 adc [bx+di+2],dx
 or bx,bx
 jnz .Wnext
 mov ax,[bp-10]
 mul ax
 shr ax,15
 shl dx,1
 or ax,dx
 add [di+0x8000],ax
 adc word ptr [di+0x8002],0
.Wnext:
 add si,4
 add di,4
 and di,0x3fff
 dec word ptr [bp-2]
 jnz .Wadd
 pop es
 pop ds
 mov sp,bp
 pop bp
 xor ax,ax
 xor dx,dx
 ret
.intel_syntax noprefix
.code16
.arch i186
.section .text

f_hpss_mask:
 push bp
 mov bp,sp
 sub sp,176
 push es
 mov ax,[bp+8]
 cmp ax,32767
 ja native_fault
 mov [bp-140],ax
 mov ax,[bp+4]
 xor dx,dx
 mov bx,31
 div bx
 mov ax,dx
 mov bx,1025
 mul bx
 mov bx,ax
 shr bx,14
 shl bx,12
 add bx,0x4000
 mov [bp-136],bx
 shl ax,2
 mov [bp-138],ax

 xor si,si
 xor di,di
.Hs_ptr:
 mov ax,di
 mov bx,1025
 mul bx
 mov bx,ax
 shr bx,14
 shl bx,12
 add bx,0x4000
 shl ax,2
 mov ss:[bp+si-128],ax
 mov ss:[bp+si-126],bx
 add si,4
 inc di
 cmp di,31
 jb .Hs_ptr

 mov ax,[bp+4]
 sub ax,16
 jns 1f
 xor ax,ax
1: xor dx,dx
 mov bx,31
 div bx
 mov [bp-150],dl
 mov ax,[bp+4]
 add ax,15
 cmp ax,[bp-140]
 jb 2f
 mov ax,[bp-140]
 dec ax
2: xor dx,dx
 mov bx,31
 div bx
 mov [bp-151],dl
 mov word ptr [bp-132],0
 mov word ptr [bp-134],0
 mov word ptr [bp-154],0x8000
 mov ax,0x3000
 mov es,ax
.Hs_bin:
 cmp word ptr [bp+4],0
 je .Hs_time_init

 push ds
 push es
 mov ax,0x3000
 mov ds,ax
 push ss
 pop es
 mov si,ss:[bp-154]
 mov di,16800
 mov cx,31
 cld
 rep movsb
 pop es
 pop ds
 xor bx,bx
 mov al,[bp-150]
.Hs_removeid:
 cmp [bx+16800],al
 je .Hs_removefound
 inc bx
 cmp bx,31
 jb .Hs_removeid
 jmp native_fault
.Hs_removefound:
 cmp bx,30
 jae .Hs_insertnew
 mov al,[bx+16801]
 mov [bx+16800],al
 inc bx
 jmp .Hs_removefound
.Hs_insertnew:
 xor ax,ax
 mov al,[bp-151]
 mov [bp-156],ax
 call .Hs_slotval
 mov [bp-160],ax
 mov [bp-158],dx
 mov cx,30
 call .Hs_insertid
 jmp .Hs_time_ready
.Hs_time_init:
 mov word ptr [bp-162],0
.Hs_initid:
 mov ax,[bp-162]
 sub ax,15
 jns 3f
 xor ax,ax
3: cmp ax,[bp-140]
 jb 4f
 mov ax,[bp-140]
 dec ax
4: mov [bp-156],ax
 call .Hs_slotval
 mov [bp-160],ax
 mov [bp-158],dx
 mov cx,[bp-162]
 call .Hs_insertid
 inc word ptr [bp-162]
 cmp word ptr [bp-162],31
 jb .Hs_initid
.Hs_time_ready:
 mov si,16800
 mov di,[bp-154]
 mov cx,31
 rep movsb
 xor ax,ax
 mov al,[16815]
 call .Hs_slotval
 mov [bp-144],ax
 mov [bp-142],dx

 cmp word ptr [bp-132],0
 jne .Hs_freq_slide
 xor di,di
.Hs_freq_init:
 mov ax,di
 shr ax,2
 sub ax,15
 jns 5f
 xor ax,ax
5: call .Hs_freqval
 mov [di+16960],ax
 mov [di+16962],dx
 add di,4
 cmp di,124
 jb .Hs_freq_init
 push 0
 push 31
 push 0
 push 4240
 call f_median
 add sp,8
 jmp .Hs_freq_ready
.Hs_freq_slide:
 mov ax,[bp-132]
 sub ax,16
 jns 6f
 xor ax,ax
6: call .Hs_freqval
 xor si,si
.Hs_removeval:
 cmp [si+16960],ax
 jne .Hs_value_next
 cmp [si+16962],dx
 je .Hs_value_found
.Hs_value_next:
 add si,4
 cmp si,124
 jb .Hs_removeval
 jmp native_fault
.Hs_value_found:
 cmp si,120
 jae .Hs_value_removed
 mov ax,[si+16964]
 mov dx,[si+16966]
 mov [si+16960],ax
 mov [si+16962],dx
 add si,4
 jmp .Hs_value_found
.Hs_value_removed:
 mov ax,[bp-132]
 add ax,15
 cmp ax,1024
 jbe 7f
 mov ax,1024
7: call .Hs_freqval
 mov si,120
.Hs_insertval:
 or si,si
 jz .Hs_putval
 cmp [si+16958],dx
 ja .Hs_moveval
 jb .Hs_putval
 cmp [si+16956],ax
 jbe .Hs_putval
.Hs_moveval:
 mov bx,[si+16956]
 mov [si+16960],bx
 mov bx,[si+16958]
 mov [si+16962],bx
 sub si,4
 jmp .Hs_insertval
.Hs_putval:
 mov [si+16960],ax
 mov [si+16962],dx
 mov ax,[17020]
 mov dx,[17022]
.Hs_freq_ready:
 mov bx,[bp-144]
 mov cx,[bp-142]
.Hs_reduce:
 mov si,cx
 or si,dx
 jnz .Hs_shift
 cmp ax,16383
 ja .Hs_shift
 cmp bx,16383
 jbe .Hs_squares
.Hs_shift:
 shr dx,1
 rcr ax,1
 shr cx,1
 rcr bx,1
 jmp .Hs_reduce
.Hs_squares:
 mul ax
 mov [bp-148],ax
 mov [bp-146],dx
 mov ax,bx
 mul ax
 mov bx,ax
 mov cx,dx
 mov di,ax
 mov si,dx
 add di,[bp-148]
 adc si,[bp-146]
 mov ax,di
 or ax,si
 jz .Hs_zero
 cmp cx,si
 ja .Hs_one
 jb .Hs_ratio
 cmp bx,di
 jae .Hs_one
.Hs_ratio:
 xor ax,ax
 mov dx,15
.Hs_bit:
 shl bx,1
 rcl cx,1
 shl ax,1
 cmp cx,si
 ja .Hs_sub
 jb .Hs_nextbit
 cmp bx,di
 jb .Hs_nextbit
.Hs_sub:
 sub bx,di
 sbb cx,si
 inc ax
.Hs_nextbit:
 dec dx
 jnz .Hs_bit
 jmp .Hs_store
.Hs_one:
 mov ax,32768
 jmp .Hs_store
.Hs_zero:
 xor ax,ax
.Hs_store:
 mov bx,[bp-134]
 mov [bx+36000],ax
 mov word ptr [bx+36002],0
 add word ptr [bp-134],4
 add word ptr [bp-154],31
 inc word ptr [bp-132]
 cmp word ptr [bp-132],1025
 jb .Hs_bin
 pop es
 mov sp,bp
 pop bp
 xor ax,ax
 xor dx,dx
 ret

.Hs_slotval:
 mov si,ax
 shl si,2
 mov bx,ss:[bp+si-128]
 mov ax,ss:[bp+si-126]
 add bx,[bp-134]
 jnc 8f
 add ax,0x1000
8: push ds
 mov ds,ax
 mov ax,[bx]
 mov dx,[bx+2]
 pop ds
 ret

.Hs_freqval:
 mov bx,ax
 shl bx,2
 mov ax,[bp-136]
 add bx,[bp-138]
 jnc 9f
 add ax,0x1000
9: push ds
 mov ds,ax
 mov ax,[bx]
 mov dx,[bx+2]
 pop ds
 ret

.Hs_insertid:
 or cx,cx
 jz .Hs_putid
 mov bx,cx
 dec bx
 xor ax,ax
 mov al,[bx+16800]
 call .Hs_slotval
 cmp dx,[bp-158]
 ja .Hs_moveid
 jb .Hs_putid
 cmp ax,[bp-160]
 jbe .Hs_putid
.Hs_moveid:
 mov bx,cx
 dec bx
 mov al,[bx+16800]
 mov [bx+16801],al
 dec cx
 jmp .Hs_insertid
.Hs_putid:
 mov bx,cx
 mov al,[bp-156]
 mov [bx+16800],al
 ret
.intel_syntax noprefix
.code16
.arch i186
.section .text

__mul32:
 mov si,ax
 mov di,dx
 mov ax,bx
 mul di
 mov di,ax
 mov ax,si
 mul cx
 add di,ax
 mov ax,si
 mul bx
 add dx,di
 ret
__shl32:
 and ax,31
 mov si,ax
 mov ax,bx
 mov dx,cx
 or si,si
 jz 2f
1: shl ax,1
 rcl dx,1
 dec si
 jnz 1b
2: ret
__sar32:
 and ax,31
 mov si,ax
 mov ax,bx
 mov dx,cx
 or si,si
 jz 2f
1: sar dx,1
 rcr ax,1
 dec si
 jnz 1b
2: ret

__udiv32:
 or dx,dx
 jnz .div_long
 or ax,ax
 jz native_fault
 mov si,ax
 mov ax,cx
 xor dx,dx
 div si
 mov di,ax
 mov ax,bx
 div si
 mov bx,dx
 xor cx,cx
 mov dx,di
 ret
.div_long:
 push bp
 sub sp,4
 mov bp,sp
 mov [bp],ax
 mov [bp+2],dx
 mov ax,bx
 mov dx,cx
 xor bx,bx
 xor cx,cx
 mov si,32
.div_bit:
 shl ax,1
 rcl dx,1
 rcl bx,1
 rcl cx,1
 cmp cx,[bp+2]
 ja .div_sub
 jb .div_next
 cmp bx,[bp]
 jb .div_next
.div_sub:
 sub bx,[bp]
 sbb cx,[bp+2]
 or ax,1
.div_next:
 dec si
 jnz .div_bit
 add sp,4
 pop bp
 ret
__sdiv32:
 push bp
 xor bp,bp
 or cx,cx
 jns 1f
 or bp,1
 neg bx
 adc cx,0
 neg cx
1: or dx,dx
 jns 2f
 xor bp,1
 neg ax
 adc dx,0
 neg dx
2: call __udiv32
 test bp,1
 jz 3f
 neg ax
 adc dx,0
 neg dx
3: pop bp
 ret
__smod32:
 push bp
 xor bp,bp
 or cx,cx
 jns 1f
 mov bp,1
 neg bx
 adc cx,0
 neg cx
1: or dx,dx
 jns 2f
 neg ax
 adc dx,0
 neg dx
2: call __udiv32
 mov ax,bx
 mov dx,cx
 or bp,bp
 jz 3f
 neg ax
 adc dx,0
 neg dx
3: pop bp
 ret

f_rd:
 push bp
 mov bp,sp
 push es
 mov ax,[bp+4]
 cmp ax,4
 ja native_fault
 shl ax,12
 add ax,0x2000
 mov es,ax
 mov bx,[bp+8]
 cmp bx,16384
 jae native_fault
 shl bx,2
 mov ax,es:[bx]
 mov dx,es:[bx+2]
 pop es
 pop bp
 ret
f_wr:
 push bp
 mov bp,sp
 push es
 mov ax,[bp+4]
 cmp ax,4
 ja native_fault
 shl ax,12
 add ax,0x2000
 mov es,ax
 mov bx,[bp+8]
 cmp bx,16384
 jae native_fault
 shl bx,2
 mov ax,[bp+12]
 mov dx,[bp+14]
 mov es:[bx],ax
 mov es:[bx+2],dx
 pop es
 pop bp
 ret

f_qmul:
 push bp
 mov bp,sp
 mov ax,[bp+4]
 mov dx,[bp+6]
 mov bx,[bp+8]
 xor cx,cx
 or dx,dx
 jns 1f
 inc cx
 neg ax
 adc dx,0
 neg dx
1: cmp word ptr [bp+10],0
 jge 2f
 xor cx,1
 neg bx
2: push cx
 mov si,dx
 mul bx
 mov di,ax
 mov cx,dx
 mov ax,si
 mul bx
 add ax,cx
 adc dx,0
 shl dx,1
 mov si,ax
 shr si,15
 or dx,si
 shl ax,1
 shr di,15
 or ax,di
 pop cx
 or cx,cx
 jz 3f
 neg ax
 adc dx,0
 neg dx
3: pop bp
 ret

f_norm:
 push bp
 mov bp,sp
 mov ax,[bp+4]
 mov dx,[bp+6]
 xor di,di
 or dx,dx
 jns 1f
 inc di
 neg ax
 adc dx,0
 neg dx
1: mov bx,[bp+8]
 mov cx,[bp+10]
2: or cx,cx
 jz 3f
 shr cx,1
 rcr bx,1
 shr dx,1
 rcr ax,1
 jmp 2b
3: or bx,bx
 jz native_fault
 push di
 div bx
 mov si,ax
 mov ax,dx
 mov dx,ax
 shr dx,1
 shl ax,15
 div bx
 mov cx,si
 shr cx,1
 shl si,15
 add ax,si
 adc cx,0
 mov dx,cx
 pop di
 or di,di
 jz 4f
 neg ax
 adc dx,0
 neg dx
4: pop bp
 ret
native_fault:
 cli
 hlt
 jmp native_fault

f_sine:
 push bp
 mov bp,sp
 mov ax,[bp+4]
 call sine_reg
 pop bp
 ret
sine_reg:
 mov bx,ax
 shr bx,14
 mov si,bx
 and ax,0x3fff
 test bx,1
 jz 1f
 neg ax
 add ax,16384
1: mov cx,ax
 and cx,15
 shr ax,4
 shl ax,1
 mov bx,ax
 mov ax,cs:[bx+sintab]
 or cx,cx
 jz 2f
 mov di,ax
 mov ax,cs:[bx+sintab+2]
 sub ax,di
 mul cx
 shr ax,4
 add ax,di
2: cmp si,2
 jb 3f
 neg ax
3: cwd
 ret

f_phase:
 push bp
 mov bp,sp
 sub sp,12
 mov ax,[bp+4]
 mov dx,[bp+6]
 mov bx,[bp+8]
 mov cx,[bp+10]
 mov word ptr [bp-2],0
 or dx,dx
 jns 1f
 or word ptr [bp-2],1
 neg ax
 adc dx,0
 neg dx
1: or cx,cx
 jns 2f
 or word ptr [bp-2],2
 neg bx
 adc cx,0
 neg cx
2: mov si,dx
 or si,cx
 jnz 3f
 cmp ax,32767
 ja 3f
 cmp bx,32767
 jbe 4f
3: shr dx,1
 rcr ax,1
 shr cx,1
 rcr bx,1
 jmp 2b
4: mov si,ax
 or si,bx
 jnz 5f
 xor ax,ax
 xor dx,dx
 jmp .phase_ret
5: cmp ax,bx
 jae 6f
 xchg ax,bx
 or word ptr [bp-2],4
6: mov [bp-4],ax
 mov ax,bx
 mov dx,bx
 shr dx,6
 shl ax,10
 div word ptr [bp-4]
 mov [bp-6],dx
 shl ax,2
 mov bx,ax
 mov ax,cs:[atantab+bx]
 mov dx,cs:[atantab+bx+2]
 mov [bp-10],ax
 mov [bp-8],dx
 cmp bx,4096
 jae 7f
 mov si,cs:[atantab+bx+4]
 sub si,ax
 mov ax,[bp-6]
 mul si
 div word ptr [bp-4]
 add [bp-10],ax
 adc word ptr [bp-8],0
7: mov ax,[bp-10]
 mov dx,[bp-8]
 test word ptr [bp-2],4
 jz 8f
 neg ax
 adc dx,0
 neg dx
 add dx,64
8: test word ptr [bp-2],1
 jz 9f
 neg ax
 adc dx,0
 neg dx
 add dx,128
9: test word ptr [bp-2],2
 jz 10f
 neg ax
 adc dx,0
 neg dx
10: and dx,255
 cmp dx,128
 jb .phase_ret
 or dx,0xff00
.phase_ret:
 mov sp,bp
 pop bp
 ret

f_hypotq:
 push bp
 mov bp,sp
 sub sp,16
 mov ax,[bp+4]
 mov dx,[bp+6]
 mov bx,[bp+8]
 mov cx,[bp+10]
 or dx,dx
 jns 1f
 neg ax
 adc dx,0
 neg dx
1: or cx,cx
 jns 2f
 neg bx
 adc cx,0
 neg cx
2: xor si,si
3: mov di,dx
 or di,cx
 jnz 4f
 cmp ax,16383
 ja 4f
 cmp bx,16383
 jbe 5f
4: shr dx,1
 rcr ax,1
 shr cx,1
 rcr bx,1
 inc si
 jmp 3b
5: mov [bp-2],si
 mul ax
 mov si,ax
 mov di,dx
 mov ax,bx
 mul bx
 add ax,si
 adc dx,di
 mov [bp-6],ax
 mov [bp-4],dx

 xor bx,bx
 mov cx,0x4000
6: mov ax,bx
 or ax,cx
 mov si,ax
 mul ax
 cmp dx,[bp-4]
 ja 7f
 jb 8f
 cmp ax,[bp-6]
 ja 7f
8: mov bx,si
7: shr cx,1
 jnz 6b
 mov ax,bx
 xor dx,dx
 mov cx,[bp-2]
 jcxz 10f
9: shl ax,1
 rcl dx,1
 loop 9b
10: mov sp,bp
 pop bp
 ret

f_median:
 push bp
 mov bp,sp
 mov si,[bp+4]
 shl si,2
 mov bx,si
 mov cx,[bp+8]
 dec cx
 add si,4
1: push cx
 mov ax,[si]
 mov dx,[si+2]
 mov di,si
2: cmp di,bx
 jbe 4f
 cmp [di-2],dx
 jg 3f
 jl 4f
 cmp [di-4],ax
 jbe 4f
3: mov cx,[di-4]
 mov [di],cx
 mov cx,[di-2]
 mov [di+2],cx
 sub di,4
 jmp 2b
4: mov [di],ax
 mov [di+2],dx
 add si,4
 pop cx
 loop 1b
 mov ax,[bp+8]
 shr ax,1
 shl ax,2
 add bx,ax
 mov ax,[bx]
 mov dx,[bx+2]
 pop bp
 ret
f_cfg:
 push bp
 mov bp,sp
 mov bx,[bp+4]
 shl bx,2
 mov ax,[bx+0x40]
 mov dx,[bx+0x42]
 pop bp
 ret
.include "stub_symbols.inc"
.macro IOENTRY name,req
f_\name:
 push bp
 mov bp,sp
 mov word ptr [0x100],\req
 mov si,4
 mov di,0x102
 mov cx,10
1: mov ax,ss:[bp+si]
 mov [di],ax
 add si,2
 add di,2
 loop 1b
 lcall 0xb99a,ST_engine_gate
 pop bp
 ret
.endm
IOENTRY load,1
IOENTRY store,2
f_poll:
 push bp
 mov bp,sp
 mov word ptr [0x100],3
 mov ax,[bp+4]
 mov dx,[bp+6]
 mov [0x102],ax
 mov [0x104],dx
 lcall 0xb99a,ST_engine_gate
 pop bp
 ret
finish_core:
 mov [0x118],ax
 mov [0x11a],dx
 mov word ptr [0x100],9
 lcall 0xb99a,ST_engine_gate
 jmp native_fault
.balign 2
sintab:
.word 0,50,101,151,201,251,302,352,402,452,503,553,603,653,704,754
.word 804,854,905,955,1005,1055,1106,1156,1206,1256,1307,1357,1407,1457,1507,1558
.word 1608,1658,1708,1758,1809,1859,1909,1959,2009,2059,2110,2160,2210,2260,2310,2360
.word 2410,2461,2511,2561,2611,2661,2711,2761,2811,2861,2911,2962,3012,3062,3112,3162
.word 3212,3262,3312,3362,3412,3462,3512,3562,3612,3662,3712,3761,3811,3861,3911,3961
.word 4011,4061,4111,4161,4210,4260,4310,4360,4410,4460,4509,4559,4609,4659,4708,4758
.word 4808,4858,4907,4957,5007,5056,5106,5156,5205,5255,5305,5354,5404,5453,5503,5552
.word 5602,5651,5701,5750,5800,5849,5899,5948,5998,6047,6096,6146,6195,6245,6294,6343
.word 6393,6442,6491,6540,6590,6639,6688,6737,6786,6836,6885,6934,6983,7032,7081,7130
.word 7179,7228,7277,7326,7375,7424,7473,7522,7571,7620,7669,7718,7767,7815,7864,7913
.word 7962,8010,8059,8108,8157,8205,8254,8303,8351,8400,8448,8497,8545,8594,8642,8691
.word 8739,8788,8836,8885,8933,8981,9030,9078,9126,9175,9223,9271,9319,9367,9416,9464
.word 9512,9560,9608,9656,9704,9752,9800,9848,9896,9944,9992,10039,10087,10135,10183,10231
.word 10278,10326,10374,10421,10469,10517,10564,10612,10659,10707,10754,10802,10849,10897,10944,10992
.word 11039,11086,11133,11181,11228,11275,11322,11370,11417,11464,11511,11558,11605,11652,11699,11746
.word 11793,11840,11886,11933,11980,12027,12074,12120,12167,12214,12260,12307,12353,12400,12446,12493
.word 12539,12586,12632,12679,12725,12771,12817,12864,12910,12956,13002,13048,13094,13141,13187,13233
.word 13279,13324,13370,13416,13462,13508,13554,13599,13645,13691,13736,13782,13828,13873,13919,13964
.word 14010,14055,14101,14146,14191,14236,14282,14327,14372,14417,14462,14507,14553,14598,14643,14688
.word 14732,14777,14822,14867,14912,14956,15001,15046,15090,15135,15180,15224,15269,15313,15358,15402
.word 15446,15491,15535,15579,15623,15667,15712,15756,15800,15844,15888,15932,15976,16019,16063,16107
.word 16151,16195,16238,16282,16325,16369,16413,16456,16499,16543,16586,16630,16673,16716,16759,16802
.word 16846,16889,16932,16975,17018,17061,17104,17146,17189,17232,17275,17317,17360,17403,17445,17488
.word 17530,17573,17615,17657,17700,17742,17784,17827,17869,17911,17953,17995,18037,18079,18121,18163
.word 18204,18246,18288,18330,18371,18413,18454,18496,18537,18579,18620,18661,18703,18744,18785,18826
.word 18868,18909,18950,18991,19032,19072,19113,19154,19195,19236,19276,19317,19357,19398,19438,19479
.word 19519,19560,19600,19640,19680,19721,19761,19801,19841,19881,19921,19961,20000,20040,20080,20120
.word 20159,20199,20238,20278,20317,20357,20396,20436,20475,20514,20553,20592,20631,20670,20709,20748
.word 20787,20826,20865,20904,20942,20981,21019,21058,21096,21135,21173,21212,21250,21288,21326,21364
.word 21403,21441,21479,21516,21554,21592,21630,21668,21705,21743,21781,21818,21856,21893,21930,21968
.word 22005,22042,22079,22116,22154,22191,22227,22264,22301,22338,22375,22411,22448,22485,22521,22558
.word 22594,22631,22667,22703,22739,22776,22812,22848,22884,22920,22956,22991,23027,23063,23099,23134
.word 23170,23205,23241,23276,23311,23347,23382,23417,23452,23487,23522,23557,23592,23627,23662,23697
.word 23731,23766,23801,23835,23870,23904,23938,23973,24007,24041,24075,24109,24143,24177,24211,24245
.word 24279,24312,24346,24380,24413,24447,24480,24514,24547,24580,24613,24647,24680,24713,24746,24779
.word 24811,24844,24877,24910,24942,24975,25007,25040,25072,25105,25137,25169,25201,25233,25265,25297
.word 25329,25361,25393,25425,25456,25488,25519,25551,25582,25614,25645,25676,25708,25739,25770,25801
.word 25832,25863,25893,25924,25955,25986,26016,26047,26077,26108,26138,26168,26198,26229,26259,26289
.word 26319,26349,26378,26408,26438,26468,26497,26527,26556,26586,26615,26644,26674,26703,26732,26761
.word 26790,26819,26848,26876,26905,26934,26962,26991,27019,27048,27076,27104,27133,27161,27189,27217
.word 27245,27273,27300,27328,27356,27384,27411,27439,27466,27493,27521,27548,27575,27602,27629,27656
.word 27683,27710,27737,27764,27790,27817,27843,27870,27896,27923,27949,27975,28001,28027,28053,28079
.word 28105,28131,28157,28182,28208,28234,28259,28284,28310,28335,28360,28385,28411,28436,28460,28485
.word 28510,28535,28560,28584,28609,28633,28658,28682,28706,28730,28755,28779,28803,28827,28850,28874
.word 28898,28922,28945,28969,28992,29016,29039,29062,29085,29108,29131,29154,29177,29200,29223,29246
.word 29268,29291,29313,29336,29358,29380,29403,29425,29447,29469,29491,29513,29534,29556,29578,29599
.word 29621,29642,29664,29685,29706,29728,29749,29770,29791,29812,29832,29853,29874,29894,29915,29936
.word 29956,29976,29997,30017,30037,30057,30077,30097,30117,30136,30156,30176,30195,30215,30234,30253
.word 30273,30292,30311,30330,30349,30368,30387,30406,30424,30443,30462,30480,30498,30517,30535,30553
.word 30571,30589,30607,30625,30643,30661,30679,30696,30714,30731,30749,30766,30783,30800,30818,30835
.word 30852,30868,30885,30902,30919,30935,30952,30968,30985,31001,31017,31033,31050,31066,31082,31097
.word 31113,31129,31145,31160,31176,31191,31206,31222,31237,31252,31267,31282,31297,31312,31327,31341
.word 31356,31371,31385,31400,31414,31428,31442,31456,31470,31484,31498,31512,31526,31539,31553,31567
.word 31580,31593,31607,31620,31633,31646,31659,31672,31685,31698,31710,31723,31736,31748,31760,31773
.word 31785,31797,31809,31821,31833,31845,31857,31869,31880,31892,31903,31915,31926,31937,31949,31960
.word 31971,31982,31993,32004,32014,32025,32036,32046,32057,32067,32077,32087,32098,32108,32118,32128
.word 32137,32147,32157,32166,32176,32185,32195,32204,32213,32223,32232,32241,32250,32258,32267,32276
.word 32285,32293,32302,32310,32318,32327,32335,32343,32351,32359,32367,32375,32382,32390,32397,32405
.word 32412,32420,32427,32434,32441,32448,32455,32462,32469,32476,32482,32489,32495,32502,32508,32514
.word 32521,32527,32533,32539,32545,32550,32556,32562,32567,32573,32578,32584,32589,32594,32599,32604
.word 32609,32614,32619,32624,32628,32633,32637,32642,32646,32650,32655,32659,32663,32667,32671,32674
.word 32678,32682,32685,32689,32692,32696,32699,32702,32705,32708,32711,32714,32717,32720,32722,32725
.word 32728,32730,32732,32735,32737,32739,32741,32743,32745,32747,32748,32750,32752,32753,32755,32756
.word 32757,32758,32759,32760,32761,32762,32763,32764,32765,32765,32766,32766,32766,32767,32767,32767
.word 32767
atantab:
.long 0,2608,5215,7823,10430,13038,15645,18253,20860,23468,26075,28682,31290,33897,36504,39111
.long 41718,44325,46932,49539,52145,54752,57358,59965,62571,65177,67783,70389,72994,75600,78205,80811
.long 83416,86021,88626,91230,93835,96439,99043,101647,104251,106854,109458,112061,114664,117266,119869,122471
.long 125073,127675,130276,132878,135479,138079,140680,143280,145880,148480,151079,153678,156277,158876,161474,164072
.long 166669,169267,171864,174460,177056,179652,182248,184843,187438,190033,192627,195221,197815,200408,203000,205593
.long 208185,210776,213367,215958,218549,221139,223728,226317,228906,231494,234082,236669,239256,241843,244429,247014
.long 249600,252184,254768,257352,259935,262518,265100,267682,270263,272844,275424,278004,280583,283162,285740,288317
.long 290894,293471,296047,298622,301197,303771,306345,308918,311491,314063,316634,319205,321775,324345,326914,329482
.long 332050,334617,337184,339749,342315,344879,347443,350007,352570,355132,357693,360254,362814,365373,367932,370490
.long 373047,375604,378160,380715,383270,385824,388377,390929,393481,396032,398583,401132,403681,406229,408776,411323
.long 413869,416414,418958,421502,424044,426586,429128,431668,434208,436747,439285,441822,444358,446894,449429,451963
.long 454496,457028,459560,462091,464620,467149,469678,472205,474731,477257,479782,482306,484829,487351,489872,492392
.long 494912,497430,499948,502465,504981,507496,510010,512523,515035,517547,520057,522566,525075,527582,530089,532595
.long 535100,537603,540106,542608,545109,547609,550108,552606,555103,557599,560094,562588,565081,567573,570064,572554
.long 575043,577531,580018,582504,584989,587473,589956,592438,594918,597398,599877,602355,604831,607307,609781,612255
.long 614727,617198,619668,622138,624606,627073,629538,632003,634467,636929,639391,641851,644311,646769,649226,651682
.long 654136,656590,659043,661494,663944,666393,668841,671288,673734,676178,678621,681064,683505,685945,688383,690821
.long 693257,695692,698126,700559,702990,705421,707850,710278,712705,715130,717555,719978,722400,724821,727240,729659
.long 732076,734491,736906,739319,741732,744142,746552,748960,751368,753773,756178,758581,760984,763384,765784,768182
.long 770579,772975,775370,777763,780155,782545,784935,787323,789709,792095,794479,796862,799243,801623,804002,806380
.long 808756,811131,813505,815877,818248,820618,822986,825353,827718,830083,832446,834807,837168,839526,841884,844240
.long 846595,848948,851300,853651,856001,858349,860695,863040,865384,867727,870068,872407,874746,877083,879418,881752
.long 884085,886416,888746,891075,893402,895728,898052,900375,902696,905016,907335,909652,911968,914282,916595,918907
.long 921217,923525,925833,928138,930443,932746,935047,937347,939645,941943,944238,946532,948825,951116,953406,955694
.long 957981,960267,962550,964833,967114,969393,971671,973948,976223,978496,980769,983039,985308,987576,989842,992107
.long 994370,996631,998891,1001150,1003407,1005663,1007917,1010170,1012421,1014670,1016918,1019165,1021410,1023654,1025896,1028136
.long 1030375,1032612,1034848,1037083,1039316,1041547,1043777,1046005,1048232,1050457,1052681,1054903,1057123,1059342,1061560,1063776
.long 1065990,1068203,1070414,1072624,1074832,1077039,1079244,1081447,1083649,1085850,1088049,1090246,1092442,1094636,1096828,1099019
.long 1101209,1103397,1105583,1107768,1109951,1112133,1114313,1116491,1118668,1120843,1123017,1125189,1127359,1129528,1131696,1133862
.long 1136026,1138188,1140349,1142509,1144667,1146823,1148978,1151131,1153282,1155432,1157580,1159727,1161872,1164015,1166157,1168297
.long 1170436,1172573,1174709,1176842,1178975,1181105,1183234,1185362,1187488,1189612,1191734,1193855,1195975,1198092,1200208,1202323
.long 1204436,1206547,1208657,1210765,1212871,1214976,1217079,1219181,1221280,1223379,1225475,1227570,1229664,1231756,1233846,1235934
.long 1238021,1240106,1242190,1244272,1246352,1248431,1250508,1252584,1254658,1256730,1258800,1260869,1262937,1265002,1267066,1269129
.long 1271189,1273248,1275306,1277362,1279416,1281468,1283519,1285569,1287616,1289662,1291707,1293749,1295790,1297830,1299867,1301904
.long 1303938,1305971,1308002,1310032,1312059,1314086,1316110,1318133,1320154,1322174,1324192,1326208,1328223,1330236,1332248,1334257
.long 1336265,1338272,1340277,1342280,1344281,1346281,1348279,1350276,1352271,1354264,1356256,1358246,1360234,1362221,1364205,1366189
.long 1368170,1370150,1372129,1374106,1376081,1378054,1380026,1381996,1383964,1385931,1387896,1389860,1391822,1393782,1395740,1397697
.long 1399652,1401606,1403558,1405508,1407457,1409404,1411349,1413292,1415234,1417175,1419113,1421050,1422986,1424920,1426852,1428782
.long 1430711,1432638,1434563,1436487,1438409,1440330,1442249,1444166,1446081,1447995,1449907,1451818,1453727,1455634,1457540,1459444
.long 1461346,1463247,1465146,1467043,1468939,1470833,1472725,1474616,1476505,1478393,1480279,1482163,1484045,1485926,1487805,1489683
.long 1491559,1493433,1495306,1497177,1499046,1500914,1502780,1504645,1506507,1508368,1510228,1512086,1513942,1515797,1517650,1519501
.long 1521350,1523199,1525045,1526890,1528733,1530574,1532414,1534252,1536089,1537924,1539757,1541589,1543419,1545247,1547074,1548899
.long 1550722,1552544,1554364,1556183,1558000,1559815,1561629,1563441,1565251,1567060,1568867,1570673,1572477,1574279,1576079,1577878
.long 1579676,1581472,1583266,1585058,1586849,1588638,1590426,1592212,1593997,1595779,1597561,1599340,1601118,1602894,1604669,1606442
.long 1608214,1609984,1611752,1613518,1615284,1617047,1618809,1620569,1622328,1624084,1625840,1627594,1629346,1631096,1632845,1634593
.long 1636338,1638082,1639825,1641566,1643305,1645043,1646779,1648514,1650246,1651978,1653708,1655436,1657162,1658887,1660611,1662332
.long 1664052,1665771,1667488,1669203,1670917,1672629,1674340,1676049,1677757,1679462,1681167,1682869,1684570,1686270,1687968,1689664
.long 1691359,1693052,1694744,1696434,1698123,1699809,1701495,1703179,1704861,1706541,1708220,1709898,1711574,1713248,1714921,1716592
.long 1718262,1719930,1721596,1723261,1724925,1726587,1728247,1729906,1731563,1733218,1734872,1736525,1738176,1739825,1741473,1743119
.long 1744764,1746407,1748049,1749689,1751327,1752964,1754600,1756234,1757866,1759497,1761126,1762754,1764380,1766005,1767628,1769249
.long 1770869,1772488,1774105,1775720,1777334,1778946,1780557,1782167,1783774,1785381,1786985,1788589,1790190,1791791,1793389,1794986
.long 1796582,1798176,1799769,1801360,1802949,1804537,1806124,1807709,1809292,1810874,1812455,1814034,1815611,1817187,1818761,1820334
.long 1821906,1823476,1825044,1826611,1828177,1829741,1831303,1832864,1834423,1835981,1837538,1839093,1840646,1842198,1843749,1845298
.long 1846846,1848392,1849936,1851479,1853021,1854561,1856100,1857637,1859173,1860707,1862240,1863771,1865301,1866829,1868356,1869881
.long 1871405,1872928,1874449,1875968,1877486,1879003,1880518,1882032,1883544,1885055,1886564,1888072,1889578,1891083,1892587,1894089
.long 1895590,1897089,1898586,1900083,1901578,1903071,1904563,1906053,1907542,1909030,1910516,1912001,1913484,1914966,1916447,1917926
.long 1919403,1920879,1922354,1923827,1925299,1926770,1928239,1929706,1931173,1932637,1934101,1935563,1937023,1938482,1939940,1941396
.long 1942851,1944304,1945756,1947207,1948656,1950104,1951550,1952995,1954439,1955881,1957322,1958761,1960199,1961636,1963071,1964505
.long 1965938,1967369,1968798,1970226,1971653,1973079,1974503,1975926,1977347,1978767,1980185,1981603,1983018,1984433,1985846,1987258
.long 1988668,1990077,1991484,1992891,1994295,1995699,1997101,1998502,1999901,2001299,2002696,2004091,2005485,2006878,2008269,2009659
.long 2011047,2012434,2013820,2015205,2016588,2017969,2019350,2020729,2022107,2023483,2024858,2026232,2027604,2028975,2030345,2031713
.long 2033080,2034446,2035810,2037173,2038535,2039895,2041254,2042612,2043968,2045323,2046677,2048029,2049381,2050730,2052079,2053426
.long 2054772,2056116,2057460,2058801,2060142,2061481,2062819,2064156,2065491,2066825,2068158,2069490,2070820,2072149,2073476,2074802
.long 2076127,2077451,2078773,2080095,2081414,2082733,2084050,2085366,2086681,2087994,2089306,2090617,2091927,2093235,2094542,2095848
.long 2097152
window512:
.word 0,1,5,11,19,31,44,60,79,100,123,149,177,208,241,277
.word 315,355,398,443,491,541,593,648,705,765,827,891,957,1026,1098,1171
.word 1247,1325,1405,1488,1573,1660,1749,1841,1934,2030,2128,2228,2331,2435,2542,2650
.word 2761,2874,2988,3105,3224,3345,3467,3592,3719,3847,3978,4110,4244,4380,4518,4657
.word 4798,4941,5086,5233,5381,5531,5682,5835,5990,6146,6304,6463,6624,6786,6949,7115
.word 7281,7449,7618,7789,7960,8134,8308,8483,8660,8838,9017,9197,9378,9561,9744,9928
.word 10114,10300,10487,10675,10864,11054,11244,11435,11627,11820,12014,12208,12402,12598,12794,12990
.word 13187,13384,13582,13781,13979,14178,14378,14577,14777,14978,15178,15379,15579,15780,15981,16182
.word 16383,16584,16785,16986,17187,17388,17588,17789,17989,18189,18389,18588,18787,18986,19184,19382
.word 19580,19776,19973,20169,20364,20559,20753,20946,21139,21331,21522,21713,21903,22092,22280,22467
.word 22653,22838,23023,23206,23388,23569,23749,23928,24106,24283,24459,24633,24806,24978,25148,25318
.word 25485,25652,25817,25981,26143,26304,26463,26621,26777,26931,27085,27236,27386,27534,27680,27825
.word 27968,28109,28249,28387,28523,28657,28789,28919,29048,29174,29299,29422,29543,29661,29778,29893
.word 30006,30116,30225,30331,30436,30538,30638,30736,30832,30926,31017,31107,31194,31279,31361,31442
.word 31520,31595,31669,31740,31809,31876,31940,32002,32061,32118,32173,32226,32276,32323,32369,32412
.word 32452,32490,32526,32559,32589,32618,32644,32667,32688,32706,32722,32736,32747,32756,32762,32766
.word 32767,32766,32762,32756,32747,32736,32722,32706,32688,32667,32644,32618,32589,32559,32526,32490
.word 32452,32412,32369,32323,32276,32226,32173,32118,32061,32002,31940,31876,31809,31740,31669,31595
.word 31520,31442,31361,31279,31194,31107,31017,30926,30832,30736,30638,30538,30436,30331,30225,30116
.word 30006,29893,29778,29661,29543,29422,29299,29174,29048,28919,28789,28657,28523,28387,28249,28109
.word 27968,27825,27680,27534,27386,27236,27085,26931,26777,26621,26463,26304,26143,25981,25817,25652
.word 25485,25318,25148,24978,24806,24633,24459,24283,24106,23928,23749,23569,23388,23206,23023,22838
.word 22653,22467,22280,22092,21903,21713,21522,21331,21139,20946,20753,20559,20364,20169,19973,19776
.word 19580,19382,19184,18986,18787,18588,18389,18189,17989,17789,17588,17388,17187,16986,16785,16584
.word 16383,16182,15981,15780,15579,15379,15178,14978,14777,14577,14378,14178,13979,13781,13582,13384
.word 13187,12990,12794,12598,12402,12208,12014,11820,11627,11435,11244,11054,10864,10675,10487,10300
.word 10114,9928,9744,9561,9378,9197,9017,8838,8660,8483,8308,8134,7960,7789,7618,7449
.word 7281,7115,6949,6786,6624,6463,6304,6146,5990,5835,5682,5531,5381,5233,5086,4941
.word 4798,4657,4518,4380,4244,4110,3978,3847,3719,3592,3467,3345,3224,3105,2988,2874
.word 2761,2650,2542,2435,2331,2228,2128,2030,1934,1841,1749,1660,1573,1488,1405,1325
.word 1247,1171,1098,1026,957,891,827,765,705,648,593,541,491,443,398,355
.word 315,277,241,208,177,149,123,100,79,60,44,31,19,11,5,1
window2048:
.word 0,0,0,0,1,2,3,4,5,6,7,9,11,13,15,17
.word 19,22,25,28,31,34,37,41,44,48,52,56,60,65,69,74
.word 79,84,89,94,100,105,111,117,123,129,136,142,149,156,163,170
.word 177,185,192,200,208,216,224,232,241,250,258,267,277,286,295,305
.word 315,324,334,345,355,365,376,387,398,409,420,432,443,455,467,479
.word 491,503,515,528,541,554,567,580,593,607,620,634,648,662,676,691
.word 705,720,735,750,765,780,795,811,827,842,858,875,891,907,924,941
.word 957,974,992,1009,1026,1044,1062,1080,1098,1116,1134,1152,1171,1190,1209,1228
.word 1247,1266,1286,1305,1325,1345,1365,1385,1405,1426,1446,1467,1488,1509,1530,1551
.word 1573,1594,1616,1638,1660,1682,1704,1727,1749,1772,1795,1818,1841,1864,1887,1911
.word 1934,1958,1982,2006,2030,2054,2079,2103,2128,2153,2178,2203,2228,2254,2279,2305
.word 2331,2357,2383,2409,2435,2462,2488,2515,2542,2569,2596,2623,2650,2678,2705,2733
.word 2761,2789,2817,2845,2874,2902,2931,2959,2988,3017,3046,3076,3105,3135,3164,3194
.word 3224,3254,3284,3314,3345,3375,3406,3437,3467,3498,3529,3561,3592,3624,3655,3687
.word 3719,3751,3783,3815,3847,3880,3912,3945,3978,4010,4043,4077,4110,4143,4177,4210
.word 4244,4278,4312,4346,4380,4414,4448,4483,4518,4552,4587,4622,4657,4692,4728,4763
.word 4798,4834,4870,4905,4941,4977,5014,5050,5086,5123,5159,5196,5233,5270,5306,5344
.word 5381,5418,5455,5493,5531,5568,5606,5644,5682,5720,5758,5797,5835,5874,5912,5951
.word 5990,6029,6068,6107,6146,6185,6225,6264,6304,6343,6383,6423,6463,6503,6543,6583
.word 6624,6664,6705,6745,6786,6827,6867,6908,6949,6991,7032,7073,7115,7156,7198,7239
.word 7281,7323,7365,7407,7449,7491,7533,7576,7618,7661,7703,7746,7789,7831,7874,7917
.word 7960,8004,8047,8090,8134,8177,8221,8264,8308,8352,8395,8439,8483,8527,8572,8616
.word 8660,8704,8749,8793,8838,8883,8927,8972,9017,9062,9107,9152,9197,9242,9288,9333
.word 9378,9424,9469,9515,9561,9606,9652,9698,9744,9790,9836,9882,9928,9975,10021,10067
.word 10114,10160,10207,10253,10300,10346,10393,10440,10487,10534,10581,10628,10675,10722,10769,10817
.word 10864,10911,10959,11006,11054,11101,11149,11196,11244,11292,11340,11387,11435,11483,11531,11579
.word 11627,11675,11724,11772,11820,11868,11917,11965,12014,12062,12111,12159,12208,12256,12305,12354
.word 12402,12451,12500,12549,12598,12647,12696,12745,12794,12843,12892,12941,12990,13039,13088,13138
.word 13187,13236,13286,13335,13384,13434,13483,13533,13582,13632,13681,13731,13781,13830,13880,13930
.word 13979,14029,14079,14129,14178,14228,14278,14328,14378,14428,14478,14527,14577,14627,14677,14727
.word 14777,14827,14877,14928,14978,15028,15078,15128,15178,15228,15278,15328,15379,15429,15479,15529
.word 15579,15630,15680,15730,15780,15830,15881,15931,15981,16031,16082,16132,16182,16232,16283,16333
.word 16383,16434,16484,16534,16584,16635,16685,16735,16785,16836,16886,16936,16986,17037,17087,17137
.word 17187,17237,17288,17338,17388,17438,17488,17538,17588,17639,17689,17739,17789,17839,17889,17939
.word 17989,18039,18089,18139,18189,18239,18289,18339,18389,18439,18488,18538,18588,18638,18688,18737
.word 18787,18837,18887,18936,18986,19036,19085,19135,19184,19234,19283,19333,19382,19431,19481,19530
.word 19580,19629,19678,19727,19776,19826,19875,19924,19973,20022,20071,20120,20169,20218,20267,20315
.word 20364,20413,20462,20510,20559,20607,20656,20704,20753,20801,20850,20898,20946,20995,21043,21091
.word 21139,21187,21235,21283,21331,21379,21427,21475,21522,21570,21618,21665,21713,21760,21808,21855
.word 21903,21950,21997,22044,22092,22139,22186,22233,22280,22326,22373,22420,22467,22513,22560,22606
.word 22653,22699,22746,22792,22838,22884,22930,22977,23023,23068,23114,23160,23206,23251,23297,23343
.word 23388,23434,23479,23524,23569,23614,23660,23705,23749,23794,23839,23884,23928,23973,24018,24062
.word 24106,24151,24195,24239,24283,24327,24371,24415,24459,24502,24546,24590,24633,24676,24720,24763
.word 24806,24849,24892,24935,24978,25021,25063,25106,25148,25191,25233,25275,25318,25360,25402,25444
.word 25485,25527,25569,25610,25652,25693,25735,25776,25817,25858,25899,25940,25981,26021,26062,26102
.word 26143,26183,26223,26264,26304,26344,26383,26423,26463,26502,26542,26581,26621,26660,26699,26738
.word 26777,26816,26854,26893,26931,26970,27008,27046,27085,27123,27160,27198,27236,27274,27311,27348
.word 27386,27423,27460,27497,27534,27571,27607,27644,27680,27717,27753,27789,27825,27861,27897,27933
.word 27968,28004,28039,28074,28109,28144,28179,28214,28249,28284,28318,28352,28387,28421,28455,28489
.word 28523,28556,28590,28623,28657,28690,28723,28756,28789,28822,28854,28887,28919,28952,28984,29016
.word 29048,29080,29111,29143,29174,29206,29237,29268,29299,29330,29361,29391,29422,29452,29482,29513
.word 29543,29572,29602,29632,29661,29691,29720,29749,29778,29807,29836,29864,29893,29921,29950,29978
.word 30006,30033,30061,30089,30116,30144,30171,30198,30225,30252,30278,30305,30331,30358,30384,30410
.word 30436,30462,30487,30513,30538,30563,30589,30613,30638,30663,30688,30712,30736,30761,30785,30808
.word 30832,30856,30879,30903,30926,30949,30972,30995,31017,31040,31062,31085,31107,31129,31150,31172
.word 31194,31215,31236,31258,31279,31299,31320,31341,31361,31382,31402,31422,31442,31461,31481,31500
.word 31520,31539,31558,31577,31595,31614,31632,31651,31669,31687,31705,31723,31740,31758,31775,31792
.word 31809,31826,31843,31859,31876,31892,31908,31924,31940,31956,31971,31986,32002,32017,32032,32047
.word 32061,32076,32090,32104,32118,32132,32146,32160,32173,32187,32200,32213,32226,32238,32251,32263
.word 32276,32288,32300,32312,32323,32335,32346,32358,32369,32380,32390,32401,32412,32422,32432,32442
.word 32452,32462,32471,32481,32490,32499,32508,32517,32526,32534,32542,32551,32559,32567,32574,32582
.word 32589,32597,32604,32611,32618,32624,32631,32637,32644,32650,32656,32661,32667,32672,32678,32683
.word 32688,32693,32697,32702,32706,32711,32715,32719,32722,32726,32729,32733,32736,32739,32742,32744
.word 32747,32749,32752,32754,32756,32757,32759,32761,32762,32763,32764,32765,32766,32766,32766,32767
.word 32767,32767,32766,32766,32766,32765,32764,32763,32762,32761,32759,32757,32756,32754,32752,32749
.word 32747,32744,32742,32739,32736,32733,32729,32726,32722,32719,32715,32711,32706,32702,32697,32693
.word 32688,32683,32678,32672,32667,32661,32656,32650,32644,32637,32631,32624,32618,32611,32604,32597
.word 32589,32582,32574,32567,32559,32551,32542,32534,32526,32517,32508,32499,32490,32481,32471,32462
.word 32452,32442,32432,32422,32412,32401,32390,32380,32369,32358,32346,32335,32323,32312,32300,32288
.word 32276,32263,32251,32238,32226,32213,32200,32187,32173,32160,32146,32132,32118,32104,32090,32076
.word 32061,32047,32032,32017,32002,31986,31971,31956,31940,31924,31908,31892,31876,31859,31843,31826
.word 31809,31792,31775,31758,31740,31723,31705,31687,31669,31651,31632,31614,31595,31577,31558,31539
.word 31520,31500,31481,31461,31442,31422,31402,31382,31361,31341,31320,31299,31279,31258,31236,31215
.word 31194,31172,31150,31129,31107,31085,31062,31040,31017,30995,30972,30949,30926,30903,30879,30856
.word 30832,30808,30785,30761,30736,30712,30688,30663,30638,30613,30589,30563,30538,30513,30487,30462
.word 30436,30410,30384,30358,30331,30305,30278,30252,30225,30198,30171,30144,30116,30089,30061,30033
.word 30006,29978,29950,29921,29893,29864,29836,29807,29778,29749,29720,29691,29661,29632,29602,29572
.word 29543,29513,29482,29452,29422,29391,29361,29330,29299,29268,29237,29206,29174,29143,29111,29080
.word 29048,29016,28984,28952,28919,28887,28854,28822,28789,28756,28723,28690,28657,28623,28590,28556
.word 28523,28489,28455,28421,28387,28352,28318,28284,28249,28214,28179,28144,28109,28074,28039,28004
.word 27968,27933,27897,27861,27825,27789,27753,27717,27680,27644,27607,27571,27534,27497,27460,27423
.word 27386,27348,27311,27274,27236,27198,27160,27123,27085,27046,27008,26970,26931,26893,26854,26816
.word 26777,26738,26699,26660,26621,26581,26542,26502,26463,26423,26383,26344,26304,26264,26223,26183
.word 26143,26102,26062,26021,25981,25940,25899,25858,25817,25776,25735,25693,25652,25610,25569,25527
.word 25485,25444,25402,25360,25318,25275,25233,25191,25148,25106,25063,25021,24978,24935,24892,24849
.word 24806,24763,24720,24676,24633,24590,24546,24502,24459,24415,24371,24327,24283,24239,24195,24151
.word 24106,24062,24018,23973,23928,23884,23839,23794,23749,23705,23660,23614,23569,23524,23479,23434
.word 23388,23343,23297,23251,23206,23160,23114,23068,23023,22977,22930,22884,22838,22792,22746,22699
.word 22653,22606,22560,22513,22467,22420,22373,22326,22280,22233,22186,22139,22092,22044,21997,21950
.word 21903,21855,21808,21760,21713,21665,21618,21570,21522,21475,21427,21379,21331,21283,21235,21187
.word 21139,21091,21043,20995,20946,20898,20850,20801,20753,20704,20656,20607,20559,20510,20462,20413
.word 20364,20315,20267,20218,20169,20120,20071,20022,19973,19924,19875,19826,19776,19727,19678,19629
.word 19580,19530,19481,19431,19382,19333,19283,19234,19184,19135,19085,19036,18986,18936,18887,18837
.word 18787,18737,18688,18638,18588,18538,18488,18439,18389,18339,18289,18239,18189,18139,18089,18039
.word 17989,17939,17889,17839,17789,17739,17689,17639,17588,17538,17488,17438,17388,17338,17288,17237
.word 17187,17137,17087,17037,16986,16936,16886,16836,16785,16735,16685,16635,16584,16534,16484,16434
.word 16383,16333,16283,16232,16182,16132,16082,16031,15981,15931,15881,15830,15780,15730,15680,15630
.word 15579,15529,15479,15429,15379,15328,15278,15228,15178,15128,15078,15028,14978,14928,14877,14827
.word 14777,14727,14677,14627,14577,14527,14478,14428,14378,14328,14278,14228,14178,14129,14079,14029
.word 13979,13930,13880,13830,13781,13731,13681,13632,13582,13533,13483,13434,13384,13335,13286,13236
.word 13187,13138,13088,13039,12990,12941,12892,12843,12794,12745,12696,12647,12598,12549,12500,12451
.word 12402,12354,12305,12256,12208,12159,12111,12062,12014,11965,11917,11868,11820,11772,11724,11675
.word 11627,11579,11531,11483,11435,11387,11340,11292,11244,11196,11149,11101,11054,11006,10959,10911
.word 10864,10817,10769,10722,10675,10628,10581,10534,10487,10440,10393,10346,10300,10253,10207,10160
.word 10114,10067,10021,9975,9928,9882,9836,9790,9744,9698,9652,9606,9561,9515,9469,9424
.word 9378,9333,9288,9242,9197,9152,9107,9062,9017,8972,8927,8883,8838,8793,8749,8704
.word 8660,8616,8572,8527,8483,8439,8395,8352,8308,8264,8221,8177,8134,8090,8047,8004
.word 7960,7917,7874,7831,7789,7746,7703,7661,7618,7576,7533,7491,7449,7407,7365,7323
.word 7281,7239,7198,7156,7115,7073,7032,6991,6949,6908,6867,6827,6786,6745,6705,6664
.word 6624,6583,6543,6503,6463,6423,6383,6343,6304,6264,6225,6185,6146,6107,6068,6029
.word 5990,5951,5912,5874,5835,5797,5758,5720,5682,5644,5606,5568,5531,5493,5455,5418
.word 5381,5344,5306,5270,5233,5196,5159,5123,5086,5050,5014,4977,4941,4905,4870,4834
.word 4798,4763,4728,4692,4657,4622,4587,4552,4518,4483,4448,4414,4380,4346,4312,4278
.word 4244,4210,4177,4143,4110,4077,4043,4010,3978,3945,3912,3880,3847,3815,3783,3751
.word 3719,3687,3655,3624,3592,3561,3529,3498,3467,3437,3406,3375,3345,3314,3284,3254
.word 3224,3194,3164,3135,3105,3076,3046,3017,2988,2959,2931,2902,2874,2845,2817,2789
.word 2761,2733,2705,2678,2650,2623,2596,2569,2542,2515,2488,2462,2435,2409,2383,2357
.word 2331,2305,2279,2254,2228,2203,2178,2153,2128,2103,2079,2054,2030,2006,1982,1958
.word 1934,1911,1887,1864,1841,1818,1795,1772,1749,1727,1704,1682,1660,1638,1616,1594
.word 1573,1551,1530,1509,1488,1467,1446,1426,1405,1385,1365,1345,1325,1305,1286,1266
.word 1247,1228,1209,1190,1171,1152,1134,1116,1098,1080,1062,1044,1026,1009,992,974
.word 957,941,924,907,891,875,858,842,827,811,795,780,765,750,735,720
.word 705,691,676,662,648,634,620,607,593,580,567,554,541,528,515,503
.word 491,479,467,455,443,432,420,409,398,387,376,365,355,345,334,324
.word 315,305,295,286,277,267,258,250,241,232,224,216,208,200,192,185
.word 177,170,163,156,149,142,136,129,123,117,111,105,100,94,89,84
.word 79,74,69,65,60,56,52,48,44,41,37,34,31,28,25,22
.word 19,17,15,13,11,9,7,6,5,4,3,2,1,0,0,0
window4096:
.word 0,0,0,0,0,0,0,1,1,1,2,2,3,3,4,4
.word 5,5,6,7,7,8,9,10,11,12,13,14,15,16,17,18
.word 19,21,22,23,25,26,28,29,31,32,34,35,37,39,41,42
.word 44,46,48,50,52,54,56,58,60,62,65,67,69,71,74,76
.word 79,81,84,86,89,91,94,97,100,102,105,108,111,114,117,120
.word 123,126,129,132,136,139,142,145,149,152,156,159,163,166,170,173
.word 177,181,185,188,192,196,200,204,208,212,216,220,224,228,232,237
.word 241,245,250,254,258,263,267,272,277,281,286,291,295,300,305,310
.word 315,319,324,329,334,340,345,350,355,360,365,371,376,381,387,392
.word 398,403,409,415,420,426,432,437,443,449,455,461,467,473,479,485
.word 491,497,503,509,515,522,528,534,541,547,554,560,567,573,580,587
.word 593,600,607,614,620,627,634,641,648,655,662,669,676,683,691,698
.word 705,713,720,727,735,742,750,757,765,772,780,788,795,803,811,819
.word 827,835,842,850,858,867,875,883,891,899,907,916,924,932,941,949
.word 957,966,974,983,992,1000,1009,1018,1026,1035,1044,1053,1062,1071,1080,1089
.word 1098,1107,1116,1125,1134,1143,1152,1162,1171,1180,1190,1199,1209,1218,1228,1237
.word 1247,1257,1266,1276,1286,1295,1305,1315,1325,1335,1345,1355,1365,1375,1385,1395
.word 1405,1415,1426,1436,1446,1457,1467,1477,1488,1498,1509,1519,1530,1541,1551,1562
.word 1573,1584,1594,1605,1616,1627,1638,1649,1660,1671,1682,1693,1704,1715,1727,1738
.word 1749,1760,1772,1783,1795,1806,1818,1829,1841,1852,1864,1875,1887,1899,1911,1922
.word 1934,1946,1958,1970,1982,1994,2006,2018,2030,2042,2054,2067,2079,2091,2103,2116
.word 2128,2141,2153,2165,2178,2191,2203,2216,2228,2241,2254,2266,2279,2292,2305,2318
.word 2331,2344,2357,2370,2383,2396,2409,2422,2435,2448,2462,2475,2488,2501,2515,2528
.word 2542,2555,2569,2582,2596,2609,2623,2637,2650,2664,2678,2691,2705,2719,2733,2747
.word 2761,2775,2789,2803,2817,2831,2845,2859,2874,2888,2902,2916,2931,2945,2959,2974
.word 2988,3003,3017,3032,3046,3061,3076,3090,3105,3120,3135,3149,3164,3179,3194,3209
.word 3224,3239,3254,3269,3284,3299,3314,3329,3345,3360,3375,3390,3406,3421,3437,3452
.word 3467,3483,3498,3514,3529,3545,3561,3576,3592,3608,3624,3639,3655,3671,3687,3703
.word 3719,3735,3751,3767,3783,3799,3815,3831,3847,3863,3880,3896,3912,3928,3945,3961
.word 3978,3994,4010,4027,4043,4060,4077,4093,4110,4126,4143,4160,4177,4193,4210,4227
.word 4244,4261,4278,4295,4312,4329,4346,4363,4380,4397,4414,4431,4448,4466,4483,4500
.word 4518,4535,4552,4570,4587,4605,4622,4640,4657,4675,4692,4710,4728,4745,4763,4781
.word 4798,4816,4834,4852,4870,4888,4905,4923,4941,4959,4977,4995,5014,5032,5050,5068
.word 5086,5104,5123,5141,5159,5178,5196,5214,5233,5251,5270,5288,5306,5325,5344,5362
.word 5381,5399,5418,5437,5455,5474,5493,5512,5531,5549,5568,5587,5606,5625,5644,5663
.word 5682,5701,5720,5739,5758,5777,5797,5816,5835,5854,5874,5893,5912,5931,5951,5970
.word 5990,6009,6029,6048,6068,6087,6107,6126,6146,6165,6185,6205,6225,6244,6264,6284
.word 6304,6323,6343,6363,6383,6403,6423,6443,6463,6483,6503,6523,6543,6563,6583,6603
.word 6624,6644,6664,6684,6705,6725,6745,6765,6786,6806,6827,6847,6867,6888,6908,6929
.word 6949,6970,6991,7011,7032,7053,7073,7094,7115,7135,7156,7177,7198,7218,7239,7260
.word 7281,7302,7323,7344,7365,7386,7407,7428,7449,7470,7491,7512,7533,7555,7576,7597
.word 7618,7639,7661,7682,7703,7725,7746,7767,7789,7810,7831,7853,7874,7896,7917,7939
.word 7960,7982,8004,8025,8047,8068,8090,8112,8134,8155,8177,8199,8221,8242,8264,8286
.word 8308,8330,8352,8374,8395,8417,8439,8461,8483,8505,8527,8550,8572,8594,8616,8638
.word 8660,8682,8704,8727,8749,8771,8793,8816,8838,8860,8883,8905,8927,8950,8972,8995
.word 9017,9039,9062,9084,9107,9130,9152,9175,9197,9220,9242,9265,9288,9310,9333,9356
.word 9378,9401,9424,9447,9469,9492,9515,9538,9561,9584,9606,9629,9652,9675,9698,9721
.word 9744,9767,9790,9813,9836,9859,9882,9905,9928,9951,9975,9998,10021,10044,10067,10090
.word 10114,10137,10160,10183,10207,10230,10253,10276,10300,10323,10346,10370,10393,10417,10440,10463
.word 10487,10510,10534,10557,10581,10604,10628,10651,10675,10698,10722,10746,10769,10793,10817,10840
.word 10864,10887,10911,10935,10959,10982,11006,11030,11054,11077,11101,11125,11149,11173,11196,11220
.word 11244,11268,11292,11316,11340,11364,11387,11411,11435,11459,11483,11507,11531,11555,11579,11603
.word 11627,11651,11675,11700,11724,11748,11772,11796,11820,11844,11868,11893,11917,11941,11965,11989
.word 12014,12038,12062,12086,12111,12135,12159,12183,12208,12232,12256,12281,12305,12329,12354,12378
.word 12402,12427,12451,12476,12500,12524,12549,12573,12598,12622,12647,12671,12696,12720,12745,12769
.word 12794,12818,12843,12867,12892,12916,12941,12965,12990,13015,13039,13064,13088,13113,13138,13162
.word 13187,13212,13236,13261,13286,13310,13335,13360,13384,13409,13434,13459,13483,13508,13533,13558
.word 13582,13607,13632,13657,13681,13706,13731,13756,13781,13805,13830,13855,13880,13905,13930,13954
.word 13979,14004,14029,14054,14079,14104,14129,14153,14178,14203,14228,14253,14278,14303,14328,14353
.word 14378,14403,14428,14453,14478,14503,14527,14552,14577,14602,14627,14652,14677,14702,14727,14752
.word 14777,14802,14827,14852,14877,14902,14928,14953,14978,15003,15028,15053,15078,15103,15128,15153
.word 15178,15203,15228,15253,15278,15303,15328,15354,15379,15404,15429,15454,15479,15504,15529,15554
.word 15579,15604,15630,15655,15680,15705,15730,15755,15780,15805,15830,15856,15881,15906,15931,15956
.word 15981,16006,16031,16057,16082,16107,16132,16157,16182,16207,16232,16258,16283,16308,16333,16358
.word 16383,16408,16434,16459,16484,16509,16534,16559,16584,16609,16635,16660,16685,16710,16735,16760
.word 16785,16810,16836,16861,16886,16911,16936,16961,16986,17011,17037,17062,17087,17112,17137,17162
.word 17187,17212,17237,17262,17288,17313,17338,17363,17388,17413,17438,17463,17488,17513,17538,17563
.word 17588,17614,17639,17664,17689,17714,17739,17764,17789,17814,17839,17864,17889,17914,17939,17964
.word 17989,18014,18039,18064,18089,18114,18139,18164,18189,18214,18239,18264,18289,18314,18339,18364
.word 18389,18414,18439,18464,18488,18513,18538,18563,18588,18613,18638,18663,18688,18713,18737,18762
.word 18787,18812,18837,18862,18887,18911,18936,18961,18986,19011,19036,19060,19085,19110,19135,19159
.word 19184,19209,19234,19258,19283,19308,19333,19357,19382,19407,19431,19456,19481,19506,19530,19555
.word 19580,19604,19629,19653,19678,19703,19727,19752,19776,19801,19826,19850,19875,19899,19924,19948
.word 19973,19997,20022,20046,20071,20095,20120,20144,20169,20193,20218,20242,20267,20291,20315,20340
.word 20364,20388,20413,20437,20462,20486,20510,20535,20559,20583,20607,20632,20656,20680,20704,20729
.word 20753,20777,20801,20826,20850,20874,20898,20922,20946,20971,20995,21019,21043,21067,21091,21115
.word 21139,21163,21187,21211,21235,21259,21283,21307,21331,21355,21379,21403,21427,21451,21475,21499
.word 21522,21546,21570,21594,21618,21642,21665,21689,21713,21737,21760,21784,21808,21832,21855,21879
.word 21903,21926,21950,21974,21997,22021,22044,22068,22092,22115,22139,22162,22186,22209,22233,22256
.word 22280,22303,22326,22350,22373,22397,22420,22443,22467,22490,22513,22537,22560,22583,22606,22630
.word 22653,22676,22699,22723,22746,22769,22792,22815,22838,22861,22884,22907,22930,22954,22977,23000
.word 23023,23045,23068,23091,23114,23137,23160,23183,23206,23229,23251,23274,23297,23320,23343,23365
.word 23388,23411,23434,23456,23479,23501,23524,23547,23569,23592,23614,23637,23660,23682,23705,23727
.word 23749,23772,23794,23817,23839,23861,23884,23906,23928,23951,23973,23995,24018,24040,24062,24084
.word 24106,24129,24151,24173,24195,24217,24239,24261,24283,24305,24327,24349,24371,24393,24415,24437
.word 24459,24481,24502,24524,24546,24568,24590,24611,24633,24655,24676,24698,24720,24741,24763,24784
.word 24806,24828,24849,24871,24892,24914,24935,24956,24978,24999,25021,25042,25063,25085,25106,25127
.word 25148,25170,25191,25212,25233,25254,25275,25297,25318,25339,25360,25381,25402,25423,25444,25465
.word 25485,25506,25527,25548,25569,25590,25610,25631,25652,25673,25693,25714,25735,25755,25776,25796
.word 25817,25838,25858,25879,25899,25919,25940,25960,25981,26001,26021,26042,26062,26082,26102,26123
.word 26143,26163,26183,26203,26223,26244,26264,26284,26304,26324,26344,26364,26383,26403,26423,26443
.word 26463,26483,26502,26522,26542,26562,26581,26601,26621,26640,26660,26679,26699,26718,26738,26757
.word 26777,26796,26816,26835,26854,26874,26893,26912,26931,26951,26970,26989,27008,27027,27046,27065
.word 27085,27104,27123,27141,27160,27179,27198,27217,27236,27255,27274,27292,27311,27330,27348,27367
.word 27386,27404,27423,27441,27460,27479,27497,27515,27534,27552,27571,27589,27607,27626,27644,27662
.word 27680,27699,27717,27735,27753,27771,27789,27807,27825,27843,27861,27879,27897,27915,27933,27950
.word 27968,27986,28004,28021,28039,28057,28074,28092,28109,28127,28144,28162,28179,28197,28214,28232
.word 28249,28266,28284,28301,28318,28335,28352,28370,28387,28404,28421,28438,28455,28472,28489,28506
.word 28523,28539,28556,28573,28590,28607,28623,28640,28657,28673,28690,28707,28723,28740,28756,28773
.word 28789,28805,28822,28838,28854,28871,28887,28903,28919,28936,28952,28968,28984,29000,29016,29032
.word 29048,29064,29080,29096,29111,29127,29143,29159,29174,29190,29206,29221,29237,29253,29268,29284
.word 29299,29315,29330,29345,29361,29376,29391,29407,29422,29437,29452,29467,29482,29498,29513,29528
.word 29543,29558,29572,29587,29602,29617,29632,29647,29661,29676,29691,29705,29720,29735,29749,29764
.word 29778,29793,29807,29821,29836,29850,29864,29879,29893,29907,29921,29935,29950,29964,29978,29992
.word 30006,30020,30033,30047,30061,30075,30089,30103,30116,30130,30144,30157,30171,30184,30198,30211
.word 30225,30238,30252,30265,30278,30292,30305,30318,30331,30345,30358,30371,30384,30397,30410,30423
.word 30436,30449,30462,30474,30487,30500,30513,30525,30538,30551,30563,30576,30589,30601,30613,30626
.word 30638,30651,30663,30675,30688,30700,30712,30724,30736,30748,30761,30773,30785,30797,30808,30820
.word 30832,30844,30856,30868,30879,30891,30903,30914,30926,30937,30949,30960,30972,30983,30995,31006
.word 31017,31029,31040,31051,31062,31073,31085,31096,31107,31118,31129,31140,31150,31161,31172,31183
.word 31194,31204,31215,31226,31236,31247,31258,31268,31279,31289,31299,31310,31320,31330,31341,31351
.word 31361,31371,31382,31392,31402,31412,31422,31432,31442,31451,31461,31471,31481,31491,31500,31510
.word 31520,31529,31539,31548,31558,31567,31577,31586,31595,31605,31614,31623,31632,31642,31651,31660
.word 31669,31678,31687,31696,31705,31714,31723,31731,31740,31749,31758,31766,31775,31783,31792,31801
.word 31809,31817,31826,31834,31843,31851,31859,31867,31876,31884,31892,31900,31908,31916,31924,31932
.word 31940,31948,31956,31963,31971,31979,31986,31994,32002,32009,32017,32024,32032,32039,32047,32054
.word 32061,32069,32076,32083,32090,32097,32104,32111,32118,32125,32132,32139,32146,32153,32160,32167
.word 32173,32180,32187,32193,32200,32206,32213,32219,32226,32232,32238,32245,32251,32257,32263,32270
.word 32276,32282,32288,32294,32300,32306,32312,32318,32323,32329,32335,32341,32346,32352,32358,32363
.word 32369,32374,32380,32385,32390,32396,32401,32406,32412,32417,32422,32427,32432,32437,32442,32447
.word 32452,32457,32462,32466,32471,32476,32481,32485,32490,32495,32499,32504,32508,32512,32517,32521
.word 32526,32530,32534,32538,32542,32547,32551,32555,32559,32563,32567,32571,32574,32578,32582,32586
.word 32589,32593,32597,32600,32604,32607,32611,32614,32618,32621,32624,32628,32631,32634,32637,32640
.word 32644,32647,32650,32653,32656,32658,32661,32664,32667,32670,32672,32675,32678,32680,32683,32685
.word 32688,32690,32693,32695,32697,32700,32702,32704,32706,32708,32711,32713,32715,32717,32719,32720
.word 32722,32724,32726,32728,32729,32731,32733,32734,32736,32737,32739,32740,32742,32743,32744,32746
.word 32747,32748,32749,32751,32752,32753,32754,32755,32756,32757,32757,32758,32759,32760,32761,32761
.word 32762,32762,32763,32763,32764,32764,32765,32765,32766,32766,32766,32766,32766,32767,32767,32767
.word 32767,32767,32767,32767,32766,32766,32766,32766,32766,32765,32765,32764,32764,32763,32763,32762
.word 32762,32761,32761,32760,32759,32758,32757,32757,32756,32755,32754,32753,32752,32751,32749,32748
.word 32747,32746,32744,32743,32742,32740,32739,32737,32736,32734,32733,32731,32729,32728,32726,32724
.word 32722,32720,32719,32717,32715,32713,32711,32708,32706,32704,32702,32700,32697,32695,32693,32690
.word 32688,32685,32683,32680,32678,32675,32672,32670,32667,32664,32661,32658,32656,32653,32650,32647
.word 32644,32640,32637,32634,32631,32628,32624,32621,32618,32614,32611,32607,32604,32600,32597,32593
.word 32589,32586,32582,32578,32574,32571,32567,32563,32559,32555,32551,32547,32542,32538,32534,32530
.word 32526,32521,32517,32512,32508,32504,32499,32495,32490,32485,32481,32476,32471,32466,32462,32457
.word 32452,32447,32442,32437,32432,32427,32422,32417,32412,32406,32401,32396,32390,32385,32380,32374
.word 32369,32363,32358,32352,32346,32341,32335,32329,32323,32318,32312,32306,32300,32294,32288,32282
.word 32276,32270,32263,32257,32251,32245,32238,32232,32226,32219,32213,32206,32200,32193,32187,32180
.word 32173,32167,32160,32153,32146,32139,32132,32125,32118,32111,32104,32097,32090,32083,32076,32069
.word 32061,32054,32047,32039,32032,32024,32017,32009,32002,31994,31986,31979,31971,31963,31956,31948
.word 31940,31932,31924,31916,31908,31900,31892,31884,31876,31867,31859,31851,31843,31834,31826,31817
.word 31809,31801,31792,31783,31775,31766,31758,31749,31740,31731,31723,31714,31705,31696,31687,31678
.word 31669,31660,31651,31642,31632,31623,31614,31605,31595,31586,31577,31567,31558,31548,31539,31529
.word 31520,31510,31500,31491,31481,31471,31461,31451,31442,31432,31422,31412,31402,31392,31382,31371
.word 31361,31351,31341,31330,31320,31310,31299,31289,31279,31268,31258,31247,31236,31226,31215,31204
.word 31194,31183,31172,31161,31150,31140,31129,31118,31107,31096,31085,31073,31062,31051,31040,31029
.word 31017,31006,30995,30983,30972,30960,30949,30937,30926,30914,30903,30891,30879,30868,30856,30844
.word 30832,30820,30808,30797,30785,30773,30761,30748,30736,30724,30712,30700,30688,30675,30663,30651
.word 30638,30626,30613,30601,30589,30576,30563,30551,30538,30525,30513,30500,30487,30474,30462,30449
.word 30436,30423,30410,30397,30384,30371,30358,30345,30331,30318,30305,30292,30278,30265,30252,30238
.word 30225,30211,30198,30184,30171,30157,30144,30130,30116,30103,30089,30075,30061,30047,30033,30020
.word 30006,29992,29978,29964,29950,29935,29921,29907,29893,29879,29864,29850,29836,29821,29807,29793
.word 29778,29764,29749,29735,29720,29705,29691,29676,29661,29647,29632,29617,29602,29587,29572,29558
.word 29543,29528,29513,29498,29482,29467,29452,29437,29422,29407,29391,29376,29361,29345,29330,29315
.word 29299,29284,29268,29253,29237,29221,29206,29190,29174,29159,29143,29127,29111,29096,29080,29064
.word 29048,29032,29016,29000,28984,28968,28952,28936,28919,28903,28887,28871,28854,28838,28822,28805
.word 28789,28773,28756,28740,28723,28707,28690,28673,28657,28640,28623,28607,28590,28573,28556,28539
.word 28523,28506,28489,28472,28455,28438,28421,28404,28387,28370,28352,28335,28318,28301,28284,28266
.word 28249,28232,28214,28197,28179,28162,28144,28127,28109,28092,28074,28057,28039,28021,28004,27986
.word 27968,27950,27933,27915,27897,27879,27861,27843,27825,27807,27789,27771,27753,27735,27717,27699
.word 27680,27662,27644,27626,27607,27589,27571,27552,27534,27515,27497,27479,27460,27441,27423,27404
.word 27386,27367,27348,27330,27311,27292,27274,27255,27236,27217,27198,27179,27160,27141,27123,27104
.word 27085,27065,27046,27027,27008,26989,26970,26951,26931,26912,26893,26874,26854,26835,26816,26796
.word 26777,26757,26738,26718,26699,26679,26660,26640,26621,26601,26581,26562,26542,26522,26502,26483
.word 26463,26443,26423,26403,26383,26364,26344,26324,26304,26284,26264,26244,26223,26203,26183,26163
.word 26143,26123,26102,26082,26062,26042,26021,26001,25981,25960,25940,25919,25899,25879,25858,25838
.word 25817,25796,25776,25755,25735,25714,25693,25673,25652,25631,25610,25590,25569,25548,25527,25506
.word 25485,25465,25444,25423,25402,25381,25360,25339,25318,25297,25275,25254,25233,25212,25191,25170
.word 25148,25127,25106,25085,25063,25042,25021,24999,24978,24956,24935,24914,24892,24871,24849,24828
.word 24806,24784,24763,24741,24720,24698,24676,24655,24633,24611,24590,24568,24546,24524,24502,24481
.word 24459,24437,24415,24393,24371,24349,24327,24305,24283,24261,24239,24217,24195,24173,24151,24129
.word 24106,24084,24062,24040,24018,23995,23973,23951,23928,23906,23884,23861,23839,23817,23794,23772
.word 23749,23727,23705,23682,23660,23637,23614,23592,23569,23547,23524,23501,23479,23456,23434,23411
.word 23388,23365,23343,23320,23297,23274,23251,23229,23206,23183,23160,23137,23114,23091,23068,23045
.word 23023,23000,22977,22954,22930,22907,22884,22861,22838,22815,22792,22769,22746,22723,22699,22676
.word 22653,22630,22606,22583,22560,22537,22513,22490,22467,22443,22420,22397,22373,22350,22326,22303
.word 22280,22256,22233,22209,22186,22162,22139,22115,22092,22068,22044,22021,21997,21974,21950,21926
.word 21903,21879,21855,21832,21808,21784,21760,21737,21713,21689,21665,21642,21618,21594,21570,21546
.word 21522,21499,21475,21451,21427,21403,21379,21355,21331,21307,21283,21259,21235,21211,21187,21163
.word 21139,21115,21091,21067,21043,21019,20995,20971,20946,20922,20898,20874,20850,20826,20801,20777
.word 20753,20729,20704,20680,20656,20632,20607,20583,20559,20535,20510,20486,20462,20437,20413,20388
.word 20364,20340,20315,20291,20267,20242,20218,20193,20169,20144,20120,20095,20071,20046,20022,19997
.word 19973,19948,19924,19899,19875,19850,19826,19801,19776,19752,19727,19703,19678,19653,19629,19604
.word 19580,19555,19530,19506,19481,19456,19431,19407,19382,19357,19333,19308,19283,19258,19234,19209
.word 19184,19159,19135,19110,19085,19060,19036,19011,18986,18961,18936,18911,18887,18862,18837,18812
.word 18787,18762,18737,18713,18688,18663,18638,18613,18588,18563,18538,18513,18488,18464,18439,18414
.word 18389,18364,18339,18314,18289,18264,18239,18214,18189,18164,18139,18114,18089,18064,18039,18014
.word 17989,17964,17939,17914,17889,17864,17839,17814,17789,17764,17739,17714,17689,17664,17639,17614
.word 17588,17563,17538,17513,17488,17463,17438,17413,17388,17363,17338,17313,17288,17262,17237,17212
.word 17187,17162,17137,17112,17087,17062,17037,17011,16986,16961,16936,16911,16886,16861,16836,16810
.word 16785,16760,16735,16710,16685,16660,16635,16609,16584,16559,16534,16509,16484,16459,16434,16408
.word 16383,16358,16333,16308,16283,16258,16232,16207,16182,16157,16132,16107,16082,16057,16031,16006
.word 15981,15956,15931,15906,15881,15856,15830,15805,15780,15755,15730,15705,15680,15655,15630,15604
.word 15579,15554,15529,15504,15479,15454,15429,15404,15379,15354,15328,15303,15278,15253,15228,15203
.word 15178,15153,15128,15103,15078,15053,15028,15003,14978,14953,14928,14902,14877,14852,14827,14802
.word 14777,14752,14727,14702,14677,14652,14627,14602,14577,14552,14527,14503,14478,14453,14428,14403
.word 14378,14353,14328,14303,14278,14253,14228,14203,14178,14153,14129,14104,14079,14054,14029,14004
.word 13979,13954,13930,13905,13880,13855,13830,13805,13781,13756,13731,13706,13681,13657,13632,13607
.word 13582,13558,13533,13508,13483,13459,13434,13409,13384,13360,13335,13310,13286,13261,13236,13212
.word 13187,13162,13138,13113,13088,13064,13039,13015,12990,12965,12941,12916,12892,12867,12843,12818
.word 12794,12769,12745,12720,12696,12671,12647,12622,12598,12573,12549,12524,12500,12476,12451,12427
.word 12402,12378,12354,12329,12305,12281,12256,12232,12208,12183,12159,12135,12111,12086,12062,12038
.word 12014,11989,11965,11941,11917,11893,11868,11844,11820,11796,11772,11748,11724,11700,11675,11651
.word 11627,11603,11579,11555,11531,11507,11483,11459,11435,11411,11387,11364,11340,11316,11292,11268
.word 11244,11220,11196,11173,11149,11125,11101,11077,11054,11030,11006,10982,10959,10935,10911,10887
.word 10864,10840,10817,10793,10769,10746,10722,10698,10675,10651,10628,10604,10581,10557,10534,10510
.word 10487,10463,10440,10417,10393,10370,10346,10323,10300,10276,10253,10230,10207,10183,10160,10137
.word 10114,10090,10067,10044,10021,9998,9975,9951,9928,9905,9882,9859,9836,9813,9790,9767
.word 9744,9721,9698,9675,9652,9629,9606,9584,9561,9538,9515,9492,9469,9447,9424,9401
.word 9378,9356,9333,9310,9288,9265,9242,9220,9197,9175,9152,9130,9107,9084,9062,9039
.word 9017,8995,8972,8950,8927,8905,8883,8860,8838,8816,8793,8771,8749,8727,8704,8682
.word 8660,8638,8616,8594,8572,8550,8527,8505,8483,8461,8439,8417,8395,8374,8352,8330
.word 8308,8286,8264,8242,8221,8199,8177,8155,8134,8112,8090,8068,8047,8025,8004,7982
.word 7960,7939,7917,7896,7874,7853,7831,7810,7789,7767,7746,7725,7703,7682,7661,7639
.word 7618,7597,7576,7555,7533,7512,7491,7470,7449,7428,7407,7386,7365,7344,7323,7302
.word 7281,7260,7239,7218,7198,7177,7156,7135,7115,7094,7073,7053,7032,7011,6991,6970
.word 6949,6929,6908,6888,6867,6847,6827,6806,6786,6765,6745,6725,6705,6684,6664,6644
.word 6624,6603,6583,6563,6543,6523,6503,6483,6463,6443,6423,6403,6383,6363,6343,6323
.word 6304,6284,6264,6244,6225,6205,6185,6165,6146,6126,6107,6087,6068,6048,6029,6009
.word 5990,5970,5951,5931,5912,5893,5874,5854,5835,5816,5797,5777,5758,5739,5720,5701
.word 5682,5663,5644,5625,5606,5587,5568,5549,5531,5512,5493,5474,5455,5437,5418,5399
.word 5381,5362,5344,5325,5306,5288,5270,5251,5233,5214,5196,5178,5159,5141,5123,5104
.word 5086,5068,5050,5032,5014,4995,4977,4959,4941,4923,4905,4888,4870,4852,4834,4816
.word 4798,4781,4763,4745,4728,4710,4692,4675,4657,4640,4622,4605,4587,4570,4552,4535
.word 4518,4500,4483,4466,4448,4431,4414,4397,4380,4363,4346,4329,4312,4295,4278,4261
.word 4244,4227,4210,4193,4177,4160,4143,4126,4110,4093,4077,4060,4043,4027,4010,3994
.word 3978,3961,3945,3928,3912,3896,3880,3863,3847,3831,3815,3799,3783,3767,3751,3735
.word 3719,3703,3687,3671,3655,3639,3624,3608,3592,3576,3561,3545,3529,3514,3498,3483
.word 3467,3452,3437,3421,3406,3390,3375,3360,3345,3329,3314,3299,3284,3269,3254,3239
.word 3224,3209,3194,3179,3164,3149,3135,3120,3105,3090,3076,3061,3046,3032,3017,3003
.word 2988,2974,2959,2945,2931,2916,2902,2888,2874,2859,2845,2831,2817,2803,2789,2775
.word 2761,2747,2733,2719,2705,2691,2678,2664,2650,2637,2623,2609,2596,2582,2569,2555
.word 2542,2528,2515,2501,2488,2475,2462,2448,2435,2422,2409,2396,2383,2370,2357,2344
.word 2331,2318,2305,2292,2279,2266,2254,2241,2228,2216,2203,2191,2178,2165,2153,2141
.word 2128,2116,2103,2091,2079,2067,2054,2042,2030,2018,2006,1994,1982,1970,1958,1946
.word 1934,1922,1911,1899,1887,1875,1864,1852,1841,1829,1818,1806,1795,1783,1772,1760
.word 1749,1738,1727,1715,1704,1693,1682,1671,1660,1649,1638,1627,1616,1605,1594,1584
.word 1573,1562,1551,1541,1530,1519,1509,1498,1488,1477,1467,1457,1446,1436,1426,1415
.word 1405,1395,1385,1375,1365,1355,1345,1335,1325,1315,1305,1295,1286,1276,1266,1257
.word 1247,1237,1228,1218,1209,1199,1190,1180,1171,1162,1152,1143,1134,1125,1116,1107
.word 1098,1089,1080,1071,1062,1053,1044,1035,1026,1018,1009,1000,992,983,974,966
.word 957,949,941,932,924,916,907,899,891,883,875,867,858,850,842,835
.word 827,819,811,803,795,788,780,772,765,757,750,742,735,727,720,713
.word 705,698,691,683,676,669,662,655,648,641,634,627,620,614,607,600
.word 593,587,580,573,567,560,554,547,541,534,528,522,515,509,503,497
.word 491,485,479,473,467,461,455,449,443,437,432,426,420,415,409,403
.word 398,392,387,381,376,371,365,360,355,350,345,340,334,329,324,319
.word 315,310,305,300,295,291,286,281,277,272,267,263,258,254,250,245
.word 241,237,232,228,224,220,216,212,208,204,200,196,192,188,185,181
.word 177,173,170,166,163,159,156,152,149,145,142,139,136,132,129,126
.word 123,120,117,114,111,108,105,102,100,97,94,91,89,86,84,81
.word 79,76,74,71,69,67,65,62,60,58,56,54,52,50,48,46
.word 44,42,41,39,37,35,34,32,31,29,28,26,25,23,22,21
.word 19,18,17,16,15,14,13,12,11,10,9,8,7,7,6,5
.word 5,4,4,3,3,2,2,1,1,1,0,0,0,0,0,0
