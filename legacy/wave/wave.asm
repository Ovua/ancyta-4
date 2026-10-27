bits 16
cpu 8086
org 0

%define EXITKEY -16
%define SELECT -18
%define COUNT -20
%define DESC -22
%define FIELD -24
%define STATUS -26
%define STEREO -28
%define COLUMN -30
%define MINIMUM -32
%define MAXIMUM -34
%define LENGTH -38
%define START -42
%define END -46
%define BASE -50
%define POSITION -54
%define BOUNDARY -58
%define QUOTIENT -62
%define REMAINDER -64
%define ERRORACC -66
%define BLOCK -68
%define CHANNEL -70
%define DIGITS -72
%define SAVEMODE -74
%define SAVEPAGE -76
%define LCDERR -78
%define SCANKEY -80
%define MINY -82
%define MAXY -84
%define NUMBER -96
%define DRAFT -104
%define CACHE_NEXT -106
%define PENDING -108
%define CACHE_SLOT -110
%define CACHE_START 0x1000
%define CACHE_SLOTS 28
%define CACHE_BYTES 512
%define INDEX -256
%define POINTERS -800
%define PEAKS -1280
%define FRAME -3200

%macro SAVE 0
 push ax
 push bx
 push cx
 push dx
 push si
 push di
 push es
%endmacro
%macro RESTORE 0
 pop es
 pop di
 pop si
 pop dx
 pop cx
 pop bx
 pop ax
%endmacro

entry:

 cmp sp,4300
 jae .space
 jmp 0xb99a:0x0002
.space:
 push bp
 mov bp,sp
 push ds
 push es
 push bx
 push cx
 push dx
 push si
 push di
 sub sp,3186
 cld
 mov ax,ss
 mov es,ax
 lea di,[bp+FRAME]
 xor ax,ax
 mov cx,(3200-14)/2
 rep stosw
 mov ax,0x8010
 mov ds,ax
 mov al,[0x7664]
 mov [bp+SAVEMODE],al
 mov al,[0xd7ca]
 mov [bp+SAVEPAGE],al
 mov byte [0x7664],1
 mov byte [0xd7ca],6

 xor ax,ax
 push ax
 push ss
 lea ax,[bp+POINTERS]
 push ax
 push ss
 lea ax,[bp+INDEX]
 push ax
 call 0xb99a:0x27f2
 add sp,10
 cmp ax,128
 jbe .count
 xor ax,ax
.count:
 mov [bp+COUNT],ax
 mov bx,[0xe40a]
 cmp bx,ax
 jb .selection
 xor bx,bx
.selection:
 mov [bp+SELECT],bx
 mov word [bp+FIELD],1
 call cache_clear
 call load_sound
 call graphics
 call redraw
 cmp word [bp+LCDERR],0
 jne main_exit
input_wait:
 cmp word [bp+LCDERR],0
 jne main_exit
 cmp word [bp+PENDING],0
 je read_key

 call try_wave
 cmp word [bp+SCANKEY],0
 jne scan_exit
 cmp word [0x12be],0
 jne read_key
 cmp byte [0xd6ab],0
 jne read_key
 cmp word [bp+PENDING],0
 jne input_wait
read_key:

 push ds
 mov ax,0xd69a
 push ax
 call 0xd6e0:0x001b
 add sp,4
 and ax,255
 or ax,ax
 jz input_wait
 cmp ax,0x78
 je select_start
 cmp ax,0x79
 je select_end
 cmp ax,0x7a
 je play_sound
 cmp ax,0x75
 je main_exit
 cmp ax,'M'
 je main_exit
 cmp ax,'^'
 je field_previous
 cmp ax,'!'
 je field_next
 cmp ax,'<'
 je field_previous
 cmp ax,'>'
 je field_next
 cmp ax,'+'
 je increment
 cmp ax,'-'
 je decrement
 cmp ax,'0'
 jb .not_digit
 cmp ax,'9'
 jbe digit
.not_digit:
 cmp ax,13
 je end_number
 cmp ax,'D'
 je pad_select
 cmp ax,'N'
 je pad_select

 mov [bp+EXITKEY],ax
 jmp leave_wave

