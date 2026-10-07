bits 16
cpu 186
org 0
%define REC -2
%define SID -4
%define NS -6
%define FOCUS -8
%define PAGE -10
%define PARTS -12
%define SEL -14
%define SENS -16
%define LEN -20
%define ST -24
%define EN -28
%define BASE -32
%define STEP -36
%define REM -38
%define ACC -40
%define POS -44
%define LEFT -48
%define SRC -52
%define CNT -54
%define MIN -56
%define MAX -58
%define COL -60
%define STEREO -62
%define CHAN -64
%define TUNE -66
%define EXITKEY -68
%define INCR -70
%define NMARK -72
%define PREV -74
%define LAST -76
%define TEMP -80
%define ORIGST -84
%define ORIGEN -88
%define CREATED -90
%define ERR -92
%define DEST -96
%define COPYLEN -100
%define NEWID -102
%define SERIAL -104
%define EXPORTIDX -106
%define NAME -128
%define NUM -144
%define PEAKS -624
%define MARK -692
%define NAMES -1212
%define IDS -1340
%define FB -3260
%define DMA 0xe75e

entry:
 push bp
 mov bp,sp
 sub sp,3260
 pusha
 push es
 cld
 mov word [bp+PAGE],0
 mov word [bp+FOCUS],0
 mov word [bp+PARTS],8
 mov word [bp+SENS],20
 mov word [bp+INCR],1
 mov word [bp+CREATED],0
 mov word [bp+ERR],0
 mov word [bp+NMARK],0
 push 1
 call 0xd6d4:0x003f
 add sp,2
 mov byte [0xd7ca],6
 call 0xb060:0x000d
 call 0xb1b1:0x0002
 push 0
 push ss
 lea ax,[bp+NAMES]
 push ax
 push ss
 lea ax,[bp+IDS]
 push ax
 call 0xb99a:0x27f2
 add sp,10
 mov [bp+NS],ax
 mov word [bp+REC],0
 cmp ax,0
 jle no_sound
 xor ax,ax
 mov al,[0xe40a]
 cmp ax,[bp+NS]
 jb select_sound
 xor ax,ax
select_sound:
 mov [0xe40a],al
 mov bx,ax
 add bx,bp
 mov al,[ss:bx+IDS]
 xor ah,ah
 mov [bp+SID],ax
 mov cx,36
 mul cx
 add ax,0x4800
 mov [bp+REC],ax
 call load_record
 mov ax,[bp+LEN]
 or ax,[bp+LEN+2]
 jz no_sound
 mov ax,[bp+ST]
 mov dx,[bp+ST+2]
 mov [bp+ORIGST],ax
 mov [bp+ORIGST+2],dx
 mov ax,[bp+EN]
 mov dx,[bp+EN+2]
 mov [bp+ORIGEN],ax
 mov [bp+ORIGEN+2],dx
 call graphics
 call scan_wave
 jmp redraw
no_sound:
 mov word [bp+REC],0
 mov word [bp+LEN],0
 mov word [bp+LEN+2],0
 call graphics
redraw:
 call draw
wait_event:
 push 0
 call 0xbde3:0x000e
 add sp,2
 cmp al,0x78
 je soft1
 cmp al,0x79
 je soft2
 cmp al,0x7a
 je soft3
 cmp al,0x75
 je soft4
 cmp al,'+'
 je plus
 cmp al,'-'
 je minus
 cmp al,'<'
 je left_key
 cmp al,'>'
 je right_key
 cmp al,'.'
 je step_key
 cmp al,0x0d
 je enter_key

 cmp al,'D'
 je wait_event
 cmp al,'N'
 je wait_event
 cmp al,'^'
 je sound_prev
 cmp al,'!'
 je sound_next

 mov [bp+EXITKEY],ax
 jmp leave_editor
soft1:
 cmp word [bp+REC],0
 je wait_event
 cmp word [bp+PAGE],1
 je auto_chop
 cmp word [bp+PAGE],2
 je pitch_focus
 cmp word [bp+PAGE],3
 je create_chops
 mov word [bp+FOCUS],0
 jmp redraw
soft2:
 cmp word [bp+REC],0
 je wait_event
 cmp word [bp+PAGE],1
 je grid_chop
 cmp word [bp+PAGE],2
 je filter_page
 cmp word [bp+PAGE],3
 je back_chop
 mov word [bp+FOCUS],1
 jmp redraw
soft3:
 cmp word [bp+REC],0
 je wait_event
 cmp word [bp+PAGE],0
 je open_chop
 cmp word [bp+PAGE],1
 je confirm_create
 cmp word [bp+PAGE],2
 je legacy_page
 jmp wait_event
