bits 16
cpu 186
org 0
%include "editor_state.inc"
%include "shared_font.inc"
jmp fir_prepare54
times 0x10-($-$$) db 0
jmp render_text54
times 0x20-($-$$) db 0
jmp make_regions
times 0x30-($-$$) db 0
jmp draw_bpm54
times 0x40-($-$$) db 0
jmp slice_tune
times 0x50-($-$$) db 0
jmp slice_set
times 0x60-($-$$) db 0
jmp footer54
times 0x70-($-$$) db 0
jmp chop_keys54
times 0x80-($-$$) db 0
jmp effects_header54
times 0x90-($-$$) db 0
jmp chop_cursor54
times 0xa0-($-$$) db 0
jmp pad_range54
times 0xb0-($-$$) db 0
jmp chop_params54
make_regions:
 pusha
 mov word [bp+SLVALID],0
 mov word [bp+CHOPERR],0
 mov [bp+NMARK],cx
 mov [bp+CNT],cx
 mov ax,[bp+EN]
 mov dx,[bp+EN+2]
 sub ax,[bp+ST]
 sbb dx,[bp+ST+2]
 add ax,1
 adc dx,0
 call 0xf100:0xa0
 mov [bp+TEMP],ax
 mov [bp+TEMP+2],dx
 mov [bp+REM],bx
 mov word [bp+ACC],0
 mov ax,[bp+ST]
 mov dx,[bp+ST+2]
 xor si,si
 mov cx,[bp+CNT]
.mark:
 mov [ss:bp+si+MARK],ax
 mov [ss:bp+si+MARK+2],dx
 add si,4
 add ax,[bp+TEMP]
 adc dx,[bp+TEMP+2]
 mov bx,[bp+REM]
 add [bp+ACC],bx
 mov bx,[bp+CNT]
 cmp [bp+ACC],bx
 jb .next
 sub [bp+ACC],bx
 add ax,1
 adc dx,0
.next:
 loop .mark
 mov [ss:bp+si+MARK],ax
 mov [ss:bp+si+MARK+2],dx
 mov word [bp+SEL],1
 popa
 retf
slice_tune:
 mov ax,[bp+TUNE]
 cmp word [bp+SLVALID],0
 je .done
 cmp byte [ss:bp+si+SLTUNES-1],128
 je .done
 mov al,[ss:bp+si+SLTUNES-1]
 cbw
.done:
 retf
slice_set:
 push ax
 cmp word [bp+SLVALID],0
 jne .initialized
 mov si,0
.clear:
 mov byte [ss:bp+si+SLTUNES],128
 inc si
 cmp si,64
 jb .clear
 mov word [bp+SLVALID],1
.initialized:
 pop ax
 mov si,[bp+SEL]
 mov [ss:bp+si+SLTUNES-1],al
 retf
draw_bpm54:
 pusha
 mov bx,3
 mov dx,44
 mov si,msg_bpm54
 call helper_text
 mov ax,[bp+TEMPO]
 mov cx,8
 mov bx,33
 call helper_number
 mov ax,[bp+CHOPBEATS]
 mov cx,12
 mov bx,99
 call helper_number
 mov ax,4
 mov cx,[bp+DIVISION]
 shl ax,cl
 mov cx,9
 mov bx,165
 call helper_number
 mov bx,32
 cmp word [bp+FOCUS],8
 je .focus
 mov bx,98
 cmp word [bp+FOCUS],12
 je .focus
 mov bx,164
.focus:
 mov cx,19
 mov dx,43
 mov ax,9
 call 0xf100:24
 popa
 retf
helper_text:
 push ax
 push bx
.next:
 mov al,[cs:si]
 inc si
 or al,al
 jz .done
 call editor_char54
 add bx,6
 jmp .next
.done:
 pop bx
 pop ax
 ret
helper_number:
 xor dx,dx
 cmp word [bp+NUMCOUNT],0
 je .num
 cmp [bp+FOCUS],cx
 jne .num
 mov ax,[bp+NUMVALUE]
.num:
 mov di,44
 call 0xf100:0x90
 ret
msg_bpm54 db 'BARS:      BEATS:     DIV:1/',0
footer54:
 call editor_char54
 retf

editor_char54:
 pusha
 push es
 mov cx,7
 xor di,di
 jmp glyph54

