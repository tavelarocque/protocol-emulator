; SpaceWire sender (data-strobe), thread 0, 50 MHz core, 10 Mbit/s = 5 cycles a bit.
; Pins: P0 = Data, P1 = Strobe, written together by `set pins` (set_base 0, set_count 2).
; Config: set_base=0,set_count=2,threshold=10,autopull=1,crc_poly=1,crc_init=0
;
; Line code: every character has an even number of bits, so a bit's position
; inside its character (even or odd) fixes the Strobe level:
;   even position: bit 1 -> pins 1 (D1 S0), bit 0 -> pins 2 (D0 S1)
;   odd  position: bit 1 -> pins 3 (D1 S1), bit 0 -> pins 0 (D0 S0)
; No line state is kept: each bit is one `set pins` at its grid cycle.
;
; Parity: the CRC register with crc_poly=1, crc_init=0 is a 1-bit parity
; accumulator (r = r xor bit) over the 8 data bits shifted by `out x,1`.
; Parity of the next character: after data q: data P = !q, EOP/EEP P = q;
; after EOP/EEP (control bits parity 1): data P = 0, ESC P = 1;
; after FCT (parity 0): ESC P = 0, data P = 1; after ESC: FCT P = 0.
;
; Timing comments: T = cycle of the `set` of the character's parity bit.

; ---------------- page 0: reset, wait, first NULLs ----------------
start:  set pins, 0             ; both lines low at once (shows at cycle 1)
        pull                    ; first word into the OSR (count 0 = full)
        set y, 2
w1:     set x, 31
w2:     jmp x-- w2 [15]         ; 32 * 16 = 512 cycles
        jmp y-- w1              ; 3 * 514 cycles in all
        set page, 1             ; the jumps below go to page 1
        ; NULL 1: ESC (P=0) then FCT (P=0)
        set pins, 2 [4]         ; first bit: Strobe rises
        set pins, 3 [4]
        set pins, 1 [4]
        set pins, 3 [4]
        set pins, 2 [4]
        set pins, 3 [4]
        set pins, 2 [4]
        set pins, 0 [4]
        ; NULL 2
        set pins, 2 [4]
        set pins, 3 [4]
        set pins, 1 [4]
        set pins, 3 [4]
        set pins, 2 [4]
        set pins, 3 [4]
        set pins, 2 [4]
        set pins, 0 [3]
        jmp dp1                 ; first data char, P = 1 (after FCT)

        .align
; ---------------- page 1: the link ----------------
; b7 = 0 path (bit 7 at odd position)
b7_0:   set pins, 0             ; T+45
        mov y, crc              ; T+46 y = parity of the 8 data bits
        out x, 2                ; T+47 x = word bits 9..8 (1 EOP, 2 EEP); OSR empty -> autopull
        jmp !x ne0              ; T+48
        jmp y-- ep1             ; T+49 end marker: P = q
ep0:    set pins, 2 [1]         ; T    end marker, P = 0
ec:     jmp x-- ec2 [2]         ; T+2  x: EOP 1->0, EEP 2->1
ec2:    set pins, 3 [3]         ; T+5  flag 1
        jmp !x eop              ; T+9
        set pins, 1 [4]         ; T+10 EEP: 1 (even)
        set pins, 0 [2]         ; T+15      0 (odd)
        jmp ecom                ; T+18
eop:    set pins, 2 [4]         ; T+10 EOP: 0 (even)
        set pins, 3 [3]         ; T+15      1 (odd)
ecom:   jmp !osre dp0           ; T+19 another word: data char, P = 0
null1:  set pins, 1 [3]         ; T+20 no more words: ESC with P = 1
        jmp nrest
null0:  set pins, 2 [4]         ; ESC, P = 0
nrest:  set pins, 3 [4]         ; ESC flag
        set pins, 1 [4]         ; ESC bits 1 1
        set pins, 3 [4]
        set pins, 2 [4]         ; FCT, P = 0
        set pins, 3 [4]         ; flag
        set pins, 2 [4]         ; bits 0 0
        set pins, 0 [3]
        jmp null0
ne0:    jmp y-- dp0             ; T+49 next is data: P = !q
dp1:    set pins, 1             ; T    data char, P = 1
        jmp dc                  ; T+1
ne1:    jmp !y dp1              ; T+49 next is data: P = !q
dp0:    set pins, 2 [1]         ; T    data char, P = 0
dc:     mov crc, null           ; T+2  restart the parity
        set y, 2 [1]            ; T+3  three pairs b0..b5 in the loop
        set pins, 0 [2]         ; T+5  flag 0 (odd)
e:      out x, 1                ; T+8  even bit
        jmp !x e0
        set pins, 1             ; T+10
        jmp o [1]
e0:     set pins, 2 [2]         ; T+10
o:      out x, 1                ; T+13 odd bit
        jmp !x o0
        set pins, 3 [1]         ; T+15
        jmp y-- e               ; T+17
        out x, 1                ; T+38 b6 (even)
        jmp !x b6_0
        set pins, 1             ; T+40
        jmp b7 [1]
o0:     set pins, 0 [1]         ; T+15
        jmp y-- e
        out x, 1                ; T+38 b6 (even)
        jmp !x b6_0
        set pins, 1             ; T+40
        jmp b7 [1]
b6_0:   set pins, 2 [2]         ; T+40
b7:     out x, 1                ; T+43 b7 (odd)
        jmp !x b7_0
        set pins, 3             ; T+45
        mov y, crc              ; T+46
        out x, 2                ; T+47
        jmp !x ne1              ; T+48
        jmp !y ep0              ; T+49 end marker: P = q
ep1:    set pins, 1             ; T    end marker, P = 1
        jmp ec                  ; T+1
