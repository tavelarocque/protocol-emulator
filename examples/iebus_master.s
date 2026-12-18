; iebus_master: generated from model/firmware.ml by bin/firmware_src.ml.
; Assemble or run it with pe_sim (bin/pe_sim.ml). Names in [brackets]
; are definitions in model/firmware.ml.
;
; IEBus (NEC's Inter Equipment Bus, the car audio bus between many head
; units, changers and amplifiers; Toyota's AVC-LAN is built on it), mode
; 2: the master's side, on
; thread 0, beside [iebus_slave] on thread 1, so the chip can be both
; ends of one bus. The bus is differential; its logic level has one
; dominant state that wins over the other, so it is a wired AND here, low
; for dominant, and a released line is a logical 1.
;
; Every bit starts with the line driven: a 1 is 20 us driven, then
; released; a 0 is 32 us driven; a bit is 39 us (about 26 kbit/s). A
; frame starts with a start bit, the line driven for 170 us and released
; for 20, then the broadcast bit (0 for a broadcast), the master address
; (12 bits and a parity bit), the slave address (12 bits, parity, ACK),
; the control field (4 bits, parity, ACK), the message length (8 bits,
; parity, ACK) and that many data bytes (8 bits, parity, ACK each), all
; most significant bit first. Parity is even: the parity bit makes the
; field's 1s an even number. In an ACK bit the master sends a 1 and the
; slave, if it accepts the field, holds the line for a 0.
;
; The host gives the fields; the firmware makes the start bit, every bit's
; timing, each parity bit on the CRC register (polynomial 1, so its bit 0
; is the parity of the bits sent since it was last started), and reads
; every ACK. The OSR holds the field. X is 0 while the master address
; goes out (it has no ACK bit), then counts the fields that have gone
; through, down from 0xFFFF. The ISR's count says whether the frame is a
; broadcast: empty for one, full otherwise; in a broadcast no one
; acknowledges, and the ACK bits are not looked at. An ACK is read with
; [wait 0 pin 0 timeout] at 28 us into its bit: with a timeout of 0, a
; line that is not held goes straight to [done], and the frame stops
; there, as an IEBus master stops at a NAK (a real controller may then
; repeat the frame; here that is the host's choice). The host gets one
; word per frame and the master leaves whatever the host gave for the
; rest of a frame cut short: it takes words until the next frame's first.
;
; It writes: it sends the data bytes whatever the control field says, so
; the host gives a write's control code (0xA, 0xB, 0xE or 0xF); in an
; IEBus read the slave would send them, which is not done here. It does
; not listen before it sends, so it neither waits for a quiet bus nor
; takes part in IEBus's arbitration: it is the only master here. After
; each frame the line is quiet for 100 us before the host is given the
; frame's word, so a host that waits for that word before the next frame
; keeps the frames apart. After
; each frame the line is quiet for 100 us or more.
;
; Pins: P0 = the bus, open-drain (on a board, through an IEBus driver and
; receiver). Config: [iebus_master_config]: out_base 0, set_base 0,
; set_count 1; threshold 16; out most significant bit first; crc_poly 1,
; crc_init 0; timeout_vector [iebus_master_done], timeout 0; a tick of
; 1 us (CLKDIV 40 at 40 MHz, 10 at 10 MHz, 1 at 1 MHz).
;
; Host protocol on the TX FIFO ([iebus_master_words]):
;   a frame's first word: bits 15 and 14 set, bit 12 the broadcast bit
;     (1 for a frame to one unit), bits 11-0 the master address;
;   then a word per field: its length less one in bits 15-12 (11 for the
;     slave address, 3 for the control field, 7 for the length and each
;     data byte), its bits from bit 11 down, and in the bit after them a
;     1 on the frame's last field. A field's word is taken in its first
;     bit, so the host has the field before's time to give it.
; RX: one word per frame: the number of fields that went through, from
; the slave address on: 3 more than the message length if the slave
; acknowledged every field (and for any broadcast); fewer if it did not,
; the field it did not acknowledge being the next.
next:   pull                    ; a frame's first word
        out y, 2
        set x, 3
        jmp x!=y next           ; not one: what is left of a frame cut short
        out null, 1
        out x, 1                ; the broadcast bit
        mov isr, null           ; ISR empty: a broadcast, which no one acknowledges
        jmp !x start
        in null, 16             ; ISR full: to one unit, which must acknowledge
start:  set pins, 0             ; 0: the start bit
        set y, 20               ; 1
sl:     jmp y-- sl [7]          ; 2..169
        set pins, 1 [15]        ; 170..185: released for 20 us
        mov crc, null           ; 186: the master address's parity from here
        set y, 11 [2]           ; 187..189: its 12 bits
        set pins, 0 [15]        ; 0..15: the broadcast bit
        nop [3]                 ; 16..19
        mov pins, x [11]        ; 20..31: a 1 lets go, a 0 holds the line
        set pins, 1 [3]         ; 32..35
        mov x, null [1]         ; 36..37: X: 0 for the master address
        jmp bit                 ; 38: the master address
mnext:  not x                   ; 38: X counts the fields that go through, down from 0xFFFF
first:  set pins, 0             ; 0: a field's first bit
        pull                    ; 1: the field
        out y, 4                ; 2: its length less one
        mov crc, null [15]      ; 3..18: its parity from here
        nop                     ; 19
        out pins, 1 [11]        ; 20..31: its first bit
        set pins, 1 [4]         ; 32..36
        jmp y-- bit [1]         ; 37..38
bit:    set pins, 0 [15]        ; 0..15: every bit starts with the line driven
        nop [3]                 ; 16..19
        out pins, 1 [11]        ; 20..31: the bit: a 1 lets go, a 0 holds
        set pins, 1 [4]         ; 32..36
        nop                     ; 37
        jmp y-- bit             ; 38
        set pins, 0 [15]        ; 0..15: the parity bit
        nop [3]                 ; 16..19
        mov pins, crc [11]      ; 20..31: even: the CRC register's bit 0
        set pins, 1 [4]         ; 32..36
        jmp !x mnext            ; 37: after the master address, which has no ACK
        nop                     ; 38
        set pins, 0 [15]        ; 0..15: the ACK bit
        nop [3]                 ; 16..19
        set pins, 1 [6]         ; 20..26: a 1; a slave that accepts holds the line
        jmp !isrf bcast         ; 27: a broadcast: no one answers
        wait 0 pin 0 timeout    ; 28: held: acknowledged; let go: to [done]
        jmp x-- went            ; 29: one more field through
went:   out y, 1                ; 30: the bit after the field: 1 after the last
        jmp !y first [7]        ; 31..38
done:   not y, x                ; the fields that went through
        in y, 16
        set y, 24
quiet:  jmp y-- quiet [3]       ; 100 us of quiet bus
        push                    ; then the host is told
        jmp next
bcast:  jmp x-- went [1]        ; 28..29
