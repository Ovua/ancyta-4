bits 16
cpu 186
org 0
%define CHOPBEATS -3812
%define PADCOUNT -3814
%define TSCORES -3942
%define TCAND -6946
%define TTHRESH -6948
%define TFIRST -6952
%define CACHEHAND -6868
%define WAVEPENDING -6862
%define WAVEQUANT -6864
%define FASTPAD -6866
%define WAVEMETA -7900
%define SLTUNES -3810
%define SLVALID -6852
%define CHOPST -6856
%define CHOPEN -6860
%define LOADINGTICK -6830
%define FXMODE -6826
%define FXINDEX -6828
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
%define MARK -3618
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
%define PADNOTES -3682
%define TARGETPGM -3298
%define PADMODE -3300
%define ZOOM -3302
%define VIEWSTART -3306
%define VIEWLEN -3310
%define FREEWORDS -3314
%define DELETEID -3316
%define NEWIDS -3746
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
%define WAVESTATUS -8178
scan_wave_raw:
 pusha
 mov word [bp+WAVESTATUS],0
 mov word [bp+WAVEPREVIEW],0
 mov ax,[bp+VIEWLEN]
 mov dx,[bp+VIEWLEN+2]
 or ax,dx
 jz .done
 mov ax,[bp+VIEWLEN]
 mov cx,240
 call 0xf100:0x4c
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
 mov cx,256
 or dx,dx
 jnz .dma
 cmp ax,cx
 jae .dma
 mov cx,ax
.dma:
 or cx,cx
 jz .failed
 mov [bp+WBUFCOUNT],cx
 call 0x6c00:0x14c0
 jc .cancelled
 push 1
 push 0
 push cx
 push word [bp+SRC+2]
 push word [bp+SRC]
 push ss
 lea ax,[bp+PLBUF]
 push ax
 call 0x6c00:0x1300
 jc .dma_failed
 add sp,14
 mov ax,11
 call 0xb99a:0x9c0
 mov ax,[bp+WBUFCOUNT]
 add [bp+SRC],ax
 adc word [bp+SRC+2],0
 lea ax,[bp+PLBUF]
 mov [bp+WBUFPTR],ax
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
 mov ax,[ss:si]
 add si,2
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
 retf
.dma_failed:
 add sp,14
.failed:
 mov word [bp+WAVESTATUS],1
 jmp .abort
.cancelled:
 mov word [bp+WAVESTATUS],2
.abort:
 call 0x6c00:0x1500
 popa
 mov word [bp+BUSY],0
 mov word [bp+WAVEPENDING],0
 retf
