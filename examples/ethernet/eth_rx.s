; eth_rx: generated from model/firmware.ml by bin/firmware_src.ml.
; Assemble or run it with pe_sim (bin/pe_sim.ml). Names in [brackets]
; are definitions in model/firmware.ml.
;
; 10BASE-T receive: the other half of [eth_tx], for one thread with the
; bit sampler in front of it.
;
; The sampler does what no program here is fast enough for: it finds the
; middle of each bit on the wire (clock recovery), reads the bit there
; (Manchester decoding) and lets nothing through until the preamble's last
; byte, 0xD5, has gone by. What reaches this program is the frame, a bit at
; a time: the bit on pin 2 and a one-cycle pulse on pin 3 as each arrives,
; never fewer than three cycles apart.
;
; The program takes each bit with one IN. Every 16 make a word, pushed by
; itself, and the CRC register follows them, FCS included, so that after a
; good frame it holds the same number whatever the frame was (0xDEBB20E3).
; X counts the bits. When no pulse comes for TIMEOUT ticks the frame is
; over, and the program pushes three more words: the count, as 0x10000
; minus the number of bits, and the CRC register's two halves. An odd last
; byte gets a word of its own first. With the buffer recording, the host
; reads back the frame and those three words when it likes.
;
; Config: [eth_rx_config]; sampler: [eth_rx_sampler]. The clock is 40 MHz,
; as for [eth_tx], or 50 MHz with [eth_rx_sampler_50].
rx:     mov crc, null           ; the CRC starts from its initial value
        mov x, null
        jmp x-- first           ; X = 0xFFFF: it counts the bits, downwards
first:  wait 1 pin 3            ; a frame's first bit
bit:    in pins, 1              ; take it; the CRC register follows
        wait 1 pin 3 timeout    ; the next bit, or the end of the frame
        jmp x-- bit
eof:    mov y, crc              ; what is left in the CRC register, low half:
                                ;   reading it stops it following the INs
        in null, 8              ; an odd last byte becomes a word of its own
        in x, 16                ; then three more words: the bit count,
        in y, 16                ;   the CRC register's low half
        mov y, crc
        in y, 16                ;   and its high half
        jmp rx