soft4:
 cmp word [bp+PAGE],0
 je tools_page
 mov word [bp+PAGE],0
 mov word [bp+FOCUS],0
 jmp redraw
tools_page:
 mov word [bp+PAGE],2
 jmp redraw
pitch_focus:
 mov word [bp+FOCUS],2
 jmp redraw
filter_page:
 mov word [bp+FOCUS],6
 jmp redraw
legacy_page:
 call text_mode
 call 0xb99a:0x0002
 mov [bp+EXITKEY],ax
 jmp leave_editor
sound_prev:
 mov al,[0xe40a]
 or al,al
 jz wait_event
 dec al
 jmp change_sound
sound_next:
 mov al,[0xe40a]
 inc al
 xor ah,ah
 cmp ax,[bp+NS]
 jae wait_event
change_sound:
 xor ah,ah
 mov word [bp+NMARK],0
 mov word [bp+PAGE],0
 jmp select_sound
step_key:
 cmp word [bp+INCR],1
 jne .fine
 mov ax,[bp+LEN]
 mov dx,[bp+LEN+2]
 mov cx,240
 call div32
 or dx,dx
 jnz .cap
 or ax,ax
 jnz .set
 inc ax
 jmp .set
.cap: mov ax,32767
.set: mov [bp+INCR],ax
 jmp redraw
.fine: mov word [bp+INCR],1
 jmp redraw
left_key:
 cmp word [bp+PAGE],1
 jne .start
 cmp word [bp+SEL],1
 jbe wait_event
 dec word [bp+SEL]
 mov word [bp+FOCUS],4
 jmp redraw
.start: mov word [bp+FOCUS],0
 jmp redraw
right_key:
 cmp word [bp+PAGE],1
 jne .end
 mov ax,[bp+SEL]
 inc ax
 cmp ax,[bp+NMARK]
 jae wait_event
 mov [bp+SEL],ax
 mov word [bp+FOCUS],4
 jmp redraw
.end: mov word [bp+FOCUS],1
 jmp redraw
enter_key:
 cmp word [bp+REC],0
 je wait_event
 cmp word [bp+PAGE],2
 ja wait_event
 call 0xcfc6:0x0d75
 or ax,ax
 jz .start
 call 0xcfc6:0x0d93
 jmp redraw
.start:
 cmp word [bp+PAGE],1
 jne .play

 call record_ptr
 mov si,[bp+SEL]
 cmp si,[bp+NMARK]
 jbe .region
 mov si,[bp+NMARK]
.region:
 shl si,2
 pushf
 cli
 mov ax,[ss:bp+si+MARK-4]
 mov dx,[ss:bp+si+MARK-2]
 mov [es:bx+0x14],ax
 mov [es:bx+0x16],dx
 mov ax,[ss:bp+si+MARK]
 mov dx,[ss:bp+si+MARK+2]
 sub ax,1
 sbb dx,0
 mov [es:bx+0x18],ax
 mov [es:bx+0x1a],dx
 popf
.play:
 push word [bp+SID]
 call 0xcfc6:0x0ce9
 add sp,2
 call record_ptr
 pushf
 cli
 mov ax,[bp+ST]
 mov dx,[bp+ST+2]
 mov [es:bx+0x14],ax
 mov [es:bx+0x16],dx
 mov ax,[bp+EN]
 mov dx,[bp+EN+2]
 mov [es:bx+0x18],ax
 mov [es:bx+0x1a],dx
 popf
 jmp redraw
plus:
 mov di,1
 jmp edit_delta
minus:
 mov di,-1
edit_delta:
 cmp word [bp+REC],0
 je wait_event
 cmp word [bp+PAGE],3
 jae wait_event
 mov ax,[0xd69a]
 or ax,ax
 jnz .ticks
 inc ax
.ticks:
 cmp ax,32767
 jbe .bound
 mov ax,32767
.bound:
 imul di
 mov di,ax
 mov bx,[bp+FOCUS]
 cmp bx,2
 je edit_pitch
 cmp bx,3
 je edit_parts
 cmp bx,5
 je edit_sensitivity
 cmp bx,6
 je edit_filter
 mov ax,di
 imul word [bp+INCR]
 cmp bx,4
 je edit_marker
 cmp bx,1
 je edit_end

 add ax,[bp+ST]
 adc dx,[bp+ST+2]
 test dx,0x8000
 jz .nonneg
 xor ax,ax
 xor dx,dx
.nonneg:
 cmp dx,[bp+EN+2]
 ja .max
 jb .save
 cmp ax,[bp+EN]
 jbe .save
.max: mov ax,[bp+EN]
 mov dx,[bp+EN+2]
