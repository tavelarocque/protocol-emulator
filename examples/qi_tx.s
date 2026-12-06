; qi_tx: generated from model/firmware.ml by bin/firmware_src.ml.
; Assemble or run it with pe_sim (bin/pe_sim.ml). Names in [brackets]
; are definitions in model/firmware.ml.
;
; Qi packets made on the chip: the host gives the header and the message
; bytes, and the chip sends the preamble, frames each byte with its start
; bit, odd parity and stop bit, and adds the checksum, the exclusive-or of
; them all. The signal is the one [qi_cells] describes: 2 kbit/s, the line
; changing at the start of every bit and in the middle of a 1; a preamble
; of eleven 1s; after the checksum's stop bit one more change, two bit
; times there, and the line low.
;
; Pins: P0 = the signal that switches the receiver's modulation load,
; push-pull. Config: [qi_tx_config]: set_base 0; threshold 8; the CRC
; register follows IN, polynomial 0x400 from 0; start at [start]; CLKDIV is
; the clock over 400 kHz: a bit is 200 ticks.
;
; Host protocol: one TX word a byte ([qi_tx_words]), in bits 7:0, the
; header first; bit 8 marks the packet's last byte. The next packet waits
; for its header with the line low.
;
; How: before a byte goes out, a loop shifts its bits from the OSR into the
; ISR, with its parity in which of two copies of the loop is running, and
; adds the parity bit, the stop bit and the byte's flags; the ISR then
; becomes the OSR, with a 0 below the frame for the start bit. Those eleven
; IN bits a byte also go to the CRC register, which with polynomial 0x400
; is an 11-bit exclusive-or of the frames: its low byte is the checksum.
; The line's level is kept in the ISR while a byte is sent and in Y while
; the next is built, in the last bit's second half; a bit's changes come at
; t0 and t100 of its 200 ticks whichever way the program goes.
bit:    mov x, isr              ; t198: the line's level, kept in the ISR
        jmp !x up               ; t199
        set pins, 0             ; t0: every bit starts with a change
        mov isr, null           ; t1
        jmp got                 ; t2
up:     set pins, 1             ; t0
        set x, 1                ; t1
        mov isr, x              ; t2
got:    out x, 1                ; t3: the bit
        jmp !x zero             ; t4
        set x, 22               ; t5..t97
bw1:    jmp x-- bw1 [3]
        mov x, isr              ; t98
        jmp !x up2              ; t99
        set pins, 0             ; t100: a 1 changes in its middle too
        mov isr, null           ; t101
        jmp mid                 ; t102
up2:    set pins, 1             ; t100
        set x, 1                ; t101
        mov isr, x              ; t102
mid:    jmp y-- rest            ; t103: more bits in this byte?
        out x, 2                ; t104: no, the stop bit: this byte's flags
        mov y, isr              ; t105: the level, kept in Y for now
        jmp !x pnext            ; t106: 0, another byte
        set page, 1             ; t107: 1, the checksum next; 2, the end
        jmp x-- dec             ; t108
.page 0
pnext:  pull                    ; t107: the next byte
pentry: jmp build [11]          ; t108..t119
build:  mov isr, null           ; t120: the byte's bits into the ISR (and the
ppE:    out x, 1                ; checksum register), its parity in which of
        in x, 1                 ; these two loops runs: 4 ticks a bit, t121..
        jmp !x ez
        jmp !isrf ppO
        jmp pO
ez:     jmp !isrf ppE
        jmp pE
ppO:    out x, 1
        in x, 1
        jmp !x oz
        jmp !isrf ppE
        jmp pE
oz:     jmp !isrf ppO
        jmp pO
pO:     in null, 1              ; t154: an odd count of 1s: parity 0
        jmp pst                 ; t155
pE:     set x, 1                ; t154: an even count: parity 1
        in x, 1                 ; t155
pst:    set x, 1                ; t156
        in x, 1                 ; t157: the stop bit
        out x, 2                ; t158: the flags, for after it
        in x, 2                 ; t159
        mov osr, isr            ; t160
        out null, 3             ; t161: the 0 below the frame is its start bit
        mov isr, y              ; t162: the level back
        set y, 10               ; t163: eleven bits
        set x, 31               ; t164..t196
bw5:    jmp x-- bw5
        jmp bit                 ; t197
zero:   set x, 31 [1]           ; t5..t102
bw0:    jmp x-- bw0 [2]
        jmp y-- rest            ; t103 (a 0 is never a stop bit)
rest:   set x, 22               ; t104..t196
bw2:    jmp x-- bw2 [3]
        jmp bit                 ; t197

.align
start:  set pins, 0             ; the line rests low
idle:   pull                    ; a packet's header (stalls, line low)
        mov crc, null           ; the checksum starts from 0
        set y, 10               ; the preamble: eleven 1s, from low
pre:    set pins, 1             ; t0
        set x, 13               ; t1..t99
pw1:    jmp x-- pw1 [6]
        set pins, 0             ; t100
        jmp y-- pmore           ; t101
        set y, 0                ; t102: the line is low
        set page, 0             ; t103
        jmp pentry [3]          ; t104..t107
.page 1
pmore:  set x, 31               ; t102..t198
pw2:    jmp x-- pw2 [2]
        jmp pre                 ; t199
dec:    jmp !x csum             ; t109
        jmp end                 ; t110
csum:   mov x, crc              ; t110: the checksum, the register's low byte
        mov isr, null           ; t111
        in x, 8                 ; t112
        in null, 1              ; t113
        set x, 1                ; t114
        in x, 1                 ; t115
        in null, 6              ; t116: checksum | 2 << 8, 2 meaning "the end"
        mov osr, isr            ; t117
        set page, 0             ; t118
        jmp build               ; t119
.page 1
end:    set x, 28               ; t111..t198: after the checksum's stop bit
ew:     jmp x-- ew [2]
        jmp !y eup              ; t199: the line changes once more,
        set pins, 0             ; t200
        jmp erest               ; t201
eup:    set pins, 1             ; t200
        set x, 27 [6]           ; t201..t599: two bit times
ew2:    jmp x-- ew2 [13]
        set pins, 0             ; t600
erest:  set y, 1                ; then rests low
er1:    set x, 31
er2:    jmp x-- er2 [15]
        jmp y-- er1
        jmp idle
