; mfm_encode: generated from model/firmware.ml by bin/firmware_src.ml.
; Assemble or run it with pe_sim (bin/pe_sim.ml). Names in [brackets]
; are definitions in model/firmware.ml.
;
; MFM, the code a floppy disk controller (WD1772, uPD765, Intel 82077)
; writes on a disk, in the IBM System 34 format of PC floppies: the chip
; as the controller's write side, on two chained threads. This is
; [mfm_encode], on thread 0: the bytes the host gives into MFM cells,
; with the sync marks and both CRCs made here; [mfm_write] on thread 1
; puts the cells on the drive's write data line.
;
; Every data bit is a cell of two halves, a clock position and a data
; position, written most significant bit first. A 1 is a flux transition
; in the data position. A transition goes in the clock position only
; between two 0s, so transitions are 2, 3 or 4 half cells apart. At
; 500 kbit/s (a 1.44 MB disk) a half cell is 1 us; at 250 kbit/s (720
; KB) 2 us.
;
; A sector is two fields, each after a gap of 0x4E bytes and 12 bytes of
; 0x00: the ID field, three A1 sync marks, the ID address mark 0xFE, the
; cylinder, head, sector and size code (128 << N bytes) and a CRC; then
; the data field, three A1 marks, the data address mark 0xFB, the data
; and a CRC. An A1 mark is 0xA1 with the clock between its bits 3 and 2
; left out: the cells 0x4489, which no byte makes, so a reader finds a
; field's start by it. The CRC is CRC-16-CCITT (x^16 + x^12 + x^5 + 1)
; from 0xFFFF over the three A1s, the address mark and the bytes after
; it, sent high byte first.
;
; The host gives every byte of the track: gaps, sync zeros, address
; marks, IDs and data. The firmware writes three A1 marks where the host
; asks for them, restarting the CRC register from 0xFFFF and passing the
; marks through it, and the CRC where the host asks for it. The CRC
; register (0x1021 reversed, 0x8408) takes every data bit as OUT shifts
; it, most significant first, so it holds the CRC bit-reversed, its
; first bit to send in bit 0; reading it freezes it until the next
; marks, and its 16 bits are turned round through the ISR, which shifts
; the other way, then sent through the same path as a byte.
;
; Each byte's 16 cells go to thread 1 in a word, the first cell lowest,
; each cell 0 for a transition and 1 for none (the line's level: the
; write data line is low for a pulse). A clock cell is the or of the bit
; before and this one, a data cell the bit inverted; X holds the last
; bit sent from one byte to the next, Y the bit being sent. The kind of
; each host word is taken from its bits 1-0 through the ISR, which
; leaves X alone.
;
; Pins: none (thread 1 drives P0). Config: [mfm_encode_config]:
; threshold 8; out most significant bit first; crc_poly 0x8408, crc_init
; 0xFFFF; no clock divider (every cycle); CHAIN set, so its RX FIFO feeds
; thread 1.
;
; Host protocol on the TX FIFO ([mfm_words]), a word for each byte or
; mark:
;   a byte: in bits 15-8, bits 1-0 zero;
;   1: three A1 marks, the CRC started over;
;   2: the CRC, two bytes.
; Between the host and the line the FIFOs hold a dozen words, 192 us at
; 500 kbit/s. The host must keep thread 0 fed while a track is
; written, or the line pauses where a word was missing (where a WD1772
; would report lost data). The host driver plays up to 1024 words from
; the packet buffer, or pushes them at the host's own speed.
next:   pull                    ; a byte, the marks or the CRC
        mov y, osr
        in y, 2
        in null, 14             ; bits 1-0 alone
        mov y, isr
        mov isr, null
        jmp !y bit              ; 0: a byte
        jmp y-- k1
k1:     jmp !y marks            ; 1: the marks
crc:    mov osr, crc            ; 2: the CRC, its first bit to send in bit 0
r1:     out y, 1                ; reversed through the ISR, a byte at a time
        in y, 1
        jmp !osre r1
        mov osr, osr
r2:     out y, 1
        in y, 1
        jmp !osre r2
        mov osr, isr            ; the CRC, high byte first, MSB first
        mov isr, null
c1:     out y, 1                ; its high byte, as a byte below
        or x, y
        in x, 1
        not x, y
        in x, 1
        mov x, y
        jmp !osre c1
        push
        mov osr, osr            ; then its low byte
bit:    out y, 1                ; the next bit, most significant first, into the CRC
        or x, y                 ; the clock cell: 0, a transition, only between two 0s
        in x, 1
        not x, y                ; the data cell: 0 for a 1
        in x, 1
        mov x, y                ; the bit, for the next clock
        jmp !osre bit
        push                    ; the byte's 16 cells to thread 1
        jmp next
marks:  mov crc, null           ; the CRC from 0xFFFF, the marks through it
        set y, 2                ; three marks
a1:     set x, 1
        in x, 4
        set x, 10
        in x, 4                 ; 0xA1 in bits 15-8
        mov osr, isr
        mov isr, null
a2:     out null, 1             ; into the CRC
        jmp !osre a2
        set x, 13
        in x, 4
        in x, 4
        set x, 14
        in x, 4
        set x, 6
        in x, 4                 ; 0x6EDD: the cells 0x4489, first lowest, inverted
        push
        jmp y-- a1
        set x, 1                ; an A1 ends with a 1
        jmp next
