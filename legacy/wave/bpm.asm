%define B_ACTIVE 0x2000
%define B_N 0x2002
%define B_LAG 0x2004
%define B_BEST 0x2006
%define B_HITS 0x2008
%define B_MAX 0x2010
%define B_THR 0x2012
%define B_TEST 0x2016
%define B_EXACT 0x2018
%define B_SUM 0x201a
%define B_CURRENT_SUM 0x201c
bpm_clear_current:
 SAVE
 mov word [bp+BPM_MANUAL],0
 mov ax,CACHE_SEG
 mov es,ax
 mov byte [es:11],0
 RESTORE
 ret
bpm_begin:
 SAVE
 mov ax,0xa2ae
 mov es,ax
 mov word [es:B_ACTIVE],0
 cmp word [bp+BPM_MANUAL],0
 jne .done
 cmp word [bp+ZOOM],0
 jne .done
 cmp word [bp+VIEW_START],0
 jne .done
 cmp word [bp+VIEW_START+2],0
 jne .done

 mov ax,[bp+VIEW_LENGTH]
 cmp ax,[bp+LENGTH]
 jne .done
 mov ax,[bp+VIEW_LENGTH+2]
 cmp ax,[bp+LENGTH+2]
 jne .done
 call bpm_clear_current
 mov ax,[bp+LENGTH]
 mov dx,[bp+LENGTH+2]
 or dx,dx
 jnz .length
 cmp ax,44100
 jb .done
.length:
 cmp dx,13
 ja .limit
 jb .divide
 cmp ax,30032
 jae .limit
.divide:
 mov cx,882
 div cx
 or dx,dx
 jz .bins
 inc ax
 jmp .bins
.limit:
 mov ax,1000
.bins:
 mov [es:B_N],ax
 mov word [es:B_ACTIVE],1
 mov di,0x1000
 mov cx,1000
 xor ax,ax
 rep stosw
 mov word [es:B_HITS],0
 mov word [es:B_BEST],0
 mov word [es:B_EXACT],0
 mov word [es:B_MAX],0
 mov word [es:B_SUM],0
 mov word [es:B_SUM+2],0
.done:
 RESTORE
 ret
bpm_block:
 SAVE
 mov ax,0xa2ae
 mov es,ax
 cmp word [es:B_ACTIVE],1
 jne .inactive
 mov ax,[bp+POSITION]
 mov dx,[bp+POSITION+2]
 cmp dx,14
 jae .inactive
 mov cx,882
 div cx
 mov bx,ax
 mov di,882
 sub di,dx
 xor si,si
 mov cx,[bp+BLOCK]
 mov dx,[es:B_SUM]
 cmp word [bp+CHANNEL],0
 je .sample
 mov dx,[es:B_SUM+2]
.sample:
 cmp bx,[es:B_N]
 jae .done
 jcxz .done

 mov ax,[es:si]
 sub ax,dx
 jge .difference
 neg ax
.difference:
 mov al,ah
 xor ah,ah
 cmp ax,128
 jbe .activity_level
 mov ax,128
.activity_level:
 cmp al,[es:bx+0x13e8]
 jbe .activity_done
 mov [es:bx+0x13e8],al
.activity_done:
 mov dx,[es:si]
 mov ax,dx
 test ax,0x8000
 jz .magnitude
 neg ax
.magnitude:
 mov al,ah
 cmp al,[es:bx+0x1000]
 jbe .next
 mov [es:bx+0x1000],al
.next:
 cmp cx,8
 jbe .done
 sub cx,8
 add si,16
 sub di,8
 jg .sample
 add di,882
 inc bx
 jmp .sample
.done:
 cmp word [bp+CHANNEL],0
 jne .right_state
 mov [es:B_SUM],dx
 jmp .inactive
.right_state:
 mov [es:B_SUM+2],dx
.inactive:
 RESTORE
 ret

%define W_NORM 0x2020
%define W_LAYER 0x2024
%define W_PERIOD 0x2026
%define W_SCORE 0x2028
%define W_PRIMARY 0x202c
%define W_TOTAL 0x2030
%define W_MATCH 0x2034
%define W_OFFSET 0x2036
%define W_BEST 0x2038
%define W_BEST_PRIMARY 0x203c
%define W_BEST_MATCH 0x2040
%define W_BEST_OFFSET 0x2042
bpm_finish:
 SAVE
 mov ax,0xa2ae
 mov es,ax
 cmp word [es:B_ACTIVE],1
 jne .done
 mov word [es:B_ACTIVE],0
 mov word [es:B_BEST],0