scan_exit:
 mov ax,[bp+SCANKEY]
 mov [bp+EXITKEY],ax
 jmp leave_wave
main_exit:
 mov word [bp+EXITKEY],'M'
 jmp leave_wave
select_start:
 call commit_number
 mov word [bp+FIELD],1
 jmp field_changed
select_end:
 call commit_number
 mov word [bp+FIELD],2
 jmp field_changed
field_previous:
 call commit_number
 cmp word [bp+FIELD],0
 jne .dec
 mov word [bp+FIELD],3
.dec:
 dec word [bp+FIELD]
 jmp field_changed
field_next:
 call commit_number
 inc word [bp+FIELD]
 cmp word [bp+FIELD],3
 jb field_changed
 mov word [bp+FIELD],0
field_changed:
 mov word [bp+DIGITS],0
 call redraw
 jmp input_wait

increment:
 mov si,1
 jmp adjust
decrement:
 mov si,-1
adjust:
 call commit_number
 mov word [bp+DIGITS],0
 cmp word [bp+COUNT],0
 je input_wait
 cmp word [bp+FIELD],0
 jne .trim
 mov ax,[bp+SELECT]
 add ax,si
 jns .positive
 mov ax,[bp+COUNT]
 dec ax
.positive:
 cmp ax,[bp+COUNT]
 jb .new
 xor ax,ax
.new:
 mov [bp+SELECT],ax
 mov [0xe40a],ax
 call load_sound
 call redraw
 jmp input_wait
.trim:
 cmp word [bp+STATUS],0
 jne input_wait
 call selected_pointer
 mov ax,[ss:bx]
 mov dx,[ss:bx+2]
 mov cx,[0xd69a]
 or cx,cx
 jnz .repeat
 inc cx
.repeat:
 cmp cx,1024
 jbe .bounded
 mov cx,1024
.bounded:
 cmp si,0
 jl .subtract
 add ax,cx
 adc dx,0
 jmp .apply
.subtract:
 sub ax,cx
 sbb dx,0
 jnc .apply
 xor ax,ax
 xor dx,dx
.apply:
 call clamp_store
 call redraw
 jmp input_wait

digit:
 cmp word [bp+STATUS],0
 jne input_wait
 cmp word [bp+COUNT],0
 je input_wait
 cmp word [bp+FIELD],0
 je input_wait
 sub ax,'0'
 mov si,ax
 call selected_pointer
 mov ax,[bp+DRAFT]
 mov dx,[bp+DRAFT+2]
 cmp word [bp+DIGITS],0
 jne .append
 xor ax,ax
 xor dx,dx
.append:
 cmp word [bp+DIGITS],8
 jae input_wait
 inc word [bp+DIGITS]

 mov di,dx
 mov cx,10
 mul cx
 push ax
 push dx
 mov ax,di
 mul cx
 pop dx
 add dx,ax
 pop ax
 add ax,si
 adc dx,0
 mov [bp+DRAFT],ax
 mov [bp+DRAFT+2],dx
 call redraw
 jmp input_wait
end_number:
 call commit_number
 call redraw
 jmp input_wait

commit_number:
 cmp word [bp+DIGITS],0
 je .done
 mov ax,[bp+DRAFT]
 mov dx,[bp+DRAFT+2]
 call clamp_store
 mov word [bp+DIGITS],0
.done:
 ret

selected_pointer:
 lea bx,[bp+START]
 cmp word [bp+FIELD],2
 jne .done
 lea bx,[bp+END]
.done:
 ret

clamp_store:
 cmp word [bp+FIELD],1
 jne .end
 cmp dx,[bp+END+2]
 jb .start_ok
 ja .start_clamp
 cmp ax,[bp+END]
 jbe .start_ok
.start_clamp:
 mov ax,[bp+END]
 mov dx,[bp+END+2]
.start_ok:
 mov [bp+START],ax
 mov [bp+START+2],dx
 mov di,0x14
 jmp .store
.end:
 cmp dx,[bp+LENGTH+2]
 jb .low_limit
 ja .high_clamp
 cmp ax,[bp+LENGTH]
 jbe .low_limit
.high_clamp:
 mov ax,[bp+LENGTH]
 mov dx,[bp+LENGTH+2]
