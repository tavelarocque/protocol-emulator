; morse_tx: generated from model/firmware.ml by bin/firmware_src.ml.
; Assemble or run it with pe_sim (bin/pe_sim.ml). Names in [brackets]
; are definitions in model/firmware.ml.
;
; Morse code keyed by the chip: the host gives each letter's dots and
; dashes, and the chip times them: a dot one unit of key down, a dash
; three, one unit up between them, three between letters and seven
; between words.
;
; Pins: P0 = the key, push-pull, high = down. Config: [morse_tx_config]:
; set_base 0; threshold 16; out most significant bit first; CLKDIV is a
; unit over 10 ticks: 60,000 for 60 ms (20 words a minute) at 10 MHz.
;
; Host protocol: one TX word a letter ([morse_tx_words]): the number of
; marks less one in bits 15:13, the marks from bit 12 down, 1 for a dash,
; and bit 0 set on a word's last letter. The key stays up while the host
; has no more.
start:  set pins, 0             ; the key is up
        jmp tail
el:     set pins, 1 [8]         ; key down: t0..t8
        jmp !x dot              ; t9: a dot, or
        nop [15]                ; a dash: t10..t25
        nop [3]                 ; t26..t29
dot:    set pins, 0 [7]         ; key up: t0..t7
        out x, 1                ; t8: the next element
        jmp y-- el              ; t9
        mov x, osr              ; t10: the letter is over; the word too?
        jmp !x lgap             ; t11
        set x, 25               ; t12..t64: a word's gap, 7 units
ww:     jmp x-- ww [1]
        jmp tail                ; t65
lgap:   nop [13]                ; t12..t25: a letter's gap, 3 units
tail:   pull                    ; t26: the next letter
        out y, 3                ; t27: its elements, less one
        out x, 1                ; t28: the first
        jmp el                  ; t29
