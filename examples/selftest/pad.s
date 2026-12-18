; Make a rising register edge, then hold the pin released throughout.
; Relative to the first released cycle, sample cycles 126 through 141.
        set pins, 0
        set pins, 1 [15]
        set x, 12
rest:   jmp x-- rest [7]
        nop [5]
        in pins, 1
        in pins, 1
        in pins, 1
        in pins, 1
        in pins, 1
        in pins, 1
        in pins, 1
        in pins, 1
        in pins, 1
        in pins, 1
        in pins, 1
        in pins, 1
        in pins, 1
        in pins, 1
        in pins, 1
        in pins, 1
done:   jmp done