glyph54:
 cmp bx,240
 jae .done
 cmp dx,64
 jae .done
 cmp al,32
 jb .done
 cmp al,126
 ja .done
 xor ah,ah
 sub ax,32
 imul ax,ax,7
 add di,ax
 mov si,di
 mov di,cx
 mov ax,0xf100
 mov es,ax
.row:
 mov al,[es:si+ORIGINAL_FONT_OFFSET]
 inc si
 push bx
 mov cx,5
.bit:
 test al,16
 jz .skip
 call editor_pixel54
.skip:
 shl al,1
 inc bx
 loop .bit
 pop bx
 inc dx
 dec di
 jnz .row
.done:
 pop es
 popa
 ret
editor_pixel54:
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
 imul ax,ax,30
 add si,ax
 or [ss:bp+si+FB],bl
.done:
 popa
 ret

%define RFIR 0x1e00
%define RFB 0x3800
%define QRATE 0x1d00
%define FSUM 0x1d02
%define FPHASE 0x1d04
%define FBASE 0x1d06
render_text54:
 pusha
 push ds
 push es
 push cs
 pop es
 xor ax,ax
 mov di,RFB
 mov cx,960
 rep stosw
 mov ax,0x7400
 mov ds,ax
 mov si,0x3200
 xor di,di
.line:
 xor bx,bx
 mov dx,di
 shl dx,3
 cmp di,7
 jne .body
 mov dx,56
 mov bx,4
.body:
 mov cx,40
.letter:
 lodsb
 push di
 cmp di,7
 jne .normal
 xor di,di
 jmp .draw
.normal:
 xor di,di
.draw:
 call display_char54
 pop di
 add bx,6
 loop .letter
 inc si
 inc di
 cmp di,8
 jb .line

 xor bx,bx
.box:
 mov cx,59
 push bx
.horizontal:
 mov dx,55
 call display_pixel54
 mov dx,63
 call display_pixel54
 inc bx
 loop .horizontal
 pop bx
 mov dx,56
.vertical:
 call display_pixel54
 add bx,58
 call display_pixel54
 sub bx,58
 inc dx
 cmp dx,63
 jb .vertical
 add bx,60
 cmp bx,240
 jb .box
 mov ax,[0x3350]
 cmp ax,3
 ja .focus_done
 imul ax,ax,60
 inc ax
 mov bx,ax
 mov dx,56
.focus_row:
 push bx
 mov cx,57
.focus_pixel:
 call display_invert54
 inc bx
 loop .focus_pixel
 pop bx
 inc dx
 cmp dx,63
 jb .focus_row
.focus_done:
 call 0x6c00:0x10

 mov ax,0x0032
 call lcd54
 mov ax,0x0107
 call lcd54
 mov ax,0x021d
 call lcd54
 mov ax,0x033f
 call lcd54
 mov ax,0x0407
 call lcd54
 mov ax,0x0800
 call lcd54
 mov ax,0x0900
 call lcd54
 mov ax,0x0a00
 call lcd54
 mov ax,0x0b00
 call lcd54
 mov si,RFB
 mov cx,1920
.flush:
 mov al,[cs:si]
 mov ah,0x0c
 call lcd54
 inc si
 loop .flush
 pop es
 pop ds
 popa
 retf
lcd54:
 pushf
 cli
 call 0xfbb0:0x28b0
 popf
 ret
display_char54:
 pusha
 push es
 cmp al,32
 jb .done
 cmp al,126
 ja .done
 cmp bx,235
 jae .done
 cmp dx,58
 jae .done
 xor ah,ah
 sub ax,32
 imul ax,ax,7
 mov si,ax
 mov cx,bx
 and cx,7
 shr bx,3
 imul ax,dx,30
 add bx,ax
 add bx,RFB
 mov di,7
 mov ax,0xf100
 mov es,ax
.row:
 mov al,[es:si+ORIGINAL_FONT_OFFSET]
 inc si
 push bx
 xor ah,ah
 mov bx,ax
 mov al,[cs:bx+reverse5]
 pop bx
 shl ax,cl
 or [cs:bx],al
 test ah,ah
 jz .one_byte
 or [cs:bx+1],ah
.one_byte:
 add bx,30
 dec di
 jnz .row
.done:
 pop es
 popa
 ret
