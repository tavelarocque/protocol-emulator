; iebus_slave: generated from model/firmware.ml by bin/firmware_src.ml.
; Assemble or run it with pe_sim (bin/pe_sim.ml). Names in [brackets]
; are definitions in model/firmware.ml.
;
; IEBus mode 2, a slave unit's side, on thread 1 beside [iebus_master]
; (see there for the bus and its bits), on a pin of its own wired to the
; same bus. It answers to one slave address, the host's, in frames to one
; unit (a broadcast it leaves alone). It reads every bit 27 us after the
; edge that starts it, as an IEBus receiver does; a line driven for more
; than 100 us is a start bit, wherever it comes, and the [wait 1 pin 1
; timeout] that finds one goes to [sstart]. It checks each field's even
; parity on the CRC register, which follows the bits IN takes, and its
; ACK holds the line from just after the master's edge to 32 us: for the
; slave address if the frame is to this unit and the master address and
; slave address have the right parity, and for the control field, the
; message length and each data byte if their parity is right. Without an
; ACK the master stops, and the slave goes back to waiting for a start
; bit; otherwise it takes data bytes until the next start bit.
;
; The times in the comments, e+n, are n us after the edge that starts
; the bit, as at 1 MHz, where the input synchroniser shows an edge 2 us
; late; at 10 or 40 MHz it is less than a tick late.
;
; X holds the unit's address. The ISR takes the bits; it is full at 12,
; and a shorter field is padded with zeros to that. The OSR is where a
; field waits for its ACK, and while the slave address is read it holds
; the master address; while the master address is read it is empty.
;
; Pins: P1 = the bus, open-drain, read on P1. Config:
; [iebus_slave_config]: set_base 1, set_count 1, in_base 1; threshold 12;
; in most significant bit first; crc_poly 1, crc_init 0, crc_in;
; timeout_vector [iebus_slave_start], timeout 100; CLKDIV as thread 0's.
;
; Host protocol: TX: the unit's address, once. RX, for each frame it
; acknowledges, a word for each field it acknowledged: 0x1000 with the
; master address in bits 11-0, then the control field, the message length
; and each data byte. A frame stopped at a NAK gives fewer. The host
; driver records them in the packet buffer, so that the host can read
; them later.
        pull                    ; this unit's address
        mov x, osr
look:   wait 0 pin 1            ; a bit, or a start bit
        wait 1 pin 1 timeout    ; let go within 100 us: a bit; still held: a start bit, to [sstart]
        jmp look
sstart: wait 1 pin 1            ; the end of the start bit
        mov isr, null
        wait 0 pin 1            ; e+2: the broadcast bit
        out null, 16 [15]       ; e+3..e+18: the OSR empty: the master address comes first
        nop [7]                 ; e+19..e+26
        in pins, 1              ; e+27: every bit is read 27 us in
        wait 1 pin 1 timeout
        mov y, isr
        jmp !y look             ; a broadcast: not taken here
        jmp addr
apar:   wait 0 pin 1            ; an address's parity bit
        mov y, isr [15]         ; the address
        nop [7]
        in pins, 1
        wait 1 pin 1 timeout
        jmp !osre sa            ; the OSR holds the master address: this was the slave address
        mov osr, y              ; the master address, kept; the OSR is no longer empty
        mov y, crc              ; 0 if the parity is right
        jmp y-- look
addr:   mov isr, null           ; an address: 12 bits
        mov crc, null
abit:   wait 0 pin 1
        nop [15]
        nop [7]
        in pins, 1
        wait 1 pin 1 timeout    ; let go by 32 us
        jmp !isrf abit
        jmp apar
sa:     wait 0 pin 1            ; e+2: the ACK bit
        jmp x!=y look           ; e+3: another unit's frame
        mov y, crc
        jmp y-- look            ; e+5: a parity error: no ACK
        set pins, 0             ; e+6: ACK: the line held
        set y, 1
        in y, 4
        mov y, osr
        in y, 12                ; 0x1000 and the master address
        push [15]               ; e+11..e+26
        nop [4]                 ; e+27..e+31
        set pins, 1             ; e+32: let go
        mov isr, null           ; the control field: 4 bits, after 8 of padding
        in null, 4
        jmp pad
field:  mov isr, null           ; the message length, then each data byte: 8 bits after 4
pad:    in null, 4
        mov crc, null
fbit:   wait 0 pin 1
        nop [15]
        nop [7]
        in pins, 1
        wait 1 pin 1 timeout
        jmp !isrf fbit
        wait 0 pin 1            ; its parity bit
        mov osr, isr [15]       ; the field
        nop [7]
        in pins, 1
        wait 1 pin 1 timeout
        wait 0 pin 1            ; e+2: the ACK bit
        mov y, crc
        jmp y-- look            ; e+4: a parity error: no ACK
        set pins, 0             ; e+5: ACK
        mov y, osr
        in y, 16
        push [15]               ; e+8..e+23
        nop [7]                 ; e+24..e+31
        set pins, 1             ; e+32
        jmp field
