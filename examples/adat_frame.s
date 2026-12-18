; adat_frame: generated from model/firmware.ml by bin/firmware_src.ml.
; Assemble or run it with pe_sim (bin/pe_sim.ml). Names in [brackets]
; are definitions in model/firmware.ml.
;
; ADAT, the Alesis eight-channel digital audio interface (the "lightpipe"
; bit stream, sent over an optical fibre), as its transmitter, on two
; chained threads. A frame carries one sample period: eight channels of
; 24-bit audio and four user bits, 256 bits, NRZI coded (a 1 turns the
; line over, a 0 leaves it). Ten 0s in a row are the sync: nowhere else
; are there more than four, because every four bits of data are preceded
; by a 1. In the order sent, a frame here is a 1; the ten 0s of the
; sync; a 1; the four user bits; then channels 1 to 8, each sample's 24
; bits as six nibbles, most significant first, each nibble after a 1:
; 1 + 10 + 1 + 4 + 48 x 5 = 256. That is the order of Hans Baier's ADAT
; decoder (sigrok pull request 68), which the cocotb test uses, and of
; the published descriptions of the format (ten 0s and a 1 to
; synchronise, a 1 after every four bits); they name the first bit the
; last channel's closing 1 and start the frame at the sync, which is the
; same stream. The user bits go in the order the decoder reads them: the
; first is the most significant bit of the host's nibble.
;
; Standard ADAT is 48 kHz, 12.288 Mbit/s: 3.26 clocks of 40 MHz a bit.
; The chip cannot make that, so it does not: a bit here is 5 ticks
; exactly, and the frame rate is what that gives. At 40 MHz, CLKDIV 1 is
; 8 Mbit/s and 31.25 kHz frames, CLKDIV 2 is 4 Mbit/s and 15.625 kHz,
; CLKDIV 5 is 1.6 Mbit/s and 6.25 kHz. A receiver that locks to 48 kHz
; ADAT will not take these rates; one that follows the stream's own
; rate, or a decoder told the rate, reads them.
;
; [adat_frame] (thread 0) builds the frame's 16 words in the ISR from
; the host's nibbles: the 1s, the sync's 0s, the user bits and the
; sample nibbles, with autopush handing over each word as its 16th bit
; goes in. Five-bit groups do not fit 16-bit words, so in every 80 bits
; three nibbles are split across a word's end, taken from the OSR in two
; parts. X supplies the 1s from its bit 0 and counts the three blocks of
; 80 bits at once: 5, 3 and 1, two decrements a block. A frame takes it
; 175 cycles; the line takes 1280, so it is always ahead, and waits on
; the full FIFO between them.
;
; [adat_line] (thread 1) puts the words on the line: each bit is an OUT
; to X, an exclusive-or into Y (Y's bit 0 is the line's level) and a
; [mov pins], 5 ticks a bit, every bit. It starts by setting the line
; low; the frame's first bit, a 1, raises it. Thread 0 keeps its FIFO
; full, so the line never waits on thread 0; if the host falls behind,
; the line stops where the next word is missing and holds its level,
; which a receiver reads as a lost sync.
;
; Pins: P0 = the line, push-pull (to an optical transmitter's input,
; such as a TOTX177, at its supply voltage). Config: [adat_frame_config]
; on thread 0; [adat_line_config] on thread 1, its CLKDIV setting the
; rate; CHAIN on. Enable the threads before making P0 an output, so that
; it starts low.
;
; Host protocol on thread 0's TX FIFO ([adat_words]): a stream of
; nibbles, four to a word, the first in bits 15-12. Each frame is 49 of
; them: the four user bits, then each channel's sample, channel 1 first,
; most significant nibble first. A frame need not start a word: four
; frames are 49 words. At CLKDIV 1 that is 383,000 words a second, more
; than the host port carries, so the driver plays up to 83 frames from
; the packet buffer; at CLKDIV 5 (6.25 kHz) it is 77,000, and a host
; that pushes them as they go must keep up with that.
frame:  set x, 5                ; X: 5, 3, 1 for the three blocks, bit 0 always 1
        in x, 1                 ; the 1 before the sync
        in null, 10             ; the sync: ten 0s
        in x, 1                 ; its 1
        out y, 4                ; the user bits
        in y, 4                 ; the frame's first word
block:  in x, 1                 ; 0, the 1 before a nibble
        out y, 4
        in y, 4                 ; 1-4
        in x, 1                 ; 5
        out y, 4
        in y, 4                 ; 6-9
        in x, 1                 ; 10
        out y, 4
        in y, 4                 ; 11-14
        in x, 1                 ; 15: a word
        out y, 4
        in y, 4                 ; 16-19
        in x, 1                 ; 20
        out y, 4
        in y, 4                 ; 21-24
        in x, 1                 ; 25
        out y, 4
        in y, 4                 ; 26-29
        in x, 1                 ; 30
        out y, 1
        in y, 1                 ; 31: a word
        out y, 3
        in y, 3                 ; 32-34
        in x, 1                 ; 35
        out y, 4
        in y, 4                 ; 36-39
        in x, 1                 ; 40
        out y, 4
        in y, 4                 ; 41-44
        in x, 1                 ; 45
        out y, 2
        in y, 2                 ; 46-47: a word
        out y, 2
        in y, 2                 ; 48-49
        in x, 1                 ; 50
        out y, 4
        in y, 4                 ; 51-54
        in x, 1                 ; 55
        out y, 4
        in y, 4                 ; 56-59
        in x, 1                 ; 60
        out y, 3
        in y, 3                 ; 61-63: a word
        out y, 1
        in y, 1                 ; 64
        in x, 1                 ; 65
        out y, 4
        in y, 4                 ; 66-69
        in x, 1                 ; 70
        out y, 4
        in y, 4                 ; 71-74
        in x, 1                 ; 75
        out y, 4
        in y, 4                 ; 76-79: a word
        jmp x-- dec             ; X down by two: 3, 1, then 0xFFFF
dec:    jmp x-- block
        jmp frame
