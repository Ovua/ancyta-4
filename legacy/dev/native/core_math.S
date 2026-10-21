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
 test dx,dx
 jns 1f
 neg ax
 adc dx,0
 neg dx
1: test cx,cx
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
 mov di,ax
 or di,bx
 jnz .HQnonzero39
 xor ax,ax
 xor dx,dx
 jmp .HQret39
.HQnonzero39:
 mul ax
 mov si,ax
 mov cx,dx
 mov ax,bx
 mul bx
 add ax,si
 adc dx,cx
 mov [bp-6],ax
 mov [bp-4],dx

 mov bx,di
 cmp bx,256
 jb .HQmsb_low39
 shr bx,8
 mov al,cs:[sqrt_log2+bx]
 xor ah,ah
 add ax,8
 jmp .HQmsb39
.HQmsb_low39:
 mov al,cs:[sqrt_log2+bx]
 xor ah,ah
.HQmsb39:
 mov cx,13
 sub cx,ax
 mov [bp-12],cx
 shl cx,1
 mov ax,[bp-6]
 mov dx,[bp-4]
 jcxz .HQnormalized39
 cmp cx,16
 jb .HQshift_small39
 mov dx,ax
 xor ax,ax
 sub cx,16
 shl dx,cl
 jmp .HQnormalized39
.HQshift_small39:
 mov bx,ax
 shl ax,cl
 shl dx,cl
 mov di,cx
 mov cx,16
 sub cx,di
 shr bx,cl
 or dx,bx
.HQnormalized39:
 mov [bp-6],ax
 mov [bp-4],dx
 mov bx,dx
 shr bx,3
 shl bx,1
 mov si,cs:[sqrt_seed+bx]
 div si
 add ax,si
 shr ax,1
 mov bx,ax

 mov ax,bx
 mul ax
 cmp dx,[bp-4]
 jb .HQdone39
 ja .HQdec39
 cmp ax,[bp-6]
 jbe .HQdone39
.HQdec39:
 dec bx
.HQdone39:
 mov ax,bx
 mov cx,[bp-12]
 shr ax,cl
 xor dx,dx
 mov cx,[bp-2]
 jcxz .HQret39
 cmp cx,16
 jae .HQout_wide39
 mov bx,ax
 shl ax,cl
 mov di,cx
 mov cx,16
 sub cx,di
 shr bx,cl
 mov dx,bx
 jmp .HQret39
.HQout_wide39:
 mov dx,ax
 xor ax,ax
 sub cx,16
 shl dx,cl
.HQret39:
 mov sp,bp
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
 cmp word ptr [bp-8],0
 jne .Vrot_calc
 cmp word ptr [bp-6],32767
 je .Vrot_zero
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
 jmp .Vrot_return
.Vrot_zero:
 mov ax,[si]
 mov dx,[si+2]
 QATTENUATE
 mov [si],ax
 mov [si+2],dx
 mov ax,[si+0x4000]
 mov dx,[si+0x4002]
 QATTENUATE
 mov [si+0x4000],ax
 mov [si+0x4002],dx
 add si,4
 cmp si,8192
 ja .Vrot_return
 mov ax,es:[si]
 mov dx,es:[si+2]
 cmp dx,[bp-4]
 jne .Vtrig
 cmp ax,[bp-2]
 jne .Vtrig
 jmp .Vrot_zero
.Vrot_return:
 pop es
 pop ds
 mov sp,bp
 pop bp
 xor ax,ax
 xor dx,dx
 ret