.save: mov [bp+ST],ax
 mov [bp+ST+2],dx
 jmp commit_trim
edit_end:
 add ax,[bp+EN]
 adc dx,[bp+EN+2]
 test dx,0x8000
 jnz .min
 cmp dx,[bp+ST+2]
 jb .min
 ja .maxcheck
 cmp ax,[bp+ST]
 jae .maxcheck
.min: mov ax,[bp+ST]
 mov dx,[bp+ST+2]
.maxcheck:
 cmp dx,[bp+LEN+2]
 jb .save
 ja .max
 cmp ax,[bp+LEN]
 jb .save
.max: mov ax,[bp+LEN]
 mov dx,[bp+LEN+2]
 sub ax,1
 sbb dx,0
.save: mov [bp+EN],ax
 mov [bp+EN+2],dx
commit_trim:
 call record_ptr
 pushf
 cli
 mov ax,[bp+ST]
 mov dx,[bp+ST+2]
 mov [es:bx+0x14],ax
 mov [es:bx+0x16],dx
 mov ax,[bp+EN]
 mov dx,[bp+EN+2]
 mov [es:bx+0x18],ax
 mov [es:bx+0x1a],dx
 popf
 mov word [bp+NMARK],0
 jmp redraw
edit_pitch:
 mov ax,[bp+TUNE]
 add ax,di
 cmp ax,-120
 jge .hi
 mov ax,-120
.hi: cmp ax,120
 jle .save
 mov ax,120
.save:
 mov [bp+TUNE],ax
 push ax
 call record_ptr
 pop ax
 mov [es:bx+0x12],al
 jmp redraw
edit_filter:
 call filter_ptr
 jc redraw
 xor ax,ax
 mov al,[es:bx]
 add ax,di
 cmp ax,0
 jge .hi
 xor ax,ax
.hi: cmp ax,100
 jle .save
 mov ax,100
.save: mov [es:bx],al
 jmp redraw

filter_ptr:
 xor ax,ax
 mov al,[0xd6ad]
 cmp ax,35
 jb .scan
 cmp ax,98
 ja .scan
 call .check
 jnc .found
.scan:
 mov ax,35
.loop:
 call .check
 jnc .found
 inc ax
 cmp ax,98
 jbe .loop
 stc
 ret
.check:
 push ax
 mov cx,24
 mul cx
 les bx,[0xe5f9]
 add bx,ax
 add bx,0xfcf6
 mov al,[bp+SID]
 cmp [es:bx],al
 pop ax
 je .match
 stc
 ret
.match:
 clc
 ret
.found:
 add bx,14
 clc
 ret
open_chop:
 mov word [bp+PAGE],1
 cmp word [bp+NMARK],0
 jne .ready
 call make_grid
.ready: mov word [bp+FOCUS],4
 mov word [bp+SEL],1
 jmp redraw
grid_chop:
 call make_grid
 mov word [bp+FOCUS],3
 jmp redraw
edit_parts:
 mov ax,[bp+PARTS]
 add ax,di
 cmp ax,2
 jge .high
 mov ax,2
.high: cmp ax,16
 jle .set
 mov ax,16
.set: mov [bp+PARTS],ax
 call make_grid
 jmp redraw
edit_sensitivity:
 mov ax,[bp+SENS]
 add ax,di
 cmp ax,1
 jge .hi
 mov ax,1
.hi: cmp ax,127
 jle .set
 mov ax,127
.set: mov [bp+SENS],ax
 jmp auto_chop
edit_marker:
 cmp word [bp+NMARK],2
 jb wait_event
 mov bx,[bp+SEL]
 cmp bx,[bp+NMARK]
 jae wait_event
 mov bx,[bp+SEL]
 shl bx,2
 add bx,bp
 add ax,[ss:bx+MARK]
 adc dx,[ss:bx+MARK+2]

 mov si,[ss:bx+MARK-4]
 mov cx,[ss:bx+MARK-2]
 add si,1
 adc cx,0
 test dx,0x8000
 jnz .min
 cmp dx,cx
 jb .min
 ja .maxcheck
 cmp ax,si
 jae .maxcheck
.min: mov ax,si
 mov dx,cx
.maxcheck:
 mov si,[ss:bx+MARK+4]
 mov cx,[ss:bx+MARK+6]
 sub si,1
 sbb cx,0
 cmp dx,cx
 ja .max
 jb .save
 cmp ax,si
 jbe .save
.max: mov ax,si
 mov dx,cx
.save:
 mov [ss:bx+MARK],ax
 mov [ss:bx+MARK+2],dx
 jmp redraw
