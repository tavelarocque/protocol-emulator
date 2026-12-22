; spi_mode2: generated from model/firmware.ml by bin/firmware_src.ml.
; Assemble or run it with pe_sim (bin/pe_sim.ml). Names in [brackets]
; are definitions in model/firmware.ml.
;
; SPI controller, mode 2 (CPOL=1, CPHA=0), configurable half-period.
;
; Same pins, configuration and host word format as [spi_controller],
; with SCK idling high: mode 0 with the clock inverted. MOSI holds each
; bit before the leading edge (SCK falling), which samples both; the
; trailing edge (SCK rising) lets the slave shift its next bit out. A bit
; takes 2H + 9 cycles, SCK low for H + 4 of them. IN runs just after SCK
; falls and, through the input synchroniser, sees MISO as it stood just
; before, so the slave has the whole high phase to put its bit out.
; examples/spi_mode2/check.py judges it.
        set pins, 1         ; SCK idles high in mode 2
        pull                ; OSR <- H
        mov y, osr          ; Y = H for every delay below
idle:   set x, 4
        mov pins, x         ; CS_N high, MOSI low: deselected
        pull                ; first byte of a transfer
        mov pins, null      ; CS_N low: select (SCK stays high)
        mov x, y
c0:     jmp x-- c0
bit:    out pins, 1         ; MOSI = next bit, while SCK is high
        mov x, y
c1:     jmp x-- c1
        set pins, 0         ; SCK falls: leading edge, both sides sample
        in pins, 1          ; MISO
        mov x, y
c2:     jmp x-- c2
        set pins, 1         ; SCK rises: the slave shifts its next bit out
        jmp !osre bit       ; 8 bits
        push                ; byte received
        out x, 1            ; X = deselect flag (word bit 8)
        jmp !x next
        mov x, y
c3:     jmp x-- c3
        jmp idle
next:   pull                ; next byte; SCK held high until it arrives
        jmp bit
