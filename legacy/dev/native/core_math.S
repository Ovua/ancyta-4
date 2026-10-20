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
 shl di,1
 rcl ax,1
 rcl dx,1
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
5: mov [bp-8],ax
 mov [bp-10],bx
 mov [bp-2],si
 mul ax
 mov si,ax
 mov di,dx
 mov ax,bx
 mul bx
 add ax,si
 adc dx,di
 mov [bp-6],ax
 mov [bp-4],dx

 mov ax,[bp-8]
 mov bx,[bp-10]
 cmp bx,ax
 jae .HQmax
 xchg ax,bx
.HQmax:

 test bx,bx
 jnz .HQnonzero
 xor ax,ax
 xor dx,dx
 jmp .HQret
.HQnonzero:
 mov cx,1024
 mul cx
 div bx
 mov si,ax
 shl si,1
 mov di,dx
 mov cx,cs:[si+hypot_lut]
 cmp si,2048
 jae .HQco
 mov ax,cs:[si+hypot_lut+2]
 sub ax,cx
 mul di
 div bx
 add cx,ax
.HQco:
 mov ax,cx
 mul bx
 shl ax,1
 rcl dx,1
 mov bx,dx
.HQdown:
 mov ax,bx
 mul ax
 cmp dx,[bp-4]
 jb .HQuptest
 ja .HQdec
 cmp ax,[bp-6]
 jbe .HQuptest
.HQdec:
 dec bx
 jmp .HQdown
.HQuptest:
 mov ax,bx
 inc ax
 mul ax
 cmp dx,[bp-4]
 ja .HQdone
 jb .HQinc
 cmp ax,[bp-6]
 ja .HQdone
.HQinc:
 inc bx
 jmp .HQuptest
.HQdone:
 mov ax,bx
 xor dx,dx
 mov cx,[bp-2]
 jcxz 10f
9: shl ax,1
 rcl dx,1
 loop 9b
10:
.HQret: mov sp,bp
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

f_copybank:
 push bp
 mov bp,sp
 push ds
 push es
 mov ax,[bp+4]
 cmp ax,4
 ja native_fault
 shl ax,12
 add ax,0x2000
 mov bx,[bp+12]
 cmp bx,4
 ja native_fault
 shl bx,12
 add bx,0x2000
 mov ds,ax
 mov es,bx
 mov si,[bp+8]
 mov di,[bp+16]
 mov cx,[bp+20]
 mov ax,si
 add ax,cx
 jc native_fault
 cmp ax,16384
 ja native_fault
 mov ax,di
 add ax,cx
 jc native_fault
 cmp ax,16384
 ja native_fault
 shl si,2
 shl di,2
 shl cx,1
 cld
 rep movsw
 pop es
 pop ds
 xor ax,ax
 xor dx,dx
 pop bp
 ret

f_mask_fft:
 push bp
 mov bp,sp
 sub sp,48
 push es
 mov ax,0x3000
 mov es,ax
 xor si,si
.Vmask:
 mov bx,si
 cmp bx,4096
 jbe .Vmask_index
 mov bx,8192
 sub bx,si
.Vmask_index:
 mov cx,[bx+36000]
 cmp cx,32768
 je .Vmask_next
 mov [bp-2],cx
 mov ax,es:[si]
 mov dx,es:[si+2]
 QMUL_FAST
 mov es:[si],ax
 mov es:[si+2],dx
 mov cx,[bp-2]
 mov ax,es:[si+0x4000]
 mov dx,es:[si+0x4002]
 QMUL_FAST
 mov es:[si+0x4000],ax
 mov es:[si+0x4002],dx
.Vmask_next:
 add si,4
 cmp si,8192
 jb .Vmask
 pop es
 mov sp,bp
 pop bp
 xor ax,ax
 xor dx,dx
 ret

f_rotate_fft:
 push bp
 mov bp,sp
 sub sp,48
 push ds
 push es
 mov ax,[bp+4]
 cmp ax,1
 ja native_fault
 shl ax,12
 add ax,0x3000
 mov ds,ax
 mov ax,0x5000
 mov es,ax
 mov word ptr [bp-4],0x0100
 xor si,si
.Vrotate:
 mov ax,es:[si]
 mov dx,es:[si+2]
 cmp dx,[bp-4]
 jne .Vtrig
 cmp ax,[bp-2]
 je .Vrot_calc
.Vtrig:
 mov [bp-2],ax
 mov [bp-4],dx
 shr ax,8
 shl dx,8
 or ax,dx
 mov [bp-10],ax
 push si
 call sine_reg
 mov [bp-8],ax
 mov ax,[bp-10]
 add ax,16384
 call sine_reg
 mov [bp-6],ax
 pop si
