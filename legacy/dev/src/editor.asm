bits 16
cpu 186
org 0
section .primary start=0
%define TSCORES -6944
%define TCAND -6946
%define TTHRESH -6948
%define TFIRST -6952
%define CACHEHAND -6868
%define WAVEPENDING -6862
%define WAVEQUANT -6864
%define FASTPAD -6866
%define WAVEMETA -7900
%define SLTUNES -6850
%define SLVALID -6852
%define CHOPST -6856
%define CHOPEN -6860
%define LOADINGTICK -6830
%define FXMODE -6826
%define FXINDEX -6828
%define SATLUT -12000
%define SATDRIVE -6820
%define SATMIX -6822
%define SATOUT -6824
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
%define LEVEL -108
%define BUSY -110
%define NAME -128
%define NUM -144
%define PEAKS -624
%define MARK -692
%define NAMES -1212
%define IDS -1340
%define FB -3260
%define LISTIDX -3262
%define LISTBACK -3264
%define TYPE -3266
%define TEMPO -3268
%define DIVISION -3270
%define CHOPERR -3272
%define ASSIGN -3274
%define BANK -3276
%define FIRSTID -3278
%define PADNOTES -3294
%define TARGETPGM -3298
%define PADMODE -3300
%define ZOOM -3302
%define VIEWSTART -3306
%define VIEWLEN -3310
%define FREEWORDS -3314
%define DELETEID -3316
%define NEWIDS -3332
%define FINDSTART -3336
%define FINDEND -3340
%define FINDPOS -3344
%define FOUNDPOS -3348
%define FINDCHAN -3350
%define NUMVALUE -3354
%define NUMCOUNT -3356
%define NUMSIGN -5474
%define SPRIOR -5476
%define LUIROW -5478
%define PMIX -6802
%define POUTPUT -6804
%define PATTACK -6806
%define PRELEASE -6808
%define PDRY -6810
%define PATTCOEF -6812
%define PRELCOEF -6814
%define PMIXCOEF -6816
%define POUTCOEF -6818
%define SPERCENT -6800
%define LCDPREV -5278
%define LCDVALID -5280
%define TRIMFOCUS -5282
%define DESTPGM -5284
%define OVERWRITE -5286
%define OCCUPIED -5288
%define NEWPGM -5290
%define MINGAP -5292
%define GAPFRAMES -5296
%define PTYPE -5298
%define PVAL -5300
%define PAUX -5302
%define POUT -5304
%define PAB -5306
%define PFRAMES -5310
%define PDONE -5314
%define PINBASE -5318
%define POUTBASE -5322
%define PSTATE_L -5324
%define PSTATE_R -5326
%define PENV -5328
%define PCOEF -5330
%define PCOUNT -5332
%define PTEMP -5336
%define PGAIN -5338
%define PDIRTY -5340
%define PBUSY -5342
%define LSTATE -5434
%define LALLOC -5436
%define LSID -5438
%define LDRY -5440
%define LAUTOPLAY -5442
%define TOOLSPARENT -5444
%define SOUNDSPARENT -5446
%define LPOS -5450
%define LRAW -5454
%define LEND -5456
%define LPROC -5458
%define PCOMMIT -5460
%define PEDIT -5462
%define PRATIO -5464
%define PADNOTE -5466
%define PENDINGPAD -5468
%define PADAUTOPLAY -5470
%define FILTERPARENT -5472
%define PCANCEL -5344
%define PFILTER -5346
%define PNORMPEAK -5348
%define PNORMTARGET -5350
%define PFRACL -5430
%define PFRACR -5432
%define PLBUF -6000
%define PRBUF -6512
%define STACKSIZE 8192
%define DMA 0xe75e
%define RAW16 -7940
%define WBUFCOUNT -6870
%define WBUFPTR -6872
%define WENDREAD -6876
%define WAVEPREVIEW -6878

push si
xor si,si
jmp entry
times 8-($-$$) db 0
push si
mov si,1
jmp entry
times 16-($-$$) db 0
jmp fifo_read_hook
times 24-($-$$) db 0
call invert_rect
retf
times 32-($-$$) db 0
jmp 0xb99a:2
times 40-($-$$) db 0
call saturator_mix
retf
times 48-($-$$) db 0
call process_read
retf
call process_write
retf
call process_poll
retf
call draw
retf
call process_allocate
retf
call process_refresh
retf
call mul32
retf
call div32
retf
call load_record
retf
call normalize_scan
retf
call stop_preview
retf
call live_chunk
retf
call scan_wave_raw
retf
call load_record
call full_view
retf
entry:
 push bp
 mov bp,sp
 sub sp,STACKSIZE
 pusha
 push es
 cld

 push ss
 pop es
 lea di,[bp-STACKSIZE]
 xor ax,ax
 mov cx,STACKSIZE/2
 rep stosw
 mov [bp+FXMODE],si
 mov word [bp+POUT],-1
 xor ax,ax
 mov al,[0xd6ad]
 mov [bp+PADNOTE],ax
 mov word [bp+PTYPE],1
 call process_defaults
 mov word [bp+PARTS],8
 mov word [bp+SENS],20
 mov word [bp+MINGAP],30
 mov word [bp+TYPE],2
 mov word [bp+TEMPO],120
 mov word [bp+DIVISION],2
 mov word [bp+INCR],1
 push 1
 call 0xd6d4:0x003f
 add sp,2
 mov byte [0xd7ca],6
 call 0xb060:0x000d

 call effects_entry_mode
 call 0xf080:0x790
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
 cmp ax,0
 jg .have_sounds
 mov word [bp+NS],0
 jmp no_sound
.have_sounds:
 xor ax,ax
 mov al,[0xe40a]
 cmp ax,[bp+NS]
 jb select_sound
 xor ax,ax
select_sound:
 cmp ax,[bp+NS]
 jae wait_event
 mov word [bp+SLVALID],0
 mov word [bp+POUT],-1
 mov word [bp+PAB],0
 mov word [bp+PDIRTY],1
 mov [0xe40a],ax
 mov bx,ax
 add bx,bp
 mov al,[ss:bx+IDS]
 xor ah,ah
 cmp ax,128
 jae wait_event
 mov [bp+SID],ax
 call selected_sound_defaults
 mov cx,36
 mul cx
 add ax,0x4800
 mov [bp+REC],ax
 call load_record
 call 0xf080:0x7a0
 call full_view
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

 cmp word [bp+FXMODE],0
 jne redraw
 cmp word [bp+FASTPAD],0
 jne .same_screen
 call graphics
.same_screen:
 mov word [bp+FASTPAD],0
 call 0xf080:0x590
 jnc .cached
 call 0xf080:0x160
 mov word [bp+BUSY],1
 call draw
 call scan_wave
 jmp .ready
.cached:
 mov word [bp+WAVEPREVIEW],0
 mov word [bp+BUSY],0
 mov word [bp+WAVEPENDING],0
.ready:
 call ensure_selected_bpm
 cmp word [bp+PADAUTOPLAY],0
 je redraw
 mov word [bp+PADAUTOPLAY],0
 jmp process_live_play
no_sound:
 mov word [bp+BUSY],0
 mov word [bp+WAVEPENDING],0
 mov word [bp+REC],0
 mov word [bp+LEN],0
 mov word [bp+LEN+2],0
 call graphics
redraw:
 mov word [bp+PCOMMIT],0
 call draw
wait_event:
 call process_wait
 cmp word [bp+PAGE],3
 jne .bankready
 push ax
 xor ax,ax
 mov al,[0xd6a2]
 cmp ax,[bp+BANK]
 je .samebank
 mov [bp+BANK],ax
 mov word [bp+OVERWRITE],0
 call draw
.samebank:
 pop ax
.bankready:
 cmp al,13
 je enter_key
 cmp al,'0'
 jb .not_number
 cmp al,'9'
 jbe numeric_key
.not_number:
 cmp word [bp+NUMCOUNT],0
 je .dispatch
 cmp word [bp+PAGE],10
 jne .pitch_sign
 cmp word [bp+PTYPE],5
 jne .dispatch
 cmp word [bp+PAUX],0
 je .sign
.pitch_sign:
 cmp word [bp+FOCUS],2
 jne .dispatch
 cmp word [bp+PAGE],2
 jbe .sign
 cmp word [bp+PAGE],16
 je .sign
 cmp word [bp+PAGE],13
 jne .dispatch
.sign:
 cmp al,'+'
 je numeric_positive
 cmp al,'-'
 je numeric_negative
.dispatch:
 cmp word [bp+PAGE],9
 je process_navigation
 cmp word [bp+PAGE],10
 je process_navigation
process_navigation_done:

 cmp al,0
 je .keep_number
 cmp al,'h'
 je .keep_number
 cmp al,'D'
 je .keep_number
 cmp al,'N'
 je .keep_number
 mov word [bp+NUMCOUNT],0
.keep_number:

 cmp al,'h'
 je wait_event
 cmp al,'H'
 je zoom_key
 cmp al,0x78
 je soft1
 cmp al,0x79
 je soft2
 cmp al,0x7a
 je soft3
 cmp al,0x75
 je soft4
 cmp al,0x1c
 je plus
 cmp al,0x1d
 je minus
 cmp al,'+'
 je button_plus
 cmp al,'-'
 je button_minus
 cmp al,'<'
 je left_key
 cmp al,'>'
 je right_key
 cmp al,'.'
 je step_key
 cmp al,0x0d
 je enter_key
 cmp al,'0'
 je remove_marker

 cmp al,'D'
 je pad_sound
 cmp al,'N'
 je wait_event
 cmp al,'^'
 je cursor_up
 cmp al,'!'
 je cursor_down

 or al,al
 jz wait_event
 cmp al,'0'
 jb .global
 cmp al,'9'
 jbe wait_event
.global:
 cmp al,'A'
 jb wait_event
 cmp al,'O'
 ja wait_event

 mov [bp+EXITKEY],ax
 jmp leave_editor
soft1:
 cmp word [bp+PAGE],16
 je trim_start
 cmp word [bp+ZOOM],0
 jne trim_start
 cmp word [bp+PAGE],14
 je bpm_mode
 cmp word [bp+PAGE],15
 je lazy_back
 cmp word [bp+PAGE],0
 je play_key
 cmp word [bp+PAGE],13
 je trim_start
 cmp word [bp+PAGE],9
 je process_live_toggle
 cmp word [bp+PAGE],10
 je process_live_toggle
 cmp word [bp+PAGE],12
 je trim_page
 cmp word [bp+PAGE],8
 je review_back
 cmp word [bp+PAGE],7
 je delete_sound
 cmp word [bp+PAGE],5
 je list_edit
 cmp word [bp+PAGE],4
 je result_list
 cmp word [bp+PAGE],6
 je wait_event
 cmp word [bp+REC],0
 je wait_event
 cmp word [bp+PAGE],1
 je choose_type
 cmp word [bp+PAGE],2
 je pitch_focus
 cmp word [bp+PAGE],3
 je assign_chops
 mov word [bp+FOCUS],0
 cmp word [bp+ZOOM],0
 jne refresh_zoom
 jmp redraw
