; fdxb: generated from model/firmware.ml by bin/firmware_src.ml.
; Assemble or run it with pe_sim (bin/pe_sim.ml). Names in [brackets]
; are definitions in model/firmware.ml.
;
; FDX-B (ISO 11784 and ISO 11785), the animal identification transponder
; of a pet's microchip or a cow's ear tag: the tag's answer to a reader's
; 134.2 kHz field, and a reader of it, on three threads. A tag sends its
; telegram over and over, back to back, while it is in the field: 128
; bits at 134.2 kHz / 32, 4194 bit/s (a bit of 238.45 us), in
; differential bi-phase: the line changes at the start of every bit, and
; in the middle of a 0 as well. The telegram is a header of ten 0s and a
; 1, then thirteen blocks of 8 bits, least significant first, each
; followed by a control bit of 1: the 64-bit identification code in
; eight blocks, a CRC of it in two, and 24 bits of trailer (more data if
; the code says so, otherwise 0) in three. The code, in the order sent:
; the national identification code (38 bits), the country (10 bits, an
; ISO 3166 number, or 900 to 998 for a manufacturer's code), the data
; block flag (1: the trailer carries data), 14 reserved bits, and the
; animal application flag. The CRC is ISO 11785's CRC-CCITT of the 64
; bits: polynomial x^16 + x^12 + x^5 + 1 from 0, the bits taken in the
; order sent, sent least significant bit first (the CRC some call
; Kermit).
;
; The tag (thread 2, from [tag]) makes all of it but the code and the
; trailer, which the host gives a byte at a time: the header, each
; control bit, the CRC, on the CRC register, and every edge. The register
; (polynomial 0x8408, from 0) takes the first bit of every OUT, one OUT a
; bit, so it takes the code's 64 bits; reading it after the eighth byte
; freezes it, and its two bytes go out through the OSR like the host's.
; Every bit is 38 ticks and every edge a [mov pins, x] at its tick 0, or
; at tick 19 in a 0. The level is kept in the ISR: X takes it, inverted,
; back to the ISR and onto the pin, in the three ticks before each edge.
; Y counts the header's 0s, then the blocks left; the OSR's count
; (threshold 8) says when a block's bits are done.
;
; The reader is two chained threads. The line thread (thread 0, from
; [line]) turns the line back into bits: from each bit's first edge it
; looks again 28 ticks later, three quarters of the way through, and a
; level that has changed since the edge is a 0, one that has not a 1.
; Then it waits for the next bit's first edge, which after a 1 takes the
; line away from the level the bit had and after a 0 brings it back to
; it, and times the next bit from that edge. It hands each bit on as a
; word (0 or 1), and 2 when that edge is a bit's time late, through its
; wait's timeout ([fdxb_lost]): the line is lost. With CHAIN set, the words
; reach the framing thread (thread 1, from [frame]), which needs no
; timing and runs every clock. It waits for ten 0s and a 1, then takes
; thirteen blocks of 8 bits, each into the ISR (threshold 8) and, with
; [crc_in], into its CRC register (the same polynomial), each block
; followed by a 1. After the tenth block the register has taken the 64
; bits and the CRC sent with them, and holds 0 if they agree. It hands
; the host the code's eight bytes and the trailer's three, then 0xFFFF;
; at a control bit of 0, a CRC that does not agree or the line lost, it
; stops, gives 0xFFFE instead and looks for the next header. A byte the
; host gets is only part of a telegram once 0xFFFF follows.
;
; A tag's pin switches its load across its coil (through a transistor);
; a reader's pin is its demodulator's output. P0 is both here: on one chip the
; reader reads the tag with no wiring, a chip that is only a tag drives
; P0, and one that is only a reader has P0 as an input.
;
; Pins: P0 = the tag's signal, push-pull, and the reader's input.
; Config: [fdxb_config]: the tag: start [fdxb_tag], out_base 0,
; out_count 1, threshold 8, crc_poly 0x8408, crc_init 0; the line:
; start [fdxb_line], timeout 38, timeout_vector [fdxb_lost]; both a tick
; of 1/38 of a bit: CLKDIV 251 at 40 MHz (half a bit is 4769 clocks,
; 19 x 251). The framer: start [fdxb_frame], threshold 8, crc_poly
; 0x8408, crc_init 0, crc_in, CLKDIV 0; CHAIN set. Enable the tag before
; making P0 push-pull: it drives the line low until the first telegram.
;
; Host protocol: the tag's TX FIFO, eleven words a telegram
; ([fdxb_words]), a byte each in bits 7-0: the code's eight bytes, then
; the trailer's three. A telegram follows the last with no gap while the
; host keeps up (a byte every 2.1 ms); with none to send the line rests
; after the last control bit. The framer's RX FIFO: a telegram's eleven
; bytes and 0xFFFF, or 0xFFFE after what was not a telegram.
tag:    mov pins, null          ; the line low until the first telegram
        mov isr, null           ; the line's level, kept in the ISR
        jmp next
zero:   mov x, isr              ; -3: a 0 of the header
        not x                   ; -2
        mov isr, x              ; -1
        mov pins, x [15]        ; 0..15: its first edge
        mov x, isr              ; 16
        not x                   ; 17
        mov isr, x              ; 18
        mov pins, x [14]        ; 19..33: its middle edge
        jmp y-- zero            ; 34: ten in all
        mov x, isr              ; -3: the header's last bit, a 1
        not x                   ; -2
        mov isr, x              ; -1
        mov pins, x [15]        ; 0..15
        set y, 12 [15]          ; 16..31: thirteen blocks
        nop [1]                 ; 32..33
        jmp data                ; 34
data:   mov x, isr              ; -3: a bit of a block
        not x                   ; -2
        mov isr, x              ; -1
        mov pins, x             ; 0: its first edge
        out x, 1 [13]           ; 1..14: least significant first; the CRC takes it
        jmp !x dz               ; 15
        nop [3]                 ; 16..19: a 1: no edge in the middle
        jmp dmore               ; 20
dz:     mov x, isr              ; 16: a 0
        not x                   ; 17
        mov isr, x              ; 18
        mov pins, x [1]         ; 19..20: its middle edge
dmore:  jmp !osre dnext         ; 21: bits left in the block?
        nop [11]                ; 22..33
        jmp ctl                 ; 34: no: its control bit
dnext:  nop [11]                ; 22..33
        jmp data                ; 34
ctl:    mov x, isr              ; -3: a control bit, a 1
        not x                   ; -2
        mov isr, x              ; -1
        mov pins, x             ; 0
        jmp !y next             ; 1: the thirteenth block has gone
        jmp y-- c1              ; 2: Y: the blocks after the next
c1:     set x, 4                ; 3
        jmp x!=y c2             ; 4
        mov osr, crc [15]       ; 5..20: block 8, the CRC's low byte; the read freezes it
        nop [12]                ; 21..33
        jmp data                ; 34
c2:     set x, 3                ; 5
        jmp x!=y c3             ; 6
        mov osr, osr [15]       ; 7..22: block 9, its high byte, now at the bottom
        nop [10]                ; 23..33
        jmp data                ; 34
c3:     pull [15]               ; 7..22: the next byte from the host
        nop [10]                ; 23..33
        jmp data                ; 34
next:   pull                    ; 2: the next telegram's first byte (until it comes, the line rests)
        mov crc, null           ; 3: the CRC from 0
        set y, 9 [15]           ; 4..19: ten 0s
        nop [13]                ; 20..33
        jmp zero                ; 34
.align
line:   mov osr, pins           ; the line's level
        out y, 1                ; Y: P0
        jmp !y lrise
        wait 0 pin 0            ; an edge, however long it takes
        jmp at0
lrise:  wait 1 pin 0
        jmp at1
lost:   set x, 2                ; no edge for a bit's time: the line is lost
        in x, 16
        push
        jmp line
at0:    set y, 0 [15]           ; 2..17: a bit's first edge was seen at 0; the line is now Y
        jmp look                ; 18
at1:    set y, 1 [15]           ; 2..17
        nop                     ; 18
look:   nop [8]                 ; 19..27
        mov osr, pins           ; 28: three quarters of the way through
        out x, 1                ; 29: the level now
        jmp x!=y lzero          ; 30: changed in the middle: a 0
        set x, 1                ; 31: a 1
        in x, 16                ; 32
        push                    ; 33
        jmp !y w1               ; 34: the next edge takes the line away from Y
        wait 0 pin 0 timeout
        jmp at0
w1:     wait 1 pin 0 timeout
        jmp at1
lzero:  in null, 16             ; 31: a 0
        push                    ; 32
        jmp !y w0               ; 33: the next edge brings the line back to Y
        wait 1 pin 0 timeout
        jmp at1
w0:     wait 0 pin 0 timeout
        jmp at0
.align
frame:  set y, 10               ; 0s still wanted before a header's 1
hunt:   pull                    ; a bit from the line thread
        out x, 1
        jmp !x hz
        jmp y-- frame           ; a 1 too soon: start again
        mov crc, null           ; a 1 after ten 0s: a header; the CRC from 0
        mov isr, null
        set y, 12               ; thirteen blocks
fbit:   pull                    ; a bit of a block
        out x, 1
        in x, 1                 ; least significant first, into the byte and the CRC
        out x, 1                ; 2: the line lost
        jmp !x fok
        jmp bad
fok:    jmp !isrf fbit          ; eight bits
        pull                    ; the control bit
        out x, 1
        jmp !x bad              ; a 0 (or the line lost): not a telegram
        set x, 4
        jmp x!=y f9
        mov isr, null           ; block 8, the CRC's first byte: not the host's
        jmp fnext
f9:     set x, 3
        jmp x!=y fkeep
        mov x, crc              ; block 9: the 80 bits leave 0 if the CRC agrees
        jmp !x fcrc
        jmp bad
fcrc:   mov isr, null
        jmp fnext
fkeep:  push                    ; a byte of the code or the trailer, to the host
fnext:  jmp y-- fbit
        set x, 0                ; thirteen blocks, all good
        not x
        in x, 16
        push                    ; 0xFFFF: a telegram
        jmp frame
hz:     out x, 1                ; a 0, or the line lost
        jmp !x hz0
        jmp frame
hz0:    jmp !y hunt             ; ten 0s or more: wait for the 1
        jmp y-- hunt
bad:    set x, 1
        not x
        in x, 16
        push                    ; 0xFFFE: what came since the last mark is not a telegram
        jmp frame