make_grid:
 pusha
 mov ax,[bp+EN]
 mov dx,[bp+EN+2]
 sub ax,[bp+ST]
 sbb dx,[bp+ST+2]
 add ax,1
 adc dx,0
 mov cx,[bp+PARTS]
 or dx,dx
 jnz .countok
 cmp ax,cx
 jae .countok
 mov cx,ax
.countok:
 mov [bp+NMARK],cx
 call div32
 mov [bp+TEMP],ax
 mov [bp+TEMP+2],dx
 mov [bp+REM],bx
 mov word [bp+ACC],0
 mov ax,[bp+ST]
 mov dx,[bp+ST+2]
 xor si,si
.loop:
 mov [ss:bp+si+MARK],ax
 mov [ss:bp+si+MARK+2],dx
 add ax,[bp+TEMP]
 adc dx,[bp+TEMP+2]
 mov bx,[bp+REM]
 add [bp+ACC],bx
 mov bx,[bp+NMARK]
 cmp [bp+ACC],bx
 jb .next
 sub [bp+ACC],bx
 add ax,1
 adc dx,0
.next: add si,4
 loop .loop
 mov ax,[bp+EN]
 mov dx,[bp+EN+2]
 add ax,1
 adc dx,0
 mov [ss:bp+si+MARK],ax
 mov [ss:bp+si+MARK+2],dx
 mov word [bp+SEL],1
 popa
 ret
auto_chop:
 mov word [bp+NMARK],1
 mov ax,[bp+ST]
 mov dx,[bp+ST+2]
 mov [bp+MARK],ax
 mov [bp+MARK+2],dx
 mov word [bp+PREV],0
 mov word [bp+LAST],0
 mov di,1
.column:
 mov si,di
 shl si,1
 mov al,[ss:bp+si+PEAKS]
 cbw
 neg ax
 mov cx,ax
 mov al,[ss:bp+si+PEAKS+1]
 cbw
 cmp ax,cx
 jge .peak
 mov ax,cx
.peak:
 mov cx,ax
 sub ax,[bp+PREV]
 mov [bp+PREV],cx
 cmp ax,[bp+SENS]
 jl .next
 mov ax,di
 sub ax,[bp+LAST]
 cmp ax,4
 jb .next
 mov ax,[bp+LEN]
 mov dx,[bp+LEN+2]
 mov cx,di
 call mul32
 mov cx,240
 call div32
 cmp dx,[bp+ST+2]
 jb .next
 ja .endcheck
 cmp ax,[bp+ST]
 jbe .next
.endcheck:
 cmp dx,[bp+EN+2]
 ja .next
 jb .append
 cmp ax,[bp+EN]
 ja .next
.append:
 mov bx,[bp+NMARK]
 shl bx,2
 add bx,bp
 cmp dx,[ss:bx+MARK-2]
 jb .next
 ja .ordered
 cmp ax,[ss:bx+MARK-4]
 jbe .next
.ordered:
 mov [ss:bx+MARK],ax
 mov [ss:bx+MARK+2],dx
 inc word [bp+NMARK]
 mov [bp+LAST],di
 cmp word [bp+NMARK],16
 jae .done
.next: inc di
 cmp di,239
 jb .column
.done:
 mov bx,[bp+NMARK]
 shl bx,2
 add bx,bp
 mov ax,[bp+EN]
 mov dx,[bp+EN+2]
 add ax,1
 adc dx,0
 mov [ss:bx+MARK],ax
 mov [ss:bx+MARK+2],dx
 mov word [bp+SEL],1
 mov word [bp+FOCUS],5
 jmp redraw
confirm_create:
 mov word [bp+PAGE],3
 jmp redraw
back_chop:
 mov word [bp+PAGE],1
 jmp redraw
create_chops:
 mov word [bp+CREATED],0
 mov word [bp+ERR],0
 call 0xd0c0:0x084d
 cmp ax,[bp+NMARK]
 jae .slots
 mov word [bp+ERR],-3
 jmp .done
.slots:
 mov word [bp+EXPORTIDX],0
 mov word [bp+SERIAL],1
.slice:
 call record_ptr
 xor si,si
.name:
 mov al,[es:bx+si]
 mov [ss:bp+si+NAME],al
 inc si
 cmp si,10
 jb .name
 mov byte [bp+NAME+10],'_'
 mov byte [bp+NAME+11],'C'
 mov byte [bp+NAME+16],0
.unique:
 mov ax,[bp+SERIAL]
 mov si,15
 mov cx,10
.digit:
 xor dx,dx
 div cx
 add dl,'0'
 mov [ss:bp+si+NAME],dl
 dec si
 cmp si,12
 jae .digit
 push ss
 lea ax,[bp+NAME]
 push ax
 call 0xd0c0:0x0d17
 add sp,4
 or ax,ax
 js .allocate
 inc word [bp+SERIAL]
 cmp word [bp+SERIAL],9999
 jbe .unique
 mov word [bp+ERR],-1
 jmp .done