soft2:
 cmp word [bp+PAGE],16
 je trim_end
 cmp word [bp+ZOOM],0
 jne trim_end
 cmp word [bp+PAGE],14
 je lazy_mode
 cmp word [bp+PAGE],15
 je lazy_play
 cmp word [bp+PAGE],0
 je choose_type
 cmp word [bp+PAGE],13
 je trim_end
 cmp word [bp+PAGE],9
 je wait_event
 cmp word [bp+PAGE],10
 je process_sync
 cmp word [bp+PAGE],12
 je open_list
 cmp word [bp+PAGE],8
 je review_edit
 cmp word [bp+PAGE],5
 je confirm_delete
 cmp word [bp+PAGE],6
 je wait_event
 cmp word [bp+REC],0
 je wait_event
 cmp word [bp+PAGE],1
 je chop_edit_or_split
 cmp word [bp+PAGE],2
 je native_filter_page
 cmp word [bp+PAGE],3
 je find_free_program
 cmp word [bp+PAGE],0
 jne wait_event
 mov word [bp+FOCUS],1
 cmp word [bp+ZOOM],0
 jne refresh_zoom
 jmp redraw
soft3:
 cmp word [bp+PAGE],16
 je play_key
 cmp word [bp+ZOOM],0
 jne play_key
 cmp word [bp+PAGE],15
 je lazy_pad
 cmp word [bp+PAGE],0
 je edit_menu
 cmp word [bp+PAGE],13
 je copy_zone_options
 cmp word [bp+PAGE],9
 je wait_event
 cmp word [bp+PAGE],10
 je process_create
 cmp word [bp+PAGE],12
 je resample_entry
 cmp word [bp+PAGE],8
 je play_key
 cmp word [bp+PAGE],5
 je list_rename
 cmp word [bp+PAGE],6
 je wait_event
 cmp word [bp+REC],0
 je wait_event
 cmp word [bp+PAGE],0
 je main_action
 cmp word [bp+PAGE],1
 je confirm_create
 cmp word [bp+PAGE],2
 je level_focus
 jmp wait_event
soft4:
 cmp word [bp+PAGE],16
 je slice_back
 cmp word [bp+PAGE],2
 je tools_back
 cmp word [bp+PAGE],5
 je sounds_back
 cmp word [bp+PAGE],1
 je choose_type
 cmp word [bp+ZOOM],0
 jne close_zoom
 cmp word [bp+PAGE],14
 je choose_type
 cmp word [bp+PAGE],15
 je open_review
 cmp word [bp+PAGE],0
 je open_list
 cmp word [bp+PAGE],13
 je open_list
 cmp word [bp+PAGE],9
 je process_back
 cmp word [bp+PAGE],10
 je process_options_back
 cmp word [bp+PAGE],12
 je process_back
 cmp word [bp+PAGE],8
 je review_assign
 cmp word [bp+PAGE],7
 je cancel_delete
 cmp word [bp+ZOOM],0
 jne close_zoom
 cmp word [bp+PAGE],6
 je process_back
 cmp word [bp+PAGE],3
 je back_chop
 cmp word [bp+PAGE],0
 je main_four
 mov word [bp+PAGE],0
 mov word [bp+FOCUS],0
 jmp redraw
tools_page:
 mov ax,[bp+PAGE]
 mov [bp+TOOLSPARENT],ax
 mov word [bp+PAGE],2
 mov word [bp+FOCUS],2
 jmp redraw
main_four:
 cmp word [bp+PADMODE],0
 jne open_list
 cmp word [bp+NS],1
 jne open_list
 cmp word [bp+CREATED],0
 jne open_list
 jmp play_key
open_list:
 mov ax,[bp+PAGE]
 mov [bp+SOUNDSPARENT],ax
 mov ax,[0xe40a]
 mov [bp+LISTIDX],ax
 mov word [bp+PAGE],5
 jmp redraw
result_list:
 mov word [bp+SOUNDSPARENT],4
 mov ax,[0xe40a]
 cmp word [bp+CREATED],0
 je .open
 xor si,si
.find:
 mov al,[ss:bp+si+IDS]
 xor ah,ah
 cmp ax,[bp+FIRSTID]
 je .found
 inc si
 cmp si,[bp+NS]
 jb .find
 mov si,[0xe40a]
.found:
 mov ax,si
.open:
 mov [bp+LISTIDX],ax
 mov word [bp+PAGE],5
 jmp redraw
list_edit:
 cmp word [bp+NS],0
 je wait_event
 mov ax,[bp+LISTIDX]
 jmp change_sound
confirm_delete:
 cmp word [bp+NS],0
 je wait_event
 call stop_preview
 mov si,[bp+LISTIDX]
 xor ax,ax
 mov al,[ss:bp+si+IDS]
 mov [bp+DELETEID],ax
 mov word [bp+PAGE],7
 jmp redraw
cancel_delete:
 mov word [bp+PAGE],5
 jmp redraw
delete_sound:
 call 0xf080:0x598
 call stop_preview
 push 1
 push 0
 push word [bp+DELETEID]
 call 0xd0c0:0x0b19
 add sp,6
 or ax,ax
 js cancel_delete
 mov si,[bp+DELETEID]
 shl si,1
 mov word [ss:bp+si+SPERCENT],0
 push 0
 push ss
 lea ax,[bp+NAMES]
 push ax
 push ss
 lea ax,[bp+IDS]
 push ax
 call 0xb99a:0x27f2
 add sp,10
 cmp ax,0
 jg .notempty
 mov word [bp+NS],0
 mov word [bp+LISTIDX],0
 mov word [0xe40a],0
 mov word [bp+NMARK],0
 mov word [bp+ZOOM],0
 mov word [bp+PAGE],5
 jmp no_sound
.notempty:
 mov [bp+NS],ax
 mov ax,[bp+LISTIDX]
 cmp ax,[bp+NS]
 jb .select
 mov ax,[bp+NS]
 dec ax
.select:
 mov [bp+LISTIDX],ax
 mov word [bp+LISTBACK],5
 jmp change_sound
list_rename:
 cmp word [bp+NS],0
 je wait_event
 call stop_preview
 mov si,[bp+LISTIDX]
 xor ax,ax
 mov al,[ss:bp+si+IDS]
 push ax
 xor ax,ax
 int 0x43
 push word [bp+LISTIDX]
 call 0xb99a:0x2d4d
 add sp,2
 or ax,ax
 jz .back
 cmp ax,0x75
 je .back
 mov [bp+EXITKEY],ax
 pop ax
 jmp leave_editor
.back:
 pop ax
 call 0xf080:0x300
 call graphics
 jmp redraw
list_prev:
 cmp word [bp+LISTIDX],0
 je wait_event
 dec word [bp+LISTIDX]
 jmp redraw
list_next:
 mov ax,[bp+LISTIDX]
 inc ax
 cmp ax,[bp+NS]
 jae wait_event
 mov [bp+LISTIDX],ax
 jmp redraw
pitch_focus:
 mov word [bp+FOCUS],2
 jmp redraw
filter_page:
 mov word [bp+FOCUS],6
 jmp redraw
level_focus:
 mov word [bp+FOCUS],7
 jmp redraw
pad_sound:
 cmp word [bp+PAGE],16
 je slice_pad
 cmp word [bp+PAGE],15
 je lazy_pad
 cmp word [bp+PAGE],1
 je review_pad
 cmp word [bp+PAGE],8
 je review_pad
 cmp word [bp+PAGE],3
 jb .select
 cmp word [bp+PAGE],5
 je .select
 cmp word [bp+PAGE],13
 jne wait_event
.select:
 mov ax,15
 call 0xb99a:0x9c0
 cmp ax,0xffff
 je wait_event
 cmp dx,[bp+SID]
 je redraw
 mov word [bp+NUMCOUNT],0
 mov word [bp+NMARK],0
 mov word [bp+FASTPAD],1
 jmp select_sound
cursor_up:
 cmp word [bp+PAGE],16
 je .edit
 cmp word [bp+PAGE],13
 je .edit
 cmp word [bp+PAGE],1
 jne .ordinary
 cmp word [bp+TYPE],1
 je wait_event
.ordinary:
 cmp word [bp+PAGE],0
 je .edit
 cmp word [bp+PAGE],2
 je tools_up
 jmp sound_prev
.edit:
 cmp word [bp+FOCUS],0
 je .bpm
 cmp word [bp+FOCUS],1
 je .bpm
 cmp word [bp+FOCUS],2
 jne wait_event
 mov ax,[bp+TRIMFOCUS]
 mov [bp+FOCUS],ax
 jmp redraw
 .bpm:
 mov word [bp+FOCUS],11
 jmp redraw
cursor_down:
 cmp word [bp+PAGE],16
 je .edit
 cmp word [bp+PAGE],13
 je .edit
 cmp word [bp+PAGE],1
 jne .ordinary
 cmp word [bp+TYPE],1
 je wait_event
.ordinary:
 cmp word [bp+PAGE],0
 je .edit
 cmp word [bp+PAGE],2
 je tools_down
 jmp sound_next
.edit:
 cmp word [bp+FOCUS],11
 jne .normal_focus
 mov word [bp+FOCUS],0
 jmp redraw
.normal_focus:
 mov ax,[bp+FOCUS]
 cmp ax,2
 jae wait_event
 mov [bp+TRIMFOCUS],ax
 jmp pitch_focus
transient_focus:
 jmp transient_field
tools_up:

 cmp word [bp+FOCUS],7
 je wait_event
 jmp level_focus
tools_down:
 cmp word [bp+FOCUS],7
 jne wait_event
 jmp pitch_focus
sound_prev:
 cmp word [bp+PAGE],5
 je list_prev
 cmp word [bp+PAGE],1
 je left_key
 cmp word [bp+PAGE],2
 jae wait_event
 cmp word [bp+NS],0
 jle wait_event
 cmp word [bp+PAGE],3
 je wait_event
 mov al,[0xe40a]
 or al,al
 jz wait_event
 dec al
 jmp change_sound
sound_next:
 cmp word [bp+PAGE],5
 je list_next
 cmp word [bp+PAGE],1
 je right_key
 cmp word [bp+PAGE],2
 jae wait_event
 cmp word [bp+NS],0
 jle wait_event
 cmp word [bp+PAGE],3
 je wait_event
 mov al,[0xe40a]
 inc al
 xor ah,ah
 cmp ax,[bp+NS]
 jae wait_event
change_sound:
 call 0xf080:0x790
 mov word [bp+PADMODE],0
 push ax
 call stop_preview
 pop ax
change_sound_from_pad:

 xor ah,ah
 mov word [bp+NMARK],0
 mov word [bp+PAGE],0
 mov word [bp+FOCUS],0
 cmp word [bp+LISTBACK],5
 jne .not_list
 mov word [bp+PAGE],5
 jmp .selected
.not_list:
 cmp word [bp+LISTBACK],2
 jne .selected
 mov word [bp+PAGE],2
 mov word [bp+FOCUS],2
.selected:
 mov word [bp+LISTBACK],0
 mov word [bp+CHOPERR],0
 mov word [bp+INCR],1
 jmp select_sound
step_key:
 cmp word [bp+ZOOM],0
 jne wait_event
 cmp word [bp+REC],0
 je wait_event
 cmp word [bp+PAGE],2
 jae wait_event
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
.set:
 cmp ax,32767
 jbe .bounded
 mov ax,32767
.bounded:
 mov [bp+INCR],ax
 jmp redraw
.fine: mov word [bp+INCR],1
 jmp redraw
left_key:
 cmp word [bp+FOCUS],11
 jne .not_bpm
 mov si,1
 xor cx,cx
 mov ax,7
 call 0xb99a:0x9c0
 jmp redraw
.not_bpm:
 cmp word [bp+PAGE],1
 jne .normal
 cmp word [bp+TYPE],3
 je musical_focus
 cmp word [bp+TYPE],1
 jne .normal
 cmp word [bp+FOCUS],4
 jne transient_focus
