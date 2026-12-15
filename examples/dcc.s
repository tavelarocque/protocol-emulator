; dcc: generated from model/firmware.ml by bin/firmware_src.ml.
; Assemble or run it with pe_sim (bin/pe_sim.ml). Names in [brackets]
; are definitions in model/firmware.ml.
;
; DCC (NMRA S-9.2), the track signal of a model railway: the chip as the
; command station's signal generator. The rails carry the signal and the
; power at once, as a square wave whose half periods carry the bits: a 1
; is two halves of 58 us, a 0 two halves of 100 us (S-9.2 allows 55 to 61
; and 95 to 9900; the decoders in the locomotives take 52 to 64 and 90 to
; 10000). A packet is a preamble of at least 14 ones, then each byte after
; a 0 start bit, most significant bit first, then a 0, the error detection
; byte (the exclusive or of every byte before it) and a 1, the packet end
; bit, which may count as the next preamble's first.
;
; The host gives the bytes of each packet; the firmware makes the
; preamble (17 ones, the end bit and 16 more), the start bits, the error
; detection byte and the end bit, and every half period. The exclusive or
; runs in the ISR, one [xor] a byte: the host puts each byte in bits 15-8
; of its word, the shift order of OUT with [out_msb_first], and sets bit 0
; of the last byte's word, so after that byte the ISR's bit 0 is set and
; its high byte is the error detection byte, sent through the same path
; as the data. A full ISR marks that byte, so that after it the preamble
; follows.
;
; Every bit is timed from its first edge: each half is a [set pins] and a
; loop on X, and the work between bits (the next bit from the OSR, the
; count of bits left in Y, the next byte from the host, the exclusive or)
; is done inside the halves, every path the same length.
;
; A command station must never leave the track without packets: when it
; has nothing to say it sends idle packets (0xFF 0x00 0xFF). Here that is
; the host's part: it keeps the TX FIFO fed ([Dcc] in
; host/rail_protocols.py sends idle packets between commands). If it does
; not, the firmware waits for the next byte with the track held at one
; polarity, which a locomotive reads as DC.
;
; P0 and P1 are the two rails' signals, always opposite (P high in the
; first half of every bit). They drive a motor driver's two inputs (an
; H bridge such as a DRV8871 or an L298), which drives the track.
;
; Pins: P0 = P, P1 = N, push-pull. Config: [dcc_config]: set_base 0,
; set_count 2; threshold 16; out most significant bit first; a tick of
; 1 us (CLKDIV 40 at 40 MHz, 10 at 10 MHz, 1 at 1 MHz).
;
; Host protocol on the TX FIFO: each byte of a packet in bits 15-8 of a
; word, bit 0 set on the packet's last byte ([dcc_words]); 2 to 5 bytes, the
; error detection byte left out. A word is taken in the start bit before
; its byte, so the host has a byte's time (about 1 ms) to send the next.
start:  set y, 16               ; 17 ones before the first packet
        jmp pre
bdone:  jmp !isrf bdd           ; -8: a byte has gone; was it the checksum?
        set y, 16 [4]           ; -7..-3: yes: the end bit and 16 preamble ones
        jmp pre [1]             ; -2..-1
bdd:    mov x, isr              ; -7: bit 0 is set once the last byte is in
        set y, 1                ; -6
        and x, y                ; -5
        jmp !x bdm [2]          ; -4..-2
        jmp sbc                 ; -1: a start bit, then the checksum
bdm:    jmp sbd                 ; -1: a start bit, then the next byte
pre:    set pins, 1 [14]        ; a 1 of the preamble: 0..14
        set x, 6                ; 15
p1:     jmp x-- p1 [5]          ; 16..57
        set pins, 2 [14]        ; s0..14
        set x, 5                ; s15
p2:     jmp x-- p2 [5]          ; s16..51
        jmp y-- prg [4]         ; s52..56
        jmp sbd                 ; s57: the first byte's start bit
prg:    jmp pre                 ; s57
sbc:    set pins, 1             ; the start bit before the checksum: 0
        mov osr, isr            ; 1: the checksum, in the high byte
        mov isr, null           ; 2
        in null, 16             ; 3: a full ISR marks the checksum byte
        set y, 7                ; 4: eight bits
        set x, 30               ; 5
c1:     jmp x-- c1 [2]          ; 6..98
        jmp sb2                 ; 99
sbd:    set pins, 1             ; the start bit before a byte: 0
        pull                    ; 1: the byte in bits 15-8, bit 0 set if it is the last
        mov x, osr              ; 2
        mov y, isr              ; 3
        xor y, x                ; 4: the checksum, in the high byte
        mov isr, y              ; 5
        set y, 7                ; 6: eight bits
        set x, 22               ; 7
d1:     jmp x-- d1 [3]          ; 8..99
sb2:    set pins, 2 [14]        ; s0..14
        set x, 26               ; s15
d2:     jmp x-- d2 [2]          ; s16..96
        jmp nxt                 ; s97
nxt:    out x, 1                ; -2: the next bit, most significant first
        jmp !x zero             ; -1
one:    set pins, 1 [14]        ; 0..14
        set x, 6                ; 15
o1:     jmp x-- o1 [5]          ; 16..57
        set pins, 2 [14]        ; s0..14
        set x, 4                ; s15
o2:     jmp x-- o2 [5]          ; s16..45
        jmp y-- ogo [2]         ; s46..48
        jmp bdone               ; s49: bdone at s50
ogo:    nop [5]                 ; s49..54
        jmp nxt                 ; s55
zero:   set pins, 1 [14]        ; 0..14
        set x, 13               ; 15
z1:     jmp x-- z1 [5]          ; 16..99
        set pins, 2 [14]        ; s0..14
        set x, 11               ; s15
z2:     jmp x-- z2 [5]          ; s16..87
        jmp y-- zgo [2]         ; s88..90
        jmp bdone               ; s91: bdone at s92
zgo:    nop [5]                 ; s91..96
        jmp nxt                 ; s97
