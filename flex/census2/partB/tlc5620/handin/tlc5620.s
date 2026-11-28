; TLC5620 quad 8-bit DAC driver, thread 0.
; P0 CLK (side-set), P1 DATA (out pins), P2 LOAD and P3 LDAC (set pins).
; Host word: bit 11 = pulse LDAC after this write, bits 10..0 = the 11-bit
; command (A1 A0 RNG D7..D0), sent MSB first; bits 15..12 are 0.
        .side_set 1
        set pins, 3      side 0 [3]    ; CLK low at start-up, LOAD/LDAC high
top:    pull             side 0        ; next word (stalls with CLK low when none)
        out null, 4      side 0        ; drop bits 15..12
        out y, 1         side 0        ; bit 11: update flag
        set x, 10        side 0        ; 11 bits
bit:    out pins, 1      side 1 [4]    ; DATA = next bit, CLK rises
        jmp x-- bit      side 0 [4]    ; CLK falls (DAC shifts DATA in)
        set pins, 2      side 0 [2]    ; LOAD low for 3 cycles
        set pins, 3      side 0        ; LOAD high
        jmp !y top       side 0        ; no update asked
        set pins, 1      side 0 [2]    ; LDAC low for 3 cycles
        set pins, 3      side 0        ; LDAC high
        jmp top          side 0
