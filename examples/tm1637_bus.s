; tm1637_bus: generated from model/firmware.ml by bin/firmware_src.ml.
; Assemble or run it with pe_sim (bin/pe_sim.ml). Names in [brackets]
; are definitions in model/firmware.ml.
;
; TM1637, the LED display driver of Titan Micro Electronics found on most
; 4-digit 7-segment modules, and the two-wire bus a microcontroller drives
; it with: CLK, always from the controller, and DIO, open-drain, which both
; ends pull low. The chip can be both ends at once, on three threads:
; [tm1637_ctl] (thread 2) is the controller, and the TM1637 is
; [tm1637_bus] (thread 0), its serial interface, and [tm1637_regs]
; (thread 1), its command decoder, fed by CHAIN. Each end has pins of its
; own, so a chip can also be one end only; on one chip the two ends are
; joined outside.
;
; The bus, from the TM1637 data sheet (V2.4): DIO changes only while CLK
; is low, except that DIO falling while CLK is high is a START and DIO
; rising while CLK is high a STOP. Each byte is 8 bits, least significant
; first, read as CLK rises, and a ninth clock: the TM1637 pulls DIO low
; from the falling edge of the 8th clock and lets it go at the end of the
; 9th, its ACK. There is no device address. The first byte after START is
; a command, told by B7 and B6:
;   01  data command: B1 B0 00 write the display, 10 read the keys; B2 0
;       the address goes up after each byte, 1 it stays (fixed); B3 test
;       mode.
;   11  address command: B2-B0 the display register, C0H to C5H, the
;       bytes that follow written from there; at C6H and above they are
;       ignored until a good address comes.
;   10  display control: B3 display on, B2-B0 the pulse width, 1/16, 2/16,
;       4/16, 10/16 to 14/16.
; A display is written as three transactions, each START, bytes, STOP:
; the data command, the address command and the digits, the display
; control. To read the keys the controller sends the data command 0x42,
; and the TM1637 answers with one byte, least significant bit first, each
; bit put on DIO after a falling edge of CLK, then its ACK: S0-S2 the
; segment line (SG1 is 111, SG8 000), K1 and K2 low for the key line of a
; key that is down, the other bits 1; 0xFF is no key. The data sheet asks
; for CLK under 250 kHz for that, and at most 500 kHz otherwise.
;
; [tm1637_ctl] makes CLK from side-set, 8 ticks a clock, low for 4 and
; high for 4 (ticks 0-3 and 4-7 in the comments), and puts each bit on
; DIO at tick 1. START is DIO falling 4 ticks before CLK first falls,
; STOP DIO rising 4 ticks after CLK rises, after a clock with DIO low.
; It sends every byte the same way, so a byte it reads is one it sends as
; 0xFF, every bit letting DIO go; it reads DIO at tick 6 of every clock,
; the ACK at tick 4 of the ninth, and gives the host what it read. While
; the host has not given the next byte, CLK stays low; while the RX FIFO
; is full, high. A tick of 1 us (CLKDIV 40 at 40 MHz) is CLK at 125 kHz,
; which reads the keys within the data sheet's limit.
;
; [tm1637_bus] finds START (DIO falling with CLK high), reads each bit as
; CLK rises and pulls DIO low from the 8th falling edge of CLK to the 9th:
; it acknowledges every byte. It hands thread 1 each byte, the first after
; START marked as a command. A key read is a command of the form 01xx
; xx1x: it then takes the newest key image the host has given, puts its
; 8 bits on DIO one after each falling edge and acknowledges them too. It
; looks for STOP only where it may come, as CLK rises for what would be the
; first bit of a byte: then a polling loop watches DIO and CLK together,
; DIO first, so that DIO moving just after CLK falls is not taken for a
; STOP. It reads CLK through the input synchroniser: it answers 3 or 4
; clocks after an edge, so a controller's CLK must stay low or high at
; least that long, and it needs about 25 clocks between the 8th and the
; 9th falling edges of a command to decide whether to read the keys. A
; STOP or START in the middle of a byte is not seen (the data sheet has
; none), and nor is a START with no STOP before it.
;
; [tm1637_regs] keeps the TM1637's state: the address mode, the address,
; and whether the bytes of this transaction are display data, which they
; are only after an address command. It hands the host each write of a
; display register (C0H to C5H) and each display control: the host keeps
; the six registers. The address goes up after each byte unless the mode
; is fixed, and stops at C6H, where writes are ignored.
;
; Pins: the TM1637: P0 = CLK (input), P1 = DIO (open-drain). The
; controller: P2 = CLK (push-pull), P3 = DIO (open-drain). Joined: P2 to
; P0, P1 and P3 as one wire, with a pull-up (TM1637 modules have one).
; Config: [tm1637_bus_config], [tm1637_regs_config] (both every cycle),
; [tm1637_ctl_config ~clkdiv], CHAIN on; the TM1637's threads started
; before or with the controller.
;
; Host protocol: thread 2: TX one word a byte ([tm1637_ctl_words]): the
; byte, 0xFF to read one, and bit 8 set on the last of a transaction, which
; then ends with STOP; RX one word a byte: what DIO carried, the byte sent
; or the byte read, and bit 8 set if it was not acknowledged. Thread 0: TX
; the key image, one byte ([tm1637_key]); the newest given counts at each
; key read, and the image stays until the host gives another (0xFF, no
; key, until then). Thread 1: RX one word an update: (address << 8) | byte
; for a write of C0H + address, or 0x800 | the command for display
; control. Thread 1 waits while its RX FIFO is full, and thread 0 while
; CHAIN cannot take a byte, which leaves the bus: the host must take the
; updates as they come (8 fit between the two FIFOs).
        not x                   ; X is 0 when the thread starts: 0xFFFF
        mov osr, x              ; the key image: no key down
