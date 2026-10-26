.intel_syntax noprefix
.code16
.arch i186
.section .text
.equ CHOPBEATS,-3812
.equ PADCOUNT,-3814
.equ TSCORES,-3942
.equ TCAND,-6946
.equ TTHRESH,-6948
.equ TFIRST,-6952
.equ CACHEHAND,-6868
.equ WAVEPENDING,-6862
.equ WAVEQUANT,-6864
.equ FASTPAD,-6866
.equ WAVEMETA,-7900
.equ SLTUNES,-3810
.equ SLVALID,-6852
.equ CHOPST,-6856
.equ CHOPEN,-6860
.equ LOADINGTICK,-6830
.equ FXMODE,-6826
.equ FXINDEX,-6828
.equ SATDRIVE,-6820
.equ SATMIX,-6822
.equ SATOUT,-6824
.equ REC,-2
.equ SID,-4
.equ NS,-6
.equ FOCUS,-8
.equ PAGE,-10
.equ PARTS,-12
.equ SEL,-14
.equ SENS,-16
.equ LEN,-20
.equ ST,-24
.equ EN,-28
.equ BASE,-32
.equ STEP,-36
.equ REM,-38
.equ ACC,-40
.equ POS,-44
.equ LEFT,-48
.equ SRC,-52
.equ CNT,-54
.equ MIN,-56
.equ MAX,-58
.equ COL,-60
.equ STEREO,-62
.equ CHAN,-64
.equ TUNE,-66
.equ EXITKEY,-68
.equ INCR,-70
.equ NMARK,-72
.equ PREV,-74
.equ LAST,-76
.equ TEMP,-80
.equ ORIGST,-84
.equ ORIGEN,-88
.equ CREATED,-90
.equ ERR,-92
.equ DEST,-96
.equ COPYLEN,-100
.equ NEWID,-102
.equ SERIAL,-104
.equ EXPORTIDX,-106
.equ LEVEL,-108
.equ BUSY,-110
.equ NAME,-128
.equ NUM,-144
.equ PEAKS,-624
.equ MARK,-3618
.equ NAMES,-1212
.equ IDS,-1340
.equ FB,-3260
.equ LISTIDX,-3262
.equ LISTBACK,-3264
.equ TYPE,-3266
.equ TEMPO,-3268
.equ DIVISION,-3270
.equ CHOPERR,-3272
.equ ASSIGN,-3274
.equ BANK,-3276
.equ FIRSTID,-3278
.equ PADNOTES,-3682
.equ TARGETPGM,-3298
.equ PADMODE,-3300
.equ ZOOM,-3302
.equ VIEWSTART,-3306
.equ VIEWLEN,-3310
.equ FREEWORDS,-3314
.equ DELETEID,-3316
.equ NEWIDS,-3746
.equ FINDSTART,-3336
.equ FINDEND,-3340
.equ FINDPOS,-3344
.equ FOUNDPOS,-3348
.equ FINDCHAN,-3350
.equ NUMVALUE,-3354
.equ NUMCOUNT,-3356
.equ NUMSIGN,-5474
.equ SPRIOR,-5476
.equ LUIROW,-5478
.equ PMIX,-6802
.equ POUTPUT,-6804
.equ PATTACK,-6806
.equ PRELEASE,-6808
.equ PDRY,-6810
.equ PATTCOEF,-6812
.equ PRELCOEF,-6814
.equ PMIXCOEF,-6816
.equ POUTCOEF,-6818
.equ SPERCENT,-6800
.equ LCDPREV,-5278
.equ LCDVALID,-5280
.equ TRIMFOCUS,-5282
.equ DESTPGM,-5284
.equ OVERWRITE,-5286
.equ OCCUPIED,-5288
.equ NEWPGM,-5290
.equ MINGAP,-5292
.equ GAPFRAMES,-5296
.equ PTYPE,-5298
.equ PVAL,-5300
.equ PAUX,-5302
.equ POUT,-5304
.equ PAB,-5306
.equ PFRAMES,-5310
.equ PDONE,-5314
.equ PINBASE,-5318
.equ POUTBASE,-5322
.equ PSTATE_L,-5324
.equ PSTATE_R,-5326
.equ PENV,-5328
.equ PCOEF,-5330
.equ PCOUNT,-5332
.equ PTEMP,-5336
.equ PGAIN,-5338
.equ PDIRTY,-5340
.equ PBUSY,-5342
.equ LSTATE,-5434
.equ LALLOC,-5436
.equ LSID,-5438
.equ LDRY,-5440
.equ LAUTOPLAY,-5442
.equ TOOLSPARENT,-5444
.equ SOUNDSPARENT,-5446
.equ LPOS,-5450
.equ LRAW,-5454
.equ LEND,-5456
.equ LPROC,-5458
.equ PCOMMIT,-5460
.equ PEDIT,-5462
.equ PRATIO,-5464
.equ PADNOTE,-5466
.equ PENDINGPAD,-5468
.equ PADAUTOPLAY,-5470
.equ FILTERPARENT,-5472
.equ PCANCEL,-5344
.equ PFILTER,-5346
.equ PNORMPEAK,-5348
.equ PNORMTARGET,-5350
.equ PFRACL,-5430
.equ PFRACR,-5432
.equ PLBUF,-6000
.equ PRBUF,-6512
.equ STACKSIZE,8192
.equ DMA,0xe75e
.equ RAW16,-7940
.equ WBUFCOUNT,-6870
.equ WBUFPTR,-6872
.equ WENDREAD,-6876
.equ WAVEPREVIEW,-6878
.equ WAVESTATUS,-8178
scan_wave_raw:
pusha
mov word ptr [bp+WAVESTATUS],0
mov word ptr [bp+WAVEPREVIEW],0
mov ax,[bp+VIEWLEN]
mov dx,[bp+VIEWLEN+2]
or ax,dx
jz scan_wave_raw.done
mov ax,[bp+VIEWLEN]
mov cx,240
lcall 0xf100,0x4c
mov [bp+STEP],ax
mov [bp+STEP+2],dx
mov [bp+REM],bx
mov word ptr [bp+CHAN],0
scan_wave_raw.channel:
mov word ptr [bp+COL],0
mov word ptr [bp+ACC],0
mov word ptr [bp+WBUFCOUNT],0
mov ax,[bp+BASE]
mov dx,[bp+BASE+2]
add ax,[bp+VIEWSTART]
adc dx,[bp+VIEWSTART+2]
cmp word ptr [bp+CHAN],0
je scan_wave_raw.start
add ax,[bp+LEN]
adc dx,[bp+LEN+2]
scan_wave_raw.start:
mov [bp+SRC],ax
mov [bp+SRC+2],dx
add ax,[bp+VIEWLEN]
adc dx,[bp+VIEWLEN+2]
mov [bp+WENDREAD],ax
mov [bp+WENDREAD+2],dx
scan_wave_raw.column:
mov ax,[bp+STEP]
mov dx,[bp+STEP+2]
mov bx,[bp+REM]
add [bp+ACC],bx
cmp word ptr [bp+ACC],240
jb scan_wave_raw.count
sub word ptr [bp+ACC],240
add ax,1
adc dx,0
scan_wave_raw.count:
mov [bp+TEMP],ax
mov [bp+TEMP+2],dx
mov bx,ax
or bx,dx
jnz scan_wave_raw.nonzero
inc ax
scan_wave_raw.nonzero:
mov [bp+LEFT],ax
mov [bp+LEFT+2],dx
mov bx,32767
mov dx,-32768
cmp word ptr [bp+CHAN],0
je scan_wave_raw.limits
mov si,[bp+COL]
shl si,2
mov bx,ss:[bp+si+RAW16]
mov dx,ss:[bp+si+RAW16+2]
scan_wave_raw.limits:
mov [bp+MIN],bx
mov [bp+MAX],dx
scan_wave_raw.chunk:
cmp word ptr [bp+WBUFCOUNT],0
jne scan_wave_raw.buffered
mov ax,[bp+WENDREAD]
mov dx,[bp+WENDREAD+2]
sub ax,[bp+SRC]
sbb dx,[bp+SRC+2]
mov cx,256
or dx,dx
jnz scan_wave_raw.dma
cmp ax,cx
jae scan_wave_raw.dma
mov cx,ax
scan_wave_raw.dma:
or cx,cx
jz scan_wave_raw.failed
mov [bp+WBUFCOUNT],cx
lcall 0x6c00,0x14c0
jc scan_wave_raw.cancelled
push 1
push 0
push cx
push word ptr [bp+SRC+2]
push word ptr [bp+SRC]
push ss
lea ax,[bp+PLBUF]
push ax
lcall 0x6c00,0x1300
jc scan_wave_raw.dma_failed
add sp,14
mov ax,11
lcall 0xb99a,0x9c0
mov ax,[bp+WBUFCOUNT]
add [bp+SRC],ax
adc word ptr [bp+SRC+2],0
lea ax,[bp+PLBUF]
mov [bp+WBUFPTR],ax
scan_wave_raw.buffered:
mov cx,[bp+WBUFCOUNT]
cmp word ptr [bp+LEFT+2],0
jne scan_wave_raw.count_ready
cmp cx,[bp+LEFT]
jbe scan_wave_raw.count_ready
mov cx,[bp+LEFT]
scan_wave_raw.count_ready:
mov [bp+CNT],cx
mov si,[bp+WBUFPTR]
mov bx,[bp+MIN]
mov dx,[bp+MAX]
scan_wave_raw.scan:
mov ax,ss:[si]
add si,2
cmp ax,bx
jge scan_wave_raw.minok
mov bx,ax
scan_wave_raw.minok:
cmp ax,dx
jle scan_wave_raw.maxok
mov dx,ax
scan_wave_raw.maxok:
loop scan_wave_raw.scan
mov [bp+MIN],bx
mov [bp+MAX],dx
mov ax,[bp+TEMP]
or ax,[bp+TEMP+2]
jz scan_wave_raw.store
mov [bp+WBUFPTR],si
mov ax,[bp+CNT]
sub [bp+WBUFCOUNT],ax
sub [bp+LEFT],ax
sbb word ptr [bp+LEFT+2],0
mov ax,[bp+LEFT]
or ax,[bp+LEFT+2]
jnz scan_wave_raw.chunk
scan_wave_raw.store:
mov si,[bp+COL]
shl si,2
mov ss:[bp+si+RAW16],bx
mov ss:[bp+si+RAW16+2],dx
inc word ptr [bp+COL]
cmp word ptr [bp+COL],240
jb scan_wave_raw.column
mov ax,[bp+CHAN]
cmp ax,[bp+STEREO]
jae scan_wave_raw.done
inc word ptr [bp+CHAN]
jmp scan_wave_raw.channel
scan_wave_raw.done:
lcall 0xf080,0x6c0
popa
mov word ptr [bp+BUSY],0
mov word ptr [bp+WAVEPENDING],0
mov word ptr [bp+WAVEQUANT],0
lcall 0xf080,0x594
retf
scan_wave_raw.dma_failed:
add sp,14
scan_wave_raw.failed:
mov word ptr [bp+WAVESTATUS],1
jmp scan_wave_raw.abort
scan_wave_raw.cancelled:
mov word ptr [bp+WAVESTATUS],2
scan_wave_raw.abort:
lcall 0x6c00,0x1500
popa
mov word ptr [bp+BUSY],0
mov word ptr [bp+WAVEPENDING],0
retf