reverse5:
 db 0,16,8,24,4,20,12,28,2,18,10,26,6,22,14,30,1,17,9,25,5,21,13,29,3,19,11,27,7,23,15,31
display_pixel54:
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
 imul ax,dx,30
 add si,ax
 or [cs:si+RFB],bl
.done:
 popa
 ret

display_invert54:
 pusha
 mov si,bx
 and bx,7
 mov cx,bx
 mov bl,1
 shl bl,cl
 shr si,3
 imul ax,dx,30
 add si,ax
 xor [cs:si+RFB],bl
 popa
 ret
fir_prepare54:
 pusha
 cmp ax,cx
 jb .ratio
 mov ax,32768
 jmp .rate
.ratio:
 mov bx,32768
 mul bx
 div cx
.rate:
 mov [cs:QRATE],ax
 mov word [cs:FPHASE],0
 mov di,RFIR
.phase:
 mov [cs:FBASE],di
 mov word [cs:FSUM],0
 xor si,si
.tap:
 mov ax,si
 sub ax,95
 shl ax,4
 sub ax,[cs:FPHASE]
 jns .positive
 neg ax
.positive:
 call kernel_weight54
 mov [cs:di],ax
 add [cs:FSUM],ax
 add di,2
 inc si
 cmp si,192
 jb .tap

 inc word [cs:FPHASE]
 cmp word [cs:FPHASE],16
 jbe .phase
 popa
 retf
kernel_weight54:
 push bx
 push cx
 push dx
 push si
 mul word [cs:QRATE]

 mov cx,ax
 shr cx,6
 and cx,255
 shl dx,2
 shr ax,14
 or ax,dx
 cmp ax,1536
 jae .zero
 mov bx,ax
 shl bx,1
 mov ax,[cs:bx+kernel54+2]
 mov dx,ax
 or bx,bx
 jz .neighbors
 mov dx,[cs:bx+kernel54-2]
.neighbors:
 mov si,ax
 sub si,dx
 add ax,dx
 sub ax,[cs:bx+kernel54]
 sub ax,[cs:bx+kernel54]

 imul cx

 test ah,1
 jz .round_even
 add ax,1
 adc dx,0
.round_even:
 add ax,127
 adc dx,0
 mov al,ah
 mov ah,dl
 add ax,si
 imul cx
 add ax,256
 adc dx,0
 mov al,ah
 mov ah,dl
 sar ax,1
 add ax,[cs:bx+kernel54]

 cmp word [cs:QRATE],32768
 je .done
 imul word [cs:QRATE]
 test ax,0x8000
 jz .scale_even
 add ax,1
 adc dx,0
.scale_even:
 add ax,16383
 adc dx,0
 shl ax,1
 rcl dx,1
 mov ax,dx
 jmp .done
.zero:
 xor ax,ax
.done:
 pop si
 pop dx
 pop cx
 pop bx
 ret
effects_header54:
 cmp word [bp+PAGE],9
 je .menu_done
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
 push ax
 mov ax,0xa2ae
 mov es,ax
 mov bx,[bp+REC]
 pop ax
 mov si,bx
 pop bx
 mov cx,13
.loop:
 mov al,[es:si]
 inc si
 call 0xf100:0x98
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
 call 0xf100:0x98
 pop ax
 and ax,15
 inc ax
 mov cl,10
 div cl
 push ax
 add al,'0'
 mov bx,216
 call 0xf100:0x98
 pop ax
 mov al,ah
 add al,'0'
 mov bx,222
 call 0xf100:0x98
.pad_done:
 mov bx,3
.menu_done:
 retf

chop_keys54:
 call 0x6c00:0x30
 cmp word [bp+PAGE],6
 jne .done
 cmp al,13
 je .enter
 cmp al,'<'
 je .prev
 cmp al,'^'
 je .prev
 cmp al,'>'
 je .next
 cmp al,'!'
 je .next
 jmp .done
.enter:
 mov ax,[bp+FOCUS]
 add ax,'1'
 retf
.prev:
 cmp word [bp+FOCUS],0
 je .draw
 dec word [bp+FOCUS]
 jmp .draw
.next:
 cmp word [bp+FOCUS],4
 jae .draw
 inc word [bp+FOCUS]
.draw:
 call 0xf100:0x3c
 xor ax,ax
.done:
 retf
