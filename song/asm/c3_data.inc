T_SEQ   equ 98
D_SEQ   equ 99
MAXS    equ 97
MAXI    equ 160
ISZ     equ 5
MAXSONG equ 20
NAMEL   equ 12
MAXF    equ 250
MAXDEP  equ 8
MAXBAR  equ 999

%macro OS 2
        call %1:%2
%endmacro

ITEMS   equ 0x4000
FLAT    equ 0x4400
FAL     equ 0x4A40
OWN     equ 0x4C00
TSA     equ 0x5000
TMPTS   equ 0x5800
NAMES   equ 0x6000
SNAMES  equ 0x6640
SLOOP   equ 0x6730
BLOB    equ 0x6800
CBUF    equ 0x6D00
SAVED   equ 0x7380
ROWS    equ 0x7A00
CLEN    equ 0x7A80
HASC    equ 0x7B50
items   equ ITEMS
flat    equ FLAT
blob    equ BLOB
cbuf    equ CBUF

seqlen:  times 100 dw 0
seqts:   times 100 dw 0
nflat:   dw 0
song:    db 1
cur:     db 81h
stk:     times MAXDEP db 0
nstk:    db 0
sel:     db 0FFh
tsel:    db 0
emode:   db 0
efld:    db 0
edig:    db 0
vbar:    dw 1
vrow:    db 0
bpb:     dw 52
nrows:   db 0
experr:  db 0
deepf:   db 0
sempty:  db 1
stale:   db 1
pend:    db 0
loaded:  db 0
prevseq: db 0
msgp:    dw 0
playreq: db 0
gmode:   db 0
buf:     times 48 db 0
BLOBMAX  equ 99*12

s_ddata: db 'SONG DATA       ',0
s_dplay: db 'SONG            ',0
m_full:  db 'MAX 160 BLOCKS',0
m_cyc:   db 'THIS SEQ CONTAINS THE PARENT',0
m_deep:  db 'MAX 8 LEVELS',0
m_long:  db 'SONG TOO LONG (MAX 999 BARS)',0
m_rerr:  db 'BUILD ERROR (MEMORY FULL?)',0
m_many:  db 'TOO MANY EXPANDED BLOCKS (MAX 250)',0
m_rec:   db 'TO RECORD, GO TO MAIN',0
m_mkr:   db 'BUILDING SONG...',0
m_empty: db 'EMPTY SONG: ADD INSERTS A SEQ',0
m_t98:   db 'SEQ 98 IN USE: PLEASE CLEAR IT',0
m_t99:   db 'SEQ 99 IN USE: SONG NOT SAVED',0
m_nos:   db 'NO RECORDED SEQ',0
