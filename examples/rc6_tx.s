; rc6_tx: generated from model/firmware.ml by bin/firmware_src.ml.
; Assemble or run it with pe_sim (bin/pe_sim.ml). Names in [brackets]
; are definitions in model/firmware.ml.
;
; RC-6 infrared transmitter, mode 0 frames and the rest, carrier included,
; the whole frame made on the chip: the host gives the mode, the toggle
; bit, the address and the command. In units of 16 periods of the 36 kHz
; carrier (444 us): a leader lit for 6 and dark for 2; a start bit, 1;
; three mode bits; the toggle bit, twice as long as the others; 8 address
; and 8 command bits, most significant first. A 1 is lit then dark, a 0
; dark then lit (the other way round from RC-5), and where two lit halves
; meet the carrier runs on unbroken. At least 6 units dark follow.
;
; Pins: P0 = the LED, push-pull, high = lit (side-set). Config:
; [rc6_tx_config]: sideset_base 0, sideset_count 1; threshold 16; out
; most significant bit first; CLKDIV makes a tick half a carrier period:
; 139 for 36 kHz at 10 MHz.
;
; Host protocol: two TX words a frame ([rc6_tx_words]): the toggle bit in
; bit 3 and the mode in bits 2:0; then the address in bits 15:8 and the
; command in bits 7:0.
;
; Timing: a unit is 32 ticks. Each half of a bit is one block of exactly
; 32, and the block that ends a bit fetches the next and jumps, in its
; last three ticks, to the block that starts it (a block entered by the
; conditional jump starts a tick early, with an instruction that keeps the
; line as it was). A lit block alternates the LED every tick, so a burst
; is always whole carrier periods. Which field is being sent is the page:
; the mode bits run in page 0, the address and command in page 1, and the
; blocks are the same in both but for what they do when the OSR runs
; out.
        .side_set 1
frame:  pull                side 0        ; word 1: toggle in bit 3, mode in bits 2:0
        set x, 2            side 0
ld1:    set y, 29           side 1        ; leader: 3 x 32 carrier periods
        nop                 side 0
ld2:    nop                 side 1
        jmp y-- ld2         side 0
        nop                 side 1
        jmp x-- ld1         side 0
        out null, 12        side 0        ; leader's dark, 64 ticks: t1
        out y, 1            side 0        ; t2: the toggle bit,
        mov isr, y          side 0        ; t3: kept in the ISR
        set y, 18           side 0        ; t4
ldk:    jmp y-- ldk         side 0 [2]    ; t5..t61
        nop                 side 0 [1]    ; t62, t63
        jmp L1              side 0        ; t64: the start bit, a 1
L1:     set y, 12           side 1        ; a 1's lit half: t1
        nop                 side 0        ; t2
l1l:    nop                 side 1        ; t3..t28
        jmp y-- l1l         side 0
        nop                 side 1        ; t29
        nop                 side 0        ; t30
        nop                 side 1        ; t31
        jmp D1              side 0        ; t32
D1:     jmp !osre d1n       side 0        ; a 1's dark half: t1, bits left?
        jmp sd              side 0        ; t2: the mode field is over
d1n:    set y, 26           side 0        ; t2
d1l:    jmp y-- d1l         side 0        ; t3..t29
        out x, 1            side 0        ; t30: the next bit
        jmp !x D0           side 0        ; t31
        jmp L1              side 0        ; t32
D0:     set y, 29           side 0        ; a 0's dark half: t0 (the last unit's t32)
d0l:    jmp y-- d0l         side 0        ; t1..t30
        nop                 side 0        ; t31
        jmp L0              side 0        ; t32
L0:     jmp !osre l0n       side 1        ; a 0's lit half: t1, bits left?
        jmp sl              side 0        ; t2: the mode field is over
l0n:    set y, 11           side 0        ; t2
l0l:    nop                 side 1        ; t3..t26
        jmp y-- l0l         side 0
        nop                 side 1        ; t27
        nop                 side 0        ; t28
        nop                 side 1        ; t29
        out x, 1            side 0        ; t30: the next bit
        jmp !x D0           side 1        ; t31
        jmp L1              side 0        ; t32
sd:     set y, 24           side 0        ; after the mode field, in a dark half: t3
sdl:    jmp y-- sdl         side 0        ; t4..t28
        set page, 1         side 0        ; t29
        mov x, isr          side 0        ; t30: the toggle bit
        jmp !x T0           side 0        ; t31
        jmp T1              side 0        ; t32
.page 0
sl:     set y, 11           side 1        ; after the mode field, in a lit half: t3
        nop                 side 0        ; t4
sll:    nop                 side 1        ; t5..t28
        jmp y-- sll         side 0
        set page, 1         side 1        ; t29
        mov x, isr          side 0        ; t30: the toggle bit
        jmp !x T0           side 1        ; t31
        jmp T1              side 0        ; t32

.align
T1:     set y, 30           side 1        ; toggle 1: 2 units lit, t1
        nop                 side 0        ; t2
t1l:    nop                 side 1        ; t3..t64
        jmp y-- t1l         side 0
        pull                side 0        ; then 2 dark: t1, word 2 (address, command)
        set y, 28           side 0 [1]    ; t2, t3
t1d:    jmp y-- t1d         side 0 [1]    ; t4..t61
        out x, 1            side 0        ; t62: the first bit
        jmp !x D0b          side 0        ; t63
        jmp L1b             side 0        ; t64
T0:     pull                side 0        ; toggle 0: 2 units dark, t0; word 2
        set y, 30           side 0 [1]    ; t1, t2
t0d:    jmp y-- t0d         side 0 [1]    ; t3..t64
        set y, 28           side 1        ; then 2 lit: t65
        nop                 side 0        ; t66
t0l:    nop                 side 1        ; t67..t124
        jmp y-- t0l         side 0
        nop                 side 1        ; t125
        out x, 1            side 0        ; t126: the first bit
        jmp !x D0b          side 1        ; t127
        jmp L1b             side 0        ; t128
L1b:    set y, 12           side 1        ; page 1's blocks: as page 0's
        nop                 side 0
l1lb:   nop                 side 1
        jmp y-- l1lb        side 0
        nop                 side 1
        nop                 side 0
        nop                 side 1
        jmp D1b             side 0
D1b:    jmp !osre d1nb      side 0
        jmp endf            side 0        ; t2: the frame's last bit was a 1
d1nb:   set y, 26           side 0
d1lb:   jmp y-- d1lb        side 0
        out x, 1            side 0
        jmp !x D0b          side 0
        jmp L1b             side 0
D0b:    set y, 29           side 0
d0lb:   jmp y-- d0lb        side 0
        nop                 side 0
        jmp L0b             side 0
L0b:    jmp !osre l0nb      side 1
        jmp slb             side 0
l0nb:   set y, 11           side 0
l0lb:   nop                 side 1
        jmp y-- l0lb        side 0
        nop                 side 1
        nop                 side 0
        nop                 side 1
        out x, 1            side 0
        jmp !x D0b          side 1
        jmp L1b             side 0
slb:    set y, 13           side 1        ; the frame's last bit was a 0: t3
        nop                 side 0        ; t4
slbl:   nop                 side 1        ; t5..t32
        jmp y-- slbl        side 0
endf:   set y, 31           side 0        ; at least 6 units dark after the frame
e:      jmp y-- e           side 0 [6]
        set page, 0         side 0
        jmp frame           side 0
