; eth_tx: generated from model/firmware.ml by bin/firmware_src.ml.
; Its first word goes at address 51, so pe_sim, which starts at 0, refuses
; it: test/eth_tx.hex is it assembled, as loaded. Names in [brackets]
; are definitions in model/firmware.ml.
;
; 10BASE-T Ethernet transmitter: a whole frame on the wire from firmware.
; Preamble, start-of-frame delimiter, the frame Manchester coded at
; 10 Mbit/s, its CRC-32 frame check sequence, and the idle signal that ends
; it.
;
; The core clock must be 40 MHz: a bit is 4 clocks and each half of it 2.
; That leaves no clock in which to fetch a word, so the thread runs with
; autopull, and no host could supply 625,000 words a second, so the frame
; is played from the packet buffer. The CRC register follows every bit OUT
; shifts and the firmware sends what it holds after the data.
;
; Pins (side-set, base P0): P0 = TD+, P1 = TD-, push-pull. Idle is both
; low, no voltage across the pair. A 1 is TD+ low then high, a 0 high then
; low, with TD- the opposite. On a wire they drive a 10BASE-T transformer
; through series resistors.
;
; Config: [eth_tx_config ~odd]. The host loads the buffer with the frame
; from the destination address to the end of the data, padded to at least
; 60 bytes, no FCS: two bytes a word, the first in bits 7:0. A frame with
; an odd number of bytes starts at [eth_tx_odd] instead and its first word
; holds only its first byte, in bits 15:8. The host then sets the buffer
; playing into this thread and enables the thread. The host stops the
; thread before the next frame.
;
; Between frames the thread sends link pulses, which is how the other end
; of a 10BASE-T link knows anyone is there: TD+ high for 100 ns every
; 16 ms. The 16 ms is ten waits of TIMEOUT ticks each, on a pin that can
; never be seen high because it is this thread's own TD+ driven low; each
; one ends at the timeout vector, [eth_tx_tick], which counts it. A host
; that wants the pulses before it has sent anything starts the thread at
; [eth_tx_link].
;
; Every bit has four slots. The first fetches the bit after the one on the
; wire into X, the second asks whether the OSR is empty, and the last two
; branch on X into the loop for a 1 or the loop for a 0. An empty OSR in
; the data means the buffer has played out, and the two slots load the CRC
; register's low half instead; an empty OSR there loads its high half; an
; empty OSR there ends the frame. A branch that must pick between two
; places in one slot jumps one way and falls into the other, which is why
; the loops for a 1 follow one another and use [jmp !x], and the loops for
; a 0 do the same with [jmp x--].
;
; It is the first program here longer than a page: the start and the
; preamble sit at the end of page 0 and the bit loops in page 1.
        .side_set 2
        pull            side 0      ; wait for a frame's first word
        jmp go          side 0
        pull            side 0      ; start here for an odd number of bytes:
        out null, 8     side 0      ;   the first word holds one
go:     set y, 30       side 0
pre:    nop             side 2 [1]  ; preamble: a 1 ...
        nop             side 1 [1]
        nop             side 1 [1]  ; ... and a 0, 31 times
        jmp y-- pre     side 2 [1]
        mov crc, null   side 2      ; it ends 1, 1. The CRC starts with the frame
        set page, 1     side 2
        nop             side 1
        jmp d1          side 1      ; the second 1 is the bit loop's first turn

d1:     out x, 1        side 2      ; sending a 1 from the frame
        jmp !osre d1m   side 2
        mov osr, crc    side 1      ; the data has run out: the FCS, low half
        jmp !x c0       side 1
c1:     out x, 1        side 2      ; sending a 1 from the FCS's low half
        jmp !osre c1m   side 2
        mov osr, crc    side 1      ; its high half
        jmp !x e0       side 1
e1:     out x, 1        side 2      ; sending a 1 from the FCS's high half
        jmp !osre e1m   side 2
        jmp !x e1z      side 1      ; one bit left, in X
        jmp last1       side 1

d0:     out x, 1        side 1      ; the same three, sending a 0
        jmp !osre d0m   side 1
        mov osr, crc    side 2
        jmp x-- c1      side 2
c0:     out x, 1        side 1
        jmp !osre c0m   side 1
        mov osr, crc    side 2
        jmp x-- e1      side 2
e0:     out x, 1        side 1
        jmp !osre e0m   side 1
        jmp x-- e0o     side 2
        jmp last0       side 2

d1m:    jmp !x d1z      side 1      ; the second half of the bit, and on to
        jmp d1          side 1      ;   the loop for the next
d1z:    jmp d0          side 1
c1m:    jmp !x c1z      side 1
        jmp c1          side 1
c1z:    jmp c0          side 1
e1m:    jmp !x e1z2     side 1
        jmp e1          side 1
e1z2:   jmp e0          side 1
d0m:    jmp !x d0z      side 2
        jmp d1          side 2
d0z:    jmp d0          side 2
c0m:    jmp !x c0z      side 2
        jmp c1          side 2
c0z:    jmp c0          side 2
e0m:    jmp !x e0z      side 2
        jmp e1          side 2
e0z:    jmp e0          side 2

e1z:    jmp last0       side 1
e0o:    jmp last1       side 2
last1:  nop             side 2 [1]  ; the last bit, a 1: low, then high
        nop             side 1 [1]
idle:   nop             side 1 [3]  ; start of idle: TD+ high for three bit times
        nop             side 1 [3]
        nop             side 1 [3]
link:   set y, 9        side 0      ; between frames: ten waits of TIMEOUT ticks,
lwait:  wait 1 pin 0 timeout side 0 ;   each on TD+, which this thread holds low,
ltick:  jmp y-- lwait   side 0      ;   and each ending here, at the timeout vector
        nop             side 1 [3]  ; then a link pulse: TD+ high for 100 ns
        jmp link        side 0
last0:  nop             side 1 [1]  ; the last bit, a 0: high, then low
        nop             side 2
        jmp idle        side 2