.allocate:
 mov si,[bp+EXPORTIDX]
 shl si,2
 mov ax,[ss:bp+si+MARK+4]
 mov dx,[ss:bp+si+MARK+6]
 sub ax,[ss:bp+si+MARK]
 sbb dx,[ss:bp+si+MARK+2]
 mov [bp+COPYLEN],ax
 mov [bp+COPYLEN+2],dx
 push word [bp+STEREO]
 push dx
 push ax
 push ss
 lea ax,[bp+NAME]
 push ax
 call 0xd0c0:0x0611
 add sp,10
 or ax,ax
 jns .allocated
 mov [bp+ERR],ax
 jmp .done
.allocated:
 mov [bp+NEWID],ax
 mov cx,36
 mul cx
 mov bx,ax
 add bx,0x4800
 mov ax,0xa2ae
 mov es,ax
 mov ax,[es:bx+0x20]
 mov dx,[es:bx+0x22]
 mov [bp+DEST],ax
 mov [bp+DEST+2],dx
 mov ax,[bp+TUNE]
 mov [es:bx+0x12],al

 call record_ptr
 mov ax,[es:bx+0x20]
 mov dx,[es:bx+0x22]
 mov [bp+BASE],ax
 mov [bp+BASE+2],dx
 mov si,[bp+EXPORTIDX]
 shl si,2
 add ax,[ss:bp+si+MARK]
 adc dx,[ss:bp+si+MARK+2]
 mov [bp+SRC],ax
 mov [bp+SRC+2],dx
 call copy_audio
 cmp word [bp+STEREO],0
 je .copied
 mov ax,[bp+LEN]
 add [bp+SRC],ax
 mov ax,[bp+LEN+2]
 adc [bp+SRC+2],ax
 mov ax,[bp+COPYLEN]
 add [bp+DEST],ax
 mov ax,[bp+COPYLEN+2]
 adc [bp+DEST+2],ax
 call copy_audio
.copied:
 inc word [bp+CREATED]
 inc word [bp+EXPORTIDX]
 inc word [bp+SERIAL]
 mov ax,[bp+EXPORTIDX]
 cmp ax,[bp+NMARK]
 jb .slice
.done:
 call 0xd0c0:0x086f
 push 0
 push ss
 lea ax,[bp+NAMES]
 push ax
 push ss
 lea ax,[bp+IDS]
 push ax
 call 0xb99a:0x27f2
 add sp,10
 mov [bp+NS],ax
 xor si,si
.find_original:
 cmp si,[bp+NS]
 jae .list_done
 mov al,[ss:bp+si+IDS]
 xor ah,ah
 cmp ax,[bp+SID]
 je .index
 inc si
 jmp .find_original
.index:
 mov ax,si
 mov [0xe40a],al
.list_done:
 call graphics
 mov word [bp+PAGE],4
 jmp redraw
copy_audio:
 push word [bp+COPYLEN+2]
 push word [bp+COPYLEN]
 push word [bp+DEST+2]
 push word [bp+DEST]
 push word [bp+SRC+2]
 push word [bp+SRC]
 call 0xd0c0:0x0e50
 add sp,12
 ret

record_ptr:
 mov ax,0xa2ae
 mov es,ax
 mov bx,[bp+REC]
 ret
load_record:
 call record_ptr
 mov ax,[es:bx+0x1c]
 mov dx,[es:bx+0x1e]
 mov [bp+LEN],ax
 mov [bp+LEN+2],dx
 mov ax,[es:bx+0x20]
 mov dx,[es:bx+0x22]
 mov [bp+BASE],ax
 mov [bp+BASE+2],dx
 mov ax,[es:bx+0x14]
 mov dx,[es:bx+0x16]
 mov [bp+ST],ax
 mov [bp+ST+2],dx
 mov ax,[es:bx+0x18]
 mov dx,[es:bx+0x1a]

 mov [bp+EN],ax
 mov [bp+EN+2],dx
 mov al,[es:bx+0x12]
 cbw
 mov [bp+TUNE],ax
 mov al,[es:bx+0x13]
 xor ah,ah
 mov [bp+STEREO],ax
 ret

div32:
 push si
 mov bx,ax
 mov ax,dx
 xor dx,dx
 div cx
 mov si,ax
 mov ax,bx
 div cx
 mov bx,dx
 mov dx,si
 pop si
 ret

