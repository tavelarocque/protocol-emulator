; Shift one word bit by bit. IN and OUT run in opposite directions.
; The first RX word is the bit reversal, the next two are CRC-32.
; A second TX word refills the OSR on the last bit of the first.
        set pins, 0
        set y, 15
bit:    out x, 1
        in x, 1
        jmp y-- bit
        mov x, crc
        in x, 16
        mov y, crc
        in y, 16
        xor x, y
        out y, 16
        and x, y
        set y, 17
        or x, y
        not x
        in x, 16
        set pins, 1
done:   jmp done