.feature:
 mov word [es:B_HITS],0
 mov word [es:B_SUM],0
 mov word [es:B_SUM+2],0
 mov word [es:W_NORM],0
 mov word [es:W_NORM+2],0
 mov word [es:W_BEST],0
 mov word [es:W_BEST+2],0
 mov word [es:W_BEST_PRIMARY],0
 mov word [es:W_BEST_PRIMARY+2],0
 cmp word [es:B_BEST],0
 jne .activity_feature
 xor si,si
 xor dx,dx
 xor bx,bx
 xor cx,cx
 xor di,di
.rise:
 xor ax,ax
 mov al,[es:si+0x1000]
 push ax
 cmp ax,cx
 jae .previous_two
 mov ax,cx
.previous_two:
 cmp ax,di
 jae .held
 mov ax,di
.held:
 mov di,cx
 pop cx
 push ax
 sub ax,dx
 jnc .positive
 xor ax,ax
.positive:
 pop dx
 mov [es:si+0x1000],al
 cmp ax,bx
 jbe .rise_next
 mov bx,ax
.rise_next:
 inc si
 cmp si,[es:B_N]
 jb .rise
 jmp .weight_feature
.activity_feature:
 call bpm_activity_prepare
.weight_feature:
 cmp bx,3
 jb .fallback
 mov ax,bx
 xor dx,dx
 mov cx,12
 div cx
 cmp ax,2
 jae .threshold
 mov ax,2
.threshold:
 mov [es:B_THR],ax
 call bpm_peak_weight
 mov word [es:B_SUM],0
 mov word [es:B_SUM+2],0
 cmp word [es:B_HITS],4
 jb .fallback
 mov word [es:B_TEST],12
 mov word [es:B_MAX],75
.candidate:
 mov word [es:W_TOTAL],0
 mov word [es:W_TOTAL+2],0
 mov word [es:W_MATCH],0
 mov word [es:W_OFFSET],0
 mov word [es:W_LAYER],1
.layer:
 call scan_keyboard
 cmp word [bp+SCANKEY],0
 jne .done
 mov ax,0xa2ae
 mov es,ax
 mov ax,[es:B_TEST]
 mul word [es:W_LAYER]
 mov [es:W_PERIOD],ax
 mov si,ax
 xor bx,bx
 mov word [es:W_SCORE],0
 mov word [es:W_SCORE+2],0
 cmp si,[es:B_N]
 jae .layer_done
.correlate:
 mov ch,[es:si+0x1000]
 or ch,ch
 jz .advance
 xor dx,dx
 mov cl,[es:bx+0x1000]
 or bx,bx
 jz .plus_one
 mov al,[es:bx+0x0fff]
 cmp al,cl
 jbe .plus_one
 mov cl,al
 mov dx,1
.plus_one:
 mov al,[es:bx+0x1001]
 cmp al,cl
 jbe .multiply
 mov cl,al
 mov dx,-1
.multiply:

 cmp word [es:W_LAYER],1
 je .product
 cmp bx,2
 jb .plus_two
 mov al,[es:bx+0x0ffe]
 cmp al,cl
 jbe .plus_two
 mov cl,al
.plus_two:
 mov al,[es:bx+0x1002]
 cmp al,cl
 jbe .third
 mov cl,al
.third:
 cmp word [es:W_LAYER],3
 jne .product
 cmp bx,3
 jb .plus_three
 mov al,[es:bx+0x0ffd]
 cmp al,cl
 jbe .plus_three
 mov cl,al
.plus_three:
 mov al,[es:bx+0x1003]
 cmp al,cl
 jbe .product
 mov cl,al
.product:
 or cl,cl
 jz .advance
 mov al,ch
 mul cl
 add [es:W_SCORE],ax
 adc word [es:W_SCORE+2],0
 cmp word [es:W_LAYER],1
 jne .advance
 inc word [es:W_MATCH]
 add [es:W_OFFSET],dx
.advance:
 inc si
 inc bx
 cmp si,[es:B_N]
 jb .correlate
.layer_done:
 mov ax,[es:W_SCORE]
 mov dx,[es:W_SCORE+2]
 cmp word [es:W_LAYER],1
 jne .add_layer
 mov [es:W_PRIMARY],ax
 mov [es:W_PRIMARY+2],dx
 shl ax,1
 rcl dx,1