.normal:
 cmp word [bp+PAGE],16
 je .start
 cmp word [bp+PAGE],13
 je .start
 cmp word [bp+PAGE],8
 je .region
 cmp word [bp+PAGE],2
 je tools_left
 ja wait_event
 cmp word [bp+PAGE],1
 jne .start
 .region:
 cmp word [bp+SEL],1
 jbe wait_event
 dec word [bp+SEL]
 mov word [bp+FOCUS],4
 jmp redraw
.start:
 cmp word [bp+FOCUS],0
 je redraw
 dec word [bp+FOCUS]
 jmp redraw
right_key:
 cmp word [bp+FOCUS],11
 jne .not_bpm
 mov si,2
 xor cx,cx
 mov ax,7
 call 0xb99a:0x9c0
 jmp redraw
.not_bpm:
 cmp word [bp+PAGE],1
 jne .normal
 cmp word [bp+TYPE],3
 je musical_focus
 cmp word [bp+TYPE],1
 jne .normal
 cmp word [bp+FOCUS],4
 jne transient_focus
.normal:
 cmp word [bp+PAGE],16
 je .end
 cmp word [bp+PAGE],13
 je .end
 cmp word [bp+PAGE],8
 je .region
 cmp word [bp+PAGE],2
 je tools_right
 ja wait_event
 cmp word [bp+PAGE],1
 jne .end
.region:
 mov ax,[bp+SEL]
 inc ax
 cmp ax,[bp+NMARK]
 ja wait_event
 mov [bp+SEL],ax
 mov word [bp+FOCUS],4
 jmp redraw
.end:
 cmp word [bp+FOCUS],2
 jae redraw
 mov ax,[bp+FOCUS]
 mov [bp+TRIMFOCUS],ax
 inc word [bp+FOCUS]
 jmp redraw
tools_left:
 cmp word [bp+FOCUS],7
 je filter_page
 jmp pitch_focus
tools_right:
 cmp word [bp+FOCUS],2
 je filter_page
 jmp level_focus

numeric_key:
 cmp word [bp+PAGE],10
 je process_number
 cmp word [bp+PAGE],6
 je chop_numeric
 cmp word [bp+PAGE],12
 je menu_numeric
 cmp word [bp+PAGE],14
 je menu_numeric
 cmp word [bp+PAGE],9
 je process_numeric
 cmp word [bp+PAGE],16
 je .field
 cmp word [bp+PAGE],13
 je .field
 cmp word [bp+PAGE],3
 je .digits
 cmp word [bp+PAGE],2
 ja .other
.field:
 cmp word [bp+REC],0
 je wait_event
 cmp word [bp+FOCUS],6
 je wait_event
.digits:
 mov cx,3
 cmp word [bp+PAGE],3
 je .digit_limit
 mov bx,[bp+FOCUS]
 cmp bx,2
 je .digit_limit
 cmp bx,3
 je .digit_limit
 cmp bx,9
 je .digit_limit
 mov cx,3
 cmp bx,1
 jbe .position_digits
 cmp bx,4
 jne .digit_limit
.position_digits:
 mov cx,8
.digit_limit:
 cmp [bp+NUMCOUNT],cx
 jae wait_event
 xor ah,ah
 sub ax,'0'
 push ax
 cmp word [bp+NUMCOUNT],0
 jne .append
 mov word [bp+NUMSIGN],0
 mov word [bp+NUMVALUE],0
 mov word [bp+NUMVALUE+2],0
.append:
 mov ax,[bp+NUMVALUE]
 mov dx,[bp+NUMVALUE+2]
 mov cx,10
 call mul32
 pop cx
 add ax,cx
 adc dx,0
 mov [bp+NUMVALUE],ax
 mov [bp+NUMVALUE+2],dx
 inc word [bp+NUMCOUNT]
 jmp redraw
.other:
 cmp al,'0'
 je remove_marker
 jmp wait_event
enter_key:
 cmp word [bp+PAGE],2
 jne .not_tools
 cmp word [bp+FOCUS],6
 je native_filter_page
 jmp .field
.not_tools:
 cmp word [bp+PAGE],15
 je lazy_mark
 cmp word [bp+PAGE],10
 je process_commit_number
 cmp word [bp+PAGE],9
 je process_options
 cmp word [bp+PAGE],5
 je list_edit
 cmp word [bp+PAGE],6
 je back_chop
 cmp word [bp+PAGE],16
 je .field
 cmp word [bp+PAGE],13
 je .field
 cmp word [bp+PAGE],3
 je .field
 cmp word [bp+PAGE],1
 ja wait_event
.field:
 cmp word [bp+NUMCOUNT],0
 je wait_event
 mov word [bp+NUMCOUNT],0
 mov ax,[bp+NUMVALUE]
 mov dx,[bp+NUMVALUE+2]
 cmp word [bp+PAGE],3
 je numeric_program
 cmp word [bp+FOCUS],1
 je edit_end.maxcheck_numeric
 cmp word [bp+FOCUS],0
 jne numeric_field_commit
 cmp dx,[bp+EN+2]
 ja .start_max
 jb .start_save
 cmp ax,[bp+EN]
 jbe .start_save
.start_max:
 mov ax,[bp+EN]
 mov dx,[bp+EN+2]
.start_save:
 mov [bp+ST],ax
 mov [bp+ST+2],dx
 jmp commit_trim

play_key:
 cmp word [bp+PAGE],16
 je .allowed
 cmp word [bp+PAGE],13
 je .allowed
 cmp word [bp+PAGE],5
 je list_edit
 cmp word [bp+PAGE],6
 je back_chop
 cmp word [bp+REC],0
 je wait_event
 cmp word [bp+PAGE],8
 je .allowed
 cmp word [bp+PAGE],2
 ja wait_event
.allowed:
 call 0xfbb0:432
 or ax,ax
 jz .start
 call 0xfbb0:416
 jmp redraw
.start:
 cmp word [bp+PAGE],16
 je .preview_region
 cmp word [bp+PAGE],8
 je .preview_region
 cmp word [bp+PAGE],1
 jne .play
.preview_region:
 cmp word [bp+NMARK],0
 je redraw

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
 call preview_tune
 push word [bp+SID]
 mov ax,1
 call 0xfbb0:400
 call 0xcfc6:0x0ce9
 add sp,2
 xor ax,ax
 call 0xfbb0:400
 call restore_preview_record
 jmp redraw
button_plus:
 cmp word [bp+ZOOM],0
 jne zoom_more
 jmp plus
button_minus:
 cmp word [bp+ZOOM],0
 jne zoom_less
 jmp minus
plus:
 mov di,1
 jmp edit_delta
minus:
 mov di,-1
edit_delta:
 cmp word [bp+PAGE],9
 je process_select_delta
 cmp word [bp+PAGE],10
 je process_wheel_delta
 cmp word [bp+PAGE],5
 je list_wheel
 cmp word [bp+REC],0
 je wait_event
 cmp word [bp+PAGE],16
 je .trim
 cmp word [bp+PAGE],13
 je .trim
 cmp word [bp+PAGE],3
 je assignment_delta
 jae wait_event
.trim:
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
 jb .sample_delta
 cmp bx,4
 je .sample_delta
 cmp di,240
 jle .lower_delta
 mov di,240
.lower_delta:
 cmp di,-240
 jge .small_delta
 mov di,-240
.small_delta:
 cmp bx,11
 jne .not_bpm
 mov cx,di
 xor si,si
 mov ax,7
 call 0xb99a:0x9c0
 jmp redraw
.not_bpm:
 cmp bx,2
 je edit_pitch
 cmp bx,3
 je edit_parts
 cmp bx,5
 je edit_sensitivity
 cmp bx,6
 je edit_filter
 cmp bx,7
 je edit_level
 cmp bx,8
 je edit_tempo
 cmp bx,9
 je edit_division
 cmp bx,10
 je edit_gap
.sample_delta:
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
.maxcheck_numeric:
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
 cmp word [bp+PAGE],16
 je slice_commit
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
 cmp word [bp+ZOOM],0
 jne refresh_zoom
 jmp redraw
list_wheel:
 mov ax,[0xd69a]
 or ax,ax
 jnz .ticks
 inc ax
.ticks:
 cmp ax,127
 jbe .bounded
 mov ax,127
.bounded:
 imul di
 add ax,[bp+LISTIDX]
 jns .high
 xor ax,ax
.high:
 cmp ax,[bp+NS]
 jb .save
 mov ax,[bp+NS]
 dec ax
 jns .save
 xor ax,ax
.save:
 mov [bp+LISTIDX],ax
 jmp redraw
edit_pitch:
 call selected_tune
 add ax,di
 cmp ax,-120
 jge .hi
 mov ax,-120
.hi: cmp ax,120
 jle .save
 mov ax,120
.save:
 jmp save_selected_tune
edit_filter:
 jmp native_filter_page
edit_level:
 mov ax,[bp+LEVEL]
 add ax,di
 cmp ax,0
 jge .hi
 xor ax,ax
.hi:
 cmp ax,200
 jle .save
 mov ax,200
.save:
 mov [bp+LEVEL],ax
 push ax
 call record_ptr
 pop ax
 mov [es:bx+0x11],al
 jmp redraw

filter_ptr:
 call 0xb99a:0x400
 ret
main_action:
open_chop:
 mov word [bp+PAGE],1
 cmp word [bp+NMARK],0
 jne .ready
 mov word [bp+TYPE],2
 mov word [bp+CHOPERR],0
 call make_grid
.ready: mov word [bp+FOCUS],4
 mov word [bp+SEL],1
 jmp redraw
choose_type:
 mov ax,1
 call 0xfbb0:384
 cmp word [bp+REC],0
 je wait_event
 cmp word [bp+NMARK],0
 jne .ready
 call make_grid
.ready:
 mov word [bp+PAGE],6
 jmp redraw
manual_mode:
 call lazy_reset
 mov word [bp+PAGE],1
 mov word [bp+TYPE],0
 mov word [bp+CHOPERR],0
 mov word [bp+FOCUS],4
 jmp redraw
split_marker:
 mov word [bp+SLVALID],0
 cmp word [bp+NMARK],16
 jae wait_event
 mov si,[bp+SEL]
 shl si,2
 mov ax,[ss:bp+si+MARK]
 mov dx,[ss:bp+si+MARK+2]
 sub ax,[ss:bp+si+MARK-4]
 sbb dx,[ss:bp+si+MARK-2]
 or dx,dx
 jnz .split
 cmp ax,2
 jb wait_event
.split:
 shr dx,1
 rcr ax,1
 add ax,[ss:bp+si+MARK-4]
 adc dx,[ss:bp+si+MARK-2]
 mov di,[bp+NMARK]
 shl di,2
.shift:
 mov cx,[ss:bp+di+MARK]
 mov [ss:bp+di+MARK+4],cx
 mov cx,[ss:bp+di+MARK+2]
 mov [ss:bp+di+MARK+6],cx
 sub di,4
 cmp di,si
 jae .shift
 mov [ss:bp+si+MARK],ax
 mov [ss:bp+si+MARK+2],dx
 inc word [bp+NMARK]
 mov word [bp+FOCUS],4
 jmp redraw
remove_marker:
 cmp word [bp+PAGE],1
 jne wait_event
 cmp word [bp+TYPE],0
 jne wait_event
 mov di,[bp+SEL]
 cmp di,[bp+NMARK]
 jae wait_event
 mov cx,[bp+NMARK]
 sub cx,di
 shl di,2
.shift:
 mov ax,[ss:bp+di+MARK+4]
 mov [ss:bp+di+MARK],ax
 mov ax,[ss:bp+di+MARK+6]
 mov [ss:bp+di+MARK+2],ax
 add di,4
 loop .shift
 dec word [bp+NMARK]
 jmp redraw