.balign 2
sqrt_seed:
.word 725,1024,1255,1449,1620,1774,1916,2048,2173,2290,2402,2509
.word 2611,2710,2805,2897,2986,3072,3157,3239,3319,3397,3473,3548
.word 3621,3693,3763,3832,3900,3966,4032,4096,4160,4223,4284,4345
.word 4405,4464,4522,4580,4637,4693,4749,4803,4858,4911,4965,5017
.word 5069,5120,5171,5222,5272,5321,5370,5419,5467,5515,5562,5609
.word 5656,5702,5748,5793,5838,5883,5927,5971,6015,6059,6102,6144
.word 6187,6229,6271,6313,6354,6395,6436,6477,6517,6557,6597,6637
.word 6676,6715,6754,6793,6831,6870,6908,6946,6983,7021,7058,7095
.word 7132,7168,7205,7241,7277,7313,7349,7385,7420,7455,7490,7525
.word 7560,7595,7629,7663,7698,7732,7765,7799,7833,7866,7899,7932
.word 7965,7998,8031,8063,8096,8128,8160,8192,8224,8256,8288,8320
.word 8351,8382,8414,8445,8476,8506,8537,8568,8598,8629,8659,8689
.word 8720,8750,8779,8809,8839,8869,8898,8928,8957,8986,9015,9044
.word 9073,9102,9131,9159,9188,9216,9245,9273,9301,9330,9358,9386
.word 9414,9441,9469,9497,9524,9552,9579,9606,9634,9661,9688,9715
.word 9742,9769,9796,9822,9849,9876,9902,9929,9955,9981,10007,10034
.word 10060,10086,10112,10138,10163,10189,10215,10240,10266,10292,10317,10342
.word 10368,10393,10418,10443,10468,10493,10518,10543,10568,10593,10618,10642
.word 10667,10691,10716,10740,10765,10789,10813,10837,10862,10886,10910,10934
.word 10958,10982,11006,11029,11053,11077,11100,11124,11148,11171,11194,11218
.word 11241,11264,11288,11311,11334,11357,11380,11403,11426,11449,11472,11495
.word 11518,11540,11563,11586,11608,11631,11653,11676,11698,11721,11743,11765
.word 11788,11810,11832,11854,11876,11898,11920,11942,11964,11986,12008,12030
.word 12052,12073,12095,12117,12138,12160,12181,12203,12224,12246,12267,12288
.word 12310,12331,12352,12374,12395,12416,12437,12458,12479,12500,12521,12542
.word 12563,12584,12604,12625,12646,12667,12687,12708,12729,12749,12770,12790
.word 12811,12831,12852,12872,12892,12913,12933,12953,12973,12994,13014,13034
.word 13054,13074,13094,13114,13134,13154,13174,13194,13214,13233,13253,13273
.word 13293,13312,13332,13352,13371,13391,13411,13430,13450,13469,13489,13508
.word 13527,13547,13566,13585,13605,13624,13643,13662,13682,13701,13720,13739
.word 13758,13777,13796,13815,13834,13853,13872,13891,13910,13928,13947,13966
.word 13985,14003,14022,14041,14060,14078,14097,14115,14134,14152,14171,14189
.word 14208,14226,14245,14263,14282,14300,14318,14336,14355,14373,14391,14409
.word 14428,14446,14464,14482,14500,14518,14536,14554,14572,14590,14608,14626
.word 14644,14662,14680,14698,14715,14733,14751,14769,14787,14804,14822,14840
.word 14857,14875,14893,14910,14928,14945,14963,14980,14998,15015,15033,15050
.word 15068,15085,15102,15120,15137,15154,15172,15189,15206,15223,15241,15258
.word 15275,15292,15309,15326,15343,15360,15378,15395,15412,15429,15446,15463
.word 15480,15496,15513,15530,15547,15564,15581,15598,15614,15631,15648,15665
.word 15681,15698,15715,15731,15748,15765,15781,15798,15815,15831,15848,15864
.word 15881,15897,15914,15930,15947,15963,15979,15996,16012,16029,16045,16061
.word 16078,16094,16110,16126,16143,16159,16175,16191,16208,16224,16240,16256
.word 16272,16288,16304,16320,16336,16352,16368,16384,16400,16416,16432,16448
.word 16464,16480,16496,16512,16528,16544,16560,16575,16591,16607,16623,16639
.word 16654,16670,16686,16701,16717,16733,16748,16764,16780,16795,16811,16827
.word 16842,16858,16873,16889,16904,16920,16935,16951,16966,16982,16997,17012
.word 17028,17043,17059,17074,17089,17105,17120,17135,17151,17166,17181,17196
.word 17212,17227,17242,17257,17272,17288,17303,17318,17333,17348,17363,17378
.word 17393,17408,17424,17439,17454,17469,17484,17499,17514,17529,17544,17558
.word 17573,17588,17603,17618,17633,17648,17663,17677,17692,17707,17722,17737
.word 17751,17766,17781,17796,17810,17825,17840,17855,17869,17884,17899,17913
.word 17928,17942,17957,17972,17986,18001,18015,18030,18044,18059,18073,18088
.word 18102,18117,18131,18146,18160,18175,18189,18204,18218,18232,18247,18261
.word 18275,18290,18304,18318,18333,18347,18361,18376,18390,18404,18418,18432
.word 18447,18461,18475,18489,18503,18518,18532,18546,18560,18574,18588,18602
.word 18616,18631,18645,18659,18673,18687,18701,18715,18729,18743,18757,18771
.word 18785,18799,18813,18827,18840,18854,18868,18882,18896,18910,18924,18938
.word 18951,18965,18979,18993,19007,19020,19034,19048,19062,19076,19089,19103
.word 19117,19130,19144,19158,19171,19185,19199,19212,19226,19240,19253,19267
.word 19281,19294,19308,19321,19335,19348,19362,19375,19389,19403,19416,19430
.word 19443,19456,19470,19483,19497,19510,19524,19537,19551,19564,19577,19591
.word 19604,19618,19631,19644,19658,19671,19684,19698,19711,19724,19737,19751
.word 19764,19777,19790,19804,19817,19830,19843,19857,19870,19883,19896,19909
.word 19922,19936,19949,19962,19975,19988,20001,20014,20027,20041,20054,20067
.word 20080,20093,20106,20119,20132,20145,20158,20171,20184,20197,20210,20223
.word 20236,20249,20262,20275,20288,20301,20313,20326,20339,20352,20365,20378
.word 20391,20404,20416,20429,20442,20455,20468,20480,20493,20506,20519,20532
.word 20544,20557,20570,20583,20595,20608,20621,20634,20646,20659,20672,20684
.word 20697,20710,20722,20735,20748,20760,20773,20785,20798,20811,20823,20836
.word 20848,20861,20874,20886,20899,20911,20924,20936,20949,20961,20974,20986
.word 20999,21011,21024,21036,21049,21061,21074,21086,21098,21111,21123,21136
.word 21148,21160,21173,21185,21198,21210,21222,21235,21247,21259,21272,21284
.word 21296,21309,21321,21333,21345,21358,21370,21382,21395,21407,21419,21431
.word 21443,21456,21468,21480,21492,21504,21517,21529,21541,21553,21565,21578
.word 21590,21602,21614,21626,21638,21650,21662,21674,21687,21699,21711,21723
.word 21735,21747,21759,21771,21783,21795,21807,21819,21831,21843,21855,21867
.word 21879,21891,21903,21915,21927,21939,21951,21963,21975,21987,21999,22011
.word 22022,22034,22046,22058,22070,22082,22094,22106,22117,22129,22141,22153
.word 22165,22177,22188,22200,22212,22224,22236,22247,22259,22271,22283,22295
.word 22306,22318,22330,22342,22353,22365,22377,22388,22400,22412,22424,22435
.word 22447,22459,22470,22482,22494,22505,22517,22528,22540,22552,22563,22575
.word 22587,22598,22610,22621,22633,22645,22656,22668,22679,22691,22702,22714
.word 22725,22737,22749,22760,22772,22783,22795,22806,22818,22829,22841,22852
.word 22863,22875,22886,22898,22909,22921,22932,22944,22955,22966,22978,22989
.word 23001,23012,23023,23035,23046,23058,23069,23080,23092,23103,23114,23126
.word 23137,23148,23160,23171
sqrt_log2:
.byte 0,0,1,1,2,2,2,2,3,3,3,3,3,3,3,3
.byte 4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4
.byte 5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5
.byte 5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5
.byte 6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6
.byte 6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6
.byte 6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6
.byte 6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6
.byte 7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7
.byte 7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7
.byte 7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7
.byte 7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7
.byte 7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7
.byte 7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7
.byte 7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7
.byte 7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7
