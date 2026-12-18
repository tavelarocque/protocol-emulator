; kaseikyo_tx: generated from model/firmware.ml by bin/firmware_src.ml.
; Assemble or run it with pe_sim (bin/pe_sim.ml). Names in [brackets]
; are definitions in model/firmware.ml.
;
; Kaseikyo infrared transmitter (the Japanese 48-bit format of Panasonic,
; Denon, JVC and others, also called the AEHA format), the carrier
; included, so the pin drives an IR LED. The program makes the whole
; frame from the fields: the leader, every bit, the parity nibble, the
; check byte, the stop bit and the silence after it.
;
; The format, as DecodeIR gives it for Panasonic,
; {37k,432}<1,-1|1,-3>(8,-4,2:8,32:8,D:8,S:8,F:8,(D^S^F):8,1,-173)+, with
; any maker code in place of 2 and 32 and the low nibble of the third
; byte the parity nibble of DecodeIR's Kaseikyo entry. A unit is 432 us,
; 16 periods of the 37 kHz carrier (36.7 kHz in other descriptions). The
; leader is 8 units lit and 4 dark; then 48 bits, least significant first, each a unit lit
; and a unit dark for a 0 or three for a 1; then a unit lit (the stop
; bit) and 173 units dark. The 48 bits are six bytes: the maker code (16
; bits: 0x2002 is Panasonic's, sent as 0x02 then 0x20); the parity
; nibble X, the exclusive-or of the maker code's four nibbles; the device
; D (4 bits); the subdevice S and the function F (8 bits each); and the
; check byte C, the exclusive-or of the three bytes before it (X and D
; together, S, and F). A remote held down sends the frame again, each
; 173 units after the last one's stop bit.
;
; Timing: a tick is half a carrier period, a unit 32 ticks, and every
; burst and silence is a whole number of units: the frame is exact in
; carrier periods. A burst alternates the LED every tick, starting lit.
; The work between words (the next word, X, C) is done in the dark unit
; at the end of a word's last bit, every path through it the same
; length, and X during the leader's dark.
;
; The chip works out X and C: X during the leader, from the maker code,
; with [xor] on the code shifted down 8 and then 4 through the ISR, which
; keeps it until the second word; C from the second word (X and D, S)
; folded to a byte the same way and kept in the ISR's high byte, then
; with F. Which word is being sent is the page: the maker code's bits in
; page 0, the rest in page 1, the loops the same but for what they do at
; the end of a word.
;
; Pins: P0 = the LED, push-pull, high = lit (side-set). Config:
; [kaseikyo_tx_config]: sideset_base 0, sideset_count 1; threshold 16;
; shifts least significant bit first; CLKDIV makes a tick half a carrier
; period: 135 for 37.04 kHz at 10 MHz (a unit then exactly 432 us), 27 at
; 2 MHz, 541 at 40 MHz (36.97 kHz).
;
; Host protocol, three TX words a frame ([kaseikyo_tx_words]):
;   word 0 : the maker code, 16 bits
;   word 1 : the device in bits 7:4 and the subdevice in bits 15:8,
;            bits 3:0 zero (the chip puts X there)
;   word 2 : the function in bits 7:0, bits 15:8 zero (the chip puts C
;            there)
; Word 0 is taken as the leader starts, word 1 and 2 at the end of the
; word before, so all three should be in the FIFO before the frame
; begins.
        .side_set 1
start:  pull                side 0        ; word 0: the maker code
        set x, 31           side 0
hm:     nop                 side 1        ; the leader: 8 units lit, 32 x 8 ticks
        nop                 side 0
        nop                 side 1
        nop                 side 0
        nop                 side 1
        nop                 side 0
        nop                 side 1
        jmp x-- hm          side 0
        mov x, osr          side 0        ; then 4 units dark, 128 ticks: t1
        mov isr, x          side 0        ; t2: X, the exclusive-or of the
        in null, 8          side 0        ; t3   maker code's nibbles: the
        mov y, isr          side 0        ; t4   code shifted down 8
        xor x, y            side 0        ; t5   (in the ISR), then 4
        mov isr, x          side 0        ; t6
        in null, 4          side 0        ; t7
        mov y, isr          side 0        ; t8
        xor x, y            side 0        ; t9
        set y, 15           side 0        ; t10
        and x, y            side 0        ; t11
        mov isr, x          side 0        ; t12: X, kept in the ISR
        set y, 27           side 0        ; t13
hs:     jmp y-- hs          side 0 [3]    ; t14..t125
        jmp b0              side 0 [2]    ; t126..t128
b0:     out x, 1            side 1        ; a bit: a unit lit, t1
        set y, 13           side 0        ; t2
bm0:    nop                 side 1        ; t3..t30
        jmp y-- bm0         side 0
        nop                 side 1        ; t31
        jmp !x z0           side 0        ; t32
        set y, 30           side 0        ; a 1: two units more dark, s1
o0:     jmp y-- o0          side 0 [1]    ; s2..s63
        nop                 side 0        ; s64
z0:     jmp !osre n0        side 0        ; the last unit dark: t1; bits left?
        pull                side 0        ; t2: word 1, device and subdevice
        mov y, osr          side 0        ; t3
        mov x, isr          side 0        ; t4: X
        or x, y             side 0        ; t5: bytes 2 and 3
        mov osr, x          side 0        ; t6
        mov isr, x          side 0        ; t7: the two folded into one
        in null, 8          side 0        ; t8
        mov y, isr          side 0        ; t9
        xor y, x            side 0        ; t10: byte 2 ^ byte 3 in bits 7:0
        mov isr, null       side 0        ; t11
        in y, 8             side 0 [7]    ; t12..t19: kept in bits 15:8
        set page, 1         side 0 [7]    ; t20..t27
        jmp b1              side 0 [4]    ; t28..t32
.page 0
n0:     set y, 28           side 0        ; t2
l0:     jmp y-- l0          side 0        ; t3..t31
        jmp b0              side 0        ; t32

.align
b1:     out x, 1            side 1        ; page 1: the same bit, t1
        set y, 13           side 0
bm1:    nop                 side 1
        jmp y-- bm1         side 0
        nop                 side 1
        jmp !x z1           side 0
        set y, 30           side 0
o1:     jmp y-- o1          side 0 [1]
        nop                 side 0
z1:     jmp !osre n1        side 0        ; t1
        pull                side 0        ; t2: word 2, the function
        mov y, osr          side 0        ; t3: F
        mov x, isr          side 0        ; t4: (byte 2 ^ byte 3) << 8
        mov isr, null       side 0        ; t5
        in y, 8             side 0        ; t6
        mov y, isr          side 0        ; t7: F << 8
        xor x, y            side 0        ; t8: C, in bits 15:8
        mov y, osr          side 0        ; t9
        or x, y             side 0        ; t10: F, then C
        mov osr, x          side 0 [7]    ; t11..t18
        nop                 side 0 [5]    ; t19..t24
        jmp b2              side 0 [7]    ; t25..t32
n1:     set y, 28           side 0        ; t2
l1:     jmp y-- l1          side 0        ; t3..t31
        jmp b1              side 0        ; t32
b2:     out x, 1            side 1        ; the last word's bits, t1
        set y, 13           side 0
bm2:    nop                 side 1
        jmp y-- bm2         side 0
        nop                 side 1
        jmp !x z2           side 0
        set y, 30           side 0
o2:     jmp y-- o2          side 0 [1]
        nop                 side 0
z2:     set y, 29           side 0        ; t1
l2:     jmp y-- l2          side 0        ; t2..t31
        jmp !osre b2        side 0        ; t32: bits left?
        set y, 13           side 1        ; the stop bit, a unit lit: t1
        nop                 side 0        ; t2
sm:     nop                 side 1        ; t3..t30
        jmp y-- sm          side 0
        nop                 side 1        ; t31
        set y, 30           side 0        ; t32
lo:     set x, 21           side 0        ; then 173 units dark, 5536 ticks to
li:     jmp x-- li          side 0 [7]    ;   the next leader: 31 x 178 here,
        jmp y-- lo          side 0        ;   8 + 8 below, and 2 at start
        set page, 0         side 0 [7]
        jmp start           side 0 [7]