.add_layer:
 add [es:W_TOTAL],ax
 adc [es:W_TOTAL+2],dx
 inc word [es:W_LAYER]
 cmp word [es:W_LAYER],3
 jbe .layer
 cmp word [es:W_MATCH],3
 jb .next_candidate
 mov ax,[es:W_TOTAL]
 mov dx,[es:W_TOTAL+2]
 add [es:B_SUM],ax
 adc [es:B_SUM+2],dx

 mov ax,[es:W_PRIMARY]
 mov dx,[es:W_PRIMARY+2]
 shl ax,1
 rcl dx,1
 shl ax,1
 rcl dx,1
 cmp dx,[es:W_NORM+2]
 jb .next_candidate
 ja .compare_best
 cmp ax,[es:W_NORM]
 jb .next_candidate
.compare_best:
 call bpm_rank
 cmp dx,[es:W_BEST+2]
 jb .next_candidate
 ja .better
 cmp ax,[es:W_BEST]
 jbe .next_candidate
.better:
 mov [es:W_BEST],ax
 mov [es:W_BEST+2],dx
 mov ax,[es:B_TEST]
 mov [es:B_LAG],ax
 mov ax,[es:W_TOTAL]
 mov [es:W_BEST_PRIMARY],ax
 mov ax,[es:W_TOTAL+2]
 mov [es:W_BEST_PRIMARY+2],ax
 mov ax,[es:W_MATCH]
 mov [es:W_BEST_MATCH],ax
 mov ax,[es:W_OFFSET]
 mov [es:W_BEST_OFFSET],ax
.next_candidate:
 inc word [es:B_TEST]
 mov ax,[es:B_TEST]
 cmp ax,[es:B_MAX]
 jbe .candidate
 call bpm_validate
 or ax,ax
 jz .fallback
 mov ax,[es:W_BEST]
 or ax,[es:W_BEST+2]
 jz .done

 mov ax,[es:W_BEST_OFFSET]
 mov cx,256
 imul cx
 idiv word [es:W_BEST_MATCH]
 mov bx,ax
 mov ax,[es:B_LAG]
 mov cl,8
 shl ax,cl
 add bx,ax
 call bpm_refine_long
 cmp word [bp+SCANKEY],0
 jne .done
 mov cx,bx
 shr bx,1
 mov ax,3000
 mov dx,256
 mul dx
 add ax,bx
 adc dx,0
 div cx
 cmp ax,40
 jb .fallback
 cmp ax,240
 ja .fallback
 mov dx,CACHE_SEG
 mov es,dx
 mov [es:11],al
 jmp .done
.fallback:
 cmp word [bp+SCANKEY],0
 jne .done
 cmp word [es:B_BEST],0
 jne .done
 mov word [es:B_BEST],1
 jmp .feature
.done:
 RESTORE
 ret
%define R_TEST 0x2044
%define R_SCORE 0x2046
%define R_BEST 0x204a
%define R_LAG 0x204e
%define R_MATCH 0x2050
%define R_DISTANCE 0x2052

bpm_refine_long:
 push ax
 push cx
 push dx
 push si
 push di
 push es
 push bx
 mov word [es:B_EXACT],8
.try:

 mov di,sp
 mov ax,[ss:di]
 mov cl,5
 mov dx,16
 cmp word [es:B_EXACT],8
 je .center_scale
 mov cl,6
 mov dx,32
.center_scale:
 add ax,dx
 shr ax,cl
 mov [es:W_BEST_OFFSET],ax
 sub ax,[es:B_EXACT]
 mov [es:R_TEST],ax
 mov word [es:R_BEST],0
 mov word [es:R_BEST+2],0
 mov word [es:R_LAG],0
 mov word [es:R_DISTANCE],9
.candidate:
 call scan_keyboard
 cmp word [bp+SCANKEY],0
 jne .done
 mov ax,0xa2ae
 mov es,ax
 mov word [es:B_SUM],0
 mov word [es:B_SUM+2],0
 mov word [es:R_MATCH],0
 mov word [es:B_TEST],1
.layer:
 mov word [es:R_SCORE],0
 mov word [es:R_SCORE+2],0
 mov ax,[es:R_TEST]
 mul word [es:B_TEST]
 mov cx,[es:B_EXACT]
 shr cx,1
 add ax,cx
 xor dx,dx
 mov cx,[es:B_EXACT]
 div cx
 mov si,ax
 cmp si,[es:B_N]
 jae .layer_done
 xor bx,bx
