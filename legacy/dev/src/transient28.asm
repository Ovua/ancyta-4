 pusha
 mov cx,[bp+NMARK]
 cmp cx,64
 jb .append
 mov si,2
 mov bx,2
 mov cx,[bp+TSCORES+2]
.find:
 cmp [ss:bp+si+TSCORES],cx
 jae .next
 mov cx,[ss:bp+si+TSCORES]
 mov bx,si
.next:
 add si,2
 cmp si,128
 jb .find
 cmp [bp+TCAND],cx
 jbe .done
 mov si,bx
.shift:
 cmp si,126
 jae .last
 mov cx,[ss:bp+si+TSCORES+2]
 mov [ss:bp+si+TSCORES],cx
 mov di,si
 shl di,1
 mov cx,[ss:bp+di+MARK+4]
 mov [ss:bp+di+MARK],cx
 mov cx,[ss:bp+di+MARK+6]
 mov [ss:bp+di+MARK+2],cx
 add si,2
 jmp .shift
.last:
 mov cx,63
 jmp .write
.append:
 inc word [bp+NMARK]
.write:
 mov si,cx
 shl si,1
 mov bx,[bp+TCAND]
 mov [ss:bp+si+TSCORES],bx
 shl si,1
 mov [ss:bp+si+MARK],ax
 mov [ss:bp+si+MARK+2],dx
.done:
 popa
 retf
