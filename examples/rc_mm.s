; rc_mm: generated from model/firmware.ml by bin/firmware_src.ml.
; Assemble or run it with pe_sim (bin/pe_sim.ml). Names in [brackets]
; are definitions in model/firmware.ml.
;
; RC-MM, Philips' infrared protocol for multimedia remotes, keyboards and
; mice, as SB-Projects and others describe it in public (Philips' own
; specification was not available): the chip as the remote. A 36 kHz
; carrier, lit a quarter of each period (the duty cycle described is 1:3
; or 1:4). A frame is a header, a mark of 15 periods (416.7 us) and a
; space of 10; then the bits two at a time, most significant first, each
; pair a mark of 6 periods (166.7 us) and a space of 10, 16, 22 or 28
; periods (277.8, 444.4, 611.1, 777.8 us) for 00, 01, 10 and 11; then a
; last mark of 6 periods, which ends the last pair's space. A frame is 12
; bits (a mode, an address and 8 bits of data), 24 (the extended modes,
; a customer's OEM codes among them) or 32. Frames should repeat no more
; often than 36 a second, 27.778 ms (1000 periods) apart, which leaves
; room for other remotes; that is this program's period.
;
; The firmware makes the carrier, every mark and space, and the period:
; frames of the same length start exactly 1000 periods apart. A frame of n
; pairs lasts 31 + 34 n - 6 S periods, where S is the sum over its pairs
; of 3 less the pair, so the time the frame owes the period is made in
; three parts: 34 periods for each of the 16 - n pairs the frame leaves
; out of 16, before it; 6 periods for each unit of S, counted as the
; pairs go; and a fixed time. Y counts S down from 0xFFFF, a [jmp y--] in
; each pair's space for each unit. The ISR counts the pairs: the 34-period
; turns before the frame each shift a bit into it, so it fills after the
; frame's last pair. Each 34-period turn is one [wait] on the LED, which
; is dark, so it always times out ([rc_mm_config]'s timeout, 131 ticks),
; to the loop's head ([fill], the timeout vector). Page 1 holds the last
; mark and the time after it.
;
; A tick is a quarter of a period: the LED is lit for one tick and dark
; for three. Each pair is a block that starts with its mark; the block
; for the next pair is chosen in the last ticks of the space before it,
; and blocks the choice reaches sooner start with a longer dark wait, so
; every mark starts on time. CLKDIV 278 at 40 MHz (35.97 kHz, 0.08% slow),
; 69 at 10 MHz (36.23 kHz).
;
; Pins: P0 = the LED, push-pull, high = lit (side-set). Config:
; [rc_mm_config]: sideset_base 0, sideset_count 1; threshold 16; out most
; significant bit first; timeout 131 and timeout_vector [fill]; CLKDIV
; makes a tick a quarter of a period of 36 kHz.
;
; Host protocol, a frame at a time ([rc_mm_words]):
;   TX word 0 : the number of bits: 12, 24 or 32
;   TX word 1 : the frame's first 16 bits, the first in bit 15 (a 12-bit
;               frame in bits 15:4)
;   TX word 2 : (24 and 32 bits) the rest, from bit 15 down
; Word 1 is taken in the header's space and word 2 after the 8th pair, so
; a frame's words should be in the FIFO together.
        .side_set 1
start:  pull                side 0      ; the number of bits
        out null, 10        side 0
        out y, 6            side 0
        jmp y-- y1          side 0      ; Y: bits - 1
y1:     set x, 31           side 0      ; X: 31, 29, ... down to Y,
        mov isr, null       side 0      ;   16 - bits / 2 turns
fill:   jmp x!=y skip       side 0      ; the timeout vector
        jmp frame           side 0
skip:   in null, 1          side 0      ; a pair the frame leaves out:
        jmp x-- s1          side 0      ;   34 periods
s1:     jmp x-- s2          side 0
s2:     wait 1 pin 0 timeout side 0     ; the LED is dark: to fill
frame:  mov y, null         side 0      ; Y: S counted down from 0xFFFF
        not y               side 0
        set x, 14           side 0
hm:     nop                 side 1      ; the header: 15 periods lit, t0..t59
        jmp x-- hm          side 0 [2]
        set x, 6            side 0 [1]  ; and 10 dark: t60, t61
hs:     jmp x-- hs          side 0 [3]  ; t62..t89
        jmp next            side 0      ; t90
tail:   in null, 1          side 0      ; a pair sent: e+1
        jmp !isrf next      side 0      ; e+2: was it the last?
        set page, 1         side 0      ; e+3
        jmp post            side 0      ; e+4
.page 0
next:   jmp !osre have      side 0      ; g-3
        pull                side 0      ; g-2: the next 16 bits
got:    out x, 2            side 0      ; g-1: the next pair
        jmp !x p0           side 0      ; g
        jmp x-- d1          side 0      ; g+1
d1:     jmp !x p1           side 0      ; g+2
        jmp x-- d2          side 0      ; g+3
d2:     jmp !x p2           side 0      ; g+4
        set x, 5            side 0      ; g+5
m3:     nop                 side 1      ; 11: 6 periods lit, t0..t23
        jmp x-- m3          side 0 [2]
        set x, 11           side 0 [3]  ; 28 dark: t24..t27
l3:     jmp x-- l3          side 0 [7]  ; t28..t123
        jmp tail            side 0      ; t124 = e
have:   jmp got             side 0      ; g-2
p2:     set x, 5            side 0      ; 10: g+5
m2:     nop                 side 1
        jmp x-- m2          side 0 [2]
        jmp y-- k2          side 0      ; one unit of S
k2:     set x, 8            side 0 [2]
l2:     jmp x-- l2          side 0 [7]
        jmp tail            side 0
p1:     set x, 5            side 0 [2]  ; 01: g+3..g+5
m1:     nop                 side 1
        jmp x-- m1          side 0 [2]
        jmp y-- k1          side 0      ; two units
k1:     jmp y-- j1          side 0
j1:     set x, 11           side 0 [1]
l1:     jmp x-- l1          side 0 [3]
        jmp tail            side 0
p0:     set x, 5            side 0 [4]  ; 00: g+1..g+5
m0:     nop                 side 1
        jmp x-- m0          side 0 [2]
        jmp y-- k0          side 0      ; three units
k0:     jmp y-- j0          side 0
j0:     jmp y-- i0          side 0
i0:     set x, 7            side 0
l0:     jmp x-- l0          side 0 [2]
        jmp tail            side 0
.align
post:   set x, 5            side 0 [6]  ; the last mark: e+5..e+11
lm:     nop                 side 1      ; 6 periods lit
        jmp x-- lm          side 0 [2]
        not x, y            side 0      ; X: S
lb:     jmp x-- lbb         side 0      ; 6 periods for each unit of S
        set y, 12           side 0 [7]  ; then the fixed time
fx:     set x, 30           side 0
fl:     jmp x-- fl          side 0 [3]
        jmp y-- fx          side 0 [3]
        set page, 0         side 0
        jmp start           side 0
.page 1
lbb:    nop                 side 0 [7]
        nop                 side 0 [7]
        nop                 side 0 [5]
        jmp lb              side 0