mul32:
 push si
 mov si,dx
 mul cx
 mov bx,ax
 push dx
 mov ax,si
 mul cx
 pop dx
 add dx,ax
 mov ax,bx
 pop si
 ret

scan_wave:
 pusha
 mov ax,[bp+LEN]
 mov dx,[bp+LEN+2]
 or ax,dx
 jz .done
 mov ax,[bp+LEN]
 mov cx,240
 call div32
 mov [bp+STEP],ax
 mov [bp+STEP+2],dx
 mov [bp+REM],bx
 mov word [bp+ACC],0
 mov word [bp+POS],0
 mov word [bp+POS+2],0
 mov word [bp+COL],0
.column:
 mov ax,[bp+STEP]
 mov dx,[bp+STEP+2]
 mov bx,[bp+REM]
 add [bp+ACC],bx
 cmp word [bp+ACC],240
 jb .count
 sub word [bp+ACC],240
 add ax,1
 adc dx,0
.count:
 mov [bp+TEMP],ax
 mov [bp+TEMP+2],dx
 mov word [bp+MIN],127
 mov word [bp+MAX],-128
 mov word [bp+CHAN],0
.channel:
 mov ax,[bp+TEMP]
 mov dx,[bp+TEMP+2]
 or ax,dx
 jnz .nonzero
 mov ax,1
.nonzero:
 mov [bp+LEFT],ax
 mov [bp+LEFT+2],dx
 mov ax,[bp+BASE]
 mov dx,[bp+BASE+2]
 add ax,[bp+POS]
 adc dx,[bp+POS+2]
 cmp word [bp+CHAN],0
 je .src
 add ax,[bp+LEN]
 adc dx,[bp+LEN+2]
.src:
 mov [bp+SRC],ax
 mov [bp+SRC+2],dx
.chunk:
 mov cx,800
 cmp word [bp+LEFT+2],0
 jne .dma
 cmp [bp+LEFT],cx
 jae .dma
 mov cx,[bp+LEFT]
.dma:
 mov [bp+CNT],cx
 push 1
 push 0
 push cx
 push word [bp+SRC+2]
 push word [bp+SRC]
 push ds
 push DMA
 call 0xcf92:0x000c
 add sp,14
 mov si,DMA
 mov cx,[bp+CNT]
.scan:
 mov al,[si+1]
 cbw
 cmp ax,[bp+MIN]
 jge .minok
 mov [bp+MIN],ax
.minok: cmp ax,[bp+MAX]
 jle .maxok
 mov [bp+MAX],ax
.maxok:
 add si,2
 loop .scan
 mov ax,[bp+CNT]
 add [bp+SRC],ax
 adc word [bp+SRC+2],0
 sub [bp+LEFT],ax
 sbb word [bp+LEFT+2],0
 mov ax,[bp+LEFT]
 or ax,[bp+LEFT+2]
 jnz .chunk
 mov ax,[bp+CHAN]
 cmp ax,[bp+STEREO]
 jae .store
 inc word [bp+CHAN]
 jmp .channel
.store:
 mov si,[bp+COL]
 shl si,1
 mov ax,[bp+MIN]
 mov [ss:bp+si+PEAKS],al
 mov ax,[bp+MAX]
 mov [ss:bp+si+PEAKS+1],al
 mov ax,[bp+TEMP]
 add [bp+POS],ax
 mov ax,[bp+TEMP+2]
 adc [bp+POS+2],ax
 inc word [bp+COL]
 cmp word [bp+COL],240
 jb .column
.done: popa
 ret

graphics:
 mov ax,0x0032
 call lcd_write
 mov ax,0x0107
 call lcd_write
 mov ax,0x021d
 call lcd_write
 mov ax,0x033f
 call lcd_write
 mov ax,0x0800
 call lcd_write
 mov ax,0x0900
 call lcd_write
 ret
text_mode:
 mov ax,0x003c
 call lcd_write
 mov ax,0x0175
 call lcd_write
 mov ax,0x0227
 call lcd_write
 mov ax,0x033f
 call lcd_write
 mov ax,0x0407
 call lcd_write
 mov ax,0x0800
 call lcd_write
 mov ax,0x0900
 call lcd_write
 call 0xb1b1:0x0002
 ret
leave_editor:
 call text_mode
 call 0xd0c0:0x086f
 pop es
 popa
 mov ax,[bp+EXITKEY]
 mov sp,bp
 pop bp
 retf
lcd_write:
 push ax
.busy: in al,0xe2
 test al,0x80
 jnz .busy
 pop ax
 push ax
 mov al,ah
 out 0xe2,al
 nop
 nop
 nop
 nop
 pop ax
 out 0xe0,al
 nop
 nop
 ret