idle:   wait 1 pin 1            ; DIO high
        wait 0 pin 1            ; DIO falls...
        mov x, pins
        set y, 1                ; (Y = 1: the first byte is a command)
        and x, y
        jmp !x idle             ; ...while CLK (P0) is high: START
        mov isr, null
        wait 0 pin 0            ; CLK falls
rest:   wait 1 pin 0            ; CLK rises: a bit, least significant first
        in pins, 1
        wait 0 pin 0
        jmp !isrf rest          ; eight of them
        set pins, 0             ; the 8th falling edge: DIO held low, the ACK
        mov x, isr              ; the byte, in bits 15-8
        in y, 1                 ; bit 8: 1 for a command (Y = 1), 0 for data (Y = 2)
        push                    ; to thread 1, by CHAIN
        jmp y-- first
first:  jmp !y cmd
        jmp ack                 ; data: nothing more here
cmd:    mov isr, x              ; a command: is it 01xx xx1x, read the keys?
        in null, 9              ; B1 in bit 0
        mov y, isr
        set x, 1
        and x, y
        jmp !x ack
        in null, 5              ; B7 B6 in bits 1 and 0
        mov y, isr
        jmp x!=y ack            ; X is 1: B7 B6 must be 01
fresh:  mov x, osr              ; the key image
        out null, 8             ; emptied: autopull takes the host's next one, if any
        jmp !osre fresh         ; one came: look for a newer one
        mov osr, x              ; the newest, the OSR full again
        set y, 7
        wait 1 pin 0            ; the ninth clock...
        wait 0 pin 0            ; ...ends:
key:    out pins, 1             ; a key bit just after CLK falls, least significant first
        wait 1 pin 0            ; read as CLK rises
        wait 0 pin 0
        jmp y-- key
        set pins, 0             ; the 8th falling edge: ACK
        jmp !osre ack           ; a new image came with the 8th bit's OUT: keep it
        mov osr, x              ; or keep the one sent
ack:    mov isr, null
        wait 1 pin 0            ; the ninth clock, DIO held low through it
        wait 0 pin 0
        set pins, 1             ; let go as it ends
next:   set y, 2                ; DIO's mask; bit 0 clear: a data byte
        wait 1 pin 0            ; CLK rises: the first bit of a byte, or a STOP coming
        in pins, 1
        mov x, isr
        jmp !x low
high:   wait 1 pin 0 timeout    ; CLK low: on to the other bits ([rest], the timeout vector)
        jmp high
low:    mov x, pins             ; DIO first...
        and x, y
        jmp !x same
        wait 1 pin 0 timeout    ; DIO rose: CLK low by now, it was the next bit
        jmp idle                ; CLK still high: STOP
same:   wait 1 pin 0 timeout    ; ...then CLK
        jmp low
