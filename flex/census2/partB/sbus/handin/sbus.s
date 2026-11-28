; SBUS transmitter, thread 0, P0 push-pull, inverted 100 kbit/s 8E2 line.
; Config: clkdiv=4 (one tick = 4 cycles = 400 ns, one bit = 25 ticks),
; threshold=11 with autopull (channel words are 11 bits, the OSR streams
; them back to back), crc_poly=1, crc_init=0 (the CRC register is a
; one-bit XOR of every OUT bit, i.e. the running parity of a byte).
; Registers: X bit value / delay counts, Y byte counter, ISR shift count
; is the bit counter (3 + 8 = threshold 11), CRC is the parity.
; Comments give the tick of each pin write relative to the frame's rise
; (E0), a byte's start bit (S) or the footer's start bit (F).

        set pins, 0              ; tick 0: line low (idle) at cycle 1
frame:
        pull                     ; word 1 of the frame; stalls (line low) when the host is done
        set y, 7
        in y, 5                  ; ISR = 7 << 11 = 14336
        mov x, isr
gap:    jmp x-- gap              ; 14337 ticks of idle line
; header 0x0F: high 1 bit, low 4, high 5, low 2
        set pins, 1 [15]         ; E0      start bit (rise, time zero)
        mov crc, null [8]        ;         parity accumulator to 0
        set pins, 0 [15]         ; E0+25   data bits 0..3 = 1
        set x, 4 [3]
h1:     jmp x-- h1 [15]          ; 5 x 16
        set pins, 1 [15]         ; E0+125  data bits 4..7 = 0, parity 0
        set x, 5 [12]
h2:     jmp x-- h2 [15]          ; 6 x 16
        set pins, 0 [15]         ; E0+250  stop bits
        set y, 22 [15]           ; 23 bytes from the FIFO: channels + flags
        mov isr, null [8]
        in null, 3 [8]           ; bit counter: 3, full at 11
; bytes 1..23, each 300 ticks
byte:   set pins, 1 [15]         ; S       start bit
        nop [6]
bit:    out x, 1                 ; S+25k-2 next data bit (autopull refills at 11)
        jmp !x b0
        set pins, 0 [14]         ; S+25k   bit 1: low
        jmp tail
b0:     set pins, 1 [15]         ; S+25k   bit 0: high
tail:   in null, 1 [3]
        jmp !isrf bit [2]
        mov x, crc               ; S+223   parity of the 8 data bits
        jmp !x p0
        set pins, 0 [14]         ; S+225   parity 1: low
        jmp ptail
p0:     set pins, 1 [15]         ; S+225   parity 0: high
ptail:  mov crc, null [8]        ;         restart the parity
        set pins, 0 [15]         ; S+250   stop bits
        mov isr, null [15]
        in null, 3 [8]
        jmp y-- byte [8]         ; S+300 is the next byte (or the footer)
; footer 0x00: high 10 bits, low 2
        set pins, 1 [15]         ; F       start, 8 zero bits, parity 0
        set x, 13 [9]
f1:     jmp x-- f1 [15]          ; 14 x 16
        set pins, 0              ; F+250   stop bits, then idle
        jmp frame
