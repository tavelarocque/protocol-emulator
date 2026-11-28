; LFAST (5 Mbit/s, low-speed mode) sender of SIPI frames on P0, thread 0.
; Core clock 50 MHz, clkdiv 1: one bit = 10 cycles, timed with delay fields.
; Config (run_args.txt): out_msb_first=1, threshold=16, crc_poly=0x8408
; (0x1021 written low power first), crc_init=0xFFFF, start=cb,
; timeout_vector=main (0), timeout=300.
;
; Frame: sync 0xA84B, LFAST header, SIPI header H, K data words, CRC, sleep 0.
; Cycle offsets in the comments are the cycle an instruction executes,
; counted from the frame's first "set pins, 1" (its pin change shows one
; cycle later, the same for every pin write, so spacing is what counts).

; ---------- prep (untimed, during the idle gap) ----------
main:   pull                    ; OSR = command word w
        out null, 6             ; drop bits 15..10 (zero)
        out y, 2                ; Y = channel
        out x, 8                ; X = tag:cmd, already the SIPI header's top byte
        in null, 1              ; build H in the ISR, low bit first (right shift)
        in y, 2                 ; bits 2..1: channel
        in null, 5              ; bits 7..3: zero
        in x, 8                 ; bits 15..8: tag, cmd.  ISR = H
        mov osr, x              ; classify the command from its bits
        out null, 11            ; drop 8 zero bits and the 3 tag bits
        out y, 1                ; c4
        jmp !y lo
        out null, 1             ; c3 (0 for 0x12 and 0x17)
        out y, 1                ; c2
        jmp !y none             ; 0x12
        set x, 16               ; 0x17 stream: 16 words, LFAST hdr 0xE8
        set y, 29               ; 11101 = top 5 bits of 0xE8
        jmp go
lo:     out y, 1                ; c3
        jmp !y lo2
none:   set x, 0                ; 0x0C, 0x12: no words, LFAST hdr 0x28
        set y, 5                ; 00101
        jmp go
lo2:    out y, 1                ; c2
        jmp !y read
        set x, 4                ; write: 4 words, LFAST hdr 0x68
        set y, 13               ; 01101
        jmp go
read:   set x, 2                ; read: 2 words, LFAST hdr 0x48
        set y, 9                ; 01001

; ---------- sync 1010 1000 0100 1011 (timed) ----------
go:     set pins, 1 [9]         ;   0  bit 0
        set pins, 0 [9]         ;  10  bit 1
        set pins, 1 [9]         ;  20  bit 2
        set pins, 0 [9]         ;  30  bit 3
        set pins, 1 [9]         ;  40  bit 4
        set pins, 0 [15]        ;  50  bits 5..8
        mov osr, y [15]         ;  66  LFAST header's top 5 bits ...
        out null, 11 [7]        ;  82  ... moved to the top of the OSR
        set pins, 1 [9]         ;  90  bit 9
        set pins, 0 [15]        ; 100  bits 10..11
        nop [3]                 ; 116
        set pins, 1 [9]         ; 120  bit 12
        set pins, 0 [9]         ; 130  bit 13
        set pins, 1 [15]        ; 140  bits 14..15
        set y, 6 [3]            ; 156

; ---------- LFAST header, 8 bits (sss01 then 000 shifted in) ----------
lb:     out pins, 1 [4]         ; 160 + 10k, k = 0..6
        jmp y-- lb [4]
        out pins, 1 [5]         ; 230  bit 7 of the header
        mov crc, null           ; 236  CRC restarts from 0xFFFF
        mov osr, isr            ; 237  OSR = SIPI header
        jmp wy                  ; 238

; ---------- SIPI header and data words, 16 bits each ----------
word:   pull                    ; 398 + 160n
wy:     set y, 14               ; 239, 399 + 160n
bit:    out pins, 1 [4]         ; 240 + 10k
        jmp y-- bit [4]
        out pins, 1 [4]         ; 390 + 160n  bit 15 of the word
        jmp x-- word [2]        ; 395 + 160n

; ---------- CRC, 16 bits, then the sleep bit ----------
        mov isr, crc            ; 398 + 160K  bit 0 = first bit to send
        set y, 16               ; 399 + 160K  17 bits: CRC, then a 0 (sleep)
cb:     mov pins, isr [4]       ; 400 + 160K + 10j
        in null, 1              ; ISR >> 1, zero in at the top
        jmp y-- cb [3]
; after the sleep bit (0) the line stays low; wait out the gap
        wait 1 pin 0 timeout    ; P0 is low: stalls 300 cycles, then main
