; mvb: generated from model/firmware.ml by bin/firmware_src.ml.
; Assemble or run it with pe_sim (bin/pe_sim.ml). Names in [brackets]
; are definitions in model/firmware.ml.
;
; IEC 61375-3-1 MVB, the Multifunction Vehicle Bus of trains: a sender of
; master frames and slave frames. 1.5 Mbit/s, Manchester coded: a 1 is
; high then low, a 0 low then high. A frame starts with a start bit (a 1)
; and an 8-bit start delimiter that has non-data symbols in it, NH (high
; for a whole bit time) and NL (low): 1 NH NL 0 NH NL 0 0 0 for a master
; frame, 1 1 1 1 NL NH 1 NL NH for a slave frame. Then the data, most
; significant bit first: a master frame is 16 bits (the function code
; and the address), a slave frame 16, 32, 64, 128 or 256 bits, and after
; every 64 bits, or after all of them in a shorter frame, an 8-bit check
; sequence. The frame ends with an end delimiter; here it is an NH, after
; which the line goes silent (low), so a frame both starts and ends with
; a change of level.
;
; The check sequence is a 7-bit CRC with the generator x^7 + x^6 + x^5 +
; x^2 + 1, an even parity bit over the data and those 7 bits, and all 8
; inverted. The firmware computes it on the CRC register with one
; polynomial, x^8 + x^5 + x^3 + x^2 + x + 1: the generator times x + 1
; (0xF4 written for a register that shifts right). The remainder R by
; that product gives both. The 8 bits wanted are R itself when R's last
; bit (which is the parity bit) is 0; when it is 1, they are R with the
; bits for x^7, x^6, x^5 and x^2 turned over, because the generator plus
; 1 is a multiple of x + 1 whose remainder by the generator is 1. So
; after a block the register is read inverted, its parity bit decides,
; and the eight bits go out from the ISR, which shifts right as the
; register holds them (first bit lowest), with a mask in the OSR that
; says which to turn over.
;
; The words after the first are counted down in Y, and a word with a
; multiple of 4 words after it ends a 64-bit block. That is tested when a
; word is pulled, and picks one of two copies of the bit loop: the copy
; for a word that ends a block goes on to the check sequence.
;
; Timing: a half bit is 12 ticks, so the core clock must be 36 MHz times
; CLKDIV: at 36 MHz with CLKDIV 1 the bit rate is exactly 1.5 Mbit/s. At
; 40 MHz no whole number of clocks makes a bit (26.7 are needed). Two
; things make 12 ticks enough. A block's last bit enters the CRC register
; as it is shifted out, a bit before it goes on the line, so the register
; is read while that bit's first half is still on the pin. And the
; register starts again inside every check bit, as the OUTs that read the
; mask feed it too; the reset that counts is the eighth bit's.
;
; The real bus is RS-485 (ESD) or transformer coupled (EMD): the pins are
; for a line driver, P0 its data input and P1 its enable. A frame starts
; after eight bit times or more of silence.
;
; Pins: P0 = data, high for the line's high; P1 = the driver's enable;
; both push-pull, low while the bus is silent. Config: [mvb_config]:
; out_base 0, out_count 1; set_base 0, set_count 2; threshold 16; out
; most significant bit first; crc_poly 0xF4, crc_init 0, crc_invert.
;
; Host protocol, per frame:
;   TX word 0 : bit 15 set for a master frame; bits 3:0 the number of
;               16-bit words less one: 0 for a master frame; 0, 1, 3, 7 or
;               15 for a slave frame of 16 to 256 bits ([mvb_words])
;   then      : the words. A master frame's word is the function code in
;               bits 15:12 and the address in 11:0.
; A word is taken in the last bit of the one before, one every 10.7 us:
; the driver plays them from the packet buffer, faster than the host port
; could push them.
next:   set pins, 0             ; silent: the line low, the driver off
        set x, 15
gap:    jmp x-- gap [11]        ; eight bit times
        pull                    ; the header
        out x, 1                ; bit 15: a master frame
        out null, 11
        out y, 4                ; Y: the words after the first
        pull                    ; the first word
        jmp !x slave
        set pins, 3 [11]        ; half bit 1: the start bit, high; the driver on
        set pins, 2 [11]        ; 2
        set pins, 3 [11]        ; 3, 4: NH
        nop [11]
        set pins, 2 [11]        ; 5, 6: NL
        nop [11]
        nop [11]                ; 7, 8: 0
        set pins, 3 [11]
        nop [11]                ; 9, 10: NH
        nop [11]
        set pins, 2 [11]        ; 11, 12: NL
        nop [11]
        nop [11]                ; 13, 14: 0
        set pins, 3 [11]
        set pins, 2 [11]        ; 15, 16: 0
        set pins, 3 [11]
        set pins, 2 [10]        ; 17, 18: 0
        jmp first