.low_limit:
 cmp dx,[bp+START+2]
 ja .end_ok
 jb .low_clamp
 cmp ax,[bp+START]
 jae .end_ok
.low_clamp:
 mov ax,[bp+START]
 mov dx,[bp+START+2]
.end_ok:
 mov [bp+END],ax
 mov [bp+END+2],dx
 mov di,0x18
.store:
 push es
 mov cx,0xa2ae
 mov es,cx
 mov bx,[bp+DESC]
 add bx,di

 pushf
 cli
 mov [es:bx],ax
 mov [es:bx+2],dx
 popf
 pop es
 ret

play_sound:
 call commit_number
 cmp word [bp+COUNT],0
 je input_wait
 cmp word [bp+STATUS],0
 jne input_wait
 call 0xcfc6:0x0d75
 or ax,ax
 jz .start
 call 0xcfc6:0x0d93
 jmp input_wait
.start:
 mov si,[bp+SELECT]
 xor ax,ax
 mov al,[ss:bp+si+INDEX]
 push ax
 call 0xcfc6:0x0ce9
 add sp,2
 jmp input_wait

pad_select:
 call commit_number
 cmp word [bp+COUNT],0
 je input_wait

 push ss
 lea ax,[bp+INDEX]
 push ax
 xor ax,ax
 mov al,[0xd6ad]
 push ax
 call 0xc887:0x093b
 add sp,6
 and ax,255
 or ax,ax
 jz input_wait
 dec ax
 cmp ax,[bp+COUNT]
 jae input_wait
 cmp ax,[bp+SELECT]
 je input_wait
 mov [bp+SELECT],ax
 mov [0xe40a],ax
 call load_sound
 call redraw
 jmp input_wait

leave_wave:
 call commit_number

 call cache_clear
 mov al,[bp+SAVEMODE]
 mov [0x7664],al
 mov al,[bp+SAVEPAGE]
 mov [0xd7ca],al

 xor ax,ax
 int 0x43
 mov ax,[bp+EXITKEY]

 push ax
 call 0xde5c:0x000e
 add sp,2
 or ax,ax
 jnz .return
 mov byte [0x7664],1
 mov byte [0xd7ca],6
 call load_sound
 call graphics
 call redraw
 jmp input_wait
.return:
 lea sp,[bp-14]
 pop di
 pop si
 pop dx
 pop cx
 pop bx
 pop es
 pop ds
 pop bp
 retf

load_sound:
 SAVE
 mov word [bp+STATUS],1
 mov word [bp+PENDING],0
 mov word [bp+SCANKEY],0
 mov ax,ss
 mov es,ax
 lea di,[bp+PEAKS]
 mov ax,0x1a1a
 mov cx,240
 rep stosw
 cmp word [bp+COUNT],0
 je .done
 mov si,[bp+SELECT]
 xor ax,ax
 mov al,[ss:bp+si+INDEX]
 mov cx,36
 mul cx
 add ax,0x4800
 mov [bp+DESC],ax
 mov bx,ax
 mov ax,0xa2ae
 mov es,ax
 mov ax,[es:bx+0x1c]
 mov dx,[es:bx+0x1e]
 mov [bp+LENGTH],ax
 mov [bp+LENGTH+2],dx
 mov cx,ax
 or cx,dx
 jz .done

 cmp dx,0x100
 jae .done
 mov ax,[es:bx+0x20]
 mov dx,[es:bx+0x22]
 cmp dx,0x100
 jae .done
 mov [bp+BASE],ax
 mov [bp+BASE+2],dx
 xor cx,cx
 cmp byte [es:bx+0x13],0
 je .mono
 inc cx
.mono:
 mov [bp+STEREO],cx
 add ax,[bp+LENGTH]
 adc dx,[bp+LENGTH+2]
 jcxz .range
 add ax,[bp+LENGTH]
 adc dx,[bp+LENGTH+2]
.range:
 cmp dx,0x100
 ja .done
 jb .valid
 or ax,ax
 jnz .done
.valid:
 mov ax,[es:bx+0x14]
 mov dx,[es:bx+0x16]
 mov [bp+START],ax
 mov [bp+START+2],dx
 mov ax,[es:bx+0x18]
 mov dx,[es:bx+0x1a]
 mov [bp+END],ax
 mov [bp+END+2],dx
 cmp dx,[bp+LENGTH+2]
 ja .done
 jb .ordered
 cmp ax,[bp+LENGTH]
 ja .done