pixel:
 pusha
 cmp bx,240
 jae .done
 cmp dx,64
 jae .done
 mov si,bx
 and bx,7
 mov cx,bx
 mov bl,1
 shl bl,cl
 shr si,3
 mov ax,dx
 mov cx,30
 mul cx
 add si,ax
 or [ss:bp+si+FB],bl
.done: popa
 ret

text:
 pusha
.next:
 mov al,[cs:si]
 inc si
 or al,al
 jz .done
 call character
 add bx,6
 cmp bx,234
 jbe .next
.done: popa
 ret
character:
 pusha
 and ax,255
 cmp ax,32
 jb .done
 cmp ax,126
 ja .done
 sub ax,32
 mov cx,7
 push dx
 mul cx
 pop dx
 mov si,ax
 mov di,7
.row:
 mov al,[cs:si+font]
 inc si
 mov cx,5
 push bx
.bit:
 test al,16
 jz .skip
 call pixel
.skip: shl al,1
 inc bx
 loop .bit
 pop bx
 inc dx
 dec di
 jnz .row
.done: popa
 ret

number:
 pusha
 push bx
 lea si,[bp+NUM+14]
 mov byte [ss:si],0
 mov cx,10
.digit:
 call div32
 add bl,'0'
 dec si
 mov [ss:si],bl
 mov bx,ax
 or bx,dx
 jnz .digit
 pop bx
 mov dx,di
.print:
 mov al,[ss:si]
 inc si
 or al,al
 jz .done
 call character
 add bx,6
 jmp .print
.done: popa
 ret

draw:
 pusha
 push es
 push ss
 pop es
 lea di,[bp+FB]
 xor ax,ax
 mov cx,960
 rep stosw
 cmp word [bp+REC],0
 jne .sound
 mov si,msg_empty
 xor bx,bx
 xor dx,dx
 call text
 jmp .flush
.sound:
 call record_ptr
 mov si,bx
 xor bx,bx
 xor dx,dx
 mov cx,16
.name:
 mov al,[es:si]
 inc si
 call character
 add bx,6
 loop .name

 xor di,di
.wave:
 mov si,di
 shl si,1
 mov al,[ss:bp+si+PEAKS+1]
 cbw
 sar ax,3
 mov dx,25
 sub dx,ax
 mov al,[ss:bp+si+PEAKS]
 cbw
 sar ax,3
 mov cx,25
 sub cx,ax
 mov bx,di
.vertical:
 call pixel
 inc dx
 cmp dx,cx
 jle .vertical
 inc di
 cmp di,240
 jb .wave
 mov ax,[bp+ST]
 mov dx,[bp+ST+2]
 call draw_marker
 mov ax,[bp+EN]
 mov dx,[bp+EN+2]
 call draw_marker
 cmp word [bp+PAGE],1
 je .chop
 cmp word [bp+PAGE],3
 je .confirm
 cmp word [bp+PAGE],4
 je .result

 xor bx,bx
 mov dx,42
 mov si,msg_start
 call text
 mov ax,[bp+ST]
 mov dx,[bp+ST+2]
 mov bx,12
 mov di,42
 call number
 mov bx,120
 mov dx,42
 mov si,msg_end
 call text
 mov ax,[bp+EN]
 mov dx,[bp+EN+2]
 mov bx,132
 call number
 mov bx,0
 mov dx,50
 mov si,msg_pitch
 call text
 mov ax,[bp+TUNE]
 test ax,ax
 jns .pitch_num
 neg ax
 push ax
 mov ax,'-'
 mov bx,36
 call character
 pop ax
.pitch_num:
 xor dx,dx
 mov cx,10
 div cx
 mov si,dx
 xor dx,dx
 mov bx,42
 mov di,50
 call number
 mov bx,48
 cmp ax,10
 jb .decimal
 mov bx,54
.decimal:
 mov dx,50
 mov ax,'.'
 call character
 add bx,6
 mov ax,si
 add al,'0'
 call character
 mov bx,96
 mov dx,50
 mov si,msg_filter
 call text
 call filter_ptr
 jc .unassigned
 push ax
 xor ax,ax
 mov al,[es:bx]
 xor dx,dx
 mov bx,138
 mov di,50
 call number
 mov bx,168
 mov dx,50
 mov si,msg_note
 call text
 pop ax
 xor dx,dx
 mov bx,204
 call number
 jmp .filter_done
.unassigned:
 mov bx,138
 mov dx,50
 mov si,msg_unassigned
 call text
.filter_done:
 mov si,msg_keys
 cmp word [bp+PAGE],2
 jne .keys
 mov si,msg_tools
 jmp .keys
.chop:
 mov di,1