slave:  set pins, 3 [11]        ; 1: the start bit
        set pins, 2 [11]        ; 2
        set pins, 3 [11]        ; 3, 4: 1
        set pins, 2 [11]
        set pins, 3 [11]        ; 5, 6: 1
        set pins, 2 [11]
        set pins, 3 [11]        ; 7, 8: 1
        set pins, 2 [11]
        nop [11]                ; 9, 10: NL
        nop [11]
        set pins, 3 [11]        ; 11, 12: NH
        nop [11]
        nop [11]                ; 13, 14: 1
        set pins, 2 [11]
        nop [11]                ; 15, 16: NL
        nop [11]
        set pins, 3 [10]        ; 17, 18: NH
        jmp first
first:  set pins, 3             ; 204: half bit 18, high
        mov crc, null           ; 205: the check sequence covers the data alone
        out x, 1                ; 206: the first bit
        jmp !y fl [6]           ; 207..213: a frame of one word: it ends the block
        set page, 1             ; 214
        jmp bitn                ; 215
fl:     set page, 1             ; 214
        jmp bitl                ; 215
.align
bitn:   mov pins, x             ; 0: the first half: the bit
        jmp x-- n1 [10]         ; 1..11: X - 1, whose bit 0 is the bit's opposite
n1:     mov pins, x             ; 12: the second half
        jmp !osre nmore [2]     ; 13..15
        jmp y-- nw              ; 16: the word has gone; Y > 0 here
nw:     pull                    ; 17: the next word
        mov isr, null           ; 18
        in y, 2                 ; 19
        mov x, isr              ; 20: the words after it, modulo 4
        jmp !x lw               ; 21: 0: it ends a block
        out x, 1                ; 22: its first bit; the CRC register takes it
        jmp bitn                ; 23
lw:     out x, 1                ; 22
        jmp bitl                ; 23
nmore:  out x, 1 [6]            ; 16..22: the next bit
        jmp bitn                ; 23
bitl:   mov pins, x             ; 0: the same, in a word that ends a block
        jmp x-- l1              ; 1
l1:     jmp !osre lmore         ; 2
        mov isr, crc            ; 3: the block's last bit, already in the register: read it, inverted; it stops
        mov osr, isr            ; 4
        out null, 8 [6]         ; 5..11
        mov pins, x             ; 12: the last bit's second half
        out x, 1                ; 13: the register's bit 7, the parity bit, inverted
        jmp !x odd              ; 14
        set x, 0                ; 15: parity bit 0: every bit as it is
        jmp x-- even            ; 16: X = 0xFFFF
even:   mov osr, x              ; 17
        out null, 8 [1]         ; 18..19: the mask in bits 15:8, a 1 for each bit as it is
cb:     out x, 1                ; 20: the mask's bit for the next check bit
        jmp !x cf               ; 21
        nop [1]                 ; 22..23
        mov pins, isr           ; 0: the bit
        mov x, isr              ; 1
        mov crc, null [8]       ; 2..10: the next block's from 0: the eighth bit always comes this way
        jmp x-- cq              ; 11
cq:     mov pins, x             ; 12: its opposite
        jmp ct                  ; 13
cw:     jmp cb [3]              ; 16..19
odd:    set x, 27               ; 15: parity bit 1: 00011011, bits 0, 1, 2 and 5 turned over
        mov osr, x              ; 16
        out null, 8             ; 17
        jmp cb [1]              ; 18..19
lmore:  nop [8]                 ; 3..11
        mov pins, x             ; 12
        out x, 1 [9]            ; 13..22
        jmp bitl                ; 23
cf:     mov x, isr              ; 22
        jmp x-- cg              ; 23
cg:     mov pins, x             ; 0: the bit turned over
        nop [10]                ; 1..11
        mov pins, isr [1]       ; 12..13: and its opposite
ct:     in null, 1              ; 14: the next check bit to bit 0
        jmp !osre cw            ; 15: eight in all
        jmp y-- nw              ; 16: the next block's first word, if there is one
        nop [6]                 ; 17..23: the frame's last block
        set pins, 3 [15]        ; 24..39: the end delimiter, NH
        nop [5]                 ; 40..45
        set page, 0             ; 46
        jmp next                ; 47
