; adb_host: generated from model/firmware.ml by bin/firmware_src.ml.
; Assemble or run it with pe_sim (bin/pe_sim.ml). Names in [brackets]
; are definitions in model/firmware.ml.
;
; Apple Desktop Bus (ADB), the keyboard and mouse bus of the Apple IIGS
; and of Macintoshes until USB took its place, from Apple's ADB
; specification (Guide to the Macintosh Family Hardware, chapter on the
; Apple Desktop Bus): one wire, open collector, pulled up, idle high.
; The chip can be both ends of it at once: the host ([adb_host], thread
; 0, P0) and a keyboard ([adb_keyboard], threads 1 and 2, P1 and P2). On
; a board P0 and P1 are the same wire, or each goes to a bus of its own.
;
; Every exchange is the host's. It holds the line low for an attention
; (800 us), lets it go for a sync (65 us), and sends a command byte and a
; stop bit. The byte is an address (bits 7-4), a command (bits 3-2:
; Talk 11, Listen 10; 0001 Flush, 0000 SendReset) and a register (bits
; 1-0). Each bit is a cell of 100 us that begins with the line low: a 0
; is 65 us low and 35 high, a 1 35 low and 65 high; the stop bit is a 0.
; Then, after a stop-to-start time (Tlt) of 140 to 260 us, a data packet
; may follow: a start bit (a 1), 2 to 8 bytes, most significant bit
; first, and a stop bit. After a Talk the device addressed sends it, or
; nothing if it has nothing new; after a Listen the host does. The host
; keeps its timing to 3%, a device to 30%.
;
; A tick is 5 us (CLKDIV 200 at 40 MHz, 50 at 10 MHz, 5 at 1 MHz), and
; every time above is a whole number of ticks: the attention is 160, the
; sync 13, a cell 20, a 1's low 7 and a 0's 13. Both programs send a bit
; the same way: each cell is timed from its first edge, its two halves
; set by the bit in X, and the next bit is taken in its high half, so
; every path through a cell is 20 ticks. Both read a bit the same way:
; from its fall, seen up to a tick late, they look at the line 9 ticks
; later, 45 to 50 us into the cell, when a 1 (35 us low) has ended and a
; 0 (65 us) has not.
;
; Neither takes part in a service request (a device holding the stop bit
; low for 300 us to ask to be polled), and the keyboard keeps the address
; it was built for: it does not answer Talk register 3 or move on Listen
; register 3, so a Macintosh would not find it at start-up as it is.
;
; The host, [adb_host]. Pins: P0 = the bus, open-drain. Config:
; [adb_host_config]: set_base 0; in_base 0; threshold 8; out and in most
; significant bit first; autopull and autopush; timeout 60 ticks (300 us)
; to [adb_host_tmo].
;
; Host protocol, every byte in bits 15-8 of its word ([adb_host_words]):
;   TX : the command byte; a control byte, 0x80 for a Talk (whose reply
;        is read), the Listen data's bit count (8 a byte, 16 to 64) for
;        a Listen, 0 otherwise; then a Listen's data bytes. The words are
;        taken as the bits go, so the next must be there in time (a byte
;        lasts 800 us); a late one stretches a bit.
;   RX : after a Talk, the reply's bytes, one a word, and then the end
;        word, 0xFFFF less the number of bit cells read after the
;        command: 0xFFFF if nothing answered within 300 us of the stop
;        bit, 0xFFFD - 8n for a reply of n bytes (its start bit and stop
;        bit counted). A reply has ended when the line has been high
;        300 us.
; After an exchange with no reply the host leaves the bus idle 300 us
; before the next attention, as it does after a reply.
cmd:    mov isr, null           ; (after a Listen it holds 1)
        out x, 1                ; the command's first bit; waits for a command
        set pins, 0 [8]         ; 0..8: the attention, 800 us low
        set y, 14               ; 9
att:    jmp y-- att [9]         ; 10..159
        set pins, 1 [10]        ; 160..170: the sync, 65 us high
        set y, 7 [1]            ; 171..172: seven bits after this one
bit:    set pins, 0 [5]         ; 0..5: every cell begins low
        jmp !x zero             ; 6
        set pins, 1 [5]         ; 7..12: a 1, 35 us low
        jmp more                ; 13
zero:   nop [5]                 ; 7..12
        set pins, 1             ; 13: a 0, 65 us low
more:   jmp !y done             ; 14: was that the last bit?
        out x, 1 [2]            ; 15..17: no: the next
        jmp y-- bit [1]         ; 18..19
done:   nop [4]                 ; 15..19
        set pins, 0 [12]        ; 0..12: the stop bit, a 0
        set pins, 1             ; 13: the line up at 14
        mov x, isr              ; 14: 1 if that ended a Listen's data
        jmp !x ctrl             ; 15
idle:   set y, 29               ; the bus idle 300 us before the next command
il:     jmp y-- il [1]
        jmp cmd
ctrl:   out x, 1                ; 16: the control byte: 1 for a Talk
        jmp !x lsn              ; 17
        out null, 7             ; 18: the rest of it
        set y, 0                ; 19: Y counts the reply's cells down from 0
        wait 0 pin 0 timeout    ; the reply's start bit, within 300 us
        jmp y-- rs
rs:     wait 1 pin 0 timeout
rb:     wait 0 pin 0 timeout    ; each bit's fall; none in 300 us: the end
        jmp y-- rd [7]
rd:     in pins, 1              ; 45 to 50 us after it: high for a 1
        wait 1 pin 0 timeout
        jmp rb
lsn:    out y, 7                ; 18: a Listen's data bits, 8 a byte; 0: none
        jmp !y idle             ; 19
        set x, 1                ; 20: the start bit, a 1
        mov isr, x              ; 21: after the data, the next command
        nop [15]                ; 22..37
        jmp bit [14]            ; 38..52: it falls 200 us after the stop bit
tmo:    jmp y-- fin             ; the timeout vector: Y = 0xFFFF less the cells
fin:    in y, 16                ; pushed at once, after the reply's bytes
        jmp cmd