.ordered:
 cmp dx,[bp+START+2]
 jb .done
 ja .ok
 cmp ax,[bp+START]
 jb .done
.ok:
 mov word [bp+STATUS],0
 call cache_fetch
.done:
 RESTORE
 ret

cache_clear:
 SAVE
 mov ax,0xa2ae
 mov es,ax
 mov di,CACHE_START
 mov cx,CACHE_SLOTS
.entry:
 mov word [es:di],0xffff
 add di,CACHE_BYTES
 loop .entry
 mov word [bp+CACHE_NEXT],0
 RESTORE
 ret

cache_fetch:
 SAVE
 mov word [bp+PENDING],1
 mov ax,0xa2ae
 mov es,ax
 mov di,CACHE_START
 mov cx,CACHE_SLOTS
.entry:
 mov ax,[bp+DESC]
 cmp [es:di],ax
 jne .next
 mov si,[bp+DESC]
 push cx
 push di
 add di,2
 mov cx,8
.name:
 mov ax,[es:si]
 cmp [es:di],ax
 jne .different
 add si,2
 add di,2
 loop .name
 mov ax,[bp+LENGTH]
 cmp [es:di],ax
 jne .different
 mov ax,[bp+LENGTH+2]
 cmp [es:di+2],ax
 jne .different
 mov ax,[bp+BASE]
 cmp [es:di+4],ax
 jne .different
 mov ax,[bp+BASE+2]
 cmp [es:di+6],ax
 jne .different
 mov ax,[bp+STEREO]
 cmp [es:di+8],ax
 jne .different
 pop di
 pop cx
 add di,32
 lea si,[bp+PEAKS]
 mov cx,240
.copy:
 mov ax,[es:di]
 mov [ss:si],ax
 add di,2
 add si,2
 loop .copy
 mov word [bp+PENDING],0
 jmp .done
.different:
 pop di
 pop cx
.next:
 add di,CACHE_BYTES
 loop .entry
.done:
 RESTORE
 ret

cache_store:
 SAVE
 mov ax,[bp+CACHE_NEXT]
 mov cx,CACHE_BYTES
 mul cx
 add ax,CACHE_START
 mov di,ax
 mov [bp+CACHE_SLOT],ax
 mov ax,0xa2ae
 mov es,ax
 mov word [es:di],0xffff
 add di,2
 mov si,[bp+DESC]
 mov cx,8
.name:
 mov ax,[es:si]
 stosw
 add si,2
 loop .name
 mov ax,[bp+LENGTH]
 stosw
 mov ax,[bp+LENGTH+2]
 stosw
 mov ax,[bp+BASE]
 stosw
 mov ax,[bp+BASE+2]
 stosw
 mov ax,[bp+STEREO]
 stosw
 add di,4
 lea si,[bp+PEAKS]
 mov cx,240
.copy:
 mov ax,[ss:si]
 stosw
 add si,2
 loop .copy
 mov di,[bp+CACHE_SLOT]
 mov ax,[bp+DESC]
 mov [es:di],ax
 inc word [bp+CACHE_NEXT]
 cmp word [bp+CACHE_NEXT],CACHE_SLOTS
 jb .done
 mov word [bp+CACHE_NEXT],0
.done:
 RESTORE
 ret

try_wave:
 SAVE
 cmp byte [0x9757],0
 jne .done
 cmp byte [0xa7ae],0
 jne .done
 test byte [0xa7af],0x3f
 jnz .done
 call 0xcfc6:0x0d75
 or ax,ax
 jnz .done

 call 0xcfc6:0x0d93
 call 0xd1f7:0x0126
 or ax,ax
 jnz .done

 call 0xcfc6:0x0d75
 or ax,ax
 jnz .unlock
 cmp byte [0x9757],0
 jne .unlock
 cmp byte [0xa7ae],0
 jne .unlock
 test byte [0xa7af],0x3f
 jnz .unlock
 inc byte [0x9757]
 call scan_wave

 call 0xd1f7:0x00e3
 dec byte [0x9757]
 call 0xd1f7:0x012f
 cmp word [bp+SCANKEY],0
 jne .done
 cmp word [bp+LCDERR],0
 jne .done
 cmp word [bp+COLUMN],240
 jne .done
 call cache_store
 mov word [bp+PENDING],0
 call redraw
 jmp .done