bpm_mode:
 mov word [bp+PAGE],1
 mov word [bp+TYPE],3
 mov word [bp+FOCUS],8
 call make_bpm
 jmp redraw
edit_tempo:
 mov ax,[bp+TEMPO]
 add ax,di
 cmp ax,40
 jge .hi
 mov ax,40
.hi: cmp ax,300
 jle .save
 mov ax,300
.save:
 mov [bp+TEMPO],ax
 call make_bpm
 jmp redraw
edit_division:
 mov ax,[bp+DIVISION]
 add ax,di
 cmp ax,0
 jge .hi
 xor ax,ax
.hi: cmp ax,3
 jle .save
 mov ax,3
.save:
 mov [bp+DIVISION],ax
 call make_bpm
 jmp redraw
make_bpm:
 mov word [bp+SLVALID],0
 pusha
 mov word [bp+CHOPERR],0
 mov cx,[bp+DIVISION]
 mov bx,[bp+TEMPO]
 shl bx,cl
 mov cx,bx
 mov [bp+CNT],cx
 mov ax,2646000 & 65535
 mov dx,2646000 >> 16
 call div32
 mov [bp+REM],bx
 mov word [bp+ACC],0
 mov [bp+TEMP],ax
 mov [bp+TEMP+2],dx
 mov ax,[bp+ST]
 mov dx,[bp+ST+2]
 mov [bp+MARK],ax
 mov [bp+MARK+2],dx
 mov word [bp+NMARK],1
.next:
 add ax,[bp+TEMP]
 adc dx,[bp+TEMP+2]
 mov bx,[bp+REM]
 add [bp+ACC],bx
 mov bx,[bp+CNT]
 cmp [bp+ACC],bx
 jb .fraction
 sub [bp+ACC],bx
 add ax,1
 adc dx,0
.fraction:
 cmp dx,[bp+EN+2]
 ja .done
 jb .append
 cmp ax,[bp+EN]
 ja .done
.append:
 cmp word [bp+NMARK],16
 jb .store
 mov word [bp+CHOPERR],1
 jmp .done
.store:
 mov si,[bp+NMARK]
 shl si,2
 mov [ss:bp+si+MARK],ax
 mov [ss:bp+si+MARK+2],dx
 inc word [bp+NMARK]
 jmp .next
.done:
 mov si,[bp+NMARK]
 shl si,2
 mov ax,[bp+EN]
 mov dx,[bp+EN+2]
 add ax,1
 adc dx,0
 mov [ss:bp+si+MARK],ax
 mov [ss:bp+si+MARK+2],dx
 mov word [bp+SEL],1
 popa
 ret
grid_chop:
 mov word [bp+PAGE],1
 mov word [bp+TYPE],2
 mov word [bp+CHOPERR],0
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
edit_gap:
 mov ax,[bp+MINGAP]
 add ax,di
 cmp ax,1
 jge .high
 mov ax,1
.high:
 cmp ax,500
 jle .save
 mov ax,500
.save:
 mov [bp+MINGAP],ax
 jmp auto_chop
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
 cmp word [bp+NMARK],1
 jb wait_event
 mov bx,[bp+SEL]
 cmp bx,[bp+NMARK]
 je edit_last_marker
 ja wait_event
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
 mov word [bp+CHOPERR],0
 jmp redraw
edit_last_marker:
 shl bx,2
 add bx,bp
 add ax,[ss:bx+MARK]
 adc dx,[ss:bx+MARK+2]
 mov si,[ss:bx+MARK-4]
 mov cx,[ss:bx+MARK-2]
 add si,1
 adc cx,0
 test dx,0x8000
 jnz .minimum
 cmp dx,cx
 jb .minimum
 ja .maximum
 cmp ax,si
 jae .maximum
.minimum:
 mov ax,si
 mov dx,cx
.maximum:
 cmp dx,[bp+LEN+2]
 ja .limit
 jb .save
 cmp ax,[bp+LEN]
 jbe .save
.limit:
 mov ax,[bp+LEN]
 mov dx,[bp+LEN+2]
.save:
 mov [ss:bx+MARK],ax
 mov [ss:bx+MARK+2],dx
 sub ax,1
 sbb dx,0
 mov [bp+EN],ax
 mov [bp+EN+2],dx
 push ax
 push dx
 call record_ptr
 pop dx
 pop ax
 pushf
 cli
 mov [es:bx+0x18],ax
 mov [es:bx+0x1a],dx
 popf
 mov word [bp+CHOPERR],0
 jmp redraw
make_grid:
 mov word [bp+SLVALID],0
 call 0xf080:0
 ret
auto_chop:
 cmp word [0xa7ae],0
 jne .defer
 call 0xd09f:3
 cmp word [bp+WAVEQUANT],0
 je .exact
 call scan_wave
.exact:
 cmp word [bp+WAVEPENDING],0
 je .analyse
.defer:
 ret
.analyse:
 mov word [bp+SLVALID],0
 mov ax,[bp+MINGAP]
 mov cx,441
 mul cx
 mov cx,10
 call div32
 mov [bp+GAPFRAMES],ax
 mov [bp+GAPFRAMES+2],dx
 mov word [bp+PAGE],1
 mov word [bp+TYPE],1
 mov word [bp+CHOPERR],0
 mov word [bp+NMARK],0
 mov ax,[bp+ST]
 mov dx,[bp+ST+2]
 mov [bp+FINDSTART],ax
 mov [bp+FINDSTART+2],dx
 mov word [bp+TTHRESH],32
 mov ax,[bp+EN]
 mov dx,[bp+EN+2]
 add ax,1
 adc dx,0
 mov [bp+FINDEND],ax
 mov [bp+FINDEND+2],dx
 call find_audio
 jnc .first_attack
 mov word [bp+CHOPERR],2
 mov word [bp+SEL],0
 cmp word [bp+FOCUS],10
 je redraw
 mov word [bp+FOCUS],5
 jmp redraw
.first_attack:
 mov [bp+TFIRST],ax
 mov [bp+TFIRST+2],dx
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
 add cx,[bp+PREV]
 shr cx,1
 shl cx,8
 cmp cx,32
 jae .threshold
 mov cx,32
.threshold:
 mov [bp+TTHRESH],cx
 mov cx,ax
 sub ax,[bp+PREV]
 mov [bp+TCAND],ax
 mov [bp+PREV],cx
 cmp ax,[bp+SENS]
 jl .next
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

 mov ax,[bp+LEN]
 mov dx,[bp+LEN+2]
 mov cx,di
 dec cx
 call mul32
 mov cx,240
 call div32
 cmp dx,[bp+ST+2]
 ja .lower_ok
 jb .lower_trim
 cmp ax,[bp+ST]
 jae .lower_ok
.lower_trim:
 mov ax,[bp+ST]
 mov dx,[bp+ST+2]
.lower_ok:
 mov [bp+FINDSTART],ax
 mov [bp+FINDSTART+2],dx
 mov ax,[bp+LEN]
 mov dx,[bp+LEN+2]
 mov cx,di
 inc cx
 call mul32
 mov cx,240
 call div32
 cmp dx,[bp+EN+2]
 jb .upper_ok
 ja .upper_trim
 cmp ax,[bp+EN]
 jbe .upper_ok
.upper_trim:
 mov ax,[bp+EN]
 mov dx,[bp+EN+2]
 add ax,1
 adc dx,0
.upper_ok:
 mov [bp+FINDEND],ax
 mov [bp+FINDEND+2],dx
 call find_audio
 jc .next
 mov bx,[bp+NMARK]
 shl bx,2
 add bx,bp
 cmp dx,[ss:bx+MARK-2]
 jb .next
 ja .ordered
 cmp ax,[ss:bx+MARK-4]
 jbe .next
.ordered:
 push ax
 push dx
 cmp word [bp+NMARK],1
 jne .previous_cut
 sub ax,[bp+TFIRST]
 sbb dx,[bp+TFIRST+2]
 jmp .gap_check
.previous_cut:
 sub ax,[ss:bx+MARK-4]
 sbb dx,[ss:bx+MARK-2]
.gap_check:
 cmp dx,[bp+GAPFRAMES+2]
 ja .gap_ok
 jb .gap_small
 cmp ax,[bp+GAPFRAMES]
 jae .gap_ok
.gap_small:
 pop dx
 pop ax
 jmp .next
.gap_ok:
 pop dx
 pop ax
 call 0xb99a:0x11e0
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
 cmp word [bp+FOCUS],10
 je redraw
 mov word [bp+FOCUS],5
 jmp redraw

find_audio:
 pusha
 push es
 mov ax,[bp+FINDEND]
 mov dx,[bp+FINDEND+2]
 mov [bp+FOUNDPOS],ax
 mov [bp+FOUNDPOS+2],dx
 mov word [bp+FINDCHAN],0
.channel:
 mov ax,[bp+FINDSTART]
 mov dx,[bp+FINDSTART+2]
 mov [bp+FINDPOS],ax
 mov [bp+FINDPOS+2],dx
.chunk:
 mov ax,[bp+FOUNDPOS]
 mov dx,[bp+FOUNDPOS+2]
 sub ax,[bp+FINDPOS]
 sbb dx,[bp+FINDPOS+2]
 jc .next_channel
 mov cx,ax
 or cx,dx
 jz .next_channel
 mov cx,800
 test dx,dx
 jnz .count
 cmp ax,cx
 jae .count
 mov cx,ax
.count:
 mov [bp+CNT],cx
 mov ax,[bp+BASE]
 mov dx,[bp+BASE+2]
 add ax,[bp+FINDPOS]
 adc dx,[bp+FINDPOS+2]
 cmp word [bp+FINDCHAN],0
 je .dma
 add ax,[bp+LEN]
 adc dx,[bp+LEN+2]
.dma:
 push 1
 push 0
 push cx
 push dx
 push ax
 push ds
 push DMA
 call 0xcf92:0x000c
 add sp,14
 mov si,DMA
 mov cx,[bp+CNT]
.scan:
 mov ax,[si]
 test ax,ax
 jns .absolute
 neg ax
.absolute:
 cmp ax,[bp+TTHRESH]
 jae .found
 add word [bp+FINDPOS],1
 adc word [bp+FINDPOS+2],0
 add si,2
 loop .scan
 jmp .chunk
.found:
 mov ax,[bp+FINDPOS]
 mov dx,[bp+FINDPOS+2]
 mov [bp+FOUNDPOS],ax
 mov [bp+FOUNDPOS+2],dx
.next_channel:
 mov ax,[bp+FINDCHAN]
 cmp ax,[bp+STEREO]
 jae .done
 inc word [bp+FINDCHAN]
 jmp .channel
.done:
 pop es
 popa
 mov ax,[bp+FOUNDPOS]
 mov dx,[bp+FOUNDPOS+2]
 cmp dx,[bp+FINDEND+2]
 jb .ok
 cmp ax,[bp+FINDEND]
 jb .ok
 stc
 ret
.ok:
 clc
 ret

confirm_create:
 cmp word [bp+CHOPERR],0
 jne redraw
 cmp word [bp+NMARK],0
 je redraw
 mov word [bp+ERR],0
 mov word [bp+OVERWRITE],0
 mov word [bp+NEWPGM],0
 xor ax,ax
 mov al,[0xe60e]
 mov [bp+DESTPGM],ax
 call capture_bank
 mov word [bp+PAGE],3
 jmp redraw
back_chop:
 mov word [bp+PAGE],1
 jmp redraw
capture_bank:
 xor ax,ax
 mov al,[0xd6a2]
 mov [bp+BANK],ax
 ret