chop_cursor54:
 pusha
 mov dx,[bp+FOCUS]
 shl dx,3
 add dx,13
 mov bx,2
 mov cx,234
 mov ax,8
 call 0xf100:24
 popa
 retf
chop_params54:
 mov word [bp+FOCUS],4
 cmp word [bp+TYPE],0
 je .done
 mov word [bp+FOCUS],5
 cmp word [bp+TYPE],1
 je .done
 mov word [bp+FOCUS],3
 cmp word [bp+TYPE],2
 je .done
 mov word [bp+FOCUS],8
.done:
 retf
pad_range54:
 pusha
 mov ax,[bp+BANK]
 add ax,[bp+NMARK]
 cmp ax,64
 jbe .valid
 mov bx,138
 mov dx,35
 mov si,msg_pad_limit54
.limit_text:
 mov al,[cs:si]
 inc si
 test al,al
 jz .limit_done
 call 0xf100:0x98
 add bx,6
 jmp .limit_text
.limit_done:
 popa
 retf
.valid:
 mov ax,[bp+BANK]
 shr ax,4
 add ax,'A'
 mov bx,138
 mov dx,35
 call 0xf100:0x98
 mov al,'0'
 mov bx,144
 call 0xf100:0x98
 mov al,'1'
 mov bx,150
 call 0xf100:0x98
 mov al,'-'
 mov bx,156
 call 0xf100:0x98
 mov ax,[bp+BANK]
 add ax,[bp+NMARK]
 dec ax
 push ax
 shr ax,4
 add ax,'A'
 mov bx,162
 call 0xf100:0x98
 pop ax
 and ax,15
 inc ax
 mov cl,10
 div cl
 push ax
 add al,'0'
 mov bx,168
 call 0xf100:0x98
 pop ax
 mov al,ah
 add al,'0'
 mov bx,174
 call 0xf100:0x98
 popa
 retf
msg_pad_limit54 db 'PAD LIMIT',0