.correlate:
 mov al,[es:si+0x1000]
 mov cl,[es:bx+0x1000]
 mul cl
 or ax,ax
 jz .advance
 inc word [es:R_MATCH]
 add [es:R_SCORE],ax
 adc word [es:R_SCORE+2],0
.advance:
 inc si
 inc bx
 cmp si,[es:B_N]
 jb .correlate
.layer_done:
 mov ax,[es:R_SCORE]
 mov dx,[es:R_SCORE+2]
 mov cx,[es:B_EXACT]
.weight:
 cmp cx,[es:B_TEST]
 jbe .weighted
 shl ax,1
 rcl dx,1
 shr cx,1
 jmp .weight
.weighted:
 add [es:B_SUM],ax
 adc [es:B_SUM+2],dx
 shl word [es:B_TEST],1
 mov ax,[es:B_TEST]
 cmp ax,[es:B_EXACT]
 jbe .layer
 cmp word [es:R_MATCH],3
 jb .next
 mov ax,[es:B_SUM+2]
 cmp ax,[es:R_BEST+2]
 jb .next
 ja .better
 mov ax,[es:B_SUM]
 cmp ax,[es:R_BEST]
 jb .next
 ja .better
 mov ax,[es:W_BEST_OFFSET]
 sub ax,[es:R_TEST]
 jns .distance
 neg ax
.distance:
 cmp ax,[es:R_DISTANCE]
 jae .next
.better:
 mov ax,[es:B_SUM]
 mov [es:R_BEST],ax
 mov ax,[es:B_SUM+2]
 mov [es:R_BEST+2],ax
 mov ax,[es:R_TEST]
 mov [es:R_LAG],ax
 mov ax,[es:W_BEST_OFFSET]
 sub ax,[es:R_TEST]
 jns .save_distance
 neg ax
.save_distance:
 mov [es:R_DISTANCE],ax
.next:
 inc word [es:R_TEST]
 mov ax,[es:W_BEST_OFFSET]
 add ax,[es:B_EXACT]
 cmp [es:R_TEST],ax
 jbe .candidate
 mov ax,[es:R_LAG]
 or ax,ax
 jnz .result
 cmp word [es:B_EXACT],8
 jne .done
 mov word [es:B_EXACT],4
 jmp .try
.result:
 mov cl,6
 cmp word [es:B_EXACT],8
 jne .scale
 mov cl,5
.scale:
 shl ax,cl
 mov di,sp
 mov [ss:di],ax
.done:
 pop bx
 pop es
 pop di
 pop si
 pop dx
 pop cx
 pop ax
 ret

bpm_activity_prepare:
 xor si,si
 xor bx,bx
 xor dx,dx
 xor di,di
.next:
 xor ax,ax
 mov al,[es:si+0x13e8]
 mov cx,ax
 add ax,dx
 push cx
 mov cx,si
 inc cx
 cmp cx,[es:B_N]
 jae .last
 add al,[es:si+0x13e9]
 adc ah,0
 mov cx,3
 or si,si
 jnz .divide
 mov cx,2
 jmp .divide
.last:
 mov cx,2
.divide:
 xor dx,dx
 div cx
 pop dx
 push ax
 sub ax,di
 jge .magnitude
 neg ax
.magnitude:
 pop di
 or si,si
 jnz .store
 xor ax,ax
.store:
 mov [es:si+0x1000],al
 cmp ax,bx
 jbe .advance
 mov bx,ax
.advance:
 inc si
 cmp si,[es:B_N]
 jb .next
 ret

bpm_peak_weight:
 mov word [es:B_EXACT],0xffff
 mov word [es:B_SUM],0
 xor si,si
 xor bx,bx
 xor dx,dx
.next:
 xor ax,ax
 mov al,[es:si+0x1000]
 mov di,ax
 cmp ax,[es:B_THR]
 jb .zero
 cmp ax,bx
 jb .zero
 cmp ax,dx
 jb .zero
 mov cx,si
 inc cx
 cmp cx,[es:B_N]
 jae .keep
 cmp al,[es:si+0x1001]
 jbe .zero
 inc cx
 cmp cx,[es:B_N]
 jae .keep
 cmp al,[es:si+0x1002]
 jbe .zero
.keep:
 inc word [es:B_HITS]
 cmp di,[es:B_EXACT]
 jae .minimum_kept
 mov [es:B_EXACT],di
.minimum_kept:
 cmp di,[es:B_SUM]
 jbe .maximum_kept
 mov [es:B_SUM],di