assign_chops:
 cmp word [0xa7ae],0
 jne wait_event
 call 0xd09f:3
 call 0xf080:0x598

 cmp word [bp+NMARK],1
 jne .has_cuts
 mov ax,[bp+MARK]
 or ax,[bp+MARK+2]
 jnz .has_cuts
 mov ax,[bp+EN]
 mov dx,[bp+EN+2]
 add ax,1
 adc dx,0
 cmp dx,[bp+LEN+2]
 jne .has_cuts
 cmp ax,[bp+LEN]
 jne .has_cuts
 mov word [bp+ERR],-6
 jmp redraw
.has_cuts:
 call capture_bank
 mov ax,[bp+BANK]
 test ax,0xffcf
 jnz .bad
 push word [bp+DESTPGM]
 call 0xda04:0x002b
 add sp,2
 mov [bp+TARGETPGM],ax
 mov [bp+TARGETPGM+2],dx
 xor di,di
.pad:
 mov ax,di
 add ax,[bp+BANK]
 push ax
 push cs
 call target_pad_note
 add sp,2
 cmp ax,35
 jb .bad
 cmp ax,98
 ja .bad
 mov [ss:bp+di+PADNOTES],al
 xor si,si
.alias:
 mov ax,di
 add ax,[bp+BANK]
 cmp ax,si
 je .next
 push si
 push cs
 call target_pad_note
 add sp,2
 cmp al,[ss:bp+di+PADNOTES]
 je .bad
.next:
 inc si
 cmp si,64
 jb .alias
 inc di
 cmp di,16
 jb .pad

 mov word [bp+OCCUPIED],0
 xor si,si
.occupied_loop:
 xor ax,ax
 mov al,[ss:bp+si+PADNOTES]
 mov cx,24
 mul cx
 les bx,[bp+TARGETPGM]
 add bx,ax
 sub bx,0x30a
 mov al,[es:bx]
 cmp al,128
 jae .free_pad
 cmp al,[bp+SID]
 je .free_pad
 inc word [bp+OCCUPIED]
.free_pad:
 inc si
 cmp si,[bp+NMARK]
 jb .occupied_loop
 cmp word [bp+OCCUPIED],0
 je .commit_ready
 cmp word [bp+OVERWRITE],1
 je .commit_ready
 mov word [bp+OVERWRITE],1
 jmp redraw
.commit_ready:
 mov word [bp+ASSIGN],1
 jmp create_chops
.bad:
 mov word [bp+ERR],-4
 jmp redraw
assignment_delta:
 mov ax,[bp+DESTPGM]
 add ax,di
 cmp ax,0
 jl wait_event
 cmp ax,23
 ja wait_event
 mov [bp+DESTPGM],ax
 mov word [bp+OVERWRITE],0
 mov word [bp+NEWPGM],0
 mov word [bp+ERR],0
 jmp redraw
find_free_program:
 xor si,si
.program:
 xor ax,ax
 mov al,[0xe60e]
 cmp si,ax
 je .next
 push si
 call 0xda04:0x002b
 add sp,2
 mov es,dx
 mov bx,ax
 add bx,62
 mov cx,64
.note:
 cmp byte [es:bx],0xff
 jne .next
 add bx,24
 loop .note
 mov [bp+DESTPGM],si
 mov word [bp+OVERWRITE],0
 mov word [bp+NEWPGM],1
 mov word [bp+ERR],0
 jmp redraw
.next:
 inc si
 cmp si,24
 jb .program
 mov word [bp+ERR],-7
 jmp redraw

target_pad_note:
 push bp
 mov bp,sp
 push si
 mov si,[bp+6]
 cmp si,64
 jae .invalid
 cmp byte [0x8375],0
 je .program
 mov al,[si+0x8376]
 xor ah,ah
 jmp .done
.program:

 mov bx,[bp]
 les bx,[ss:bx+TARGETPGM]
 add bx,si
 mov al,[es:bx+0x73e]
 xor ah,ah
 jmp .done
.invalid:
 mov ax,34
.done:
 pop si
 pop bp
 retf

create_chops:
 call stop_preview
 mov word [bp+CREATED],0
 mov word [bp+ERR],0
 call check_region_lengths
 jnc .lengths_ok
 mov word [bp+ERR],-9
 jmp .done
.lengths_ok:
 call 0xd0c0:0x084d
 cmp ax,[bp+NMARK]
 jae .slots
 mov word [bp+ERR],-3
 jmp .done
.slots:
 call 0xd0c0:0x0236
 mov [bp+FREEWORDS],ax
 mov [bp+FREEWORDS+2],dx
 mov bx,[bp+NMARK]
 shl bx,2
 add bx,bp
 mov ax,[ss:bx+MARK]
 mov dx,[ss:bx+MARK+2]
 sub ax,[bp+MARK]
 sbb dx,[bp+MARK+2]
 cmp word [bp+STEREO],0
 je .check_ram
 shl ax,1
 rcl dx,1
 jc .no_ram
.check_ram:
 cmp dx,[bp+FREEWORDS+2]
 jb .ram_ok
 ja .no_ram
 cmp ax,[bp+FREEWORDS]
 jbe .ram_ok
.no_ram:
 mov word [bp+ERR],-5
 jmp .done
.ram_ok:
 mov word [bp+EXPORTIDX],0
 mov word [bp+SERIAL],1
.slice:
.unique:
 call record_ptr
 call 0xf080:0x100
 push ss
 lea ax,[bp+NAME]
 push ax
 call 0xd0c0:0x0d17
 add sp,4
 or ax,ax
 js .allocate
 inc word [bp+SERIAL]
 cmp word [bp+SERIAL],2574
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
 mov bx,[bp+SID]
 call 0x7400:0x80
 mov [bp+NEWID],ax
 cmp word [bp+CREATED],0
 jne .notfirst
 mov [bp+FIRSTID],ax
.notfirst:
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
 push si
 mov si,[bp+EXPORTIDX]
 inc si
 call slice_tune
 pop si
 mov [es:bx+0x12],al
 mov ax,[bp+LEVEL]
 mov [es:bx+0x11],al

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
 mov si,[bp+EXPORTIDX]
 mov ax,[bp+NEWID]
 mov [ss:bp+si+NEWIDS],al
.unassigned:
 inc word [bp+CREATED]
 inc word [bp+EXPORTIDX]
 inc word [bp+SERIAL]
 mov ax,[bp+EXPORTIDX]
 cmp ax,[bp+NMARK]
 jb .slice
 cmp word [bp+ASSIGN],0
 je .done

 pushf
 cli
 xor si,si
.commit_pads:
 xor ax,ax
 mov al,[ss:bp+si+PADNOTES]
 mov cx,24
 mul cx
 les bx,[bp+TARGETPGM]
 add bx,ax
 sub bx,0x30a
 cmp si,[bp+NMARK]
 jae .clear_source
 mov al,[ss:bp+si+NEWIDS]
 mov [es:bx],al

 mov byte [es:bx+1],0
 jmp .next_pad
.clear_source:
 mov ax,[bp+SID]
 cmp [es:bx],al
 jne .next_pad
 mov byte [es:bx],0xff
 mov byte [es:bx+1],0
.next_pad:
 inc si
 cmp si,16
 jb .commit_pads
 popf
 push word [bp+DESTPGM]
 call 0xc887:0x1be8
 add sp,2
.done:

 cmp word [bp+ERR],0
 je .refresh_sounds
 mov si,[bp+CREATED]
.rollback:
 or si,si
 jz .rollback_done
 dec si
 xor ax,ax
 mov al,[ss:bp+si+NEWIDS]
 push si
 push 1
 push 0
 push ax
 call 0xd0c0:0x0b19
 add sp,6
 pop si
 or ax,ax
 js .rollback_failed
 dec word [bp+CREATED]
 jmp .rollback
.rollback_failed:
 mov word [bp+ERR],-8
 jmp .rollback
.rollback_done:
 call load_record
.refresh_sounds:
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
 mov [0xe40a],ax
.list_done:
 call graphics
 cmp word [bp+ERR],0
 jne .result_error
 xor ax,ax
 call 0xfbb0:384
 call 0xf080:0x59c
 mov word [bp+PAGE],0
 mov word [bp+FOCUS],0
 jmp redraw
.result_error:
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
 xor ax,ax
 mov al,[es:bx+0x11]
 mov [bp+LEVEL],ax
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

full_view:
 mov word [bp+ZOOM],0
 mov word [bp+VIEWSTART],0
 mov word [bp+VIEWSTART+2],0
 mov ax,[bp+LEN]
 mov dx,[bp+LEN+2]
 mov [bp+VIEWLEN],ax
 mov [bp+VIEWLEN+2],dx
 ret
zoom_key:
 cmp word [bp+PAGE],16
 je .allowed
 cmp word [bp+PAGE],13
 je .allowed
 cmp word [bp+PAGE],0
 jne wait_event
.allowed:
 cmp word [bp+REC],0
 je wait_event
 cmp word [bp+ZOOM],0
 jne close_zoom
 mov word [bp+ZOOM],2
 mov word [bp+INCR],1
 cmp word [bp+FOCUS],1
 jbe refresh_zoom
 mov word [bp+FOCUS],0
 jmp refresh_zoom
zoom_more:
 cmp word [bp+ZOOM],16
 jae wait_event
 inc word [bp+ZOOM]
 jmp refresh_zoom
zoom_less:
 cmp word [bp+ZOOM],1
 jbe wait_event
 dec word [bp+ZOOM]
refresh_zoom:
 call refresh_zoom_data
 jmp redraw
refresh_zoom_data:
 mov ax,[bp+LEN]
 mov dx,[bp+LEN+2]
 mov cx,[bp+ZOOM]
 dec cx
 jcxz .width
.shr:
 shr dx,1
 rcr ax,1
 loop .shr
 mov bx,ax
 or bx,dx
 jnz .width
 mov ax,1
.width:
 mov [bp+VIEWLEN],ax
 mov [bp+VIEWLEN+2],dx
 shr dx,1
 rcr ax,1
 mov si,ST
 cmp word [bp+FOCUS],1
 jne .center
 mov si,EN
.center:
 mov bx,[ss:bp+si]
 mov cx,[ss:bp+si+2]
 sub bx,ax
 sbb cx,dx
 jnc .lower_ok
 xor bx,bx
 xor cx,cx
.lower_ok:
 mov ax,[bp+LEN]
 mov dx,[bp+LEN+2]
 sub ax,[bp+VIEWLEN]
 sbb dx,[bp+VIEWLEN+2]
 cmp cx,dx
 ja .upper
 jb .set
 cmp bx,ax
 jbe .set
.upper:
 mov bx,ax
 mov cx,dx
.set:
 mov [bp+VIEWSTART],bx
 mov [bp+VIEWSTART+2],cx
 call scan_wave
 ret
close_zoom:
 call full_view
 call scan_wave
 jmp redraw
scan_wave:
 cmp word [bp+ZOOM],0
 jne .read
 call 0xf080:0x590
 jc .read
 mov word [bp+BUSY],0
 mov word [bp+WAVEPENDING],0
 mov word [bp+WAVEPREVIEW],0
 ret
.read:
 call 0xf080:0x5a4
 cmp word [bp+WAVEPENDING],0
 je .done
 call 0xb99a:0xef0
.done:
 ret
scan_wave_raw:
 pusha
 mov word [bp+WAVEPREVIEW],0
 mov ax,[bp+VIEWLEN]
 mov dx,[bp+VIEWLEN+2]
 or ax,dx
 jz .done
 mov ax,[bp+VIEWLEN]
 mov cx,240
 call div32
 mov [bp+STEP],ax
 mov [bp+STEP+2],dx
 mov [bp+REM],bx
 mov word [bp+CHAN],0
