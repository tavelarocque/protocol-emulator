; tm1637_ctl: generated from model/firmware.ml by bin/firmware_src.ml.
; Assemble or run it with pe_sim (bin/pe_sim.ml). Names in [brackets]
; are definitions in model/firmware.ml.
;
; The controller: see [tm1637_bus]. Y counts bits; X takes the STOP flag.
        .side_set 1
idle:   pull            side 1          ; a transaction's first byte; CLK high, DIO let go
        set y, 7        side 1
        set pins, 0     side 1 [3]      ; START: DIO falls while CLK is high
        jmp bits        side 0          ; 0: CLK falls
next:   pull            side 0          ; 0: CLK falls; the next byte (CLK low until it comes)
bits:   out pins, 1     side 0 [2]      ; 1..3: the bit, least significant first; a 1 lets DIO go
        nop             side 1 [1]      ; 4..5: CLK rises: the TM1637 takes the bit
        in pins, 1      side 1 [1]      ; 6..7: DIO as it is: the bit, or the TM1637's
        jmp y-- bits    side 0          ; 0: CLK falls
        set pins, 1     side 0          ; 1: DIO let go: the TM1637 holds it low, its ACK
        set y, 7        side 0 [1]      ; 2..3
        in pins, 1      side 1          ; 4: CLK rises: the ACK, 0 if DIO is held
        push            side 1          ; 5: what DIO carried, and the ACK, to the host
        out x, 1        side 1          ; 6: X = STOP after this byte
        jmp !x next     side 1          ; 7
        nop             side 0          ; 0: CLK falls; the TM1637 lets DIO go
        set pins, 0     side 0 [2]      ; 1..3: DIO low
        nop             side 1 [3]      ; 4..7: CLK high
        set pins, 1     side 1 [7]      ; STOP: DIO rises while CLK is high
        jmp idle        side 1
