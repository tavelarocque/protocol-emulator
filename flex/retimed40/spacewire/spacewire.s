; P0 Data, P1 Strobe. Even bits use 2 or 1. Odd bits use 0 or 3.
; Send two startup NULLs. Each cell below is four clocks.
start:  set pins, 0
        pull
        set y, 2
w1:     set x, 31
w2:     jmp x-- w2 [15]
        jmp y-- w1
        set page, 1
        set pins, 2 [3]
        set pins, 3 [3]
        set pins, 1 [3]
        set pins, 3 [3]
        set pins, 2 [3]
        set pins, 3 [3]
        set pins, 2 [3]
        set pins, 0 [3]
        set pins, 2 [3]
        set pins, 3 [3]
        set pins, 1 [3]
        set pins, 3 [3]
        set pins, 2 [3]
        set pins, 3 [3]
        set pins, 2 [3]
        set pins, 0 [2]
        jmp dp1
.page 0
null0:  set pins, 2 [3]
nrest:  set pins, 3 [3]
        set pins, 1 [3]
        set pins, 3 [3]
        set pins, 2 [3]
        set pins, 3 [3]
        set pins, 2 [3]
        set pins, 0 [2]
        jmp null0
        .align
b7_0:   set pins, 0
        out x, 2
        jmp !x ne0
        jmp y-- ep1
ep0:    set pins, 2 [1]
ec:     jmp x-- ec2 [1]
ec2:    set pins, 3 [2]
        jmp !x eop
        set pins, 1 [3]
        set pins, 0 [1]
        jmp ecom
eop:    set pins, 2 [3]
        set pins, 3 [2]
ecom:   jmp !osre dp0
null1:  set pins, 1 [1]
        set page, 0
        jmp nrest
.page 1
ne0:    jmp y-- dp0
dp1:    set pins, 1
        jmp dc
ne1:    jmp !y dp1
dp0:    set pins, 2 [1]
dc:     mov crc, null
        set y, 2
        set pins, 0 [1]
e:      out x, 1
        jmp !x e0
        set pins, 1
        jmp o
e0:     set pins, 2 [1]
o:      out x, 1
        jmp !x o0
        set pins, 3
        jmp y-- e
        out x, 1
        jmp !x b6_0
b6_1:   set pins, 1
        out x, 1
        mov y, crc
        jmp !x b7_0
        set pins, 3
        out x, 2
        jmp !x ne1
        jmp !y ep0
ep1:    set pins, 1
        jmp ec
o0:     set pins, 0
        jmp y-- e
        out x, 1
        jmp x-- b6_1
b6_0:   set pins, 2
        out x, 1
        mov y, crc
        jmp !x b7_0
        set pins, 3
        out x, 2
        jmp !x ne1
        jmp !y ep0
        set pins, 1
        jmp ec