.channel:
 mov word [bp+COL],0
 mov word [bp+ACC],0
 mov word [bp+WBUFCOUNT],0
 mov ax,[bp+BASE]
 mov dx,[bp+BASE+2]
 add ax,[bp+VIEWSTART]
 adc dx,[bp+VIEWSTART+2]
 cmp word [bp+CHAN],0
 je .start
 add ax,[bp+LEN]
 adc dx,[bp+LEN+2]
.start:
 mov [bp+SRC],ax
 mov [bp+SRC+2],dx
 add ax,[bp+VIEWLEN]
 adc dx,[bp+VIEWLEN+2]
 mov [bp+WENDREAD],ax
 mov [bp+WENDREAD+2],dx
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
 mov bx,ax
 or bx,dx
 jnz .nonzero
 inc ax
.nonzero:
 mov [bp+LEFT],ax
 mov [bp+LEFT+2],dx
 mov bx,32767
 mov dx,-32768
 cmp word [bp+CHAN],0
 je .limits
 mov si,[bp+COL]
 shl si,2
 mov bx,[ss:bp+si+RAW16]
 mov dx,[ss:bp+si+RAW16+2]
.limits:
 mov [bp+MIN],bx
 mov [bp+MAX],dx
.chunk:
 cmp word [bp+WBUFCOUNT],0
 jne .buffered
 mov ax,[bp+WENDREAD]
 mov dx,[bp+WENDREAD+2]
 sub ax,[bp+SRC]
 sbb dx,[bp+SRC+2]
 mov cx,800
 or dx,dx
 jnz .dma
 cmp ax,cx
 jae .dma
 mov cx,ax
.dma:
 mov [bp+WBUFCOUNT],cx
 push 1
 push 0
 push cx
 push word [bp+SRC+2]
 push word [bp+SRC]
 push ds
 push DMA
 call 0xcf92:0x000c
 add sp,14
 mov ax,11
 call 0xb99a:0x9c0
 mov ax,[bp+WBUFCOUNT]
 add [bp+SRC],ax
 adc word [bp+SRC+2],0
 mov word [bp+WBUFPTR],DMA
.buffered:
 mov cx,[bp+WBUFCOUNT]
 cmp word [bp+LEFT+2],0
 jne .count_ready
 cmp cx,[bp+LEFT]
 jbe .count_ready
 mov cx,[bp+LEFT]
.count_ready:
 mov [bp+CNT],cx
 mov si,[bp+WBUFPTR]
 mov bx,[bp+MIN]
 mov dx,[bp+MAX]
.scan:
 lodsw
 cmp ax,bx
 jge .minok
 mov bx,ax
.minok:
 cmp ax,dx
 jle .maxok
 mov dx,ax
.maxok:
 loop .scan
 mov [bp+MIN],bx
 mov [bp+MAX],dx
 mov ax,[bp+TEMP]
 or ax,[bp+TEMP+2]
 jz .store
 mov [bp+WBUFPTR],si
 mov ax,[bp+CNT]
 sub [bp+WBUFCOUNT],ax
 sub [bp+LEFT],ax
 sbb word [bp+LEFT+2],0
 mov ax,[bp+LEFT]
 or ax,[bp+LEFT+2]
 jnz .chunk
.store:
 mov si,[bp+COL]
 shl si,2
 mov [ss:bp+si+RAW16],bx
 mov [ss:bp+si+RAW16+2],dx
 inc word [bp+COL]
 cmp word [bp+COL],240
 jb .column
 mov ax,[bp+CHAN]
 cmp ax,[bp+STEREO]
 jae .done
 inc word [bp+CHAN]
 jmp .channel
.done:
 call 0xf080:0x6c0
 popa
 mov word [bp+BUSY],0
 mov word [bp+WAVEPENDING],0
 mov word [bp+WAVEQUANT],0
 call 0xf080:0x594
 ret

graphics:
 mov word [bp+LCDVALID],0
 ret
graphics_setup:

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

 xor ax,ax
 int 0x43
 ret
leave_editor:
 cmp word [bp+PTYPE],2
 jne .legacy
 mov word [bp+PEDIT],0
 mov word [bp+PCOMMIT],0
.legacy:
 cmp word [bp+PEDIT],0
 je .clean
 mov word [bp+PCOMMIT],2
 jmp process_render
.clean:
 call 0xb99a:0x1004
 or ax,ax
 js redraw
 xor ax,ax
 call 0xfbb0:384
 call stop_preview
 call text_mode
 call 0xd0c0:0x086f
 push 0
 call 0xd6d4:0x003f
 add sp,2
 pop es
 popa
 mov ax,[bp+EXITKEY]
 mov sp,bp
 pop bp
 pop si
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
.done:
 cmp word [bp+LSTATE],2
 jne .restore
 call 0xb99a:0x100c
.restore: popa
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
 cld
 pusha
 push es
 push ss
 pop es
 lea di,[bp+FB]
 xor ax,ax
 mov cx,960
 rep stosw
 cmp word [bp+BUSY],0
 jne .processing
 cmp word [bp+PAGE],9
 je .process
 cmp word [bp+PAGE],10
 je .process
 cmp word [bp+PAGE],12
 je .editmenu
 jmp .not_review
.processing:
 call draw_processing
 jmp .flush
.process:
 call draw_process
 jmp .flush
.editmenu:
 call draw_edit_menu
 jmp .flush
.not_review:
 cmp word [bp+PAGE],7
 je .delete
 cmp word [bp+PAGE],5
 je .list
 cmp word [bp+PAGE],6
 je .types
 cmp word [bp+REC],0
 jne .sound
 mov si,msg_empty
 mov bx,3
 mov dx,2
 call text
 mov dx,20
 mov si,msg_load
 call text
 mov dx,40
 mov si,msg_exit
 call text
 jmp .flush
.sound:
 call record_ptr
 mov si,bx
 mov bx,3
 mov dx,2
 mov cx,16
.name:
 mov al,[es:si]
 inc si
 call character
 add bx,6
 loop .name
.ready_wave:
 cmp word [bp+WAVEPREVIEW],0
 je .wave_exact
 mov al,126
 mov bx,228
 mov dx,2
 call character
.wave_exact:
 cmp word [bp+PAGE],3
 je .confirm
 mov bx,3
.frame_h:
 mov dx,12
 call pixel
 test bx,1
 jnz .no_mid
 mov dx,26
 call pixel
.no_mid:
 mov dx,40
.frame_bottom:
 call pixel
 inc bx
 cmp bx,237
 jb .frame_h
 mov dx,13
.frame_v:
 mov bx,3
 call pixel
 mov bx,236
 call pixel
 inc dx
 cmp dx,40
 jb .frame_v
.frame_done:

 xor di,di
.wave:
 mov si,di
 shl si,1
 mov al,[ss:bp+si+PEAKS+1]
 cbw
 imul ax,ax,13
 sar ax,7
 mov dx,26
.top_ready:
 sub dx,ax
 mov al,[ss:bp+si+PEAKS]
 cbw
 imul ax,ax,13
 sar ax,7
 mov cx,26
.bottom_ready:
 sub cx,ax
 push dx
 push cx
 mov ax,di
 mov cx,230
 mul cx
 mov cx,240
 div cx
 mov bx,ax
 add bx,5
 pop cx
 pop dx
 call fine_wave_join
 call 0xf080:0x180
 inc di
 cmp di,240
 jb .wave
 mov ax,[bp+ST]
 mov dx,[bp+ST+2]
 call draw_marker
 mov ax,[bp+EN]
 mov dx,[bp+EN+2]
 call draw_marker
 call 0x7e00:0x1000
 cmp word [bp+PAGE],8
 je .chop
 cmp word [bp+PAGE],1
 je .chop
 cmp word [bp+PAGE],15
 je .chop
 cmp word [bp+PAGE],3
 je .confirm
 cmp word [bp+PAGE],4
 je .result
 cmp word [bp+PAGE],2
 je .level_row
 cmp word [bp+PAGE],16
 jne .values
 cmp word [bp+ZOOM],0
 jne .values
 call draw_slice_header
.values:
 mov ax,3
 call 0xb99a:0x9c0
 call draw_edit_values
 mov si,msg_slice_keys
 cmp word [bp+PAGE],16
 je .edit_footer
 mov si,msg_rootkeys
 cmp word [bp+PAGE],13
 jne .edit_footer
 mov si,msg_trimkeys
.edit_footer:
 cmp word [bp+ZOOM],0
 je .edit_keys
 mov si,msg_zoomkeys
.edit_keys:
 call softkeys
 jmp .flush
.level_row:
 mov bx,108
 mov dx,2
 mov si,msg_level
 call text
 mov ax,[bp+LEVEL]
 xor dx,dx
 mov cx,7
 call numeric_display
 mov bx,144
 mov di,2
 call number
 mov bx,174
 mov dx,2
 mov si,msg_mono
 cmp word [bp+STEREO],0
 je .channel_text
 mov si,msg_stereo
.channel_text:
 call text
.pitch_row:
 mov bx,3
 mov dx,44
 mov si,msg_pitch
 call text
 call selected_tune
 call numeric_pitch_display
 test ax,ax
 jns .pitch_num
 neg ax
 push ax
 mov ax,'-'
 mov bx,42
 call character
 pop ax
.pitch_num:
 xor dx,dx
 mov bx,48
 mov di,44
 call number
 cmp word [bp+FOCUS],2
 jne .pitch_focus_done
 mov bx,40
 mov dx,43
 mov cx,44
 mov ax,9
 call invert_rect
.pitch_focus_done:
 mov bx,96
 mov dx,44
 mov si,msg_filter
 call text
 call filter_ptr
 jc .unassigned
 push ax
 xor ax,ax
 mov al,[es:bx]
 xor dx,dx
 mov bx,144
 mov di,44
 call number
 mov bx,168
 mov dx,44
 mov si,msg_note
 call text
 pop ax
 xor dx,dx
 mov bx,210
 call number
 jmp .filter_done
.unassigned:
 mov bx,144
 mov dx,44
 mov si,msg_unassigned
 call text
 jmp .filter_done
.filter_done:
 cmp word [bp+FOCUS],6
 jne .level_focus_check
 mov bx,142
 mov dx,43
 mov cx,24
 mov ax,9
 call invert_rect
.level_focus_check:
 cmp word [bp+FOCUS],7
 jne .tools_focus_done
 mov bx,143
 mov dx,1
 mov cx,25
 mov ax,9
 call invert_rect
.tools_focus_done:
 mov si,msg_keys
 cmp word [bp+PAGE],2
 jne .keys
 mov si,msg_tools
 jmp .keys
.chop:
 cmp word [bp+NMARK],0
 je .choptext
 call draw_selection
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
 cmp word [bp+PAGE],8
 jne .not_review_text
 call draw_review
 jmp .flush
.not_review_text:
 cmp word [bp+PAGE],15
 jne .regular_text
 call draw_lazy_status
 jmp .chop_keys
.regular_text:
 call draw_slice_header
 cmp word [bp+TYPE],1
 je .sens_hint
 mov bx,3
 mov dx,44
 cmp word [bp+CHOPERR],0
 jne .too_many
 cmp word [bp+FOCUS],3
 je .count_hint
 cmp word [bp+FOCUS],10
 je .sens_hint
 cmp word [bp+FOCUS],5
 je .sens_hint
 cmp word [bp+FOCUS],8
 je .bpm_hint
 cmp word [bp+FOCUS],9
 je .bpm_hint
 mov si,msg_position
 call text
 mov si,[bp+SEL]
 shl si,2
 mov ax,[ss:bp+si+MARK]
 mov dx,[ss:bp+si+MARK+2]
 mov cx,4
 call numeric_display
 mov bx,54
 mov di,44
 call number
 jmp .chop_keys
