; opentherm: generated from model/firmware.ml by bin/firmware_src.ml.
; Assemble or run it with pe_sim (bin/pe_sim.ml). Names in [brackets]
; are definitions in model/firmware.ml.
;
; OpenTherm (Protocol Specification v2.2), between a room thermostat (the
; master) and a boiler (the slave): both ends at once, on two threads
; running this one program from different start addresses. A frame is
; Manchester coded (bi-phase-L) at 1000 bit/s: a bit is two halves of
; 500 us, a 1 high then low and a 0 low then high, on a line that is low
; while idle. It is a start bit (1), 32 bits most significant first and a
; stop bit (1). The 32 bits are the parity bit, which makes the number of
; 1s in all 32 even, the message type (3 bits: 0 READ-DATA, 1 WRITE-DATA,
; 2 INVALID-DATA from the master; 4 READ-ACK, 5 WRITE-ACK, 6 DATA-INVALID,
; 7 UNKNOWN-DATAID from the slave), 4 spare bits (0), the data-id (8 bits)
; and the data-value (16 bits). The master sends a request at least once
; a second; the slave answers 20 to 800 ms after the request ends; the
; master waits 100 ms after the answer before its next request.
;
; Sending is the same at both ends: the host gives a frame's two 16-bit
; halves and the program makes the parity bit, the start and stop bits
; and the halves of every bit. The parity runs in the CRC register
; (polynomial 1, which keeps the parity of the bits it is given; it
; follows IN): each of bits 30-0 goes out of the OSR into X and in again
; to the ISR, which leaves the high half put back together in the ISR
; and the parity in the register. Then the high half is built with the
; parity bit on top and the bits go out through X, [mov pins, x] for the
; first half and again after [not x] for the second. The ISR's count
; tells the high half from the low one, and Y counts the stop bit.
;
; What comes after a frame is sent depends on who sent it, which the
; frame says: bit 30, the top of the message type, is 0 in a request and
; 1 in an answer. After a request the thread listens for the answer, on
; the slave's line; after an answer, for the next request, on the
; master's. Each listener is a page of its own, as [wait] names its pin.
;
; Receiving: the listener waits for the line to rise from idle (the
; start bit) and for the start bit's middle. From each middle it waits
; 700 us, into the first half of the next bit, which is the bit's value:
; it takes it with [in pins] (the CRC register keeps the parity of what
; IN takes) and with [mov x, pins] masked by Y to know which way the
; middle will go, and waits for that edge, so every bit is timed from
; the middle of the one before. After 32 bits it checks the stop bit's
; first half is high, waits for its middle, and reads the parity: 0 is a
; good frame, which goes to the host with its parity bit cleared. Every
; wait inside a frame has a time limit, [timeout] ticks, after which the
; frame is dropped.
;
; The master listens for the answer for 32 waits of [timeout] + 1 ticks
; (TIMEOUT 500, 25 ms: 808 ms in all), then gives up; it gives the host
; 0xFFFF 0xFFFF for a missing answer or one that is not a good frame,
; then waits 103 ms and sends the next request when the host has given
; it. The slave ignores a request that is not a good frame, as the
; specification asks, and answers a good one after 21 ms (and the 5 ms
; its parity takes), or later if the host is slower.
;
; The line itself is 24 V, the master signalling with voltage and the
; slave with current: each pin needs an OpenTherm interface (the
; thermostat side for the master, the boiler side for the slave). The
; pins are the logic levels: high is the line's high (active) state.
;
; Pins: P0 = the master's line (requests), P1 = the slave's (answers).
; The master drives P0 and reads P1; the slave drives P1 and reads P0.
; On one chip both ends talk to each other with no wiring; a chip that
; is only the thermostat has P1 as an input from its interface, one that
; is only the boiler P0. Config: [opentherm_config]: master: start 0,
; out_base 0, in_base 1, timeout_vector [opentherm_late]; slave: start
; [opentherm_slave], out_base 1, in_base 0, timeout_vector
; [opentherm_hunt]; both: out_count 1; threshold 16; in and out most
; significant bit first; crc_poly 1, crc_init 0, crc_in; timeout 500; a
; tick of 50 us (CLKDIV 2000 at 40 MHz, 500 at 10 MHz). Enable the
; threads before making the pins push-pull: the program drives them low.
;
; Host protocol, the same at both ends: TX, two words a frame to send:
; bits 31-16 (bits 14-12 the message type, 7-0 the data-id; bit 15, the
; parity bit, is the chip's) and bits 15-0 (the data-value)
; ([opentherm_words]). RX, two words a frame received, the same way
; with bit 15 clear; from the master 0xFFFF 0xFFFF where no good answer
; came.
master: mov pins, null          ; the master's line idle (low)
send:   pull                    ; bits 31-16 of the frame to send
        out null, 1             ; bit 31, the parity bit: the chip's
        mov crc, null           ; the parity, from 0
        mov isr, null
hi:     out x, 1                ; bits 30-16, one at a time...
        in x, 1                 ; ...into the ISR, and the CRC register
        jmp !osre hi
        mov y, isr              ; bits 30-16
        pull                    ; bits 15-0
lo:     out x, 1
        in x, 1
        jmp !osre lo
        mov x, isr              ; bits 15-0
        mov isr, crc            ; the parity bit: 1 if bits 30-0 have an odd number of 1s
        in y, 15                ; and below it bits 30-16: the ISR's count is 15
        mov osr, isr            ; the high half, as it is sent
        mov y, x                ; the low half
        set x, 1                ; the start bit
bit:    mov pins, x [8]         ; 0..8: the first half is the bit
        not x                   ; 9
        mov pins, x [2]         ; 10..12: the second half its opposite
        jmp !osre more          ; 13: bits left in this half
        jmp !isrf low           ; 14: the high half has gone
        jmp y-- stop            ; 15: the low half has gone (Y = 1)
        mov osr, isr            ; 16: the stop bit has gone: bit 30, now on top
        out x, 1                ; 17
        jmp !x req              ; 18: a request
        set page, 2             ; an answer: listen for the next request
        jmp hunt
.page 0
req:    set page, 1             ; listen for the answer
        jmp answer
.page 0
low:    mov osr, y              ; 15: the low half
        set y, 1                ; 16: then the stop bit
        in null, 1              ; 17: the ISR full
        out x, 1                ; 18
        jmp bit                 ; 19
stop:   set x, 1 [2]            ; 16..18: the stop bit
        jmp bit                 ; 19
more:   out x, 1 [4]            ; 14..18: the next bit
        jmp bit                 ; 19
.align
answer: set x, 31               ; the master: 32 tries of TIMEOUT + 1 ticks
mtry:   set y, 0                ; no frame yet (for late)
        wait 0 pin 1 timeout    ; the slave's line idle
        wait 1 pin 1 timeout    ; a start bit
        set y, 2                ; P1, in [mov x, pins]
        mov crc, null           ; the parity of the 32 bits, from 0
        mov isr, null
        mov osr, null
        out null, 16            ; the OSR empty: no half yet
        wait 0 pin 1 timeout [1] ; 0..1: the start bit's middle
        jmp mwait               ; 2
mbit:   in pins, 1              ; 14: the bit is its first half
        mov x, pins             ; 15
        and x, y                ; 16
        jmp !x m0               ; 17
        wait 0 pin 1 timeout    ; 0: a 1 falls in its middle
        jmp mnext               ; 1
m0:     wait 1 pin 1 timeout [1] ; 0..1: a 0 rises
mnext:  jmp !isrf mwait         ; 2
        jmp !osre mstop         ; 3: 32 bits
        mov osr, isr            ; 4: 16: the high half, kept in the OSR
        mov isr, null [7]       ; 5..12
        jmp mbit                ; 13
mwait:  nop [9]                 ; 3..12
        jmp mbit                ; 13
mstop:  nop [9]                 ; 4..13
        mov x, pins             ; 14: the stop bit's first half
        and x, y
        jmp !x mbad             ; low: not a stop bit
        wait 0 pin 1 timeout    ; its middle: the line idle again
        mov x, crc              ; 0: an even number of 1s
        jmp !x mgood
mbad:   mov x, null             ; no good answer: 0xFFFF 0xFFFF
        not x
        mov y, x
        jmp mpush
mgood:  mov y, isr              ; bits 15-0
        out null, 1             ; the parity bit: not the host's
        out x, 15               ; bits 30-16
mpush:  in x, 16
        push
        in y, 16
        push
        set y, 3                ; 103 ms before the next request
mgap:   set x, 31
mg:     jmp x-- mg [15]         ; 512 ticks
        jmp y-- mgap
        set page, 0
        jmp send
.page 1
late:   jmp !y mmore            ; a wait has timed out: before a frame, the master tries again
        jmp mbad                ; in a frame: it is dropped
mmore:  jmp x-- mtry
        jmp mbad                ; 808 ms and no answer
.align
slave:  mov pins, null          ; the slave's line idle (low)
hunt:   wait 0 pin 0            ; the master's line idle
        wait 1 pin 0            ; a start bit
        set y, 1                ; P0, in [mov x, pins]
        mov crc, null
        mov isr, null
        mov osr, null
        out null, 16
        wait 0 pin 0 timeout [1] ; 0..1: the start bit's middle
        jmp swait               ; 2
sbit:   in pins, 1              ; 14
        mov x, pins             ; 15
        and x, y                ; 16
        jmp !x s0               ; 17
        wait 0 pin 0 timeout    ; 0
        jmp snext               ; 1
s0:     wait 1 pin 0 timeout [1] ; 0..1
snext:  jmp !isrf swait         ; 2
        jmp !osre sstop         ; 3
        mov osr, isr            ; 4
        mov isr, null [7]       ; 5..12
        jmp sbit                ; 13
swait:  nop [9]                 ; 3..12
        jmp sbit                ; 13
sstop:  nop [9]                 ; 4..13
        mov x, pins             ; 14
        and x, y
        jmp !x hunt             ; not a stop bit: no request, no answer
        wait 0 pin 0 timeout
        mov x, crc
        jmp !x sgood
        jmp hunt                ; a parity error: no answer
sgood:  mov y, isr
        out null, 1
        out x, 15
        in x, 16
        push                    ; the request, to the host
        in y, 16
        push
        set x, 25               ; 21 ms before the answer
sg:     jmp x-- sg [15]
        set page, 0
        jmp send                ; the answer, from the host
