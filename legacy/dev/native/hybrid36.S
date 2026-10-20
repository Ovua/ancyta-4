.intel_syntax noprefix
.code16
.arch i186
.section .text
.global _start
_start:
jmp f_run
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
f_hann:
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
f_frame:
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
f_hpss_mask:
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
f_clear_accum:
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
f_add_fft:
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