.count_hint:
 mov si,msg_count
 call text
 mov ax,[bp+PARTS]
 xor dx,dx
 mov cx,3
 call numeric_display
 mov bx,48
 mov di,44
 call number
 jmp .chop_keys
.sens_hint:
 call draw_transient_fields
 jmp .chop_keys
.bpm_hint:
 mov si,msg_bpmparam
 call text
 mov ax,[bp+TEMPO]
 xor dx,dx
 mov cx,8
 call numeric_display
 mov bx,30
 mov di,44
 call number
 mov bx,108
 mov ax,4
 mov cx,[bp+DIVISION]
 shl ax,cl
 xor dx,dx
 mov cx,9
 call numeric_display
 call number
 mov bx,29
 mov cx,25
 cmp word [bp+FOCUS],8
 je .bpmfocus
 mov bx,107
 mov cx,19
.bpmfocus:
 mov dx,43
 mov ax,9
 call invert_rect
 jmp .chop_keys
.too_many:
 mov si,msg_toomany
 cmp word [bp+CHOPERR],2
 jne .hint
 mov si,msg_silent
.hint:
 call text
.chop_keys:
 cmp word [bp+PAGE],15
 jne .regular_chop
 mov si,msg_lazy_keys
 jmp .keys
.regular_chop:
 mov si,msg_chopkeys
 cmp word [bp+TYPE],0
 jne .keys
 mov si,msg_manualkeys
 jmp .keys
.confirm:
 mov bx,3
 mov dx,15
 mov si,msg_destpgm
 call text
 mov ax,[bp+DESTPGM]
 inc ax
 cmp word [bp+NUMCOUNT],0
 je .program_value
 mov ax,[bp+NUMVALUE]
.program_value:
 xor dx,dx
 mov bx,60
 mov di,15
 call number
 mov bx,100
 mov dx,15
 mov si,msg_programwheel
 call text
 mov bx,3
 mov dx,35
 mov si,msg_confirm
 call text
 mov bx,138
 mov ax,[bp+BANK]
 shr ax,4
 add ax,'A'
 call character
 mov bx,144
 mov si,msg_padrange
 call text
 mov ax,[bp+NMARK]
 xor dx,dx
 mov bx,174
 mov di,35
 call number
 mov bx,3
 mov dx,44
 mov si,msg_original
 cmp word [bp+OVERWRITE],1
 jne .not_overwrite
 mov si,msg_replacepads
.not_overwrite:
 cmp word [bp+ERR],-7
 jne .not_full
 mov si,msg_programfull
.not_full:
 cmp word [bp+ERR],-6
 jne .map_error
 mov si,msg_nocuts
 jmp .confirm_msg
.map_error:
 cmp word [bp+ERR],-4
 jne .confirm_msg
 mov si,msg_maperror
.confirm_msg:
 call text
 mov si,msg_assignkeys
 call softkeys
 jmp .flush
.result:
 mov bx,3
 mov dx,35
 mov si,msg_created
 call text
 mov ax,[bp+CREATED]
 xor dx,dx
 mov bx,90
 mov di,35
 call number
 mov bx,3
 mov dx,44
 mov si,msg_complete
 cmp word [bp+ERR],0
 je .resulttext
 mov si,msg_failed
 cmp word [bp+ERR],-8
 jne .ramerr
 mov si,msg_rollbackfailed
 jmp .resulttext
.ramerr:
 cmp word [bp+ERR],-5
 jne .sloterr
 mov si,msg_ramlimit
.sloterr:
 cmp word [bp+ERR],-9
 jne .slot_count
 mov si,msg_shortzone
 jmp .resulttext
.slot_count:
 cmp word [bp+ERR],-3
 jne .resulttext
 mov si,msg_slotlimit
.resulttext:
 call text
 mov si,msg_resultkeys
 jmp .keys
.delete:
 mov bx,3
 mov dx,2
 mov si,msg_deletetitle
 call text
 mov ax,[bp+DELETEID]
 mov cx,36
 mul cx
 mov si,ax
 add si,0x4800
 mov ax,0xa2ae
 mov es,ax
 mov dx,16
 mov cx,16
.delete_name:
 mov al,[es:si]
 call character
 inc si
 add bx,6
 loop .delete_name
 mov bx,3
 mov dx,32
 mov si,msg_deleteinfo
 call text
 mov si,msg_deletekeys
 call softkeys
 jmp .flush
 .types:
 mov bx,3
 mov dx,2
 mov si,msg_typetitle
 call text
 mov dx,14
 mov si,msg_typeinfo1
 call text
 mov dx,22
 mov si,msg_typeinfo2
 call text
 mov dx,30
 mov si,msg_typeinfo3
 call text
 mov dx,38
 mov si,msg_typeinfo4
 call text
 mov dx,46
 mov si,msg_typeinfo5
 call text
 mov si,msg_typekeys
 call softkeys
 jmp .flush
.list:
 mov bx,4
 mov dx,2
 mov si,msg_listtitle
 call text
 mov ax,[bp+LISTIDX]
 cmp word [bp+NS],0
 je .list_count
 inc ax
.list_count:
 xor dx,dx
 mov bx,174
 mov di,2
 call number
 mov ax,'/'
 mov bx,194
 mov dx,2
 call character
 mov ax,[bp+NS]
 xor dx,dx
 mov bx,204
 call number
 mov dx,11
 call horizontal_rule
 mov si,[bp+LISTIDX]
 and si,0xfffc
 mov di,14
.listrow:
 cmp si,[bp+NS]
 jae .listkeys
 mov ax,si
 inc ax
 xor dx,dx
 mov bx,8
 call number
 xor ax,ax
 mov al,[ss:bp+si+IDS]
 mov cx,36
 mul cx
 mov bx,ax
 add bx,0x4800
 mov ax,0xa2ae
 mov es,ax
 push si
 mov si,bx
 mov bx,36
 mov dx,di
 mov cx,16
.listname:
 mov al,[es:si]
 call character
 inc si
 add bx,6
 loop .listname

 pop si
 push si
 xor ax,ax
 mov al,[ss:bp+si+IDS]
 mov cx,36
 mul cx
 mov bx,ax
 add bx,0x4800
 mov si,msg_mono
 cmp byte [es:bx+19],0
 je .list_format
 mov si,msg_stereo
.list_format:
 mov bx,174
 mov dx,di
 call text
 pop si
 cmp si,[bp+LISTIDX]
 jne .not_selected
 push si
 mov bx,4
 mov dx,di
 dec dx
 mov cx,226
 mov ax,9
 call invert_rect
 pop si
.not_selected:
 inc si
 add di,10
 cmp di,54
 jb .listrow
.listkeys:

 mov bx,236
 mov dx,14
.track:
 call pixel
 inc dx
 cmp dx,51
 jb .track
 mov ax,[bp+LISTIDX]
 mov cx,34
 mul cx
 mov cx,[bp+NS]
 cmp cx,1
 jbe .thumb_start
 dec cx
 div cx
 jmp .thumb_pos
.thumb_start:
 xor ax,ax
.thumb_pos:
 add ax,14
 mov dx,ax
 mov cx,3
.thumb:
 mov bx,235
 call pixel
 mov bx,237
 call pixel
 inc dx
 loop .thumb
 mov si,msg_listkeys
 jmp .footer
.keys:
 call softkeys
 jmp .flush
.footer:
 cmp word [bp+PAGE],5
 jne .flush
 call softkeys
.flush:
 cmp word [bp+LCDVALID],0
 jne .mode_ready
 call graphics_setup
.mode_ready:

 xor di,di
 mov bx,0xffff
 mov cx,1920
.byte:
 test di,31
 jnz .pixelbyte
 cmp word [bp+LSTATE],2
 jne .pixelbyte
 call 0xb99a:0x100c
.pixelbyte:
 mov al,[ss:bp+di+FB]
 cmp word [bp+LCDVALID],0
 je .changed
 cmp al,[ss:bp+di+LCDPREV]
 je .next_byte
.changed:
 cmp bx,di
 je .write
 mov ax,di
 mov ah,0x0a
 call lcd_write
 mov ax,di
 mov al,ah
 mov ah,0x0b
 call lcd_write
 mov bx,di
.write:
 mov al,[ss:bp+di+FB]
 mov [ss:bp+di+LCDPREV],al
 mov ah,0x0c
 call lcd_write
 inc bx
.next_byte:
 inc di
 loop .byte
 mov word [bp+LCDVALID],1
 pop es
 popa
 ret
draw_marker:
 pusha
 call position_x
 mov bx,ax
 mov dx,13
.line:

 dec bx
 call clear_pixel
 add bx,2
 call clear_pixel
 dec bx
 call pixel
 inc dx
 cmp dx,40
 jb .line
 popa
 ret
position_x:
 sub ax,[bp+VIEWSTART]
 sbb dx,[bp+VIEWSTART+2]
 jnc .nonnegative
 mov ax,5
 ret
.nonnegative:
 cmp dx,[bp+VIEWLEN+2]
 ja .right
 jb .inside
 cmp ax,[bp+VIEWLEN]
 jae .right
.inside:
 mov cx,230
 call mul32

 push word [bp+VIEWLEN+2]
 push word [bp+VIEWLEN]
 push dx
 push ax
 call 0xf800:0x20fa
 add ax,5
 ret
.right:
 mov ax,234
.x:
 ret
draw_selection:
 pusha
 mov si,[bp+SEL]
 shl si,2
 mov ax,[ss:bp+si+MARK-4]
 mov dx,[ss:bp+si+MARK-2]
 push si
 call position_x
 pop si
 push ax
 mov ax,[ss:bp+si+MARK]
 mov dx,[ss:bp+si+MARK+2]
 call position_x
 mov si,ax
 pop bx
 mov dx,39
.bar:
 call pixel
 inc bx
 cmp bx,si
 jbe .bar
 mov bx,si
 mov dx,13
 call pixel
 dec bx
 call pixel
 add bx,2
 call pixel
 popa
 ret

msg_empty db 'NO SOUND - LOAD OR SAMPLE FIRST',0
msg_analyzing db 'WAVEFORM PENDING',0
msg_wait db 'PLEASE WAIT',0
msg_load db 'DISK: LOAD A SOUND',0
msg_exit db 'MAIN SCREEN: EXIT',0
msg_pitch db 'PITCH:',0
msg_filter db 'FILTER:',0
msg_level db 'LEVEL:',0
msg_mono db 'MONO',0
msg_stereo db 'STEREO',0
msg_note db 'NOTE:',0
msg_unassigned db '-- NO PAD',0
msg_keys db 'START     END       CHOP      SOUNDS',0
msg_assignkeys db 'ADD PADS  FREE PGM            CANCEL',0
msg_tools db 'PITCH     FILTER    LEVEL     BACK',0
msg_sens db 'SENS:',0
msg_position db 'POSITION:',0
msg_count db 'SLICES:',0
msg_chopkeys db 'TYPE      EDIT      ASSIGN    BACK',0
msg_confirm db 'ADD TO PADS BANK',0
msg_original db 'ONLY CHOPS / ORIGINAL KEPT IN SOUNDS',0
msg_silent db 'NO AUDIBLE ATTACKS',0
msg_created db 'SOUNDS CREATED:',0
msg_complete db 'CHOPS READY ON PADS',0
msg_failed db 'STOPPED: NAME, SLOT OR MEMORY LIMIT',0
msg_listtitle db 'SOUND LIBRARY',0
msg_listkeys db 'EDIT      DELETE    RENAME    BACK',0
msg_resultkeys db 'SOUNDS                        BACK',0
msg_manualkeys db 'TYPE      SPLIT     ASSIGN    BACK',0
msg_toomany db '>16 SLICES: CHANGE BPM/DIV OR TRIM',0
msg_bpmparam db 'BPM:       DIV:1/',0
msg_padrange db '01-',0
msg_gap db 'GAP:',0
msg_gapunit db 'MS',0
msg_rollbackfailed db 'CLEANUP FAILED: CHECK SOUNDS',0
msg_maperror db 'FIX OFF/DUPLICATE PAD MAP FIRST',0
msg_typetitle db 'CHOP',0
msg_typeinfo1 db '1  MANUAL',0
msg_typeinfo2 db '2  TRANSIENT',0
msg_typeinfo3 db '3  LAZY CHOP',0
msg_typeinfo4 db '4  BPM / MUSICAL DIVISION',0
msg_typeinfo5 db '5  REGIONS / EQUAL PARTS',0
msg_typekeys db '                              BACK',0
msg_tmanual db 'MANUAL',0
msg_tauto db 'TRANSIENTS',0
msg_tgrid db 'REGIONS',0
msg_tbpm db 'MUSICAL',0
type_names dw msg_tmanual,msg_tauto,msg_tgrid,msg_tbpm
font:
 incbin 'font.bin'