.maximum_kept:
 push bx
 mov bx,bpm_sqrt-$$
 cs xlatb
 pop bx
 jmp .store
.zero:
 xor ax,ax
.store:
 mov [es:si+0x1000],al
 push dx
 mul al
 add [es:W_NORM],ax
 adc word [es:W_NORM+2],0
 pop dx
 mov dx,bx
 mov bx,di
 inc si
 cmp si,[es:B_N]
 jb .next
 mov ax,[es:B_EXACT]
 mov cx,5
 mul cx
 mov cx,[es:B_SUM]
 shl cx,1
 shl cx,1
 mov word [es:B_EXACT],0
 cmp ax,cx
 jb .done
 mov word [es:B_EXACT],1
.done:
 ret

bpm_rank:
 mov ax,[es:W_TOTAL]
 mov dx,[es:W_TOTAL+2]
 cmp word [es:B_TEST],38
 jae .done
 cmp word [es:B_TEST],19
 jae .preferred
 cmp word [es:B_EXACT],1
 jne .done
.preferred:
 push bx
 push cx
 mov bx,ax
 mov cx,dx
 shl ax,1
 rcl dx,1
 shl ax,1
 rcl dx,1
 shl ax,1
 rcl dx,1
 sub ax,bx
 sbb dx,cx
 shr dx,1
 rcr ax,1
 shr dx,1
 rcr ax,1
 pop cx
 pop bx
.done:
 ret

bpm_validate:
 push bx
 push cx
 push dx
 mov ax,[es:W_NORM]
 mov dx,[es:W_NORM+2]
 cmp word [es:B_BEST],0
 je .energy
 mov bx,ax
 mov cx,dx
 shl ax,1
 rcl dx,1
 shr cx,1
 rcr bx,1
 add ax,bx
 adc dx,cx
.energy:
 cmp [es:W_BEST_PRIMARY+2],dx
 jb .bad
 ja .baseline
 cmp [es:W_BEST_PRIMARY],ax
 jb .bad
.baseline:
 mov ax,[es:W_BEST_PRIMARY]
 mov dx,[es:W_BEST_PRIMARY+2]
 mov bx,dx
 mov cx,50
 mul cx
 push ax
 mov ax,bx
 mul cx
 mov bx,ax
 pop ax

 push ax
 mov ax,[es:W_BEST_PRIMARY]
 mul cx
 add dx,bx
 pop ax
 cmp dx,[es:B_SUM+2]
 jb .bad
 ja .good
 cmp ax,[es:B_SUM]
 jb .bad
.good:
 mov ax,1
 jmp .done
.bad:
 xor ax,ax
.done:
 pop dx
 pop cx
 pop bx
 ret

bpm_side_pointer:
 push dx
 push cx
 sub ax,CACHE_START
 xor dx,dx
 mov cx,CACHE_BYTES
 div cx
 mov bx,ax
 cmp bx,52
 jae .tail
 add bx,12
 jmp .done
.tail:
 sub bx,52
 add bx,0x7fe0
.done:
 pop cx
 pop dx
 ret
bpm_cache_store:
 SAVE
 mov ax,[bp+CACHE_SLOT]
 call bpm_side_pointer
 mov al,[es:11]
 mov [es:bx],al
 RESTORE
 ret
bpm_cache_fetch:
 SAVE
 mov ax,[es:di]
 and ax,0x8000
 mov [bp+BPM_MANUAL],ax
 mov ax,di
 call bpm_side_pointer
 mov al,[es:bx]
 mov [es:11],al
 RESTORE
 ret
bpm_draw:
 SAVE
 mov bx,78
 mov dx,1
 mov si,bpm_label-$$
 call text
 mov ax,CACHE_SEG
 mov es,ax
 xor ax,ax
 mov al,[es:11]
 cmp word [bp+PAGE],0
 jne .value
 cmp word [bp+FIELD],5
 jne .value
 cmp word [bp+DIGITS],0
 je .value
 mov ax,[bp+DRAFT]
.value:
 or ax,ax
 jz .unknown
 cmp word [bp+BPM_MANUAL],0
 je .estimate
 mov si,bpm_exact-$$
 call text
 jmp .number
.estimate:
 mov si,bpm_estimate-$$
 call text
.number:
 call ui_integer
 jmp .done
.unknown:
 mov si,bpm_unknown-$$
 call text
.done:
 RESTORE
 ret
bpm_exact: db ':',0
bpm_label: db 'BPM',0
bpm_estimate: db '~',0
bpm_unknown: db ':---',0
bpm_end:
