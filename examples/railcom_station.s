; railcom_station: generated from model/firmware.ml by bin/firmware_src.ml.
; Assemble or run it with pe_sim (bin/pe_sim.ml). Names in [brackets]
; are definitions in model/firmware.ml.
;
; RailCom (RCN-217), DCC's way back: after every packet the command
; station cuts the power for about 450 us (the cutout) and the decoders
; in the locomotives answer in it, as bytes at 250 kbit/s that detectors
; on the track pick up. The four threads are the whole system: thread 0
; a command station that makes the cutout, threads 1 and 2 a locomotive
; decoder that answers in it, thread 3 a detector. On a layout they are
; three devices; here each thread uses only its own pins, so any of them
; can be used alone.
;
; Times are from the end bit's last edge (time 0). The station drives
; the track on to 26..32 us (TCS), then both rails low, not driven, to
; 454..488 us (TCE), then the next preamble. In the cutout, channel 1,
; 80 to 177 us, holds two bytes and channel 2, 193 to 454 us, up to six.
; Each byte is a start bit (0), eight bits least significant first and
; a stop bit (1), on a line idle at 1, and is one of the 4-of-8 codes of
; table 2: 64 for six bits each, ACK (0x0F, 0xF0) and NAK (0x3C). A 12-bit
; datagram is two of them: a 4-bit ID and 8 bits of data.
;
; A locomotive decoder answers after every good packet to any locomotive
; (a short address, 1 to 127, or a long one, first byte 0xC0 to 0xE7),
; in channel 1, with its own address: ADR1 (ID 1) and ADR2 (ID 2) by
; turns (table 11), so that a detector learns which locomotive is on its
; section. After a good packet to its own address it answers in channel
; 2 too, with what its host gives (a POM read, say) or else an ACK. After
; anything else (the idle packet, the broadcast address, an accessory, a
; bad checksum, fewer than three bytes) it says nothing.
;
; [railcom_station] (thread 0) is [dcc] with the cutout: after each
; packet's end bit it holds P on to 29 us, drives both rails low to 471
; us, then sends 14 preamble ones (RCN-217 2.4 asks for 12 after a
; cutout); 17 before the first packet. Its pins, config and host protocol
; are [dcc]'s.
;
; [railcom_decoder] (thread 1) reads the track as a decoder does: each
; bit from P's rise, a 1 if P falls within 78 us (the wait's timeout),
; else a 0. It needs ten preamble ones, then takes the bytes into the ISR
; (8-bit threshold, most significant first) and their exclusive or into
; the CRC register (polynomial 0x80 and CRC_IN: an 8-bit rotation, 0 at
; the end of a good packet). Its state is the page: page 0 the preamble,
; page 3 the first byte (and a long address's second), page 1 a packet to
; another locomotive, page 2 one to its own address. Page 3 sorts the
; first byte by its bits, as RCN-211 table 1 does, and compares the
; address with Y, which holds the decoder's own. The OSR counts the
; bytes still needed for a whole packet. Every page has its timeout
; vector's jump at the same place, so one vector serves all four. At
; the end bit of a good packet it raises P3 (another locomotive's) or P3
; and P4 (its own) at time 0, until the next bit.
;
; [railcom_sender] (thread 2) answers on the RailCom line, P2: at P3's
; rise it waits to 84 us and sends channel 1's datagram, then swaps it
; for the other; if P4 is up, it waits to 198 us and sends channel 2:
; three words from its TX FIFO if the host has given an answer, an ACK
; if not. Every bit is 4 ticks of 1 us. The 4-of-8 coding is the host's:
; with no table lookup the chip would need a tree of compares for 64
; codes, more words than the thread has.
;
; [railcom_detector] (thread 3) finds the cutout as P falling with N
; low, then reads the RailCom line as a UART, each bit at its middle, in
; ticks of 0.25 us: two bytes in channel 1, while up to 90 us of waiting
; last (from TCS, so to about 119 us when nothing comes), then six in
; channel 2, while up to 320 us of waiting last. A byte not sent is 0.
; It pushes four words a cutout: channel 1's two bytes, channel 2's six,
; two to a word, the first in the low byte. The codes stay as they are;
; the host decodes them.
;
; Pins: P0 = P, P1 = N (the station drives them; the decoder and the
; detector read them, through a track interface such as an
; optocoupler); P2 = the RailCom line, idle high (the sender drives it,
; to a current source onto the track; the detector reads it, from a
; RailCom detector's comparator); P3, P4 = the decoder's signals to the
; sender. Configs: [railcom_station_config] ([dcc_config]),
; [railcom_decoder_config] (set_base 3, set_count 2; CRC as above;
; timeout 77 to [railcom_decoder_vector]), [railcom_sender_config]
; (out_base 2, set_base 2, threshold 16, autopull; timeout 0 to
; [railcom_sender_idle]: no answer wanted, back to idle),
; [railcom_detector_config] (in_base 2, threshold 16, autopush; timeout
; 38 to [railcom_detector_vector]). Ticks: 1 us for the station, the
; decoder and the sender (CLKDIV 40 at 40 MHz), 0.25 us for the detector
; (CLKDIV 10).
;
; Host protocol. Thread 0: [dcc_words]. Thread 1: one word, the decoder's
; address as a packet starts with it ([railcom_decoder_word]: the short
; address, or 0xC0 or its high bits in bits 15-8 and its low byte).
; Thread 2: first channel 1's two datagrams, ADR1 and ADR2
; ([railcom_sender_words]); then each answer in channel 2 as three words,
; six codes filled up with ACK, as RCN-217 section 3 allows
; ([railcom_answer_words], [railcom_datagram12]). An answer goes with the
; next packet to the decoder's own address. Thread 3: four words after
; every cutout, which the host takes before the next (cutouts are 5 ms
; apart at least).
;
; Limits: the decoder answers but does not hand the packets to its host
; (a decoder that acts on them would need a fifth thread); the
; detector's channel windows count only its waiting, not the bytes it
; reads, and it waits for each stop bit without a timeout, so a line
; held low stops it until the line rises.
start:  set y, 16               ; 17 ones before the first packet
        jmp pre
bdone:  jmp !isrf bdd           ; -8: a byte has gone; was it the checksum?
        set y, 13 [3]           ; -7..-4: yes: after the cutout, 14 preamble ones
        set page, 1 [1]         ; -3..-2
        jmp endb                ; -1: the end bit, then the cutout
.page 0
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
.align
endb:   set pins, 1 [14]        ; the packet end bit: 0..14
        set x, 6                ; 15
e1:     jmp x-- e1 [5]          ; 16..57
        set pins, 2 [14]        ; s0..14
        set x, 6                ; s15
e2:     jmp x-- e2 [5]          ; s16..57
        set pins, 1 [15]        ; 0..15: the end bit's last edge, time 0
        nop [12]                ; 16..28
        set pins, 0 [15]        ; 29..44: the cutout, both rails low
        set x, 25               ; 45
cut:    jmp x-- cut [15]        ; 46..461
        set page, 0 [7]         ; 462..469
        jmp pre                 ; 470: the preamble again at 471