msg_zoomkeys db 'START     END       PLAY      BACK',0
msg_deletetitle db 'DELETE SOUND FROM RAM',0
msg_deleteinfo db 'PAD ASSIGNMENTS WILL BE REMOVED',0
msg_deletekeys db 'DELETE                        CANCEL',0
msg_ramlimit db 'NOT ENOUGH SAMPLE RAM - NOTHING CREATED',0
msg_slotlimit db '128 SOUND LIMIT - NOTHING CREATED',0

msg_nocuts db 'NO CUTS: ADD A MARKER OR TRIM FIRST',0

fifo_read_hook:
 mov cl,[bx+si+8]
 push ax
 push bp
 push si
 push di
 mov di,sp
 mov ax,ds
 cmp ax,0x8010
 jne .done
 cmp bx,0x12bc
 jne .done
 cmp cl,0x1c
 je .tag
 cmp cl,0x1d
 jne .done
.tag:

 cmp word [ss:di+20],0xd6e0
 jne .native
 mov ax,[ss:di+18]
 cmp ax,0x46
 je .raw
 cmp ax,0x53
 jne .native
.raw:
 mov si,[ss:di+12]
 cmp word [ss:si+4],0xbde3
 jne .native
 mov si,[ss:si]
 cmp word [ss:si+4],0xf100
 je .done
.native:
 cmp cl,0x1c
 jne .minus
 mov cl,'+'
 jmp .done
.minus:
 mov cl,'-'
.done:
 pop di
 pop si
 pop bp
 pop ax
 jmp 0xfb00:0x06dd

horizontal_rule:
 pusha
 mov bx,3
.loop:
 call pixel
 inc bx
 cmp bx,237
 jb .loop
 popa
 ret

invert_rect:
 pusha
 mov di,ax
.row:
 push bx
 push cx
.col:
 push bx
 push cx
 push dx
 mov si,bx
 and bx,7
 mov cx,bx
 mov al,1
 shl al,cl
 shr si,3
 mov cl,al
 mov ax,dx
 mov bx,30
 mul bx
 add si,ax
 xor [ss:bp+si+FB],cl
 pop dx
 pop cx
 pop bx
 inc bx
 loop .col
 pop cx
 pop bx
 inc dx
 dec di
 jnz .row
 popa
 ret

msg_enterconfirm db 'ENTER: SET VALUE',0

msg_destpgm db 'PROGRAM:',0
msg_programwheel db 'WHEEL: SELECT 01-24',0
msg_replacepads db 'OCCUPIED PADS: ADD AGAIN TO REPLACE',0
msg_programfull db 'NO EMPTY PROGRAM / SELECT WITH WHEEL',0

%include "edit_values.asm"

trim_page:
 mov word [bp+PAGE],13
 mov word [bp+FOCUS],0
 jmp redraw
trim_start:
 mov word [bp+FOCUS],0
 cmp word [bp+ZOOM],0
 jne refresh_zoom
 jmp redraw
trim_end:
 mov word [bp+FOCUS],1
 cmp word [bp+ZOOM],0
 jne refresh_zoom
 jmp redraw

effects_sound_name:
 cmp word [bp+REC],0
 je .done
 cmp word [bp+PAGE],9
 jne .options
 mov dx,46
 mov bx,3
 jmp .name
.options:
 mov dx,2
 mov bx,117
.name:
 push bx
 call record_ptr
 mov si,bx
 pop bx
 mov cx,13
.loop:
 mov al,[es:si]
 inc si
 call character
 add bx,6
 loop .loop
.done:
 mov bx,210
 mov dx,2
 call 0xf080:0x400
 jc .pad_done
 push ax
 shr al,4
 add al,'A'
 call character
 pop ax
 and ax,15
 inc ax
 mov cl,10
 div cl
 push ax
 add al,'0'
 mov bx,216
 call character
 pop ax
 mov al,ah
 add al,'0'
 mov bx,222
 call character
.pad_done:
 mov bx,3
 ret

times 0x2ff0-($-$$) db 0xff

call position_x
retf
times 0x3000-($-$$) db 0xff
section .extension start=0xd400
%include "lazy.asm"
%include "review.asm"

%include "process.asm"
stop_preview:
 call 0xfbb0:432
 or ax,ax
 jz .done
 call 0xfbb0:416
.done:
 ret

%include "live_editor.asm"
%include "live_value.asm"
%include "softkeys.asm"
%include "commit.asm"
%include "edit_values_tail.asm"

check_region_lengths:
 xor si,si
 mov cx,[bp+NMARK]
 jcxz .bad
.region:
 mov ax,[ss:bp+si+MARK+4]
 mov dx,[ss:bp+si+MARK+6]
 sub ax,[ss:bp+si+MARK]
 sbb dx,[ss:bp+si+MARK+2]
 jc .bad
 or dx,dx
 jnz .next
 cmp ax,441
 jb .bad
.next:
 add si,4
 loop .region
 clc
 ret
.bad:
 stc
 ret
msg_shortzone db 'ZONE TOO SHORT / MINIMUM 441 FRAMES',0

edit_menu:
 call stop_preview
 mov bx,[bp+SID]
 call 0x7400:0xc0
 cmp ax,1
 je normalize_entry
 call graphics
 jmp redraw
msg_rootkeys db 'PLAY/STP  CHOP      PROCESS   SOUNDS',0
msg_trimkeys db 'START     END       COPY ZONE SOUNDS',0

menu_numeric:
 cmp al,'1'
 je soft1
 cmp al,'2'
 je soft2
 cmp al,'3'
 je soft3
 cmp al,'4'
 je soft4
 jmp wait_event

native_filter_page:
 cmp word [bp+PAGE],10
 je .open
 mov ax,[bp+PAGE]
 mov [bp+FILTERPARENT],ax
.open:
 call stop_preview
 cmp word [bp+FXMODE],0
 jne .native
 call filter_ptr
 jc redraw
 mov [0xd6ad],al
.native:
 xor ax,ax
 call 0xfbb0:384
 xor ax,ax
 int 0x43
 call 0xb99a:0x600
 cmp al,0x75
 je .back
 cmp al,0x79
 je .back
 cmp al,0x7a
 je .back
 mov [bp+EXITKEY],ax
 jmp leave_editor
.back:
 mov ax,[bp+FILTERPARENT]
 mov [bp+PAGE],ax
.mode:
 cmp word [bp+PAGE],9
 jb .graphics
 mov ax,1
 call 0xfbb0:384
.graphics:
 call 0xb99a:0x300
 jc .draw
 cmp al,[0xe40a]
 jne select_sound
.draw:
 call graphics
 jmp redraw

effects_entry_mode:
 cmp word [bp+FXMODE],0
 je .done
 mov word [bp+PAGE],9
 mov word [bp+PTYPE],3
 mov ax,1
 call 0xfbb0:384
.done:
 ret

processing_label:
 call text
 or byte [ss:bp+FB+51*30+18],14
 ret

resample_entry:
 mov bx,[bp+SID]
 call 0x7400:0
 call graphics
 jmp redraw

section .extra start=0x9790
%include "slice26.asm"
%include "numeric.asm"

clear_pixel:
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
 not bl
 and [ss:bp+si+FB],bl
.done: popa
 ret

msg_proc_stretch db 'TIME STRETCH',0
times 0x470-($-$$) db 0xff

section .warm start=0xaa10
warm_chops:
 pusha
 xor si,si
.loop:
 cmp si,[bp+CREATED]
 jae .first
 xor ax,ax
 mov al,[ss:bp+si+NEWIDS]
 call .record
 call scan_wave_raw
 inc si
 jmp .loop
.first:
 mov ax,[bp+FIRSTID]
 call .record
 call 0xf080:0x7a0
 mov word [bp+SLVALID],0
 mov word [bp+NMARK],0
 mov ax,[bp+ST]
 mov dx,[bp+ST+2]
 mov [bp+ORIGST],ax
 mov [bp+ORIGST+2],dx
 mov ax,[bp+EN]
 mov dx,[bp+EN+2]
 mov [bp+ORIGEN],ax
 mov [bp+ORIGEN+2],dx
 xor ax,ax
 mov al,[bp+PADNOTES]
 mov [bp+PADNOTE],ax
 mov [0xd6ad],al
 call 0xf080:0x590
 xor si,si
.find:
 cmp si,[bp+NS]
 jae .done
 xor ax,ax
 mov al,[ss:bp+si+IDS]
 cmp ax,[bp+SID]
 je .found
 inc si
 jmp .find
.found:
 mov [0xe40a],si
.done:
 popa
 retf
.record:
 mov [bp+SID],ax
 mov cx,36
 mul cx
 add ax,0x4800
 mov [bp+REC],ax
 call load_record
 call full_view
 ret

selected_sound_defaults:
 cmp word [bp+FXMODE],0
 je .done
 push ax
 call process_defaults
 pop ax
.done:
 ret

draw_processing:
 call 0xb99a:0x1180
 mov bx,90
 mov dx,44
 mov si,msg_processing
 call processing_label
 ret
msg_processing db 'Processing',0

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

msg_bpm_required db 'SET SOURCE BPM',0

section .spare start=0x9f70
ensure_selected_bpm:
 pusha
 mov cx,1
 mov bx,[bp+SID]
 mov ax,10
 call 0xb99a:0x9c0
 cmp dx,0x8000
 jne .ready
 mov word [bp+LCDVALID],0
.ready:
 popa
 ret

fine_wave_join:
 cmp word [bp+VIEWLEN+2],0
 jne .done
 cmp word [bp+VIEWLEN],240
 ja .done
 or di,di
 jz .remember
 cmp word [bp-6960],dx
 jae .bottom
 mov dx,[bp-6960]
.bottom:
 cmp word [bp-6962],cx
 jbe .remember
 mov cx,[bp-6962]
.remember:
 push ax
 mov al,[ss:bp+si+PEAKS+1]
 cbw
 imul ax,ax,13
 sar ax,7
 neg ax
 add ax,26
 mov [bp-6960],ax
 mov al,[ss:bp+si+PEAKS]
 cbw
 imul ax,ax,13
 sar ax,7
 neg ax
 add ax,26
 mov [bp-6962],ax
 pop ax
.done:
 ret

time_coefficient:
 mov ax,bx
 shr ax,1
 add ax,1486
 xor dx,dx
 div bx
 ret
percent_coefficient:
 mov cx,32767
 mul cx
 mov cx,100
 div cx
 ret
