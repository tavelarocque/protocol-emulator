; lego_pf: generated from model/firmware.ml by bin/firmware_src.ml.
; Assemble or run it with pe_sim (bin/pe_sim.ml). Names in [brackets]
; are definitions in model/firmware.ml.
;
; LEGO Power Functions IR, the speed remote's protocol (LEGO's document
; "LEGO Power Functions RC", version 1.20): the chip as the remote. A
; message is a start bit, 16 bits most significant first and a stop bit,
; each a mark of 6 cycles of a 38 kHz carrier and a pause after it: 10
; cycles for a 0, 21 for a 1, 39 for the start and stop bits, so a 0 is 16
; cycles from mark to mark (421 us), a 1 27 (711 us), the start and stop
; bits 45 (1184 us). The 16 bits are four nibbles: the toggle bit, the
; escape bit and the channel (0 to 3 for channels 1 to 4); the address
; bit and the mode; the data; and the LRC, 0xF xor the first three
; nibbles. In Combo PWM mode (escape 1) the first bit is the address bit
; and nibbles 2 and 3 are outputs B and A; the LRC is the same.
;
; A key press sends the message five times, at times that depend on the
; channel Ch (1 to 4), in units of tm = 16 ms, the longest a message can
; be: (4 - Ch) tm after the key, then 5 tm start to start, 5 tm again,
; then (6 + 2 Ch) tm and (6 + 2 Ch) tm. The firmware makes all of it from
; the host's 12 bits: the LRC, the five messages, every mark and pause,
; and the waits between, with the channel read from the message itself.
; The toggle bit is the host's to flip for each new command.
;
; The carrier: a tick is half a period of 38 kHz, the LED lit for one tick
; and dark for the next, so every mark is 6 whole periods and every time
; is a whole number of periods (tm is 608 of them). CLKDIV 526 at 40 MHz
; (38.02 kHz, 0.05% fast), 132 at 10 MHz (37.88 kHz), 13 at 1 MHz.
;
; Timing. Each bit is a block that starts with its mark and ends, in its
; last four ticks, with fetching the next bit and jumping to its block;
; the one for a 0 is entered a tick early (the conditional jump), through
; a dark tick of its own. After the stop bit's mark the dark time to the
; next message is the period less the message, and the message is longer
; by 11 periods for every 1 in it: so the firmware reads the 16 bits again
; and waits 11 periods more for every 0, then a fixed time, then whole
; units of tm. A unit is one [wait] on the LED, which is dark, so it
; always times out: [lego_pf_config]'s timeout makes it 1215 ticks, and
; the timeout vector ([tv]) counts the units in X and takes the next
; message's first tick. The ISR counts the messages: it starts with 11 of
; 16 bits shifted in and a 1 in bit 13, gains a bit a message, holds the 1
; after the first two (5 tm to the next) but not the third and fourth
; ((6 + 2 Ch) tm), and is full after the fifth. The long wait is made in
; two runs, 7 units and then 2 CC (the channel bits doubled, put in the
; OSR's last three bits), because there is no adder. Page 1 holds the
; time after the stop bit.
;
; Pins: P0 = the LED, push-pull, high = lit (side-set). Config:
; [lego_pf_config]: sideset_base 0, sideset_count 1; threshold 16; out and
; in most significant bit first; timeout 1214 and timeout_vector [tv];
; CLKDIV makes a tick half a period of 38 kHz.
;
; Host protocol: one TX word a key press ([lego_pf_words]): nibbles 1 to
; 3 in bits 15:4, bits 3:0 zero. The first message starts (4 - Ch) tm and
; 21 ticks after the word is taken; the next word is taken 1197 ticks
; (15.75 ms) after the fifth message starts.
        .side_set 1
start:  pull                side 0      ; nibbles 1 to 3 in bits 15:4
        mov isr, osr        side 0
        set y, 15           side 0
        out x, 4            side 0
        xor y, x            side 0
        out x, 4            side 0
        xor y, x            side 0
        out x, 4            side 0
        xor y, x            side 0      ; Y: the LRC, 0xF xor the nibbles
        mov x, isr          side 0
        or y, x             side 0      ; Y: the message
        set x, 4            side 0      ; the ISR counts the messages:
        mov isr, x          side 0      ;   11 bits in, a 1 in bit 13
        in null, 11         side 0
        not x, y            side 0
        mov osr, x          side 0
        out null, 2         side 0
        out x, 2            side 0      ; X: 3 - CC = 4 - Ch units before
        out null, 12        side 0      ; the first message; OSR empty
tv:     jmp x-- wt          side 0      ; the timeout vector: units left?
        jmp !osre more      side 0      ; the long wait's second run
send:   mov osr, y          side 1      ; the start bit: t0
        set x, 4            side 0      ; t1
sm:     nop                 side 1      ; t2..t11: a mark of 6 periods
        jmp x-- sm          side 0
        set x, 17           side 0 [1]  ; t12, t13
sp:     jmp x-- sp          side 0 [3]  ; t14..t85
        jmp nx              side 0      ; t86
one:    set x, 4            side 1      ; a 1: t0
o1:     nop                 side 0      ; t1..t10
        jmp x-- o1          side 1
        set x, 8            side 0 [2]  ; t11..t13
o2:     jmp x-- o2          side 0 [3]  ; t14..t49
        jmp !osre nx        side 0      ; t50: bits left?
        jmp sp1             side 0      ; t51
nx:     out x, 1            side 0      ; the next bit: t-3
        jmp !x zp           side 0      ; t-2
        jmp one             side 0      ; t-1
zp:     nop                 side 0      ; t-1
zero:   set x, 4            side 1      ; a 0: t0
z1:     nop                 side 0      ; t1..t10
        jmp x-- z1          side 1
        set x, 4            side 0 [1]  ; t11, t12
z2:     jmp x-- z2          side 0 [2]  ; t13..t27
        jmp !osre nx        side 0      ; t28: bits left?
        jmp sp1             side 0      ; t29
sp1:    nop                 side 0 [1]  ; t-2, t-1
stop:   set x, 4            side 1      ; the stop bit: t0
s1:     nop                 side 0      ; t1..t10
        jmp x-- s1          side 1
        set page, 1         side 0      ; t11
        jmp gap             side 0      ; t12
.page 0
more:   out x, 3            side 0      ; 2 CC units more
        jmp tv              side 0
wt:     wait 1 pin 0 timeout side 0     ; a unit: the LED is dark
.align
gap:    mov osr, y          side 0      ; t13: the message again
zc:     out x, 1            side 0 [7]  ; 14 ticks a 1,
        jmp !x zz           side 0
        jmp !osre zc        side 0 [4]
        jmp zend            side 0
zz:     set x, 6            side 0      ; 36 a 0
zl:     jmp x-- zl          side 0 [2]
        jmp !osre zc        side 0 [4]
        nop                 side 0
zend:   in null, 1          side 0      ; one more message sent
        jmp !isrf go        side 0
        set page, 0         side 0      ; five: the next key
        jmp start           side 0
.page 1
go:     mov x, isr          side 0
        jmp !x long         side 0
        set x, 4            side 0 [7]  ; after the first two: 4 units
        set page, 0         side 0 [7]
        jmp tv              side 0
.page 1
long:   set x, 3            side 0      ; after the third and fourth:
        mov osr, x          side 0      ;   7 + 2 CC units
        out null, 12        side 0
        mov x, osr          side 0      ; 0x3000
        and x, y            side 0      ; the channel bits
        mov osr, x          side 0
        out x, 5            side 0      ; 2 CC
        mov osr, x          side 0
        out null, 13        side 0      ; ...in the OSR's last 3 bits
        set x, 7            side 0 [1]  ; 7 units first
        set page, 0         side 0
        jmp tv              side 0