kernel54:
dw 29491,29453,29338,29147,28880,28540,28128,27645,27093,26477,25797,25058
dw 24263,23415,22518,21577,20596,19579,18530,17455,16358,15244,14118,12984
dw 11848,10714,9586,8471,7371,6292,5238,4212,3218,2261,1343,467
dw -363,-1146,-1878,-2559,-3186,-3758,-4273,-4732,-5134,-5479,-5767,-5999
dw -6175,-6296,-6364,-6381,-6349,-6269,-6144,-5976,-5769,-5524,-5246,-4937
dw -4601,-4240,-3859,-3460,-3047,-2623,-2193,-1758,-1323,-891,-464,-46
dw 361,754,1130,1487,1823,2136,2425,2687,2922,3129,3306,3454
dw 3571,3658,3714,3741,3738,3706,3647,3560,3448,3312,3153,2974
dw 2775,2559,2327,2083,1827,1563,1291,1015,737,459,182,-90
dw -357,-616,-865,-1103,-1328,-1539,-1733,-1911,-2071,-2212,-2334,-2435
dw -2515,-2575,-2614,-2632,-2629,-2606,-2563,-2501,-2420,-2323,-2208,-2079
dw -1935,-1779,-1611,-1434,-1248,-1055,-857,-655,-452,-248,-45,155
dw 352,542,726,901,1067,1222,1365,1496,1614,1717,1805,1878
dw 1936,1978,2004,2014,2008,1987,1951,1900,1835,1756,1665,1562
dw 1449,1325,1193,1054,907,756,601,443,283,124,-35,-192
dw -345,-493,-636,-773,-901,-1022,-1132,-1233,-1323,-1402,-1468,-1523
dw -1565,-1595,-1612,-1616,-1607,-1586,-1553,-1509,-1453,-1386,-1310,-1224
dw -1129,-1027,-918,-803,-683,-559,-432,-303,-173,-43,86,213
dw 337,457,572,681,784,880,968,1048,1119,1180,1232,1273
dw 1304,1325,1335,1335,1324,1303,1272,1232,1182,1124,1058,984
dw 903,815,723,625,524,420,313,205,96,-12,-119,-225
dw -327,-426,-521,-611,-695,-773,-845,-909,-965,-1014,-1054,-1085
dw -1108,-1122,-1127,-1124,-1111,-1090,-1061,-1024,-979,-927,-868,-803
dw -733,-657,-577,-493,-406,-316,-225,-133,-41,51,142,230
dw 316,399,479,553,623,687,746,798,844,882,914,938
dw 954,963,964,958,945,924,896,862,821,774,721,663
dw 601,534,464,391,315,237,159,79,0,-79,-156,-232
dw -305,-375,-442,-504,-563,-616,-664,-707,-744,-775,-799,-817
dw -829,-834,-832,-824,-810,-789,-763,-731,-693,-650,-603,-551
dw -495,-436,-374,-310,-243,-176,-107,-38,30,98,165,230
dw 292,352,408,461,510,555,595,630,660,684,703,716
dw 724,726,722,713,698,678,653,623,588,549,506,459
dw 409,357,302,245,186,127,67,7,-53,-112,-169,-225
dw -279,-330,-378,-423,-464,-501,-534,-563,-587,-606,-621,-630
dw -635,-634,-629,-619,-604,-584,-560,-532,-500,-465,-425,-383
dw -339,-291,-242,-192,-140,-88,-35,17,70,121,171,219
dw 265,308,349,387,422,453,481,504,523,538,549,556
dw 558,556,549,538,523,504,482,456,426,393,358,320
dw 279,237,193,149,103,57,10,-36,-81,-126,-169,-211
dw -250,-288,-323,-355,-384,-410,-432,-451,-467,-479,-486,-490
dw -491,-487,-479,-468,-454,-436,-414,-390,-363,-333,-300,-266
dw -230,-192,-153,-113,-72,-32,9,49,89,128,165,201
dw 235,267,297,324,349,370,389,404,416,425,431,433
dw 431,427,419,407,393,376,356,333,308,281,251,220
dw 188,154,119,84,48,12,-24,-59,-94,-128,-160,-191
dw -220,-248,-273,-296,-316,-334,-349,-361,-371,-377,-381,-381
dw -379,-373,-365,-354,-340,-324,-305,-284,-261,-236,-210,-182
dw -152,-122,-91,-60,-28,4,35,66,96,125,153,180
dw 205,228,250,269,286,300,313,322,330,334,336,335
dw 332,326,317,307,293,278,261,241,220,198,174,149
dw 122,96,68,40,12,-15,-43,-70,-96,-121,-146,-168
dw -190,-210,-228,-244,-258,-270,-279,-287,-292,-295,-296,-294
dw -290,-284,-275,-265,-252,-238,-222,-204,-185,-165,-143,-121
dw -97,-73,-49,-25,0,24,48,72,95,116,137,157
dw 175,191,207,220,231,241,249,255,258,260,259,257
dw 253,246,238,228,216,203,188,172,155,136,117,97
dw 76,55,34,12,-10,-31,-52,-72,-92,-110,-128,-145
dw -160,-174,-187,-198,-207,-215,-221,-225,-227,-228,-227,-224
dw -219,-213,-205,-196,-185,-173,-159,-144,-129,-112,-95,-77
dw -59,-40,-21,-2,17,35,53,71,88,104,119,133
dw 146,157,168,177,184,190,195,198,199,199,198,194
dw 190,183,176,167,157,146,133,120,106,91,76,60
dw 44,28,11,-5,-22,-38,-53,-68,-83,-96,-109,-121
dw -132,-142,-150,-157,-163,-168,-171,-173,-174,-173,-171,-168
dw -163,-157,-150,-142,-133,-122,-111,-99,-87,-74,-60,-46
dw -32,-18,-3,11,25,39,52,65,77,89,100,110
dw 119,127,134,139,144,148,150,151,151,150,148,144
dw 140,134,127,120,111,102,92,82,70,59,47,35
dw 22,10,-3,-15,-27,-39,-50,-61,-72,-81,-90,-99
dw -106,-113,-118,-123,-126,-129,-131,-131,-131,-129,-127,-123
dw -119,-114,-107,-101,-93,-85,-76,-66,-56,-46,-36,-25
dw -14,-4,7,18,28,38,48,57,66,74,81,88
dw 94,99,104,107,110,112,113,113,112,110,108,105
dw 100,96,90,84,77,70,62,53,45,36,27,18
dw 8,-1,-10,-19,-28,-37,-45,-52,-60,-66,-73,-78
dw -83,-87,-91,-93,-95,-97,-97,-97,-96,-94,-91,-88
dw -84,-80,-75,-69,-63,-57,-50,-43,-35,-27,-19,-11
dw -4,4,12,20,27,34,41,48,54,59,64,69
dw 73,76,79,81,82,83,83,82,81,79,77,74
dw 70,66,62,57,51,46,40,33,27,20,14,7
dw 0,-7,-13,-20,-26,-32,-38,-43,-48,-52,-56,-60
dw -63,-66,-68,-69,-70,-70,-70,-70,-68,-66,-64,-61
dw -58,-55,-51,-46,-41,-37,-31,-26,-20,-15,-9,-3
dw 3,8,14,19,24,29,34,38,42,46,49,52
dw 54,56,58,59,59,59,59,58,57,55,53,51
dw 48,45,41,37,33,29,24,20,15,10,5,1
dw -4,-9,-14,-18,-22,-26,-30,-34,-37,-40,-42,-44
dw -46,-48,-49,-49,-50,-50,-49,-48,-47,-46,-44,-41
dw -39,-36,-33,-30,-26,-22,-19,-15,-11,-7,-3,1
dw 5,9,13,17,20,23,26,29,32,34,36,38
dw 39,40,41,41,41,41,41,40,39,37,35,33
dw 31,29,26,23,20,17,14,11,7,4,1,-3
dw -6,-9,-12,-15,-18,-20,-23,-25,-27,-29,-30,-32
dw -33,-33,-34,-34,-34,-34,-33,-32,-31,-30,-28,-27
dw -25,-23,-20,-18,-16,-13,-10,-8,-5,-2,1,3
dw 6,9,11,13,16,18,20,21,23,24,25,26
dw 27,28,28,28,28,27,27,26,25,24,23,21
dw 19,18,16,14,12,10,7,5,3,1,-1,-4
dw -6,-8,-10,-12,-13,-15,-16,-18,-19,-20,-21,-22
dw -22,-22,-23,-23,-22,-22,-21,-21,-20,-19,-18,-16
dw -15,-14,-12,-10,-9,-7,-5,-3,-2,0,2,4
dw 5,7,9,10,11,13,14,15,16,16,17,17
dw 18,18,18,18,18,17,17,16,15,15,14,13
dw 11,10,9,8,6,5,3,2,1,-1,-2,-4
dw -5,-6,-7,-8,-9,-10,-11,-12,-13,-13,-14,-14
dw -14,-14,-14,-14,-14,-13,-13,-12,-12,-11,-10,-9
dw -9,-8,-7,-6,-4,-3,-2,-1,0,1,2,3
dw 4,5,6,7,8,8,9,10,10,10,11,11
dw 11,11,11,11,11,10,10,9,9,8,8,7
dw 6,6,5,4,3,2,1,0,0,-1,-2,-3
dw -4,-4,-5,-6,-6,-7,-7,-7,-8,-8,-8,-8
dw -8,-8,-8,-8,-8,-8,-7,-7,-7,-6,-6,-5
dw -4,-4,-3,-3,-2,-1,-1,0,1,1,2,2
dw 3,3,4,4,5,5,5,6,6,6,6,6
dw 6,6,6,6,6,6,5,5,5,4,4,4
dw 3,3,2,2,1,1,0,0,-1,-1,-1,-2
dw -2,-3,-3,-3,-4,-4,-4,-4,-4,-4,-4,-4
dw -4,-4,-4,-4,-4,-4,-4,-3,-3,-3,-3,-2
dw -2,-2,-1,-1,-1,0,0,0,1,1,1,1
dw 2,2,2,2,3,3,3,3,3,3,3,3
dw 3,3,3,3,3,3,2,2,2,2,2,2
dw 1,1,1,1,0,0,0,0,0,-1,-1,-1
dw -1,-1,-2,-2,-2,-2,-2,-2,-2,-2,-2,-2
dw -2,-2,-2,-2,-2,-2,-2,-1,-1,-1,-1,-1
dw -1,-1,0,0,0,0,0,0,0,0,1,1
dw 1,1,1,1,1,1,1,1,1,1,1,1
dw 1,1,1,1,1,1,1,1,1,1,1,1
dw 0,0,0,0,0,0,0,0,0,0,0,0
dw 0
times 0x1d00-($-$$) db 0
times 0x4000-($-$$) db 0