.unlock:
 call 0xd1f7:0x012f
.done:
 RESTORE
 ret

scan_wave:
 SAVE
 cmp word [bp+STATUS],0
 jne .done

 mov word [bp+COLUMN],0
 mov word [bp+POSITION],0
 mov word [bp+POSITION+2],0
 mov word [bp+BOUNDARY],0
 mov word [bp+BOUNDARY+2],0
 mov word [bp+ERRORACC],0
 mov ax,[bp+LENGTH+2]
 xor dx,dx
 mov cx,240
 div cx
 mov [bp+QUOTIENT+2],ax
 mov ax,[bp+LENGTH]
 div cx
 mov [bp+QUOTIENT],ax
 mov [bp+REMAINDER],dx
.column:
 mov word [bp+MINIMUM],0
 mov word [bp+MAXIMUM],0
 mov ax,[bp+QUOTIENT]
 mov dx,[bp+QUOTIENT+2]
 add [bp+BOUNDARY],ax
 adc [bp+BOUNDARY+2],dx
 mov ax,[bp+REMAINDER]
 add [bp+ERRORACC],ax
 cmp word [bp+ERRORACC],240
 jb .block
 sub word [bp+ERRORACC],240
 add word [bp+BOUNDARY],1
 adc word [bp+BOUNDARY+2],0
.block:
 mov ax,[bp+BOUNDARY]
 mov dx,[bp+BOUNDARY+2]
 sub ax,[bp+POSITION]
 sbb dx,[bp+POSITION+2]
 mov cx,ax
 or cx,dx
 jz .draw_column
 or dx,dx
 jnz .large
 cmp ax,2048
 jbe .size
.large:
 mov ax,2048
.size:
 mov [bp+BLOCK],ax
 mov word [bp+CHANNEL],0
.channel:
 mov ax,1
 push ax
 xor ax,ax
 push ax
 push word [bp+BLOCK]
 mov ax,[bp+BASE]
 mov dx,[bp+BASE+2]
 add ax,[bp+POSITION]
 adc dx,[bp+POSITION+2]
 cmp word [bp+CHANNEL],0
 je .address
 add ax,[bp+LENGTH]
 adc dx,[bp+LENGTH+2]
.address:
 push dx
 push ax
 mov ax,0xa2ae
 push ax
 xor ax,ax
 push ax
 call 0xcf92:0x000c
 add sp,14
 mov ax,0xa2ae
 mov es,ax
 xor si,si
 mov cx,[bp+BLOCK]
.samples:
 mov ax,[es:si]
 cmp ax,[bp+MINIMUM]
 jge .maximum
 mov [bp+MINIMUM],ax
.maximum:
 cmp ax,[bp+MAXIMUM]
 jle .next_sample
 mov [bp+MAXIMUM],ax
.next_sample:
 add si,2
 loop .samples
 cmp word [bp+CHANNEL],0
 jne .advance
 cmp word [bp+STEREO],0
 je .advance
 inc word [bp+CHANNEL]
 jmp .channel
.advance:
 mov ax,[bp+BLOCK]
 add [bp+POSITION],ax
 adc word [bp+POSITION+2],0
 call scan_keyboard
 cmp word [bp+SCANKEY],0
 jne .done
 jmp .block
.draw_column:
 mov ax,[bp+MAXIMUM]
 mov cl,11
 sar ax,cl
 mov dx,26
 sub dx,ax
 mov si,[bp+COLUMN]
 shl si,1
 mov [ss:bp+si+PEAKS],dl
 mov ax,[bp+MINIMUM]
 mov cl,11
 sar ax,cl
 mov dx,26
 sub dx,ax
 mov [ss:bp+si+PEAKS+1],dl
 inc word [bp+COLUMN]
 test word [bp+COLUMN],31
 jnz .continue
 call redraw
 cmp word [bp+LCDERR],0
 jne .done