.markers:
 cmp di,[bp+NMARK]
 jae .choptext
 mov si,di
 shl si,2
 mov ax,[ss:bp+si+MARK]
 mov dx,[ss:bp+si+MARK+2]
 call draw_marker
 inc di
 jmp .markers
.choptext:
 xor bx,bx
 mov dx,42
 mov si,msg_chop
 call text
 mov bx,42
 mov di,42
 mov ax,[bp+NMARK]
 xor dx,dx
 call number
 mov bx,72
 mov dx,42
 mov si,msg_sens
 call text
 mov ax,[bp+SENS]
 xor dx,dx
 mov bx,108
 call number
 mov bx,144
 mov dx,42
 mov si,msg_sel
 call text
 mov ax,[bp+SEL]
 xor dx,dx
 mov bx,180
 call number
 xor bx,bx
 mov dx,50
 mov si,msg_move
 cmp word [bp+FOCUS],3
 jne .sensfocus
 mov si,msg_count
.sensfocus:
 cmp word [bp+FOCUS],5
 jne .msg
 mov si,msg_threshold
.msg:
 call text
 mov si,msg_chopkeys
 jmp .keys
.confirm:
 xor bx,bx
 mov dx,42
 mov si,msg_confirm
 call text
 mov dx,50
 mov si,msg_original
 call text
 mov si,msg_confirmkeys
 jmp .keys
.result:
 xor bx,bx
 mov dx,42
 mov si,msg_created
 call text
 mov ax,[bp+CREATED]
 xor dx,dx
 mov bx,90
 mov di,42
 call number
 mov bx,0
 mov dx,50
 mov si,msg_complete
 cmp word [bp+ERR],0
 je .resulttext
 mov si,msg_failed
.resulttext:
 call text
 mov si,msg_back
.keys:
 xor bx,bx
 mov dx,57
 call text

 mov bx,126
 xor dx,dx
 mov si,msg_fstart
 cmp word [bp+FOCUS],0
 je .focus
 mov si,msg_fend
 cmp word [bp+FOCUS],1
 je .focus
 mov si,msg_fpitch
 cmp word [bp+FOCUS],2
 je .focus
 mov si,msg_ffilter
 cmp word [bp+FOCUS],6
 je .focus
 mov si,msg_fchop
.focus:
 call text
 mov ax,[bp+INCR]
 xor dx,dx
 mov bx,198
 xor di,di
 call number
.flush:
 mov ax,0x0a00
 call lcd_write
 mov ax,0x0b00
 call lcd_write
 lea si,[bp+FB]
 mov cx,1920
.byte:
 mov al,[ss:si]
 mov ah,0x0c
 call lcd_write
 inc si
 loop .byte
 pop es
 popa
 ret
draw_marker:
 pusha
 mov cx,240
 call mul32

 push word [bp+LEN+2]
 push word [bp+LEN]
 push dx
 push ax
 call 0xf800:0x20fa
 cmp ax,239
 jbe .x
 mov ax,239
.x: mov bx,ax
 mov dx,9
.line: call pixel
 inc dx
 cmp dx,41
 jb .line
 popa
 ret

msg_empty db 'NO SOUND - LOAD OR SAMPLE FIRST',0
msg_start db 'S:',0
msg_end db 'E:',0
msg_pitch db 'PITCH:',0
msg_filter db 'FILTER:',0
msg_note db 'NOTE:',0
msg_unassigned db '-- NO PAD',0
msg_keys db 'START     END       CHOP      TOOLS',0
msg_tools db 'PITCH     FILTER    LEGACY    BACK',0
msg_chop db 'SLICES:',0
msg_sens db 'SENS:',0
msg_sel db 'MARK:',0
msg_move db 'WHEEL: MARKER   ARROWS: SELECT',0
msg_count db 'WHEEL: SLICE COUNT 2-16',0
msg_threshold db 'WHEEL: THRESHOLD    ENTER: PLAY',0
msg_chopkeys db 'AUTO      GRID      CREATE    BACK',0
msg_confirm db 'CREATE SOUNDS FROM THESE REGIONS?',0
msg_original db 'ORIGINAL SOUND IS PRESERVED',0
msg_confirmkeys db 'CREATE    CANCEL              BACK',0
msg_created db 'SOUNDS CREATED:',0
msg_complete db 'DONE - SOUNDS AVAILABLE IN SOUND LIST',0
msg_failed db 'STOPPED: NAME, SLOT OR MEMORY LIMIT',0
msg_back db '                              BACK',0
msg_fstart db 'START',0
msg_fend db 'END',0
msg_fpitch db 'PITCH',0
msg_ffilter db 'FILTER',0
msg_fchop db 'CHOP',0
font:
 incbin 'font.bin'
