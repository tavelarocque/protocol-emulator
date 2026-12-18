; rvswd_dm_reply: generated from model/firmware.ml by bin/firmware_src.ml.
; Assemble or run it with pe_sim (bin/pe_sim.ml). Names in [brackets]
; are definitions in model/firmware.ml.
;
; The debug module's answers: see [rvswd_probe]. The parity it checks is
; that of the address and the parity bit, the op left out: a read's op is
; 0, so that is the header's parity, and a write's is 1, so a write with
; its parity right fails the check too, and one test turns away both.
; X keeps the address read, then each bit sent; Y counts. Between frames
; the OSR is empty or holds the address of the next reply, which autopull
; brought in when the last one's value had gone.
hunt:   wait 1 pin 3            ; SWDIO high
        wait 0 pin 3            ; SWDIO falls...
        wait 1 pin 2 timeout    ; ...while SWCLK (P2) is high: START
        mov crc, null
        mov isr, null
        set y, 6
adr:    wait 0 pin 2            ; the address: 7 clocks
        wait 1 pin 2
        in pins, 1
        jmp y-- adr
        mov x, isr              ; X: the address
        wait 0 pin 2
        wait 1 pin 2            ; bit 7, the op, left out:
        wait 0 pin 2
        wait 1 pin 2            ; bit 8, the parity bit
        in pins, 1
        mov y, crc              ; 0 for a read with its parity right
        jmp !y good
        jmp hunt                ; a write, or the parity wrong: left alone
good:   jmp !osre have          ; a reply's address already in the OSR
        mov osr, null           ; if not, the OSR full of nothing,
        out null, 16            ; emptied: autopull takes a word if there is one
        jmp !osre have
        jmp hunt                ; no reply: SWDIO left alone
have:   mov y, osr              ; the reply's address
        jmp x!=y wrong
        out null, 16            ; its bits 31-16 (autopull)
        set y, 4
gap:    wait 0 pin 2            ; bits 9-13
        wait 1 pin 2
        jmp y-- gap
        mov crc, null
        set y, 31
bit:    wait 0 pin 2            ; SWCLK falls:
        out x, 1                ; the next bit (autopull: bits 15-0 after 16)
        mov pins, x             ; on SWDIO
        in x, 1                 ; and into the parity
        wait 1 pin 2            ; read as SWCLK rises
        jmp y-- bit
        mov y, crc              ; the parity of the 32 bits
        wait 0 pin 2
        mov pins, y             ; bit 46: the parity bit
        wait 1 pin 2
        wait 0 pin 2
        set pins, 1             ; bit 47: SWDIO let go
        jmp hunt
wrong:  out null, 16            ; a reply for another address: dropped,
        out null, 16            ; with its value
        out null, 16
        jmp hunt