.continue:
 cmp word [bp+COLUMN],240
 jb .column
.done:
 RESTORE
 ret

scan_keyboard:
 SAVE
 cmp word [0x12be],0
 je .done
 push ds
 mov ax,0xd69a
 push ax
 call 0xd6e0:0x001b
 add sp,4
 cmp al,'M'
 je .exit
 cmp al,0x75
 je .main

 cmp al,'L'
 je .exit
 cmp al,'P'
 je .exit
 cmp al,'S'
 jne .done
.main:
 mov al,'M'
.exit:
 xor ah,ah
 mov [bp+SCANKEY],ax
.done:
 RESTORE
 ret

graphics:
 SAVE
 mov ax,0x0012
 call lcd
 mov ax,0x0107
 call lcd
 mov ax,0x021d
 call lcd
 mov ax,0x033f
 call lcd
 mov ax,0x0800
 call lcd
 mov ax,0x0900
 call lcd
 RESTORE
 ret

lcd:
 push ax
 push bx
 push cx
 mov bx,ax
 mov cx,4096
.wait:
 in al,0xe2
 test al,0x80
 jz .ready
 loop .wait
 mov word [bp+LCDERR],1
 jmp .done
.ready:
 pushf
 cli
 in al,0xe2
 test al,0x80
 jnz .retry
 mov al,bh
 out 0xe2,al
 times 6 nop
 mov al,bl
 out 0xe0,al
 times 6 nop
 popf
 jmp .done
.retry:
 popf
 loop .wait
 mov word [bp+LCDERR],1
.done:
 pop cx
 pop bx
 pop ax
 ret

flush:
 SAVE
 cmp word [bp+LCDERR],0
 jne .done
 mov ax,0x0a00
 call lcd
 mov ax,0x0b00
 call lcd
 lea si,[bp+FRAME]
 mov cx,1920
.write:
 mov al,[ss:si]
 mov ah,12
 call lcd
 cmp word [bp+LCDERR],0
 jne .done
 inc si
 loop .write
 mov ax,0x0032
 call lcd
.done:
 RESTORE
 ret

pixel:
 push ax
 push bx
 push cx
 push dx
 push si
 cmp bx,240
 jae .done
 cmp dx,64
 jae .done
 mov si,bx
 and bx,7
 mov cx,bx
 mov bl,1
 shl bl,cl
 mov ax,dx
 mov cx,30
 mul cx
 mov cl,3
 shr si,cl
 add si,ax
 add si,bp
 or [ss:si+FRAME],bl
.done:
 pop si
 pop dx
 pop cx
 pop bx
 pop ax
 ret

character:
 SAVE
 cmp al,32
 jb .done
 cmp al,126
 ja .done
 cmp bx,236
 jae .done
 cmp dx,58
 jae .done
 xor ah,ah
 sub ax,32
 mov cx,7
 push dx
 mul cx
 pop dx
 mov si,ax
 add si,font-$$
 mov di,7
.row:
 mov al,[cs:si]
 inc si
 mov cx,5
 push bx
.bit:
 test al,16
 jz .next
 call pixel
.next:
 shl al,1
 inc bx
 loop .bit
 pop bx
 inc dx
 dec di
 jnz .row
.done:
 RESTORE
 ret

text:

 push ax
.next:
 cmp bx,236
 jae .done
 mov al,[cs:si]
 inc si
 or al,al
 jz .done
 call character
 add bx,6
 jmp .next
.done:
 pop ax
 ret

number:

 SAVE
 lea di,[bp+NUMBER+7]
 mov cx,8
.digit:
 push cx
 push ax
 mov ax,dx
 xor dx,dx
 mov cx,10
 div cx
 mov si,ax
 pop ax
 div cx
 add dl,'0'
 mov [ss:di],dl
 dec di
 mov dx,si
 pop cx
 loop .digit
 lea si,[bp+NUMBER]
 mov cx,8
 mov dx,46
.draw:
 mov al,[ss:si]
 call character
 add bx,6
 inc si
 loop .draw
 RESTORE
 ret

