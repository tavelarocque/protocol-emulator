; spi_mode1: generated from model/firmware.ml by bin/firmware_src.ml.
; Assemble or run it with pe_sim (bin/pe_sim.ml). Names in [brackets]
; are definitions in model/firmware.ml.
;
; SPI controller, mode 1 (CPOL=0, CPHA=1), configurable half-period.
;
; Same pins, configuration and host word format as [spi_controller]:
; P0 SCK (set_base 0, set_count 1; idles low), P1 MOSI, P2 MISO
; (in_base 2), P3 CS_N (out_base 1, out_count 3; active low). Leading
; edge (SCK rising) drives MOSI and lets the slave shift MISO out;
; trailing edge (SCK falling) samples both. With H >= 3, MISO is
; settled past the two-flop input synchroniser before IN runs.
        set pins, 0         ; SCK idles low in mode 1 (pins reset high)
        pull                ; OSR <- H
        mov y, osr          ; Y = H for every delay below
idle:   set x, 4
        mov pins, x         ; CS_N high, MOSI low: deselected
        pull                ; first byte of a transfer
        mov pins, null      ; CS_N low: select
        mov x, y
c0:     jmp x-- c0
bit:    set pins, 1         ; SCK rises: leading edge, slave shifts MISO out
        out pins, 1         ; MOSI = next bit
        mov x, y
c1:     jmp x-- c1
        in pins, 1          ; MISO settled before trailing edge
        set pins, 0         ; SCK falls: trailing edge, slave samples MOSI
        mov x, y
c2:     jmp x-- c2
        jmp !osre bit       ; 8 bits
        push                ; byte received
        out x, 1            ; X = deselect flag (word bit 8)
        jmp !x next
        mov x, y
c3:     jmp x-- c3
        jmp idle
next:   pull                ; next byte; SCK held low until it arrives
        jmp bit
