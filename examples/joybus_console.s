; joybus_console: generated from model/firmware.ml by bin/firmware_src.ml.
; Assemble or run it with pe_sim (bin/pe_sim.ml). Names in [brackets]
; are definitions in model/firmware.ml.
;
; Joybus, the serial bus between a Nintendo 64 or GameCube console and its
; controllers: both ends, one on each of two threads, on one wire. The
; wire is open-drain with a pull-up, and a bit is a cell of 4 us that
; starts with the line pulled low: a 0 is 3 us low then 1 us high, a 1 is
; 1 us low then 3 us high, most significant bit first. Every message ends
; with a stop bit: the console's is 1 us low, the controller's 2 us. The
; console sends a command (0x00 identify, 0x01 the N64's buttons, 0x40
; 0x03 0x00 the GameCube's poll, 0x41 the GameCube's origin, 0xFF reset)
; and the controller answers within a few microseconds; nothing else ever
; drives the line. A tick is 0.25 us: CLKDIV 10 at 40 MHz, 2 at 8 MHz.
;
; [joybus_console] (thread 0, P0) sends any command of 1 to 4 bytes and
; reads an answer of 1 to 16 bytes. It reads each bit 1.75 us after it
; sees the line fall, and gives up when the line does not fall within 50 us (its
; [timeout]): before the answer, or in the middle of it.
;
; [joybus_controller] (thread 1, P1) is a wired GameCube controller. It
; reads a command's first byte 2 us into each bit, which takes a console's
; 4 us bits and a GameCube's 5 us ones alike, and answers as a controller
; does, knowing each command's length: 0x00 (identify) and 0xFF (reset)
; with its identity, 0x09 0x00 0x03 (a standard wired controller), made on
; the chip; 0x41 (origin) with the 8 bytes of the next state the host gave
; it and two bytes of 0; and 0x40 (poll), after counting the edges of its
; two more bytes and the stop bit, with the 8 bytes of the next state
; (buttons, the two sticks, the two triggers). It does not answer anything
; else, and waits for the line to be quiet. Each answer starts 22 ticks
; (5.5 us) after it sees the fall of the console's stop bit, whatever the
; command: about 5 us after the stop bit ends. X holds 0x40, built in the ISR,
; to tell the commands apart: the exclusive or with it is 0 for a poll,
; and 1 for origin; the byte inverted and shifted up a byte is 0 only for
; 0xFF. The first word of the next state is pulled while the line is idle,
; so a controller the host has not given a state is deaf, never late; an
; identity answer puts that word aside in X and gives it back. The
; identity is sent from page 1. Any wait that lasts 6 us ([timeout]) ends
; at [idle].
;
; Every bit is timed from its falling edge, each path the same length;
; the thread lets the line go at the end of each message and waits a
; microsecond before it listens, for the synchroniser to see it high.
;
; Pins: P0 = the console's end, P1 = the controller's, both open-drain;
; on a board they are wired together to the one line, with a pull-up
; (1 kohm to 3.3 V on a GameCube). Config: [joybus_console_config] and
; [joybus_controller_config].
;
; Host protocol, console (thread 0):
;   TX : a header, then the command, two bytes a word, first byte in
;        bits 15-8 ([joybus_console_words]). The header is the command's
;        bits less one in bits 15-11, the answer's bits less one in bits
;        10-4, and in bits 3-0 the zeros that fill the answer's last word.
;   RX : the answer in whole words, two bytes a word, first byte in bits
;        15-8, then a status word: 0 if every bit came, 1 if the
;        controller stopped (or never began), with 0 for every bit after
;        the last one read. Answers over 8 bytes need the host to read
;        while they arrive: the RX FIFO holds four words.
; Host protocol, controller (thread 1):
;   TX : each state as four words, two bytes a word
;        ([joybus_controller_words]). A state is taken by one poll or
;        origin command, so the host keeps the next one queued; the first
;        word is taken when the last answer is done, the rest during the
;        answer that sends them.
next:   pull                    ; the header
        out y, 5                ; the command's bits, less one
        out x, 7                ; the answer's bits, less one,
        mov isr, x              ; kept in the ISR while the command goes out
        out x, 4                ; X: the zeros that fill the answer's last word
        pull                    ; the command's first 16 bits
cbit:   set pins, 0             ; 0: a bit begins: the line pulled low
        jmp !osre cb [1]        ; 1..2
        pull                    ; 3: the command's next 16 bits
cout:   out pins, 1 [7]         ; 4..11: a 1 lets the line go, a 0 holds it
        set pins, 1             ; 12: let go for the bit's last microsecond
        jmp y-- cbit [2]        ; 13..15
        set pins, 0             ; 16: the stop bit, 1 us low
        mov y, isr              ; 17: the answer's bits, less one
        mov isr, null [1]       ; 18..19
        set pins, 1 [3]         ; 20: let go, and wait to see the line high
rfall:  wait 0 pin 0 timeout    ; a bit of the answer begins, or [fail]
        nop [5]
        in pins, 1              ; 1.75 us after the fall is seen: low for a 0
        jmp y-- rhigh
        set y, 0 [15]           ; every bit read: past the controller's stop bit,
        jmp pad [3]             ; and a status of 0
rhigh:  wait 1 pin 0 timeout
        jmp rfall
cb:     jmp cout                ; 3
fail:   in null, 1              ; the controller stopped: 0 for each bit not read
        jmp y-- fail
        set y, 1                ; and a status of 1
pad:    jmp !x stat             ; zeros to the end of the last word
        in null, 1
        jmp x-- pad
stat:   in y, 16                ; the status
        jmp next