redraw:
 SAVE
 mov ax,ss
 mov es,ax
 lea di,[bp+FRAME]
 xor ax,ax
 mov cx,960
 rep stosw
 xor bx,bx
 xor dx,dx
 cmp word [bp+COUNT],0
 jne .name
 mov si,no_sound-$$
 call text
 jmp .labels
.name:
 mov si,[bp+DESC]
 mov ax,0xa2ae
 mov es,ax
 mov cx,16
.name_char:
 mov al,[es:si]
 or al,al
 jz .name_done
 call character
 add bx,6
 inc si
 loop .name_char
.name_done:
 mov bx,180
 mov si,title-$$
 cmp word [bp+PENDING],0
 je .title
 mov si,waiting-$$
.title:
 call text
 xor bx,bx
.column:
 mov si,bx
 shl si,1
 mov dl,[ss:bp+si+PEAKS]
 xor dh,dh
 mov al,[ss:bp+si+PEAKS+1]
 xor ah,ah
.vertical:
 call pixel
 inc dx
 cmp dx,ax
 jbe .vertical
 inc bx
 cmp bx,240
 jb .column

 mov ax,[bp+START]
 mov dx,[bp+START+2]
 call marker
 mov ax,[bp+END]
 mov dx,[bp+END+2]
 call marker
.labels:
 xor bx,bx
 mov dx,46
 mov si,start_label-$$
 call text
 mov bx,36
 mov ax,[bp+START]
 mov dx,[bp+START+2]
 cmp word [bp+DIGITS],0
 je .start_number
 cmp word [bp+FIELD],1
 jne .start_number
 mov ax,[bp+DRAFT]
 mov dx,[bp+DRAFT+2]
.start_number:
 call number
 mov bx,120
 mov dx,46
 mov si,end_label-$$
 call text
 mov bx,144
 mov ax,[bp+END]
 mov dx,[bp+END+2]
 cmp word [bp+DIGITS],0
 je .end_number
 cmp word [bp+FIELD],2
 jne .end_number
 mov ax,[bp+DRAFT]
 mov dx,[bp+DRAFT+2]
.end_number:
 call number
 xor bx,bx
 mov dx,56
 mov si,keys-$$
 call text

 mov dx,46
 mov bx,36
 mov cx,48
 cmp word [bp+FIELD],1
 je .highlight
 mov bx,144
 cmp word [bp+FIELD],2
 je .highlight
 xor bx,bx
 xor dx,dx
 mov cx,96
.highlight:
 call invert
 call flush
 RESTORE
 ret

marker:
 SAVE
 mov cx,[bp+LENGTH]
 or cx,[bp+LENGTH+2]
 jz .done

 mov [bp+MINY],ax
 mov [bp+MAXY],dx
 xor si,si
 xor di,di
 xor bx,bx
 mov cx,239
.scale:
 add si,[bp+MINY]
 adc di,[bp+MAXY]
 cmp di,[bp+LENGTH+2]
 jb .next
 ja .subtract
 cmp si,[bp+LENGTH]
 jb .next
.subtract:
 sub si,[bp+LENGTH]
 sbb di,[bp+LENGTH+2]
 inc bx
.next:
 loop .scale
 mov dx,9
.line:
 call pixel
 inc dx
 cmp dx,44
 jb .line
.done:
 RESTORE
 ret

invert:
 SAVE
 mov di,8
.row:
 push bx
 push cx
.column:

 push ax
 push cx
 push dx
 push si
 cmp bx,240
 jae .skip
 cmp dx,64
 jae .skip
 mov si,bx
 mov cx,bx
 and cx,7
 mov al,1
 shl al,cl
 push ax
 mov ax,dx
 mov cx,30
 mul cx
 mov cl,3
 shr si,cl
 add si,ax
 add si,bp
 pop ax
 xor [ss:si+FRAME],al
.skip:
 pop si
 pop dx
 pop cx
 pop ax
 inc bx
 loop .column
 pop cx
 pop bx
 inc dx
 dec di
 jnz .row
 RESTORE
 ret

title: db 'WAVE R02',0
waiting: db 'WAVE WAIT',0
no_sound: db 'NO SOUND - LOAD A SAMPLE',0
start_label: db 'START',0
end_label: db 'END',0
keys: db ' START      END       PLAY      EXIT',0
font: incbin 'font.bin'
module_end:
