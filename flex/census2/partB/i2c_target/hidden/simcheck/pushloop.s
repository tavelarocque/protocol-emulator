; not I2C firmware: checks only that the simulator drains the RX FIFO
loop:   set x, 5
        in x, 8
        push
        jmp loop
