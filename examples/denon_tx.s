; denon_tx: generated from model/firmware.ml by bin/firmware_src.ml.
; Assemble or run it with pe_sim (bin/pe_sim.ml). Names in [brackets]
; are definitions in model/firmware.ml.
;
; Denon and Sharp infrared transmitter (one format, the two makers'
; remotes differing in two bits), the carrier included, so the pin drives
; an IR LED. The program makes both frames of a key press from one word:
; every bit, the stop bits, the second frame with the command and extra
; bits inverted, and the silences.
;
; The format, as DecodeIR gives it: Denon
; {38k,264}<1,-3|1,-7>(D:5,F:8,0:2,1,-165,D:5,~F:8,3:2,1,-165)+ and Sharp
; the same with 1:2 and 2:2 for the extra bits. A unit is 264 us, 10
; periods of the 38 kHz carrier. A frame is 15 bits, least significant
; first, each a unit lit and three dark for a 0 or seven for a 1: the
; address (5 bits), the command (8) and two extra bits (Denon 0, Sharp 1,
; with the expansion bit first: the second, Sharp's check bit, is 0 in
; the first frame and 1 in the second); then a unit lit (the stop bit)
; and 165 units (43.6 ms) dark. Then the same again with the command and
; the extra bits inverted, the address as it was. A frame takes 16 to
; 32 ms by its bits, so the second starts 60 to 75 ms after the first.
; Either frame alone carries the key; a receiver checks one against the
; other. A remote held down sends both again.
;
; Timing: a tick is half a carrier period, a unit 20 ticks, and every
; burst and silence is a whole number of units, exact in carrier periods.
; The second frame is made on the chip: the word with bits 15:5
; exclusive-ored (0xFFE0, from [not] of 31), kept in the ISR while the
; first is sent; bit 15 is never sent. Which frame has ended is the
; ISR's count: 0 after [mov isr] as a press starts, 16 after [in null,
; 16] as the second frame starts.
;
; Pins: P0 = the LED, push-pull, high = lit (side-set). Config:
; [denon_tx_config]: sideset_base 0, sideset_count 1; threshold 15 (a
; frame's bits); shifts least significant bit first; CLKDIV makes a tick
; half a carrier period: 132 for 37.88 kHz at 10 MHz (a unit then exactly
; 264 us), 33 at 2.5 MHz, 526 at 40 MHz (38.02 kHz).
;
; Host protocol, one TX word a key press ([denon_tx_words]): the address
; in bits 4:0, the command in bits 12:5, the extra bits in 14:13 (0 for
; Denon, 1 for Sharp). It is taken as the first frame starts.
        .side_set 1
next:   pull                side 0        ; a key press: address, command, extra bits
        mov x, osr          side 0
        set y, 31           side 0
        not y               side 0        ; 0xFFE0
        xor x, y            side 0        ; the second frame: command and extra bits inverted
        mov isr, x          side 0        ; kept; the ISR's count 0: the first frame
bit:    out x, 1            side 1        ; a bit: a unit lit, t1
        set y, 7            side 0        ; t2
bm:     nop                 side 1        ; t3..t18
        jmp y-- bm          side 0
        nop                 side 1        ; t19
        jmp !x zero         side 0        ; t20
        set y, 18           side 0 [3]    ; a 1: four units more dark, s1..s4
one:    jmp y-- one         side 0 [3]    ; s5..s80
zero:   set y, 27           side 0 [1]    ; three units dark: t1, t2
zl:     jmp y-- zl          side 0 [1]    ; t3..t58
        nop                 side 0        ; t59
        jmp !osre bit       side 0        ; t60: bits left?
        set y, 7            side 1        ; the stop bit, a unit lit: t1
        nop                 side 0        ; t2
sm:     nop                 side 1        ; t3..t18
        jmp y-- sm          side 0
        nop                 side 1        ; t19
        set y, 18           side 0        ; t20
lo:     set x, 20           side 0 [3]    ; then 165 units dark, 3300 ticks to
li:     jmp x-- li          side 0 [7]    ;   the next frame's first bit:
        jmp y-- lo          side 0        ;   19 x 173 here, and 13 below
        jmp !isrf again     side 0 [5]    ; the first frame?
        jmp next            side 0        ; no: the next key press
again:  mov osr, isr        side 0        ; yes: the second frame
        in null, 16         side 0 [4]    ; the ISR full: the second frame
        jmp bit             side 0