.Vrot_calc:
 mov ax,[si]
 mov dx,[si+2]
 mov cx,[bp-6]
 QMUL_FAST
 mov [bp-24],ax
 mov [bp-22],dx
 mov ax,[si+0x4000]
 mov dx,[si+0x4002]
 mov cx,[bp-8]
 QMUL_FAST
 sub [bp-24],ax
 sbb [bp-22],dx
 mov ax,[si]
 mov dx,[si+2]
 mov cx,[bp-8]
 QMUL_FAST
 mov [bp-28],ax
 mov [bp-26],dx
 mov ax,[si+0x4000]
 mov dx,[si+0x4002]
 mov cx,[bp-6]
 QMUL_FAST
 add ax,[bp-28]
 adc dx,[bp-26]
 mov [si+0x4000],ax
 mov [si+0x4002],dx
 mov bx,[bp-24]
 mov cx,[bp-22]
 mov [si],bx
 mov [si+2],cx

.Vrot_next:
 add si,4
 cmp si,8192
 jbe .Vrotate
 pop es
 pop ds
 mov sp,bp
 pop bp
 xor ax,ax
 xor dx,dx
 ret

.balign 2
hypot_lut:
 .word 32768,32768,32768,32768,32768,32768,32768,32768,32768,32769,32769,32769,32770,32770,32771,32771
 .word 32771,32772,32773,32773,32774,32774,32775,32776,32776,32777,32778,32779,32780,32781,32782,32783
 .word 32783,32785,32786,32787,32788,32789,32790,32791,32792,32794,32795,32796,32798,32799,32801,32802
 .word 32803,32805,32807,32808,32810,32811,32813,32815,32816,32818,32820,32822,32824,32826,32828,32829
 .word 32831,32833,32835,32838,32840,32842,32844,32846,32848,32851,32853,32855,32858,32860,32862,32865
 .word 32867,32870,32872,32875,32878,32880,32883,32886,32888,32891,32894,32897,32899,32902,32905,32908
 .word 32911,32914,32917,32920,32923,32927,32930,32933,32936,32939,32943,32946,32949,32953,32956,32959
 .word 32963,32966,32970,32973,32977,32981,32984,32988,32992,32995,32999,33003,33007,33011,33015,33019
 .word 33023,33026,33031,33035,33039,33043,33047,33051,33055,33059,33064,33068,33072,33077,33081,33085
 .word 33090,33094,33099,33103,33108,33113,33117,33122,33127,33131,33136,33141,33146,33150,33155,33160
 .word 33165,33170,33175,33180,33185,33190,33195,33200,33206,33211,33216,33221,33227,33232,33237,33243
 .word 33248,33253,33259,33264,33270,33275,33281,33287,33292,33298,33304,33309,33315,33321,33327,33333
 .word 33339,33344,33350,33356,33362,33368,33374,33381,33387,33393,33399,33405,33411,33418,33424,33430
 .word 33437,33443,33449,33456,33462,33469,33475,33482,33489,33495,33502,33509,33515,33522,33529,33536
 .word 33542,33549,33556,33563,33570,33577,33584,33591,33598,33605,33612,33619,33626,33634,33641,33648
 .word 33655,33663,33670,33678,33685,33692,33700,33707,33715,33722,33730,33738,33745,33753,33761,33768
 .word 33776,33784,33792,33799,33807,33815,33823,33831,33839,33847,33855,33863,33871,33879,33887,33896
 .word 33904,33912,33920,33929,33937,33945,33954,33962,33970,33979,33987,33996,34004,34013,34022,34030
 .word 34039,34048,34056,34065,34074,34083,34091,34100,34109,34118,34127,34136,34145,34154,34163,34172
 .word 34181,34190,34199,34208,34218,34227,34236,34245,34255,34264,34273,34283,34292,34302,34311,34321
 .word 34330,34340,34349,34359,34369,34378,34388,34398,34407,34417,34427,34437,34447,34457,34467,34476
 .word 34486,34496,34506,34516,34527,34537,34547,34557,34567,34577,34588,34598,34608,34618,34629,34639
 .word 34649,34660,34670,34681,34691,34702,34712,34723,34734,34744,34755,34765,34776,34787,34798,34808
 .word 34819,34830,34841,34852,34863,34874,34885,34896,34907,34918,34929,34940,34951,34962,34973,34985
 .word 34996,35007,35018,35030,35041,35052,35064,35075,35086,35098,35109,35121,35132,35144,35156,35167
 .word 35179,35190,35202,35214,35226,35237,35249,35261,35273,35285,35296,35308,35320,35332,35344,35356
 .word 35368,35380,35392,35405,35417,35429,35441,35453,35465,35478,35490,35502,35515,35527,35539,35552
 .word 35564,35577,35589,35602,35614,35627,35639,35652,35664,35677,35690,35702,35715,35728,35741,35753
 .word 35766,35779,35792,35805,35818,35831,35844,35857,35870,35883,35896,35909,35922,35935,35948,35961
 .word 35975,35988,36001,36014,36028,36041,36054,36068,36081,36094,36108,36121,36135,36148,36162,36175
 .word 36189,36202,36216,36230,36243,36257,36271,36285,36298,36312,36326,36340,36354,36367,36381,36395
 .word 36409,36423,36437,36451,36465,36479,36493,36507,36521,36536,36550,36564,36578,36592,36607,36621
 .word 36635,36650,36664,36678,36693,36707,36722,36736,36750,36765,36779,36794,36809,36823,36838,36852
 .word 36867,36882,36896,36911,36926,36941,36955,36970,36985,37000,37015,37030,37045,37060,37075,37089
 .word 37104,37120,37135,37150,37165,37180,37195,37210,37225,37240,37256,37271,37286,37301,37317,37332
 .word 37347,37363,37378,37394,37409,37424,37440,37455,37471,37486,37502,37518,37533,37549,37564,37580
 .word 37596,37611,37627,37643,37659,37674,37690,37706,37722,37738,37754,37770,37786,37801,37817,37833
 .word 37849,37865,37881,37898,37914,37930,37946,37962,37978,37994,38011,38027,38043,38059,38076,38092
 .word 38108,38125,38141,38157,38174,38190,38207,38223,38240,38256,38273,38289,38306,38322,38339,38356
 .word 38372,38389,38406,38422,38439,38456,38472,38489,38506,38523,38540,38557,38573,38590,38607,38624
 .word 38641,38658,38675,38692,38709,38726,38743,38760,38777,38794,38812,38829,38846,38863,38880,38898
 .word 38915,38932,38949,38967,38984,39001,39019,39036,39054,39071,39088,39106,39123,39141,39158,39176
 .word 39193,39211,39229,39246,39264,39281,39299,39317,39334,39352,39370,39388,39405,39423,39441,39459
 .word 39477,39495,39512,39530,39548,39566,39584,39602,39620,39638,39656,39674,39692,39710,39728,39746
 .word 39764,39783,39801,39819,39837,39855,39874,39892,39910,39928,39947,39965,39983,40002,40020,40038
 .word 40057,40075,40094,40112,40131,40149,40167,40186,40205,40223,40242,40260,40279,40297,40316,40335
 .word 40353,40372,40391,40410,40428,40447,40466,40485,40503,40522,40541,40560,40579,40598,40617,40635
 .word 40654,40673,40692,40711,40730,40749,40768,40787,40806,40825,40845,40864,40883,40902,40921,40940
 .word 40960,40979,40998,41017,41036,41056,41075,41094,41114,41133,41152,41172,41191,41210,41230,41249
 .word 41269,41288,41308,41327,41347,41366,41386,41405,41425,41444,41464,41484,41503,41523,41543,41562
 .word 41582,41602,41621,41641,41661,41681,41700,41720,41740,41760,41780,41800,41819,41839,41859,41879
 .word 41899,41919,41939,41959,41979,41999,42019,42039,42059,42079,42099,42119,42140,42160,42180,42200
 .word 42220,42240,42260,42281,42301,42321,42341,42362,42382,42402,42423,42443,42463,42484,42504,42524
 .word 42545,42565,42586,42606,42627,42647,42668,42688,42709,42729,42750,42770,42791,42811,42832,42853
 .word 42873,42894,42914,42935,42956,42977,42997,43018,43039,43059,43080,43101,43122,43143,43163,43184
 .word 43205,43226,43247,43268,43289,43310,43331,43351,43372,43393,43414,43435,43456,43477,43498,43520
 .word 43541,43562,43583,43604,43625,43646,43667,43688,43710,43731,43752,43773,43794,43816,43837,43858
 .word 43879,43901,43922,43943,43965,43986,44007,44029,44050,44071,44093,44114,44136,44157,44179,44200
 .word 44222,44243,44265,44286,44308,44329,44351,44372,44394,44416,44437,44459,44480,44502,44524,44545
 .word 44567,44589,44610,44632,44654,44676,44697,44719,44741,44763,44785,44806,44828,44850,44872,44894
 .word 44916,44938,44959,44981,45003,45025,45047,45069,45091,45113,45135,45157,45179,45201,45223,45245
 .word 45267,45289,45312,45334,45356,45378,45400,45422,45444,45467,45489,45511,45533,45555,45578,45600
 .word 45622,45644,45667,45689,45711,45734,45756,45778,45801,45823,45845,45868,45890,45913,45935,45957
 .word 45980,46002,46025,46047,46070,46092,46115,46137,46160,46182,46205,46227,46250,46273,46295,46318
 .word 46340
