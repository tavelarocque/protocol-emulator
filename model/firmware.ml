open! Core

(* Firmware for the protocol-emulator core, in its assembly language. *)

(* UART transmitter, 8N1, LSB first, on one push-pull pin (out_base and
   set_base both point at it, out_count = set_count = 1, threshold = 8).

   Host protocol on the thread's TX FIFO:
     word 0     : divisor - 4, where divisor = clock cycles per bit (>= 4).
                  4 is the fixed instruction overhead of each bit period.
     word 1..   : one byte per word.

   Timing: every bit, including start, is exactly [divisor] cycles. The stop
   bit is divisor + 1 cycles when bytes are back to back (one extra cycle for
   the PULL), which any UART receiver accepts. *)
let uart_tx =
  {|
        set pins, 1         ; line idles high
        pull                ; OSR <- divisor - 4
        mov y, osr          ; Y = per-bit loop count
next:   pull                ; wait for a byte; line stays high meanwhile
        set pins, 0 [1]     ; start bit (2 cycles, then the delay loop)
        mov x, y
start:  jmp x-- start
bit:    out pins, 1         ; data bit, LSB first
        mov x, y
hold:   jmp x-- hold
        jmp !osre bit       ; until all 8 bits are out
        set pins, 1         ; stop bit
        mov x, y
stop:   jmp x-- stop
        jmp next
|}
;;

(* UART receiver, 8N1, LSB first, on pin [pin] (an input, read through the
   input synchroniser). Config: in_base = [pin], threshold 9, TIMEOUT 0,
   timeout_vector = origin + [uart_rx_bad].

   Host protocol on the TX FIFO, once at start:
     word 0 : divisor - 4, where divisor = clock cycles per bit (>= 10),
              exactly as for [uart_tx]
     word 1 : the half-bit delay, [uart_rx_half ~divisor]
   RX FIFO, one word per frame: bits 7:0 the byte (LSB first is the order
   IN shifts, so no bit reversal), bit 8 the stop bit as sampled: 1 for a
   good frame, 0 for a framing error or a break.

   Timing: the start bit's falling edge reaches the thread 2 cycles late
   (the synchroniser); a half-bit delay then puts the first sample in the
   middle of data bit 0, and every later sample is exactly one divisor on.
   The test suite checks reception with the sender's baud rate off by up to
   2% either way. Back-to-back frames need divisor >= 10.

   After a frame, the firmware goes straight back to looking for the next
   start bit, unless the stop bit was low (a framing error or a break): then
   it first waits for the line to return high, so it does not mistake the
   rest of a long low for new frames. That branch is a [wait 1 ... timeout]
   with TIMEOUT 0, which falls through if the pin is high and jumps to the
   timeout vector at once if it is low. The first version waited for idle
   after every frame and lost back-to-back frames from a fast sender: the
   next start bit had already begun when it checked. *)
let uart_rx ~pin =
  String.substr_replace_all
    ~pattern:"PIN"
    ~with_:(Int.to_string pin)
    {|
        pull                ; OSR <- divisor - 4
        mov y, osr          ; Y = per-bit loop count
        pull                ; OSR <- half-bit count, kept there for good
start:  wait 0 pin PIN      ; start bit
        mov x, osr
half:   jmp x-- half        ; to the middle of the start bit
bit:    mov x, y
hold:   jmp x-- hold        ; one bit time on
        in pins, 1          ; sample: 8 data bits, then the stop bit
        jmp !isrf bit       ; until 9 bits (threshold 9)
        push                ; byte in bits 7:0, stop bit in bit 8
        wait 1 pin PIN timeout ; stop bit high: next frame. Low: to [bad]
        jmp start
bad:    wait 1 pin PIN      ; framing error or break: wait for the line to idle
        jmp start
|}
;;

(* Offset of [bad:] in [uart_rx], its timeout vector. *)
let uart_rx_bad = 13

(* The second host word for [uart_rx]. *)
let uart_rx_half ~divisor = (divisor / 2) - 1

(* Echo: every 16-bit word the host pushes to the TX FIFO comes back on the
   RX FIFO unchanged. Exercises the whole host data path (SPI, both FIFOs,
   OSR, ISR) with no pins involved. *)
let echo =
  {|
loop:   pull
        out x, 16
        in x, 16
        push
        jmp loop
|}
;;

(* I2C controller, write transactions, with clock stretching.

   Pins: P0 = SDA, P1 = SCL, both open-drain.
   Config: out_base 0, out_count 1 (SDA); set_base 1, set_count 1 (SCL);
   in_base 0 (SDA); threshold 8; timeout_vector = [i2c_timeout_vector];
   TIMEOUT = the longest clock stretch to tolerate, in cycles.

   Host protocol on the TX FIFO:
     word 0  : H, the half-period loop count (each SCL phase is about H + 4
               cycles).
     then one word per byte, first the address byte (address << 1, write):
       bits 7:0  the byte, bit-reversed (OUT shifts LSB first; I2C is MSB
                 first)
       bit 8     must be 1: releases SDA so the target can ACK
       bit 9     1 = send STOP after this byte, ending the transaction
   RX FIFO, one word per byte: 0 = ACK, 1 = NACK.
   If a target holds SCL low longer than TIMEOUT, the firmware pushes 2,
   releases both lines and returns to idle.

   Every SDA change happens while SCL is low, except START and STOP. *)
let i2c_controller =
  {|
        pull                ; OSR <- H, the half-period loop count
        mov y, osr          ; Y = H for every delay below
idle:   pull                ; first byte of a transaction; bus idle
        mov pins, null      ; START: SDA low while SCL is high
        mov x, y
d0:     jmp x-- d0
bit:    set pins, 0         ; SCL low
        out pins, 1         ; SDA = next bit, MSB first
        mov x, y
d1:     jmp x-- d1
        set pins, 1         ; release SCL
        wait 1 pin 1 timeout ; until SCL is really high: the target may stretch
        mov x, y
d2:     jmp x-- d2
        jmp !osre bit       ; 8 data bits
        set pins, 0         ; SCL low for the ACK clock
        out pins, 1         ; release SDA (word bit 8)
        mov x, y
d3:     jmp x-- d3
        set pins, 1         ; release SCL
        wait 1 pin 1 timeout
        in pins, 1          ; sample SDA: 0 = ACK, 1 = NACK
        push                ; report it to the host
        mov x, y
d4:     jmp x-- d4
        set pins, 0         ; SCL low: end of the ACK clock
        out x, 1            ; X = STOP flag (word bit 9)
        jmp !x next         ; no STOP: next byte of this transaction
        mov pins, null      ; STOP: SDA low while SCL is low,
        mov x, y
d5:     jmp x-- d5
        set pins, 1         ; release SCL,
        wait 1 pin 1 timeout
        mov x, y
d6:     jmp x-- d6
        set x, 1
        mov pins, x         ; then release SDA while SCL is high
        mov x, y
d7:     jmp x-- d7
        jmp idle
next:   pull                ; next byte; SCL is held low until it arrives
        jmp bit
stuck:  set x, 2            ; timeout vector: SCL never went high
        in x, 2
        push                ; report 2 = bus stuck
        set pins, 1         ; release SCL
        set x, 1
        mov pins, x         ; release SDA
        jmp idle
|}
;;

(* Address of [stuck:] above; the tests check it still points there. *)
let i2c_timeout_vector = 42

(* Host-side encoding of one byte for [i2c_controller]. *)
let reverse_byte byte =
  List.init 8 ~f:(fun i -> ((byte lsr i) land 1) lsl (7 - i)) |> List.fold ~init:0 ~f:( lor )
;;

let i2c_word ~stop byte = reverse_byte byte lor (1 lsl 8) lor (Bool.to_int stop lsl 9)

(* SPI controller, mode 0 (SCK idles low, sample on the rising edge),
   MSB first, full duplex.

   Pins: P0 = SCK, P1 = MOSI, P3 = CS_N (push-pull); P2 = MISO (input).
   Config: set_base 0, set_count 1 (SCK); out_base 1, out_count 3 (MOSI, -,
   CS_N: OUT writes only MOSI, MOV writes all three to move CS_N); in_base 2
   (MISO); threshold 8.

   Host protocol on the TX FIFO:
     word 0  : H, the half-period loop count. A bit takes 2H + 9 cycles.
     then one word per byte:
       bits 7:0  the byte to send, bit-reversed (OUT shifts LSB first)
       bit 8     1 = deselect after this byte, ending the transfer
   RX FIFO: one word per byte, the byte received, bit-reversed. *)
let spi_controller =
  {|
        set pins, 0         ; SCK idles low in mode 0 (pins reset high)
        pull                ; OSR <- H
        mov y, osr          ; Y = H for every delay below
idle:   set x, 4
        mov pins, x         ; CS_N high, MOSI low: deselected
        pull                ; first byte of a transfer
        mov pins, null      ; CS_N low: select
        mov x, y
c0:     jmp x-- c0
bit:    out pins, 1         ; MOSI = next bit, while SCK is low
        mov x, y
c1:     jmp x-- c1
        set pins, 1         ; SCK high: both sides sample
        in pins, 1          ; MISO
        mov x, y
c2:     jmp x-- c2
        set pins, 0         ; SCK low: the slave shifts its next bit out
        jmp !osre bit       ; 8 bits
        push                ; byte received
        out x, 1            ; X = deselect flag (word bit 8)
        jmp !x next
        mov x, y
c3:     jmp x-- c3
        jmp idle
next:   pull                ; next byte; SCK held low until it arrives
        jmp bit
|}
;;

(* SPI controller, mode 1 (CPOL=0, CPHA=1), configurable half-period.

   Same pins, configuration and host word format as [spi_controller]:
   P0 SCK (set_base 0, set_count 1; idles low), P1 MOSI, P2 MISO
   (in_base 2), P3 CS_N (out_base 1, out_count 3; active low). Leading
   edge (SCK rising) drives MOSI and lets the slave shift MISO out;
   trailing edge (SCK falling) samples both. With H >= 3, MISO is
   settled past the two-flop input synchroniser before IN runs. *)
let spi_mode1 =
  {|
        set pins, 0         ; SCK idles low in mode 1 (pins reset high)
        pull                ; OSR <- H
        mov y, osr          ; Y = H for every delay below
idle:   set x, 4
        mov pins, x         ; CS_N high, MOSI low: deselected
        pull                ; first byte of a transfer
        mov pins, null      ; CS_N low: select
        mov x, y
c0:     jmp x-- c0
bit:    set pins, 1         ; SCK rises: leading edge, slave shifts MISO out
        out pins, 1         ; MOSI = next bit
        mov x, y
c1:     jmp x-- c1
        in pins, 1          ; MISO settled before trailing edge
        set pins, 0         ; SCK falls: trailing edge, slave samples MOSI
        mov x, y
c2:     jmp x-- c2
        jmp !osre bit       ; 8 bits
        push                ; byte received
        out x, 1            ; X = deselect flag (word bit 8)
        jmp !x next
        mov x, y
c3:     jmp x-- c3
        jmp idle
next:   pull                ; next byte; SCK held low until it arrives
        jmp bit
|}
;;

(* SPI controller, mode 2 (CPOL=1, CPHA=0), configurable half-period.

   Same pins, configuration and host word format as [spi_controller],
   with SCK idling high: mode 0 with the clock inverted. MOSI holds each
   bit before the leading edge (SCK falling), which samples both; the
   trailing edge (SCK rising) lets the slave shift its next bit out. A bit
   takes 2H + 9 cycles, SCK low for H + 4 of them. IN runs just after SCK
   falls and, through the input synchroniser, sees MISO as it stood just
   before, so the slave has the whole high phase to put its bit out.
   examples/spi_mode2/check.py judges it. *)
let spi_mode2 =
  {|
        set pins, 1         ; SCK idles high in mode 2
        pull                ; OSR <- H
        mov y, osr          ; Y = H for every delay below
idle:   set x, 4
        mov pins, x         ; CS_N high, MOSI low: deselected
        pull                ; first byte of a transfer
        mov pins, null      ; CS_N low: select (SCK stays high)
        mov x, y
c0:     jmp x-- c0
bit:    out pins, 1         ; MOSI = next bit, while SCK is high
        mov x, y
c1:     jmp x-- c1
        set pins, 0         ; SCK falls: leading edge, both sides sample
        in pins, 1          ; MISO
        mov x, y
c2:     jmp x-- c2
        set pins, 1         ; SCK rises: the slave shifts its next bit out
        jmp !osre bit       ; 8 bits
        push                ; byte received
        out x, 1            ; X = deselect flag (word bit 8)
        jmp !x next
        mov x, y
c3:     jmp x-- c3
        jmp idle
next:   pull                ; next byte; SCK held high until it arrives
        jmp bit
|}
;;

(* SPI controller, mode 3 (CPOL=1, CPHA=1), configurable half-period.

   Same pins, configuration and host word format as [spi_controller],
   with SCK idling high. Leading edge (SCK falling) drives MOSI and lets
   the slave shift MISO out; trailing edge (SCK rising) samples both.
   With H >= 3, MISO is settled past the two-flop input synchroniser
   before IN runs. *)
let spi_mode3 =
  {|
        set pins, 1         ; SCK idles high in mode 3
        pull                ; OSR <- H
        mov y, osr          ; Y = H for every delay below
idle:   set x, 4
        mov pins, x         ; CS_N high, MOSI low: deselected
        pull                ; first byte of a transfer
        mov pins, null      ; CS_N low: select (SCK stays high)
        mov x, y
c0:     jmp x-- c0
bit:    set pins, 0         ; SCK falls: leading edge, slave shifts MISO out
        out pins, 1         ; MOSI = next bit
        mov x, y
c1:     jmp x-- c1
        in pins, 1          ; MISO settled before trailing edge
        set pins, 1         ; SCK rises: trailing edge, slave samples MOSI
        mov x, y
c2:     jmp x-- c2
        jmp !osre bit       ; 8 bits
        push                ; byte received
        out x, 1            ; X = deselect flag (word bit 8)
        jmp !x next
        mov x, y
c3:     jmp x-- c3
        jmp idle
next:   pull                ; next byte; SCK held high until it arrives
        jmp bit
|}
;;

(* Host-side encoding of one byte for [spi_controller] and [spi_fast], with
   the thread shifting LSB first (the default). *)
let spi_word ~last byte = reverse_byte byte lor (Bool.to_int last lsl 8)

(* The same with the thread's SHIFT register set to MSB first in both
   directions: the byte goes in plainly, in the top half of the word (OUT
   takes bits from the top), and the deselect flag in the bit just below it.
   The RX word is then the received byte as is. No bit reversal on either
   side. *)
let spi_msb_word ~last byte = (byte lsl 8) lor (Bool.to_int last lsl 7)

(* SPI controller at 2 cycles per bit, using side-set for SCK.

   Same pins, host protocol and RX format as [spi_controller], minus the
   half-period word: it always runs at full speed (core clock / 2, so
   5 Mbit/s at 10 MHz). Config: sideset_base 0, sideset_count 1 (SCK);
   out_base 1, out_count 3; in_base 2; threshold 8.

   Each bit is two instructions: OUT puts MOSI out while side-set holds SCK
   low, then IN samples MISO while side-set raises SCK. The byte is unrolled
   so no loop instruction sits between bits.

   Timing limit: IN samples MISO one core clock after SCK falls, so the
   slave's clock-to-output time plus pad delays must be under one clock
   period (100 ns at 10 MHz). Slower slaves need [spi_controller]. For the
   same reason MISO must bypass the input synchroniser (SYNC_BYPASS), whose
   two-cycle delay would make every sample stale; that is safe here because
   MISO changes only after SCK falls, a full clock before it is sampled. *)
let spi_fast =
  {|
        .side_set 1
idle:   set x, 4            side 0 ; SCK low
        mov pins, x         side 0 ; CS_N high, MOSI low: deselected
        pull                side 0 ; first byte of a transfer
        mov pins, null      side 0 ; CS_N low: select
byte:
        out pins, 1         side 0 ; bit 7: MOSI while SCK is low
        in pins, 1          side 1 ; SCK high: both sides sample
        out pins, 1         side 0 ; bit 6: MOSI while SCK is low
        in pins, 1          side 1 ; SCK high: both sides sample
        out pins, 1         side 0 ; bit 5: MOSI while SCK is low
        in pins, 1          side 1 ; SCK high: both sides sample
        out pins, 1         side 0 ; bit 4: MOSI while SCK is low
        in pins, 1          side 1 ; SCK high: both sides sample
        out pins, 1         side 0 ; bit 3: MOSI while SCK is low
        in pins, 1          side 1 ; SCK high: both sides sample
        out pins, 1         side 0 ; bit 2: MOSI while SCK is low
        in pins, 1          side 1 ; SCK high: both sides sample
        out pins, 1         side 0 ; bit 1: MOSI while SCK is low
        in pins, 1          side 1 ; SCK high: both sides sample
        out pins, 1         side 0 ; bit 0: MOSI while SCK is low
        in pins, 1          side 1 ; SCK high: both sides sample
        push                side 0 ; byte received
        out x, 1            side 0 ; X = deselect flag (word bit 8)
        jmp !x next         side 0
        jmp idle            side 0
next:   pull                side 0 ; next byte; SCK stays low until it arrives
        jmp byte            side 0
|}
;;

(* I2C controller, reads and writes, timed by the clock divider.

   The same 9-clock routine moves every byte in either direction: it shifts
   9 bits out on SDA (8 data bits, then the ACK slot) while sampling SDA on
   each clock. Writing a byte, the host's data goes out and the slot is
   released so the target can ACK. Reading, the host sends 0xFF (SDA
   released) and puts its own ACK or NACK in the slot. Either way what was
   sampled is what was on the bus, so the RX word reports it all.

   Pins: P0 = SDA (open-drain), P1 = SCL (open-drain, driven by side-set).
   Config: out_base 0, out_count 1, set_base 0, set_count 1 (SDA); in_base 0;
   sideset_base 1, sideset_count 1 (SCL); timeout_vector = [i2c_stuck];
   TIMEOUT = the longest clock stretch to tolerate, in ticks;
   CLKDIV = clock / (6 x bit rate), so 17 for 98 kHz at 10 MHz.

   Every bit is 6 ticks, SCL low for 3 and high for 3, which meets
   standard-mode (100 kHz) timing whenever a tick is at least 1.6 us. START
   and STOP hold SDA for 3 ticks around the SCL edge.

   Host protocol on the TX FIFO, one word per byte:
     bits 7:0  the byte, bit-reversed (OUT shifts LSB first; I2C is MSB
               first). 0xFF to read a byte.
     bit 8     the ACK slot: 1 when writing (release SDA so the target can
               ACK); when reading, 0 = ACK (send more), 1 = NACK (last byte)
     bit 9     1 = send STOP after this byte, ending the transaction
     bit 10    1 = a repeated START after this byte (with bit 9 clear): the
               next word is an address again, and no STOP comes between
   The first byte after idle (the address, with R/W in bit 0) gets a START.

   A repeated START releases SDA while SCL is low (it is low only if the
   host put an ACK in a read's slot), releases SCL and waits for it to be
   high, since a target may be stretching, and then goes the way of the
   first START: SCL has been high for at least 4 ticks when SDA falls.
   RX FIFO, one word per byte as seen on the bus: bits 7:0 the byte,
   bit-reversed; bit 8 the ACK slot, 0 = ACK, 1 = NACK. 0x200 = the bus was
   stuck (SCL held low longer than TIMEOUT); the firmware then releases both
   lines and returns to idle.

   One property is deliberate: the RX word of a read's last byte has bit 8
   set (the controller's NACK), which is exactly the "last byte" flag of the
   SPI firmware's TX words. That is what lets [Bridge] below chain them. *)
let i2c =
  {|
        .side_set 1
idle:   pull                side 1     ; bus idle: both lines released
        set pins, 0         side 1 [2] ; START: SDA falls while SCL is high
byte:   set y, 8            side 0     ; SCL low; 9 bits: 8 data + ACK slot
bit:    out pins, 1         side 0 [1] ; SDA = next bit while SCL is low
        nop                 side 1     ; release SCL
        wait 1 pin 1 timeout side 1    ; until SCL is really high: the target may stretch
        in pins, 1          side 1     ; sample SDA
        jmp y-- bit         side 0     ; SCL low
        push                side 0     ; the byte and its ACK slot, as seen on the bus
        out x, 1            side 0     ; X = STOP flag (word bit 9)
        jmp !x next         side 0
        set pins, 0         side 0     ; STOP: SDA low while SCL is low,
        nop                 side 1     ; release SCL,
        wait 1 pin 1 timeout side 1 [1]
        set pins, 1         side 1     ; then SDA rises while SCL is high
        jmp idle            side 1
next:   out x, 1            side 0     ; X = repeated START flag (word bit 10)
        jmp !x more         side 0
        set pins, 1         side 0 [1] ; repeated START: SDA released while SCL is low,
        wait 1 pin 1 timeout side 1 [1] ; SCL released, and really high,
        jmp idle            side 1     ; then START, as at the beginning
more:   pull                side 0     ; next byte; SCL held low until it arrives
        jmp byte            side 0
stuck:  mov isr, null       side 1     ; timeout vector: SCL never went high
        in null, 9          side 1
        set x, 1            side 1
        in x, 1             side 1
        push                side 1     ; report 0x200: bus stuck
        set pins, 1         side 1     ; release SDA (side-set released SCL)
        jmp idle            side 1
|}
;;

(* Address of [stuck:] in [i2c]; the tests check it still points there. *)
let i2c_stuck = 23

(* Host-side words for [i2c]. *)
let i2c_write_word ?(restart = false) ~stop byte =
  reverse_byte byte lor (1 lsl 8) lor (Bool.to_int stop lsl 9) lor (Bool.to_int restart lsl 10)
;;

let i2c_read_word ~last = 0xFF lor (Bool.to_int last lsl 8) lor (Bool.to_int last lsl 9)

(* A read's last byte followed by a repeated START where the STOP would be. *)
let i2c_read_word_then_restart = 0xFF lor (1 lsl 8) lor (1 lsl 10)

let i2c_config =
  { Isa.Thread_config.default with
    out_base = 0
  ; out_count = 1
  ; set_base = 0
  ; set_count = 1
  ; in_base = 0
  ; sideset_base = 1
  ; sideset_count = 1
  ; timeout_vector = i2c_stuck
  ; timeout = 10_000
  ; clkdiv = 17
  }
;;

(* I2C target (device mode): the chip answers as a 7-bit-address I2C device
   that any controller can write to and read from, with clock stretching and
   repeated START.

   Pins: P0 = SDA, P1 = SCL, both open-drain. Config: [i2c_target_config]:
   in_base 0, out_base 0, set_base 0 (SDA); sideset_base 1 (SCL, so any
   instruction can hold it low); threshold 8; IN shifts MSB first; TIMEOUT 0
   and timeout_vector [i2c_target_rest] (see "branching on a pin" below).

   Host protocol.
     TX word 0  : the device's 7-bit address (1 to 127).
     TX, then   : one word per byte a controller reads, bit-reversed (OUT
                  shifts LSB first; [reverse_byte]). The firmware takes a
                  word only once the previous byte was ACKed, so exactly the
                  bytes sent are consumed. If none is ready it holds SCL low
                  until the host pushes one.
     RX         : one word per byte a controller writes (the byte as is,
                  0 to 255), and, for every START or repeated START that
                  addresses this device, a marker word: the address byte
                  (address << 1 | R/W) << 8, so always 256 or more. A register
                  read therefore arrives as [W marker; register; R marker].
                  While the RX FIFO is full the firmware holds SCL low, after
                  ACKing the byte.

   Bus conditions. A START is SDA falling while SCL is high; a STOP is SDA
   rising while SCL is high. Between transactions ([idle]) the firmware
   watches every SDA falling edge and checks SCL, so it also sees the
   repeated STARTs of other devices' transactions. Inside a write, a STOP or
   repeated START can only come where the first bit of a byte would be, so
   that bit gets a polling loop that watches SCL and SDA together; the
   other seven bits use plain waits. Both conditions go to [start], which
   waits for SCL to fall: after a repeated START that is the next address;
   after a STOP, SCL stays high until the next START, so it is the same.

   The address is compared after its seventh bit, during the R/W bit, so
   the ACK is on SDA 4 clocks after SCL falls. The first version compared
   the whole address byte after the eighth bit, which on a read put the ACK
   and a one-clock SCL pulse 10 to 11 clocks after SCL fell; the reference
   controller with SCL low for 10 clocks saw the pulse as an extra clock
   and flagged a cut byte.

   Branching on a pin. That loop must leave on either of two pins. The SCL
   exit is a [wait 1 pin 1 timeout] with TIMEOUT 0: it falls through while
   SCL is high and jumps to timeout_vector ([rest], the remaining 7 bits)
   the moment SCL is low. SDA is read through the OSR ([mov osr, pins] then
   [out x, 1]), which isolates pin 0 whatever the other pins are doing.
   The loop reads SDA first and SCL after it. A controller may change SDA
   as soon as SCL has fallen (the spec's minimum data hold time is 0), so
   an SDA change only counts as STOP or repeated START if SCL is still high
   afterwards. Checking SCL first and SDA second looks equivalent but is
   not: a data bit whose SDA moves in the same clock as SCL falls would
   read as a repeated START or a STOP. The tests keep that version as a
   planted bug, and only a controller with zero hold time catches it.

   Timing. The reference controller in the tests works down to an SCL low
   time of 7 core clocks, with a data hold time of one clock or of zero; the
   random tests cover 7 to 62. Its data setup time (SDA settled before SCL
   rises) must be at least 2 clocks, since [idle] reads SCL one clock after
   it sees SDA fall; that one is from reading the code, not measured. At 10
   MHz the I2C spec's fast mode (400 kHz) guarantees 13 clocks low and 1 of
   setup, so: standard mode, and fast mode from a controller with 2 clocks
   of setup or more (cocotbext-i2c's I2cMaster has 12). Not supported:
   general call (address 0), 10-bit addresses, and a STOP or START in the
   middle of a byte. *)
let i2c_target =
  {|
        .side_set 1
        pull                side 1 ; Y <- own 7-bit address, once
        mov y, osr          side 1
idle:   wait 1 pin 0        side 1 ; SDA high...
        wait 0 pin 0        side 1 ; ...then falling
        mov osr, pins       side 1
        out null, 1         side 1
        out x, 1            side 1 ; X = SCL as SDA fell
        jmp !x idle         side 1 ; SCL low: only a data bit
start:  mov isr, null       side 1 ; START or repeated START (or a STOP: see [event])
        in null, 1          side 1 ; a 0 on top, so 7 address bits fill the ISR
        wait 0 pin 1        side 1
abit:   wait 1 pin 1        side 1 ; address, MSB first
        in pins, 1          side 1
        wait 0 pin 1        side 1
        jmp !isrf abit      side 1
        mov x, isr          side 1 ; X = the 7-bit address
        jmp x!=y idle       side 1 ; not ours: no ACK, back to watching
        wait 1 pin 1        side 1 ; R/W bit
        mov osr, pins       side 1
        out x, 1            side 1 ; X = R/W: 0 write, 1 read
        in x, 1             side 1
        in null, 8          side 1 ; RX marker: (address << 1 | R/W) << 8
        wait 0 pin 1        side 1
ack:    set pins, 0         side 1 ; ACK: SDA low for the ninth clock
        wait 1 pin 1        side 1
        wait 0 pin 1        side 1
        set pins, 1         side 1 ; release SDA
        push                side 0 ; byte to the host; SCL held low while RX is full
        jmp !x wbyte        side 1
read:   pull                side 0 ; next byte to send; SCL held low until there is one
rbit:   out pins, 1         side 1 ; SDA = next bit while SCL is low
        wait 1 pin 1        side 1
        wait 0 pin 1        side 1
        jmp !osre rbit      side 1
        set pins, 1         side 1 ; release SDA for the controller's ACK
        wait 1 pin 1        side 1
        mov osr, pins       side 1
        out x, 1            side 1 ; X = SDA: 0 = ACK, 1 = NACK
        wait 0 pin 1        side 1
        jmp !x read         side 1 ; ACK: another byte
        jmp idle            side 1 ; NACK: wait for STOP or repeated START
wbyte:  wait 1 pin 1        side 1 ; first bit of a byte, or STOP, or repeated START
        in pins, 1          side 1
        mov x, isr          side 1 ; X = SDA at the rising edge
        jmp !x low          side 1
high:   mov osr, pins       side 1 ; SDA first...
        out x, 1            side 1
        jmp !x event        side 1
        wait 1 pin 1 timeout side 1 ; ...then SCL. Low: a data bit, on to [rest]
        jmp high            side 1
low:    mov osr, pins       side 1
        out x, 1            side 1
        jmp !x lsame        side 1
event:  wait 1 pin 1 timeout side 1 ; SDA moved. SCL low by now: it moved after SCL fell, data
        jmp start           side 1 ; SCL still high: repeated START, or STOP
lsame:  wait 1 pin 1 timeout side 1 ; SCL low: a data bit, on to [rest]
        jmp low             side 1
rest:   wait 1 pin 1        side 1 ; timeout vector: the other 7 bits
        in pins, 1          side 1
        wait 0 pin 1        side 1
        jmp !isrf rest      side 1
        set x, 0            side 1 ; X = 0: still a write
        jmp ack             side 1
|}
;;

(* Address of [rest:] in [i2c_target], its timeout vector. *)
let i2c_target_rest = 57

let i2c_target_config =
  { Isa.Thread_config.default with
    out_base = 0
  ; out_count = 1
  ; set_base = 0
  ; set_count = 1
  ; in_base = 0
  ; sideset_base = 1
  ; sideset_count = 1
  ; threshold = 8
  ; timeout = 0
  ; timeout_vector = i2c_target_rest
  ; in_msb_first = true
  }
;;

(* Host-side words for [i2c_target]. *)
let i2c_target_address_word address = address
let i2c_target_read_word byte = reverse_byte byte
let i2c_target_marker ~address ~read = ((address lsl 1) lor Bool.to_int read) lsl 8

(* SPI target (device mode): the chip answers as a mode-0 SPI device (SCK
   idles low, both sides sample on the rising edge and change on the
   falling one, MSB first), full duplex.

   Pins: P0 = SCK, P1 = MOSI, P3 = CS_N (inputs); P2 = MISO (push-pull).
   That is the pin map of [spi_controller] and [spi_fast], so one chip can
   be the controller and another the device on the same four wires.
   Config: [spi_target_config]: in_base 1 (MOSI), out_base 2 (MISO),
   threshold 8, IN shifts MSB first, TIMEOUT 0 and timeout_vector
   [spi_target_desel].

   Host protocol.
     TX : the reply bytes, one per byte the controller clocks, bit-reversed
          ([reverse_byte]; OUT shifts LSB first). One continuous stream
          across transfers: the reply to byte n of the whole session is TX
          word n. The firmware takes the next word as soon as a byte ends
          (and the first at start), so it holds one reply ahead.
     RX : each byte the controller sent (0 to 255), and after every
          transfer the marker 0x100, so the host can tell commands apart.

   SPI has no flow control, so the host must stay ahead. A thread can only
   take from its TX FIFO with a [pull] that waits, and the ISA has no
   non-blocking version (PIO's [pull noblock], which would let the firmware
   send a filler byte instead): if the next reply is not there when a byte
   ends, the firmware waits for it and misses the controller's next bits,
   until the next deselect resynchronises it. The same holds for a full RX
   FIFO.

   Every bit, the firmware polls for SCK rising and checks CS_N in the same
   loop, so a deselect is seen even in the middle of a byte; the partial
   byte is dropped. Branching on a pin is the same trick as in
   [i2c_target]: [wait 0 pin 3 timeout] with TIMEOUT 0 falls through while
   CS_N is low and jumps to the vector the moment it is high. SCK is read
   through the OSR, so the reply's unsent bits are parked in Y meanwhile.

   Timing: SCK may run up to core clock / 16 (625 kHz at 10 MHz; the tests
   find the reference controller works from 8 clocks per SCK phase, with or
   without gaps between bytes). Not supported: other SPI modes, and sharing
   MISO with other devices (it is always driven, even when deselected). *)
let spi_target =
  {|
        pull                ; the first reply byte
        out pins, 1         ; MISO = its bit 7, ready before the first edge
sel:    wait 0 pin 3        ; until selected
bit:    mov y, osr          ; park the reply's unsent bits
poll:   wait 0 pin 3 timeout ; deselected: to [desel]
        mov osr, pins
        out x, 1            ; X = SCK
        jmp !x poll
        mov osr, y          ; SCK rose: the reply bits back
        in pins, 1          ; sample MOSI
        wait 0 pin 0        ; SCK falls
        jmp !isrf next
        push                ; a whole byte received
        pull                ; the next reply byte
next:   out pins, 1         ; MISO = next bit, while SCK is low
        jmp bit
desel:  mov osr, y          ; CS_N rose: keep the reply for the next transfer
        mov isr, null       ; drop a partial byte
        set x, 1
        in x, 1
        in null, 8
        push                ; RX marker 0x100: end of transfer
        jmp sel
|}
;;

(* Address of [desel:] in [spi_target], its timeout vector. *)
let spi_target_desel = 16

let spi_target_config =
  { Isa.Thread_config.default with
    in_base = 1
  ; out_base = 2
  ; out_count = 1
  ; threshold = 8
  ; timeout = 0
  ; timeout_vector = spi_target_desel
  ; in_msb_first = true
  }
;;

let spi_target_reply_word byte = reverse_byte byte
let spi_target_end_marker = 0x100

(* JTAG controller (IEEE 1149.1): drives TCK, TMS and TDI and samples TDO,
   for any sequence of clocks the host asks for, so the host walks the TAP
   state machine, shifts instructions and reads or writes data registers.

   Pins: P0 = TCK (side-set), P1 = TMS, P2 = TDI (push-pull); P3 = TDO
   (input). Config: [jtag_config]: sideset_base 0, sideset_count 1;
   out_base 1, out_count 2; in_base 3; threshold 16.

   Host protocol, one scan at a time:
     TX word 0 : N - 1, for a scan of N clocks (1 to 65536)
     then      : ceil(N / 8) words of (TMS, TDI) pairs, LSB first: bits
                 2k and 2k + 1 are TMS and TDI for the k-th clock of the
                 word ([jtag_words] builds them)
     RX        : ceil(N / 8) words of TDO, one bit per clock, LSB first,
                 the last word right-justified when N is not a multiple of 8.
   TDO is sampled just before TCK rises, which is when the device holds it
   steady (it changes on the falling edge). TMS and TDI change while TCK is
   low.

   Timing: TCK is high for 2 ticks and low for 3 (more at word boundaries),
   so it runs at core clock / 5 at CLKDIV 1: 2 MHz at 10 MHz. TDO must
   settle within one core clock of TCK falling at CLKDIV 1 (the input
   synchroniser takes the rest); CLKDIV 2 gives it four. *)
let jtag =
  {|
        .side_set 1
next:   pull                side 0     ; X <- clocks - 1
        out x, 16           side 0
word:   pull                side 0     ; up to 8 clocks of (TMS, TDI)
bit:    out pins, 2         side 0     ; TMS and TDI while TCK is low
        in pins, 1          side 1 [1] ; TCK high: the device samples TMS and TDI
        jmp x-- more        side 0     ; TCK falls: the device moves TDO
        push                side 0     ; the scan is done: its last TDO bits
        jmp next            side 0
more:   jmp !osre bit       side 0
        push                side 0     ; 8 TDO bits
        jmp word            side 0
|}
;;

let jtag_config =
  { Isa.Thread_config.default with
    sideset_base = 0
  ; sideset_count = 1
  ; out_base = 1
  ; out_count = 2
  ; in_base = 3
  ; threshold = 16
  }
;;

(* Host-side words for a scan: [tms] and [tdi] give one bit per clock. *)
let jtag_words ~tms ~tdi =
  let n = List.length tms in
  assert (n = List.length tdi && n >= 1 && n <= 65536);
  let pairs = List.zip_exn tms tdi |> List.chunks_of ~length:8 in
  (n - 1)
  :: List.map pairs ~f:(fun chunk ->
    List.foldi chunk ~init:0 ~f:(fun k acc (m, d) ->
      acc lor (Bool.to_int m lsl (2 * k)) lor (Bool.to_int d lsl ((2 * k) + 1))))
;;

(* TDO bits of a scan of [n] clocks from its RX words. *)
let jtag_tdo ~n words =
  List.concat_mapi words ~f:(fun w v ->
    List.init (min 8 (n - (8 * w))) ~f:(fun k -> (v lsr k) land 1 = 1))
;;

(* SWD (Arm Serial Wire Debug) clock engine: drives SWCLK and SWDIO and
   samples SWDIO, one bit per clock, for any number of clocks. The SWD
   protocol itself (line reset, the JTAG-to-SWD switch, request packets,
   parity, ACK, turnaround) is built by the host from these clocks, the way
   a CMSIS-DAP probe or the RP2040's PIO-based probe splits the work: the
   chip owns the timing, the host owns the framing. [host/protocol_emulator.py]
   has the framing (SwdController).

   SWDIO is one wire driven by both sides in turn, so it is open-drain with
   a pull-up: a 1 releases it, which is also how the host lets the target
   drive during turnaround, ACK and read data.

   Pins: P0 = SWCLK (side-set, push-pull), P1 = SWDIO (open-drain, pull-up
   required). Config: [swd_config]: sideset_base 0, sideset_count 1;
   out_base 1, out_count 1; in_base 1; threshold 16.

   Host protocol, per batch of clocks:
     TX word 0 : N - 1, for N clocks (1 to 65536)
     then      : ceil(N / 16) words, bit k = the SWDIO level for the k-th
                 clock of the word (1 = released)
     RX        : ceil(N / 16) words, bit k = SWDIO sampled just before the
                 k-th clock's rising edge (the target drives after a rising
                 edge and samples on one; so does this).
   SWCLK is high 2 ticks and low 3 (more at word boundaries): 2 MHz at
   10 MHz with CLKDIV 1. *)
let swd =
  {|
        .side_set 1
next:   pull                side 0     ; X <- clocks - 1
        out x, 16           side 0
word:   pull                side 0     ; up to 16 clocks of SWDIO bits
bit:    out pins, 1         side 0     ; SWDIO (1 = released) while SWCLK is low
        in pins, 1          side 1 [1] ; SWCLK rises: sample SWDIO just before
        jmp x-- more        side 0     ; SWCLK falls
        push                side 0     ; the batch is done: its last bits
        jmp next            side 0
more:   jmp !osre bit       side 0
        push                side 0     ; 16 sampled bits
        jmp word            side 0
|}
;;

let swd_config =
  { Isa.Thread_config.default with
    sideset_base = 0
  ; sideset_count = 1
  ; out_base = 1
  ; out_count = 1
  ; in_base = 1
  ; threshold = 16
  }
;;

let swd_words bits =
  let n = List.length bits in
  assert (n >= 1 && n <= 65536);
  (n - 1)
  :: List.map (List.chunks_of bits ~length:16) ~f:(fun chunk ->
    List.foldi chunk ~init:0 ~f:(fun k acc b -> acc lor (Bool.to_int b lsl k)))
;;

let swd_sampled ~n words =
  List.concat_mapi words ~f:(fun w v ->
    List.init (min 16 (n - (16 * w))) ~f:(fun k -> (v lsr k) land 1 = 1))
;;

(* 1-Wire (Maxim/Analog Devices; DS18B20 temperature sensors, iButtons):
   the bus engine, at standard speed. A protocol this chip was not designed
   for: it was added as firmware alone, on the finished hardware.

   One wire, open-drain with a pull-up, carries everything. Every exchange
   starts with the host pulling the line low: a reset pulse (480 us or more,
   answered by every device's presence pulse) or a time slot (about 70 us).
   In a slot the host writes a 1 by releasing the line within 15 us, a 0 by
   holding it low for 60 us; it reads by writing a 1 and sampling the line
   15 us after the slot began, while a device sending a 0 holds it low.
   Writes and reads are therefore one operation, and the engine does only
   that: reset pulses, and runs of 1 to 8 slots, each slot both writing a
   bit and sampling the line. ROM commands, the search algorithm and CRC8
   are the host's (OneWire in host/protocol_emulator.py), the same split as
   the SWD engine.

   Timing is in ticks of 1 us: the host sets CLKDIV to the core clock in
   MHz (10 at 10 MHz). The delays follow Maxim's application note 126:
     reset : low 482 us; sample presence 70 us after release; then 413 us
             of recovery before the next exchange can start
     slot  : low 6 us; a 0 stays low to 65 us; sample at 15 us; release;
             recover 11 us. 76 us a slot
   Pins: P0 = DQ (open-drain, pull-up required). Config: [onewire_config]:
   set_base 0 and out_base 0, count 1; in_base 0; threshold 16; CLKDIV.

   Host protocol, one TX word per exchange:
     [0]     1 = a reset pulse; RX: 1 word, bit 0 = the line at the
             presence sample (0: a device answered)
     [3:1]   otherwise N - 1, for N slots (1 to 8)
     [11:4]  the bits to write, first slot in bit 4 (1-Wire sends least
             significant bit first). RX: 1 word, bit k = the line sampled
             in slot k *)
let onewire =
  {|
next:   pull                    ; [0] reset, [3:1] slots - 1, [11:4] bits
        out x, 1
        jmp !x slots
        set pins, 0             ; reset pulse: low 482 us
        set y, 29
rlow:   jmp y-- rlow [15]       ; 30 x 16 us
        set pins, 1             ; release
        set y, 3 [2]
rwait:  jmp y-- rwait [15]      ; 4 x 16 us
        nop [2]
        in pins, 1              ; 70 us after release: presence
        set y, 24
rrec:   jmp y-- rrec [15]       ; 25 x 16 us
        push [9]
        jmp next
slots:  out x, 3                ; X = slots - 1
slot:   set pins, 0 [5]         ; the slot begins: low 6 us
        out pins, 1 [8]         ; a 1 releases the line, a 0 keeps it low
        in pins, 1              ; 15 us into the slot: sample
        set y, 2
swait:  jmp y-- swait [15]      ; 3 x 16 us
        set pins, 1 [9]         ; release (65 us into the slot), recover
        jmp x-- slot
        push
        jmp next
|}
;;

let onewire_config =
  { Isa.Thread_config.default with
    set_base = 0
  ; set_count = 1
  ; out_base = 0
  ; out_count = 1
  ; in_base = 0
  ; threshold = 16
  }
;;

(* The TX word for a reset pulse, and for a run of 1 to 8 slots. *)
let onewire_reset_word = 1

let onewire_slots_word bits =
  let n = List.length bits in
  assert (n >= 1 && n <= 8);
  ((n - 1) lsl 1)
  lor List.foldi bits ~init:0 ~f:(fun k acc b -> acc lor (Bool.to_int b lsl (4 + k)))
;;

(* PS/2 (IBM keyboards and mice): the host side, on both threads. Like
   1-Wire, a protocol this chip was not designed for, added as firmware alone
   on the finished hardware.

   Two open-drain lines with pull-ups, DATA and CLK. The device makes every
   clock pulse, at 10 to 16.7 kHz, in both directions. A frame is 11 bits:
   start (0), 8 data bits least significant first, odd parity, stop (1).
     device to host : the device changes DATA while CLK is high; the host
                      reads it when CLK falls
     host to device : the host holds CLK low for at least 100 us, pulls DATA
                      low (the start bit) and releases CLK. The device then
                      clocks: the host changes DATA while CLK is low, the
                      device reads it when CLK rises. After the stop bit the
                      device pulls DATA low for one more clock, the ACK
   Pins: P0 = DATA, P1 = CLK, both open-drain; P2 push-pull, internal (see
   below). CLKDIV on both threads is the
   core clock in MHz, so a tick is 1 us, as for [onewire].

   The receiver, [ps2_rx], runs on thread 0 and never stops listening: it
   takes DATA at each falling edge of CLK and pushes 11 bits as one word,
     bit 0 start, bits 8:1 the byte, bit 9 parity, bit 10 stop.
   Every wait inside a frame has a timeout (TIMEOUT = 150 ticks; a clock
   phase is 50 us at most), which jumps to [ps2_rx_abandon]: a frame the
   device gave up, or the host's own 100 us of CLK low, is dropped, never
   pushed short.

   The transmitter, [ps2_tx], runs on thread 1. One TX word a byte:
     bits 7:0 the byte, bit 8 its odd parity, bit 9 a 1 (the stop bit, which
     releases DATA): [ps2_tx_word]; threshold 10.
   and one RX word back: 0 = the device acknowledged, 1 = it did not,
   3 = it never clocked (TIMEOUT, 20 ms; both lines released).

   The threads coordinate through a pin. A device counts its frame as sent
   once CLK has fallen for the 11th bit, and re-sends it if the host
   inhibits any earlier; so an inhibit that lands late in a frame, after
   the receiver has its 11 bits but before the device is done, would
   deliver a byte twice. The receiver therefore holds P2 (push-pull, by
   side-set, wired to nothing) low from a frame's first falling edge until
   it has pushed or abandoned it, and the transmitter waits for P2 to be
   high before it inhibits. A thread reads another's output with no delay,
   so the inhibit can land no later than a frame's second microsecond,
   where the device simply starts again.

   The receiver abandons the frame the
   inhibit looked like, then hears the device clock the host's byte and
   pushes that too, with the ACK where the stop bit would be: so the host
   reads back what was on the wire. For that the transmitter changes DATA
   3 us after CLK falls, after the receiver's sample (1 or 2 us after). *)
let ps2_rx =
  {|
        .side_set 1
idle:   wait 1 pin 1            side 1 ; CLK high: the bus is free, or a frame is over
        wait 0 pin 1            side 1 ; CLK falls: a frame begins
        jmp samp                side 0 ; P2 low from here: a frame is under way
next:   wait 1 pin 1 timeout    side 0 ; the rest of the clock pulse...
        wait 0 pin 1 timeout    side 0 ; ...and the next falling edge, or give up
samp:   in pins, 1              side 0 ; DATA at the falling edge
        jmp !isrf next          side 0
        push                    side 0 ; 11 bits
        jmp idle                side 1
gone:   mov isr, null           side 1 ; timeout vector: drop what was shifted in
        jmp idle                side 1
|}
;;

let ps2_rx_abandon = 9

(* PS/2: the transmitter, on thread 1. Pins, the TX word, the result word
   and how it shares the bus with the receiver are described at [ps2_rx]
   (examples/ps2_rx.s). Config: [Ps2.tx_config]. *)
let ps2_tx =
  {|
next:   pull                    ; [7:0] byte, [8] odd parity, [9] 1
        wait 1 pin 2            ; not while the receiver is inside a frame
        set pins, 1             ; CLK low, DATA released: inhibit the device
        set y, 12
inh:    jmp y-- inh [15]        ; 13 x 16 us = 208 us
        set pins, 0 [5]         ; DATA low too: the start bit, 6 us before...
        set pins, 2             ; ...CLK is released: request to send
bit:    wait 0 pin 1 timeout [2] ; the device clocks; CLK falls. 3 us on,
        out pins, 1             ; the next bit, while CLK is low
        wait 1 pin 1 timeout
        jmp !osre bit           ; 8 data bits, parity, stop (DATA released)
        wait 0 pin 1 timeout    ; the device's ACK clock
        in pins, 1              ; DATA: 0 = acknowledged
        push
        wait 1 pin 1 timeout
        jmp next
dead:   set pins, 3             ; timeout vector: release both lines
        set x, 3
        in x, 2
        push                    ; 3 = the device never clocked
        jmp next
|}
;;

let ps2_tx_dead = 16

let ps2_tx_word byte =
  let ones = Int.popcount (byte land 0xFF) in
  (byte land 0xFF) lor (Bool.to_int (ones % 2 = 0) lsl 8) lor (1 lsl 9)
;;

(* Both threads in one image: the receiver at 0, the transmitter after it. *)
module Ps2 = struct
  let rx_origin = 0
  let rx = Asm.assemble ~origin:rx_origin ps2_rx
  let tx_origin = rx_origin + Array.length rx
  let tx = Asm.assemble ~origin:tx_origin ps2_tx
  let image = Asm.link [ rx_origin, rx; tx_origin, tx ]

  (* [mhz]: the core clock, so that a tick is 1 us. *)
  let rx_config ~mhz =
    { Isa.Thread_config.default with
      start = rx_origin
    ; in_base = 0
    ; sideset_base = 2
    ; sideset_count = 1
    ; threshold = 11
    ; timeout = 150
    ; timeout_vector = rx_origin + ps2_rx_abandon
    ; clkdiv = mhz
    }
  ;;

  let tx_config ~mhz =
    { Isa.Thread_config.default with
      start = tx_origin
    ; set_base = 0
    ; set_count = 2
    ; out_base = 0
    ; out_count = 1
    ; in_base = 0
    ; threshold = 10
    ; timeout = 20_000
    ; timeout_vector = tx_origin + ps2_tx_dead
    ; clkdiv = mhz
    }
  ;;

  (* P0 and P1 open-drain, P2 push-pull, the rest inputs. *)
  let mode_bits = 0b01_10_10

  (* The byte in a word the receiver pushed, if the frame is well formed:
     start 0, odd parity, stop 1. *)
  let byte_of_frame w =
    let byte = (w lsr 1) land 0xFF in
    let parity = (w lsr 9) land 1 in
    if w land 1 = 0 && (w lsr 10) land 1 = 1 && (Int.popcount byte + parity) % 2 = 1
    then Some byte
    else None
  ;;
end

(* CAN (ISO 11898 classical CAN, through a transceiver): a node, on the two
   threads and the bit sampler. It sends data frames, receives every other
   node's and acknowledges them. Firmware alone, 11-bit identifiers.

   What it leaves out: error frames and the error counters behind them (it
   stays silent about a frame it finds wrong, as a node in the standard's
   error-passive state does, and simply does not acknowledge it); overload
   frames; extended identifiers, whose frames it neither receives nor
   acknowledges; answering remote frames, which is the host's business.

   Pins: P0 = RXD (input, through the synchroniser), P1 = TXD (push-pull;
   0 is dominant). P2 and P3 are taken: the sampler listens to P0 and shows
   what it recovers there, two pins on, so that P0 is still the line itself
   for the transmitter. A bit is 20 ticks for both threads and 20 samples
   for the sampler: one CLKDIV for all three, the core clock / (20 x bit
   rate): 4 for 125 kbit/s at 10 MHz. [Can.sampler] has the sampler's
   settings: every edge restarts its phase, the bit is taken 13 samples
   on, runs of equal bits are kept time through, and stuff bits are taken
   out, so the receiver sees a frame's bits and nothing else.

   The receiver, [can_rx], on thread 0. A pulse lasts one sample, which is
   one tick of this thread, so each `wait 1 pin 3` meets the next bit. The
   CRC register follows IN: every bit of the frame goes through it, and
   after the last bit of the CRC it holds 0 if the frame is good.

   It waits for a dominant bit, the start of a frame, and takes the 14 bits
   ID, RTR, IDE, r0. In r0, which is dominant in every frame, it looks at
   TXD: low means thread 1 is sending this very frame (it cannot still be
   low after losing arbitration, which is over by then), and a node does
   not receive or acknowledge its own frame. Then the DLC, as many bytes as
   it says (none in a remote frame; eight for 8 and above), and the 15 bits
   of the CRC. If the CRC register holds 0, it drives TXD low for the ACK
   slot: from 7 ticks after the pulse of the CRC delimiter, which is the
   end of that bit or a tick past it, for 20 ticks.
   After its own frame, after an extended one, and when it starts, it
   waits for the line to stay recessive for ten bit times before it takes
   a dominant bit for a start of frame. (After a frame with a wrong CRC it
   does not wait: the next frame may come eleven bit times after that
   one's last dominant bit, which can be five bits before its end. If the
   next dominant bit is another node's ACK or an error flag instead, what
   follows it reads as an extended frame or one more bad one.) That is a wait on RXD itself with
   TIMEOUT = 200 ticks, and [Can.rx_idle] is its vector: the recovered
   bits would not do, since with the stuff bits gone a frame's data can
   be recessive for any number of them.

   RX words for a frame: the 14 bits ID, RTR, IDE, r0; then DLC, data and
   CRC, 15 bits to a word, the last word short, and an empty word after it
   when they fill their words exactly; then 0xFFFF if the frame was good
   and acknowledged, 0xFFFE if not. Every other word is below 0x8000, so
   the two marks cannot be taken for data ([Can.rx_frames]).

   The transmitter, [can_tx], on thread 1, is described below. *)
let can_rx =
  {|
integ:  wait 1 pin 0            ; the line itself recessive...
        wait 0 pin 0 timeout    ; ...and for ten bit times: between frames
        jmp integ               ; it fell first: again
idle:   wait 1 pin 2            ; timeout vector. (An ACK may still show)
        wait 0 pin 2            ; a dominant bit: the start of a frame
        mov crc, null
        mov isr, null
        set y, 13
h:      wait 1 pin 3
        in pins, 1
        jmp y-- h               ; ID, RTR, IDE, r0
        mov osr, pins           ; r0 is on the bus now, dominant: whose?
        out null, 1
        out y, 1                ; TXD
        jmp !y integ            ; thread 1's: not received, not acknowledged
        mov osr, isr
        out null, 1             ; r0
        out x, 1                ; IDE
        jmp !x std
        jmp integ               ; an extended frame: not for this receiver
std:    out x, 1                ; RTR, kept in X
        push                    ; the first word
        set y, 3
d:      wait 1 pin 3
        in pins, 1
        jmp y-- d
        mov y, isr              ; the DLC
        jmp !x data
        jmp crc                 ; a remote frame has no data
data:   mov osr, isr
        out null, 3
        out x, 1                ; the DLC's top bit: 8 and above, 8 bytes
        jmp !x byte
        set y, 8
byte:   jmp y-- more
        jmp crc
more:   set x, 7
b:      wait 1 pin 3
        in pins, 1
        jmp x-- b
        jmp byte
crc:    set y, 14
c:      wait 1 pin 3
        in pins, 1
        jmp y-- c
        mov x, crc              ; 0: nothing left over, the frame is good
        wait 1 pin 3            ; the CRC delimiter
        jmp !x ack
        push                    ; bad: the bits left, then 0xFFFE
        jmp y-- bad
bad:    in y, 16
        jmp idle                ; the next dominant bit may be a new frame
ack:    nop [4]                 ; to the end of the delimiter
        set pins, 0 [15]        ; the ACK slot, one bit long
        nop [3]
        set pins, 1
        push                    ; the bits left, then 0xFFFF
        in y, 16
        jmp idle
|}
;;

(* CAN: the transmitter, on thread 1, with the framing on the chip: it
   stuffs the bits, computes the CRC, arbitrates and reads the ACK slot.
   Config: [Can.tx_config].

   A bit is 20 ticks here (the receiver's is 10, so this thread's CLKDIV is
   half the receiver's). Ticks are counted from the instruction that drives
   a bit, tick 0; the next bit is driven at tick 20, along every path.

   TX words: N - 1, then the N bits from the identifier to the end of the
   data, as they are before stuffing and with no CRC, 15 to a word, the
   first in bit 0 ([Can.tx_words]). Both must be in the FIFO before the bus
   is looked at, so the first bit never waits for the host; after that a
   word is needed every 15 bit times. One frame at a time: the next one's
   words must not be there until this one has reported.

   Stuffing. The last level sent is which of the two loops the thread is
   in, [z] after a dominant bit and [o] after a recessive one. The length
   of the run is the ISR's shift count: 11 after the first bit of a run,
   one more for each equal bit, and at 15, the threshold, the ISR counts as
   full: five equal bits, so the next bit is their opposite and is not
   taken from the OSR. The CRC register follows OUT, so it sees every bit
   of the frame and no stuff bit.

   The CRC. When Y runs out a field has ended. The 15 bits a word holds
   never end with the data (18 + 8 n is not a multiple of 15 for n up to
   8), so the OSR not empty means the data has just ended: the CRC
   register is moved to the OSR and goes out through the same loops, bit
   15 of it never sent. The OSR empty means that was the CRC.

   Arbitration. Fourteen ticks into every recessive bit it has sent, stuff
   bits included, the thread reads RXD. (One bit goes unread: a fifth
   recessive bit that is also the last of the data or of the CRC, where
   arbitration is long over.) Dominant: another node is driving,
   and it stops at once, takes the rest of the frame's bits from the FIFO
   unsent, and reports. The wait with TIMEOUT = 0 is that branch;
   [can_tx_lost] is the vector, used while waiting for an idle bus as well,
   which X being 0 tells apart. A wait that times out does not change
   PAGE, so the vector sets it.

   One RX word reports:
     0   a receiver acknowledged the frame
     1   the frame went out and nobody acknowledged it
     2   stopped: arbitration lost, or the bus dominant under a recessive
         bit. Send it again. *)
let can_tx =
  {|
next:   pull                    ; N - 1
        mov isr, osr            ; kept in the ISR while the bus is watched
        pull                    ; the first 15 bits, here before the frame starts
        set x, 0                ; X = 0 marks "waiting for the bus"
quiet:  set y, 24               ; the bus recessive for 11 bit times: 25 looks
q:      wait 1 pin 0 timeout [7]
        jmp y-- q
        wait 1 pin 0 timeout    ; a last look, then at once
        mov pins, x             ; 0: the start-of-frame bit (X is 0)
        mov y, isr              ; 1: N - 1
        mov crc, null           ; 2: the CRC from zero
        mov isr, null           ; 3
        in null, 11             ; 4: a run of one dominant bit
        set page, 1 [11]        ; 5..16
        jmp zo                  ; 17
        .page 0
end0:   jmp !osre de0           ; 7: a field has ended, on a dominant bit
        jmp tail                ; 8: it was the CRC
de0:    mov osr, crc            ; 8: it was the data. The CRC goes out next
        set y, 14 [6]           ; 9..15
        set page, 1             ; 16
        jmp zo                  ; 17
        .page 0
end1:   jmp !osre de1           ; 7: the same, on a recessive bit
        jmp tail
de1:    mov osr, crc            ; 8
        set y, 14 [2]           ; 9..11
        set page, 1             ; 12
        jmp ow                  ; 13: this bit is checked like any other
        .page 0
tail:   nop [10]                ; 9..19
        set pins, 1             ; 0: the CRC delimiter
        nop [15]                ; 1..16
        nop [3]                 ; 17..20: the ACK slot begins
        nop [12]                ; 1..13
        mov isr, null           ; 14
        in pins, 1              ; 15: RXD in the ACK slot
        push                    ; 0 if a receiver drove it
        jmp next
lost:   set page, 0             ; timeout vector: PAGE may be either
        jmp !x quiet            ; waiting for the bus: count again
d:      out null, 1             ; mid-frame: the rest of its bits, unsent
        jmp y-- d
        set x, 2
        mov isr, null
        in x, 16
        push
        jmp next
        .align
z:      nop [12]                ; 5..17: the last bit sent was dominant
zo:     out x, 1 [1]            ; 18..19: the next bit; the CRC takes it
        mov pins, x             ; 0
        jmp !x zs               ; 1
        mov isr, null           ; 2: recessive now, a run of one
        in null, 11             ; 3
        jmp y-- o               ; 4
        set page, 0             ; 5
        jmp end1                ; 6
        .page 1
zs:     in null, 1              ; 2: one more dominant bit
        jmp !isrf zc            ; 3
        mov isr, null [13]      ; 4..17: five. A recessive stuff bit is next
        in null, 11 [1]         ; 18..19
        set pins, 1             ; 0
        set x, 1 [2]            ; 1..3: X says what is on TXD, for the vector
        jmp y-- o               ; 4
        set page, 0             ; 5
        jmp end1                ; 6
        .page 1
zc:     jmp y-- z               ; 4
x0:     set page, 0             ; 5
        jmp end0                ; 6
        .page 1
o:      nop [8]                 ; 5..13: the last bit sent was recessive
ow:     wait 1 pin 0 timeout [3] ; 14..17: so the bus must be recessive too
        out x, 1 [1]            ; 18..19
        mov pins, x             ; 0
        jmp !x oz               ; 1
        in null, 1              ; 2: one more recessive bit
        jmp !isrf oc            ; 3
        jmp y-- os              ; 4: five. A dominant stuff bit is next
        mov isr, null [12]      ; 5..17: and the field ends with it
        in null, 11 [1]         ; 18..19
        set pins, 0             ; 0
        jmp x0 [3]              ; 1..4
os:     mov isr, null [8]       ; 5..13
        wait 1 pin 0 timeout [3] ; 14..17
        in null, 11 [1]         ; 18..19
        set pins, 0             ; 0
        jmp z [3]               ; 1..4
oz:     mov isr, null           ; 2: dominant now, a run of one
        in null, 11             ; 3
        jmp y-- z               ; 4
        set page, 0             ; 5
        jmp end0                ; 6
        .page 1
oc:     jmp y-- o               ; 4
        set page, 0             ; 5
        jmp end1                ; 6
|}
;;

module Can = struct
  (* The transmitter first: its two pages are the image's first two. The
     receiver is in a page of its own. *)
  let tx_origin = 0
  let tx = Asm.assemble ~origin:tx_origin can_tx
  let rx_origin = 2 * Isa.page_size
  let rx = Asm.assemble ~origin:rx_origin can_rx
  let image = Asm.link [ tx_origin, tx; rx_origin, rx ]

  (* The transmitter's timeout vector, and the receiver's. *)
  let tx_lost ?(origin = tx_origin) source = Asm.label ~origin source "lost"
  let rx_idle ?(origin = rx_origin) source = Asm.label ~origin source "idle"

  (* The CRC register's polynomial for CRC-15/CAN: 0x4599 with its 15 bits
     reversed, since the register shifts right. Bit 0 is then the CRC's
     most significant bit, the first sent. *)
  let crc_poly = List.fold (List.range 0 15) ~init:0 ~f:(fun acc k -> acc lor (((0x4599 lsr k) land 1) lsl (14 - k)))

  (* [clkdiv]: core clock / (20 x bit rate), for both threads and the
     sampler. *)
  let rx_config ~clkdiv =
    { Isa.Thread_config.default with
      start = rx_origin
    ; in_base = 2
    ; in_msb_first = true
    ; threshold = 15
    ; autopush = true
    ; set_base = 1
    ; set_count = 1
    ; clkdiv
    ; crc_poly
    ; crc_init = 0
    ; crc_in = true
    ; timeout = 200
    ; timeout_vector = rx_idle can_rx
    }
  ;;

  let tx_config ~clkdiv =
    { Isa.Thread_config.default with
      start = tx_origin
    ; out_base = 1
    ; out_count = 1
    ; set_base = 1
    ; set_count = 1
    ; in_base = 0
    ; threshold = 15
    ; autopull = true
    ; timeout = 0
    ; timeout_vector = tx_lost can_tx
    ; clkdiv
    ; crc_poly
    ; crc_init = 0
    }
  ;;

  (* The sampler: RXD on pin 0, 20 samples of [clkdiv] cycles to the bit,
     the bit taken 13 samples after an edge, never losing the carrier,
     stuff bits after five equal bits taken out, shown on pins 2 and 3. *)
  let sampler ~clkdiv =
    { Isa.Sampler_config.off with
      enable = true
    ; pin = 0
    ; misses = 7
    ; blank = 0
    ; sample = 13
    ; wrap = 19
    ; prescale = clkdiv
    ; shift = 2
    ; stuff = 5
    }
  ;;

  (* The transmitter's RX word. *)
  let acknowledged = 0
  let not_acknowledged = 1
  let stopped = 2

  (* P1 push-pull, the rest inputs. *)
  let mode_bits = 0b01_00

  (* CRC-15/CAN: polynomial 0x4599, over the bits from the start of frame
     to the end of the data, before stuffing. *)
  let crc15 bits =
    List.fold bits ~init:0 ~f:(fun crc b ->
      let top = (crc lsr 14) land 1 in
      let crc = (crc lsl 1) land 0x7FFF in
      if top lxor b = 1 then crc lxor 0x4599 else crc)
  ;;

  let msb_first ~width v = List.init width ~f:(fun k -> (v lsr (width - 1 - k)) land 1)

  (* A frame as bits on the wire (1 is recessive), from [body], which is
     its bits from the start-of-frame bit to the end of the data: the CRC
     after them, a stuff bit after every five equal bits up to the end of
     the CRC, then the CRC delimiter, the ACK slot (sent recessive) and the
     ACK delimiter. [crc] is a CRC to send in place of the right one. *)
  let wire_bits ?crc body =
    let body = body @ msb_first ~width:15 (Option.value crc ~default:(crc15 body)) in
    let stuffed, _, _ =
      List.fold body ~init:([], -1, 0) ~f:(fun (acc, last, run) b ->
        let run = if b = last then run + 1 else 1 in
        if run = 5 then (1 - b) :: b :: acc, 1 - b, 1 else b :: acc, b, run)
    in
    List.rev stuffed @ [ 1; 1; 1 ]
  ;;

  (* A data frame with an 11-bit identifier, or with [rtr] the remote frame
     that asks for it ([dlc] is then what it carries where the length
     goes). *)
  let frame_bits ?(rtr = false) ?dlc ~id ~data () =
    let n = List.length data in
    assert (id >= 0 && id < 0x800 && n <= 8);
    wire_bits
      (([ 0 ] @ msb_first ~width:11 id)
       @ [ Bool.to_int rtr; 0; 0 ]
       @ msb_first ~width:4 (Option.value dlc ~default:n)
       @ List.concat_map data ~f:(msb_first ~width:8))
  ;;

  (* The transmitter's words for a data frame: the bits from the identifier
     to the end of the data, 15 to a word. The start-of-frame bit, the
     stuffing and the CRC are the chip's. *)
  let tx_words ~id ~data =
    let n = List.length data in
    assert (id >= 0 && id < 0x800 && n <= 8);
    let bits =
      msb_first ~width:11 id @ [ 0; 0; 0 ] @ msb_first ~width:4 n @ List.concat_map data ~f:(msb_first ~width:8)
    in
    (List.length bits - 1)
    :: List.map (List.chunks_of bits ~length:15) ~f:(fun chunk ->
      List.foldi chunk ~init:0 ~f:(fun k acc b -> acc lor (b lsl k)))
  ;;

  (* The receiver's marks after a frame. *)
  let good = 0xFFFF
  let bad = 0xFFFE

  (* The frames in the receiver's RX words: for each, its identifier, its
     data and whether it is a remote frame, or [None] for one the receiver
     marked bad (or whose words do not fit a frame, which a good one's
     always do). Words after the last mark are a frame still arriving. *)
  let rx_frames words =
    let value bits = List.fold bits ~init:0 ~f:(fun acc b -> (acc lsl 1) lor b) in
    let frame words =
      match words with
      | head :: rest when head < 0x4000 ->
        let id = head lsr 3
        and rtr = (head lsr 2) land 1 = 1 in
        (match rest with
         | first :: _ ->
           let dlc = first lsr 11 in
           let n = if rtr then 0 else Int.min dlc 8 in
           let total = 4 + (8 * n) + 15 in
           let full = total / 15
           and short = total % 15 in
           if List.length rest <> full + 1 || List.exists rest ~f:(fun w -> w >= 0x8000)
           then None
           else (
             let bits =
               List.concat_mapi rest ~f:(fun k w -> msb_first ~width:(if k < full then 15 else short) w)
             in
             let data = List.sub bits ~pos:4 ~len:(8 * n) in
             Some (id, List.map (List.chunks_of data ~length:8) ~f:value, rtr))
         | [] -> None)
      | _ -> None
    in
    let rec go acc current = function
      | [] -> List.rev acc
      | w :: rest when w = good -> go (frame (List.rev current) :: acc) [] rest
      | w :: rest when w = bad -> go (None :: acc) [] rest
      | w :: rest -> go acc (w :: current) rest
    in
    go [] [] words
  ;;
end

(* Low-speed USB engine (1.5 Mbit/s, so a 12 MHz core clock: 8 clocks per
   bit). It runs commands from its TX FIFO: send a packet, or receive one.
   Everything above the wire (SYNC, PID, CRC5, CRC16, bit stuffing, NRZI)
   is the host's ([Usb_model], and UsbHost in the board driver), the split
   RP2040 PIO-USB uses too; the engine owns the bit timing, EOP, the bus
   turnaround and clock recovery, which the host is far too slow for.

   The chip cannot release a push-pull pin by itself (pin modes are the
   host's), so it drives the bus through a standard USB 1.1 transceiver in
   its VO/FSE0 mode, as FPGA and microcontroller USB cores do: VO is the
   differential data (1 = D+ high = K at low speed), FSE0 forces SE0, OE_N
   enables the drivers, and VP / VM are the transceiver's single-ended
   receivers (D+ and D-).

   Pins: P0 = VP, P1 = VM (inputs, through the synchroniser); P2 = VO,
   P3 = FSE0, P4 = OE_N (push-pull; FSE0 and OE_N by side-set, value bit 0
   is FSE0). Config: [usb_config].

   Commands (TX FIFO):
     send    : N - 1 (bit 15 clear), for N line states (the packet without
               its EOP), then ceil(N / 16) words, bit k = VO for the k-th
               bit time ([usb_send_words]). The engine waits until the bus
               has been idle for at least two bit times, sends the packet at
               exactly 8 clocks per bit, word boundaries included, adds EOP
               (two bit times of SE0, one of J) and releases the bus.
     receive : [usb_receive] (bit 15 set). The engine waits for a packet
               (the first K of SYNC), records the line level of every bit
               (1 = K) until EOP, and pushes them 16 to a word, first in
               bit 0, the last word ending with a single 1 after the last
               bit ([usb_levels] reads them back). It waits as long as it
               takes: a host that gets no answer stops and restarts the
               thread.

   Receive timing: in each bit the engine waits for the edge that would
   leave the current level (VP falling on K, VM falling on J) with a timed
   wait of TIMEOUT = 2. An edge re-aligns it: two clocks after the edge is
   seen it samples both pins, so SE0 (EOP) is told from the new level. No
   edge: the timeout vector samples again one bit time on. Every sample is
   two to three clocks after the latest edge the synchroniser shows, which
   keeps it inside the bit whatever the sender's clock does between edges
   (bit stuffing guarantees one at least every seven bits).

   Turnaround: before sending, the bus is idle for 37 clocks after one of
   the engine's own packets and about 23 after a received one: 2 to 7.5 bit
   times, as USB 1.1 requires (7.1.18). *)
let usb =
  {|
        .side_set 2
next:   pull                side 2     ; a command; bus released
        out x, 15           side 2     ; X <- line states - 1
        out y, 1            side 2     ; bit 15: receive
        jmp !y send         side 2
        set y, 2            side 2     ; receive. Y = J, as {VM, VP}
        wait 1 pin 0        side 2     ; until the first K of SYNC
        jmp tok             side 2
tok:    mov osr, pins       side 2     ; the line went K (or SE0):
        out x, 2            side 2     ; X <- {VM, VP}: K 1, J 2, SE0 0
        jmp !x eop          side 2
        in x, 1             side 2     ; record VP
        jmp !isrf kw        side 2
        push                side 2
kw:     wait 0 pin 0 timeout side 2    ; on K, until VP falls
        jmp toj             side 2
toj:    mov osr, pins       side 2     ; the line went J (or SE0)
        out x, 2            side 2
        jmp !x eop          side 2
        in x, 1             side 2
        jmp !isrf jw        side 2
        push                side 2
        jmp jw              side 2
tmo:    mov osr, pins       side 2     ; timeout vector: no edge for a bit,
        out x, 2            side 2     ; the same level again
        in x, 1             side 2
        jmp !isrf same      side 2
        push                side 2
same:   jmp x!=y kw         side 2     ; still K; still J falls through, so
jw:     wait 0 pin 1 timeout side 2    ; both reach their wait in the same
        jmp tok             side 2     ; clocks. On J, until VM falls
eop:    set x, 1            side 2
        in x, 1             side 2     ; a 1 after the last bit marks the end
        push                side 2
        jmp next            side 2
send:   set y, 9            side 2     ; bus idle first: two bit times at
idle:   jmp y-- idle        side 2 [2] ; least after a received packet's EOP
        pull                side 2     ; the first 16 line states
        jmp bit             side 2
more:   jmp !osre pad       side 0
        pull                side 0 [1] ; word boundary, in the same 8 clocks
bit:    out pins, 1         side 0 [3] ; VO for this bit time, drivers on
        jmp x-- more        side 0
        nop                 side 0 [2] ; the last bit's 8 clocks
        set x, 4            side 1     ; EOP: SE0 for two bit times,
se0:    jmp x-- se0         side 1 [2]
        set pins, 0         side 0 [3] ; then J (VO = 0) for one,
        nop                 side 0 [3]
        jmp next            side 2     ; then release the bus
pad:    jmp bit             side 0 [1]
|}
;;

(* The timeout vector and the engine's idle point, relative to its origin
   (test_usb checks them against the assembled program). *)
let usb_tmo = 22
let usb_idle = 0

let usb_config ~origin =
  { Isa.Thread_config.default with
    start = origin
  ; in_base = 0
  ; out_base = 2
  ; out_count = 1
  ; set_base = 2
  ; set_count = 1
  ; sideset_base = 3
  ; sideset_count = 2
  ; threshold = 16
  ; timeout = 2
  ; timeout_vector = origin + usb_tmo
  }
;;

let usb_receive = 0x8000

(* Host words to send one packet, from its line states without the EOP (J
   and K only): VO = 1 for K. *)
let usb_send_words (lines : Usb_model.line list) =
  let n = List.length lines in
  assert (n >= 1 && n <= 0x8000);
  (n - 1)
  :: List.map (List.chunks_of lines ~length:16) ~f:(fun chunk ->
    List.foldi chunk ~init:0 ~f:(fun k acc (l : Usb_model.line) ->
      match l with
      | K -> acc lor (1 lsl k)
      | J -> acc
      | Se0 -> invalid_arg "usb_send_words: SE0 is the firmware's"))
;;

(* The line levels a receive recorded, from its words (the last carries the
   end marker). *)
let usb_levels words : Usb_model.line list =
  match List.rev words with
  | [] -> []
  | last :: earlier_rev ->
    (* No marker (a garbled receive): every bit, which will not decode. *)
    let top = if last = 0 then 16 else Int.floor_log2 last in
    let bits w n = List.init n ~f:(fun k -> (w lsr k) land 1 = 1) in
    List.concat_map (List.rev earlier_rev) ~f:(fun w -> bits w 16) @ bits last top
    |> List.map ~f:(fun b -> if b then Usb_model.K else Usb_model.J)
;;

(* Two protocols at once, one per thread, from one shared memory image:
   [spi_fast] on thread 0 (P0 SCK, P1 MOSI, P2 MISO, P3 CS_N) and [uart_tx]
   on thread 1 (P4 TX). Each program keeps its own host protocol on its own
   thread's FIFOs; neither knows the other exists. The UART program is
   assembled to run from just after the SPI one. *)
module Two_protocols = struct
  let spi_origin = 0
  let spi = Asm.assemble ~origin:spi_origin spi_fast
  let uart_origin = spi_origin + Array.length spi
  let uart = Asm.assemble ~origin:uart_origin uart_tx
  let image = Asm.link [ spi_origin, spi; uart_origin, uart ]

  let spi_config =
    { Isa.Thread_config.default with
      start = spi_origin
    ; sideset_base = 0
    ; sideset_count = 1
    ; out_base = 1
    ; out_count = 3
    ; in_base = 2
    ; threshold = 8
    }
  ;;

  let uart_config =
    { Isa.Thread_config.default with
      start = uart_origin
    ; out_base = 4
    ; out_count = 1
    ; set_base = 4
    ; set_count = 1
    ; threshold = 8
    }
  ;;

  (* P0, P1, P3, P4 push-pull; P2 (MISO) and the rest inputs. *)
  let mode_bits = 0b01_01_00_01_01

  (* MISO read directly; see [spi_fast]. *)
  let sync_bypass = 1 lsl 2
end

(* An I2C-to-SPI bridge with no host in the data path: [i2c] on thread 0
   reads a sensor, CHAIN carries each byte it pushes straight into thread
   1's TX FIFO, and [spi_fast] on thread 1 sends it out. One SPI transfer
   (CS low to CS high) mirrors one I2C read byte for byte, address byte
   first, ending on the byte the controller NACKed. The host only queues the
   I2C read commands, and drains the SPI device's replies from thread 1's
   RX FIFO (or the SPI thread stalls once it has four).

   Pins: P0 SDA, P1 SCL (open-drain); P2 SCK, P3 MOSI, P4 MISO, P5 CS_N
   (push-pull, MISO input). [spi_fast] is position-independent apart from
   its config, so it moves to P2..P5 by changing its bases. *)
module Bridge = struct
  let i2c_origin = 0
  let i2c_program = Asm.assemble ~origin:i2c_origin i2c
  let spi_origin = i2c_origin + Array.length i2c_program
  let spi = Asm.assemble ~origin:spi_origin spi_fast
  let image = Asm.link [ i2c_origin, i2c_program; spi_origin, spi ]
  let i2c_config = { i2c_config with start = i2c_origin }

  let spi_config =
    { Isa.Thread_config.default with
      start = spi_origin
    ; sideset_base = 2
    ; sideset_count = 1
    ; out_base = 3
    ; out_count = 3
    ; in_base = 4
    ; threshold = 8
    }
  ;;

  (* P0, P1 open-drain; P2, P3, P5 push-pull; P4 input. *)
  let mode_bits = 0b01_00_01_01_10_10

  (* MISO (P4) read directly; see [spi_fast]. I2C goes through the
     synchroniser. *)
  let sync_bypass = 1 lsl 4

  (* Host words for one I2C read of [count] bytes from [address]. *)
  let read_command ~address ~count =
    i2c_write_word ~stop:false ((address lsl 1) lor 1)
    :: List.init count ~f:(fun i -> i2c_read_word ~last:(i = count - 1))
  ;;
end

(* Low-speed USB host, as the board uses it: the engine [usb] on one
   thread and [echo] on the other relaying through CHAIN (thread 0's RX
   FIFO into thread 1's TX FIFO), so the FIFOs of both threads are one
   buffer of 13 words, on whichever side of the engine needs it. The host
   always writes commands to thread 0 and reads results from thread 1:
   - [Tx_buffered]: echo on thread 0, the engine on thread 1. The buffer is
     before the engine: for sending (a SETUP token and its 8-byte DATA0
     packet are 10 words), loaded with the engine stopped and then started
     with one CTRL write, so the packets go out at full speed however
     slowly the host fed them.
   - [Rx_buffered]: the engine on thread 0, echo on thread 1. The buffer is
     after the engine: for receiving (an 8-byte data packet is about 7
     words), so a slow host loses nothing.
   CHAIN moves words whether or not a thread runs, and a re-enabled thread
   starts again at its START. *)
module Usb_host = struct
  let relay_origin = 0
  let relay = Asm.assemble ~origin:relay_origin echo
  let engine_origin = relay_origin + Array.length relay
  let engine = Asm.assemble ~origin:engine_origin usb
  let image = Asm.link [ relay_origin, relay; engine_origin, engine ]
  let relay_config = { Isa.Thread_config.default with start = relay_origin }
  let engine_config = usb_config ~origin:engine_origin

  type layout =
    | Tx_buffered
    | Rx_buffered

  let engine_thread = function
    | Tx_buffered -> 1
    | Rx_buffered -> 0
  ;;

  let configs = function
    | Tx_buffered -> [ relay_config; engine_config ]
    | Rx_buffered -> [ engine_config; relay_config ]
  ;;

  (* P2, P3, P4 push-pull; the rest inputs. *)
  let mode_bits = 0b01_01_01_00_00
end

(* Full-duplex UART: [uart_tx] on thread 0 sending on P0, [uart_rx] on
   thread 1 receiving on P1, one memory image. *)
module Uart_duplex = struct
  let tx = Asm.assemble uart_tx
  let rx_origin = Array.length tx
  let rx = Asm.assemble ~origin:rx_origin (uart_rx ~pin:1)
  let image = Asm.link [ 0, tx; rx_origin, rx ]

  let tx_config =
    { Isa.Thread_config.default with
      out_base = 0
    ; out_count = 1
    ; set_base = 0
    ; set_count = 1
    ; threshold = 8
    }
  ;;

  let rx_config =
    { Isa.Thread_config.default with
      start = rx_origin
    ; in_base = 1
    ; threshold = 9
    ; timeout = 0
    ; timeout_vector = rx_origin + uart_rx_bad
    }
  ;;

  (* P0 push-pull (TX); P1 input (RX). *)
  let mode_bits = 0b00_01

  (* Host words to start each side at [divisor] cycles per bit. *)
  let tx_setup ~divisor = [ divisor - 4 ]
  let rx_setup ~divisor = [ divisor - 4; uart_rx_half ~divisor ]
end

(* I2S transmitter (Philips I2S, the bus between audio chips): the chip
   makes the bit clock and the word select and shifts out 16-bit stereo
   samples, most significant bit first.

   Pins: P0 = SCK and P1 = WS (side-set), P2 = SD, all push-pull. Config:
   [i2s_tx_config]: sideset_base 0, sideset_count 2; out_base 2,
   out_count 1; threshold 16; out_msb_first; start = [i2s_tx_start].

   Host protocol: TX words alternate left sample, right sample.

   On the wire, as the standard has it: SD and WS change while SCK is low
   and are read on its rising edge; WS is 0 for the left sample and 1 for
   the right, and changes one bit early, with the last bit of the sample
   before. So each sample's bits 15 to 1 go out under its own WS level and
   bit 0 under the next one's.

   Timing: SCK is 2 ticks low and 2 high, core clock / 4: 2.5 MHz at
   10 MHz, a 78.125 kHz sample rate; CLKDIV slows it. The fetch of the next
   sample fits inside the last bit, so the clock never stretches while the
   host keeps up. When the TX FIFO is empty the thread stalls with SCK low
   and the bus simply pauses. *)
let i2s_tx =
  {|
        .side_set 2
lbit:   out pins, 1      side 0 [1]   ; left bits 15..1: WS 0, SCK low
        jmp x-- lbit     side 1 [1]   ; SCK high
        out pins, 1      side 2       ; left bit 0, with WS already 1
        pull             side 2       ; the right sample
        set x, 14        side 3 [1]
rbit:   out pins, 1      side 2 [1]   ; right bits 15..1: WS 1
        jmp x-- rbit     side 3 [1]
        out pins, 1      side 0       ; right bit 0, with WS already 0
entry:  pull             side 0       ; the left sample
        set x, 14        side 1
        jmp lbit         side 1
|}
;;

let i2s_tx_start = 8

let i2s_tx_config =
  { Isa.Thread_config.default with
    start = i2s_tx_start
  ; sideset_base = 0
  ; sideset_count = 2
  ; out_base = 2
  ; out_count = 1
  ; threshold = 16
  ; out_msb_first = true
  }
;;

(* DMX512 transmitter (stage lighting, on RS-485): a break, a mark, then a
   start code and up to 512 slots, each one start bit, 8 data bits LSB
   first and two stop bits at 250 kbit/s.

   Pins: P0 = the line, push-pull (to an RS-485 driver). Config: threshold
   9, the rest as reset.

   Host protocol on the TX FIFO:
     word 0  : bit time - 4, in clock cycles: 36 for 250 kbit/s at 10 MHz
     then    : one word per slot: bit 0 = 1 to send a break and the mark
               after it first (so: on the start code), bits 8:1 the byte
               ([dmx_word])

   Timing: every bit is exactly one bit time, and back-to-back slots have
   two stop bits and one cycle more. (Two exactly is legal, but a receiver
   that samples on the bit boundaries then sees the next start bit in the
   sample where it looks for the idle line; sigrok's decoder is one.) The
   break is 9 x (4 x (bit time - 3) + 3) cycles,
   136 us at 10 MHz (the standard asks a transmitter for 92 us or more),
   and the mark after it 4 bit times, 16 us (12 us or more). Between slots
   the line idles high for as long as the host takes, which the standard
   allows up to a second. *)
let dmx_tx =
  {|
        set pins, 1
        pull                ; bit time - 4
        mov y, osr
next:   pull                ; the line stays high while waiting
        out x, 1            ; break first?
        jmp !x slot
        set pins, 0         ; break: 9 rounds of about 4 bit times
brk:    mov x, y
b:      jmp x-- b [3]
        in null, 1          ; count the rounds in the ISR's bit counter
        jmp !isrf brk
        set pins, 1         ; mark after break
        mov x, y
m:      jmp x-- m [3]
        mov isr, null       ; clear the round counter
slot:   set pins, 0 [1]     ; start bit
        mov x, y
start:  jmp x-- start
bit:    out pins, 1         ; data bit, LSB first
        mov x, y
hold:   jmp x-- hold
        jmp !osre bit
        set pins, 1 [1]     ; two stop bits and a cycle
        mov x, y
stop:   jmp x-- stop [1]
        jmp next
|}
;;

let dmx_word ~break byte = Bool.to_int break lor (byte lsl 1)

(* Wiegand transmitter (card readers and keypads): two lines, D0 and D1,
   both idle high; a 0 is a short low pulse on D0, a 1 a short low pulse on
   D1.

   Pins: P0 = D0, P1 = D1, push-pull or open-drain. Config:
   [wiegand_tx_config]: set_base 0, set_count 2; threshold 16; CLKDIV sets
   the tick: 250 for 25 us at 10 MHz.

   Host protocol, one frame at a time:
     TX word 0 : N - 1, for a frame of N bits (26 and 34 are the common
                 formats; parity bits are the host's to work out)
     then      : ceil(N / 16) words, first bit sent in bit 0

   Timing, in ticks: the pulse is 2 and bits are exactly 40 apart, also
   where a word ends: 50 us and 1 ms with a 25 us tick, which is what
   readers send. *)
let wiegand_tx =
  {|
        set pins, 3         ; both lines idle high
frame:  pull                ; X <- bits - 1
        out x, 16
word:   pull
bit:    out y, 1
        jmp !y zero
        set pins, 1         ; a 1: D1 low
        jmp gap
zero:   set pins, 2 [1]     ; a 0: D0 low
gap:    set pins, 3 [15]
        nop [15]
        jmp x-- more
        jmp frame
more:   jmp !osre same      ; both ways round take 3 ticks
        pull
        jmp bit
same:   jmp bit [1]
|}
;;

let wiegand_tx_config = { Isa.Thread_config.default with set_count = 2; threshold = 16 }

(* NEC infrared transmitter (the commonest remote-control code), carrier
   included: the pin drives an IR LED directly. A frame is a 9 ms burst of
   carrier, 4.5 ms of silence, then 32 bits, each a 562.5 us burst followed
   by 562.5 us of silence for a 0 or 1687.5 us for a 1, and a final burst.

   Pins: P0 = the LED, push-pull, high = lit. Config: [nec_tx_config]:
   sideset_base 0, sideset_count 1; threshold 16; CLKDIV sets the tick to
   half a carrier period: 132 for 37.9 kHz at 10 MHz.

   Host protocol, one frame at a time:
     TX word 0 : carrier periods in the leading burst, less one: 341
     TX word 1 : address in bits 7:0, its complement in 15:8 (or the high
                 address byte, in the extended form)
     TX word 2 : command in bits 7:0, its complement in 15:8
   ([nec_words]). Bits go out LSB first, as NEC has them.

   Timing, in ticks of 13.2 us: a burst is 21 carrier periods (554 us), a
   0 is 85 ticks from burst to burst (1.122 ms; NEC: 1.125) and a 1 is 170
   (2.244 ms; 2.25). The carrier is high one tick and low one. *)
let nec_tx =
  {|
        .side_set 1
frame:  pull               side 0     ; carrier periods in the leader - 1
        mov x, osr         side 0
lead:   nop                side 1     ; 9 ms of carrier
        jmp x-- lead       side 0
        set x, 20          side 0     ; 4.5 ms of silence
gap1:   jmp x-- gap1       side 0 [7]
        set x, 20          side 0
gap2:   jmp x-- gap2       side 0 [7]
        set y, 1           side 0     ; two words of 16 bits
word:   pull               side 0
bit:    set x, 20          side 0     ; a burst of 21 periods
mark:   nop                side 1
        jmp x-- mark       side 0
        out x, 1           side 0     ; the bit
        jmp !x short       side 0
        set x, 20          side 0     ; a 1: two more units of silence
long:   jmp x-- long       side 0 [3]
short:  set x, 18          side 0
space:  jmp x-- space      side 0 [1]
        jmp !osre bit      side 0
        jmp y-- word       side 0
        set x, 20          side 0     ; the final burst
last:   nop                side 1
        jmp x-- last       side 0
        jmp frame          side 0
|}
;;

let nec_tx_config =
  { Isa.Thread_config.default with sideset_base = 0; sideset_count = 1; threshold = 16 }
;;

let nec_words ~address ~command =
  [ 341; address lor ((address lxor 0xFF) lsl 8); command lor ((command lxor 0xFF) lsl 8) ]
;;

(* MDIO controller (IEEE 802.3 clause 22, the management bus of Ethernet
   PHYs): a clock and one data line, 32 ones of preamble and then a 32-bit
   frame, MSB first, of which the PHY drives the last 17 bits in a read.

   Pins: P0 = MDC (side-set, push-pull); P1 = MDIO, open-drain with the
   bus's pull-up, so writing a 1 releases the line for the PHY. Config:
   [mdio_config]: sideset_base 0, sideset_count 1; out_base 1, in_base 1;
   threshold 16; both shift directions MSB first.

   Host protocol: every TX word is 16 bits shifted out, and comes back as an
   RX word of the 16 bits read on the line at the same time. A frame is
   four words: 0xFFFF, 0xFFFF, the header ([mdio_header]), and the data to
   write or 0xFFFF to read. In a read the fourth RX word is the register,
   and bit 0 of the third is the PHY's turnaround bit: 0 when one answered.

   Timing, in cycles: MDC is 2 low and 2 high (5 low between words, or as
   long as the host takes); MDIO
   changes one cycle after MDC falls, which gives a PHY one cycle of setup
   and two of hold. What is shifted in is the line as it stood one cycle
   before MDC rose (the synchroniser's two cycles are counted in that), so a
   PHY has three cycles after one rising edge to drive the bit for the
   next. At 10 MHz with CLKDIV 1 that is MDC at 2.5 MHz and exactly the
   300 ns the standard allows a PHY, with nothing to spare; the driver's
   default is CLKDIV 2, 1.25 MHz, which leaves 300 ns of margin. *)
let mdio =
  {|
        .side_set 1
next:   pull           side 0
bit:    out pins, 1    side 0       ; MDC low: the next bit goes out
        nop            side 1       ; MDC rises
        in pins, 1     side 1       ; the line as it was just before
        jmp !osre bit  side 0       ; MDC falls
        push           side 0
        jmp next       side 0
|}
;;

let mdio_config =
  { Isa.Thread_config.default with
    sideset_base = 0
  ; sideset_count = 1
  ; out_base = 1
  ; in_base = 1
  ; threshold = 16
  ; out_msb_first = true
  ; in_msb_first = true
  }
;;

(* Start 01, then 01 to write or 10 to read, the PHY and register numbers,
   and the turnaround: 10 driven in a write, released (11) in a read. *)
let mdio_header ~read ~phy ~reg =
  (0b01 lsl 14)
  lor ((if read then 0b10 else 0b01) lsl 12)
  lor (phy lsl 7)
  lor (reg lsl 2)
  lor if read then 0b11 else 0b10
;;

(* DALI forward frame transmitter (lighting control): 1200 bit/s
   Manchester code on a bus that idles high. A frame is a start bit (a 1),
   16 bits MSB first (address byte, command byte) and the bus idle
   again. A 1 is low for the first half of the bit and high for the second;
   a 0 the other way round.

   Pins: P0 = the bus level, push-pull (to a DALI driver; high = idle).
   Config: [dali_tx_config]: sideset_base 0, sideset_count 1; threshold 16;
   out_msb_first; CLKDIV sets the tick to 1/8 of a half bit: 521 for
   52.1 us at 10 MHz.

   Host protocol: one TX word per frame, address in bits 15:8 and command
   in 7:0.

   Timing, in ticks: every half bit is exactly 8, whatever the bits either
   side of it, and each frame is followed by 256 of idle bus (13.3 ms: DALI
   asks for 9.2 ms between forward frames).

   The bit loop is written twice, once for a bus that is high and once for
   one that is low, because fetching the next bit takes two ticks and the
   bus must hold its level meanwhile. *)
let dali_tx =
  {|
        .side_set 1
frame:  pull            side 1        ; the bus idles high
        set y, 16       side 1        ; 16 bits after the start bit
        nop             side 0 [7]    ; start bit, a 1: the low half
hi:     jmp y-- get_h   side 1 [5]    ; high half of a 1 (2 more in get_h)
        jmp stop        side 1
get_h:  out x, 1        side 1
        jmp !x zero     side 1
        jmp hi          side 0 [7]    ; a 1: the low half
zero:   nop             side 1 [7]    ; a 0: the high half
lo:     jmp y-- get_l   side 0 [5]    ; low half of a 0 (2 more in get_l)
        jmp stop        side 0 [1]
get_l:  out x, 1        side 0
        jmp !x zero     side 0
        jmp hi          side 0 [7]    ; a 1: the low half
stop:   set x, 31       side 1
idle:   jmp x-- idle    side 1 [7]
        jmp frame       side 1
|}
;;

let dali_tx_config =
  { Isa.Thread_config.default with
    sideset_base = 0
  ; sideset_count = 1
  ; threshold = 16
  ; out_msb_first = true
  }
;;

(* RC-5 infrared transmitter (Philips remote controls), carrier included:
   14 bits of Manchester code, 1.778 ms each: two start bits, a toggle bit,
   5 address bits and 6 command bits, MSB first. A 1 is half a bit of
   silence and then half a bit of 36 kHz carrier; a 0 the other way round.

   Pins: P0 = the LED, push-pull, high = lit. Config: [rc5_tx_config]:
   sideset_base 0, sideset_count 1; threshold 14; out_msb_first; CLKDIV
   sets the tick to half a carrier period: 139 for 36.0 kHz at 10 MHz.

   Host protocol: one TX word per frame, the 14 bits in bits 15:2
   ([rc5_word]).

   Timing, in ticks of 13.9 us: a burst is exactly 32 carrier periods (64
   ticks, 890 us), and where a 1 is followed by a 0 their two bursts are one
   unbroken burst of 64 periods, which is why the program looks a bit ahead
   before each burst. Silences are 64 ticks, or 65 between two 0s. A frame
   is followed by 89 ms of silence, so frames repeat every 114 ms as RC-5
   has them. *)
let rc5_tx =
  {|
        .side_set 1
frame:  pull             side 0
        set y, 13        side 0        ; 13 more bits after the first
fetch:  out x, 1         side 0        ; a bit that arrives in silence
        jmp !x zero      side 0
one:    set x, 28        side 0        ; a 1: silence first
s1:     jmp x-- s1       side 0 [1]
        jmp y-- look     side 0        ; look at the bit after it
        jmp last         side 0        ; there is none
look:   out x, 1         side 0
        jmp !x long      side 0
        set x, 31        side 0        ; a 1 follows: 32 periods of carrier,
b1:     nop              side 1        ; then on to that 1's silence
        jmp x-- b1       side 0
        jmp one          side 0
zero:   set x, 31        side 0        ; a 0: carrier first
b0:     nop              side 1
        jmp x-- b0       side 0
        jmp sil          side 0
long:   set x, 30        side 0        ; a 0 follows a 1: their bursts are
l1:     nop              side 1        ; one, 64 periods long
        jmp x-- l1       side 0
        set x, 31        side 1        ; (the 32nd period, while reloading)
        nop              side 0
l2:     nop              side 1
        jmp x-- l2       side 0
sil:    set x, 29        side 0        ; the 0's silence
s0:     jmp x-- s0       side 0 [1]
        jmp y-- fetch    side 0
        jmp stop         side 0
last:   set x, 31        side 0        ; the last bit, a 1: its burst
b2:     nop              side 1
        jmp x-- b2       side 0
stop:   set y, 24        side 0        ; silence after the frame
gap:    set x, 31        side 0
g:      jmp x-- g        side 0 [7]
        jmp y-- gap      side 0
        jmp frame        side 0
|}
;;

let rc5_tx_config =
  { Isa.Thread_config.default with
    sideset_base = 0
  ; sideset_count = 1
  ; threshold = 14
  ; out_msb_first = true
  }
;;

(* Two start bits, the toggle bit (which a remote flips on each new key
   press), address and command, left-aligned in the word. *)
let rc5_word ~toggle ~address ~command =
  ((0b11 lsl 12) lor (Bool.to_int toggle lsl 11) lor (address lsl 6) lor command) lsl 2
;;

(* Wiegand receiver: the reader's side of [wiegand_tx], taking the bits a
   card reader or keypad sends on D0 and D1.

   Pins: P0 = D0, P1 = D1, inputs, with the pull-ups the bus has. They must
   be pins 0 and 1: the program looks at both lines at once by copying all
   eight pins and taking the first two. Config: [wiegand_rx_config]:
   in_base 0, threshold 16, in_msb_first.

   Host protocol, one frame at a time:
     TX word : N - 1, for a frame of N bits; the thread then waits for it
     RX      : ceil(N / 16) words, 16 bits each and whatever is left in the
               last, the first bit received in the top bit of each

   The lines are looked at every 5 cycles, so a pulse of a microsecond is
   seen at 10 MHz (readers send 20 us and more). The bit is D0's level
   during the pulse: low in a 0's pulse, high in a 1's. A frame that stops
   short leaves its bits waiting for the rest; the host notices by the
   time it takes, and stops and starts the thread to clear them. *)
let wiegand_rx =
  {|
frame:  pull                ; N - 1
        mov y, osr
poll:   mov osr, pins       ; all eight pins as they are now
        out x, 1            ; D0
        jmp !x pulse        ; low: a 0 is arriving
        out x, 1            ; D1
        jmp x-- poll        ; high as well: look again
pulse:  in pins, 1          ; D0 is the bit
        wait 1 pin 0        ; until the pulse is over
        wait 1 pin 1
        jmp y-- more
        push                ; that was the last bit: send what is left
        jmp frame
more:   jmp !isrf poll
        push                ; 16 bits: send them
        jmp poll
|}
;;

let wiegand_rx_config =
  { Isa.Thread_config.default with in_base = 0; threshold = 16; in_msb_first = true }
;;

(* NEC infrared receiver: the other end of [nec_tx], on the output of an IR
   receiver module, which is low while it sees carrier.

   Pins: P0 = the module's output (the program tests pin 0 by number).
   Config: [nec_rx_config]: start = [nec_rx_start]; in_base 0; threshold
   16; timeout 128, timeout_vector 0; CLKDIV sets the tick to 1/16 of NEC's
   562.5 us unit: 352 for 35.2 us at 10 MHz.

   Host protocol: RX words come in pairs. A frame is the address in bits
   7:0 with its complement (or the high address byte) in 15:8, then the
   command and its complement. A frame that was cut short after its first
   word is completed with 0x0000, which no command word can be, so the
   pairs never slip. Checking the complements is the host's part.

   How a frame is told from everything else, times in units of 562.5 us:
     - its first burst must still be there after 5 units (the leader is 16;
       a bit's burst is 1);
     - the silence after it must still be there after 4.5 units (it is 8;
       a repeat code's is 4, and is ignored);
     - each bit is read about 1.3 units after its burst ends: silence
       still, a 1 (whose silence is 3 units); the next burst already, a 0
       (1 unit). The thread is back waiting for that burst to end well
       before it does: a remote may run 20% fast or slow, with room to
       spare;
     - a wait of more than 8 units for a bit's burst to begin or end
       abandons the frame, through the timeout vector. X remembers whether
       a word has gone to the host yet. *)
let nec_rx =
  {|
abort:  jmp !x start            ; cut short before any word went: start again
        mov isr, null
        in null, 16
        push                    ; after one: zeros in the command's place
start:  mov isr, null           ; nothing received yet
        wait 0 pin 0            ; a burst begins
        set x, 4
lead:   jmp x-- lead [15]       ; 5 units later
        mov osr, pins
        out x, 1
        jmp !x leader           ; still there: a frame's leading burst
        jmp start               ; gone: something else
leader: wait 1 pin 0            ; the leading burst ends
        set x, 3
gap:    jmp x-- gap [15]        ; 4.5 units later
        nop [4]
        mov osr, pins
        out x, 1
        jmp !x start            ; a burst already: a repeat code
        set x, 0                ; no word sent yet
        set y, 31               ; 32 bits
bit:    wait 0 pin 0 timeout    ; the bit's burst begins
        wait 1 pin 0 timeout    ; and ends
        jmp !isrf same          ; 16 bits waiting? Send them now, in the
        push                    ; silence, not after a read, when the next
        set x, 1                ; burst may already be on its way out
        jmp read
same:   nop [2]                 ; (as long as sending takes)
read:   nop [15]                ; about 1.3 units after the burst
        in pins, 1              ; silence still: a 1. The next burst: a 0
        jmp y-- bit
        push                    ; the second word
        jmp start
|}
;;

let nec_rx_start = 4

let nec_rx_config =
  { Isa.Thread_config.default with
    start = nec_rx_start
  ; in_base = 0
  ; threshold = 16
  ; timeout = 128
  ; timeout_vector = 0
  }
;;

(* DALI receiver: the other direction of [dali_tx], for one thread with the
   bit sampler in front of it. A controller reads a gear's 8-bit answers
   with it; it reads 16- and 24-bit frames the same way.

   A frame starts with an edge that is not in the middle of a bit (the bus
   falls for the start bit's first half), so the sampler is not locked to
   the middles of bits, as it is for Ethernet. It is set to take every
   edge and a sample every half bit: what reaches this program is the
   bus's level in each half bit, from the start bit's first half on. The
   prescaler makes a sample 1/10 of a half bit, and this thread's CLKDIV
   is the same number, so each of the sampler's pulses is one tick long.

   Pins: P1 = the bus as received, high when idle (input); P2 is taken by
   the sampler's pulse. Config: [dali_rx_config ~clkdiv], sampler:
   [dali_rx_sampler ~clkdiv], with CLKDIV 417 for 1200 bit/s at 10 MHz.

   Host protocol, for each frame:
     RX : the half bits, 16 to a word, the first received in the top bit;
          the last word holds what is left, lowest bits, and is empty if
          nothing is; then 0x10000 minus the number of half bits.
   [dali_rx_frame] pairs the half bits up into the frame's bits. After
   the last bit the bus is idle and two or three high half bits follow
   before the sampler gives up: two high in one bit is not a bit, and that
   is how the end is told from data.

   The count is how the host finds the end of a frame's words: it is
   0xFF00 or more for anything under 256 half bits, and no other word can
   be, because the sampler never passes more than three equal half bits
   in a row and the last word's top bits are clear ([dali_rx_frames]).
   When the sampler is switched on it reports the idle bus once, as three
   high half bits: that is no frame, like any other report without a
   start bit. A frame that begins inside that report is still read: high
   half bits before a frame's first low one are the idle bus.

   Timing: an edge is taken whenever it comes, and each half bit is
   sampled in its middle counting from the last edge. Two half bits can
   pass between edges, so a sender 15% fast or slow is read (DALI allows
   10%). *)
let dali_rx =
  {|
rx:     mov x, null
        jmp x-- first           ; X = 0xFFFF: it counts the half bits, downwards
first:  wait 1 pin 2            ; a frame's first half bit
half:   in pins, 1              ; take it; sixteen make a word
        wait 1 pin 2 timeout    ; the next, or the end of the frame
        jmp x-- half
eof:    push                    ; what is left of the last word
        in x, 16                ; then the count
        jmp rx
|}
;;

(* [eof] above: where the thread goes when the half bits stop. *)
let dali_rx_eof = 6

let dali_rx_config ~clkdiv =
  { Isa.Thread_config.default with
    in_base = 1
  ; threshold = 16
  ; autopush = true
  ; in_msb_first = true
  ; timeout = 24
  ; timeout_vector = dali_rx_eof
  ; clkdiv
  }
;;

(* Ten samples to the half bit. Every edge is accepted (blank 0), the level
   is taken five samples after an edge or after the last half bit's end,
   and three half bits without an edge end the frame: inside a frame there
   is never more than one. *)
let dali_rx_sampler ~clkdiv =
  { Isa.Sampler_config.off with
    enable = true
  ; pin = 1
  ; misses = 2
  ; blank = 0
  ; sample = 5
  ; wrap = 9
  ; prescale = clkdiv
  }
;;

(* The bits of the frame [dali_rx] pushed as [words], start bit left out,
   or why they are not one frame. *)
let dali_rx_frame (words : int list) =
  match List.rev words with
  | [] | [ _ ] -> Error "fewer than two words"
  | count :: rev_data ->
    let n = (0x10000 - count) land 0xFFFF in
    let data = List.rev rev_data in
    if List.length data <> (n / 16) + 1
    then Error (sprintf "%d half bits counted but %d words" n (List.length data))
    else (
      let halves =
        List.concat_mapi data ~f:(fun k w ->
          let width = min 16 (n - (16 * k)) in
          List.init width ~f:(fun i -> (w lsr (width - 1 - i)) land 1))
      in
      (* The bus idle before the frame, as when the sampler has just been
         switched on: a frame begins low. *)
      let halves = List.drop_while halves ~f:(fun h -> h = 1) in
      let rec bits acc = function
        | 0 :: 1 :: rest -> bits (1 :: acc) rest
        | 1 :: 0 :: rest -> bits (0 :: acc) rest
        | 0 :: 0 :: _ -> Error "low for a whole bit: not DALI's code"
        | [] | [ _ ] | 1 :: 1 :: _ -> Ok (List.rev acc)
        | _ -> Error "a half bit that is neither 0 nor 1"
      in
      match bits [] halves with
      | Ok (1 :: frame) -> Ok frame
      | Ok _ -> Error "no start bit"
      | Error _ as e -> e)
;;

(* Every frame in the words [dali_rx] pushed: a word of 0xFF00 or more is
   a count and ends one. Words after the last count are a frame still
   arriving, and are left out. *)
let dali_rx_frames (words : int list) =
  let frames, _ =
    List.fold words ~init:([], []) ~f:(fun (frames, current) w ->
      if w >= 0xFF00 then dali_rx_frame (List.rev (w :: current)) :: frames, [] else frames, w :: current)
  in
  List.rev frames
;;

(* RC-5 infrared receiver: the other end of [rc5_tx], on the output of an
   IR receiver module, which is low while it sees carrier. One thread with
   the bit sampler in front of it, used as it is for Ethernet at a
   five-thousandth of the speed.

   A frame's first edge is in the middle of its first bit (a 1: silence,
   then carrier), and every bit has an edge in its middle. The sampler
   locks to those, ignores the edges between bits, and takes each bit a
   quarter of a bit after its middle edge: carrier there is a 1. The
   prescaler makes a sample 1/20 of a bit, and this thread's CLKDIV is the
   same number, so each of the sampler's pulses is one tick long.

   Pins: P0 = the module's output (input); P1 is taken by the sampler's
   pulse. Config: [rc5_rx_config ~clkdiv], sampler: [rc5_rx_sampler
   ~clkdiv], with CLKDIV 889 for RC-5's 1.778 ms bit at 10 MHz.

   Host protocol: one RX word for each frame, its 14 bits in bits 13:0,
   the first received highest: two start bits, the toggle bit, 5 address
   bits and 6 command bits ([rc5_word] shifted down by two). A
   transmission of fewer than 14 bits is dropped.

   Timing: a middle edge is accepted from 3/4 of a bit to 1.4 bits after
   the last, so a remote 20% fast or slow is read. *)
let rc5_rx =
  {|
rx:     mov isr, null           ; (a frame cut short comes back here)
        set y, 13               ; 14 bits
        wait 1 pin 1            ; a frame's first bit
bit:    in pins, 1
        jmp y-- next
        push                    ; the frame
        jmp rx
next:   wait 1 pin 1 timeout    ; the next bit, or the frame was cut short
        jmp bit
|}
;;

let rc5_rx_config ~clkdiv =
  { Isa.Thread_config.default with
    in_base = 0
  ; threshold = 14
  ; in_msb_first = true
  ; timeout = 40
  ; timeout_vector = 0
  ; clkdiv
  }
;;

(* Twenty samples to the bit. The edge between two bits shows 10 samples
   after the one in the middle and is ignored; the next middle edge shows
   20 after, and is accepted from 15 on. The bit is the level 5 samples
   after its middle edge, inverted: the module is low for carrier. With no
   edge by 28 samples the frame is over. *)
let rc5_rx_sampler ~clkdiv =
  { Isa.Sampler_config.off with
    enable = true
  ; pin = 0
  ; invert = true
  ; misses = 0
  ; blank = 15
  ; sample = 5
  ; wrap = 28
  ; prescale = clkdiv
  }
;;

(* Microwire controller, as the 93Cxx serial EEPROMs speak it: chip select
   high for a transfer, one bit to the device and one from it on every
   clock, any number of bits.

   Microwire is SPI's older relative, but the SPI engines do not fit it:
   chip select is active high, and a transfer is not a whole number of
   bytes (a 93C46 command is a start bit, two opcode bits and six address
   bits, with sixteen data bits after it one way or the other).

   Pins: P0 = CS (push-pull, high for a transfer), P1 = SK (side-set), P2 =
   DI, to the device; P3 = DO, from it. Config: [microwire_config]:
   sideset_base 1, sideset_count 1; set_base 0, set_count 1; out_base 2,
   out_count 1; in_base 3; threshold 16; autopull, autopush; out and in
   most significant bit first. A bit is 5 ticks, SK low for 3 and high for
   2: CLKDIV 3 for 667 kHz at 10 MHz.

   The device takes DI as SK rises and changes DO just after; DO is read
   one tick after SK rises, so the bit read on a clock is the device's
   answer to that clock. DO comes through the input synchroniser, which
   takes two cycles, so a tick must be at least three: CLKDIV 3 or more.

   Host protocol:
     TX : the number of bits, less one; then the bits to send, 16 to a
          word, the first in the top bit (a last word's bits at its top).
     RX : the bits read, one for every clock, 16 to a word, first in the
          top bit; the last word holds what is left, lowest bits, and is
          empty when nothing is. *)
let microwire =
  {|
        .side_set 1
idle:   set pins, 0         side 0     ; CS low: no transfer
        pull                side 0     ; the number of bits, less one
        out y, 16           side 0
        set pins, 1         side 0     ; CS high
bit:    out pins, 1         side 0 [1] ; DI while SK is low
        nop                 side 1     ; SK rises: the device takes the bit
        in pins, 1          side 1     ; and its answer is read before SK falls
        jmp y-- bit         side 0
        push                side 0     ; what is left of the last word
        jmp idle            side 0
|}
;;

let microwire_config ~clkdiv =
  { Isa.Thread_config.default with
    sideset_base = 1
  ; sideset_count = 1
  ; set_base = 0
  ; set_count = 1
  ; out_base = 2
  ; out_count = 1
  ; in_base = 3
  ; threshold = 16
  ; autopull = true
  ; autopush = true
  ; out_msb_first = true
  ; in_msb_first = true
  ; clkdiv
  }
;;

(* The TX words for a transfer of [bits] (0 or 1 each, in order). *)
let microwire_words (bits : int list) =
  let n = List.length bits in
  (n - 1)
  :: List.map (List.chunks_of bits ~length:16) ~f:(fun chunk ->
    List.foldi chunk ~init:0 ~f:(fun i acc b -> acc lor (b lsl (15 - i))))
;;

(* The bits read in a transfer of [n] bits, from its RX words. *)
let microwire_read ~n (words : int list) =
  List.concat_mapi words ~f:(fun k w ->
    let width = max 0 (min 16 (n - (16 * k))) in
    List.init width ~f:(fun i -> (w lsr (width - 1 - i)) land 1))
;;

(* A 93C46 with 16-bit words (64 of them): the bits of its commands. *)
module Eeprom93c46 = struct
  let field ~width v = List.init width ~f:(fun i -> (v lsr (width - 1 - i)) land 1)
  let command ~opcode ~address = (1 :: field ~width:2 opcode) @ field ~width:6 address

  (* The clocks of a read: the command, whose last clock is answered with
     a dummy 0, then one for each of the word's 16 bits. *)
  let read ~address = command ~opcode:0b10 ~address @ List.init 16 ~f:(fun _ -> 0)
  let write ~address ~value = command ~opcode:0b01 ~address @ field ~width:16 value
  let write_enable = command ~opcode:0b00 ~address:0b110000
  let write_disable = command ~opcode:0b00 ~address:0b000000

  (* The word in what a read's clocks read back; bit 8 of them is the
     dummy 0, by which a device shows it is there. *)
  let read_value (bits : int list) =
    List.fold (List.drop bits 9) ~init:0 ~f:(fun acc b -> (acc lsl 1) lor b)
  ;;
end

(* HDMI-CEC initiator: the one-wire control bus between HDMI devices. It
   sends messages and reads each block's acknowledgement.

   A message is a start bit (low 3.7 ms, high 0.8 ms) and then blocks of
   ten bits: eight of data, most significant first, EOM (1 on the last
   block) and ACK. Every bit is 2.4 ms long and begins with the line low:
   for 0.6 ms it is a 1, for 1.5 ms a 0. The initiator sends the ACK bit
   as a 1, and a follower that accepts the block holds the line low to
   make it a 0.

   Pins: P0 = the CEC line, open-drain. Config: [cec_config]: set_base 0,
   set_count 1; in_base 0; out most significant bit first; CLKDIV makes a
   tick 0.1 ms: 1000 at 10 MHz.

   Host protocol:
     TX : one word for each block: the byte in bits 15:8, EOM in bit 7,
          and in bit 6 a 1 if the message is to everyone (address 15).
          The first block of a message is its header: the initiator's
          address in the top four bits, the destination's in the low four.
     RX : one word for each block sent: the line 1.0 ms into its ACK bit,
          0 if a follower held it low.
   A message to one device is acknowledged by a 0; in a message to
   everyone a 0 is a follower's objection. Either way a block that fails
   ends the message there, as the standard asks: the blocks still queued
   for it are taken from the FIFO and not sent, so the host sees fewer
   words than it queued blocks, the last of them the failure.

   The next block must be in the FIFO before the last one's ACK bit is
   over, or the line stays idle and the followers give the message up.
   After a message the program keeps off the bus for seven bit times, as
   an initiator that wants to send again must.

   It does not listen before it sends, or give way to another initiator. *)
let cec =
  {|
idle:   pull                    ; a message's first block
        set pins, 0 [15]        ; start bit: low for 3.7 ms,
        nop [15]
        nop [4]
        set pins, 1 [5]         ; then high for 0.8 ms
block:  set y, 8                ; 9 bits: the block's 8 and EOM
bit:    out x, 1
        set pins, 0 [4]         ; every bit begins low: 0.6 ms for a 1,
        jmp !x zero
        set pins, 1 [14]        ; and high for the rest of its 2.4 ms
        jmp next
zero:   nop [8]                 ; 1.5 ms for a 0
        set pins, 1 [6]
next:   jmp y-- bit
        nop                     ; (the last bit's high time, as inside the loop)
        set pins, 0 [5]         ; ACK bit: sent as a 1,
        set pins, 1 [3]
        in pins, 1              ; and 1.0 ms after its edge the line is low if a follower holds it
        mov y, isr
        push                    ; the line as it was read
        jmp !y low
        out y, 1                ; high: right only in a message to everyone
        jmp !y abort
        jmp cont
low:    out y, 1 [1]            ; low: right only in a message to one device
        jmp !y cont
        jmp abort
cont:   jmp !x more             ; X is the bit sent last: EOM
end:    set y, 10               ; end of message: seven bit times off the bus
free:   jmp y-- free [15]
        jmp idle
more:   pull [2]                ; the next block: its first bit begins 2.4 ms after the ACK bit did
        jmp block
abort:  jmp x-- end             ; the message ends here; was that its last block?
        pull                    ; no: take the rest of it from the FIFO, unsent
        out null, 8
        out x, 1
        jmp abort
|}
;;

let cec_config ~clkdiv =
  { Isa.Thread_config.default with set_base = 0; set_count = 1; in_base = 0; out_msb_first = true; clkdiv }
;;

(* The TX words for a message from [initiator] to [destination] (15:
   everyone) with the bytes [data] after the header. *)
let cec_words ~initiator ~destination data =
  let blocks = ((initiator lsl 4) lor destination) :: data in
  let last = List.length blocks - 1 in
  List.mapi blocks ~f:(fun i b ->
    (b lsl 8) lor (Bool.to_int (i = last) lsl 7) lor (Bool.to_int (destination = 15) lsl 6))
;;

(* Infrared burst sender: bursts of carrier with silences between them, each
   a whole number of carrier periods. The remote control codes are all
   made of these; which bursts and silences make a frame is the host's
   business, so one program sends any of them. RC-6 is sent with it
   ([rc6_words]); RC-5 and NEC have programs of their own, written before
   this one.

   Pins: P0 = the LED, push-pull, high = lit (side-set). Config:
   [ir_tx_config]: sideset_base 0, sideset_count 1; out most significant
   bit first; CLKDIV makes a tick half a carrier period: 139 for 36 kHz at
   10 MHz.

   Host protocol: one TX word for a burst and the silence after it: the
   burst's carrier periods, less one, in bits 15:8, and the silence's, less
   three, in bits 7:0. The silence is counted from the end of the burst's
   last period to the start of the next burst, and the three are the ticks
   this program spends fetching the next word: that word must be in the
   FIFO by then, or the silence grows. *)
let ir_tx =
  {|
        .side_set 1
next:   pull                side 0     ; a burst and the silence after it
        out x, 8            side 0     ; carrier periods, less one
        out y, 8            side 0     ; periods of silence, less three
mark:   nop                 side 1     ; a carrier period: lit for a tick,
        jmp x-- mark        side 0     ; dark for a tick
space:  jmp y-- space       side 0 [1] ; silence, a period at a time
        jmp next            side 0
|}
;;

let ir_tx_config ~clkdiv =
  { Isa.Thread_config.default with sideset_base = 0; sideset_count = 1; out_msb_first = true; clkdiv }
;;

(* The TX words for [runs]: (carrier periods, periods of silence after). *)
let ir_tx_words (runs : (int * int) list) =
  List.map runs ~f:(fun (mark, space) -> ((mark - 1) lsl 8) lor (space - 3))
;;

(* An RC-6 frame, mode 0, as bursts and silences in units of 16 carrier
   periods (444 us at 36 kHz): a leader of 6 lit and 2 dark; a start bit, a
   1; three mode bits, 0; the toggle bit, twice as long as the others; 8
   address bits and 8 command bits, most significant first. A 1 is lit then
   dark, a 0 dark then lit: the other way round from RC-5. The frame ends
   with 6 units dark. *)
let rc6_runs ~toggle ~address ~command =
  let bit ?(width = 1) b = if b = 1 then [ 1, width; 0, width ] else [ 0, width; 1, width ] in
  let field ~width v = List.init width ~f:(fun i -> (v lsr (width - 1 - i)) land 1) in
  let levels =
    [ 1, 6; 0, 2 ]
    @ bit 1
    @ List.concat_map [ 0; 0; 0 ] ~f:bit
    @ bit ~width:2 (Bool.to_int toggle)
    @ List.concat_map (field ~width:8 address @ field ~width:8 command) ~f:bit
    @ [ 0, 6 ]
  in
  (* Runs of the same level joined, then paired: lit, and the dark after. *)
  let joined =
    List.fold levels ~init:[] ~f:(fun acc (level, n) ->
      match acc with
      | (l, m) :: rest when l = level -> (l, m + n) :: rest
      | _ -> (level, n) :: acc)
    |> List.rev
  in
  let rec pairs = function
    | (1, mark) :: (0, space) :: rest -> (16 * mark, 16 * space) :: pairs rest
    | [] -> []
    | _ -> assert false
  in
  pairs joined
;;

let rc6_words ~toggle ~address ~command = ir_tx_words (rc6_runs ~toggle ~address ~command)

(* RC-6 infrared transmitter, mode 0 frames and the rest, carrier included,
   the whole frame made on the chip: the host gives the mode, the toggle
   bit, the address and the command. In units of 16 periods of the 36 kHz
   carrier (444 us): a leader lit for 6 and dark for 2; a start bit, 1;
   three mode bits; the toggle bit, twice as long as the others; 8 address
   and 8 command bits, most significant first. A 1 is lit then dark, a 0
   dark then lit (the other way round from RC-5), and where two lit halves
   meet the carrier runs on unbroken. At least 6 units dark follow.

   Pins: P0 = the LED, push-pull, high = lit (side-set). Config:
   [rc6_tx_config]: sideset_base 0, sideset_count 1; threshold 16; out
   most significant bit first; CLKDIV makes a tick half a carrier period:
   139 for 36 kHz at 10 MHz.

   Host protocol: two TX words a frame ([rc6_tx_words]): the toggle bit in
   bit 3 and the mode in bits 2:0; then the address in bits 15:8 and the
   command in bits 7:0.

   Timing: a unit is 32 ticks. Each half of a bit is one block of exactly
   32, and the block that ends a bit fetches the next and jumps, in its
   last three ticks, to the block that starts it (a block entered by the
   conditional jump starts a tick early, with an instruction that keeps the
   line as it was). A lit block alternates the LED every tick, so a burst
   is always whole carrier periods. Which field is being sent is the page:
   the mode bits run in page 0, the address and command in page 1, and the
   blocks are the same in both but for what they do when the OSR runs
   out. *)
let rc6_tx =
  {|
        .side_set 1
frame:  pull                side 0        ; word 1: toggle in bit 3, mode in bits 2:0
        set x, 2            side 0
ld1:    set y, 29           side 1        ; leader: 3 x 32 carrier periods
        nop                 side 0
ld2:    nop                 side 1
        jmp y-- ld2         side 0
        nop                 side 1
        jmp x-- ld1         side 0
        out null, 12        side 0        ; leader's dark, 64 ticks: t1
        out y, 1            side 0        ; t2: the toggle bit,
        mov isr, y          side 0        ; t3: kept in the ISR
        set y, 18           side 0        ; t4
ldk:    jmp y-- ldk         side 0 [2]    ; t5..t61
        nop                 side 0 [1]    ; t62, t63
        jmp L1              side 0        ; t64: the start bit, a 1
L1:     set y, 12           side 1        ; a 1's lit half: t1
        nop                 side 0        ; t2
l1l:    nop                 side 1        ; t3..t28
        jmp y-- l1l         side 0
        nop                 side 1        ; t29
        nop                 side 0        ; t30
        nop                 side 1        ; t31
        jmp D1              side 0        ; t32
D1:     jmp !osre d1n       side 0        ; a 1's dark half: t1, bits left?
        jmp sd              side 0        ; t2: the mode field is over
d1n:    set y, 26           side 0        ; t2
d1l:    jmp y-- d1l         side 0        ; t3..t29
        out x, 1            side 0        ; t30: the next bit
        jmp !x D0           side 0        ; t31
        jmp L1              side 0        ; t32
D0:     set y, 29           side 0        ; a 0's dark half: t0 (the last unit's t32)
d0l:    jmp y-- d0l         side 0        ; t1..t30
        nop                 side 0        ; t31
        jmp L0              side 0        ; t32
L0:     jmp !osre l0n       side 1        ; a 0's lit half: t1, bits left?
        jmp sl              side 0        ; t2: the mode field is over
l0n:    set y, 11           side 0        ; t2
l0l:    nop                 side 1        ; t3..t26
        jmp y-- l0l         side 0
        nop                 side 1        ; t27
        nop                 side 0        ; t28
        nop                 side 1        ; t29
        out x, 1            side 0        ; t30: the next bit
        jmp !x D0           side 1        ; t31
        jmp L1              side 0        ; t32
sd:     set y, 24           side 0        ; after the mode field, in a dark half: t3
sdl:    jmp y-- sdl         side 0        ; t4..t28
        set page, 1         side 0        ; t29
        mov x, isr          side 0        ; t30: the toggle bit
        jmp !x T0           side 0        ; t31
        jmp T1              side 0        ; t32
.page 0
sl:     set y, 11           side 1        ; after the mode field, in a lit half: t3
        nop                 side 0        ; t4
sll:    nop                 side 1        ; t5..t28
        jmp y-- sll         side 0
        set page, 1         side 1        ; t29
        mov x, isr          side 0        ; t30: the toggle bit
        jmp !x T0           side 1        ; t31
        jmp T1              side 0        ; t32

.align
T1:     set y, 30           side 1        ; toggle 1: 2 units lit, t1
        nop                 side 0        ; t2
t1l:    nop                 side 1        ; t3..t64
        jmp y-- t1l         side 0
        pull                side 0        ; then 2 dark: t1, word 2 (address, command)
        set y, 28           side 0 [1]    ; t2, t3
t1d:    jmp y-- t1d         side 0 [1]    ; t4..t61
        out x, 1            side 0        ; t62: the first bit
        jmp !x D0b          side 0        ; t63
        jmp L1b             side 0        ; t64
T0:     pull                side 0        ; toggle 0: 2 units dark, t0; word 2
        set y, 30           side 0 [1]    ; t1, t2
t0d:    jmp y-- t0d         side 0 [1]    ; t3..t64
        set y, 28           side 1        ; then 2 lit: t65
        nop                 side 0        ; t66
t0l:    nop                 side 1        ; t67..t124
        jmp y-- t0l         side 0
        nop                 side 1        ; t125
        out x, 1            side 0        ; t126: the first bit
        jmp !x D0b          side 1        ; t127
        jmp L1b             side 0        ; t128
L1b:    set y, 12           side 1        ; page 1's blocks: as page 0's
        nop                 side 0
l1lb:   nop                 side 1
        jmp y-- l1lb        side 0
        nop                 side 1
        nop                 side 0
        nop                 side 1
        jmp D1b             side 0
D1b:    jmp !osre d1nb      side 0
        jmp endf            side 0        ; t2: the frame's last bit was a 1
d1nb:   set y, 26           side 0
d1lb:   jmp y-- d1lb        side 0
        out x, 1            side 0
        jmp !x D0b          side 0
        jmp L1b             side 0
D0b:    set y, 29           side 0
d0lb:   jmp y-- d0lb        side 0
        nop                 side 0
        jmp L0b             side 0
L0b:    jmp !osre l0nb      side 1
        jmp slb             side 0
l0nb:   set y, 11           side 0
l0lb:   nop                 side 1
        jmp y-- l0lb        side 0
        nop                 side 1
        nop                 side 0
        nop                 side 1
        out x, 1            side 0
        jmp !x D0b          side 1
        jmp L1b             side 0
slb:    set y, 13           side 1        ; the frame's last bit was a 0: t3
        nop                 side 0        ; t4
slbl:   nop                 side 1        ; t5..t32
        jmp y-- slbl        side 0
endf:   set y, 31           side 0        ; at least 6 units dark after the frame
e:      jmp y-- e           side 0 [6]
        set page, 0         side 0
        jmp frame           side 0
|}
;;

let rc6_tx_config ~clkdiv =
  { Isa.Thread_config.default with
    sideset_base = 0
  ; sideset_count = 1
  ; threshold = 16
  ; out_msb_first = true
  ; clkdiv
  }
;;

let rc6_tx_words ?(mode = 0) ~toggle ~address ~command () =
  [ (Bool.to_int toggle lsl 3) lor (mode land 7); ((address land 0xFF) lsl 8) lor (command land 0xFF) ]
;;

(* Step and direction, for stepper motor drivers (A4988, DRV8825 and the
   like): a direction level and one pulse for each step, at an exact
   period.

   Pins: P0 = STEP (side-set), P1 = DIR, both push-pull. Config:
   [stepper_config]: sideset_base 0, sideset_count 1; out_base 1, out_count
   1; out most significant bit first; CLKDIV sets the tick: 10 for 1 us at
   10 MHz.

   Host protocol, for each move at one speed:
     TX : the direction in bit 15 and the number of steps, less one, in
          bits 14:0; then the period of a step in ticks, less four.
     RX : one word, 0, when the move's last step has been made.
   STEP is high for two ticks of every period, and DIR is set three ticks
   before a move's first step. A ramp is several moves, each at its own
   speed; a move's first step comes six ticks after the last period of the
   move before has run out, while the next two words are fetched. *)
let stepper =
  {|
        .side_set 1
next:   pull                side 0     ; a move: direction, and steps less one
        out pins, 1         side 0     ; DIR
        out y, 15           side 0
        pull                side 0     ; the period, less four
step:   mov x, osr          side 1     ; STEP rises
        nop                 side 1     ; and is high for two ticks
low:    jmp x-- low         side 0     ; low for the rest of the period
        jmp y-- step        side 0
        push                side 0     ; the move is made
        jmp next            side 0
|}
;;

let stepper_config ~clkdiv =
  { Isa.Thread_config.default with
    sideset_base = 0
  ; sideset_count = 1
  ; out_base = 1
  ; out_count = 1
  ; out_msb_first = true
  ; threshold = 16
  ; clkdiv
  }
;;

(* The TX words for a move of [steps] (1 to 32768) at [period] ticks a
   step, forwards (DIR high) or not. *)
let stepper_words ~forwards ~steps ~period =
  [ (Bool.to_int forwards lsl 15) lor (steps - 1); period - 4 ]
;;

(* AM2302 / DHT22 and DHT11 humidity and temperature sensors: one wire,
   the sensor answering a start pulse with 40 bits whose length is their
   value.

   Pins: P0 = the data line, open-drain, with the sensor's pull-up. Config:
   [dht_config]: threshold 16, autopush, in most significant bit first;
   timeout 60 and timeout_vector [dht_fail]; CLKDIV makes a tick 5 us: 50
   at 10 MHz.

   Host protocol:
     TX : one word to take a reading: how long to hold the line low to
          start, in units of 40 us, less one: 32 (1.3 ms) for an AM2302,
          500 (20 ms) for a DHT11.
     RX : four words: the humidity, the temperature, the checksum (8 bits),
          and 0 if the sensor sent all 40 bits or 1 if it stopped
          answering, with 0 for every bit after the one it stopped in.

   On the wire the sensor answers a released line with 80 us low and 80 us
   high, then sends each bit as 50 us low and a high of 26 us for a 0 or
   70 us for a 1. The line is read 40 to 45 us after it rises: a 0 is over
   by then and a 1 is not. Any level that lasts 300 us ends the reading. *)
let dht =
  {|
idle:   pull                    ; a reading: how long the start is
        mov x, osr
        set pins, 0             ; the start: the line held low,
low:    jmp x-- low [7]         ; 40 us at a time
        set pins, 1             ; and let go
        set y, 4                ; five bytes
        set x, 7                ; of eight bits
        wait 0 pin 0 timeout    ; the sensor's answer: low,
        wait 1 pin 0 timeout    ; and high
bit:    wait 0 pin 0 timeout    ; a bit begins: low,
        wait 1 pin 0 timeout    ; then high
        nop [6]
        in pins, 1              ; 40 to 45 us into the high
        jmp x-- bit
        set x, 7
        jmp y-- bit
        push                    ; the checksum: the last 8 bits
        in null, 16             ; all 40 read
        jmp idle
fail:   in null, 1              ; the sensor stopped: 0 for each bit not read,
        jmp x-- fail
        set x, 7
        jmp y-- fail
        push
        set x, 1
        in x, 16                ; and a 1 to say so
        jmp idle
|}
;;

let dht_fail = 19

let dht_config ~clkdiv =
  { Isa.Thread_config.default with
    threshold = 16
  ; autopush = true
  ; in_msb_first = true
  ; timeout = 60
  ; timeout_vector = dht_fail
  ; clkdiv
  }
;;

(* The TX word for a start pulse of [start_us]. *)
let dht_word ~start_us = (start_us / 40) - 1

(* A reading from the four RX words: relative humidity and temperature in
   tenths, as an AM2302 sends them (the temperature's top bit is its
   sign). *)
let dht_reading = function
  | [ humidity; temperature; checksum; 0 ] ->
    let sum = (humidity lsr 8) + (humidity land 0xFF) + (temperature lsr 8) + (temperature land 0xFF) in
    if sum land 0xFF <> checksum
    then Error "checksum"
    else Ok (humidity, if temperature land 0x8000 <> 0 then -(temperature land 0x7FFF) else temperature)
  | [ _; _; _; _ ] -> Error "the sensor stopped answering"
  | _ -> Error "not four words"
;;

(* A stream of levels at an exact rate: each bit of each TX word is the
   level of one pin for one cell. The codes that are a line switched at a
   fixed rate are all made with it; which cells make a frame is the host's
   business. Qi packets ([qi_cells]), EM4100 tags ([em4100_cells]) and
   Morse code ([morse_cells]) are sent with it.

   Pins: P0 = the line, push-pull, low until the first word. Config:
   [bitstream_config]: threshold 16, autopull, out most significant bit
   first; a cell is two ticks, so CLKDIV is the clock over twice the cell
   rate.

   Host protocol: TX words, 16 cells each, the first cell in bit 15. A word
   is fetched as the last cell of the one before leaves, with no gap, as
   long as it is in the FIFO by then; if it is not, the line holds its
   level until a word comes. So a frame ends on the level the line should
   rest at, and the host has 16 cells to supply each word. *)
let bitstream =
  {|
        set pins, 0             ; the line starts low
cell:   out pins, 1             ; a cell; the last of a word fetches the next
        jmp cell
|}
;;

let bitstream_config ~clkdiv =
  { Isa.Thread_config.default with threshold = 16; autopull = true; out_msb_first = true; clkdiv }
;;

(* Cells as TX words, the last word filled out with [idle]. *)
let bitstream_words ?(idle = 0) cells =
  List.chunks_of cells ~length:16
  |> List.map ~f:(fun chunk ->
    let chunk = chunk @ List.init (16 - List.length chunk) ~f:(fun _ -> idle) in
    List.fold chunk ~init:0 ~f:(fun acc c -> (acc lsl 1) lor c))
;;

(* A Qi packet as the power receiver sends it to the charger (by load
   modulation; this is the modulating signal), two cells to a bit, 2 kbit/s:
   the line changes at the start of every bit, and in the middle of a 1 as
   well. A preamble of [preamble] ones (11 to 25), then each byte as a
   start bit 0, eight data bits least significant first, an odd parity bit
   and a stop bit 1: the header, the message, and a checksum that is the
   exclusive or of them all. The line is low before the packet. After the
   stop bit it changes once more, which is what lets a demodulator time
   that bit, rests there for two bit times, and is low again by the end. *)
let qi_cells ?(preamble = 11) ~header message =
  let bytes = header :: message in
  let checksum = List.fold bytes ~init:0 ~f:( lxor ) in
  let byte b =
    let data = List.init 8 ~f:(fun i -> (b lsr i) land 1) in
    (0 :: data) @ [ 1 lxor List.fold data ~init:0 ~f:( lxor ); 1 ]
  in
  let bits = List.init preamble ~f:(fun _ -> 1) @ List.concat_map (bytes @ [ checksum ]) ~f:byte in
  let level = ref 0 in
  let cells =
    List.concat_map bits ~f:(fun b ->
      let first = 1 - !level in
      let second = if b = 1 then 1 - first else first in
      level := second;
      [ first; second ])
  in
  cells @ List.init 4 ~f:(fun _ -> 1 - !level) @ List.init 8 ~f:(fun _ -> 0)
;;

(* How long a Qi message is, from its header: the standard's table. *)
let qi_message_length header =
  if header < 0x20
  then 1
  else if header < 0x80
  then 2 + ((header - 32) / 16)
  else if header < 0xE0
  then 8 + ((header - 128) / 8)
  else 20 + ((header - 224) / 4)
;;

(* An EM4100 tag's 64 bits as a reader sees them, Manchester coded, two
   cells to a bit (a bit is 64 periods of the 125 kHz field: 512 us): nine
   ones; the 8-bit version and 32-bit number as ten groups of four bits,
   each followed by its even parity; four column parities; and a stop bit
   0. A 1 is high then low. A tag repeats them for as long as it is in the
   field: [repeats] times here, and the line is low again after the
   last. *)
let em4100_bits ~version ~id =
  let nibbles =
    List.init 2 ~f:(fun i -> (version lsr (4 * (1 - i))) land 0xF)
    @ List.init 8 ~f:(fun i -> (id lsr (4 * (7 - i))) land 0xF)
  in
  let row n = List.init 4 ~f:(fun i -> (n lsr (3 - i)) land 1) in
  let parity bits = List.fold bits ~init:0 ~f:( lxor ) in
  List.init 9 ~f:(fun _ -> 1)
  @ List.concat_map nibbles ~f:(fun n -> row n @ [ parity (row n) ])
  @ List.init 4 ~f:(fun column -> parity (List.map nibbles ~f:(fun n -> (n lsr (3 - column)) land 1)))
  @ [ 0 ]
;;

let em4100_cells ?(repeats = 1) ~version ~id () =
  List.concat (List.init repeats ~f:(fun _ -> em4100_bits ~version ~id))
  |> List.concat_map ~f:(fun b -> if b = 1 then [ 1; 0 ] else [ 0; 1 ])
  |> fun cells -> cells @ [ 0 ]
;;

let morse_code =
  [ 'a', ".-"; 'b', "-..."; 'c', "-.-."; 'd', "-.."; 'e', "."; 'f', "..-."; 'g', "--."; 'h', "...."
  ; 'i', ".."; 'j', ".---"; 'k', "-.-"; 'l', ".-.."; 'm', "--"; 'n', "-."; 'o', "---"; 'p', ".--."
  ; 'q', "--.-"; 'r', ".-."; 's', "..."; 't', "-"; 'u', "..-"; 'v', "...-"; 'w', ".--"; 'x', "-..-"
  ; 'y', "-.--"; 'z', "--.."; '0', "-----"; '1', ".----"; '2', "..---"; '3', "...--"; '4', "....-"
  ; '5', "....."; '6', "-...."; '7', "--..."; '8', "---.."; '9', "----."
  ]
;;

(* Morse code, one cell to a dot: a dash is three dots long, the gap inside
   a letter one, between letters three and between words seven. Seven
   cells of silence end the text. *)
let morse_cells text =
  String.split (String.lowercase text) ~on:' '
  |> List.filter ~f:(fun w -> not (String.is_empty w))
  |> List.map ~f:(fun word ->
    String.to_list word
    |> List.map ~f:(fun c ->
      List.Assoc.find_exn morse_code c ~equal:Char.equal
      |> String.to_list
      |> List.map ~f:(fun mark -> if Char.equal mark '-' then [ 1; 1; 1 ] else [ 1 ])
      |> List.intersperse ~sep:[ 0 ]
      |> List.concat)
    |> List.intersperse ~sep:[ 0; 0; 0 ]
    |> List.concat)
  |> List.intersperse ~sep:(List.init 7 ~f:(fun _ -> 0))
  |> List.concat
  |> fun cells -> cells @ List.init 7 ~f:(fun _ -> 0)
;;


(* An EM4100 tag's answer with the whole frame made on the chip: the host
   gives the ten nibbles of the version and the number, and the chip adds
   the header, every row's parity, the four column parities and the stop
   bit. 64 bits, Manchester coded, each 64 periods of the reader's 125 kHz
   field: nine 1s; ten rows of four bits, most significant first, each
   followed by its even parity; the four columns' even parities; a 0. A 1
   is high then low. Frames follow each other with no gap while the host
   says another is coming; after the last the line rests low.

   Pins: P0 = the signal that switches the tag's load, push-pull. Config:
   [em4100_tx_config]: set_base 0; threshold 4; out most significant bit
   first; the CRC register as a 4-bit exclusive-or of the rows (polynomial
   0x8, from 0); start at [start]; CLKDIV is the clock over the field: a
   half bit is 32 ticks, a bit 64.

   Host protocol: ten TX words a frame ([em4100_tx_words]), a nibble each
   in bits 15:12, the version's two first. In the tenth, bit 11 says that
   another frame follows straight on.

   How: the CRC register takes one bit from every OUT, and with polynomial
   0x8 it is a 4-bit register that shifts each bit in at the top: after
   four bits it holds the exclusive-or of what it held and those four. So
   it is the column parities, kept as the rows go by, with nothing else to
   do. A row's own parity is Y, flipped by every 1. The column parities come
   out of the register first column in bit 0, and are reversed through the
   ISR to go out in order. A bit's level changes at t0 and t32 of its 64
   ticks, and the jump to the next bit lands exactly on its t0 (a block
   entered by the conditional jump starts a tick early, with a nop). *)
let em4100_tx =
  {|
hdr:    set pins, 1 [15]        ; header cells 1 to 8, a 1 each: t0
        nop [15]                ; t16
        set pins, 0 [15]        ; t32
        nop [14]                ; t48..t62
        jmp y-- hdr             ; t63
        set pins, 1 [15]        ; header cell 9: t0
        nop [15]                ; t16
        set pins, 0             ; t32
        set y, 0                ; t33: the row's parity so far
        out x, 1                ; t34: its first bit
        nop [15]                ; t35..t50
        nop [10]                ; t51..t61
        jmp !x B0               ; t62
        jmp B1                  ; t63
B0:     nop                     ; t63: a 0, low then high
        set pins, 0 [15]        ; t0
        nop [15]                ; t16
        set pins, 1             ; t32
        jmp tail                ; t33
B1:     set pins, 1             ; a 1, high then low: t0
        jmp !y b1z              ; t1: the parity flips
        set y, 0                ; t2
        jmp b1w                 ; t3
b1z:    set y, 1                ; t2
        nop                     ; t3
b1w:    nop [15]                ; t4..t19
        nop [11]                ; t20..t31
        set pins, 0             ; t32
        nop                     ; t33
tail:   jmp !osre more          ; t34: is the row's nibble over?
        nop [15]                ; t35..t50
        nop [10]                ; t51..t61
        jmp !y P0               ; t62: its even parity bit next
        jmp P1                  ; t63
more:   out x, 1                ; t35: the next bit
        nop [15]                ; t36..t51
        nop [9]                 ; t52..t61
        jmp !x B0               ; t62
        jmp B1                  ; t63
P0:     nop                     ; t63: parity 0
        set pins, 0 [15]        ; t0
        nop [15]                ; t16
        set pins, 1             ; t32
        jmp ptail               ; t33
P1:     set pins, 1 [15]        ; parity 1: t0
        nop [15]                ; t16
        set pins, 0             ; t32
        nop                     ; t33
ptail:  mov x, isr              ; t34: rows left
        jmp x-- prow            ; t35
        set page, 1             ; t36: none: the column parities
        jmp cols                ; t37
.page 0
prow:   mov isr, x              ; t36
        set y, 0                ; t37
        pull                    ; t38: the next row
        out x, 1                ; t39: its first bit
        nop [15]                ; t40..t55
        nop [5]                 ; t56..t61
        jmp !x B0               ; t62
        jmp B1                  ; t63

.align
start:  set pins, 0             ; the line rests low
        pull                    ; the first row of a tag (stalls, line low)
        mov crc, null           ; the column parities start from 0
        set x, 9
        mov isr, x              ; the rows after the first
        set y, 7                ; header cells 1 to 8
        set page, 0
        jmp hdr
.page 1
cols:   mov x, crc              ; t38: column parities, the first in bit 0
        out y, 1                ; t39: another tag follows? (bit 11, last row)
        mov osr, x              ; t40
        out null, 12            ; t41
        out x, 1                ; t42: reversed through the ISR, so that
        in x, 1                 ; t43: the first goes out first
        out x, 1                ; t44
        in x, 1                 ; t45
        out x, 1                ; t46
        in x, 1                 ; t47
        out x, 1                ; t48
        in x, 1                 ; t49
        mov osr, isr            ; t50
        out x, 1                ; t51: the first
        nop [9]                 ; t52..t61
        jmp !x C0               ; t62
        jmp C1                  ; t63
C0:     nop                     ; t63
        set pins, 0 [15]        ; t0
        nop [15]                ; t16
        set pins, 1             ; t32
        jmp ctail               ; t33
C1:     set pins, 1 [15]        ; t0
        nop [15]                ; t16
        set pins, 0             ; t32
        nop                     ; t33
ctail:  jmp !osre cmore         ; t34
        nop [15]                ; t35..t50
        nop [11]                ; t51..t62
        jmp S0                  ; t63: the stop bit
cmore:  out x, 1                ; t35
        nop [15]                ; t36..t51
        nop [9]                 ; t52..t61
        jmp !x C0               ; t62
        jmp C1                  ; t63
S0:     set pins, 0 [15]        ; stop bit 0: t0
        nop [15]                ; t16
        set pins, 1             ; t32
        jmp !y last             ; t33
        pull                    ; t34: another tag, straight on
        mov crc, null           ; t35
        set x, 9                ; t36
        mov isr, x              ; t37
        set y, 7                ; t38
        set page, 0             ; t39
        nop [15]                ; t40..t55
        nop [6]                 ; t56..t62
        jmp hdr                 ; t63
.page 1
last:   nop [15]                ; t34..t49
        nop [12]                ; t50..t62
        jmp start               ; t63: low from the next t0
|}
;;

let em4100_tx_config ~clkdiv source =
  { Isa.Thread_config.default with
    set_base = 0
  ; set_count = 1
  ; threshold = 4
  ; out_msb_first = true
  ; crc_poly = 0x8
  ; crc_init = 0
  ; start = Asm.label source "start"
  ; clkdiv
  }
;;

(* A tag's ten words, [more] if another tag follows straight on. *)
let em4100_tx_words ?(more = false) ~version ~id () =
  let nibbles = [ (version lsr 4) land 0xF; version land 0xF ] @ List.init 8 ~f:(fun k -> (id lsr (28 - (4 * k))) land 0xF) in
  List.mapi nibbles ~f:(fun i n -> (n lsl 12) lor if i = 9 && more then 1 lsl 11 else 0)
;;

(* Qi packets made on the chip: the host gives the header and the message
   bytes, and the chip sends the preamble, frames each byte with its start
   bit, odd parity and stop bit, and adds the checksum, the exclusive-or of
   them all. The signal is the one [qi_cells] describes: 2 kbit/s, the line
   changing at the start of every bit and in the middle of a 1; a preamble
   of eleven 1s; after the checksum's stop bit one more change, two bit
   times there, and the line low.

   Pins: P0 = the signal that switches the receiver's modulation load,
   push-pull. Config: [qi_tx_config]: set_base 0; threshold 8; the CRC
   register follows IN, polynomial 0x400 from 0; start at [start]; CLKDIV is
   the clock over 400 kHz: a bit is 200 ticks.

   Host protocol: one TX word a byte ([qi_tx_words]), in bits 7:0, the
   header first; bit 8 marks the packet's last byte. The next packet waits
   for its header with the line low.

   How: before a byte goes out, a loop shifts its bits from the OSR into the
   ISR, with its parity in which of two copies of the loop is running, and
   adds the parity bit, the stop bit and the byte's flags; the ISR then
   becomes the OSR, with a 0 below the frame for the start bit. Those eleven
   IN bits a byte also go to the CRC register, which with polynomial 0x400
   is an 11-bit exclusive-or of the frames: its low byte is the checksum.
   The line's level is kept in the ISR while a byte is sent and in Y while
   the next is built, in the last bit's second half; a bit's changes come at
   t0 and t100 of its 200 ticks whichever way the program goes. *)
let qi_tx =
  {|
bit:    mov x, isr              ; t198: the line's level, kept in the ISR
        jmp !x up               ; t199
        set pins, 0             ; t0: every bit starts with a change
        mov isr, null           ; t1
        jmp got                 ; t2
up:     set pins, 1             ; t0
        set x, 1                ; t1
        mov isr, x              ; t2
got:    out x, 1                ; t3: the bit
        jmp !x zero             ; t4
        set x, 22               ; t5..t97
bw1:    jmp x-- bw1 [3]
        mov x, isr              ; t98
        jmp !x up2              ; t99
        set pins, 0             ; t100: a 1 changes in its middle too
        mov isr, null           ; t101
        jmp mid                 ; t102
up2:    set pins, 1             ; t100
        set x, 1                ; t101
        mov isr, x              ; t102
mid:    jmp y-- rest            ; t103: more bits in this byte?
        out x, 2                ; t104: no, the stop bit: this byte's flags
        mov y, isr              ; t105: the level, kept in Y for now
        jmp !x pnext            ; t106: 0, another byte
        set page, 1             ; t107: 1, the checksum next; 2, the end
        jmp x-- dec             ; t108
.page 0
pnext:  pull                    ; t107: the next byte
pentry: jmp build [11]          ; t108..t119
build:  mov isr, null           ; t120: the byte's bits into the ISR (and the
ppE:    out x, 1                ; checksum register), its parity in which of
        in x, 1                 ; these two loops runs: 4 ticks a bit, t121..
        jmp !x ez
        jmp !isrf ppO
        jmp pO
ez:     jmp !isrf ppE
        jmp pE
ppO:    out x, 1
        in x, 1
        jmp !x oz
        jmp !isrf ppE
        jmp pE
oz:     jmp !isrf ppO
        jmp pO
pO:     in null, 1              ; t154: an odd count of 1s: parity 0
        jmp pst                 ; t155
pE:     set x, 1                ; t154: an even count: parity 1
        in x, 1                 ; t155
pst:    set x, 1                ; t156
        in x, 1                 ; t157: the stop bit
        out x, 2                ; t158: the flags, for after it
        in x, 2                 ; t159
        mov osr, isr            ; t160
        out null, 3             ; t161: the 0 below the frame is its start bit
        mov isr, y              ; t162: the level back
        set y, 10               ; t163: eleven bits
        set x, 31               ; t164..t196
bw5:    jmp x-- bw5
        jmp bit                 ; t197
zero:   set x, 31 [1]           ; t5..t102
bw0:    jmp x-- bw0 [2]
        jmp y-- rest            ; t103 (a 0 is never a stop bit)
rest:   set x, 22               ; t104..t196
bw2:    jmp x-- bw2 [3]
        jmp bit                 ; t197

.align
start:  set pins, 0             ; the line rests low
idle:   pull                    ; a packet's header (stalls, line low)
        mov crc, null           ; the checksum starts from 0
        set y, 10               ; the preamble: eleven 1s, from low
pre:    set pins, 1             ; t0
        set x, 13               ; t1..t99
pw1:    jmp x-- pw1 [6]
        set pins, 0             ; t100
        jmp y-- pmore           ; t101
        set y, 0                ; t102: the line is low
        set page, 0             ; t103
        jmp pentry [3]          ; t104..t107
.page 1
pmore:  set x, 31               ; t102..t198
pw2:    jmp x-- pw2 [2]
        jmp pre                 ; t199
dec:    jmp !x csum             ; t109
        jmp end                 ; t110
csum:   mov x, crc              ; t110: the checksum, the register's low byte
        mov isr, null           ; t111
        in x, 8                 ; t112
        in null, 1              ; t113
        set x, 1                ; t114
        in x, 1                 ; t115
        in null, 6              ; t116: checksum | 2 << 8, 2 meaning "the end"
        mov osr, isr            ; t117
        set page, 0             ; t118
        jmp build               ; t119
.page 1
end:    set x, 28               ; t111..t198: after the checksum's stop bit
ew:     jmp x-- ew [2]
        jmp !y eup              ; t199: the line changes once more,
        set pins, 0             ; t200
        jmp erest               ; t201
eup:    set pins, 1             ; t200
        set x, 27 [6]           ; t201..t599: two bit times
ew2:    jmp x-- ew2 [13]
        set pins, 0             ; t600
erest:  set y, 1                ; then rests low
er1:    set x, 31
er2:    jmp x-- er2 [15]
        jmp y-- er1
        jmp idle
|}
;;

let qi_tx_config ~clkdiv source =
  { Isa.Thread_config.default with
    set_base = 0
  ; set_count = 1
  ; threshold = 8
  ; crc_in = true
  ; crc_poly = 0x400
  ; crc_init = 0
  ; start = Asm.label source "start"
  ; clkdiv
  }
;;

let qi_tx_words ~header message =
  let bytes = header :: message in
  List.mapi bytes ~f:(fun i b -> (b land 0xFF) lor if i = List.length bytes - 1 then 1 lsl 8 else 0)
;;

(* Morse code keyed by the chip: the host gives each letter's dots and
   dashes, and the chip times them: a dot one unit of key down, a dash
   three, one unit up between them, three between letters and seven
   between words.

   Pins: P0 = the key, push-pull, high = down. Config: [morse_tx_config]:
   set_base 0; threshold 16; out most significant bit first; CLKDIV is a
   unit over 10 ticks: 60,000 for 60 ms (20 words a minute) at 10 MHz.

   Host protocol: one TX word a letter ([morse_tx_words]): the number of
   marks less one in bits 15:13, the marks from bit 12 down, 1 for a dash,
   and bit 0 set on a word's last letter. The key stays up while the host
   has no more. *)
let morse_tx =
  {|
start:  set pins, 0             ; the key is up
        jmp tail
el:     set pins, 1 [8]         ; key down: t0..t8
        jmp !x dot              ; t9: a dot, or
        nop [15]                ; a dash: t10..t25
        nop [3]                 ; t26..t29
dot:    set pins, 0 [7]         ; key up: t0..t7
        out x, 1                ; t8: the next element
        jmp y-- el              ; t9
        mov x, osr              ; t10: the letter is over; the word too?
        jmp !x lgap             ; t11
        set x, 25               ; t12..t64: a word's gap, 7 units
ww:     jmp x-- ww [1]
        jmp tail                ; t65
lgap:   nop [13]                ; t12..t25: a letter's gap, 3 units
tail:   pull                    ; t26: the next letter
        out y, 3                ; t27: its elements, less one
        out x, 1                ; t28: the first
        jmp el                  ; t29
|}
;;

let morse_tx_config ~clkdiv =
  { Isa.Thread_config.default with set_base = 0; set_count = 1; threshold = 16; out_msb_first = true; clkdiv }
;;

let morse_tx_words text =
  String.split (String.lowercase text) ~on:' '
  |> List.filter ~f:(fun w -> not (String.is_empty w))
  |> List.concat_map ~f:(fun word ->
    String.to_list word
    |> List.mapi ~f:(fun i c ->
      let code = List.Assoc.find_exn morse_code c ~equal:Char.equal in
      let marks =
        String.foldi code ~init:0 ~f:(fun k acc mark -> if Char.equal mark '-' then acc lor (1 lsl (12 - k)) else acc)
      in
      ((String.length code - 1) lsl 13) lor marks lor if i = String.length word - 1 then 1 else 0))
;;

(* TDM audio (the DSP or PCM format of audio codecs): one data line
   carrying a frame of several 16-bit samples, one slot after another, with
   a pulse on the frame sync line to mark where the frame begins.

   Pins: P0 = BCLK and P1 = FSYNC (side-set), P2 = DATA, all push-pull.
   Config: [tdm_tx_config]: sideset_base 0, sideset_count 2; out_base 2,
   out_count 1; threshold 16; out most significant bit first.

   Host protocol: the first TX word is the slots in a frame, less one;
   after it one word per sample, slot 0 of
   the first frame first.

   On the wire: DATA and FSYNC change as BCLK falls and are read as it
   rises. FSYNC is high for one bit, the one before a frame's first: the
   last bit of the frame before (and one clock with nothing in it ahead of
   the first frame). Samples go most significant bit first.

   Timing: BCLK is 2 ticks low and 2 high, as in [i2s_tx]. The next sample
   is fetched inside the last bit, so the clock never stretches while the
   host keeps up; with the TX FIFO empty the thread stalls with BCLK low. *)
let tdm_tx =
  {|
        .side_set 2
        pull              side 0       ; slots in a frame, less one
        mov isr, osr      side 0       ; kept in the ISR
        mov y, isr        side 0
        jmp sync          side 0
bit:    out pins, 1       side 0 [1]   ; bits 15..2 of a sample: BCLK low,
        jmp x-- bit       side 1 [1]   ; and high
        out pins, 1       side 0 [1]   ; bit 1
        jmp !y last       side 1       ; the frame's last slot?
        nop               side 1
        out pins, 1       side 0       ; bit 0
        pull              side 0       ; the next slot's sample
        set x, 13         side 1
        jmp y-- bit       side 1
last:   mov y, isr        side 1       ; slots, for the next frame
sync:   out pins, 1       side 2       ; bit 0 with FSYNC high
        pull              side 2       ; the next frame's first sample
        set x, 13         side 3
        jmp bit           side 3
|}
;;

let tdm_tx_config ~clkdiv =
  { Isa.Thread_config.default with
    sideset_base = 0
  ; sideset_count = 2
  ; out_base = 2
  ; out_count = 1
  ; threshold = 16
  ; out_msb_first = true
  ; clkdiv
  }
;;

(* The TX words for [frames], each a list of [slots] samples. *)
let tdm_words ~slots frames = (slots - 1) :: List.concat frames

(* TLC5620 (a serial quad 8-bit DAC): 11 bits clocked in, a pulse on LOAD
   to put them in the chosen DAC's latch, and a pulse on LDAC to bring the
   latched values to all four outputs together.

   Pins: P0 = CLK (side-set), P1 = DATA, P2 = LOAD, P3 = LDAC, all
   push-pull. Config: [tlc5620_config]: sideset_base 0, sideset_count 1;
   out_base 1, out_count 1; set_base 2, set_count 2; out most significant
   bit first; a tick of 100 ns or more (CLKDIV 1 at 10 MHz, 5 at 50 MHz).

   Host protocol: one TX word per write ([tlc5620_word]): the DAC (0 to 3)
   in bits 15:14, the range bit (1 doubles the output) in bit 13, the value
   in bits 12:5, and bit 4 set to pulse LDAC after it. With LDAC pulsed
   only on the last of several writes, their outputs change together.

   On the wire: DATA changes as CLK rises and the DAC takes it as CLK
   falls; LOAD and LDAC are low for three ticks. *)
let tlc5620 =
  {|
        .side_set 1
        set pins, 3       side 0       ; LOAD and LDAC high
next:   pull              side 0       ; a write
        set x, 10         side 0
bit:    out pins, 1       side 1       ; DATA, as CLK rises
        jmp x-- bit       side 0       ; taken as CLK falls
        set pins, 2       side 0 [2]   ; LOAD low: into the DAC's latch
        set pins, 3       side 0
        out x, 1          side 0       ; the outputs too?
        jmp !x next       side 0
        set pins, 1       side 0 [2]   ; LDAC low
        set pins, 3       side 0
        jmp next          side 0
|}
;;

let tlc5620_config ~clkdiv =
  { Isa.Thread_config.default with
    sideset_base = 0
  ; sideset_count = 1
  ; out_base = 1
  ; out_count = 1
  ; set_base = 2
  ; set_count = 2
  ; threshold = 16
  ; out_msb_first = true
  ; clkdiv
  }
;;

let tlc5620_word ~dac ~double ~value ~update =
  (dac lsl 14) lor (Bool.to_int double lsl 13) lor (value lsl 5) lor (Bool.to_int update lsl 4)
;;

(* Sony SIRC infrared transmitter, the 40 kHz carrier included, so the pin
   drives an IR LED. The program does the whole frame from the bits: the
   start burst, the code of every bit, and the frame period.

   SIRC counts in units of 600 us (24 carrier periods). A frame is a start
   burst of 4 units, then for each bit a unit dark and a burst, 2 units for
   a 1 and 1 for a 0; the bits go least significant first: 7 of command,
   then 5 of address (12-bit frames), 8 of address (15-bit) or 5 of address
   and 8 extended (20-bit). A remote repeats a frame every 45 ms, start to
   start, and so does this program: it counts the units each frame uses
   and stays dark for the rest of 75, so frames from the FIFO start
   exactly 45 ms apart (later, only if the host is late).

   Pins: P0 = the LED, push-pull, high = lit (side-set). Config:
   [sirc_tx_config]: sideset_base 0, sideset_count 1; threshold 16; in
   most significant bit first (the ISR holds the period's count, built
   with IN); CLKDIV makes a tick half a carrier period: 125 for 40 kHz at
   10 MHz, 625 at 50 MHz. A unit is 48 ticks.

   Host protocol, one frame at a time ([sirc_words]):
     TX word 0 : the number of bits: 12, 15 or 20
     TX word 1 : the frame's first 16 bits, the first in bit 0: the
                 command in bits 6:0, the address from bit 7 up
     TX word 2 : (20-bit frames) the last four bits, in bits 3:0
   The data words are taken before the start burst begins, and the second
   during the frame, so a 20-bit frame needs all three in the FIFO.

   Registers: X counts carrier periods and holds each bit; Y counts the
   bits; the ISR is the count of the period's units still to go. *)
let sirc_tx =
  {|
        .side_set 1
next:   pull                side 0      ; the number of bits
        out y, 16           side 0
        set x, 17           side 0      ; ISR = 17 x 4 + 3 = 71: the units of
        mov isr, x          side 0      ;   the 75 (45 ms) left after the
        set x, 3            side 0      ;   start burst
        in x, 2             side 0
        pull                side 0      ; the first 16 bits
        set x, 23           side 0 [6]  ; the start burst: 4 units
        jmp burst           side 0
bit:    mov x, isr          side 0 [7]  ; a bit: first a unit dark, 48 ticks;
        jmp x-- d1          side 0 [7]  ;   the period loses two units, this
d1:     jmp x-- d2          side 0 [7]  ;   one and the burst's first
d2:     mov isr, x          side 0 [7]
        jmp !osre have      side 0
        pull                side 0      ; a 20-bit frame's last four bits
got:    out x, 1            side 0 [6]  ; the bit
        jmp !x zero         side 0
        mov x, isr          side 0      ; a 1: the burst's second unit
        jmp x-- d3          side 0
d3:     mov isr, x          side 0
        set x, 11           side 0      ; a burst of 2 units
        jmp burst           side 0
zero:   set x, 5            side 0 [4]  ; a burst of 1 unit
burst:  nop                 side 1      ; four carrier periods, lit a tick
        nop                 side 0      ;   and dark a tick
        nop                 side 1
        nop                 side 0
        nop                 side 1
        nop                 side 0
        nop                 side 1
        jmp x-- burst       side 0
        jmp y-- bit         side 0      ; the next bit, or the end of the frame:
        mov x, isr          side 0 [7]  ;   dark for the units the period has
        jmp x-- g0          side 0 [7]  ;   left, two of them as the ticks
g0:     jmp x-- g           side 0 [7]  ;   around this loop
g:      set y, 4            side 0 [3]  ; a unit
g1:     jmp y-- g1          side 0 [7]
        jmp x-- g           side 0 [3]
        jmp next            side 0 [7]
have:   jmp got             side 0      ; as long as the pull it stands for
|}
;;

let sirc_tx_config ~clkdiv =
  { Isa.Thread_config.default with
    sideset_base = 0
  ; sideset_count = 1
  ; threshold = 16
  ; in_msb_first = true
  ; clkdiv
  }
;;

(* The TX words for a frame: [bits] is 12, 15 or 20. The address takes
   the bits after the command's 7, and in a 20-bit frame [extended] the
   last 8. *)
let sirc_words ~bits ~command ~address ?(extended = 0) () =
  let frame = command lor (address lsl 7) lor (extended lsl 12) in
  bits :: (frame land 0xFFFF) :: (if bits > 16 then [ frame lsr 16 ] else [])
;;

(* SLE 4442 memory card reader (the Siemens / Infineon "SLE 4432/4442"
   protected memory cards, and others with the same 3-wire protocol). The
   program is the card reader's side of it: the reset and the card's
   answer to it, a command with its START and STOP conditions, and the
   card's output clocked in, with the extra clock that ends it.

   The card's rules: I/O changes only on a falling edge of CLK (from the
   card) or while CLK is low (from the reader), except for START (I/O
   falling while CLK is high) and STOP (I/O rising while CLK is high). A
   reset is RST high with one clock pulse during it; when RST falls the
   card puts the first bit of its answer on I/O, and 31 more clocks give
   the rest of 32 bits; the 33rd releases I/O. A command is START, three
   bytes (control, address, data), each least significant bit first,
   taken as CLK rises, then a 25th clock during which STOP comes. A read
   command's output then starts on the next falling edge, one bit per
   clock, and one clock after the last bit releases I/O.

   Pins: P0 = RST, P1 = CLK, push-pull; P2 = I/O, open-drain (the card's
   output is open-drain too, so the line needs its pull-up). Config:
   [sle4442_config]: sideset_base 1, sideset_count 1; set_base 0,
   set_count 3 (RST, CLK under side-set, I/O); out_base 2, out_count 1;
   in_base 2; threshold 16; CLKDIV makes a tick 5 us (50 at 10 MHz, 250 at
   50 MHz). CLK is then 40 kHz (25 us a clock, 15 low and 10 high; longer
   between bytes), inside the card's 7 to 50 kHz and its 9 us minimum
   high and low; I/O changes 5 us after CLK falls and 10 us before it
   rises; RST is high for 30 us.

   Host protocol, one operation at a time ([sle4442_words]):
     TX word 0 : [8:0] the number of bytes to clock in at the end (0 to
                 511), [9] reset first, [10] a command first
     TX word 1 : (a command) control byte in bits 7:0, address in 15:8
     TX word 2 : (a command) data byte in bits 15:8, and bit 0 set
     RX        : one word per byte clocked in, the byte in bits 7:0
   After the bytes comes one more clock, as the card asks to end its
   output. The answer to reset is 4 bytes; Read Main Memory (0x30) from
   address N is 256 - N.

   A command starts only when both its words are in hand. Then the program
   waits for no one but the RX FIFO: if the host lets it fill, CLK stays
   low until there is room. *)
let sle4442 =
  {|
        .side_set 1
        set pins, 4         side 0      ; RST low, I/O released
next:   pull                side 0      ; bytes, reset, command
        out y, 9            side 0
        out x, 1            side 0
        jmp !x nr           side 0
        set pins, 5         side 0 [1]  ; RST high, 10 us before CLK rises
        nop                 side 1 [1]  ; a clock pulse while RST is high
        nop                 side 0 [1]
        set pins, 4         side 0 [1]  ; RST low: the answer's first bit is on I/O
nr:     out x, 1            side 0
        jmp !x data         side 0
        pull                side 0      ; control and address
        mov isr, osr        side 0
        pull                side 0      ; data, then bit 0 set
        mov x, osr          side 0
        mov osr, isr        side 0
        nop                 side 1 [1]  ; CLK high, I/O released
        set pins, 0         side 1 [1]  ; I/O falls while CLK is high: START
cbit:   nop                 side 0      ; CLK falls; I/O held a tick
        out pins, 1         side 0 [1]  ; the next bit
        jmp !osre cbit      side 1 [1]  ; the card takes it as CLK rises
        jmp !x stop         side 1      ; both words sent?
        mov osr, x          side 1      ; no: the data byte, as the last 8
        out null, 8         side 1      ;   bits of the OSR
        set x, 0            side 1
        jmp cbit            side 1
stop:   nop                 side 0      ; CLK falls
        set pins, 0         side 0 [1]  ; I/O low
        nop                 side 1 [1]  ; the 25th clock
        set pins, 4         side 1 [1]  ; I/O rises while CLK is high: STOP
data:   jmp y-- byte        side 0      ; Y bytes from the card,
        nop                 side 0 [2]  ;   then one more clock
        nop                 side 1 [1]
        jmp next            side 0
byte:   set x, 7            side 0
bit:    nop                 side 0 [2]  ; CLK low 15 us: the card's next bit
        in pins, 1          side 1      ; read as CLK rises
        jmp x-- bit         side 1
        push                side 0
        jmp data            side 0
|}
;;

let sle4442_config ~clkdiv =
  { Isa.Thread_config.default with
    sideset_base = 1
  ; sideset_count = 1
  ; set_base = 0
  ; set_count = 3
  ; out_base = 2
  ; out_count = 1
  ; in_base = 2
  ; threshold = 16
  ; clkdiv
  }
;;

(* The TX words for an operation: a reset, or a command (control, address,
   data), or neither, then [bytes] clocked in. *)
let sle4442_words ?(reset = false) ?command ~bytes () =
  let flags = (Bool.to_int reset lsl 9) lor (Bool.to_int (Option.is_some command) lsl 10) in
  (bytes lor flags)
  ::
  (match command with
   | None -> []
   | Some (control, address, data) -> [ control lor (address lsl 8); (data lsl 8) lor 1 ])
;;

(* PWM, and so RC servo pulses: a pin high for one count and low for
   another, over and over.

   Pins: P0, push-pull (side-set). Config: [pwm_config]: sideset_base 0,
   sideset_count 1; CLKDIV sets the tick.

   Host protocol: two TX words when the thread starts: H then L. The pin
   is then high for H + 2 ticks and low for L + 3, for as long as the thread
   runs ([pwm_words] does the sums). To change them the host stops the
   thread, which leaves the pin as it is, and starts it with two new
   words.

   A servo wants 1 to 2 ms high every 20 ms: with a tick of 1 us (CLKDIV
   10 at 10 MHz), 1.5 ms is H = 1498 and L = 18497. *)
let pwm =
  {|
        .side_set 1
        pull             side 0
        mov isr, osr     side 0     ; the high count, kept in the ISR
        pull             side 0     ; the low count stays in the OSR
high:   mov x, isr       side 1
h:      jmp x-- h        side 1
        mov x, osr       side 0
l:      jmp x-- l        side 0
        jmp high         side 0
|}
;;

let pwm_config = { Isa.Thread_config.default with sideset_base = 0; sideset_count = 1 }

(* The two words for a pin high [high] ticks in every [period]. *)
let pwm_words ~high ~period = [ high - 2; period - high - 3 ]

(* NES gamepad, read as the console reads it: a pulse on the latch line
   makes the pad's shift register take in its eight buttons, and eight
   clocks bring them out, A first; a pressed button reads 0.

   Pins: P0 = latch and P1 = clock (side-set, push-pull), P2 = data, an
   input. Config: [nes_pad_config]: sideset_base 0, sideset_count 2;
   in_base 2; threshold 8; in_msb_first; CLKDIV sets the tick to 3 us: 30
   at 10 MHz.

   Host protocol: any TX word asks for one reading; the RX word is the
   buttons, A in bit 7, then B, Select, Start, Up, Down, Left, Right.

   Timing, as the console's: latch high 12 us, then the clock, idle high,
   low 6 us and high 6 us for each button. A button is read as the clock
   falls; the pad moves to the next as it rises. *)
let nes_pad =
  {|
        .side_set 2                 ; bit 0 the latch, bit 1 the clock
next:   pull           side 2       ; until the host asks
        nop            side 3 [3]   ; latch: the pad takes in its buttons
        set x, 7       side 2 [1]
bit:    in pins, 1     side 0 [1]   ; read a button; the clock falls
        jmp x-- bit    side 2 [1]   ; the clock rises: the pad moves on
        push           side 2
        jmp next       side 2
|}
;;

let nes_pad_config =
  { Isa.Thread_config.default with
    sideset_base = 0
  ; sideset_count = 2
  ; in_base = 2
  ; threshold = 8
  ; in_msb_first = true
  }
;;

(* Futaba SBUS transmitter: the serial bus a radio control receiver sends
   its channels on, to a flight controller or to servos. It is a UART
   turned upside down: the line rests low, a start bit is high, then 8
   data bits least significant first, each sent as its opposite, an even
   parity bit sent as its opposite, and two stop bits low, at 100 kbit/s.

   The firmware makes each character from a plain byte: the start bit, the
   inversion of every bit, the parity and the stop bits are its work. No
   instruction inverts a pin or a register, so a data bit goes to X and
   [jmp x--] takes one from it: X's bit 0 is then the bit's opposite, and
   [mov pins, x] puts that on the line. The parity is kept by the CRC
   register, which takes every bit OUT shifts: with the polynomial 1 its
   bit 0 is the parity of the bits so far, and read with [crc_invert] it
   comes back as the level the line needs.

   Pins: P0 = the line, push-pull, low while there is nothing to send.
   Config: [sbus_tx_config]: threshold 8; crc_poly 1, crc_init 0,
   crc_invert; the rest as reset.

   Host protocol on the TX FIFO ([sbus_tx_words]):
     word 0  : bit time - 6, in clock cycles: 94 for 100 kbit/s at 10 MHz,
               494 at 50 MHz (both exact)
     then    : one byte per word
   An SBUS message is 25 bytes: 0x0F, the sixteen 11-bit channels packed
   least significant bit first into 22 bytes, a byte of flags, 0x00. The
   host packs them ([sbus_message]); the firmware does not count bytes.

   Timing: every bit is exactly one bit time, and back-to-back bytes have
   exactly two stop bits, so a message is 3 ms at 100 kbit/s. Between
   bytes the line rests low for as long as the host takes. *)
let sbus_tx =
  {|
        set pins, 0         ; the line rests low
        pull                ; bit time - 6
        mov y, osr
next:   pull                ; wait for a byte; the line stays low
        mov crc, null       ; the parity starts from 0
        set pins, 1 [1]     ; start bit: high
        mov x, y
start:  jmp x-- start
bit:    out x, 1            ; a data bit, LSB first; the CRC register takes it too
        jmp x-- inv         ; X = bit - 1: its bit 0 is the bit's opposite
inv:    mov pins, x         ; the bit, inverted
        mov x, y
hold:   jmp x-- hold
        jmp !osre bit       ; until all 8 are out
        mov x, crc [1]      ; the parity of the 8, read inverted
        mov pins, x         ; the parity bit, even, inverted
        mov x, y [3]
par:    jmp x-- par
        set pins, 0 [5]     ; two stop bits: low
        mov x, y
stop:   jmp x-- stop [1]
        jmp next
|}
;;

let sbus_tx_config = { Isa.Thread_config.default with crc_poly = 1; crc_init = 0; crc_invert = true }

(* An SBUS message's 25 bytes. Flags: bit 0 channel 17, bit 1 channel 18,
   bit 2 frame lost, bit 3 failsafe. *)
let sbus_message ~channels ~ch17 ~ch18 ~frame_lost ~failsafe =
  assert (List.length channels = 16 && List.for_all channels ~f:(fun v -> v >= 0 && v < 2048));
  let bits = List.concat_map channels ~f:(fun v -> List.init 11 ~f:(fun k -> (v lsr k) land 1)) in
  let packed =
    List.chunks_of bits ~length:8
    |> List.map ~f:(fun byte -> List.foldi byte ~init:0 ~f:(fun k acc b -> acc lor (b lsl k)))
  in
  let flag k b = Bool.to_int b lsl k in
  [ 0x0F ] @ packed @ [ flag 0 ch17 lor flag 1 ch18 lor flag 2 frame_lost lor flag 3 failsafe; 0x00 ]
;;

let sbus_tx_words ~bit_time bytes = (bit_time - 6) :: bytes

(* DShot, a flight controller's command to a motor's speed controller (ESC):
   16-bit frames on one wire, most significant bit first. Bits 15:5 are the
   value (0 disarms, 1 to 47 are commands, 48 to 2047 throttle), bit 4 asks
   the ESC for telemetry, and bits 3:0 are the checksum: the exclusive or of
   the three nibbles of the 12 bits before it. Every bit has the same
   period and begins with the line rising; a 0 is high for 37.5% of it and
   a 1 for 75%, the DShot600 numbers (625 ns and 1250 ns of 1670 ns).

   Pins: P0 = the line, push-pull (side-set), low between frames. Config:
   [dshot_config]: sideset_base 0, sideset_count 1; threshold 16; out most
   significant bit first, in least significant first; the CRC register
   with polynomial x^4 + 1 (0x8) from 0, whose remainder is that exclusive
   or. A bit is 8 ticks, so CLKDIV is the clock over eight times the bit
   rate, rounded: at 10 MHz, 2 is 625 kbit/s (DShot600, 4% fast), 4 is
   DShot300 and 8 DShot150, both 4% fast; at 50 MHz, 10 is DShot600 (4%
   fast) and 5 DShot1200, 21 and 42 DShot300 and DShot150 (1% slow).

   Host protocol: one TX word a frame, the value shifted left once with the
   telemetry bit below it, in bits 11:0 ([dshot_word]). The firmware makes
   the checksum: the CRC register follows the 12 bits, OUT to nowhere, and
   since it shifts right its remainder comes out reversed, so four OUTs
   and INs turn it round in the ISR, under the 12 bits. That takes 44
   ticks with the line low, so a frame's last fall and the next one's first
   rise are 47 ticks (5.9 bit times) apart or more; with the FIFO empty the
   line stays low. Bidirectional DShot is not made: see the cocotb test. *)
let dshot =
  {|
        .side_set 1
next:   pull                side 0      ; a frame: the 12 bits in 11:0
        mov y, osr          side 0      ; kept to send
        out null, 4         side 0      ; bits 15:12 are not sent
        mov crc, null       side 0      ; the checksum from 0
sum:    out null, 1         side 0      ; the CRC register follows the 12 bits
        jmp !osre sum       side 0
        mov osr, crc        side 0      ; the checksum, its first bit lowest
        out null, 12        side 0
rev:    out x, 1            side 0      ; turned round in the ISR, which
        in x, 1             side 0      ; shifts right
        jmp !osre rev       side 0
        in y, 12            side 0      ; the 12 bits above it
        mov osr, isr        side 0      ; the frame
bit:    out x, 1            side 0 [1]  ; the end of the bit before: low
        jmp !x zero         side 1 [2]  ; every bit is high for 3 ticks
        jmp !osre bit       side 1 [2]  ; a 1 for 3 more
        jmp next            side 0
zero:   jmp !osre bit       side 0 [2]  ; a 0 is low
        jmp next            side 0
|}
;;

let dshot_config ~clkdiv =
  { Isa.Thread_config.default with
    sideset_base = 0
  ; sideset_count = 1
  ; threshold = 16
  ; out_msb_first = true
  ; crc_poly = 0x8
  ; crc_init = 0
  ; clkdiv
  }
;;

let dshot_word ~value ~telemetry = (value lsl 1) lor Bool.to_int telemetry

(* XY2-100, the interface of laser galvanometer scanners: a clock at 2 MHz,
   a sync line, and one data line for each axis, every line a differential
   pair on the real cable and one pin here. Each axis's frame is 20 bits,
   data changing as the clock rises and read as it falls: three control
   bits, 001 for a 16-bit position; the position, most significant bit
   first; and even parity over the 20. SYNC is high for the first 19 bits
   and low for the parity bit, so a frame ends where SYNC is low. Frames
   follow one another with no gap, 100,000 a second.

   Two threads, one for each axis, since each makes its own parity on its
   CRC register (polynomial x + 1, from 1 for the control bits' one 1). This
   program, on thread 0, makes CLK and SYNC and sends X; [xy2_y], on thread
   1, sends Y, following thread 0's clock. CHAIN carries Y's position to
   it: the host sends both to thread 0.

   Pins: P0 = CLK and P1 = SYNC (side-set), P2 = X, all push-pull; P3 = Y,
   thread 1's. Config: [xy2_x_config] and [xy2_y_config], with the same
   CLKDIV, both threads enabled by one CTRL write with CHAIN. A bit is 5
   ticks, CLK high for 2 and low for 3, so CLKDIV 1 at 10 MHz and 5 at
   50 MHz give the 2 MHz clock.

   Host protocol: TX words to thread 0, two a frame, X's position and then
   Y's. The next frame's words are taken in the low half of the parity
   bit; when they are not there the clock waits there, low with SYNC low,
   so frames run with no gap only while the host keeps two words ahead
   (the packet buffer can). Y's word reaches thread 1 during bit 0. *)
let xy2_x =
  {|
        .side_set 2                     ; CLK, SYNC
frame:  pull             side 0         ; X's position, in the last bit's low half
        mov y, osr       side 0
        pull             side 0         ; Y's
        set pins, 0      side 3         ; bit 0: CLK rises, SYNC high; control 0
        mov x, osr       side 3
        in x, 16         side 2         ; CLK falls
        push             side 2         ; Y's position to thread 1, by the chain
        mov osr, y       side 2         ; X's to send
        set pins, 0      side 3         ; bit 1: control 0
        mov crc, null    side 3         ; the parity starts again
        nop              side 2 [2]
        set pins, 1      side 3 [1]     ; bit 2: control 1
        nop              side 2 [2]
bit:    out pins, 1      side 3 [1]     ; bits 3 to 18, the position
        jmp !osre bit    side 2 [2]
        mov pins, crc    side 1         ; bit 19, the parity; SYNC low
        jmp frame        side 1
|}
;;

(* XY2-100's Y axis, on thread 1, beside [xy2_x] on thread 0 (see there).
   It reads CLK on P0 and SYNC on P1, thread 0's outputs, which a thread
   sees a tick after they are written, and drives Y on P3. A wait on CLK
   low completes in the first low tick; one tick of delay and the next
   instruction writes Y in the tick in which thread 0 raises CLK and writes
   X, so all three change together. Each bit is four instructions in five
   ticks: wait for CLK low, write, wait for CLK high, and one more. Before
   bit 0 thread 0 may be waiting for the host with CLK low: Y is then 0, bit
   0's value, until CLK rises.

   Config: [xy2_y_config]: out_base 3, set_base 3; threshold 16; out most
   significant bit first; the CRC register as thread 0's; CLKDIV as thread
   0's. *)
let xy2_y =
  {|
        wait 0 pin 1                    ; SYNC low: before the first frame
frame:  wait 0 pin 0 [1]                ; CLK low in the last bit, or idle
        set pins, 0                     ; bit 0, as CLK rises
        wait 1 pin 0
        wait 0 pin 0 [1]
        set pins, 0                     ; bit 1
        wait 1 pin 0
        pull                            ; the position, from thread 0
        wait 0 pin 0 [1]
        set pins, 1                     ; bit 2
        wait 1 pin 0
        mov crc, null                   ; the parity starts again
bit:    wait 0 pin 0 [1]
        out pins, 1                     ; bits 3 to 18
        wait 1 pin 0
        jmp !osre bit
        wait 0 pin 0 [1]
        mov pins, crc                   ; bit 19, the parity
        wait 1 pin 0
        jmp frame
|}
;;

let xy2_x_config ~clkdiv =
  { Isa.Thread_config.default with
    sideset_base = 0
  ; sideset_count = 2
  ; out_base = 2
  ; out_count = 1
  ; set_base = 2
  ; set_count = 1
  ; threshold = 16
  ; out_msb_first = true
  ; crc_poly = 1
  ; crc_init = 1
  ; clkdiv
  }
;;

let xy2_y_config ~clkdiv =
  { (xy2_x_config ~clkdiv) with sideset_base = 0; sideset_count = 0; out_base = 3; set_base = 3 }
;;

(* The two programs, each at address 0 of its own thread's memory. *)
module Xy2 = struct
  let x = Asm.assemble xy2_x
  let y = Asm.assemble xy2_y

  (* X's and Y's positions, as signed 16-bit numbers, as TX words. *)
  let words points = List.concat_map points ~f:(fun (x, y) -> [ x land 0xFFFF; y land 0xFFFF ])
end

(* A digital caliper's data port, as cheap calipers send it: the chip is
   the caliper, sending a reading the host gives. A packet is 24 bits, least
   significant first, each read as CLK rises: the reading in bits 15:0 (bits
   19:16 are 0 here: no reading above 655.35 mm), the sign in bit 20 (1 for
   negative), 0 in bits 21 and 22, and the unit in bit 23 (1 for inches).
   The reading counts hundredths of a millimetre, or halves of a
   thousandth of an inch. CLK rests high between packets.

   Pins: P0 = CLK (side-set), P1 = DATA, push-pull. Config:
   [caliper_config]: sideset_base 0, sideset_count 1; out_base 1;
   threshold 16; shifts least significant bit first. A bit is 8 ticks, CLK
   low for 4 with DATA changed as it falls, and high for 4; calipers clock
   at about 77 kHz, a bit of 13 us: CLKDIV 16 at 10 MHz (12.8 us), 81 at
   50 MHz (12.96 us).

   Host protocol: two TX words a packet: the reading, then a word with
   bit 0 set for a negative reading and bit 1 for inches. The firmware
   places those two bits in the packet's top byte in the ISR, and sends
   that byte from the ISR's bottom bit, shifting it down. After each
   packet CLK stays high for 64 bit times or more (0.8 ms at 13 us), so
   that a reader can tell where the next one starts. *)
let caliper =
  {|
        .side_set 1
next:   pull               side 1       ; the reading
        mov y, osr         side 1
        pull               side 1       ; bit 0 negative, bit 1 inches
        in null, 4         side 1       ; the packet's bits 16 to 19: 0
        out x, 1           side 1
        in x, 1            side 1       ; bit 20: the sign
        in null, 2         side 1       ; 21 and 22: 0
        out x, 1           side 1
        in x, 1            side 1       ; bit 23: inches
        in null, 8         side 1       ; those eight at the ISR's bottom
        mov osr, y         side 1
        set y, 7           side 1
bit:    out pins, 1        side 0 [3]   ; bits 0 to 15: DATA as CLK falls,
        jmp !osre bit      side 1 [3]   ; read as it rises
top:    mov pins, isr      side 0 [3]   ; bits 16 to 23
        in null, 1         side 1 [2]
        jmp y-- top        side 1
        set x, 31          side 1
rest:   nop                side 1 [7]   ; 64 bit times
        jmp x-- rest       side 1 [7]
        jmp next           side 1
|}
;;

let caliper_config ~clkdiv =
  { Isa.Thread_config.default with
    sideset_base = 0
  ; sideset_count = 1
  ; out_base = 1
  ; out_count = 1
  ; threshold = 16
  ; clkdiv
  }
;;

(* The two TX words for a reading of [counts] (0 to 65535). *)
let caliper_words ~counts ~negative ~inches =
  [ counts; Bool.to_int negative lor (Bool.to_int inches lsl 1) ]
;;

(* MIPI I3C controller, SDR mode: START, the broadcast address 0x7E and
   the CCCs sent after it, ENTDAA to give targets their dynamic
   addresses, private writes and reads to a target at its dynamic address,
   repeated START and STOP. What I3C has and I2C does not is done here: the
   ninth bit after a byte the controller writes is T, odd parity over the
   byte, computed by the CRC register; after a byte a target returns it is
   the target's end-of-data bit, and the controller ends a read the target
   would go on with by pulling SDA low while SCL is high in that bit; and
   ENTDAA reads each target's 48-bit provisioned ID, BCR and DCR as 64
   bits that the targets arbitrate for, then sends the dynamic address with
   its parity bit.

   Pins: P0 = SDA, open-drain; P1 = SCL, push-pull, driven by side-set.
   SDA stays open-drain for the whole frame. The specification wants a
   controller to drive SDA push-pull for data and switch to open drain for
   the address arbitration and the ACK, but a pin's drive mode here is set
   by the host and no instruction can change it, so a frame on this chip
   is open-drain throughout. The levels on the wire are the same; what
   changes is that a rising SDA edge comes from the pull-up, so every bit
   is timed to the specification's open-drain limits, not its push-pull
   ones (below).

   Config: [i3c_config]: out_base 0, out_count 1, set_base 0, set_count 1,
   in_base 0 (SDA); sideset_base 1, sideset_count 1 (SCL); threshold 16;
   out and in most significant bit first; CRC polynomial 1 from 0, read
   inverted, so the register is the parity of the bits OUT shifted and a
   read of it is the odd parity bit; start [i3c_idle]; TIMEOUT 0 and
   timeout_vector [i3c_ended], which makes [wait ... timeout] a branch on
   SDA. CLKDIV makes a tick 100 ns or more: 1 at 10 MHz, 5 at 50 MHz.

   Timing. A bit is SCL low for 3 ticks and high for 2 (the ninth bits and
   those around a START longer), so 2 MHz with a 100 ns tick, at 10 MHz or
   50 MHz alike. That is the fastest the open-drain timing allows: SCL low
   at least 200 ns (tLOW_OD) and, in the address after a START, high at
   least 200 ns (tHIGH_INIT). It is not I3C's 12.5 MHz, which needs
   push-pull SDA, and at 50 MHz a 5-tick bit could not reach it anyway
   (10 MHz at CLKDIV 1). SDA changes one tick after SCL falls and two
   before it rises. START and repeated START hold SDA low two ticks before
   SCL falls (tCAS, under ENTAS0's 1 us); SCL is high two ticks or more
   before STOP and repeated START. A bus with I2C devices on it is not
   supported: their spike filters need SCL high under 50 ns.

   Host protocol: a frame is a segment word, then that segment's data
   words if it writes, then further segments, each after a repeated START,
   and finally the STOP word. The first word after STOP must be a segment.
     segment : bit 15 = 1; bits 14:7 the address byte (address << 1 |
               R/W); bit 6 = R/W again; bits 5:0 for a read the most bytes
               to read (1 to 63), 0 for an ENTDAA round (address 0x7E,
               read). [i3c_segment]
     data    : bits 15:14 = 00, bits 13:6 a byte to write; the firmware
               adds its T bit. [i3c_data]
     STOP    : 0x4000. [i3c_stop]
     address : in an ENTDAA round, once the round's 0x7E has been
               ACKed: the dynamic address in bits 15:9, bit 8 clear; the
               firmware adds its parity bit. [i3c_address_word]
   RX words:
     after every address : 0 ACK, 1 NACK. A segment NACKed has its data
               words taken from the FIFO unsent, up to the next segment or
               STOP, which is then done as usual.
     after a byte read   : byte << 1 | T. T = 1 the target had more;
               T = 0 it ended the read there, and no more words come for
               that segment. The last byte asked for has T as the target
               sent it, and the controller ends the read whatever it was.
     an ENTDAA round ACKed : four words of 16 bits, the 64 bits the target
               won the arbitration with (provisioned ID 47:32, 31:16, 15:0,
               then BCR << 8 | DCR), then the ACK of the dynamic address.
   A round NACKed means no target wants an address: the host sends STOP.

   Where it waits. Every PULL and PUSH comes with SCL low, just after a
   ninth bit (an ACK, a T bit) or, in ENTDAA, after the round's ACK, so a
   host that falls behind stretches the low half of the clock at a place
   the specification lets a controller stall it. The 64 bits of an ENTDAA
   round are pushed as they come; a host that pops the round's ACK before
   it sends the address leaves the FIFO room for all four.

   Not supported: in-band interrupts and hot-join (an address a target
   wins in the arbitrable header is reported as an ACK or NACK, no more),
   HDR modes, and I2C devices on the bus. *)
let i3c =
  {|
        .side_set 1
stop:   set pins, 0         side 0 [1] ; STOP: SDA low while SCL is low,
        nop                 side 1 [1] ; SCL high,
        set pins, 1         side 1     ; then SDA rises while SCL is high
idle:   pull                side 1     ; bus free: a frame's first segment
        out null, 1         side 1     ; (its kind bit)
start:  set pins, 0         side 1 [1] ; START: SDA falls while SCL is high
        set y, 7            side 0     ; SCL falls; the address and R/W bit
abit:   out pins, 1         side 0 [1] ; SDA = the next bit while SCL is low
        nop                 side 1 [1] ; SCL high
        jmp y-- abit        side 0     ; SCL falls
ack:    set pins, 1         side 0 [1] ; ACK slot: SDA released
        nop                 side 1     ; SCL rises
        in pins, 1          side 1     ; the ACK (0) or NACK (1), for the host
        wait 0 pin 0 timeout side 1    ; NACK: on to [ended]
        push                side 0     ; SCL falls
        out x, 1            side 0     ; the segment's R/W bit
        jmp !x next         side 0     ; a write: its data words follow
        out x, 6            side 0     ; a read: the bytes to read; 0 is ENTDAA
        jmp !x entdaa       side 0
        jmp x-- rbyte       side 0     ; X = bytes to read after this one
entdaa: pull                side 0     ; the dynamic address to give
        set x, 3            side 0     ; first 64 bits from the targets,
pword:  set y, 15           side 0     ; four words of 16
        jmp rbit            side 0
rbyte:  set y, 7            side 0     ; a byte from the target
rbit:   nop                 side 0 [1] ; SCL low: the target drives SDA
        nop                 side 1     ; SCL rises
        in pins, 1          side 1     ; the bit
        jmp y-- rbit        side 0     ; SCL falls
        jmp !osre pid       side 0     ; ENTDAA (the OSR holds the address): 16 bits in
        nop                 side 0     ; T bit: the target drives it
        nop                 side 1     ; SCL rises
        in pins, 1          side 1     ; T: 1 the target has more, 0 it is done
        jmp x-- more        side 1     ; another byte wanted?
        set pins, 0         side 1 [1] ; no: SDA low while SCL is high ends the read
ended:  push                side 0     ; SCL falls: the byte and T, or a NACK
        set y, 0            side 0     ; drop data words up to a segment or STOP
next:   pull                side 0     ; SCL low: the next word
        out x, 1            side 0     ; a segment: repeated START
        jmp x-- sr          side 0
        out x, 1            side 0     ; STOP
        jmp x-- stop        side 0
        jmp !y next         side 0     ; a data word after a NACK or a read: dropped
        set y, 7            side 0     ; a data byte (X = 0xFFFF)
par:    mov crc, null       side 0     ; the parity starts here
dbit:   out pins, 1         side 0 [1] ; SDA = the next bit while SCL is low
        nop                 side 1 [1] ; SCL high
        jmp y-- dbit        side 0     ; SCL falls
        mov pins, crc       side 0 [1] ; T: odd parity, from the CRC register
        nop                 side 1 [1]
        jmp !x ack          side 0     ; ENTDAA's address (X = 0): the target ACKs it
        jmp next            side 0
sr:     set pins, 1         side 0 [1] ; repeated START: SDA released while SCL is low,
        nop                 side 1 [1] ; SCL high,
        jmp start           side 1     ; then SDA falls
more:   wait 1 pin 0 timeout side 1    ; T = 0: on to [ended]
        push                side 0     ; SCL falls: the byte and T
        jmp rbyte           side 0
pid:    push                side 0     ; 16 of the 64 bits
        jmp x-- pword       side 0
        set y, 6            side 0     ; then the dynamic address, 7 bits,
        set x, 0            side 0     ; its parity and the target's ACK
        jmp par             side 0
|}
;;

(* Addresses in [i3c]: where the thread starts, and the timeout vector,
   which [wait 0/1 pin 0 timeout] with TIMEOUT 0 jumps to when SDA is not
   the level waited for. The tests check they still point there. *)
let i3c_idle = 3
let i3c_ended = 35

let i3c_config ~clkdiv =
  { Isa.Thread_config.default with
    start = i3c_idle
  ; out_base = 0
  ; out_count = 1
  ; set_base = 0
  ; set_count = 1
  ; in_base = 0
  ; sideset_base = 1
  ; sideset_count = 1
  ; threshold = 16
  ; out_msb_first = true
  ; in_msb_first = true
  ; timeout = 0
  ; timeout_vector = i3c_ended
  ; crc_poly = 1
  ; crc_init = 0
  ; crc_invert = true
  ; clkdiv
  }
;;

(* Host words for [i3c]. [count] is for a read: the most bytes to read,
   1 to 63; 0 makes the segment an ENTDAA round, at 0x7E. *)
let i3c_segment ~address ~read ~count =
  0x8000 lor (((address lsl 1) lor Bool.to_int read) lsl 7) lor (Bool.to_int read lsl 6) lor count
;;

let i3c_data byte = (byte land 0xFF) lsl 6
let i3c_stop = 0x4000
let i3c_address_word address = (address land 0x7F) lsl 9
let i3c_broadcast = 0x7E

(* Odd parity: the T bit after a byte written, and ENTDAA's parity bit
   after a dynamic address, make the count of ones odd. *)
let i3c_odd_parity ~bits value =
  1 lxor (List.init bits ~f:(fun k -> (value lsr k) land 1) |> List.fold ~init:0 ~f:( lxor ))
;;

(* SAE J2716 SENT, a sensor's transmitter: one line, frames of nibbles
   each told by the time from one falling edge to the next. A frame is a
   calibration pulse of 56 ticks, a status nibble, the data nibbles and a
   CRC-4 nibble, then a pause pulse; a nibble of value v lasts 12 + v
   ticks. Every pulse is low for 5 ticks and high for the rest.

   Pins: P0 = the SENT line, push-pull; it idles high. Config:
   [sent_tx_config]: set_base 0, set_count 1; threshold 16; out most
   significant bit first; the CRC register at x^4 + x^3 + x^2 + 1
   ([sent_crc_poly]), from [sent_crc_init]. A thread tick is half a SENT
   tick: CLKDIV 15 for the nominal 3 us tick at 10 MHz, 75 at 50 MHz; 450
   at 10 MHz for the longest the standard has, 90 us.

   Host protocol:
     TX : once, N - 1, where N is the number of data nibbles in a frame (1
          to 6 in the standard). Then for each frame its status nibble and
          its N data nibbles, four to a word, the first in bits 15:12
          ([sent_words]); what is left of a frame's last word is not sent.
     RX : nothing.

   The CRC is the chip's: SAE J2716's recommended CRC-4, seed 0101, over
   the data nibbles but not the status, with a nibble of zeros after them.
   The CRC register follows each bit OUT shifts, most significant first.
   It takes each bit in at the top, as if a nibble of zeros followed, so
   it starts from the seed times x^4, 0011, and needs no zeros at the end.
   It shifts right, so it holds the CRC with its bits reversed, and starts
   from 0011 reversed. The status nibble is taken with one OUT of four bits, whose first bit the
   register takes before the next instruction starts it again. A data
   nibble's high time is its four bits one at a time: 8, 4, 2 and 1 ticks
   for those that are 1. The CRC's bits come out of the register least
   significant first, so its nibble waits 1, 2, 4 and 8.

   The pause pulse makes the frame 120 ticks longer: the standard allows
   12 to 768, and sigrok's decoder finds the end of a frame only at a pulse
   of more than 100. While the host has no frame the line stays high, so a
   pause lasts until the next frame. Within a frame a word is needed every
   four nibbles; one that comes late stretches the low time of the nibble
   that waits for it. *)
let sent_tx =
  {|
        set pins, 1             ; the line idles high
        pull                    ; N - 1, once
        mov isr, osr            ; kept in the ISR
frame:  pull                    ; a frame: the status nibble first
        set pins, 0 [9]         ; 0: calibration pulse, low for 5 ticks
        set pins, 1             ; 10
        set y, 22               ; 11
cal:    jmp y-- cal [3]         ; 12..103
        nop [7]                 ; 104..111: 56 ticks in all
        set pins, 0             ; 0: the status nibble
        out x, 4                ; 1: its value; the CRC takes its first bit
        mov crc, null           ; 2: and starts again
        nop [6]                 ; 3..9
        set pins, 1             ; 10
st:     jmp x-- st [1]          ; 11..12+2s
        mov x, isr [10]         ; ..23+2s: N - 1 data nibbles after the next
data:   set pins, 0             ; 0: a data nibble
        jmp !osre have          ; 1
        pull                    ; 2: four nibbles to a word
        jmp low                 ; 3
have:   nop [1]                 ; 2..3
low:    nop [5]                 ; 4..9
        set pins, 1             ; 10
        out y, 1                ; 11: its bits, most significant first;
        jmp !y d4               ; 12  the CRC takes each
        nop [15]                ; 8 ticks for an 8
d4:     out y, 1
        jmp !y d2
        nop [7]
d2:     out y, 1
        jmp !y d1
        nop [3]
d1:     out y, 1
        jmp !y dend
        nop [1]
dend:   jmp x-- data [4]        ; ..23+2v
        set pins, 0             ; 0: the CRC nibble
        mov osr, crc            ; 1: in bits 3:0, reversed; the CRC stops
        out null, 12            ; 2
        nop [6]                 ; 3..9
        set pins, 1             ; 10
        out y, 1                ; 11: its least significant bit,
        jmp !y c2               ; 12
        nop [1]                 ; 1 tick
c2:     out y, 1
        jmp !y c4
        nop [3]
c4:     out y, 1
        jmp !y c8
        nop [7]
c8:     out y, 1
        jmp !y cend
        nop [15]
cend:   nop [4]                 ; ..23+2c
        set pins, 0 [9]         ; 0: the pause pulse
        set pins, 1             ; 10
        set y, 13               ; 11
pause:  jmp y-- pause [15]      ; 12..235
        jmp frame [2]           ; 236..238; the next frame's pull, 239
|}
;;

(* The CRC register for SENT's CRC-4: x^4 + x^3 + x^2 + 1 (1101 below the
   x^4), and the seed 0101 with the nibble of zeros folded in (0011), both
   reversed because the register shifts right. *)
let sent_crc_poly = 0b1011
let sent_crc_init = 0b1100

let sent_tx_config ~clkdiv =
  { Isa.Thread_config.default with
    set_base = 0
  ; set_count = 1
  ; threshold = 16
  ; out_msb_first = true
  ; crc_poly = sent_crc_poly
  ; crc_init = sent_crc_init
  ; clkdiv
  }
;;

(* A frame's TX words: the status nibble and the data nibbles, four to a
   word, the first in bits 15:12. *)
let sent_words ~status data =
  let nibbles = status :: data in
  List.chunks_of nibbles ~length:4
  |> List.map ~f:(fun chunk ->
    List.foldi chunk ~init:0 ~f:(fun i acc n -> acc lor ((n land 0xF) lsl (12 - (4 * i)))))
;;

(* SAE J1850 VPW, the GM and Chrysler OBD-II bus, a transmitting node at
   10.4 kbit/s: start of frame, the bytes as symbols that alternate between
   active and passive, each 64 or 128 us, the CRC-8 byte, end of data.

   Pins: P0 = the bus driver's input, push-pull, high = active. The bus
   idles passive (low); a transceiver turns this into the bus's 7 V. A
   passive symbol is a 0 when short and a 1 when long, an active one the
   other way round, so a byte (eight symbols, the first passive) always
   ends active. Config: [j1850_tx_config]: set_base 0, set_count 1;
   threshold 8; out most significant bit first; the CRC register at
   SAE J1850's 0x1D reversed ([j1850_crc_poly]) from 0xFF, read inverted.
   A thread tick is 1 us: CLKDIV 10 at 10 MHz, 50 at 50 MHz.

   Host protocol, for each frame:
     TX : N, the number of bytes before the CRC (1 to 11), then the bytes,
          one to a word in bits 15:8 ([j1850_words]): the header (priority,
          target, source), the mode and the data.
     RX : one word, 0, once the frame's last symbol has ended.

   Ticks are counted from the instruction that drives a symbol, tick 0.
   Start of frame: active for 200. Then each symbol runs to the next's
   tick 0, at 64 or 128. The end of each active symbol is spent on the
   bookkeeping, 35 ticks on every path: whether the byte has bits left,
   whether there is another byte, and fetching it. The CRC register
   follows every bit OUT shifts. After the last data byte it is read into
   the OSR, where its bits are in the reverse of the order they go out in,
   so the same 35 ticks turn them round: each goes through Y into the ISR,
   which shifts the other way, and back to the OSR. Then the CRC goes out
   like any byte. End of data: passive. The next frame's start comes 312
   us or more later, past the 300 of the interframe space; so does the
   first, after the thread starts.

   It sends only: it does not watch the bus for an idle one before it
   starts, or give way to a node that wins arbitration. A word the host
   is late with stretches the active symbol that ends a byte. *)
let j1850_tx =
  {|
        set pins, 0             ; passive
        jmp quiet               ; and quiet for as long as between frames
next:   pull                    ; N
        mov isr, osr            ; bytes after this one, the CRC counted
        pull                    ; the first byte
        mov crc, null           ; the CRC from 0xFF
        set pins, 1             ; 0: start of frame, active
        set x, 23               ; 1
sof:    jmp x-- sof [7]         ; 2..193
        nop [5]                 ; 194..199
pas:    set pins, 0             ; 0: a passive symbol
        out y, 1                ; 1: its bit; the CRC takes it
        jmp !y p0               ; 2
        set x, 14               ; 3: a 1 is long, 64 ticks more
p1:     jmp x-- p1 [3]          ; 4..63
        nop [2]                 ; 64..66
p0:     set x, 14               ; 3
pw:     jmp x-- pw [3]          ; 4..63
act:    set pins, 1             ; 0: an active symbol
        out y, 1                ; 1
        jmp !y a0               ; 2
a1:     set x, 5                ; 3: a 1 is short
aw:     jmp x-- aw [3]          ; 4..27
        nop                     ; 28
        jmp !osre bits          ; 29: the 35 ticks before the next symbol
        mov x, isr              ; 30
        jmp x-- byte            ; 31
        nop [15]                ; 32..47: the CRC has gone
        nop [15]                ; 48..63
        set pins, 0             ; 0: end of data, passive
        push                    ; 1: the frame is sent
quiet:  set x, 18               ; 2
ifs:    jmp x-- ifs [15]        ; 3..306
        jmp next                ; 307: the next start of frame at 312
byte:   mov isr, x              ; 32
        jmp !x crc8             ; 33: the CRC is next
        pull                    ; 34: the next byte
        nop [15]                ; 35..50
        nop [11]                ; 51..62
        jmp pas                 ; 63
crc8:   mov osr, crc            ; 34: inverted; the CRC stops
        out null, 8             ; 35: the top half, all ones
        set x, 7                ; 36
rev:    out y, 1                ; 37..60: eight bits from the OSR's top,
        in y, 1                 ;   each into the ISR's top
        jmp x-- rev
        mov osr, isr            ; 61: the CRC, first bit topmost
        mov isr, null           ; 62: no byte after it
        jmp pas                 ; 63
bits:   nop [15]                ; 30..45
        nop [15]                ; 46..61
        jmp pas [1]             ; 62..63
a0:     set x, 14               ; 3: a 0 is long, 64 ticks more
al:     jmp x-- al [3]          ; 4..63
        jmp a1 [2]              ; 64..66
|}
;;

(* SAE J1850's CRC-8: 0x1D written low power first, reversed because the
   register shifts right; from 0xFF, sent inverted. *)
let j1850_crc_poly = 0xB8

let j1850_tx_config ~clkdiv =
  { Isa.Thread_config.default with
    set_base = 0
  ; set_count = 1
  ; threshold = 8
  ; out_msb_first = true
  ; crc_poly = j1850_crc_poly
  ; crc_init = 0xFF
  ; crc_invert = true
  ; clkdiv
  }
;;

(* A frame's TX words: its bytes before the CRC. *)
let j1850_words bytes = List.length bytes :: List.map bytes ~f:(fun b -> (b land 0xFF) lsl 8)

(* 10BASE-T Ethernet transmitter: a whole frame on the wire from firmware.
   Preamble, start-of-frame delimiter, the frame Manchester coded at
   10 Mbit/s, its CRC-32 frame check sequence, and the idle signal that ends
   it.

   The core clock must be 40 MHz: a bit is 4 clocks and each half of it 2.
   That leaves no clock in which to fetch a word, so the thread runs with
   autopull, and no host could supply 625,000 words a second, so the frame
   is played from the packet buffer. The CRC register follows every bit OUT
   shifts and the firmware sends what it holds after the data.

   Pins (side-set, base P0): P0 = TD+, P1 = TD-, push-pull. Idle is both
   low, no voltage across the pair. A 1 is TD+ low then high, a 0 high then
   low, with TD- the opposite. On a wire they drive a 10BASE-T transformer
   through series resistors.

   Config: [eth_tx_config ~odd]. The host loads the buffer with the frame
   from the destination address to the end of the data, padded to at least
   60 bytes, no FCS: two bytes a word, the first in bits 7:0. A frame with
   an odd number of bytes starts at [eth_tx_odd] instead and its first word
   holds only its first byte, in bits 15:8. The host then sets the buffer
   playing into this thread and enables the thread. The host stops the
   thread before the next frame.

   Between frames the thread sends link pulses, which is how the other end
   of a 10BASE-T link knows anyone is there: TD+ high for 100 ns every
   16 ms. The 16 ms is ten waits of TIMEOUT ticks each, on a pin that can
   never be seen high because it is this thread's own TD+ driven low; each
   one ends at the timeout vector, [eth_tx_tick], which counts it. A host
   that wants the pulses before it has sent anything starts the thread at
   [eth_tx_link].

   Every bit has four slots. The first fetches the bit after the one on the
   wire into X, the second asks whether the OSR is empty, and the last two
   branch on X into the loop for a 1 or the loop for a 0. An empty OSR in
   the data means the buffer has played out, and the two slots load the CRC
   register's low half instead; an empty OSR there loads its high half; an
   empty OSR there ends the frame. A branch that must pick between two
   places in one slot jumps one way and falls into the other, which is why
   the loops for a 1 follow one another and use [jmp !x], and the loops for
   a 0 do the same with [jmp x--].

   It is the first program here longer than a page: the start and the
   preamble sit at the end of page 0 and the bit loops in page 1. *)
let eth_tx_origin = 51
let eth_tx_odd = eth_tx_origin + 2

let eth_tx =
  {|
        .side_set 2
        pull            side 0      ; wait for a frame's first word
        jmp go          side 0
        pull            side 0      ; start here for an odd number of bytes:
        out null, 8     side 0      ;   the first word holds one
go:     set y, 30       side 0
pre:    nop             side 2 [1]  ; preamble: a 1 ...
        nop             side 1 [1]
        nop             side 1 [1]  ; ... and a 0, 31 times
        jmp y-- pre     side 2 [1]
        mov crc, null   side 2      ; it ends 1, 1. The CRC starts with the frame
        set page, 1     side 2
        nop             side 1
        jmp d1          side 1      ; the second 1 is the bit loop's first turn

d1:     out x, 1        side 2      ; sending a 1 from the frame
        jmp !osre d1m   side 2
        mov osr, crc    side 1      ; the data has run out: the FCS, low half
        jmp !x c0       side 1
c1:     out x, 1        side 2      ; sending a 1 from the FCS's low half
        jmp !osre c1m   side 2
        mov osr, crc    side 1      ; its high half
        jmp !x e0       side 1
e1:     out x, 1        side 2      ; sending a 1 from the FCS's high half
        jmp !osre e1m   side 2
        jmp !x e1z      side 1      ; one bit left, in X
        jmp last1       side 1

d0:     out x, 1        side 1      ; the same three, sending a 0
        jmp !osre d0m   side 1
        mov osr, crc    side 2
        jmp x-- c1      side 2
c0:     out x, 1        side 1
        jmp !osre c0m   side 1
        mov osr, crc    side 2
        jmp x-- e1      side 2
e0:     out x, 1        side 1
        jmp !osre e0m   side 1
        jmp x-- e0o     side 2
        jmp last0       side 2

d1m:    jmp !x d1z      side 1      ; the second half of the bit, and on to
        jmp d1          side 1      ;   the loop for the next
d1z:    jmp d0          side 1
c1m:    jmp !x c1z      side 1
        jmp c1          side 1
c1z:    jmp c0          side 1
e1m:    jmp !x e1z2     side 1
        jmp e1          side 1
e1z2:   jmp e0          side 1
d0m:    jmp !x d0z      side 2
        jmp d1          side 2
d0z:    jmp d0          side 2
c0m:    jmp !x c0z      side 2
        jmp c1          side 2
c0z:    jmp c0          side 2
e0m:    jmp !x e0z      side 2
        jmp e1          side 2
e0z:    jmp e0          side 2

e1z:    jmp last0       side 1
e0o:    jmp last1       side 2
last1:  nop             side 2 [1]  ; the last bit, a 1: low, then high
        nop             side 1 [1]
idle:   nop             side 1 [3]  ; start of idle: TD+ high for three bit times
        nop             side 1 [3]
        nop             side 1 [3]
link:   set y, 9        side 0      ; between frames: ten waits of TIMEOUT ticks,
lwait:  wait 1 pin 0 timeout side 0 ;   each on TD+, which this thread holds low,
ltick:  jmp y-- lwait   side 0      ;   and each ending here, at the timeout vector
        nop             side 1 [3]  ; then a link pulse: TD+ high for 100 ns
        jmp link        side 0
last0:  nop             side 1 [1]  ; the last bit, a 0: high, then low
        nop             side 2
        jmp idle        side 2
|}
;;

(* CRC-32 as Ethernet sends it: the polynomial low power first, the
   register starting as all ones and sent inverted. *)
(* [link] and [ltick] in the program above. *)
let eth_tx_link = eth_tx_origin + 62
let eth_tx_tick = eth_tx_link + 2

(* A tenth of the time between link pulses, in clocks: 1.6 ms at 40 MHz. *)
let eth_tx_link_ticks = 64_000

let eth_tx_config ~odd =
  { Isa.Thread_config.default with
    start = (if odd then eth_tx_odd else eth_tx_origin)
  ; timeout_vector = eth_tx_tick
  ; timeout = eth_tx_link_ticks
  ; threshold = 16
  ; sideset_base = 0
  ; sideset_count = 2
  ; autopull = true
  ; crc_poly = 0xEDB88320
  ; crc_init = 0xFFFF_FFFF
  ; crc_invert = true
  }
;;

let eth_tx_image () = Asm.link [ eth_tx_origin, Asm.assemble ~origin:eth_tx_origin eth_tx ]

(* The buffer's words for a frame of bytes, as [eth_tx] wants them. *)
let eth_tx_words bytes =
  let odd = List.length bytes % 2 = 1 in
  let bytes = if odd then 0 :: bytes else bytes in
  List.chunks_of bytes ~length:2
  |> List.map ~f:(function
    | [ a; b ] -> a lor (b lsl 8)
    | _ -> assert false)
;;

(* 10BASE-T receive: the other half of [eth_tx], for one thread with the
   bit sampler in front of it.

   The sampler does what no program here is fast enough for: it finds the
   middle of each bit on the wire (clock recovery), reads the bit there
   (Manchester decoding) and lets nothing through until the preamble's last
   byte, 0xD5, has gone by. What reaches this program is the frame, a bit at
   a time: the bit on pin 2 and a one-cycle pulse on pin 3 as each arrives,
   never fewer than three cycles apart.

   The program takes each bit with one IN. Every 16 make a word, pushed by
   itself, and the CRC register follows them, FCS included, so that after a
   good frame it holds the same number whatever the frame was (0xDEBB20E3).
   X counts the bits. When no pulse comes for TIMEOUT ticks the frame is
   over, and the program pushes three more words: the count, as 0x10000
   minus the number of bits, and the CRC register's two halves. An odd last
   byte gets a word of its own first. With the buffer recording, the host
   reads back the frame and those three words when it likes.

   Config: [eth_rx_config]; sampler: [eth_rx_sampler]. The clock is 40 MHz,
   as for [eth_tx], or 50 MHz with [eth_rx_sampler_50]. *)
let eth_rx_origin = 0
let eth_rx_data_pin = 2

let eth_rx =
  {|
rx:     mov crc, null           ; the CRC starts from its initial value
        mov x, null
        jmp x-- first           ; X = 0xFFFF: it counts the bits, downwards
first:  wait 1 pin 3            ; a frame's first bit
bit:    in pins, 1              ; take it; the CRC register follows
        wait 1 pin 3 timeout    ; the next bit, or the end of the frame
        jmp x-- bit
eof:    mov y, crc              ; what is left in the CRC register, low half:
                                ;   reading it stops it following the INs
        in null, 8              ; an odd last byte becomes a word of its own
        in x, 16                ; then three more words: the bit count,
        in y, 16                ;   the CRC register's low half
        mov y, crc
        in y, 16                ;   and its high half
        jmp rx
|}
;;

(* [eof] above: where the thread goes when a frame's bits stop. *)
let eth_rx_eof = eth_rx_origin + 7

let eth_rx_config =
  { Isa.Thread_config.default with
    start = eth_rx_origin
  ; in_base = eth_rx_data_pin
  ; threshold = 16
  ; autopush = true
  ; timeout_vector = eth_rx_eof
  ; timeout = 8
  ; crc_poly = 0xEDB88320
  ; crc_init = 0xFFFF_FFFF
  ; crc_in = true
  }
;;

(* The sampler for 10 Mbit Manchester on a 40 MHz clock: 8 samples to the
   bit. The edge between two bits shows 4 samples after the one in the
   middle, or 5 if it is late; the next middle edge 8 after, give or take.
   Edges are accepted from 6 on. Twelve samples without one end the frame. *)
let eth_rx_sampler =
  { Isa.Sampler_config.enable = true
  ; pin = eth_rx_data_pin
  ; invert = false
  ; sync_enable = true
  ; sync = 0xD5
  ; misses = 0
  ; blank = 5
  ; sample = 1
  ; wrap = 11
  ; prescale = 0
  ; shift = 0
  ; stuff = 0
  }
;;

(* The same on a 50 MHz clock, 10 samples to the bit: edges accepted from 8
   on. More margin, but [eth_tx] cannot run on this clock. *)
let eth_rx_sampler_50 = { eth_rx_sampler with blank = 7; sample = 2; wrap = 14 }
let eth_rx_image () = Asm.link [ eth_rx_origin, Asm.assemble ~origin:eth_rx_origin eth_rx ]

(* The residue: what the CRC register holds after a frame and its FCS. *)
let eth_rx_residue = 0xDEBB20E3

(* What [eth_rx] pushed for one frame, read back: the frame's bytes (FCS
   included) and whether the CRC register ended at the residue. An error
   says why the words are not one whole frame. *)
let eth_rx_frame (words : int list) =
  match List.rev words with
  | crc_hi :: crc_lo :: count :: data when List.length words >= 3 ->
    let bits = (0x10000 - count) land 0xFFFF in
    let data = List.rev data in
    if bits % 8 <> 0
    then Error (sprintf "%d bits is not a whole number of bytes" bits)
    else (
      let bytes = bits / 8 in
      if List.length data <> (bytes + 1) / 2
      then Error (sprintf "%d bytes counted but %d words" bytes (List.length data))
      else (
        let all = List.concat_map data ~f:(fun w -> [ w land 0xFF; w lsr 8 ]) in
        (* An odd last byte is alone in the low half of its word. *)
        Ok (List.take all bytes, (crc_hi lsl 16) lor crc_lo = eth_rx_residue)))
  | _ -> Error "fewer than three words"
;;

(* Compact JTAG (IEEE 1149.7) as the debug probe: two pins, TCKC and TMSC,
   in the OScan1 format. The chip brings a TAP.7 online with escape
   sequences and the online activation code, then runs JTAG scans the way
   [jtag] does, each JTAG clock as an OScan1 packet of three TCKC clocks on
   the one data line: the inverse of TDI, then TMS, both from the chip, then
   TDO from the target.

   An escape is TMSC toggled while TCKC is high: eight edges reset the
   TAP.7, six select it. The activation is OpenOCD's for its cJTAG
   adapters: the reset escape, three clocks, the selection escape and
   twelve bits, the online activation code for OScan1 (0, 0, 1, 1, first
   bit first), the extension code (0, 0, 0, 1) and the check packet (0, 0,
   0, 0). J-Link's short activation sends the same twelve bits.

   TMSC changes only while TCKC is low, a tick after it fell: never in a
   tick where TCKC moves, except at the start of the TDO bit, where the
   chip lets go of TMSC as TCKC falls and the target takes it over, as the
   standard has the two sides change over at that edge.

   Pins: P0 = TCKC (side-set, push-pull); P1 = TMSC (open-drain, with a
   pull-up: a 1 releases it, which is how the target gets the line for
   TDO). Config: [cjtag_config]: sideset_base 0, sideset_count 1; set_base
   1, set_count 1; out_base 1, out_count 1; in_base 1; threshold 16.

   Host protocol:
     TX word 0x8000 : bring the target online in OScan1 (no RX word).
     TX word N - 1  : a scan of N JTAG clocks (1 to 32768), then ceil(N /
                      8) words of (TDI, TMS) pairs, LSB first: bits 2k and
                      2k + 1 are TDI and TMS for the k-th clock of the
                      word ([cjtag_words] builds them).
     RX             : ceil(N / 8) words of TDO, one bit per clock, LSB
                      first, as [jtag] returns them.

   Timing: an OScan1 packet is 13 ticks, TCKC high for one tick in each of
   its three clocks: 770 kHz of JTAG clocks (2.3 MHz TCKC) at 10 MHz with
   CLKDIV 1, five times that at 50 MHz. TDO is sampled three ticks after
   TCKC falls, just before it rises; it passes the input synchroniser, so
   the target must drive it within one core clock of TCKC falling at
   CLKDIV 1 (CLKDIV 2 gives it three). *)
let cjtag =
  {|
        .side_set 1
next:   pull                side 0     ; a command
        out x, 15           side 0     ; clocks - 1
        out y, 1            side 0     ; bit 15: bring the target online
        jmp !y word         side 0
        set pins, 0         side 0     ; TMSC low while TCKC is low
        set y, 3            side 1     ; TCKC rises
reset:  set pins, 1         side 1     ; reset escape: eight edges while TCKC is high
        set pins, 0         side 1
        jmp y-- reset       side 1
        set y, 2            side 0     ; TCKC falls
pad:    nop                 side 1     ; three clocks with TMSC low
        jmp y-- pad         side 0
        set y, 2            side 1     ; TCKC rises
select: set pins, 1         side 1     ; selection escape: six edges
        set pins, 0         side 1
        jmp y-- select      side 1
        set y, 1            side 0     ; TCKC falls
oac0:   nop                 side 1     ; OAC bits 0 and 1: 0
        jmp y-- oac0        side 0
        set pins, 1         side 0
        set y, 1            side 0
oac1:   nop                 side 1     ; OAC bits 2 and 3: 1
        jmp y-- oac1        side 0
        set pins, 0         side 0
        set y, 2            side 0
ec0:    nop                 side 1     ; EC bits 0 to 2: 0
        jmp y-- ec0         side 0
        set pins, 1         side 0
        nop                 side 1     ; EC bit 3: 1
        nop                 side 0
        set pins, 0         side 0
        set y, 3            side 0
cp:     nop                 side 1     ; the check packet: four 0s
        jmp y-- cp          side 0
        set pins, 1         side 0     ; TMSC released: online, in OScan1
        jmp next            side 0
word:   pull                side 0     ; up to 8 clocks of (TDI, TMS)
bit:    out y, 1            side 0     ; TDI
        jmp !y tdi0         side 0
        set pins, 0         side 0     ; nTDI: TMSC low for a 1
        jmp ntdi            side 1     ; TCKC rises: the target takes it
tdi0:   set pins, 1         side 0     ; and high for a 0
        nop                 side 1
ntdi:   nop                 side 0     ; TCKC falls
        out pins, 1         side 0     ; TMS
        nop                 side 1     ; TCKC rises: the target takes it
        set pins, 1         side 0     ; TCKC falls, TMSC released: the target drives TDO
        nop                 side 0 [1] ; through the input synchroniser
        in pins, 1          side 1     ; TCKC rises: TDO sampled just before
        jmp x-- more        side 0     ; TCKC falls: the target lets go
        push                side 0     ; the scan is done: its last TDO bits
        jmp next            side 0
more:   jmp !osre bit       side 0
        push                side 0     ; 8 TDO bits
        jmp word            side 0
|}
;;

let cjtag_config =
  { Isa.Thread_config.default with
    sideset_base = 0
  ; sideset_count = 1
  ; set_base = 1
  ; set_count = 1
  ; out_base = 1
  ; out_count = 1
  ; in_base = 1
  ; threshold = 16
  }
;;

let cjtag_activate = 0x8000

(* Host-side words for a scan: [tms] and [tdi] give one bit per clock. *)
let cjtag_words ~tms ~tdi =
  let n = List.length tms in
  assert (n = List.length tdi && n >= 1 && n <= 32768);
  let pairs = List.zip_exn tdi tms |> List.chunks_of ~length:8 in
  (n - 1)
  :: List.map pairs ~f:(fun chunk ->
    List.foldi chunk ~init:0 ~f:(fun k acc (d, m) ->
      acc lor (Bool.to_int d lsl (2 * k)) lor (Bool.to_int m lsl ((2 * k) + 1))))
;;

(* PJDL timing: (tick in us, data bit in ticks, pad bit in ticks) for each
   of the specification's four communication modes. Modes 1 to 3 count in
   4 us ticks, mode 4 in 2 us: data bits of 44, 40, 28 and 26 us, pads of
   116, 92, 88 and 60 us. *)
let pjdl_timing ~mode =
  match mode with
  | 1 -> 4, 11, 29
  | 2 -> 4, 10, 23
  | 3 -> 4, 7, 22
  | 4 -> 2, 13, 30
  | _ -> invalid_arg "PJDL modes are 1 to 4"
;;

(* A PJON node sending packets over PJDL (Padded Jittering Data Link), the
   one-wire link of the PJON protocol, in one of PJDL's four modes. The
   line idles low. A packet is a frame initializer, three synchronization
   pads (a pad bit high, then a data bit low), then its bytes, each a
   synchronization pad and eight data bits, least significant first. Every
   time is exact to the tick: the pad bit 116, 92, 88 or 60 us and the data
   bit 44, 40, 28 or 26 us in modes 1 to 4 ([pjdl_timing]). test/pjdl.hex
   is mode 4.

   The PJON packet: receiver ID, header configuration, length, the meta CRC
   (a CRC8 of the three bytes before it), then sender ID, port, packet ID
   and payload as the configuration has them, then the end CRC. The
   program puts in both CRCs, with PJON's CRC8 (polynomial 0x97, written
   low power first, from 0), which is the one PJON uses for packets of 15
   bytes or less; above that PJON asks for CRC32, which this program does
   not send. The CRC register follows each data bit as it goes out, and
   not the pads. After the meta CRC it starts again from 0, which is what
   it would hold anyway: a CRC from 0 with no final inversion, run over
   bytes and then their own CRC, comes back to 0. So the end CRC covers the
   whole packet, as PJON's does.

   The length byte is the host's, as CAN's DLC is: the program counts the
   bytes it sends by it. Before every packet the line is low for longer
   than a byte (a pad and ten data bits), the time PJDL asks a free line to
   have been quiet, and the time after which a receiver takes a frame to
   have ended. The program does not listen for a free line first, ask for
   or wait for an acknowledgement, or receive: its pin drives both levels,
   and PJDL's other nodes need the line released to a pull-down, which no
   pin mode of the chip does.

   Pins: P0 = the line, push-pull. Config: [pjdl_config]: set_base 0,
   set_count 1; out_base 0, out_count 1; threshold 8; crc_poly 0x97,
   crc_init 0; CLKDIV makes a tick 4 us (2 us in mode 4): 40 (20) at 10
   MHz, 200 (100) at 50 MHz.

   Host protocol: one TX word for each byte of the packet except the two
   CRCs, in order: receiver ID, header configuration, length (the whole
   packet's, CRCs included, 5 to 15), and the rest. Each byte must be in
   the FIFO by the time its pad begins. RX: one word for each packet when
   it has gone out, its end CRC. *)
let pjdl ~mode =
  let _, d, p = pjdl_timing ~mode in
  (* Instructions taking [n] ticks in all. *)
  let fill n =
    List.init ((n + 15) / 16) ~f:(fun i ->
      sprintf "        nop [%d]\n" (min 16 (n - (16 * i)) - 1))
    |> String.concat
  in
  sprintf
    {|
start:  set pins, 0             ; the line low: idle
idle:   set y, %d
gap:    jmp y-- gap [15]        ; for longer than a byte before a packet
        pull                    ; the receiver ID: a packet begins
        mov crc, null           ; the CRC register from 0
        set y, 2
init:   set pins, 1 [%d]        ; the frame initializer: three pads
%s        set pins, 0 [%d]        ; each with its low data bit
        jmp y-- init
        set pins, 1             ; tick 0 of a byte: its pad begins
        set y, 2                ; three bytes before the meta CRC
        jmp first
hdr:    pull
first:  mov x, osr              ; tick 3; the last of them is the length
%s        set pins, 0 [%d]        ; the sync pad's low data bit
hbit:   out pins, 1 [%d]        ; a data bit
        jmp !osre hbit
        set pins, 1             ; tick 0 of the next pad
        jmp y-- hdr
        mov osr, crc            ; tick 2: the meta CRC; the register stops
        jmp x-- m1              ; X: the length less 5, the bytes
m1:     jmp x-- m2              ; still to come from the host
m2:     jmp x-- m3
m3:     jmp x-- m4
m4:     jmp x-- m5
m5:
%s        set pins, 0 [%d]
mbit:   out pins, 1 [%d]
        jmp !osre mbit
        set pins, 1
        mov crc, null           ; tick 1: from 0 again, as it is over the bytes so far
pnext:  jmp !x end              ; tick 2: no more bytes from the host
        pull
        jmp x-- p1
p1:
%s        set pins, 0 [%d]
pbit:   out pins, 1 [%d]
        jmp !osre pbit
        set pins, 1
        jmp pnext
end:    mov osr, crc            ; tick 3: the end CRC
        mov x, osr
        in x, 8                 ; for the host too
%s        set pins, 0 [%d]
ebit:   out pins, 1 [%d]
        jmp !osre ebit
        set pins, 0             ; the line low again: the packet has gone
        push
        jmp idle
|}
    ((((p + (10 * d)) + 15) / 16) - 1)
    (min 15 (p - 1))
    (fill (p - 1 - min 15 (p - 1)))
    (d - 2)
    (fill (p - 4))
    (d - 1)
    (d - 2)
    (fill (p - 8))
    (d - 1)
    (d - 2)
    (fill (p - 5))
    (d - 1)
    (d - 2)
    (fill (p - 6))
    (d - 1)
    (d - 2)
;;

let pjdl_config ~mode ~clock_hz =
  let tick_us, _, _ = pjdl_timing ~mode in
  { Isa.Thread_config.default with
    set_base = 0
  ; set_count = 1
  ; out_base = 0
  ; out_count = 1
  ; threshold = 8
  ; crc_poly = 0x97
  ; crc_init = 0
  ; clkdiv = clock_hz / 1_000_000 * tick_us
  }
;;

(* The TX words for a PJON packet to [receiver] with [payload], from
   [sender] if there is one (header configuration bit 1, sender info). *)
let pjdl_words ?sender ~receiver payload =
  let info = Option.to_list sender in
  [ receiver; (if Option.is_some sender then 0x02 else 0x00); 5 + List.length info + List.length payload ]
  @ info
  @ payload
;;

(* NXP's LFAST link sending SIPI frames (SIPI, also called Zipwire: reads
   and writes of another chip's memory over LFAST), at LFAST's low speed,
   5 Mbit/s. An LFAST frame is NRZ, most significant bit first: the sync
   pattern 0xA84B, a header byte (the payload's size, the logical channel,
   CTS), the payload, and a sleep bit. Here the payload is a SIPI frame: a
   header word (tag, command, channel), the address and data the command
   has, and a CRC-16 over all of them: CCITT's polynomial, from all ones,
   most significant bit first, as SIPI has it.

   The program makes the sync pattern, the timing, the CRC and the sleep
   bit (0: no request for the LVDS sleep mode), after which the line is
   low for twelve bit times or more before the next frame. LFAST puts no
   number on that time; twelve is for sigrok's decoder, which ends a frame
   that ends without an edge by a timeout of up to eight bit times, and
   takes an edge before then into the frame.

   The CRC register works least significant bit first, so it runs with
   the polynomial reversed (0x8408) and holds the CRC reversed: its bit 0
   is the CRC's top bit, the first to go out. The ISR turns it round:
   [mov isr, crc], then for each bit the ISR's bit 0 goes to the pin and
   [in null, 1] shifts the ISR right by one.

   LFAST is a differential LVDS pair: the pin is TXP's level, for an LVDS
   driver. A real link also shares a reference clock between the two chips,
   which the chip does not provide, and answers on a second pair, which
   this program does not read: it sends.

   Pins: P0 = the line, push-pull, low when idle. Config: [lfast_config]:
   out_base 0, out_count 1; set_base 0, set_count 1; threshold 16; out
   most significant bit first; crc_poly 0x8408, crc_init 0xFFFF.
   A bit is 5 ticks: CLKDIV 2 at 50 MHz for 5 Mbit/s.

   Host protocol, per frame:
     TX word 0 : the LFAST header byte in bits 15:8 (payload size code,
                 logical channel, CTS, as the frame has them), and in bits
                 4:0 the number of words that follow, less one
     then      : the SIPI frame without its CRC, 16 bits a word, most
                 significant first: its header, then the address and the
                 data.
   The payload size in the header must be the SIPI frame's bytes, CRC
   included: 2 x (words + 1), so 1, 3, 5, 7, 15, 17 or 31 words for LFAST's
   sizes of 4 to 64 bytes. A word is taken as the one before it ends,
   one every 80 ticks, faster than the host port can push them: the
   driver fills the packet buffer and plays it into the FIFO. *)
let lfast =
  {|
next:   set pins, 0             ; the line low: idle
        pull                    ; the LFAST header, and the SIPI frame's words less one
        set pins, 1 [4]         ; the sync pattern, 1010 1000 0100 1011, 5 ticks a bit
        set pins, 0 [4]
        set pins, 1 [4]
        set pins, 0 [4]
        set pins, 1 [4]
        set pins, 0 [15]
        set y, 6 [3]
        set pins, 1 [4]
        set pins, 0 [9]
        set pins, 1 [4]
        set pins, 0 [4]
        set pins, 1 [9]
hb:     out pins, 1 [3]         ; the header byte
        jmp y-- hb
        out pins, 1             ; its last bit, 5 ticks with the next four
        out x, 8                ; X: the SIPI frame's words less one
        mov crc, null           ; the CRC covers the SIPI frame alone
        nop
word:   pull                    ; a word of the SIPI frame
bit:    out pins, 1 [1]         ; its bits
        jmp !osre more
        jmp x-- word
        mov isr, crc            ; the last bit has gone: the CRC, its top bit in bit 0
crc:    mov pins, isr [2]
        in null, 1
        jmp !isrf crc
        set pins, 0 [4]         ; the sleep bit: 0
        set y, 3
gap:    jmp y-- gap [14]        ; and the line idle for twelve bits
        jmp next
more:   jmp bit [1]
|}
;;

let lfast_config ~clkdiv =
  { Isa.Thread_config.default with
    out_base = 0
  ; out_count = 1
  ; set_base = 0
  ; set_count = 1
  ; threshold = 16
  ; out_msb_first = true
  ; crc_poly = 0x8408
  ; crc_init = 0xFFFF
  ; clkdiv
  }
;;

(* The TX words for an LFAST frame with [header] carrying the SIPI frame
   [words] (its CRC left out). *)
let lfast_words ~header (words : int list) = ((header lsl 8) lor (List.length words - 1)) :: words

(* MIL-STD-1553B, the bus of military aircraft and spacecraft: the chip as
   the bus controller (BC), sending commands and data words to remote
   terminals (RTs), with a second thread that hears every word on the bus,
   the RTs' answers included, and hands each to the host.

   A word is 20 bit times at 1 Mbit/s in Manchester II: a sync of three
   bit times, 16 bits most significant first, and odd parity. A bit is
   high then low for a 1, low then high for a 0. A command or status word's
   sync is high for a bit and a half and then low for as long; a data
   word's is the opposite. The words of one message follow one another
   with no gap.

   This program, on thread 0, is the transmitter. The host gives it a
   command word and, for a receive command, the data words that go with
   it. The firmware makes each word's sync, its Manchester code and its
   parity (the CRC register with polynomial 1 follows the 16 bits OUT
   shifts, and its bit 0 is then their parity), and reads the command word
   to know how many data words follow it: none for a transmit command (T/R
   set, the RT answers with the data); for a receive command the word
   count, 0 meaning 32, or for a mode command (subaddress 0 or 31) one if
   the mode code is 16 or above. After the message it waits until the bus
   has been quiet for the response timeout before it takes the next
   command, so an RT's answer is never talked over: each wait on RX either
   sees the bus rise within the timeout, and starts again once it is low,
   or times out to [next]. The monitor ([mil1553_mon]) on thread 1 reads
   the answers.

   On a real bus the pins drive a 1553 transceiver (an HI-1573 or similar)
   and through it a coupling transformer onto the twisted pair: TX and
   TX-bar are its inputs, both low to keep its transmitter off, and RX is
   its receiver's positive output, which shows every word on the bus, this
   chip's own included.

   Pins: P0 = TX, P1 = TX-bar, push-pull; P2 = RX, an input. Config:
   [mil1553_bc_config]: set_base 0, set_count 2; threshold 16; out most
   significant bit first; crc_poly 1, crc_init 0; timeout_vector
   [mil1553_bc_next], timeout 140 (14 us, the standard's least
   no-response timeout); a bit is 10 ticks, so CLKDIV 1 at 10 MHz and 5 at
   50 MHz give 1 Mbit/s exactly.

   Host protocol on the TX FIFO: a command word, then for a receive
   command its data words. Words of one message must follow each other
   with no gap on the bus, so a data word is taken during the sync before
   it: the host must have it there by then (one every 20 us), or that sync
   is stretched. *)
let mil1553_bc =
  {|
        set pins, 0             ; the transmitter off: TX and TX-bar low
next:   pull                    ; a command word
        mov isr, osr            ; kept to send
        out null, 5             ; the RT address
        out x, 1                ; T/R
        set y, 0
        jmp !x rcv
        jmp send                ; transmit: the RT sends the data, no data words here
rcv:    out y, 5                ; the subaddress
        jmp !y mode
        set x, 31
        jmp x!=y count
mode:   out y, 1                ; a mode code: one data word for codes 16 to 31
        jmp send
count:  out y, 5                ; the word count
        jmp !y w32
        jmp send
w32:    set x, 1                ; 0 means 32: 1 shifted up five places
        mov osr, x
        out null, 5
        mov y, osr
send:   mov osr, isr            ; Y: data words to follow
        mov crc, null
        set pins, 1 [14]        ; command sync: high for a bit and a half,
        set pins, 2 [11]        ; then low
        jmp bit
bit:    out x, 1                ; a bit, most significant first; the CRC takes it
        jmp !x zero
        set pins, 1 [4]         ; a 1: high,
        set pins, 2             ; then low
        jmp tail
zero:   set pins, 2 [4]         ; a 0: low,
        set pins, 1             ; then high
        jmp tail
tail:   jmp !osre bit
        mov x, crc              ; the parity of the 16
        jmp !x pone
        set pins, 2 [4]         ; odd already: the parity bit is a 0
        set pins, 1 [2]
        jmp ptail
pone:   set pins, 1 [4]         ; even: a 1
        set pins, 2 [2]
        jmp ptail
ptail:  jmp y-- dword           ; a data word follows at once
        set pins, 0             ; the end of the message: transmitter off
quiet:  wait 0 pin 2            ; until the bus has been quiet for the timeout
        wait 1 pin 2 timeout
        jmp quiet
dword:  set pins, 2 [12]        ; data sync: low for a bit and a half,
        pull                    ; the data word
        mov crc, null
        set pins, 1 [11]        ; then high
        jmp bit
|}
;;

let mil1553_bc_next = 1

let mil1553_bc_config =
  { Isa.Thread_config.default with
    set_base = 0
  ; set_count = 2
  ; threshold = 16
  ; out_msb_first = true
  ; crc_poly = 1
  ; crc_init = 0
  ; timeout_vector = mil1553_bc_next
  ; timeout = 140
  }
;;

(* The MIL-STD-1553B bus monitor, on thread 1 beside [mil1553_bc] (see
   there): every word on the bus, the BC's own and the RTs' answers, goes
   to the host as two RX words, the 16 bits and then a tag.

   A word from a quiet bus starts with a command or status sync, whose
   middle is a falling edge a bit and a half after the bus rises; after a
   word, a quarter of a bit time past its end, the bus is high if a
   command or status sync follows at once, and low for a data sync or a
   quiet bus, and then a data sync's middle is a rising edge. From the
   middle of the sync each bit is read a quarter of a bit time into it,
   in its first half, which is the bit (the receiver does not check that
   the second half is the opposite). The CRC register, following the bits
   IN takes, checks the parity over the 17. When no data sync's middle
   comes within two bit times the bus is quiet: [mil1553_mon_idle], the
   timeout vector.

   Pins: P2 = RX, an input. Config: [mil1553_mon_config]: in_base 2;
   threshold 16, autopush; in most significant bit first; crc_poly 1,
   crc_init 0, crc_in; timeout_vector [mil1553_mon_idle], timeout 20; CLKDIV
   as thread 0's.

   Host protocol on the RX FIFO, two words for each word on the bus: its
   16 bits, then a tag: bit 0 set for a command or status sync, clear for
   a data sync; bit 1 set if the parity is right (odd over the 17 bits);
   bit 2 the parity bit as received. Two words every 20 us is more than
   the host port carries at 10 MHz: the driver records them in the packet
   buffer. *)
let mil1553_mon =
  {|
        wait 0 pin 2            ; the bus quiet (RX reads high for two cycles after reset)
idle:   wait 1 pin 2            ; a quiet bus: a command or status sync rises
csync:  set y, 1                ; a command or status sync
        wait 0 pin 2            ; its middle falls
        jmp word [9]
dsync:  set y, 0 [3]            ; a data sync
        wait 1 pin 2 timeout    ; its middle rises, or the bus is quiet
        jmp word [9]
word:   mov isr, null
        mov crc, null
        set x, 15 [3]
bit:    in pins, 1 [8]          ; a bit's first half, most significant first
        jmp x-- bit             ; the 16th pushes the word
        in pins, 1              ; the parity bit
        mov x, crc              ; 1 if the 17 bits have odd parity
        in x, 1
        in y, 1
        push                    ; the tag
        mov isr, null [4]
        in pins, 1              ; just after the word: what comes next
        mov x, isr
        jmp !x dsync
        jmp csync
|}
;;

let mil1553_mon_idle = 1

let mil1553_mon_config =
  { Isa.Thread_config.default with
    in_base = 2
  ; threshold = 16
  ; autopush = true
  ; in_msb_first = true
  ; crc_poly = 1
  ; crc_init = 0
  ; crc_in = true
  ; timeout_vector = mil1553_mon_idle
  ; timeout = 8
  }
;;

(* The two programs, each at address 0 of its own thread's memory. *)
module Mil1553 = struct
  let bc = Asm.assemble mil1553_bc
  let mon = Asm.assemble mil1553_mon

  (* A command word: RT address, T/R, subaddress (or 0 or 31 for a mode
     code), word count (0 meaning 32) or mode code. *)
  let command ~rt ~transmit ~subaddress ~count =
    (rt lsl 11) lor (Bool.to_int transmit lsl 10) lor (subaddress lsl 5) lor (count land 31)
  ;;
end

(* ARINC 429, the avionics data bus: 32-bit words on one twisted pair, at
   100 kbit/s (high speed) or 12.5 kbit/s (low speed). A bit is bipolar
   return to zero: the line goes to HI for the first half of a 1, to LO for
   the first half of a 0, and back to NULL for the second half; words are
   separated by at least four bit times of NULL. A word is sent bit 1
   first: bits 1 to 8 the label, its most significant bit first (the
   reverse of the rest of the word); 9 and 10 the SDI; 11 to 29 the data;
   30 and 31 the SSM; 32 the parity, which makes the ones odd.

   The host gives the label as its octal number reads, in the bottom byte;
   the firmware turns it round in the ISR (IN shifting left), sends the 31
   bits, makes the parity on the CRC register (polynomial 1, following the
   bits OUT shifts), sends it, and keeps four bit times of NULL before the
   next word.

   The line is two wires at +-10 V between them; the chip's pins are the
   inputs of an ARINC 429 line driver (an HI-8586, HI-3182 or similar),
   which takes one logic input high for HI and the other for LO, both low
   for NULL. A logic analyser on those two inputs sees what the decoders
   here read.

   Pins: P0 = HI (the line driver's "1" input), P1 = LO (its "0" input),
   push-pull, both low between words. Config: [arinc429_config]: set_base
   0, set_count 2; threshold 16; in most significant bit first, out least
   significant first; crc_poly 1, crc_init 0. A bit is 20 ticks: CLKDIV 5
   at 10 MHz and 25 at 50 MHz for 100 kbit/s, 40 and 200 for 12.5 kbit/s,
   all exact.

   Host protocol: two TX words a word on the line ([arinc429_words]):
     word 1 : the label in bits 7:0 (octal 205 is 0x85), the SDI in 9:8,
              and data bits 11 to 16 in 15:10
     word 2 : data bits 17 to 29 in 12:0, the SSM in 14:13; bit 15 unused
   Both words of the next are taken in the gap, and when they are there
   in time the gap is exactly four bit times; when not, the line stays at
   NULL until they come. *)
let arinc429_tx =
  {|
        set pins, 0             ; NULL: HI and LO both low
next:   pull                    ; word 1
        out x, 8                ; X: the label
        mov y, osr
        in y, 8                 ; the SDI and data bits 11 to 16, to send after it
        mov osr, x
        set y, 7
rev:    out x, 1                ; the label from its least significant bit
        in x, 1                 ; into the ISR's bottom: turned round
        jmp y-- rev
        pull                    ; word 2
        mov x, isr              ; bits 1 to 16, bit 1 lowest
        mov isr, osr            ; word 2 waits in the ISR
        mov osr, x
        mov crc, null           ; the parity from bit 1
        set y, 30               ; 31 bits
bit:    out x, 1
        jmp !x zero
        set pins, 1 [8]         ; a 1: HI for half a bit
        jmp low
zero:   set pins, 2 [8]         ; a 0: LO
        jmp low
low:    set pins, 0 [4]         ; NULL for the other half
        jmp !osre more
        mov osr, isr            ; after bit 16: word 2
        jmp y-- bit
more:   nop
        jmp y-- bit
        mov x, crc              ; the 31 bits' parity
        jmp !x pone             ; even: the parity bit is a 1
        set pins, 2 [8]         ; odd: a 0
        jmp gap
pone:   set pins, 1 [8]
        jmp gap
gap:    set pins, 0 [15]        ; NULL: the rest of the bit and four more
        nop [15]
        nop [15]
        jmp next [3]
|}
;;

let arinc429_config =
  { Isa.Thread_config.default with
    set_base = 0
  ; set_count = 2
  ; threshold = 16
  ; in_msb_first = true
  ; crc_poly = 1
  ; crc_init = 0
  }
;;

(* The two TX words for an ARINC 429 word. [label] is the octal label's
   value (0o205); [data] is the 19 bits 11 to 29, bit 11 lowest. *)
let arinc429_words ~label ~sdi ~data ~ssm =
  [ label land 0xFF lor ((sdi land 3) lsl 8) lor ((data land 0x3F) lsl 10)
  ; (data lsr 6) land 0x1FFF lor ((ssm land 3) lsl 13)
  ]
;;

(* SpaceWire (ECSS-E-ST-50-12C), data-strobe encoded: two lines, D
   carrying the bits and S changing whenever D does not, so that exactly
   one of the two changes every bit. The characters: a data character is a
   parity bit, a 0 flag and 8 bits least significant first; a control
   character a parity bit, a 1 flag and two bits (FCT 00, EOP 01, EEP 10,
   ESC 11, in the order sent); NULL is ESC then FCT. Each parity bit makes
   the ones odd over itself, the flag after it and the data bits of the
   character before.

   Two threads. This program, on thread 0, makes the characters: it reads
   the host's words, works out each parity bit and pushes the bits, two to
   an RX word, which CHAIN carries to thread 1. [spacewire_ds] on thread 1
   puts them on D and S at one bit every 5 ticks. Every character is an
   even number of bits, so a word never straddles two. The parity is the
   CRC register, which follows the bits IN shifts (polynomial 1: its bit 0
   is their parity): it starts again after each flag, so when the next
   character comes it holds the parity of the last one's data bits, the
   parity bit of a control character (flag 1), and its opposite that of a
   data character, X less one being X's bit 0 turned over.

   Config: [spacewire_chars_config]: threshold 2, autopush; shifts least
   significant bit first; crc_poly 1, crc_init 0, crc_in. CHAIN on.

   Host protocol on thread 0's TX FIFO:
     0x000 to 0x0FF : a data character
     0x100          : EOP, the end of a packet
     0x200 + n      : n NULLs (1 to 255)
   A link starts with NULLs; so the first word should be some. The line
   takes a data character every 50 ticks, faster than the host port can
   push words: the driver plays them from the packet buffer. *)
let spacewire_chars =
  {|
next:   pull
        mov y, osr              ; the word, kept
        out null, 8
        out x, 1                ; bit 8: EOP
        jmp !x notend
        mov x, crc              ; EOP: the parity,
        in x, 1
        set x, 1
        in x, 1                 ; the flag 1,
        mov crc, null
        in null, 1              ; then 0, 1
        in x, 1
        jmp next
notend: out x, 1                ; bit 9: NULLs
        jmp !x data
        mov osr, y
        out y, 8                ; how many
nulls:  jmp y-- null
        jmp next
null:   mov x, crc              ; ESC: the parity,
        in x, 1
        set x, 1
        in x, 1                 ; the flag 1,
        mov crc, null
        in x, 1                 ; 1, 1
        in x, 1
        mov x, crc              ; FCT: the parity,
        in x, 1
        set x, 1
        in x, 1                 ; the flag 1,
        mov crc, null
        in null, 1              ; 0, 0
        in null, 1
        jmp nulls
data:   mov x, crc              ; a data character: the parity,
        jmp x-- dpar            ; turned over: X less one
dpar:   in x, 1
        in null, 1              ; the flag 0,
        mov crc, null
        mov osr, y
        set y, 7
dbit:   out x, 1                ; the 8 bits, least significant first
        in x, 1
        jmp y-- dbit
        jmp next
|}
;;

let spacewire_chars_config =
  { Isa.Thread_config.default with
    threshold = 2
  ; autopush = true
  ; crc_poly = 1
  ; crc_init = 0
  ; crc_in = true
  }
;;

(* SpaceWire's data-strobe encoding, on thread 1 beside [spacewire_chars]
   on thread 0 (see there). Two bits a word, from the chain: after a bit in
   an even place D and S differ, after one in an odd place they are equal,
   so exactly one of them changes every bit; both start low, as a link
   does after reset. A bit is 5 ticks: CLKDIV 1 gives 2 Mbit/s at 10 MHz,
   the standard's lowest data signalling rate, and 10 Mbit/s at 50 MHz, the
   rate a link starts at. When the bits run out the lines hold still, which
   a receiver takes for a disconnect after 850 ns: this is a transmitter
   only, and sends no FCT of its own.

   Real links are LVDS pairs: the pins are the inputs of an LVDS driver
   for each of D and S.

   Pins: P0 = D, P1 = S, push-pull. Config: [spacewire_ds_config]:
   set_base 0, set_count 2; threshold 2, autopull; shifts least
   significant bit first; CLKDIV sets the rate. *)
let spacewire_ds =
  {|
        set pins, 0             ; D and S low
even:   out x, 1
        jmp !x e0
        set pins, 1 [1]         ; D 1, S 0
        jmp odd
e0:     set pins, 2 [1]         ; D 0, S 1
        jmp odd
odd:    out x, 1
        jmp !x o0
        set pins, 3 [1]         ; D 1, S 1
        jmp even
o0:     set pins, 0 [1]         ; D 0, S 0
        jmp even
|}
;;

let spacewire_ds_config ~clkdiv =
  { Isa.Thread_config.default with
    set_base = 0
  ; set_count = 2
  ; threshold = 2
  ; autopull = true
  ; clkdiv
  }
;;

module Spacewire = struct
  let chars = Asm.assemble spacewire_chars
  let ds = Asm.assemble spacewire_ds
  let eop = 0x100
  let nulls n = 0x200 lor n
end

(* ISO 7816-3 smart card reader (the interface device), the character
   layer of T=0: the card's clock, its reset, and characters both ways on
   one open-drain I/O line with their parity, guard times and the error
   signal that asks for a character again.

   The card's rules (ISO/IEC 7816-3): an elementary time unit (etu) is
   F/D clock cycles, 372 until a PPS exchange changes it. A character is a
   start bit (low), 8 data bits and a parity bit, each one etu, then I/O
   high for the guard time: the next character starts 12 etu or more after
   the one before, and a character sent the other way 16 etu or more after
   it. A receiver that finds the parity wrong pulls I/O low 10.5 etu after
   the start for 1 to 2 etu (the error signal); the sender looks at I/O at
   11 etu and, if it is low, sends the character again 2 etu or more
   later. A reset is RST low for 400 clock cycles or more with the clock
   running; the card's answer to reset starts 400 to 40,000 cycles after
   RST rises.

   Two threads. Thread 1 runs [iso7816_clk], the clock: CLK on P0, high
   one tick and low the next, so CLK is the core clock over 2 x its CLKDIV,
   5 MHz at 10 MHz (CLKDIV 1) and at 50 MHz (CLKDIV 5), the most a card may
   be given during its answer to reset. Thread 0 runs this program with
   twice that CLKDIV, so one of its ticks is one period of CLK and an etu
   is 372 ticks, exactly, whatever the clock: 74.4 us at 5 MHz, 13,441
   bit/s, a character every 893 us. Both start in one CTRL write.

   The bit timing is the default F = 372, D = 1 only: the reader sends no
   PPS, which leaves a card in the negotiable mode at those values, and a
   card in the specific mode (TA2 in its answer) at other values needs
   another program. CLK runs as long as thread 1 does; the card's clock
   stop is not used.

   A reset is the thread starting: RST low for 2,118 ticks, then high
   (400 clock cycles is the least ISO 7816-3 allows; the rest covers the
   host's time to make the pins outputs after the first start). The host
   resets the card by stopping thread 0 and starting it again, which
   leaves thread 1 and CLK running.

   Then the program listens. A start bit is taken from a [wait] on I/O
   whose timeout (TIMEOUT ticks; 3 or more) lands on [poll], which looks
   for a word from the host without waiting for one: with autopull, the
   OUT that empties the OSR refills it only if the TX FIFO has a word, and
   [jmp !osre] tells which. So a character from the card is caught a few
   ticks after its start bit falls even while the host is silent, and a
   word from the host is sent as soon as the line is free.

   A character from the card is sampled in the middle of each bit, from
   1.5 etu after its start bit falls; the CRC register (polynomial 1)
   follows the bits IN takes, so after the parity bit it holds 0 if the
   parity is right. Right: the byte goes to the host. Wrong: nothing goes
   to the host, I/O is pulled low from 10.5 etu for 1.46 etu (544 ticks),
   and the program listens for the card's repetition.

   A character to the card: the byte from the host; a start bit; 8 data
   bits, least significant first, each read back from the line as it ends
   so the CRC register follows what was sent; the parity bit from the CRC
   register; I/O released at 10 etu; and at 11 etu a [wait] for the card's
   error signal: if there is none, its timeout lands on [poll] again. If
   the card signals an error, the character goes again 2.4 etu after the
   signal is seen. Characters from the host follow one another 12.08 etu
   apart (TIMEOUT 31). The first one after a character from the card
   waits 6 etu more, so it starts 16 etu or more after that character's
   start bit: X is 0 when the last thing on the line was the card's.

   The convention is the host's: the CRC register's starting value is the
   parity, 0 for the direct convention (TS = 3Bh: a high level is a 1, the
   least significant bit first, an even number of 1s with the parity bit)
   and 1 for the inverse (TS = 3Fh: low is 1, most significant bit first,
   so the levels have an odd number of highs); in the inverse convention
   the host turns each byte round and inverts it. The program does not
   change convention on TS by itself.

   Pins: P0 = CLK (thread 1, push-pull, side-set); P1 = RST, push-pull;
   P2 = I/O, open-drain, with the card's pull-up. Config:
   [iso7816_config]: set_base 1, set_count 2 (RST and I/O: SET writes 2
   for RST low, 3 for RST high and I/O released, 1 to pull I/O low with
   RST high); out_base 2, out_count 1; in_base 2; threshold 8; autopull;
   crc_in, crc_poly 1, crc_init 0 or 1; timeout_vector [iso7816_poll];
   timeout 31. [iso7816_clk_config]: sideset_base 0, sideset_count 1.

   Host protocol: TX words are bytes to send, the line's bits in bits 7:0
   (the byte itself in the direct convention). RX words are the
   characters the card sent and the reader took: the line's bits in 7:0
   and the parity bit in bit 8. A full RX FIFO holds up the program, and
   a character from the card meanwhile is lost: the host takes each word
   within about 12 etu (893 us at 5 MHz). *)
let iso7816 =
  {|
        set pins, 2             ; RST low, I/O released: the card is reset
        set x, 3                ;   for 2,118 ticks,
rst1:   set y, 31         [15]
rst:    jmp y-- rst       [15]
        jmp x-- rst1
        set pins, 3             ;   then RST high: the answer to reset comes
        jmp idle
poll:   mov osr, null           ; the timeout vector: has the host a word?
        out null, 7
        out null, 1             ; the OSR empties: autopull refills it if there is one
        jmp !osre send
idle:   wait 0 pin 2 timeout    ; a start bit from the card, or after TIMEOUT ticks poll
        mov isr, null     [15]  ; a character from the card: R
        mov crc, null     [15]
        set y, 31         [13]
rs:     jmp y-- rs        [15]
rbit:   in pins, 1              ; the 8 data bits from R + 558, the middle of each
        set y, 29         [9]
rl:     jmp y-- rl        [11]
        jmp !isrf rbit
        in pins, 1              ; the parity bit, R + 3534
        mov x, crc              ; X: 0 if the parity is right
        jmp !x good
        mov isr, null     [15]  ; wrong: dropped, and from R + 3905
        set y, 20         [15]
el:     jmp y-- el        [15]
        set pins, 1       [15]  ;   I/O low, the error signal
        set y, 31         [15]
eh:     jmp y-- eh        [15]
        set pins, 3             ;   released 544 ticks later
        jmp idle                ;   the card sends it again
good:   push                    ; the byte, and its parity bit in bit 8
        wait 1 pin 2            ; the parity bit over
        jmp idle
send:   jmp x-- go              ; X is 0 after a character from the card:
        set x, 5                ;   six times
ta:     set y, 29         [9]
tal:    jmp y-- tal       [11]
        jmp x-- ta              ;   an etu, which leaves X not 0
go:     set y, 29               ; an etu: the guard time after a character sent
gl:     jmp y-- gl        [11]
again:  mov isr, osr            ; the byte
        mov crc, null
        set pins, 1       [10]  ; the start bit: T
        set y, 29
sl0:    jmp y-- sl0       [11]
sbit:   mov pins, isr     [8]   ; a data bit, from T + 372
        set y, 29
sl:     jmp y-- sl        [11]
        in pins, 1              ; read back as it ends, for the parity
        jmp !isrf sbit
        mov pins, crc     [10]  ; the parity bit, T + 3348
        set y, 29
pl:     jmp y-- pl        [11]
        set pins, 3       [10]  ; I/O released, T + 3720: the guard time
        set y, 29
gt:     jmp y-- gt        [11]
        wait 0 pin 2 timeout    ; T + 4092: the card's error signal? If not, poll
        set y, 31         [15]  ; it is: wait for it to end,
w:      jmp y-- w         [15]
        wait 1 pin 2
        jmp go                  ; and send the character again
|}
;;

(* Where [iso7816]'s timeout vector points: the label [poll]. *)
let iso7816_poll = 7

let iso7816_config ~clkdiv ~inverse =
  { Isa.Thread_config.default with
    set_base = 1
  ; set_count = 2
  ; out_base = 2
  ; out_count = 1
  ; in_base = 2
  ; threshold = 8
  ; autopull = true
  ; crc_in = true
  ; crc_poly = 1
  ; crc_init = Bool.to_int inverse
  ; timeout_vector = iso7816_poll
  ; timeout = 31
  ; clkdiv
  }
;;

(* The card's clock, on thread 1 beside [iso7816]: high one tick, low the
   next. *)
let iso7816_clk =
  {|
        .side_set 1
clk:    nop                 side 1
        jmp clk             side 0
|}
;;

let iso7816_clk_config ~clkdiv = { Isa.Thread_config.default with sideset_base = 0; sideset_count = 1; clkdiv }

(* A byte as the line carries it: itself in the direct convention; in the
   inverse, turned round and inverted. Its own inverse either way. *)
let iso7816_line ~inverse byte = if inverse then lnot (reverse_byte byte) land 0xFF else byte

(* KNX TP1, the twisted-pair medium of the KNX building automation bus: a
   sender of telegrams, which then listens for the acknowledgement. 9600
   bit/s; a logical 0 is the bus pulled low for 35 us at the start of its
   104 us bit, a logical 1 is no pulse. A character is a start bit (a 0), 8
   data bits least significant first, an even parity bit and a stop bit
   (a 1), and the next character of a telegram starts two bit times after
   that stop bit: thirteen bit times from start to start. A telegram is its
   control field, source address, destination address, the field with the
   address type, hop count and length, the TPCI and APCI and data, and a
   checksum: the exclusive or of all its bytes, inverted.

   The host sends the bytes. The firmware makes every character, the
   parity bits, the timing and the checksum. The checksum is the CRC
   register with the polynomial 0x80: every bit OUT shifts goes in at the
   top of eight bits that turn right once a bit, so after each byte the
   register is its old value exclusive or the byte; read inverted, its low
   byte is the checksum. The parity is Y: it starts at 0 and counts down
   once for every 1 sent, so its bit 0 is the parity of the 1s so far.

   After the checksum's stop bit the bus is left alone and the firmware
   waits for an acknowledgement (KNX's receivers send one character 15 bit
   times after a telegram): it waits [timeout] ticks for a start bit and
   reads ten bits, each 17 us into its bit time, where a 0's pulse is.
   Then the bus is quiet for 54 bit times or more before the next
   telegram. It sends without listening first, so it does not give way to
   another sender (KNX's arbitration), and it does not repeat a telegram
   that is not acknowledged: the host decides.

   The real bus is 30 V DC, and a 0 is a drop of a few volts with the
   overshoot that follows it: a transceiver (a TP-UART, an NCN5120, or
   discrete parts) drives and reads it. Here the pin stands for the bus as
   a wired AND: open-drain, low for a pulse, and read back for the
   acknowledgement, which another device pulls low.

   Pins: P0 = the bus, open-drain, with a pull-up. Config:
   [knx_tx_config]: out_base 0, out_count 1; set_base 0, set_count 1;
   in_base 0; threshold 8; crc_poly 0x80, crc_init 0, crc_invert;
   timeout_vector [knx_noack], timeout = the ticks to wait for an
   acknowledgement (one is due 1727 ticks after the wait starts, so 2000
   leaves two and a half bit times to spare); a tick is 1 us:
   CLKDIV 10 at 10 MHz, 50 at 50 MHz, 1 at 1 MHz. A bit is 104 ticks, so
   the bit rate is 9615 bit/s, 0.16% fast; the pulse is 35 ticks.

   Host protocol, per telegram:
     TX : its bytes without the checksum, one a word; the last with bit 8
          set ([knx_words]). The next byte is taken in the stop bit of the
          character before, so a host that is late stretches the gap,
          which a receiver takes as the end of the telegram.
     RX : one word once the acknowledgement has been read: its ten bits,
          the byte in bits 7:0, its parity bit in bit 8 and its stop bit
          in bit 9 (0x2CC for an ACK); or 0 if no start bit came. *)
let knx_tx =
  {|
next:   mov crc, null           ; the checksum, the bytes' exclusive or, from 0
        pull                    ; a telegram's first byte
char:   set y, 0                ; -1: Y counts this character's 1s down
        set pins, 0             ; 0: the start bit, a 0: the bus pulled low
        nop [15]                ; 1..16
        nop [15]                ; 17..32
        nop [1]                 ; 33..34
        set pins, 1             ; 35: released
        set x, 3                ; 36
sr:     jmp x-- sr [15]         ; 37..100
        jmp bit [1]             ; 101..102
bit:    out x, 1                ; 103: a data bit, least significant first; the checksum takes it
        mov pins, x             ; 0: a 0 pulls the bus low, a 1 leaves it
        jmp !x zero             ; 1
        jmp y-- one             ; 2: a 1: Y's bit 0 becomes the parity so far
one:    nop [15]                ; 3..18
        nop [15]                ; 19..34
        set pins, 1             ; 35
        set x, 3                ; 36
br:     jmp x-- br [15]         ; 37..100
        nop                     ; 101
        jmp !osre bit           ; 102
        nop                     ; 103
        mov pins, y             ; 0: the parity bit, even
        nop [15]                ; 1..16
        nop [15]                ; 17..32
        nop [1]                 ; 33..34
        set pins, 1             ; 35: the stop bit and two bit times of rest follow
        mov x, osr              ; 36: the word's bits 15:8, now at the bottom
        jmp !x more             ; 37: 0: another byte
        jmp x-- last            ; 38
last:   jmp !x cks              ; 39: it was 1: the checksum next
        jmp ack                 ; 40: it was the checksum (0xFF): listen
more:   pull                    ; 38: the next byte
        set x, 22               ; 39
mw:     jmp x-- mw [15]         ; 40..407
        nop [5]                 ; 408..413
        jmp char                ; 414: the next start bit at 416, 13 bit times after this one's
cks:    mov osr, crc            ; 40: the checksum, the exclusive or inverted; the register stops
        set x, 22               ; 41
cw:     jmp x-- cw [15]         ; 42..409
        nop [3]                 ; 410..413
        jmp char                ; 414
zero:   jmp one                 ; 2: a 0, as long as a 1
ack:    wait 0 pin 0 timeout    ; the acknowledgement's start bit, or to [noack]
        set y, 9                ; ten bits
        set x, 6
aw:     jmp x-- aw [15]
        nop [3]
abit:   in pins, 1              ; 17 us into each bit: low for a 0
        set x, 5
ab:     jmp x-- ab [15]
        nop [4]
        jmp y-- abit            ; every 104 ticks
        push                    ; the byte, its parity bit and its stop bit
        jmp quiet
noack:  mov isr, null           ; no start bit in time: 0
        push
quiet:  set y, 10               ; 54 bit times and more of quiet bus
qo:     set x, 31
qi:     jmp x-- qi [15]
        jmp y-- qo
        jmp next
|}
;;

let knx_noack = Asm.label knx_tx "noack"

let knx_tx_config ~clkdiv ~timeout =
  { Isa.Thread_config.default with
    out_base = 0
  ; out_count = 1
  ; set_base = 0
  ; set_count = 1
  ; in_base = 0
  ; threshold = 8
  ; crc_poly = 0x80
  ; crc_init = 0
  ; crc_invert = true
  ; timeout_vector = knx_noack
  ; timeout
  ; clkdiv
  }
;;

(* A telegram's TX words: its bytes, the checksum left out, the last with
   bit 8 set. *)
let knx_words bytes =
  List.mapi bytes ~f:(fun i b -> (b land 0xFF) lor if i = List.length bytes - 1 then 0x100 else 0)
;;

(* IEC 61375-3-1 MVB, the Multifunction Vehicle Bus of trains: a sender of
   master frames and slave frames. 1.5 Mbit/s, Manchester coded: a 1 is
   high then low, a 0 low then high. A frame starts with a start bit (a 1)
   and an 8-bit start delimiter that has non-data symbols in it, NH (high
   for a whole bit time) and NL (low): 1 NH NL 0 NH NL 0 0 0 for a master
   frame, 1 1 1 1 NL NH 1 NL NH for a slave frame. Then the data, most
   significant bit first: a master frame is 16 bits (the function code
   and the address), a slave frame 16, 32, 64, 128 or 256 bits, and after
   every 64 bits, or after all of them in a shorter frame, an 8-bit check
   sequence. The frame ends with an end delimiter; here it is an NH, after
   which the line goes silent (low), so a frame both starts and ends with
   a change of level.

   The check sequence is a 7-bit CRC with the generator x^7 + x^6 + x^5 +
   x^2 + 1, an even parity bit over the data and those 7 bits, and all 8
   inverted. The firmware computes it on the CRC register with one
   polynomial, x^8 + x^5 + x^3 + x^2 + x + 1: the generator times x + 1
   (0xF4 written for a register that shifts right). The remainder R by
   that product gives both. The 8 bits wanted are R itself when R's last
   bit (which is the parity bit) is 0; when it is 1, they are R with the
   bits for x^7, x^6, x^5 and x^2 turned over, because the generator plus
   1 is a multiple of x + 1 whose remainder by the generator is 1. So
   after a block the register is read inverted, its parity bit decides,
   and the eight bits go out from the ISR, which shifts right as the
   register holds them (first bit lowest), with a mask in the OSR that
   says which to turn over.

   The words after the first are counted down in Y, and a word with a
   multiple of 4 words after it ends a 64-bit block. That is tested when a
   word is pulled, and picks one of two copies of the bit loop: the copy
   for a word that ends a block goes on to the check sequence.

   Timing: a half bit is 12 ticks, so the core clock must be 36 MHz times
   CLKDIV: at 36 MHz with CLKDIV 1 the bit rate is exactly 1.5 Mbit/s. At
   40 MHz no whole number of clocks makes a bit (26.7 are needed). Two
   things make 12 ticks enough. A block's last bit enters the CRC register
   as it is shifted out, a bit before it goes on the line, so the register
   is read while that bit's first half is still on the pin. And the
   register starts again inside every check bit, as the OUTs that read the
   mask feed it too; the reset that counts is the eighth bit's.

   The real bus is RS-485 (ESD) or transformer coupled (EMD): the pins are
   for a line driver, P0 its data input and P1 its enable. A frame starts
   after eight bit times or more of silence.

   Pins: P0 = data, high for the line's high; P1 = the driver's enable;
   both push-pull, low while the bus is silent. Config: [mvb_config]:
   out_base 0, out_count 1; set_base 0, set_count 2; threshold 16; out
   most significant bit first; crc_poly 0xF4, crc_init 0, crc_invert.

   Host protocol, per frame:
     TX word 0 : bit 15 set for a master frame; bits 3:0 the number of
                 16-bit words less one: 0 for a master frame; 0, 1, 3, 7 or
                 15 for a slave frame of 16 to 256 bits ([mvb_words])
     then      : the words. A master frame's word is the function code in
                 bits 15:12 and the address in 11:0.
   A word is taken in the last bit of the one before, one every 10.7 us:
   the driver plays them from the packet buffer, faster than the host port
   could push them. *)
let mvb =
  {|
next:   set pins, 0             ; silent: the line low, the driver off
        set x, 15
gap:    jmp x-- gap [11]        ; eight bit times
        pull                    ; the header
        out x, 1                ; bit 15: a master frame
        out null, 11
        out y, 4                ; Y: the words after the first
        pull                    ; the first word
        jmp !x slave
        set pins, 3 [11]        ; half bit 1: the start bit, high; the driver on
        set pins, 2 [11]        ; 2
        set pins, 3 [11]        ; 3, 4: NH
        nop [11]
        set pins, 2 [11]        ; 5, 6: NL
        nop [11]
        nop [11]                ; 7, 8: 0
        set pins, 3 [11]
        nop [11]                ; 9, 10: NH
        nop [11]
        set pins, 2 [11]        ; 11, 12: NL
        nop [11]
        nop [11]                ; 13, 14: 0
        set pins, 3 [11]
        set pins, 2 [11]        ; 15, 16: 0
        set pins, 3 [11]
        set pins, 2 [10]        ; 17, 18: 0
        jmp first
slave:  set pins, 3 [11]        ; 1: the start bit
        set pins, 2 [11]        ; 2
        set pins, 3 [11]        ; 3, 4: 1
        set pins, 2 [11]
        set pins, 3 [11]        ; 5, 6: 1
        set pins, 2 [11]
        set pins, 3 [11]        ; 7, 8: 1
        set pins, 2 [11]
        nop [11]                ; 9, 10: NL
        nop [11]
        set pins, 3 [11]        ; 11, 12: NH
        nop [11]
        nop [11]                ; 13, 14: 1
        set pins, 2 [11]
        nop [11]                ; 15, 16: NL
        nop [11]
        set pins, 3 [10]        ; 17, 18: NH
        jmp first
first:  set pins, 3             ; 204: half bit 18, high
        mov crc, null           ; 205: the check sequence covers the data alone
        out x, 1                ; 206: the first bit
        jmp !y fl [6]           ; 207..213: a frame of one word: it ends the block
        set page, 1             ; 214
        jmp bitn                ; 215
fl:     set page, 1             ; 214
        jmp bitl                ; 215
.align
bitn:   mov pins, x             ; 0: the first half: the bit
        jmp x-- n1 [10]         ; 1..11: X - 1, whose bit 0 is the bit's opposite
n1:     mov pins, x             ; 12: the second half
        jmp !osre nmore [2]     ; 13..15
        jmp y-- nw              ; 16: the word has gone; Y > 0 here
nw:     pull                    ; 17: the next word
        mov isr, null           ; 18
        in y, 2                 ; 19
        mov x, isr              ; 20: the words after it, modulo 4
        jmp !x lw               ; 21: 0: it ends a block
        out x, 1                ; 22: its first bit; the CRC register takes it
        jmp bitn                ; 23
lw:     out x, 1                ; 22
        jmp bitl                ; 23
nmore:  out x, 1 [6]            ; 16..22: the next bit
        jmp bitn                ; 23
bitl:   mov pins, x             ; 0: the same, in a word that ends a block
        jmp x-- l1              ; 1
l1:     jmp !osre lmore         ; 2
        mov isr, crc            ; 3: the block's last bit, already in the register: read it, inverted; it stops
        mov osr, isr            ; 4
        out null, 8 [6]         ; 5..11
        mov pins, x             ; 12: the last bit's second half
        out x, 1                ; 13: the register's bit 7, the parity bit, inverted
        jmp !x odd              ; 14
        set x, 0                ; 15: parity bit 0: every bit as it is
        jmp x-- even            ; 16: X = 0xFFFF
even:   mov osr, x              ; 17
        out null, 8 [1]         ; 18..19: the mask in bits 15:8, a 1 for each bit as it is
cb:     out x, 1                ; 20: the mask's bit for the next check bit
        jmp !x cf               ; 21
        nop [1]                 ; 22..23
        mov pins, isr           ; 0: the bit
        mov x, isr              ; 1
        mov crc, null [8]       ; 2..10: the next block's from 0: the eighth bit always comes this way
        jmp x-- cq              ; 11
cq:     mov pins, x             ; 12: its opposite
        jmp ct                  ; 13
cw:     jmp cb [3]              ; 16..19
odd:    set x, 27               ; 15: parity bit 1: 00011011, bits 0, 1, 2 and 5 turned over
        mov osr, x              ; 16
        out null, 8             ; 17
        jmp cb [1]              ; 18..19
lmore:  nop [8]                 ; 3..11
        mov pins, x             ; 12
        out x, 1 [9]            ; 13..22
        jmp bitl                ; 23
cf:     mov x, isr              ; 22
        jmp x-- cg              ; 23
cg:     mov pins, x             ; 0: the bit turned over
        nop [10]                ; 1..11
        mov pins, isr [1]       ; 12..13: and its opposite
ct:     in null, 1              ; 14: the next check bit to bit 0
        jmp !osre cw            ; 15: eight in all
        jmp y-- nw              ; 16: the next block's first word, if there is one
        nop [6]                 ; 17..23: the frame's last block
        set pins, 3 [15]        ; 24..39: the end delimiter, NH
        nop [5]                 ; 40..45
        set page, 0             ; 46
        jmp next                ; 47
|}
;;

let mvb_config ~clkdiv =
  { Isa.Thread_config.default with
    out_base = 0
  ; out_count = 1
  ; set_base = 0
  ; set_count = 2
  ; threshold = 16
  ; out_msb_first = true
  ; crc_poly = 0xF4
  ; crc_init = 0
  ; crc_invert = true
  ; clkdiv
  }
;;

(* A frame's TX words: its header, then its 16-bit words. *)
let mvb_words ~master (words : int list) =
  let n = List.length words in
  assert (if master then n = 1 else List.mem [ 1; 2; 4; 8; 16 ] n ~equal:Int.equal);
  ((if master then 0x8000 else 0) lor (n - 1)) :: words
;;

(* SMPTE linear timecode (LTC) at 25 frames a second, as EBU uses it: an
   80-bit frame every 40 ms, 2000 bit/s, in biphase mark code: the level
   turns over at the start of every bit, and a 1 turns it over in its
   middle too. A frame is the time and the user bits laid out as SMPTE 12M
   has them, least significant bit first (frame units 0-3, user bits 4-7,
   frame tens 8-9, drop frame 10, colour frame 11, user bits 12-15, then
   seconds, minutes and hours the same way, with flags at 27, 43, 58 and
   59), and then the sync word 0011 1111 1111 1101.

   The host sends each frame's first 64 bits as four words; the firmware
   sends them biphase coded with nothing between frames, makes the sync
   word, and puts the polarity correction bit (bit 59 at 25 frames a
   second) into each frame: it makes the frame's 1s even, so every frame
   starts with the line at the same level. That bit depends on bits that
   come after it (60 to 63), so when the fourth word arrives it is run
   through the CRC register (polynomial 1: the parity of every bit OUT
   shifts) before it is sent: all its bits once, bit 48 twice more and bit
   59 once more, which with the three words before leaves the parity of
   every bit but 59; read inverted, that is the polarity bit, and the word
   is put back together around it in the ISR. Bit 59 as the host sends it
   does not count.

   The level is Y's bit 0: Y counts down once for every edge, and
   [mov pins, y] puts it out. The ISR counts the frame's five words
   (four, then the sync word, built in the ISR from SET values); at the
   end of each word the count picks what comes next, with every path the
   same length.

   It does not count the frames itself: the host sends every frame's time.
   It sends only 25 frame timecode: at 30 frames a second the polarity bit
   is bit 27, and it depends on 36 bits the host has not sent by then.

   A half bit is 100 ticks: 25 frames a second with CLKDIV 25 at 10 MHz,
   125 at 50 MHz, 1 at 400 kHz, all exact. A real LTC output is an audio
   level signal: the pin needs a level shifter or a transformer.

   Pins: P0 = the line, push-pull. Config: [ltc_config]: out_base 0,
   out_count 1; set_base 0, set_count 1; threshold 16; least significant
   bit first; crc_poly 1, crc_init 0, crc_invert.

   Host protocol: four words for each frame, bits 0-15, 16-31, 32-47 and
   48-63 ([ltc_words]). A frame's first word is taken as its first bit
   starts, the others a bit before they are needed, so the host has a
   frame's time (40 ms) to send the next; if it sends none, the line
   stays at the level the last frame's sync word ended with an edge to. *)
let ltc =
  {|
        set y, 1                ; the level, turned over before each bit: low first
        pull                    ; the first frame's first word: wait for the host
        set x, 5
        mov isr, x              ; five words to a frame
        jmp bit                 ; the first edge
frame:  mov crc, null           ; 108: the parity, from 0
        set x, 5                ; 109
        mov isr, x              ; 110: five words to the frame
        set x, 21               ; 111
fw:     jmp x-- fw [3]          ; 112..199
        jmp y-- fe              ; 0: the level turns over
fe:     mov pins, y             ; 1: the edge the frame's first bit starts with
        pull                    ; 2: its first word: wait for the host
        jmp bo                  ; 3
bit:    jmp y-- edge            ; 0: the level turns over
edge:   mov pins, y [2]         ; 1..3: the edge every bit starts with
bo:     out x, 1                ; 4: the bit; the CRC register takes it
        jmp !x zero             ; 5
        set x, 22 [1]           ; 6..7: a 1
one:    jmp x-- one [3]         ; 8..99
        jmp y-- mid             ; 100
mid:    mov pins, y             ; 101: its edge in the middle
        jmp rest                ; 102
zero:   set x, 23               ; 6: a 0
zl:     jmp x-- zl [3]          ; 7..102
rest:   jmp !osre more          ; 103
        mov x, isr              ; 104: the word has gone
        jmp x-- dw              ; 105
dw:     mov isr, x              ; 106
        jmp !x frame            ; 107: the sync word: a new frame
        jmp x-- dx              ; 108
dx:     jmp !x tosync           ; 109: the fourth word: the sync word next
        jmp x-- dz              ; 110
dz:     jmp !x last             ; 111: the third: the fourth next
        pull                    ; 112: the second or the third word
wt:     set x, 20               ; 113
wl:     jmp x-- wl [3]          ; 114..197
        jmp bit [1]             ; 198..199
more:   jmp wt [8]              ; 104..112
last:   pull                    ; 112: the fourth word; its bit 11 is bit 59
        mov isr, osr            ; 113: a copy
        out null, 1             ; 114: bit 48 to the parity
        mov osr, isr            ; 115
        set x, 15               ; 116
lp:     out null, 1             ; 117..148: bits 48 to 63 to the parity
        jmp x-- lp
        mov osr, isr            ; 149
        mov isr, null           ; 150
        out x, 11               ; 151: bits 48 to 58; 48 to the parity a third time
        in x, 11                ; 152
        out null, 1             ; 153: bit 59, to the parity a second time
        mov x, crc              ; 154: the parity of the rest, inverted: the polarity bit
        in x, 1                 ; 155
        out x, 4                ; 156: bits 60 to 63
        in x, 4                 ; 157
        mov osr, isr            ; 158: the word with its polarity bit
        set x, 2                ; 159
        mov isr, x              ; 160: two words left
        set x, 8                ; 161
ll:     jmp x-- ll [3]          ; 162..197
        jmp bit [1]             ; 198..199
tosync: set page, 1             ; 110
        jmp sync                ; 111
.align
sync:   mov isr, null           ; 112
        in null, 2              ; 113: bits 64 and 65: 0
        set x, 31               ; 114
        in x, 5                 ; 115: 66 to 70: 1
        in x, 5                 ; 116: 71 to 75
        in x, 2                 ; 117: 76 and 77
        in null, 1              ; 118: 78: 0
        set x, 1                ; 119
        in x, 1                 ; 120: 79: 1
        mov osr, isr            ; 121: the sync word
        mov isr, x              ; 122: one word left
        set x, 17               ; 123
sl:     jmp x-- sl [3]          ; 124..195
        set page, 0 [2]         ; 196..198
        jmp bit                 ; 199
|}
;;

let ltc_config ~clkdiv =
  { Isa.Thread_config.default with
    out_base = 0
  ; out_count = 1
  ; set_base = 0
  ; set_count = 1
  ; threshold = 16
  ; crc_poly = 1
  ; crc_init = 0
  ; crc_invert = true
  ; clkdiv
  }
;;

(* A frame's four TX words, from the time (each part in BCD in the frame),
   the eight user-bit nibbles (first in bits 4-7) and the colour frame
   flag; bit 59, the polarity bit, is left 0 for the chip. *)
let ltc_words ?(user = List.init 8 ~f:(fun _ -> 0)) ?(colour = false) ~hours ~minutes ~seconds ~frames () =
  assert (hours < 24 && minutes < 60 && seconds < 60 && frames < 25 && List.length user = 8);
  let digit v k = (if k = 0 then v % 10 else v / 10) in
  let u k = List.nth_exn user k land 0xF in
  let word ~units ~tens ~u0 ~u1 ~flags = units lor (u0 lsl 4) lor (tens lsl 8) lor (flags lsl 10) lor (u1 lsl 12) in
  [ word ~units:(digit frames 0) ~tens:(digit frames 1) ~u0:(u 0) ~u1:(u 1) ~flags:(Bool.to_int colour lsl 1)
  ; word ~units:(digit seconds 0) ~tens:(digit seconds 1) ~u0:(u 2) ~u1:(u 3) ~flags:0
  ; word ~units:(digit minutes 0) ~tens:(digit minutes 1) ~u0:(u 4) ~u1:(u 5) ~flags:0
  ; word ~units:(digit hours 0) ~tens:(digit hours 1) ~u0:(u 6) ~u1:(u 7) ~flags:0
  ]
;;

(* DCC (NMRA S-9.2), the track signal of a model railway: the chip as the
   command station's signal generator. The rails carry the signal and the
   power at once, as a square wave whose half periods carry the bits: a 1
   is two halves of 58 us, a 0 two halves of 100 us (S-9.2 allows 55 to 61
   and 95 to 9900; the decoders in the locomotives take 52 to 64 and 90 to
   10000). A packet is a preamble of at least 14 ones, then each byte after
   a 0 start bit, most significant bit first, then a 0, the error detection
   byte (the exclusive or of every byte before it) and a 1, the packet end
   bit, which may count as the next preamble's first.

   The host gives the bytes of each packet; the firmware makes the
   preamble (17 ones, the end bit and 16 more), the start bits, the error
   detection byte and the end bit, and every half period. The exclusive or
   runs in the ISR, one [xor] a byte: the host puts each byte in bits 15-8
   of its word, the shift order of OUT with [out_msb_first], and sets bit 0
   of the last byte's word, so after that byte the ISR's bit 0 is set and
   its high byte is the error detection byte, sent through the same path
   as the data. A full ISR marks that byte, so that after it the preamble
   follows.

   Every bit is timed from its first edge: each half is a [set pins] and a
   loop on X, and the work between bits (the next bit from the OSR, the
   count of bits left in Y, the next byte from the host, the exclusive or)
   is done inside the halves, every path the same length.

   A command station must never leave the track without packets: when it
   has nothing to say it sends idle packets (0xFF 0x00 0xFF). Here that is
   the host's part: it keeps the TX FIFO fed ([Dcc] in
   host/rail_protocols.py sends idle packets between commands). If it does
   not, the firmware waits for the next byte with the track held at one
   polarity, which a locomotive reads as DC.

   P0 and P1 are the two rails' signals, always opposite (P high in the
   first half of every bit). They drive a motor driver's two inputs (an
   H bridge such as a DRV8871 or an L298), which drives the track.

   Pins: P0 = P, P1 = N, push-pull. Config: [dcc_config]: set_base 0,
   set_count 2; threshold 16; out most significant bit first; a tick of
   1 us (CLKDIV 40 at 40 MHz, 10 at 10 MHz, 1 at 1 MHz).

   Host protocol on the TX FIFO: each byte of a packet in bits 15-8 of a
   word, bit 0 set on the packet's last byte ([dcc_words]); 2 to 5 bytes, the
   error detection byte left out. A word is taken in the start bit before
   its byte, so the host has a byte's time (about 1 ms) to send the next. *)
let dcc =
  {|
start:  set y, 16               ; 17 ones before the first packet
        jmp pre
bdone:  jmp !isrf bdd           ; -8: a byte has gone; was it the checksum?
        set y, 16 [4]           ; -7..-3: yes: the end bit and 16 preamble ones
        jmp pre [1]             ; -2..-1
bdd:    mov x, isr              ; -7: bit 0 is set once the last byte is in
        set y, 1                ; -6
        and x, y                ; -5
        jmp !x bdm [2]          ; -4..-2
        jmp sbc                 ; -1: a start bit, then the checksum
bdm:    jmp sbd                 ; -1: a start bit, then the next byte
pre:    set pins, 1 [14]        ; a 1 of the preamble: 0..14
        set x, 6                ; 15
p1:     jmp x-- p1 [5]          ; 16..57
        set pins, 2 [14]        ; s0..14
        set x, 5                ; s15
p2:     jmp x-- p2 [5]          ; s16..51
        jmp y-- prg [4]         ; s52..56
        jmp sbd                 ; s57: the first byte's start bit
prg:    jmp pre                 ; s57
sbc:    set pins, 1             ; the start bit before the checksum: 0
        mov osr, isr            ; 1: the checksum, in the high byte
        mov isr, null           ; 2
        in null, 16             ; 3: a full ISR marks the checksum byte
        set y, 7                ; 4: eight bits
        set x, 30               ; 5
c1:     jmp x-- c1 [2]          ; 6..98
        jmp sb2                 ; 99
sbd:    set pins, 1             ; the start bit before a byte: 0
        pull                    ; 1: the byte in bits 15-8, bit 0 set if it is the last
        mov x, osr              ; 2
        mov y, isr              ; 3
        xor y, x                ; 4: the checksum, in the high byte
        mov isr, y              ; 5
        set y, 7                ; 6: eight bits
        set x, 22               ; 7
d1:     jmp x-- d1 [3]          ; 8..99
sb2:    set pins, 2 [14]        ; s0..14
        set x, 26               ; s15
d2:     jmp x-- d2 [2]          ; s16..96
        jmp nxt                 ; s97
nxt:    out x, 1                ; -2: the next bit, most significant first
        jmp !x zero             ; -1
one:    set pins, 1 [14]        ; 0..14
        set x, 6                ; 15
o1:     jmp x-- o1 [5]          ; 16..57
        set pins, 2 [14]        ; s0..14
        set x, 4                ; s15
o2:     jmp x-- o2 [5]          ; s16..45
        jmp y-- ogo [2]         ; s46..48
        jmp bdone               ; s49: bdone at s50
ogo:    nop [5]                 ; s49..54
        jmp nxt                 ; s55
zero:   set pins, 1 [14]        ; 0..14
        set x, 13               ; 15
z1:     jmp x-- z1 [5]          ; 16..99
        set pins, 2 [14]        ; s0..14
        set x, 11               ; s15
z2:     jmp x-- z2 [5]          ; s16..87
        jmp y-- zgo [2]         ; s88..90
        jmp bdone               ; s91: bdone at s92
zgo:    nop [5]                 ; s91..96
        jmp nxt                 ; s97
|}
;;

let dcc_config ~clkdiv =
  { Isa.Thread_config.default with
    set_base = 0
  ; set_count = 2
  ; threshold = 16
  ; out_msb_first = true
  ; clkdiv
  }
;;

(* A packet's TX words: each byte in bits 15-8, bit 0 set on the last. *)
let dcc_words bytes =
  assert (List.length bytes >= 2 && List.length bytes <= 5);
  List.mapi bytes ~f:(fun i b ->
    assert (b >= 0 && b < 256);
    (b lsl 8) lor Bool.to_int (i = List.length bytes - 1))
;;

(* OpenTherm (Protocol Specification v2.2), between a room thermostat (the
   master) and a boiler (the slave): both ends at once, on two threads
   running this one program from different start addresses. A frame is
   Manchester coded (bi-phase-L) at 1000 bit/s: a bit is two halves of
   500 us, a 1 high then low and a 0 low then high, on a line that is low
   while idle. It is a start bit (1), 32 bits most significant first and a
   stop bit (1). The 32 bits are the parity bit, which makes the number of
   1s in all 32 even, the message type (3 bits: 0 READ-DATA, 1 WRITE-DATA,
   2 INVALID-DATA from the master; 4 READ-ACK, 5 WRITE-ACK, 6 DATA-INVALID,
   7 UNKNOWN-DATAID from the slave), 4 spare bits (0), the data-id (8 bits)
   and the data-value (16 bits). The master sends a request at least once
   a second; the slave answers 20 to 800 ms after the request ends; the
   master waits 100 ms after the answer before its next request.

   Sending is the same at both ends: the host gives a frame's two 16-bit
   halves and the program makes the parity bit, the start and stop bits
   and the halves of every bit. The parity runs in the CRC register
   (polynomial 1, which keeps the parity of the bits it is given; it
   follows IN): each of bits 30-0 goes out of the OSR into X and in again
   to the ISR, which leaves the high half put back together in the ISR
   and the parity in the register. Then the high half is built with the
   parity bit on top and the bits go out through X, [mov pins, x] for the
   first half and again after [not x] for the second. The ISR's count
   tells the high half from the low one, and Y counts the stop bit.

   What comes after a frame is sent depends on who sent it, which the
   frame says: bit 30, the top of the message type, is 0 in a request and
   1 in an answer. After a request the thread listens for the answer, on
   the slave's line; after an answer, for the next request, on the
   master's. Each listener is a page of its own, as [wait] names its pin.

   Receiving: the listener waits for the line to rise from idle (the
   start bit) and for the start bit's middle. From each middle it waits
   700 us, into the first half of the next bit, which is the bit's value:
   it takes it with [in pins] (the CRC register keeps the parity of what
   IN takes) and with [mov x, pins] masked by Y to know which way the
   middle will go, and waits for that edge, so every bit is timed from
   the middle of the one before. After 32 bits it checks the stop bit's
   first half is high, waits for its middle, and reads the parity: 0 is a
   good frame, which goes to the host with its parity bit cleared. Every
   wait inside a frame has a time limit, [timeout] ticks, after which the
   frame is dropped.

   The master listens for the answer for 32 waits of [timeout] + 1 ticks
   (TIMEOUT 500, 25 ms: 808 ms in all), then gives up; it gives the host
   0xFFFF 0xFFFF for a missing answer or one that is not a good frame,
   then waits 103 ms and sends the next request when the host has given
   it. The slave ignores a request that is not a good frame, as the
   specification asks, and answers a good one after 21 ms (and the 5 ms
   its parity takes), or later if the host is slower.

   The line itself is 24 V, the master signalling with voltage and the
   slave with current: each pin needs an OpenTherm interface (the
   thermostat side for the master, the boiler side for the slave). The
   pins are the logic levels: high is the line's high (active) state.

   Pins: P0 = the master's line (requests), P1 = the slave's (answers).
   The master drives P0 and reads P1; the slave drives P1 and reads P0.
   On one chip both ends talk to each other with no wiring; a chip that
   is only the thermostat has P1 as an input from its interface, one that
   is only the boiler P0. Config: [opentherm_config]: master: start 0,
   out_base 0, in_base 1, timeout_vector [opentherm_late]; slave: start
   [opentherm_slave], out_base 1, in_base 0, timeout_vector
   [opentherm_hunt]; both: out_count 1; threshold 16; in and out most
   significant bit first; crc_poly 1, crc_init 0, crc_in; timeout 500; a
   tick of 50 us (CLKDIV 2000 at 40 MHz, 500 at 10 MHz). Enable the
   threads before making the pins push-pull: the program drives them low.

   Host protocol, the same at both ends: TX, two words a frame to send:
   bits 31-16 (bits 14-12 the message type, 7-0 the data-id; bit 15, the
   parity bit, is the chip's) and bits 15-0 (the data-value)
   ([opentherm_words]). RX, two words a frame received, the same way
   with bit 15 clear; from the master 0xFFFF 0xFFFF where no good answer
   came. *)
let opentherm =
  {|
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
|}
;;

let opentherm_slave = Asm.label opentherm "slave"
let opentherm_late = Asm.label opentherm "late"
let opentherm_hunt = Asm.label opentherm "hunt"

(* Thread 0 the master, thread 1 the slave. *)
let opentherm_config ~clkdiv ~master =
  { Isa.Thread_config.default with
    start = (if master then 0 else opentherm_slave)
  ; out_base = (if master then 0 else 1)
  ; out_count = 1
  ; in_base = (if master then 1 else 0)
  ; threshold = 16
  ; out_msb_first = true
  ; in_msb_first = true
  ; crc_poly = 1
  ; crc_init = 0
  ; crc_in = true
  ; timeout = 500
  ; timeout_vector = (if master then opentherm_late else opentherm_hunt)
  ; clkdiv
  }
;;

(* A frame's TX words: the message type, the data-id, the data-value. *)
let opentherm_words ~msg_type ~id ~value =
  assert (msg_type >= 0 && msg_type < 8 && id >= 0 && id < 256 && value >= 0 && value < 65536);
  [ (msg_type lsl 12) lor id; value ]
;;

(* Apple Desktop Bus (ADB), the keyboard and mouse bus of the Apple IIGS
   and of Macintoshes until USB took its place, from Apple's ADB
   specification (Guide to the Macintosh Family Hardware, chapter on the
   Apple Desktop Bus): one wire, open collector, pulled up, idle high.
   The chip can be both ends of it at once: the host ([adb_host], thread
   0, P0) and a keyboard ([adb_keyboard], threads 1 and 2, P1 and P2). On
   a board P0 and P1 are the same wire, or each goes to a bus of its own.

   Every exchange is the host's. It holds the line low for an attention
   (800 us), lets it go for a sync (65 us), and sends a command byte and a
   stop bit. The byte is an address (bits 7-4), a command (bits 3-2:
   Talk 11, Listen 10; 0001 Flush, 0000 SendReset) and a register (bits
   1-0). Each bit is a cell of 100 us that begins with the line low: a 0
   is 65 us low and 35 high, a 1 35 low and 65 high; the stop bit is a 0.
   Then, after a stop-to-start time (Tlt) of 140 to 260 us, a data packet
   may follow: a start bit (a 1), 2 to 8 bytes, most significant bit
   first, and a stop bit. After a Talk the device addressed sends it, or
   nothing if it has nothing new; after a Listen the host does. The host
   keeps its timing to 3%, a device to 30%.

   A tick is 5 us (CLKDIV 200 at 40 MHz, 50 at 10 MHz, 5 at 1 MHz), and
   every time above is a whole number of ticks: the attention is 160, the
   sync 13, a cell 20, a 1's low 7 and a 0's 13. Both programs send a bit
   the same way: each cell is timed from its first edge, its two halves
   set by the bit in X, and the next bit is taken in its high half, so
   every path through a cell is 20 ticks. Both read a bit the same way:
   from its fall, seen up to a tick late, they look at the line 9 ticks
   later, 45 to 50 us into the cell, when a 1 (35 us low) has ended and a
   0 (65 us) has not.

   Neither takes part in a service request (a device holding the stop bit
   low for 300 us to ask to be polled), and the keyboard keeps the address
   it was built for: it does not answer Talk register 3 or move on Listen
   register 3, so a Macintosh would not find it at start-up as it is.

   The host, [adb_host]. Pins: P0 = the bus, open-drain. Config:
   [adb_host_config]: set_base 0; in_base 0; threshold 8; out and in most
   significant bit first; autopull and autopush; timeout 60 ticks (300 us)
   to [adb_host_tmo].

   Host protocol, every byte in bits 15-8 of its word ([adb_host_words]):
     TX : the command byte; a control byte, 0x80 for a Talk (whose reply
          is read), the Listen data's bit count (8 a byte, 16 to 64) for
          a Listen, 0 otherwise; then a Listen's data bytes. The words are
          taken as the bits go, so the next must be there in time (a byte
          lasts 800 us); a late one stretches a bit.
     RX : after a Talk, the reply's bytes, one a word, and then the end
          word, 0xFFFF less the number of bit cells read after the
          command: 0xFFFF if nothing answered within 300 us of the stop
          bit, 0xFFFD - 8n for a reply of n bytes (its start bit and stop
          bit counted). A reply has ended when the line has been high
          300 us.
   After an exchange with no reply the host leaves the bus idle 300 us
   before the next attention, as it does after a reply. *)
let adb_host =
  {|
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
|}
;;

let adb_host_tmo = Asm.label adb_host "tmo"

(* A tick of 5 us: [clkdiv] is the clock over 200 kHz. *)
let adb_host_config ~clkdiv =
  { Isa.Thread_config.default with
    set_base = 0
  ; in_base = 0
  ; threshold = 8
  ; out_msb_first = true
  ; in_msb_first = true
  ; autopull = true
  ; autopush = true
  ; timeout = 60
  ; timeout_vector = adb_host_tmo
  ; clkdiv
  }
;;

(* The host's TX words for one command: the command byte, the control
   byte and a Listen's data, each in bits 15-8. *)
let adb_host_words ?(data = []) command =
  assert (command >= 0 && command < 256);
  let listen = command land 0x0C = 0x08 in
  let talk = command land 0x0C = 0x0C in
  let n = List.length data in
  assert (if listen then n >= 2 && n <= 8 else n = 0);
  List.map ((command :: (if talk then 0x80 else 8 * n) :: data)) ~f:(fun b ->
    assert (b >= 0 && b < 256);
    b lsl 8)
;;

(* A keyboard on the Apple Desktop Bus ([adb_host] describes the bus),
   [adb_keyboard ~address] (test/adb_keyboard.hex: address 2, a
   keyboard's own). Thread 1 watches the bus, P1, open-drain: a low
   of more than 500 us is an attention, and it then reads the command.
   To Talk register 0 at its address it answers with the two bytes its
   driver gave it, 200 us after the stop bit, or does not answer if it has
   none, as a keyboard with nothing new must not. Listen register 2 at
   its address (the lights: Num Lock in bit 0, Caps Lock in bit 1, Scroll
   Lock in bit 2, 0 for lit) it reads, two bytes, and gives to its driver.
   Anything else it leaves alone.

   A keyboard cannot wait for its driver: it must answer within 260 us or
   not at all. A thread cannot ask whether its TX FIFO holds a word
   without stopping until one comes, so a second thread does that for it:
   thread 2 (the five words at [mbox], the start of the same image) waits
   on its own TX FIFO, and holds P2 high while a reply is waiting. The
   driver gives a reply's two bytes to thread 1 first, then any word to
   thread 2. Thread 1 looks at P2, and if it is high takes the bytes and
   sets P2 low (its out pin), and thread 2 then waits for the next word.

   Config: [adb_keyboard_config]: start [adb_keyboard_start]; set_base 1;
   out_base 2, out_count 1; in_base 1; threshold 16; out and in most
   significant bit first; timeout 100 ticks (500 us) to [adb_keyboard_attn].
   [adb_mailbox_config]: start 0; set_base 2. Pins: P1 open-drain, P2
   push-pull (driven; leave it unconnected, or use it as a light).

   Keyboard protocol ([adb_keyboard_words]):
     TX (thread 1): a reply, its first byte in bits 15-8 and its second
          in bits 7-0. An ADB keyboard's register 0 is two key
          transitions: bit 7 set when the key goes up, the key's code in
          bits 6-0, 0xFF for no second key.
     TX (thread 2): one word, any value, after each reply.
     RX (thread 1): each Listen register 2, its two bytes, the first in
          bits 15-8. *)
let adb_keyboard ~address =
  assert (address >= 0 && address < 16);
  sprintf
    {|
mbox:   set pins, 0             ; thread 2: P2 low, no reply waiting
mb:     pull                    ; a word from the driver: a reply is waiting
        set pins, 1             ; P2 high
        wait 0 pin 2            ; until thread 1 takes the reply
        jmp mb
start:  wait 0 pin 1            ; thread 1: a fall on the bus
        wait 1 pin 1 timeout    ; up again within 500 us: not an attention
        jmp start
attn:   wait 1 pin 1            ; the timeout vector: an attention; now the sync
        mov isr, null
        set y, 7
cb:     wait 0 pin 1            ; each bit of the command
        nop [8]
        in pins, 1              ; 45 to 50 us after its fall: high for a 1
        wait 1 pin 1
        jmp y-- cb
        wait 0 pin 1            ; the stop bit
        wait 1 pin 1            ; 0: its end
        mov x, isr              ; 1: the command
        mov isr, null           ; 2
        set y, %d               ; 3: this keyboard's address
        in y, 4                 ; 4
        set y, 12               ; 5: Talk, register 0
        in y, 4                 ; 6
        mov y, isr              ; 7
        jmp x!=y other          ; 8
        mov x, pins             ; 9: Talk 0: is a reply waiting (P2 high)?
        set y, 4                ; 10
        and x, y                ; 11
        jmp !x start            ; 12: no: no answer
        pull                    ; 13: the reply's two bytes
        mov pins, null          ; 14: P2 low: taken
        set y, 16               ; 15: 16 bits after the start bit
        set x, 1 [15]           ; 16..31: the start bit, a 1
        jmp bit [6]             ; 32..38: it falls 200 us after the stop bit
bit:    set pins, 0 [5]         ; 0..5: every cell begins low
        jmp !x zero             ; 6
        set pins, 1 [5]         ; 7..12: a 1, 35 us low
        jmp more                ; 13
zero:   nop [5]                 ; 7..12
        set pins, 1             ; 13: a 0, 65 us low
more:   jmp !y done             ; 14
        out x, 1 [2]            ; 15..17: the next bit
        jmp y-- bit [1]         ; 18..19
done:   nop [4]                 ; 15..19
        set pins, 0 [12]        ; 0..12: the stop bit, a 0
        set pins, 1             ; 13
        jmp start
other:  xor y, x                ; the command against Talk 0
        set x, 6                ; Listen 2 differs in 0xA against 0xC
        jmp x!=y start          ; anything else is not for this keyboard
        set y, 15               ; 16 bits after the start bit
        wait 0 pin 1            ; the start bit
        wait 1 pin 1
lb:     wait 0 pin 1            ; each bit, as the command's
        nop [8]
        in pins, 1
        wait 1 pin 1
        jmp y-- lb
        push                    ; the two bytes, the first in bits 15-8
        jmp start
|}
    address
;;

let adb_keyboard_start = Asm.label (adb_keyboard ~address:2) "start"
let adb_keyboard_attn = Asm.label (adb_keyboard ~address:2) "attn"

let adb_keyboard_config ~clkdiv =
  { Isa.Thread_config.default with
    start = adb_keyboard_start
  ; set_base = 1
  ; out_base = 2
  ; out_count = 1
  ; in_base = 1
  ; threshold = 16
  ; out_msb_first = true
  ; in_msb_first = true
  ; timeout = 100
  ; timeout_vector = adb_keyboard_attn
  ; clkdiv
  }
;;

let adb_mailbox_config ~clkdiv =
  { Isa.Thread_config.default with set_base = 2; clkdiv }

(* A reply for the keyboard: the word for thread 1, then thread 2's. *)
let adb_keyboard_words first second =
  assert (first >= 0 && first < 256 && second >= 0 && second < 256);
  (first lsl 8) lor second, 0
;;

(* Joybus, the serial bus between a Nintendo 64 or GameCube console and its
   controllers: both ends, one on each of two threads, on one wire. The
   wire is open-drain with a pull-up, and a bit is a cell of 4 us that
   starts with the line pulled low: a 0 is 3 us low then 1 us high, a 1 is
   1 us low then 3 us high, most significant bit first. Every message ends
   with a stop bit: the console's is 1 us low, the controller's 2 us. The
   console sends a command (0x00 identify, 0x01 the N64's buttons, 0x40
   0x03 0x00 the GameCube's poll, 0x41 the GameCube's origin, 0xFF reset)
   and the controller answers within a few microseconds; nothing else ever
   drives the line. A tick is 0.25 us: CLKDIV 10 at 40 MHz, 2 at 8 MHz.

   [joybus_console] (thread 0, P0) sends any command of 1 to 4 bytes and
   reads an answer of 1 to 16 bytes. It reads each bit 1.75 us after it
   sees the line fall, and gives up when the line does not fall within 50 us (its
   [timeout]): before the answer, or in the middle of it.

   [joybus_controller] (thread 1, P1) is a wired GameCube controller. It
   reads a command's first byte 2 us into each bit, which takes a console's
   4 us bits and a GameCube's 5 us ones alike, and answers as a controller
   does, knowing each command's length: 0x00 (identify) and 0xFF (reset)
   with its identity, 0x09 0x00 0x03 (a standard wired controller), made on
   the chip; 0x41 (origin) with the 8 bytes of the next state the host gave
   it and two bytes of 0; and 0x40 (poll), after counting the edges of its
   two more bytes and the stop bit, with the 8 bytes of the next state
   (buttons, the two sticks, the two triggers). It does not answer anything
   else, and waits for the line to be quiet. Each answer starts 22 ticks
   (5.5 us) after it sees the fall of the console's stop bit, whatever the
   command: about 5 us after the stop bit ends. X holds 0x40, built in the ISR,
   to tell the commands apart: the exclusive or with it is 0 for a poll,
   and 1 for origin; the byte inverted and shifted up a byte is 0 only for
   0xFF. The first word of the next state is pulled while the line is idle,
   so a controller the host has not given a state is deaf, never late; an
   identity answer puts that word aside in X and gives it back. The
   identity is sent from page 1. Any wait that lasts 6 us ([timeout]) ends
   at [idle].

   Every bit is timed from its falling edge, each path the same length;
   the thread lets the line go at the end of each message and waits a
   microsecond before it listens, for the synchroniser to see it high.

   Pins: P0 = the console's end, P1 = the controller's, both open-drain;
   on a board they are wired together to the one line, with a pull-up
   (1 kohm to 3.3 V on a GameCube). Config: [joybus_console_config] and
   [joybus_controller_config].

   Host protocol, console (thread 0):
     TX : a header, then the command, two bytes a word, first byte in
          bits 15-8 ([joybus_console_words]). The header is the command's
          bits less one in bits 15-11, the answer's bits less one in bits
          10-4, and in bits 3-0 the zeros that fill the answer's last word.
     RX : the answer in whole words, two bytes a word, first byte in bits
          15-8, then a status word: 0 if every bit came, 1 if the
          controller stopped (or never began), with 0 for every bit after
          the last one read. Answers over 8 bytes need the host to read
          while they arrive: the RX FIFO holds four words.
   Host protocol, controller (thread 1):
     TX : each state as four words, two bytes a word
          ([joybus_controller_words]). A state is taken by one poll or
          origin command, so the host keeps the next one queued; the first
          word is taken when the last answer is done, the rest during the
          answer that sends them. *)
let joybus_console =
  {|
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
|}
;;

let joybus_controller =
  {|
idle:   jmp !osre ready         ; the next state's first word is here,
        pull                    ; or wait for the host to give one
ready:  set x, 2
        mov isr, x
        in null, 5
        mov x, isr              ; X: 0x40, to tell the commands apart
        mov isr, null
        set y, 7                ; the command's first eight bits
        wait 0 pin 1            ; 0: a command begins
        nop                     ; 1
cbit:   nop [4]                 ; 2..6
        in pins, 1              ; 7: low for a 0, high for a 1
        wait 1 pin 1 timeout
        wait 0 pin 1 timeout    ; 0: the next bit begins, or the stop bit
        jmp y-- cbit            ; 1
        mov y, isr              ; 2: the command's first byte
        jmp !y idn              ; 3: 0x00, identify
        xor y, x                ; 4
        jmp !y poll             ; 5: 0x40, poll
        jmp y-- k1              ; 6: Y is not 0: one less
k1:     jmp !y orig             ; 7: 0x41, origin
        mov y, isr              ; 8
        not y                   ; 9
        mov isr, y              ; 10
        in null, 8              ; 11: the byte inverted, shifted up: 0 for 0xFF
        mov y, isr              ; 12
        jmp !y rst              ; 13: 0xFF, reset
skip:   wait 1 pin 1 timeout    ; anything else: to [idle] once the line is quiet
        wait 0 pin 1 timeout
        jmp skip
idn:    set page, 1 [9]         ; 4..13
rst:    set page, 1             ; 14
        jmp ident               ; 15
        .page 0
orig:   mov isr, null           ; 8: the ISR not full: 16 zero bits follow the state
        jmp state               ; 9
poll:   set y, 15               ; 6: the rest of its 16 bits, then the stop bit
pch:    wait 1 pin 1 timeout
        wait 0 pin 1 timeout    ; 0: a bit begins, the last the stop bit
        jmp y-- pch             ; 1
        in null, 16 [7]         ; 2..9: the ISR full: nothing follows the state
state:  set x, 3                ; 10: three more words from the host
        set y, 15               ; 11
        nop [9]                 ; 12..21
sbit:   set pins, 0 [3]         ; 22, then 0..3: a bit begins: low for 1 us
        out pins, 1             ; 4: a 1 lets the line go, a 0 holds it
        jmp y-- smid            ; 5
        jmp x-- sword           ; 6: the word is sent: another from the host?
        jmp !isrf szero         ; 7: or the zeros of an origin answer?
        nop [3]                 ; 8..11
        set pins, 1 [3]         ; 12..15
stop:   set pins, 0 [7]         ; 0..7: the stop bit, 2 us low
        set pins, 1 [3]         ; let go, and wait to see the line high
        jmp idle
sword:  pull [2]                ; 7..9: the next word
        set y, 15               ; 10
        jmp shigh               ; 11
szero:  mov osr, null           ; 8: 16 zero bits,
        in null, 16             ; 9: then nothing more
        set y, 15               ; 10
        set x, 0                ; 11
shigh:  set pins, 1 [2]         ; 12..14
        jmp sbit                ; 15
smid:   nop [4]                 ; 6..10
        jmp shigh               ; 11
        .align
ident:  mov x, osr              ; 16: the host's word, put aside
        set y, 9
        mov osr, y
        out null, 8             ; 0x0900: the identity's first two bytes
        mov isr, null           ; the ISR not full: the third byte to follow
        set y, 15               ; 21
ibit:   set pins, 0 [3]         ; 22, then 0..3: a bit begins: low for 1 us
        out pins, 1             ; 4: a 1 lets the line go, a 0 holds it
        jmp y-- imid            ; 5
        jmp !isrf iword         ; 6: the third byte still to send?
        mov osr, x [4]          ; 7..11: the host's word back
        set pins, 1 [1]         ; 12..13
        set page, 0             ; 14
        jmp stop                ; 15
        .page 1
imid:   nop [4]                 ; 6..10
        jmp ihigh               ; 11
iword:  set y, 3                ; 7
        mov osr, y
        out null, 8             ; 9: 0x0300: the third byte
        in null, 16             ; 10: the ISR full: nothing after it
        set y, 7                ; 11
ihigh:  set pins, 1 [2]         ; 12..14
        jmp ibit                ; 15
|}
;;

(* Where each thread goes when its wait times out; the host needs both, and
   sim/test_joybus.ml checks them against the programs' labels. *)
let joybus_console_fail = 25
let joybus_controller_idle = 0

let joybus_console_config ~clkdiv =
  { Isa.Thread_config.default with
    set_base = 0
  ; set_count = 1
  ; out_base = 0
  ; out_count = 1
  ; in_base = 0
  ; threshold = 16
  ; out_msb_first = true
  ; in_msb_first = true
  ; autopush = true
  ; timeout = 200
  ; timeout_vector = joybus_console_fail
  ; clkdiv
  }
;;

let joybus_controller_config ~clkdiv =
  { Isa.Thread_config.default with
    set_base = 1
  ; set_count = 1
  ; out_base = 1
  ; out_count = 1
  ; in_base = 1
  ; threshold = 16
  ; out_msb_first = true
  ; in_msb_first = true
  ; timeout = 24
  ; timeout_vector = joybus_controller_idle
  ; clkdiv
  }
;;

(* Bytes two to a word, the first in bits 15-8. *)
let joybus_pack bytes =
  List.map (List.chunks_of bytes ~length:2) ~f:(function
    | [ a; b ] -> (a lsl 8) lor b
    | [ a ] -> a lsl 8
    | _ -> assert false)
;;

(* The console's TX words for [command] (1 to 4 bytes) with an answer of
   [answer] bytes (1 to 16). *)
let joybus_console_words ~command ~answer =
  let c = 8 * List.length command
  and a = 8 * answer in
  assert (c >= 8 && c <= 32 && a >= 8 && a <= 128);
  List.iter command ~f:(fun b -> assert (b >= 0 && b < 256));
  (((c - 1) lsl 11) lor ((a - 1) lsl 4) lor ((16 - (a % 16)) % 16)) :: joybus_pack command
;;

(* The answer's bytes from the console's RX words, and whether every bit
   came. *)
let joybus_console_answer ~answer words =
  let n = (answer + 1) / 2 in
  let data = List.take words n in
  let bytes = List.concat_map data ~f:(fun w -> [ w lsr 8; w land 0xFF ]) in
  List.take bytes answer, [%equal: int option] (List.nth words n) (Some 0)
;;

(* A state's four TX words for the controller: buttons (two bytes), the
   main stick's X and Y, the C stick's X and Y, the left and right
   triggers. *)
let joybus_controller_words state =
  assert (List.length state = 8);
  List.iter state ~f:(fun b -> assert (b >= 0 && b < 256));
  joybus_pack state
;;

(* IEBus (NEC's Inter Equipment Bus, the car audio bus between many head
   units, changers and amplifiers; Toyota's AVC-LAN is built on it), mode
   2: the master's side, on
   thread 0, beside [iebus_slave] on thread 1, so the chip can be both
   ends of one bus. The bus is differential; its logic level has one
   dominant state that wins over the other, so it is a wired AND here, low
   for dominant, and a released line is a logical 1.

   Every bit starts with the line driven: a 1 is 20 us driven, then
   released; a 0 is 32 us driven; a bit is 39 us (about 26 kbit/s). A
   frame starts with a start bit, the line driven for 170 us and released
   for 20, then the broadcast bit (0 for a broadcast), the master address
   (12 bits and a parity bit), the slave address (12 bits, parity, ACK),
   the control field (4 bits, parity, ACK), the message length (8 bits,
   parity, ACK) and that many data bytes (8 bits, parity, ACK each), all
   most significant bit first. Parity is even: the parity bit makes the
   field's 1s an even number. In an ACK bit the master sends a 1 and the
   slave, if it accepts the field, holds the line for a 0.

   The host gives the fields; the firmware makes the start bit, every bit's
   timing, each parity bit on the CRC register (polynomial 1, so its bit 0
   is the parity of the bits sent since it was last started), and reads
   every ACK. The OSR holds the field. X is 0 while the master address
   goes out (it has no ACK bit), then counts the fields that have gone
   through, down from 0xFFFF. The ISR's count says whether the frame is a
   broadcast: empty for one, full otherwise; in a broadcast no one
   acknowledges, and the ACK bits are not looked at. An ACK is read with
   [wait 0 pin 0 timeout] at 28 us into its bit: with a timeout of 0, a
   line that is not held goes straight to [done], and the frame stops
   there, as an IEBus master stops at a NAK (a real controller may then
   repeat the frame; here that is the host's choice). The host gets one
   word per frame and the master leaves whatever the host gave for the
   rest of a frame cut short: it takes words until the next frame's first.

   It writes: it sends the data bytes whatever the control field says, so
   the host gives a write's control code (0xA, 0xB, 0xE or 0xF); in an
   IEBus read the slave would send them, which is not done here. It does
   not listen before it sends, so it neither waits for a quiet bus nor
   takes part in IEBus's arbitration: it is the only master here. After
   each frame the line is quiet for 100 us before the host is given the
   frame's word, so a host that waits for that word before the next frame
   keeps the frames apart. After
   each frame the line is quiet for 100 us or more.

   Pins: P0 = the bus, open-drain (on a board, through an IEBus driver and
   receiver). Config: [iebus_master_config]: out_base 0, set_base 0,
   set_count 1; threshold 16; out most significant bit first; crc_poly 1,
   crc_init 0; timeout_vector [iebus_master_done], timeout 0; a tick of
   1 us (CLKDIV 40 at 40 MHz, 10 at 10 MHz, 1 at 1 MHz).

   Host protocol on the TX FIFO ([iebus_master_words]):
     a frame's first word: bits 15 and 14 set, bit 12 the broadcast bit
       (1 for a frame to one unit), bits 11-0 the master address;
     then a word per field: its length less one in bits 15-12 (11 for the
       slave address, 3 for the control field, 7 for the length and each
       data byte), its bits from bit 11 down, and in the bit after them a
       1 on the frame's last field. A field's word is taken in its first
       bit, so the host has the field before's time to give it.
   RX: one word per frame: the number of fields that went through, from
   the slave address on: 3 more than the message length if the slave
   acknowledged every field (and for any broadcast); fewer if it did not,
   the field it did not acknowledge being the next. *)
let iebus_master =
  {|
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
|}
;;

let iebus_master_done = Asm.label iebus_master "done"

let iebus_master_config ~clkdiv =
  { Isa.Thread_config.default with
    out_base = 0
  ; set_base = 0
  ; set_count = 1
  ; threshold = 16
  ; out_msb_first = true
  ; crc_poly = 1
  ; crc_init = 0
  ; timeout_vector = iebus_master_done
  ; timeout = 0
  ; clkdiv
  }
;;

(* A frame's TX words for [iebus_master]: the master address and the
   broadcast bit, then the slave address, the control field, the message
   length and the data, each with its length less one in bits 15-12 and
   its bits from bit 11 down; the last data byte marked. *)
let iebus_master_words ?(broadcast = false) ~master ~slave ~control data =
  let n = List.length data in
  assert (master >= 0 && master < 0x1000 && slave >= 0 && slave < 0x1000);
  assert (control >= 0 && control < 16 && n >= 1 && n <= 128);
  let field bits v ~last = ((bits - 1) lsl 12) lor (v lsl (12 - bits)) lor if last then 1 lsl (11 - bits) else 0 in
  [ 0xC000 lor ((if broadcast then 0 else 1) lsl 12) lor master
  ; field 12 slave ~last:false
  ; field 4 control ~last:false
  ; field 8 n ~last:false
  ]
  @ List.mapi data ~f:(fun i b ->
    assert (b >= 0 && b < 256);
    field 8 b ~last:(i = n - 1))
;;

(* IEBus mode 2, a slave unit's side, on thread 1 beside [iebus_master]
   (see there for the bus and its bits), on a pin of its own wired to the
   same bus. It answers to one slave address, the host's, in frames to one
   unit (a broadcast it leaves alone). It reads every bit 27 us after the
   edge that starts it, as an IEBus receiver does; a line driven for more
   than 100 us is a start bit, wherever it comes, and the [wait 1 pin 1
   timeout] that finds one goes to [sstart]. It checks each field's even
   parity on the CRC register, which follows the bits IN takes, and its
   ACK holds the line from just after the master's edge to 32 us: for the
   slave address if the frame is to this unit and the master address and
   slave address have the right parity, and for the control field, the
   message length and each data byte if their parity is right. Without an
   ACK the master stops, and the slave goes back to waiting for a start
   bit; otherwise it takes data bytes until the next start bit.

   The times in the comments, e+n, are n us after the edge that starts
   the bit, as at 1 MHz, where the input synchroniser shows an edge 2 us
   late; at 10 or 40 MHz it is less than a tick late.

   X holds the unit's address. The ISR takes the bits; it is full at 12,
   and a shorter field is padded with zeros to that. The OSR is where a
   field waits for its ACK, and while the slave address is read it holds
   the master address; while the master address is read it is empty.

   Pins: P1 = the bus, open-drain, read on P1. Config:
   [iebus_slave_config]: set_base 1, set_count 1, in_base 1; threshold 12;
   in most significant bit first; crc_poly 1, crc_init 0, crc_in;
   timeout_vector [iebus_slave_start], timeout 100; CLKDIV as thread 0's.

   Host protocol: TX: the unit's address, once. RX, for each frame it
   acknowledges, a word for each field it acknowledged: 0x1000 with the
   master address in bits 11-0, then the control field, the message length
   and each data byte. A frame stopped at a NAK gives fewer. The host
   driver records them in the packet buffer, so that the host can read
   them later. *)
let iebus_slave =
  {|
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
|}
;;

let iebus_slave_start = Asm.label iebus_slave "sstart"

let iebus_slave_config ~clkdiv =
  { Isa.Thread_config.default with
    set_base = 1
  ; set_count = 1
  ; in_base = 1
  ; threshold = 12
  ; in_msb_first = true
  ; crc_poly = 1
  ; crc_init = 0
  ; crc_in = true
  ; timeout_vector = iebus_slave_start
  ; timeout = 100
  ; clkdiv
  }
;;

(* RailCom (RCN-217), DCC's way back: after every packet the command
   station cuts the power for about 450 us (the cutout) and the decoders
   in the locomotives answer in it, as bytes at 250 kbit/s that detectors
   on the track pick up. The four threads are the whole system: thread 0
   a command station that makes the cutout, threads 1 and 2 a locomotive
   decoder that answers in it, thread 3 a detector. On a layout they are
   three devices; here each thread uses only its own pins, so any of them
   can be used alone.

   Times are from the end bit's last edge (time 0). The station drives
   the track on to 26..32 us (TCS), then both rails low, not driven, to
   454..488 us (TCE), then the next preamble. In the cutout, channel 1,
   80 to 177 us, holds two bytes and channel 2, 193 to 454 us, up to six.
   Each byte is a start bit (0), eight bits least significant first and
   a stop bit (1), on a line idle at 1, and is one of the 4-of-8 codes of
   table 2: 64 for six bits each, ACK (0x0F, 0xF0) and NAK (0x3C). A 12-bit
   datagram is two of them: a 4-bit ID and 8 bits of data.

   A locomotive decoder answers after every good packet to any locomotive
   (a short address, 1 to 127, or a long one, first byte 0xC0 to 0xE7),
   in channel 1, with its own address: ADR1 (ID 1) and ADR2 (ID 2) by
   turns (table 11), so that a detector learns which locomotive is on its
   section. After a good packet to its own address it answers in channel
   2 too, with what its host gives (a POM read, say) or else an ACK. After
   anything else (the idle packet, the broadcast address, an accessory, a
   bad checksum, fewer than three bytes) it says nothing.

   [railcom_station] (thread 0) is [dcc] with the cutout: after each
   packet's end bit it holds P on to 29 us, drives both rails low to 471
   us, then sends 14 preamble ones (RCN-217 2.4 asks for 12 after a
   cutout); 17 before the first packet. Its pins, config and host protocol
   are [dcc]'s.

   [railcom_decoder] (thread 1) reads the track as a decoder does: each
   bit from P's rise, a 1 if P falls within 78 us (the wait's timeout),
   else a 0. It needs ten preamble ones, then takes the bytes into the ISR
   (8-bit threshold, most significant first) and their exclusive or into
   the CRC register (polynomial 0x80 and CRC_IN: an 8-bit rotation, 0 at
   the end of a good packet). Its state is the page: page 0 the preamble,
   page 3 the first byte (and a long address's second), page 1 a packet to
   another locomotive, page 2 one to its own address. Page 3 sorts the
   first byte by its bits, as RCN-211 table 1 does, and compares the
   address with Y, which holds the decoder's own. The OSR counts the
   bytes still needed for a whole packet. Every page has its timeout
   vector's jump at the same place, so one vector serves all four. At
   the end bit of a good packet it raises P3 (another locomotive's) or P3
   and P4 (its own) at time 0, until the next bit.

   [railcom_sender] (thread 2) answers on the RailCom line, P2: at P3's
   rise it waits to 84 us and sends channel 1's datagram, then swaps it
   for the other; if P4 is up, it waits to 198 us and sends channel 2:
   three words from its TX FIFO if the host has given an answer, an ACK
   if not. Every bit is 4 ticks of 1 us. The 4-of-8 coding is the host's:
   with no table lookup the chip would need a tree of compares for 64
   codes, more words than the thread has.

   [railcom_detector] (thread 3) finds the cutout as P falling with N
   low, then reads the RailCom line as a UART, each bit at its middle, in
   ticks of 0.25 us: two bytes in channel 1, while up to 90 us of waiting
   last (from TCS, so to about 119 us when nothing comes), then six in
   channel 2, while up to 320 us of waiting last. A byte not sent is 0.
   It pushes four words a cutout: channel 1's two bytes, channel 2's six,
   two to a word, the first in the low byte. The codes stay as they are;
   the host decodes them.

   Pins: P0 = P, P1 = N (the station drives them; the decoder and the
   detector read them, through a track interface such as an
   optocoupler); P2 = the RailCom line, idle high (the sender drives it,
   to a current source onto the track; the detector reads it, from a
   RailCom detector's comparator); P3, P4 = the decoder's signals to the
   sender. Configs: [railcom_station_config] ([dcc_config]),
   [railcom_decoder_config] (set_base 3, set_count 2; CRC as above;
   timeout 77 to [railcom_decoder_vector]), [railcom_sender_config]
   (out_base 2, set_base 2, threshold 16, autopull; timeout 0 to
   [railcom_sender_idle]: no answer wanted, back to idle),
   [railcom_detector_config] (in_base 2, threshold 16, autopush; timeout
   38 to [railcom_detector_vector]). Ticks: 1 us for the station, the
   decoder and the sender (CLKDIV 40 at 40 MHz), 0.25 us for the detector
   (CLKDIV 10).

   Host protocol. Thread 0: [dcc_words]. Thread 1: one word, the decoder's
   address as a packet starts with it ([railcom_decoder_word]: the short
   address, or 0xC0 or its high bits in bits 15-8 and its low byte).
   Thread 2: first channel 1's two datagrams, ADR1 and ADR2
   ([railcom_sender_words]); then each answer in channel 2 as three words,
   six codes filled up with ACK, as RCN-217 section 3 allows
   ([railcom_answer_words], [railcom_datagram12]). An answer goes with the
   next packet to the decoder's own address. Thread 3: four words after
   every cutout, which the host takes before the next (cutouts are 5 ms
   apart at least).

   Limits: the decoder answers but does not hand the packets to its host
   (a decoder that acts on them would need a fifth thread); the
   detector's channel windows count only its waiting, not the bytes it
   reads, and it waits for each stop bit without a timeout, so a line
   held low stops it until the line rises. *)
let railcom_station =
  {|
start:  set y, 16               ; 17 ones before the first packet
        jmp pre
bdone:  jmp !isrf bdd           ; -8: a byte has gone; was it the checksum?
        set y, 13 [3]           ; -7..-4: yes: after the cutout, 14 preamble ones
        set page, 1 [1]         ; -3..-2
        jmp endb                ; -1: the end bit, then the cutout
.page 0
bdd:    mov x, isr              ; -7: bit 0 is set once the last byte is in
        set y, 1                ; -6
        and x, y                ; -5
        jmp !x bdm [2]          ; -4..-2
        jmp sbc                 ; -1: a start bit, then the checksum
bdm:    jmp sbd                 ; -1: a start bit, then the next byte
pre:    set pins, 1 [14]        ; a 1 of the preamble: 0..14
        set x, 6                ; 15
p1:     jmp x-- p1 [5]          ; 16..57
        set pins, 2 [14]        ; s0..14
        set x, 5                ; s15
p2:     jmp x-- p2 [5]          ; s16..51
        jmp y-- prg [4]         ; s52..56
        jmp sbd                 ; s57: the first byte's start bit
prg:    jmp pre                 ; s57
sbc:    set pins, 1             ; the start bit before the checksum: 0
        mov osr, isr            ; 1: the checksum, in the high byte
        mov isr, null           ; 2
        in null, 16             ; 3: a full ISR marks the checksum byte
        set y, 7                ; 4: eight bits
        set x, 30               ; 5
c1:     jmp x-- c1 [2]          ; 6..98
        jmp sb2                 ; 99
sbd:    set pins, 1             ; the start bit before a byte: 0
        pull                    ; 1: the byte in bits 15-8, bit 0 set if it is the last
        mov x, osr              ; 2
        mov y, isr              ; 3
        xor y, x                ; 4: the checksum, in the high byte
        mov isr, y              ; 5
        set y, 7                ; 6: eight bits
        set x, 22               ; 7
d1:     jmp x-- d1 [3]          ; 8..99
sb2:    set pins, 2 [14]        ; s0..14
        set x, 26               ; s15
d2:     jmp x-- d2 [2]          ; s16..96
        jmp nxt                 ; s97
nxt:    out x, 1                ; -2: the next bit, most significant first
        jmp !x zero             ; -1
one:    set pins, 1 [14]        ; 0..14
        set x, 6                ; 15
o1:     jmp x-- o1 [5]          ; 16..57
        set pins, 2 [14]        ; s0..14
        set x, 4                ; s15
o2:     jmp x-- o2 [5]          ; s16..45
        jmp y-- ogo [2]         ; s46..48
        jmp bdone               ; s49: bdone at s50
ogo:    nop [5]                 ; s49..54
        jmp nxt                 ; s55
zero:   set pins, 1 [14]        ; 0..14
        set x, 13               ; 15
z1:     jmp x-- z1 [5]          ; 16..99
        set pins, 2 [14]        ; s0..14
        set x, 11               ; s15
z2:     jmp x-- z2 [5]          ; s16..87
        jmp y-- zgo [2]         ; s88..90
        jmp bdone               ; s91: bdone at s92
zgo:    nop [5]                 ; s91..96
        jmp nxt                 ; s97
.align
endb:   set pins, 1 [14]        ; the packet end bit: 0..14
        set x, 6                ; 15
e1:     jmp x-- e1 [5]          ; 16..57
        set pins, 2 [14]        ; s0..14
        set x, 6                ; s15
e2:     jmp x-- e2 [5]          ; s16..57
        set pins, 1 [15]        ; 0..15: the end bit's last edge, time 0
        nop [12]                ; 16..28
        set pins, 0 [15]        ; 29..44: the cutout, both rails low
        set x, 25               ; 45
cut:    jmp x-- cut [15]        ; 46..461
        set page, 0 [7]         ; 462..469
        jmp pre                 ; 470: the preamble again at 471
|}
;;

let railcom_station_config = dcc_config

let railcom_decoder =
  {|
bit:    wait 1 pin 0            ; a bit begins: P rises
        set pins, 0             ; the signal to the sender ends (page 0)
half:   wait 0 pin 0 timeout    ; P falls within 79 us: a 1; later: a 0
        jmp one
vec:    jmp zero                ; the timeout vector: this page's 0
zero:   wait 0 pin 0            ; the 0's middle
        jmp !x go               ; a 0 after ten ones: the packet's first start bit
        set x, 10
        jmp bit
one:    jmp !x bit              ; the preamble: ten ones or more
        jmp x-- bit
go:     mov crc, null           ; the exclusive or of the bytes, from 0
        mov isr, null
        mov osr, null           ; the first byte to come
        set page, 3
        jmp bit3
.page 0
start:  pull                    ; the address
        mov y, osr
        set x, 10
        jmp bit
.align
bit1:   wait 1 pin 0
        set pins, 0
half1:  wait 0 pin 0 timeout
        jmp one1
vec1:   jmp zero1
zero1:  wait 0 pin 0
        jmp !isrf d01
        mov isr, isr            ; a start bit: another byte
        jmp !osre n1            ; counted in the OSR, a quarter each
        jmp bit1
n1:     out null, 4
        jmp bit1
d01:    in null, 1
        jmp bit1
one1:   jmp !isrf d11           ; a data bit
        jmp !osre drop1         ; the end bit: too few bytes?
        mov x, crc              ; was the packet whole?
        jmp !x good1
        jmp drop1
d11:    set x, 1
        in x, 1
        jmp bit1
good1:  wait 1 pin 0            ; the end bit's last edge: time 0
        set pins, 1             ; channel 1
        set x, 10
        set page, 0
        jmp half
drop1:  set x, 10
        set page, 0
        jmp bit
.align
bit2:   wait 1 pin 0
        set pins, 0
half2:  wait 0 pin 0 timeout
        jmp one2
vec2:   jmp zero2
zero2:  wait 0 pin 0
        jmp !isrf d02
        mov isr, isr
        jmp !osre n2
        jmp bit2
n2:     out null, 4
        jmp bit2
d02:    in null, 1
        jmp bit2
one2:   jmp !isrf d12
        jmp !osre drop2
        mov x, crc
        jmp !x good2
        jmp drop2
d12:    set x, 1
        in x, 1
        jmp bit2
good2:  wait 1 pin 0
        set pins, 3             ; channels 1 and 2
        set x, 10
        set page, 0
        jmp half
drop2:  set x, 10
        set page, 0
        jmp bit
.align
bit3:   wait 1 pin 0
        set pins, 0
half3:  wait 0 pin 0 timeout
        jmp one3
vec3:   jmp zero3
zero3:  wait 0 pin 0
        jmp !isrf d03
        mov isr, isr            ; keep the first byte, for a long address
        jmp bit3
d03:    in null, 1
        jmp !isrf bit3
        jmp byte3
one3:   jmp !isrf d13
        jmp drop3               ; the end bit after one or two bytes: too short
d13:    set x, 1
        in x, 1
        jmp !isrf bit3
byte3:  mov x, osr
        jmp !x first
        out null, 4             ; a long address: one more byte at least
        mov x, isr              ; its two bytes
        jmp x!=y other
        jmp mine
first:  mov osr, isr
        out null, 7
        out x, 1                ; bit 7
        jmp !x short
        mov osr, isr
        out null, 6
        out x, 1                ; bit 6
        jmp !x drop3            ; 10xxxxxx: an accessory decoder's
        mov osr, isr
        out null, 3
        out x, 3                ; bits 5-3
        mov osr, x
        out x, 2                ; bits 4-3
        jmp !x long             ; 0xC0-0xC7, 0xE0-0xE7
        out x, 1                ; bit 5
        jmp !x long             ; 0xC8-0xDF
        jmp drop3               ; 0xE8-0xFF: reserved, and the idle packet
long:   set x, 1
        mov osr, x              ; the second byte to come
        jmp bit3
short:  mov osr, null            ; a short address: two more bytes at least
        mov x, isr
        jmp !x drop3            ; the broadcast address
        jmp x!=y other
mine:   set page, 2
        jmp bit2
other:  set page, 1
        jmp bit1
drop3:  set x, 10
        set page, 0
        jmp bit
|}
;;

let railcom_sender =
  {|
start:  set pins, 1             ; the line idle
        pull                    ; channel 1's datagrams, coded
        mov y, osr
        pull
        mov isr, osr
        mov osr, null
idle:   wait 0 pin 3
        wait 1 pin 3            ; a packet to a locomotive has ended
        set x, 18 [2]
dly:    jmp x-- dly [3]
        mov osr, y              ; channel 1: this time's datagram
        set pins, 0 [2]         ; a start bit
        set x, 6
a1:     out pins, 1 [2]
        jmp x-- a1
        out pins, 1 [3]
        set pins, 1 [3]         ; the stop bit
        set pins, 0 [2]
        set x, 6
a2:     out pins, 1 [2]
        jmp x-- a2
        mov pins, osr [3]       ; the 16th bit, not emptying the OSR
        set pins, 1             ; the stop bit
        mov x, isr              ; the other datagram next time
        mov isr, y
        mov y, x
        wait 1 pin 4 timeout    ; addressed to this decoder? if not, idle
        set x, 5 [3]
dly2:   jmp x-- dly2 [3]
        mov osr, null
        out null, 16            ; the OSR empty: autopull takes an answer if there is one
        jmp !osre ans
        set x, 15               ; none: an ACK
        mov osr, x
        set pins, 0 [2]
        set x, 6
k1:     out pins, 1 [2]
        jmp x-- k1
        out pins, 1 [3]
        set pins, 1
        jmp idle
ans:    set page, 1
        jmp w1
.align
w1:     set pins, 0 [2]
        set x, 6
b1:     out pins, 1 [2]
        jmp x-- b1
        out pins, 1 [3]
        set pins, 1 [3]
        set pins, 0 [2]
        set x, 6
b2:     out pins, 1 [2]
        jmp x-- b2
        out pins, 1 [3]         ; the 16th bit: the OSR refills
        set pins, 1 [2]
        jmp !osre w2
        jmp done
w2:     set pins, 0 [2]
        set x, 6
b3:     out pins, 1 [2]
        jmp x-- b3
        out pins, 1 [3]
        set pins, 1 [3]
        set pins, 0 [2]
        set x, 6
b4:     out pins, 1 [2]
        jmp x-- b4
        out pins, 1 [3]
        set pins, 1 [2]
        jmp !osre w3
        jmp done
w3:     set pins, 0 [2]
        set x, 6
b5:     out pins, 1 [2]
        jmp x-- b5
        out pins, 1 [3]
        set pins, 1 [3]
        set pins, 0 [2]
        set x, 6
b6:     out pins, 1 [2]
        jmp x-- b6
        mov pins, osr [3]       ; the last bit, not emptying the OSR
        set pins, 1
done:   set page, 0
        jmp idle
|}
;;

let railcom_detector =
  {|
hunt:   wait 1 pin 0
        wait 0 pin 0            ; P falls: the middle of a bit, or the cutout
        mov x, pins
        set y, 2
        and x, y
        jmp !x cut              ; N low too: the cutout
        jmp hunt
cut:    set x, 8                ; channel 1: 9 tries of 10 us
        set y, 1                ; two bytes
        set page, 1
        jmp poll
.align
poll:   wait 0 pin 2 timeout    ; a start bit
        mov osr, null [15]      ; d+1..16: eight bits to count
        nop [6]                 ; d+17..23
bit:    in pins, 1 [13]         ; d+24: the middle of each bit
        out null, 2
        jmp !osre bit
        wait 1 pin 2            ; the stop bit
        jmp y-- poll
        jmp next
vec:    jmp x-- poll            ; the timeout vector: the channel's time goes on
over:   in null, 8              ; its time is over: the bytes not sent are 0
        jmp y-- over
next:   set x, 31               ; channel 2: 32 tries
        set y, 5                ; six bytes
        set page, 2
        jmp poll2
.align
poll2:  wait 0 pin 2 timeout
        mov osr, null [15]
        nop [6]
bit2:   in pins, 1 [13]
        out null, 2
        jmp !osre bit2
        wait 1 pin 2
        jmp y-- poll2
        jmp next2
vec2:   jmp x-- poll2
over2:  in null, 8
        jmp y-- over2
next2:  set page, 0
        jmp hunt
|}
;;

let railcom_decoder_vector = Asm.label railcom_decoder "vec"
let railcom_decoder_start = Asm.label railcom_decoder "start"
let railcom_sender_idle = Asm.label railcom_sender "idle"
let railcom_detector_vector = Asm.label railcom_detector "vec"

let railcom_decoder_config ~clkdiv =
  { Isa.Thread_config.default with
    start = railcom_decoder_start
  ; set_base = 3
  ; set_count = 2
  ; threshold = 8
  ; in_msb_first = true
  ; crc_poly = 0x80
  ; crc_init = 0
  ; crc_in = true
  ; timeout = 77
  ; timeout_vector = railcom_decoder_vector
  ; clkdiv
  }
;;

let railcom_sender_config ~clkdiv =
  { Isa.Thread_config.default with
    out_base = 2
  ; out_count = 1
  ; set_base = 2
  ; set_count = 1
  ; threshold = 16
  ; autopull = true
  ; timeout = 0
  ; timeout_vector = railcom_sender_idle
  ; clkdiv
  }
;;

let railcom_detector_config ~clkdiv =
  { Isa.Thread_config.default with
    in_base = 2
  ; threshold = 16
  ; autopush = true
  ; timeout = 38
  ; timeout_vector = railcom_detector_vector
  ; clkdiv
  }
;;

(* RCN-217 table 2: the 4-of-8 code of each 6-bit value, and the ACK and
   NAK codes. *)
let railcom_code =
  [| 0xAC; 0xAA; 0xA9; 0xA5; 0xA3; 0xA6; 0x9C; 0x9A; 0x99; 0x95; 0x93; 0x96; 0x8E; 0x8D; 0x8B; 0xB1
   ; 0xB2; 0xB4; 0xB8; 0x74; 0x72; 0x6C; 0x6A; 0x69; 0x65; 0x63; 0x66; 0x5C; 0x5A; 0x59; 0x55; 0x53
   ; 0x56; 0x4E; 0x4D; 0x4B; 0x47; 0x71; 0xE8; 0xE4; 0xE2; 0xD1; 0xC9; 0xC5; 0xD8; 0xD4; 0xD2; 0xCA
   ; 0xC6; 0xCC; 0x78; 0x17; 0x1B; 0x1D; 0x1E; 0x2E; 0x36; 0x3A; 0x27; 0x2B; 0x2D; 0x35; 0x39; 0x33
  |]
;;

let railcom_ack = 0x0F
let railcom_nak = 0x3C

(* A 12-bit datagram, coded: the identifier and 8 bits of data. *)
let railcom_datagram12 ~id data =
  assert (id >= 0 && id < 16 && data >= 0 && data < 256);
  [ railcom_code.((id lsl 2) lor (data lsr 6)); railcom_code.(data land 0x3F) ]
;;

(* Coded bytes two to a word, the first in the low byte. *)
let railcom_pack bytes =
  let rec go = function
    | [] -> []
    | [ a ] -> [ a ]
    | a :: b :: rest -> (a lor (b lsl 8)) :: go rest
  in
  go bytes
;;

(* The sender's first two words: channel 1's datagrams for [address]
   (RCN-217 table 11), app:adr_high (ID 1) and app:adr_low (ID 2). *)
let railcom_sender_words address =
  assert (address >= 1 && address <= 10239);
  let high, low = if address < 128 then 0, address else 0x80 lor (address lsr 8), address land 0xFF in
  railcom_pack (railcom_datagram12 ~id:1 high @ railcom_datagram12 ~id:2 low)
;;

(* An answer in channel 2: up to six coded bytes, filled up with ACKs. *)
let railcom_answer_words bytes =
  assert (List.length bytes <= 6);
  railcom_pack (bytes @ List.init (6 - List.length bytes) ~f:(fun _ -> railcom_ack))
;;

(* The decoder's address word: the address as it is in a packet, one
   byte for 1 to 127, two for 128 to 10239. *)
let railcom_decoder_word address =
  assert (address >= 1 && address <= 10239);
  if address < 128 then address else ((0xC0 lor (address lsr 8)) lsl 8) lor (address land 0xFF)
;;

(* Kaseikyo infrared transmitter (the Japanese 48-bit format of Panasonic,
   Denon, JVC and others, also called the AEHA format), the carrier
   included, so the pin drives an IR LED. The program makes the whole
   frame from the fields: the leader, every bit, the parity nibble, the
   check byte, the stop bit and the silence after it.

   The format, as DecodeIR gives it for Panasonic,
   {37k,432}<1,-1|1,-3>(8,-4,2:8,32:8,D:8,S:8,F:8,(D^S^F):8,1,-173)+, with
   any maker code in place of 2 and 32 and the low nibble of the third
   byte the parity nibble of DecodeIR's Kaseikyo entry. A unit is 432 us,
   16 periods of the 37 kHz carrier (36.7 kHz in other descriptions). The
   leader is 8 units lit and 4 dark; then 48 bits, least significant first, each a unit lit
   and a unit dark for a 0 or three for a 1; then a unit lit (the stop
   bit) and 173 units dark. The 48 bits are six bytes: the maker code (16
   bits: 0x2002 is Panasonic's, sent as 0x02 then 0x20); the parity
   nibble X, the exclusive-or of the maker code's four nibbles; the device
   D (4 bits); the subdevice S and the function F (8 bits each); and the
   check byte C, the exclusive-or of the three bytes before it (X and D
   together, S, and F). A remote held down sends the frame again, each
   173 units after the last one's stop bit.

   Timing: a tick is half a carrier period, a unit 32 ticks, and every
   burst and silence is a whole number of units: the frame is exact in
   carrier periods. A burst alternates the LED every tick, starting lit.
   The work between words (the next word, X, C) is done in the dark unit
   at the end of a word's last bit, every path through it the same
   length, and X during the leader's dark.

   The chip works out X and C: X during the leader, from the maker code,
   with [xor] on the code shifted down 8 and then 4 through the ISR, which
   keeps it until the second word; C from the second word (X and D, S)
   folded to a byte the same way and kept in the ISR's high byte, then
   with F. Which word is being sent is the page: the maker code's bits in
   page 0, the rest in page 1, the loops the same but for what they do at
   the end of a word.

   Pins: P0 = the LED, push-pull, high = lit (side-set). Config:
   [kaseikyo_tx_config]: sideset_base 0, sideset_count 1; threshold 16;
   shifts least significant bit first; CLKDIV makes a tick half a carrier
   period: 135 for 37.04 kHz at 10 MHz (a unit then exactly 432 us), 27 at
   2 MHz, 541 at 40 MHz (36.97 kHz).

   Host protocol, three TX words a frame ([kaseikyo_tx_words]):
     word 0 : the maker code, 16 bits
     word 1 : the device in bits 7:4 and the subdevice in bits 15:8,
              bits 3:0 zero (the chip puts X there)
     word 2 : the function in bits 7:0, bits 15:8 zero (the chip puts C
              there)
   Word 0 is taken as the leader starts, word 1 and 2 at the end of the
   word before, so all three should be in the FIFO before the frame
   begins. *)
let kaseikyo_tx =
  {|
        .side_set 1
start:  pull                side 0        ; word 0: the maker code
        set x, 31           side 0
hm:     nop                 side 1        ; the leader: 8 units lit, 32 x 8 ticks
        nop                 side 0
        nop                 side 1
        nop                 side 0
        nop                 side 1
        nop                 side 0
        nop                 side 1
        jmp x-- hm          side 0
        mov x, osr          side 0        ; then 4 units dark, 128 ticks: t1
        mov isr, x          side 0        ; t2: X, the exclusive-or of the
        in null, 8          side 0        ; t3   maker code's nibbles: the
        mov y, isr          side 0        ; t4   code shifted down 8
        xor x, y            side 0        ; t5   (in the ISR), then 4
        mov isr, x          side 0        ; t6
        in null, 4          side 0        ; t7
        mov y, isr          side 0        ; t8
        xor x, y            side 0        ; t9
        set y, 15           side 0        ; t10
        and x, y            side 0        ; t11
        mov isr, x          side 0        ; t12: X, kept in the ISR
        set y, 27           side 0        ; t13
hs:     jmp y-- hs          side 0 [3]    ; t14..t125
        jmp b0              side 0 [2]    ; t126..t128
b0:     out x, 1            side 1        ; a bit: a unit lit, t1
        set y, 13           side 0        ; t2
bm0:    nop                 side 1        ; t3..t30
        jmp y-- bm0         side 0
        nop                 side 1        ; t31
        jmp !x z0           side 0        ; t32
        set y, 30           side 0        ; a 1: two units more dark, s1
o0:     jmp y-- o0          side 0 [1]    ; s2..s63
        nop                 side 0        ; s64
z0:     jmp !osre n0        side 0        ; the last unit dark: t1; bits left?
        pull                side 0        ; t2: word 1, device and subdevice
        mov y, osr          side 0        ; t3
        mov x, isr          side 0        ; t4: X
        or x, y             side 0        ; t5: bytes 2 and 3
        mov osr, x          side 0        ; t6
        mov isr, x          side 0        ; t7: the two folded into one
        in null, 8          side 0        ; t8
        mov y, isr          side 0        ; t9
        xor y, x            side 0        ; t10: byte 2 ^ byte 3 in bits 7:0
        mov isr, null       side 0        ; t11
        in y, 8             side 0 [7]    ; t12..t19: kept in bits 15:8
        set page, 1         side 0 [7]    ; t20..t27
        jmp b1              side 0 [4]    ; t28..t32
.page 0
n0:     set y, 28           side 0        ; t2
l0:     jmp y-- l0          side 0        ; t3..t31
        jmp b0              side 0        ; t32

.align
b1:     out x, 1            side 1        ; page 1: the same bit, t1
        set y, 13           side 0
bm1:    nop                 side 1
        jmp y-- bm1         side 0
        nop                 side 1
        jmp !x z1           side 0
        set y, 30           side 0
o1:     jmp y-- o1          side 0 [1]
        nop                 side 0
z1:     jmp !osre n1        side 0        ; t1
        pull                side 0        ; t2: word 2, the function
        mov y, osr          side 0        ; t3: F
        mov x, isr          side 0        ; t4: (byte 2 ^ byte 3) << 8
        mov isr, null       side 0        ; t5
        in y, 8             side 0        ; t6
        mov y, isr          side 0        ; t7: F << 8
        xor x, y            side 0        ; t8: C, in bits 15:8
        mov y, osr          side 0        ; t9
        or x, y             side 0        ; t10: F, then C
        mov osr, x          side 0 [7]    ; t11..t18
        nop                 side 0 [5]    ; t19..t24
        jmp b2              side 0 [7]    ; t25..t32
n1:     set y, 28           side 0        ; t2
l1:     jmp y-- l1          side 0        ; t3..t31
        jmp b1              side 0        ; t32
b2:     out x, 1            side 1        ; the last word's bits, t1
        set y, 13           side 0
bm2:    nop                 side 1
        jmp y-- bm2         side 0
        nop                 side 1
        jmp !x z2           side 0
        set y, 30           side 0
o2:     jmp y-- o2          side 0 [1]
        nop                 side 0
z2:     set y, 29           side 0        ; t1
l2:     jmp y-- l2          side 0        ; t2..t31
        jmp !osre b2        side 0        ; t32: bits left?
        set y, 13           side 1        ; the stop bit, a unit lit: t1
        nop                 side 0        ; t2
sm:     nop                 side 1        ; t3..t30
        jmp y-- sm          side 0
        nop                 side 1        ; t31
        set y, 30           side 0        ; t32
lo:     set x, 21           side 0        ; then 173 units dark, 5536 ticks to
li:     jmp x-- li          side 0 [7]    ;   the next leader: 31 x 178 here,
        jmp y-- lo          side 0        ;   8 + 8 below, and 2 at start
        set page, 0         side 0 [7]
        jmp start           side 0 [7]
|}
;;

let kaseikyo_tx_config ~clkdiv =
  { Isa.Thread_config.default with sideset_base = 0; sideset_count = 1; threshold = 16; clkdiv }
;;

(* A frame's TX words: the maker code (16 bits), the device (4 bits), the
   subdevice and the function (8 bits each). The parity nibble and the
   check byte are the chip's. *)
let kaseikyo_tx_words ~maker ~device ~subdevice ~function_ =
  assert (maker >= 0 && maker < 0x10000 && device >= 0 && device < 16);
  assert (subdevice >= 0 && subdevice < 256 && function_ >= 0 && function_ < 256);
  [ maker; (device lsl 4) lor (subdevice lsl 8); function_ ]
;;

(* Denon and Sharp infrared transmitter (one format, the two makers'
   remotes differing in two bits), the carrier included, so the pin drives
   an IR LED. The program makes both frames of a key press from one word:
   every bit, the stop bits, the second frame with the command and extra
   bits inverted, and the silences.

   The format, as DecodeIR gives it: Denon
   {38k,264}<1,-3|1,-7>(D:5,F:8,0:2,1,-165,D:5,~F:8,3:2,1,-165)+ and Sharp
   the same with 1:2 and 2:2 for the extra bits. A unit is 264 us, 10
   periods of the 38 kHz carrier. A frame is 15 bits, least significant
   first, each a unit lit and three dark for a 0 or seven for a 1: the
   address (5 bits), the command (8) and two extra bits (Denon 0, Sharp 1,
   with the expansion bit first: the second, Sharp's check bit, is 0 in
   the first frame and 1 in the second); then a unit lit (the stop bit)
   and 165 units (43.6 ms) dark. Then the same again with the command and
   the extra bits inverted, the address as it was. A frame takes 16 to
   32 ms by its bits, so the second starts 60 to 75 ms after the first.
   Either frame alone carries the key; a receiver checks one against the
   other. A remote held down sends both again.

   Timing: a tick is half a carrier period, a unit 20 ticks, and every
   burst and silence is a whole number of units, exact in carrier periods.
   The second frame is made on the chip: the word with bits 15:5
   exclusive-ored (0xFFE0, from [not] of 31), kept in the ISR while the
   first is sent; bit 15 is never sent. Which frame has ended is the
   ISR's count: 0 after [mov isr] as a press starts, 16 after [in null,
   16] as the second frame starts.

   Pins: P0 = the LED, push-pull, high = lit (side-set). Config:
   [denon_tx_config]: sideset_base 0, sideset_count 1; threshold 15 (a
   frame's bits); shifts least significant bit first; CLKDIV makes a tick
   half a carrier period: 132 for 37.88 kHz at 10 MHz (a unit then exactly
   264 us), 33 at 2.5 MHz, 526 at 40 MHz (38.02 kHz).

   Host protocol, one TX word a key press ([denon_tx_words]): the address
   in bits 4:0, the command in bits 12:5, the extra bits in 14:13 (0 for
   Denon, 1 for Sharp). It is taken as the first frame starts. *)
let denon_tx =
  {|
        .side_set 1
next:   pull                side 0        ; a key press: address, command, extra bits
        mov x, osr          side 0
        set y, 31           side 0
        not y               side 0        ; 0xFFE0
        xor x, y            side 0        ; the second frame: command and extra bits inverted
        mov isr, x          side 0        ; kept; the ISR's count 0: the first frame
bit:    out x, 1            side 1        ; a bit: a unit lit, t1
        set y, 7            side 0        ; t2
bm:     nop                 side 1        ; t3..t18
        jmp y-- bm          side 0
        nop                 side 1        ; t19
        jmp !x zero         side 0        ; t20
        set y, 18           side 0 [3]    ; a 1: four units more dark, s1..s4
one:    jmp y-- one         side 0 [3]    ; s5..s80
zero:   set y, 27           side 0 [1]    ; three units dark: t1, t2
zl:     jmp y-- zl          side 0 [1]    ; t3..t58
        nop                 side 0        ; t59
        jmp !osre bit       side 0        ; t60: bits left?
        set y, 7            side 1        ; the stop bit, a unit lit: t1
        nop                 side 0        ; t2
sm:     nop                 side 1        ; t3..t18
        jmp y-- sm          side 0
        nop                 side 1        ; t19
        set y, 18           side 0        ; t20
lo:     set x, 20           side 0 [3]    ; then 165 units dark, 3300 ticks to
li:     jmp x-- li          side 0 [7]    ;   the next frame's first bit:
        jmp y-- lo          side 0        ;   19 x 173 here, and 13 below
        jmp !isrf again     side 0 [5]    ; the first frame?
        jmp next            side 0        ; no: the next key press
again:  mov osr, isr        side 0        ; yes: the second frame
        in null, 16         side 0 [4]    ; the ISR full: the second frame
        jmp bit             side 0
|}
;;

let denon_tx_config ~clkdiv =
  { Isa.Thread_config.default with sideset_base = 0; sideset_count = 1; threshold = 15; clkdiv }
;;

(* A key press's TX word: the address (5 bits), the command (8 bits) and
   the extra bits (2 bits: 0 for Denon, 1 for Sharp). The second frame is
   the chip's. *)
let denon_tx_words ~address ~command ~extra =
  assert (address >= 0 && address < 32 && command >= 0 && command < 256 && extra >= 0 && extra < 4);
  [ address lor (command lsl 5) lor (extra lsl 13) ]
;;

(* LEGO Power Functions IR, the speed remote's protocol (LEGO's document
   "LEGO Power Functions RC", version 1.20): the chip as the remote. A
   message is a start bit, 16 bits most significant first and a stop bit,
   each a mark of 6 cycles of a 38 kHz carrier and a pause after it: 10
   cycles for a 0, 21 for a 1, 39 for the start and stop bits, so a 0 is 16
   cycles from mark to mark (421 us), a 1 27 (711 us), the start and stop
   bits 45 (1184 us). The 16 bits are four nibbles: the toggle bit, the
   escape bit and the channel (0 to 3 for channels 1 to 4); the address
   bit and the mode; the data; and the LRC, 0xF xor the first three
   nibbles. In Combo PWM mode (escape 1) the first bit is the address bit
   and nibbles 2 and 3 are outputs B and A; the LRC is the same.

   A key press sends the message five times, at times that depend on the
   channel Ch (1 to 4), in units of tm = 16 ms, the longest a message can
   be: (4 - Ch) tm after the key, then 5 tm start to start, 5 tm again,
   then (6 + 2 Ch) tm and (6 + 2 Ch) tm. The firmware makes all of it from
   the host's 12 bits: the LRC, the five messages, every mark and pause,
   and the waits between, with the channel read from the message itself.
   The toggle bit is the host's to flip for each new command.

   The carrier: a tick is half a period of 38 kHz, the LED lit for one tick
   and dark for the next, so every mark is 6 whole periods and every time
   is a whole number of periods (tm is 608 of them). CLKDIV 526 at 40 MHz
   (38.02 kHz, 0.05% fast), 132 at 10 MHz (37.88 kHz), 13 at 1 MHz.

   Timing. Each bit is a block that starts with its mark and ends, in its
   last four ticks, with fetching the next bit and jumping to its block;
   the one for a 0 is entered a tick early (the conditional jump), through
   a dark tick of its own. After the stop bit's mark the dark time to the
   next message is the period less the message, and the message is longer
   by 11 periods for every 1 in it: so the firmware reads the 16 bits again
   and waits 11 periods more for every 0, then a fixed time, then whole
   units of tm. A unit is one [wait] on the LED, which is dark, so it
   always times out: [lego_pf_config]'s timeout makes it 1215 ticks, and
   the timeout vector ([tv]) counts the units in X and takes the next
   message's first tick. The ISR counts the messages: it starts with 11 of
   16 bits shifted in and a 1 in bit 13, gains a bit a message, holds the 1
   after the first two (5 tm to the next) but not the third and fourth
   ((6 + 2 Ch) tm), and is full after the fifth. The long wait is made in
   two runs, 7 units and then 2 CC (the channel bits doubled, put in the
   OSR's last three bits), because there is no adder. Page 1 holds the
   time after the stop bit.

   Pins: P0 = the LED, push-pull, high = lit (side-set). Config:
   [lego_pf_config]: sideset_base 0, sideset_count 1; threshold 16; out and
   in most significant bit first; timeout 1214 and timeout_vector [tv];
   CLKDIV makes a tick half a period of 38 kHz.

   Host protocol: one TX word a key press ([lego_pf_words]): nibbles 1 to
   3 in bits 15:4, bits 3:0 zero. The first message starts (4 - Ch) tm and
   21 ticks after the word is taken; the next word is taken 1197 ticks
   (15.75 ms) after the fifth message starts. *)
let lego_pf =
  {|
        .side_set 1
start:  pull                side 0      ; nibbles 1 to 3 in bits 15:4
        mov isr, osr        side 0
        set y, 15           side 0
        out x, 4            side 0
        xor y, x            side 0
        out x, 4            side 0
        xor y, x            side 0
        out x, 4            side 0
        xor y, x            side 0      ; Y: the LRC, 0xF xor the nibbles
        mov x, isr          side 0
        or y, x             side 0      ; Y: the message
        set x, 4            side 0      ; the ISR counts the messages:
        mov isr, x          side 0      ;   11 bits in, a 1 in bit 13
        in null, 11         side 0
        not x, y            side 0
        mov osr, x          side 0
        out null, 2         side 0
        out x, 2            side 0      ; X: 3 - CC = 4 - Ch units before
        out null, 12        side 0      ; the first message; OSR empty
tv:     jmp x-- wt          side 0      ; the timeout vector: units left?
        jmp !osre more      side 0      ; the long wait's second run
send:   mov osr, y          side 1      ; the start bit: t0
        set x, 4            side 0      ; t1
sm:     nop                 side 1      ; t2..t11: a mark of 6 periods
        jmp x-- sm          side 0
        set x, 17           side 0 [1]  ; t12, t13
sp:     jmp x-- sp          side 0 [3]  ; t14..t85
        jmp nx              side 0      ; t86
one:    set x, 4            side 1      ; a 1: t0
o1:     nop                 side 0      ; t1..t10
        jmp x-- o1          side 1
        set x, 8            side 0 [2]  ; t11..t13
o2:     jmp x-- o2          side 0 [3]  ; t14..t49
        jmp !osre nx        side 0      ; t50: bits left?
        jmp sp1             side 0      ; t51
nx:     out x, 1            side 0      ; the next bit: t-3
        jmp !x zp           side 0      ; t-2
        jmp one             side 0      ; t-1
zp:     nop                 side 0      ; t-1
zero:   set x, 4            side 1      ; a 0: t0
z1:     nop                 side 0      ; t1..t10
        jmp x-- z1          side 1
        set x, 4            side 0 [1]  ; t11, t12
z2:     jmp x-- z2          side 0 [2]  ; t13..t27
        jmp !osre nx        side 0      ; t28: bits left?
        jmp sp1             side 0      ; t29
sp1:    nop                 side 0 [1]  ; t-2, t-1
stop:   set x, 4            side 1      ; the stop bit: t0
s1:     nop                 side 0      ; t1..t10
        jmp x-- s1          side 1
        set page, 1         side 0      ; t11
        jmp gap             side 0      ; t12
.page 0
more:   out x, 3            side 0      ; 2 CC units more
        jmp tv              side 0
wt:     wait 1 pin 0 timeout side 0     ; a unit: the LED is dark
.align
gap:    mov osr, y          side 0      ; t13: the message again
zc:     out x, 1            side 0 [7]  ; 14 ticks a 1,
        jmp !x zz           side 0
        jmp !osre zc        side 0 [4]
        jmp zend            side 0
zz:     set x, 6            side 0      ; 36 a 0
zl:     jmp x-- zl          side 0 [2]
        jmp !osre zc        side 0 [4]
        nop                 side 0
zend:   in null, 1          side 0      ; one more message sent
        jmp !isrf go        side 0
        set page, 0         side 0      ; five: the next key
        jmp start           side 0
.page 1
go:     mov x, isr          side 0
        jmp !x long         side 0
        set x, 4            side 0 [7]  ; after the first two: 4 units
        set page, 0         side 0 [7]
        jmp tv              side 0
.page 1
long:   set x, 3            side 0      ; after the third and fourth:
        mov osr, x          side 0      ;   7 + 2 CC units
        out null, 12        side 0
        mov x, osr          side 0      ; 0x3000
        and x, y            side 0      ; the channel bits
        mov osr, x          side 0
        out x, 5            side 0      ; 2 CC
        mov osr, x          side 0
        out null, 13        side 0      ; ...in the OSR's last 3 bits
        set x, 7            side 0 [1]  ; 7 units first
        set page, 0         side 0
        jmp tv              side 0
|}
;;

let lego_pf_tv = Asm.label lego_pf "tv"

let lego_pf_config ~clkdiv =
  { Isa.Thread_config.default with
    sideset_base = 0
  ; sideset_count = 1
  ; threshold = 16
  ; out_msb_first = true
  ; in_msb_first = true
  ; timeout = 1214
  ; timeout_vector = lego_pf_tv
  ; clkdiv
  }
;;

(* The TX word for a key press: nibble 1 (toggle, escape, the channel 0 to
   3), nibble 2 (address bit and mode) and nibble 3 (data). *)
let lego_pf_words ~toggle ~escape ~channel ~nibble2 ~nibble3 =
  assert (channel >= 0 && channel < 4 && nibble2 >= 0 && nibble2 < 16 && nibble3 >= 0 && nibble3 < 16);
  [ (Bool.to_int toggle lsl 15)
    lor (Bool.to_int escape lsl 14)
    lor (channel lsl 12)
    lor (nibble2 lsl 8)
    lor (nibble3 lsl 4)
  ]
;;

(* RC-MM, Philips' infrared protocol for multimedia remotes, keyboards and
   mice, as SB-Projects and others describe it in public (Philips' own
   specification was not available): the chip as the remote. A 36 kHz
   carrier, lit a quarter of each period (the duty cycle described is 1:3
   or 1:4). A frame is a header, a mark of 15 periods (416.7 us) and a
   space of 10; then the bits two at a time, most significant first, each
   pair a mark of 6 periods (166.7 us) and a space of 10, 16, 22 or 28
   periods (277.8, 444.4, 611.1, 777.8 us) for 00, 01, 10 and 11; then a
   last mark of 6 periods, which ends the last pair's space. A frame is 12
   bits (a mode, an address and 8 bits of data), 24 (the extended modes,
   a customer's OEM codes among them) or 32. Frames should repeat no more
   often than 36 a second, 27.778 ms (1000 periods) apart, which leaves
   room for other remotes; that is this program's period.

   The firmware makes the carrier, every mark and space, and the period:
   frames of the same length start exactly 1000 periods apart. A frame of n
   pairs lasts 31 + 34 n - 6 S periods, where S is the sum over its pairs
   of 3 less the pair, so the time the frame owes the period is made in
   three parts: 34 periods for each of the 16 - n pairs the frame leaves
   out of 16, before it; 6 periods for each unit of S, counted as the
   pairs go; and a fixed time. Y counts S down from 0xFFFF, a [jmp y--] in
   each pair's space for each unit. The ISR counts the pairs: the 34-period
   turns before the frame each shift a bit into it, so it fills after the
   frame's last pair. Each 34-period turn is one [wait] on the LED, which
   is dark, so it always times out ([rc_mm_config]'s timeout, 131 ticks),
   to the loop's head ([fill], the timeout vector). Page 1 holds the last
   mark and the time after it.

   A tick is a quarter of a period: the LED is lit for one tick and dark
   for three. Each pair is a block that starts with its mark; the block
   for the next pair is chosen in the last ticks of the space before it,
   and blocks the choice reaches sooner start with a longer dark wait, so
   every mark starts on time. CLKDIV 278 at 40 MHz (35.97 kHz, 0.08% slow),
   69 at 10 MHz (36.23 kHz).

   Pins: P0 = the LED, push-pull, high = lit (side-set). Config:
   [rc_mm_config]: sideset_base 0, sideset_count 1; threshold 16; out most
   significant bit first; timeout 131 and timeout_vector [fill]; CLKDIV
   makes a tick a quarter of a period of 36 kHz.

   Host protocol, a frame at a time ([rc_mm_words]):
     TX word 0 : the number of bits: 12, 24 or 32
     TX word 1 : the frame's first 16 bits, the first in bit 15 (a 12-bit
                 frame in bits 15:4)
     TX word 2 : (24 and 32 bits) the rest, from bit 15 down
   Word 1 is taken in the header's space and word 2 after the 8th pair, so
   a frame's words should be in the FIFO together. *)
let rc_mm =
  {|
        .side_set 1
start:  pull                side 0      ; the number of bits
        out null, 10        side 0
        out y, 6            side 0
        jmp y-- y1          side 0      ; Y: bits - 1
y1:     set x, 31           side 0      ; X: 31, 29, ... down to Y,
        mov isr, null       side 0      ;   16 - bits / 2 turns
fill:   jmp x!=y skip       side 0      ; the timeout vector
        jmp frame           side 0
skip:   in null, 1          side 0      ; a pair the frame leaves out:
        jmp x-- s1          side 0      ;   34 periods
s1:     jmp x-- s2          side 0
s2:     wait 1 pin 0 timeout side 0     ; the LED is dark: to fill
frame:  mov y, null         side 0      ; Y: S counted down from 0xFFFF
        not y               side 0
        set x, 14           side 0
hm:     nop                 side 1      ; the header: 15 periods lit, t0..t59
        jmp x-- hm          side 0 [2]
        set x, 6            side 0 [1]  ; and 10 dark: t60, t61
hs:     jmp x-- hs          side 0 [3]  ; t62..t89
        jmp next            side 0      ; t90
tail:   in null, 1          side 0      ; a pair sent: e+1
        jmp !isrf next      side 0      ; e+2: was it the last?
        set page, 1         side 0      ; e+3
        jmp post            side 0      ; e+4
.page 0
next:   jmp !osre have      side 0      ; g-3
        pull                side 0      ; g-2: the next 16 bits
got:    out x, 2            side 0      ; g-1: the next pair
        jmp !x p0           side 0      ; g
        jmp x-- d1          side 0      ; g+1
d1:     jmp !x p1           side 0      ; g+2
        jmp x-- d2          side 0      ; g+3
d2:     jmp !x p2           side 0      ; g+4
        set x, 5            side 0      ; g+5
m3:     nop                 side 1      ; 11: 6 periods lit, t0..t23
        jmp x-- m3          side 0 [2]
        set x, 11           side 0 [3]  ; 28 dark: t24..t27
l3:     jmp x-- l3          side 0 [7]  ; t28..t123
        jmp tail            side 0      ; t124 = e
have:   jmp got             side 0      ; g-2
p2:     set x, 5            side 0      ; 10: g+5
m2:     nop                 side 1
        jmp x-- m2          side 0 [2]
        jmp y-- k2          side 0      ; one unit of S
k2:     set x, 8            side 0 [2]
l2:     jmp x-- l2          side 0 [7]
        jmp tail            side 0
p1:     set x, 5            side 0 [2]  ; 01: g+3..g+5
m1:     nop                 side 1
        jmp x-- m1          side 0 [2]
        jmp y-- k1          side 0      ; two units
k1:     jmp y-- j1          side 0
j1:     set x, 11           side 0 [1]
l1:     jmp x-- l1          side 0 [3]
        jmp tail            side 0
p0:     set x, 5            side 0 [4]  ; 00: g+1..g+5
m0:     nop                 side 1
        jmp x-- m0          side 0 [2]
        jmp y-- k0          side 0      ; three units
k0:     jmp y-- j0          side 0
j0:     jmp y-- i0          side 0
i0:     set x, 7            side 0
l0:     jmp x-- l0          side 0 [2]
        jmp tail            side 0
.align
post:   set x, 5            side 0 [6]  ; the last mark: e+5..e+11
lm:     nop                 side 1      ; 6 periods lit
        jmp x-- lm          side 0 [2]
        not x, y            side 0      ; X: S
lb:     jmp x-- lbb         side 0      ; 6 periods for each unit of S
        set y, 12           side 0 [7]  ; then the fixed time
fx:     set x, 30           side 0
fl:     jmp x-- fl          side 0 [3]
        jmp y-- fx          side 0 [3]
        set page, 0         side 0
        jmp start           side 0
.page 1
lbb:    nop                 side 0 [7]
        nop                 side 0 [7]
        nop                 side 0 [5]
        jmp lb              side 0
|}
;;

let rc_mm_fill = Asm.label rc_mm "fill"

let rc_mm_config ~clkdiv =
  { Isa.Thread_config.default with
    sideset_base = 0
  ; sideset_count = 1
  ; threshold = 16
  ; out_msb_first = true
  ; timeout = 131
  ; timeout_vector = rc_mm_fill
  ; clkdiv
  }
;;

(* A frame's TX words: [bits] is 12, 24 or 32, [value] the frame's bits. *)
let rc_mm_words ~bits value =
  assert ((bits = 12 || bits = 24 || bits = 32) && value >= 0 && value < 1 lsl bits);
  let v = value lsl (32 - bits) in
  bits :: (v lsr 16) :: (if bits > 16 then [ v land 0xFFFF ] else [])
;;

(* FDX-B (ISO 11784 and ISO 11785), the animal identification transponder
   of a pet's microchip or a cow's ear tag: the tag's answer to a reader's
   134.2 kHz field, and a reader of it, on three threads. A tag sends its
   telegram over and over, back to back, while it is in the field: 128
   bits at 134.2 kHz / 32, 4194 bit/s (a bit of 238.45 us), in
   differential bi-phase: the line changes at the start of every bit, and
   in the middle of a 0 as well. The telegram is a header of ten 0s and a
   1, then thirteen blocks of 8 bits, least significant first, each
   followed by a control bit of 1: the 64-bit identification code in
   eight blocks, a CRC of it in two, and 24 bits of trailer (more data if
   the code says so, otherwise 0) in three. The code, in the order sent:
   the national identification code (38 bits), the country (10 bits, an
   ISO 3166 number, or 900 to 998 for a manufacturer's code), the data
   block flag (1: the trailer carries data), 14 reserved bits, and the
   animal application flag. The CRC is ISO 11785's CRC-CCITT of the 64
   bits: polynomial x^16 + x^12 + x^5 + 1 from 0, the bits taken in the
   order sent, sent least significant bit first (the CRC some call
   Kermit).

   The tag (thread 2, from [tag]) makes all of it but the code and the
   trailer, which the host gives a byte at a time: the header, each
   control bit, the CRC, on the CRC register, and every edge. The register
   (polynomial 0x8408, from 0) takes the first bit of every OUT, one OUT a
   bit, so it takes the code's 64 bits; reading it after the eighth byte
   freezes it, and its two bytes go out through the OSR like the host's.
   Every bit is 38 ticks and every edge a [mov pins, x] at its tick 0, or
   at tick 19 in a 0. The level is kept in the ISR: X takes it, inverted,
   back to the ISR and onto the pin, in the three ticks before each edge.
   Y counts the header's 0s, then the blocks left; the OSR's count
   (threshold 8) says when a block's bits are done.

   The reader is two chained threads. The line thread (thread 0, from
   [line]) turns the line back into bits: from each bit's first edge it
   looks again 28 ticks later, three quarters of the way through, and a
   level that has changed since the edge is a 0, one that has not a 1.
   Then it waits for the next bit's first edge, which after a 1 takes the
   line away from the level the bit had and after a 0 brings it back to
   it, and times the next bit from that edge. It hands each bit on as a
   word (0 or 1), and 2 when that edge is a bit's time late, through its
   wait's timeout ([fdxb_lost]): the line is lost. With CHAIN set, the words
   reach the framing thread (thread 1, from [frame]), which needs no
   timing and runs every clock. It waits for ten 0s and a 1, then takes
   thirteen blocks of 8 bits, each into the ISR (threshold 8) and, with
   [crc_in], into its CRC register (the same polynomial), each block
   followed by a 1. After the tenth block the register has taken the 64
   bits and the CRC sent with them, and holds 0 if they agree. It hands
   the host the code's eight bytes and the trailer's three, then 0xFFFF;
   at a control bit of 0, a CRC that does not agree or the line lost, it
   stops, gives 0xFFFE instead and looks for the next header. A byte the
   host gets is only part of a telegram once 0xFFFF follows.

   A tag's pin switches its load across its coil (through a transistor);
   a reader's pin is its demodulator's output. P0 is both here: on one chip the
   reader reads the tag with no wiring, a chip that is only a tag drives
   P0, and one that is only a reader has P0 as an input.

   Pins: P0 = the tag's signal, push-pull, and the reader's input.
   Config: [fdxb_config]: the tag: start [fdxb_tag], out_base 0,
   out_count 1, threshold 8, crc_poly 0x8408, crc_init 0; the line:
   start [fdxb_line], timeout 38, timeout_vector [fdxb_lost]; both a tick
   of 1/38 of a bit: CLKDIV 251 at 40 MHz (half a bit is 4769 clocks,
   19 x 251). The framer: start [fdxb_frame], threshold 8, crc_poly
   0x8408, crc_init 0, crc_in, CLKDIV 0; CHAIN set. Enable the tag before
   making P0 push-pull: it drives the line low until the first telegram.

   Host protocol: the tag's TX FIFO, eleven words a telegram
   ([fdxb_words]), a byte each in bits 7-0: the code's eight bytes, then
   the trailer's three. A telegram follows the last with no gap while the
   host keeps up (a byte every 2.1 ms); with none to send the line rests
   after the last control bit. The framer's RX FIFO: a telegram's eleven
   bytes and 0xFFFF, or 0xFFFE after what was not a telegram. *)
let fdxb =
  {|
tag:    mov pins, null          ; the line low until the first telegram
        mov isr, null           ; the line's level, kept in the ISR
        jmp next
zero:   mov x, isr              ; -3: a 0 of the header
        not x                   ; -2
        mov isr, x              ; -1
        mov pins, x [15]        ; 0..15: its first edge
        mov x, isr              ; 16
        not x                   ; 17
        mov isr, x              ; 18
        mov pins, x [14]        ; 19..33: its middle edge
        jmp y-- zero            ; 34: ten in all
        mov x, isr              ; -3: the header's last bit, a 1
        not x                   ; -2
        mov isr, x              ; -1
        mov pins, x [15]        ; 0..15
        set y, 12 [15]          ; 16..31: thirteen blocks
        nop [1]                 ; 32..33
        jmp data                ; 34
data:   mov x, isr              ; -3: a bit of a block
        not x                   ; -2
        mov isr, x              ; -1
        mov pins, x             ; 0: its first edge
        out x, 1 [13]           ; 1..14: least significant first; the CRC takes it
        jmp !x dz               ; 15
        nop [3]                 ; 16..19: a 1: no edge in the middle
        jmp dmore               ; 20
dz:     mov x, isr              ; 16: a 0
        not x                   ; 17
        mov isr, x              ; 18
        mov pins, x [1]         ; 19..20: its middle edge
dmore:  jmp !osre dnext         ; 21: bits left in the block?
        nop [11]                ; 22..33
        jmp ctl                 ; 34: no: its control bit
dnext:  nop [11]                ; 22..33
        jmp data                ; 34
ctl:    mov x, isr              ; -3: a control bit, a 1
        not x                   ; -2
        mov isr, x              ; -1
        mov pins, x             ; 0
        jmp !y next             ; 1: the thirteenth block has gone
        jmp y-- c1              ; 2: Y: the blocks after the next
c1:     set x, 4                ; 3
        jmp x!=y c2             ; 4
        mov osr, crc [15]       ; 5..20: block 8, the CRC's low byte; the read freezes it
        nop [12]                ; 21..33
        jmp data                ; 34
c2:     set x, 3                ; 5
        jmp x!=y c3             ; 6
        mov osr, osr [15]       ; 7..22: block 9, its high byte, now at the bottom
        nop [10]                ; 23..33
        jmp data                ; 34
c3:     pull [15]               ; 7..22: the next byte from the host
        nop [10]                ; 23..33
        jmp data                ; 34
next:   pull                    ; 2: the next telegram's first byte (until it comes, the line rests)
        mov crc, null           ; 3: the CRC from 0
        set y, 9 [15]           ; 4..19: ten 0s
        nop [13]                ; 20..33
        jmp zero                ; 34
.align
line:   mov osr, pins           ; the line's level
        out y, 1                ; Y: P0
        jmp !y lrise
        wait 0 pin 0            ; an edge, however long it takes
        jmp at0
lrise:  wait 1 pin 0
        jmp at1
lost:   set x, 2                ; no edge for a bit's time: the line is lost
        in x, 16
        push
        jmp line
at0:    set y, 0 [15]           ; 2..17: a bit's first edge was seen at 0; the line is now Y
        jmp look                ; 18
at1:    set y, 1 [15]           ; 2..17
        nop                     ; 18
look:   nop [8]                 ; 19..27
        mov osr, pins           ; 28: three quarters of the way through
        out x, 1                ; 29: the level now
        jmp x!=y lzero          ; 30: changed in the middle: a 0
        set x, 1                ; 31: a 1
        in x, 16                ; 32
        push                    ; 33
        jmp !y w1               ; 34: the next edge takes the line away from Y
        wait 0 pin 0 timeout
        jmp at0
w1:     wait 1 pin 0 timeout
        jmp at1
lzero:  in null, 16             ; 31: a 0
        push                    ; 32
        jmp !y w0               ; 33: the next edge brings the line back to Y
        wait 1 pin 0 timeout
        jmp at1
w0:     wait 0 pin 0 timeout
        jmp at0
.align
frame:  set y, 10               ; 0s still wanted before a header's 1
hunt:   pull                    ; a bit from the line thread
        out x, 1
        jmp !x hz
        jmp y-- frame           ; a 1 too soon: start again
        mov crc, null           ; a 1 after ten 0s: a header; the CRC from 0
        mov isr, null
        set y, 12               ; thirteen blocks
fbit:   pull                    ; a bit of a block
        out x, 1
        in x, 1                 ; least significant first, into the byte and the CRC
        out x, 1                ; 2: the line lost
        jmp !x fok
        jmp bad
fok:    jmp !isrf fbit          ; eight bits
        pull                    ; the control bit
        out x, 1
        jmp !x bad              ; a 0 (or the line lost): not a telegram
        set x, 4
        jmp x!=y f9
        mov isr, null           ; block 8, the CRC's first byte: not the host's
        jmp fnext
f9:     set x, 3
        jmp x!=y fkeep
        mov x, crc              ; block 9: the 80 bits leave 0 if the CRC agrees
        jmp !x fcrc
        jmp bad
fcrc:   mov isr, null
        jmp fnext
fkeep:  push                    ; a byte of the code or the trailer, to the host
fnext:  jmp y-- fbit
        set x, 0                ; thirteen blocks, all good
        not x
        in x, 16
        push                    ; 0xFFFF: a telegram
        jmp frame
hz:     out x, 1                ; a 0, or the line lost
        jmp !x hz0
        jmp frame
hz0:    jmp !y hunt             ; ten 0s or more: wait for the 1
        jmp y-- hunt
bad:    set x, 1
        not x
        in x, 16
        push                    ; 0xFFFE: what came since the last mark is not a telegram
        jmp frame
|}
;;

let fdxb_tag = Asm.label fdxb "tag"
let fdxb_line = Asm.label fdxb "line"
let fdxb_lost = Asm.label fdxb "lost"
let fdxb_frame = Asm.label fdxb "frame"

(* Thread 0 the line, thread 1 the framer (CHAIN), thread 2 the tag. *)
let fdxb_config ~clkdiv role =
  let d = Isa.Thread_config.default in
  match role with
  | `Tag ->
    { d with start = fdxb_tag; out_base = 0; out_count = 1; threshold = 8; crc_poly = 0x8408; crc_init = 0; clkdiv }
  | `Line -> { d with start = fdxb_line; timeout = 38; timeout_vector = fdxb_lost; clkdiv }
  | `Frame -> { d with start = fdxb_frame; threshold = 8; crc_poly = 0x8408; crc_init = 0; crc_in = true }
;;

(* A telegram's eleven TX words: the identification code's eight bytes
   (the national code, the country, the data block flag, the reserved
   bits and the animal flag, from bit 0), then the trailer's three. *)
let fdxb_words ?(data_block = false) ?(animal = true) ?(reserved = 0) ?(trailer = 0) ~country ~id () =
  assert (id >= 0 && id < 1 lsl 38 && country >= 0 && country < 1024);
  assert (reserved >= 0 && reserved < 1 lsl 14 && trailer >= 0 && trailer < 1 lsl 24);
  (* bits 0 to 55; bit 63, the animal flag, is past an OCaml int *)
  let low = id lor (country lsl 38) lor (Bool.to_int data_block lsl 48) lor ((reserved land 0x7F) lsl 49) in
  List.init 7 ~f:(fun k -> (low lsr (8 * k)) land 0xFF)
  @ [ (reserved lsr 7) lor (Bool.to_int animal lsl 7) ]
  @ List.init 3 ~f:(fun k -> (trailer lsr (8 * k)) land 0xFF)
;;

(* MFM, the code a floppy disk controller (WD1772, uPD765, Intel 82077)
   writes on a disk, in the IBM System 34 format of PC floppies: the chip
   as the controller's write side, on two chained threads. This is
   [mfm_encode], on thread 0: the bytes the host gives into MFM cells,
   with the sync marks and both CRCs made here; [mfm_write] on thread 1
   puts the cells on the drive's write data line.

   Every data bit is a cell of two halves, a clock position and a data
   position, written most significant bit first. A 1 is a flux transition
   in the data position. A transition goes in the clock position only
   between two 0s, so transitions are 2, 3 or 4 half cells apart. At
   500 kbit/s (a 1.44 MB disk) a half cell is 1 us; at 250 kbit/s (720
   KB) 2 us.

   A sector is two fields, each after a gap of 0x4E bytes and 12 bytes of
   0x00: the ID field, three A1 sync marks, the ID address mark 0xFE, the
   cylinder, head, sector and size code (128 << N bytes) and a CRC; then
   the data field, three A1 marks, the data address mark 0xFB, the data
   and a CRC. An A1 mark is 0xA1 with the clock between its bits 3 and 2
   left out: the cells 0x4489, which no byte makes, so a reader finds a
   field's start by it. The CRC is CRC-16-CCITT (x^16 + x^12 + x^5 + 1)
   from 0xFFFF over the three A1s, the address mark and the bytes after
   it, sent high byte first.

   The host gives every byte of the track: gaps, sync zeros, address
   marks, IDs and data. The firmware writes three A1 marks where the host
   asks for them, restarting the CRC register from 0xFFFF and passing the
   marks through it, and the CRC where the host asks for it. The CRC
   register (0x1021 reversed, 0x8408) takes every data bit as OUT shifts
   it, most significant first, so it holds the CRC bit-reversed, its
   first bit to send in bit 0; reading it freezes it until the next
   marks, and its 16 bits are turned round through the ISR, which shifts
   the other way, then sent through the same path as a byte.

   Each byte's 16 cells go to thread 1 in a word, the first cell lowest,
   each cell 0 for a transition and 1 for none (the line's level: the
   write data line is low for a pulse). A clock cell is the or of the bit
   before and this one, a data cell the bit inverted; X holds the last
   bit sent from one byte to the next, Y the bit being sent. The kind of
   each host word is taken from its bits 1-0 through the ISR, which
   leaves X alone.

   Pins: none (thread 1 drives P0). Config: [mfm_encode_config]:
   threshold 8; out most significant bit first; crc_poly 0x8408, crc_init
   0xFFFF; no clock divider (every cycle); CHAIN set, so its RX FIFO feeds
   thread 1.

   Host protocol on the TX FIFO ([mfm_words]), a word for each byte or
   mark:
     a byte: in bits 15-8, bits 1-0 zero;
     1: three A1 marks, the CRC started over;
     2: the CRC, two bytes.
   Between the host and the line the FIFOs hold a dozen words, 192 us at
   500 kbit/s. The host must keep thread 0 fed while a track is
   written, or the line pauses where a word was missing (where a WD1772
   would report lost data). The host driver plays up to 1024 words from
   the packet buffer, or pushes them at the host's own speed. *)
let mfm_encode =
  {|
next:   pull                    ; a byte, the marks or the CRC
        mov y, osr
        in y, 2
        in null, 14             ; bits 1-0 alone
        mov y, isr
        mov isr, null
        jmp !y bit              ; 0: a byte
        jmp y-- k1
k1:     jmp !y marks            ; 1: the marks
crc:    mov osr, crc            ; 2: the CRC, its first bit to send in bit 0
r1:     out y, 1                ; reversed through the ISR, a byte at a time
        in y, 1
        jmp !osre r1
        mov osr, osr
r2:     out y, 1
        in y, 1
        jmp !osre r2
        mov osr, isr            ; the CRC, high byte first, MSB first
        mov isr, null
c1:     out y, 1                ; its high byte, as a byte below
        or x, y
        in x, 1
        not x, y
        in x, 1
        mov x, y
        jmp !osre c1
        push
        mov osr, osr            ; then its low byte
bit:    out y, 1                ; the next bit, most significant first, into the CRC
        or x, y                 ; the clock cell: 0, a transition, only between two 0s
        in x, 1
        not x, y                ; the data cell: 0 for a 1
        in x, 1
        mov x, y                ; the bit, for the next clock
        jmp !osre bit
        push                    ; the byte's 16 cells to thread 1
        jmp next
marks:  mov crc, null           ; the CRC from 0xFFFF, the marks through it
        set y, 2                ; three marks
a1:     set x, 1
        in x, 4
        set x, 10
        in x, 4                 ; 0xA1 in bits 15-8
        mov osr, isr
        mov isr, null
a2:     out null, 1             ; into the CRC
        jmp !osre a2
        set x, 13
        in x, 4
        in x, 4
        set x, 14
        in x, 4
        set x, 6
        in x, 4                 ; 0x6EDD: the cells 0x4489, first lowest, inverted
        push
        jmp y-- a1
        set x, 1                ; an A1 ends with a 1
        jmp next
|}
;;

let mfm_encode_config =
  { Isa.Thread_config.default with
    threshold = 8
  ; out_msb_first = true
  ; crc_poly = 0x8408
  ; crc_init = 0xFFFF
  }
;;

(* MFM, the write data line ([mfm_encode] on thread 0 makes the cells):
   each word from thread 0 is 16 cells, the first lowest, 0 for a flux
   transition. A cell is 8 ticks; a transition is a pulse of 2 ticks low,
   as a floppy drive's write data input takes it (it is active low and
   reverses the head's current at each pulse's leading edge). Between
   transitions the line is high, and so it stays when thread 0 has no
   word ready.

   Pins: P0 = the write data line, push-pull (to the drive through a
   non-inverting open-collector buffer such as a 7407, as the drive's
   input is pulled up). Config: [mfm_write_config]: out_base 0, set_base 0, set_count 1;
   threshold 16; autopull; a tick of an eighth of a half cell: 125 ns at
   500 kbit/s (CLKDIV 5 at 40 MHz, 1 at 8 MHz), 250 ns at 250 kbit/s
   (CLKDIV 10 at 40 MHz). *)
let mfm_write =
  {|
cell:   out pins, 1 [1]         ; 0..1: a transition is a pulse low
        set pins, 1 [4]         ; 2..6
        jmp cell                ; 7
|}
;;

let mfm_write_config ~clkdiv =
  { Isa.Thread_config.default with
    out_base = 0
  ; set_base = 0
  ; set_count = 1
  ; threshold = 16
  ; autopull = true
  ; clkdiv
  }
;;

(* The TX words for [mfm_encode]: [`Byte b], [`Marks] (three A1 sync
   marks, which start the CRC) and [`Crc]. *)
let mfm_words items =
  List.map items ~f:(function
    | `Byte b ->
      assert (b >= 0 && b < 256);
      b lsl 8
    | `Marks -> 1
    | `Crc -> 2)
;;

(* A field as a controller writes it: 12 bytes of 0x00, the marks, the
   address mark, the bytes and the CRC. *)
let mfm_field ~mark bytes =
  List.init 12 ~f:(fun _ -> `Byte 0) @ [ `Marks; `Byte mark ] @ List.map bytes ~f:(fun b -> `Byte b) @ [ `Crc ]
;;

let mfm_gap n = List.init n ~f:(fun _ -> `Byte 0x4E)

(* A sector: a gap, the ID field (0xFE), 22 bytes of gap, the data field
   (0xFB) and a gap after it. [data] is 128 << [size] bytes. *)
let mfm_sector ?(gap = 50) ?(gap3 = 54) ~cylinder ~head ~sector ~size data =
  assert (List.length data = 128 lsl size);
  mfm_gap gap
  @ mfm_field ~mark:0xFE [ cylinder; head; sector; size ]
  @ mfm_gap 22
  @ mfm_field ~mark:0xFB data
  @ mfm_gap gap3
;;

(* BiSS-C (the open BiSS C protocol of iC-Haus and the BiSS Association,
   for position encoders), point to point: the master's side, on thread 0,
   beside [bissc_slave] on thread 1, so that the chip can be both ends of
   one link. The master clocks MA; the slave answers on SLO. Both rest
   high. A frame starts with a falling edge of MA; the slave latches its
   position at the first rising edge (LAT), and changes SLO just after
   every rising edge after that, once a bit: the ACK (0) at the second,
   then 0s while it is busy, the start bit (1), the CDS bit (control data
   from the slave, 0 here), the data channel (the position, multi-turn
   bits first if there are any, then the error bit and the warning bit,
   both active low), and its CRC (6 bits, polynomial x^6 + x + 1, 0x43,
   from 0, over the position and the two flags, sent inverted), all most
   significant bit first. At the next rising edge (STP) the slave sends a
   0 and holds it: MA then stays at rest, high for a CDM bit of 0 (CDM is
   sent inverted), and when MA has not changed for the slave's timeout
   (12.5 to 40 us) SLO goes high, the sign that the slave is ready for the
   next frame.

   The master here samples SL a quarter period before each rising edge of
   MA, so it reads there the bit the slave sent after the edge before. It
   goes on clocking until it reads the ACK and then the start bit, up to a
   limit the host gives: a slave further away (a long cable, a line
   driver) answers whole clocks later and is still read, as the BiSS
   description's master does by inserting clocks into the header; the
   sample point within the period is not moved. It reads CDS, the data
   channel and the CRC, and checks the CRC on the CRC register, which
   follows the bits IN takes: after the data channel and the CRC as sent,
   inverted, it holds the remainder of (x^5 + ... + 1) x^6, which is x,
   0x10 in the register's order, if the frame is good. It does not start
   a frame until SL is high, and if SL stays low for the host's time, it
   reports the slave not ready without clocking. No register
   communication: CDM is always 0 and CDS is passed on as read.

   A period of MA is 8 ticks, 4 low and 4 high: CLKDIV 5 at 40 MHz is
   1 MHz, CLKDIV 2 2.5 MHz (BiSS allows 80 kHz to 10 MHz). SL is sampled
   6 ticks after the rising edge before; with [bissc_slave] on the same
   chip its answer takes 6 to 8 clock cycles to come back through the two
   input synchronisers, so there CLKDIV is 2 or more.

   Pins: P0 = MA, push-pull; P1 = SL, an input. On a board they go to the
   encoder through RS-422 transceivers. Config: [bissc_master_config]:
   set_base 0, set_count 1, in_base 1; threshold 16; in most significant bit
   first, autopush; crc_poly 0x30 (0x43 written low power first), crc_init
   0, crc_in; timeout_vector [bissc_master_notready], timeout: how long
   to wait for SL high, in ticks.

   Host protocol: TX, one word per frame ([bissc_master_words]): the number
   of bits in the data channel less one (N - 1, the two flags included,
   N up to 54) in bits 15-10, and the most clocks the header may take before
   the start bit in bits 9-0. RX: the frame's N + 9 bits, 16 to a word, the
   last word the bits left over (none: a word of 0): CDS, the data channel,
   the 6 CRC bits as sent, then two status bits: 00 read and the CRC right,
   01 read and the CRC wrong, 10 no ACK or no start bit within the limit,
   11 the slave not ready; after 10 and 11 the bits before are 0. *)
let bissc_master =
  {|
next:   pull                    ; a frame: N-1 in bits 15-10, the limit in bits 9-0
        out y, 10               ; the most clocks before the start bit
        wait 1 pin 1 timeout    ; SL high: the slave is ready; if not in time, to [notready]
ackl:   set pins, 0             ; 0: MA falls
        mov isr, null [1]       ; 1..2
        in pins, 1              ; 3: SL, a quarter period before the rising edge
        set pins, 1             ; 4: MA rises (the first time: LAT)
        mov x, isr              ; 5
        jmp !x strl             ; 6: the ACK, a 0: now the start bit
        jmp y-- ackl            ; 7
        jmp noans               ; no ACK in time
strl:   jmp y-- strt            ; 7
        jmp noans               ; no start bit in time
strt:   set pins, 0             ; 0
        mov isr, null [1]       ; 1..2
        in pins, 1              ; 3
        set pins, 1             ; 4
        mov x, isr              ; 5
        jmp !x strl             ; 6: still 0: the slave is busy
        out y, 6                ; 7: the start bit: N-1 data channel bits to come
        set pins, 0             ; 0: the CDS bit
        mov isr, null           ; 1: the start bit dropped
        set x, 5                ; 2: six CRC bits after the data
        in pins, 1              ; 3: CDS, the first bit to the host
        set pins, 1             ; 4
        mov crc, null [2]       ; 5..7: the CRC from the first data bit
data:   set pins, 0 [2]         ; 0..2
        in pins, 1              ; 3: a data bit; each 16 go to the host
        set pins, 1 [2]         ; 4..6
        jmp y-- data            ; 7
cbit:   set pins, 0 [2]         ; 0..2
        in pins, 1              ; 3: a CRC bit, as sent
        set pins, 1 [2]         ; 4..6: after the sixth (STP), MA stays high: CDM 0
        jmp x-- cbit            ; 7
        mov x, crc              ; 0x10 if the CRC is right
        set y, 16
        in null, 1              ; the frame was read
        jmp x!=y wrong
        in null, 1              ; and its CRC is right
        jmp done
wrong:  set y, 1
        in y, 1                 ; or wrong
done:   push                    ; the bits left over
        jmp next
noans:  set x, 0                ; no ACK or no start bit
        jmp fill
notready: set x, 1              ; the timeout vector: SL stayed low
fill:   mov isr, null
        out y, 6                ; N-1
        in null, 7              ; no CDS, no CRC
zero:   in null, 1              ; and no data
        jmp y-- zero
        set y, 1
        in y, 1                 ; the frame was not read
        in x, 1                 ; and why
        push
        jmp next
|}
;;

let bissc_master_notready = Asm.label bissc_master "notready"

let bissc_master_config ~clkdiv ~ready =
  { Isa.Thread_config.default with
    set_base = 0
  ; set_count = 1
  ; in_base = 1
  ; threshold = 16
  ; in_msb_first = true
  ; autopush = true
  ; crc_poly = 0x30
  ; crc_init = 0
  ; crc_in = true
  ; timeout_vector = bissc_master_notready
  ; timeout = ready
  ; clkdiv
  }
;;

(* A frame's TX word for [bissc_master]: [bits] in the data channel, the
   flags included, and the header's limit in clocks. *)
let bissc_master_words ~bits ~limit =
  assert (bits >= 3 && bits <= 54 && limit >= 3 && limit < 1024);
  ((bits - 1) lsl 10) lor limit
;;

(* BiSS-C, the slave's side: an encoder, on thread 1 beside [bissc_master]
   (see there for the frame), with pins of its own. It changes SLO one
   clock tick after it sees each rising edge of MA: the ACK at the second,
   the start bit at the third (its processing time is the least BiSS
   allows, two periods), CDS (0) at the fourth, then the data channel the
   host gave, and the CRC, made on the CRC register from the bits OUT sends
   and read inverted, its first bit in bit 0. Then the stop bit, a 0, at
   every rising edge after that. Every wait for an edge after the first is
   a [wait ... timeout]: when MA has not changed for the timeout, at the end
   of a frame or in the middle of one the master gave up, the wait goes to
   [frame], where the slave takes the host's next answer and then sets SLO
   high, ready. So SLO stays low after a frame until the host has given the
   next answer: a master waits for it. CDM is not read.

   Pins: P2 = MA, an input; P3 = SLO, push-pull. Config:
   [bissc_slave_config]: out_base 3, set_base 3, set_count 1; threshold 16;
   out most significant bit first; crc_poly 0x30, crc_init 0, crc_invert;
   timeout_vector [bissc_slave_frame], timeout: the BiSS timeout, 12.5 to
   40 us, in ticks. A tick should be a clock cycle (CLKDIV 1): the slave
   must answer within the master's three quarters of a period.

   Host protocol: TX: first, once, the number of bits in the data channel
   less one (N - 1, the flags included, up to 53). Then for each frame
   ([bissc_slave_words]) the data channel's N bits, most significant first,
   16 to a word from bit 15, the last word padded with 0s: the position,
   then the error bit and the warning bit, 1 for none. The first word is
   taken before SLO goes high, the others during the frame, so the host
   gives a frame's words together. *)
let bissc_slave =
  {|
        set pins, 0             ; not ready
        pull                    ; N-1
        mov x, osr
frame:  set pins, 0             ; the timeout vector: SLO low until there is an answer
        pull                    ; the next answer's first word
        set pins, 1             ; ready
        wait 0 pin 2            ; the master's first falling edge, whenever it comes
        wait 1 pin 2 timeout    ; LAT: the answer given is the one latched
        wait 0 pin 2 timeout
        wait 1 pin 2 timeout
        set pins, 0             ; the ACK
        mov y, x
        mov crc, null
        wait 0 pin 2 timeout
        wait 1 pin 2 timeout
        set pins, 1             ; the start bit
        wait 0 pin 2 timeout
        wait 1 pin 2 timeout
        set pins, 0             ; CDS, 0
bit:    wait 0 pin 2 timeout
        wait 1 pin 2 timeout
        out pins, 1             ; a data bit, into the CRC
        jmp !y csum
        jmp y-- more
more:   jmp !osre bit
        pull                    ; the next 16 bits
        jmp bit
csum:   mov isr, crc            ; the CRC, inverted, its first bit in bit 0
        set y, 5
cbit:   wait 0 pin 2 timeout
        wait 1 pin 2 timeout
        mov pins, isr           ; a CRC bit
        in null, 1              ; the next to bit 0
        jmp y-- cbit
stop:   wait 0 pin 2 timeout
        wait 1 pin 2 timeout
        set pins, 0             ; the stop bit, held until the timeout
        jmp stop
|}
;;

let bissc_slave_frame = Asm.label bissc_slave "frame"

let bissc_slave_config ~clkdiv ~timeout =
  { Isa.Thread_config.default with
    out_base = 3
  ; set_base = 3
  ; set_count = 1
  ; threshold = 16
  ; out_msb_first = true
  ; crc_poly = 0x30
  ; crc_init = 0
  ; crc_invert = true
  ; timeout_vector = bissc_slave_frame
  ; timeout
  ; clkdiv
  }
;;

(* A frame's TX words for [bissc_slave]: [bits] of position, then the
   error and warning bits (active low on the line), 16 to a word from bit
   15. *)
let bissc_slave_words ~bits ~position ~error ~warning =
  assert (bits >= 1 && bits <= 52 && position >= 0 && position < 1 lsl bits);
  let n = bits + 2 in
  let v = (position lsl 2) lor (Bool.to_int (not error) lsl 1) lor Bool.to_int (not warning) in
  List.init ((n + 15) / 16) ~f:(fun i ->
    let shift = n - (16 * (i + 1)) in
    (if shift >= 0 then v lsr shift else v lsl -shift) land 0xFFFF)
;;

(* TI's HDQ, the single wire of battery fuel gauges such as the bq27000
   (the HDQ part of the bq27000/bq27200 pair), from TI's data sheet
   (SLUS556D, "Communicating With the bq27000" and the HDQ timing table)
   and application report SLUA408A ("HDQ Communication Basics"). The chip
   can be both ends at once: the host ([hdq_host], thread 0, P0) and a
   gauge ([hdq_gauge], thread 1, P1), both open-drain on a wire pulled up,
   idle high. On a board P0 and P1 are the same wire, or each goes to a
   bus of its own.

   Every exchange is the host's. It holds the line low for a break (190 us
   or more) and lets it go for the break recovery (40 us or more), which
   puts the gauge's HDQ engine back to the start of a command; TI advises
   a break before every command. Then the command byte, least significant
   bit first: a 7-bit register address and in bit 7 the R/W bit, 1 for a
   write. Each bit is a cell that begins with the line pulled low: a 1 is
   let go within 50 us, a 0 held 86 to 145 us, and the next cell begins
   190 us or more after this one began. After a write command the host
   sends the data byte the same way. After a read command the gauge
   answers with the register's byte in the same code, its first fall 190
   to 320 us after the fall of the R/W bit (SLUA408A: measured from that
   fall, so it includes the R/W bit's own cell): the gauge's 1 is 32 to
   50 us low, its 0 80 to 145 us, its cells 190 to 250 us.

   A tick is 5 us (CLKDIV 200 at 40 MHz, 50 at 10 MHz, 5 at 1 MHz). The
   host's times are whole ticks well inside those windows: the break 250
   us (50 ticks) and its recovery 60 (12), a 1 40 us low (8), a 0 115 (23),
   every cell 210 (42); the gauge sends with the same 1, 0 and cell. Both
   read a bit 13 ticks (65 us) after its fall, when any 1 (50 us at most)
   has ended and no 0 (80 us at least) has.

   The host, [hdq_host]. It sends the break, the command and a write's
   data; for a read it reads the gauge's byte, waiting up to 255 us
   ([timeout] 50 ticks) for each of its falls, and leaves the line quiet
   200 us after the byte, so that the gauge's last cell (250 us at most)
   is over before the next break. A gauge that does not answer is timed
   out: the host is then given 0xFFFF and, as TI says a host should, its
   next command begins with a break.

   Pins: P0 = HDQ, open-drain. Config: [hdq_host_config]: out_base 0,
   set_base 0, in_base 0; threshold 16; least significant bit first both
   ways; timeout 50 ticks (255 us) to [hdq_host_none].

   Host protocol ([hdq_host_words]):
     TX : one word a command: bits 7-0 the command byte (the address in
          bits 6-0, bit 7 set for a write), bits 15-8 a write's data.
     RX : for each read, the byte read, or 0xFFFF if the gauge did not
          answer. A write gives nothing. *)
let hdq_host =
  {|
next:   pull                    ; a command
        set pins, 0             ; 0: the break, 250 us low
        mov x, null [1]         ; 1..2: X 0 until the R/W bit
        set y, 22               ; 3
bl:     jmp y-- bl [1]          ; 4..49
        set pins, 1 [9]         ; 50..59: the break recovery, 60 us
        set y, 6                ; 60: seven address bits
        jmp bit                 ; 61
rw:     set pins, 0 [6]         ; 0..6: the R/W bit
        out x, 1                ; 7: bit 7 of the command, 1 for a write
        mov pins, x [14]        ; 8..22: a 1 lets go at 40 us
        set pins, 1 [14]        ; 23..37: a 0 at 115 us
        set y, 7                ; 38: eight bits of data, either way
        jmp !x read [2]         ; 39..41: a read: the gauge answers
bit:    set pins, 0 [7]         ; 0..7: every bit begins with the line low
        out pins, 1 [14]        ; 8..22: a 1 lets go at 40 us; a 0 holds on
        set pins, 1 [15]        ; 23..38: and lets go at 115 us
        jmp !y last             ; 39
        jmp y-- bit [1]         ; 40..41: cells of 210 us
last:   jmp !x rw [1]           ; 40..41: the address has gone: the R/W bit
        jmp next                ; a write's data has gone
read:   mov isr, null
rb:     wait 0 pin 0 timeout    ; the gauge's bit; none within 255 us: [none]
        nop [10]
        in pins, 1              ; 65 us after its fall: high for a 1
        wait 1 pin 0 timeout    ; its end
        jmp y-- rb
        push                    ; the byte
idle:   set y, 19
il:     jmp y-- il [1]          ; 200 us quiet: the gauge's last cell (250 us at most) is over
        jmp next
none:   mov x, null             ; the timeout vector: no answer
        not x
        in x, 16
        push                    ; 0xFFFF
        jmp idle
|}
;;

let hdq_host_none = Asm.label hdq_host "none"

(* A tick of 5 us: [clkdiv] is the clock over 200 kHz. *)
let hdq_host_config ~clkdiv =
  { Isa.Thread_config.default with
    out_base = 0
  ; set_base = 0
  ; in_base = 0
  ; threshold = 16
  ; timeout = 50
  ; timeout_vector = hdq_host_none
  ; clkdiv
  }
;;

(* The host's TX word for one command: a read of [address], or a write
   of [data] there. *)
let hdq_host_words ?data address =
  assert (address >= 0 && address < 128);
  match data with
  | None -> address
  | Some d ->
    assert (d >= 0 && d < 256);
    (d lsl 8) lor 0x80 lor address
;;

(* A fuel gauge on HDQ ([hdq_host] describes the wire), [hdq_gauge],
   thread 1, P1, open-drain. Its registers (128 bytes, addresses 0x00 to
   0x7F) are kept by its driver, not on the chip: a thread holds four
   16-bit registers, and HDQ gives a gauge 320 us to answer, which a
   driver can meet with a word ready in its FIFO. So the gauge asks early:
   once a command's seven address bits are in, and while its R/W bit is
   still to come, it gives the driver the address, and the driver gives
   back that register, the address in bits 7-0 as a tag and the value in
   bits 15-8. If the R/W bit says read, the gauge answers 300 us after
   that bit's fall with the value, if the reply has come by 250 us and
   its tag is this command's; otherwise it does not answer at all, which
   a host takes as a timeout. For a write it reads the data byte and gives
   the driver the command byte and the data, and the driver stores it.

   A thread cannot wait on its TX FIFO with a timeout, but with autopull
   an OUT that empties the OSR takes a word only if one is there: so
   [mov osr, null] then [out null, 16] then [jmp !osre] looks for the
   reply without stopping. Every reply that does not reach a read (the
   reply to a write's address, or one that came too late) is thrown away
   after the next break or write, two at most, the same way.

   It reads each bit 65 us after its fall, as the host does, and a line
   held low 170 us after a fall is a break, whatever came before:
   [wait 1 pin 1 timeout] goes to [hdq_gauge_brk]. It answers only TI's
   HDQ8 commands (an address byte, one byte of data), and it does not
   look at the line while it answers. Times in the comments, s+n, are n
   ticks after the tick it saw the fall in, which is a tick after the
   host made it.

   Pins: P1 = HDQ, open-drain, read on P1. Config: [hdq_gauge_config]:
   out_base 1, set_base 1, in_base 1; threshold 16; least significant bit
   first both ways; autopull; timeout 15 ticks to [hdq_gauge_brk]; CLKDIV
   as the host's.

   Gauge protocol ([hdq_gauge_reply]):
     RX : the address of every command, bits 6-0, as soon as it is in;
          and for each write, the command byte in bits 7-0 (bit 7 set)
          and the data in bits 15-8.
     TX : for each address, the reply: the address in bits 7-0, the
          register in bits 15-8, within about 300 us. *)
let hdq_gauge =
  {|
brk:    set y, 1                ; the timeout vector, a break: two replies
dr:     mov osr, null           ; that came too late, if any, thrown away
        out null, 16            ; (the OSR emptied takes a word if one waits)
        jmp y-- dr
        wait 1 pin 1            ; the end of the break
cmd:    mov isr, null
        set y, 6                ; seven address bits
ab:     wait 0 pin 1            ; s: each bit's fall
        nop [10]                ; s+1..s+11
        in pins, 1              ; s+12: 65 us after it: high for a 1
        nop [3]                 ; s+13..s+16
        wait 1 pin 1 timeout    ; s+17: still low at s+32 (170 us): a break
        jmp y-- ab
        in null, 9              ; the address, in bits 6-0
        mov y, isr              ; Y: the address, the reply's tag
        push                    ; to the driver, which replies with the register
        in y, 7                 ; the command byte again, from the address
        wait 0 pin 1            ; s: the R/W bit
        nop [10]                ; s+1..s+11
        in pins, 1              ; s+12
        mov x, pins             ; s+13
        mov osr, y              ; s+14: the tag kept aside
        set y, 2                ; s+15
        and x, y                ; s+16: P1
        mov y, osr              ; s+17
        jmp !x read             ; s+18: low: a read
        set x, 7                ; a write: eight bits of data
db:     wait 0 pin 1            ; s
        nop [10]
        in pins, 1              ; s+12
        nop [3]
        wait 1 pin 1 timeout    ; s+17
        jmp x-- db
        push                    ; the data in bits 15-8, the command in 7-0
        jmp brk                 ; and the reply to its address thrown away
read:   nop [9]                 ; s+19..s+28
        wait 1 pin 1 timeout    ; s+29: the R/W bit is over; still low: a break
        set x, 3                ; s+30: four looks
poll:   mov osr, null           ; s+31+5i
        out null, 16            ; s+32+5i: autopull takes the reply if it is there
        jmp !osre got           ; s+33+5i
        jmp x-- poll [1]
        jmp cmd                 ; no reply by 250 us: no answer
got:    mov isr, x              ; s+34+5i: the count kept
        out x, 8                ; the reply's tag
        jmp x!=y cmd            ; another command's: no answer
        mov x, isr
wt:     jmp x-- wt [4]          ; s+38+5i..s+57: the looks not taken
        set y, 7                ; s+58
sb:     set pins, 0 [7]         ; s+59: 300 us after the R/W bit's fall
        out pins, 1 [14]        ; 8..22: a 1 lets go at 40 us
        set pins, 1 [15]        ; 23..38: a 0 at 115 us
        jmp y-- sb [2]          ; 39..41: cells of 210 us
        jmp cmd
|}
;;

let hdq_gauge_brk = Asm.label hdq_gauge "brk"

let hdq_gauge_config ~clkdiv =
  { Isa.Thread_config.default with
    out_base = 1
  ; set_base = 1
  ; in_base = 1
  ; threshold = 16
  ; autopull = true
  ; timeout = 15
  ; timeout_vector = hdq_gauge_brk
  ; clkdiv
  }
;;

(* The gauge driver's reply to an address: the register's value. *)
let hdq_gauge_reply ~address value =
  assert (address >= 0 && address < 128 && value >= 0 && value < 256);
  (value lsl 8) lor address
;;

(* SVI2, the serial VID interface 2.0 of AMD processors: the bus on which a
   processor (the master) sets the voltages of its voltage regulator (the
   slave) and the regulator reports back. Three wires: SVC, the clock,
   always from the processor; SVD, data, open-drain, from the processor,
   which the regulator holds low to acknowledge; SVT, telemetry, from the
   regulator. The chip can be both ends at once, on four threads:
   [svi2_cpu] (thread 0) makes the clock and sends commands,
   [svi2_cpu_svt] (thread 1) reads the telemetry, [svi2_vr] (thread 2)
   takes and acknowledges commands, and [svi2_vr_svt] (thread 3) sends
   telemetry. Each end has pins of its own, so a chip can also be one end
   only; on one chip the two ends are joined outside.

   SVD works as I2C does. A command is a START (SVD falls while SVC is
   high), 27 bits, each read by the regulator as SVC rises, and a STOP
   (SVD rises while SVC is high); SVD changes only while SVC is low,
   except at START and STOP. The 27 bits are three bytes, most
   significant bit first, each followed by an ACK bit in which the
   processor lets SVD go and the regulator holds it low if it takes the
   byte. After the third ACK the processor holds SVD low through one more
   clock and then makes the STOP. Byte 1 is the fixed 11000, the VDD1
   select bit, the VDD2 select bit and a 0; byte 2 is PSI0_L and VID bits
   7-1; byte 3 is VID bit 0, PSI1_L, TFN (telemetry control), the
   load-line slope trim (3 bits) and the offset trim (2 bits). The VID
   sets the voltage of the domains selected: 1.55 V less 6.25 mV for each
   step, 0xF8 to 0xFF off. A regulator acts on a command only after its
   STOP.

   SVT is framed the same way, with the regulator driving it: START, the
   bits, one more clock with SVT low, STOP. A telemetry report is 20 bits:
   2 for its type (00 voltage and current of VDD1, 01 the same of VDD2, 11
   both voltages), then a 9-bit voltage, then 11 more bits (a 0 and an
   8-bit current, or the other domain's voltage). Two bits, 10, are
   instead VOTF complete: the regulator has reached the voltage it was
   last given. SVC runs all the time, so the regulator can report
   whenever it has something; the two wires are read independently, and
   a report may be sent while a command is.

   [svi2_cpu] makes SVC from side-set, a period of 16 ticks, low for 8
   and high for 8 (ticks 0-7 and 8-15 in the comments). It changes SVD at
   tick 2, and makes START and STOP at tick 12. While it has no command it
   looks once a period for one: autopull refills the OSR when an OUT
   empties it, if the host has given a word, and [jmp !osre] tells which;
   so it never waits on the FIFO and the clock never stops. It builds
   byte 1 in the ISR from the fixed bits and the host's two select bits,
   sends the three bytes from the OSR, and reads each ACK bit at tick 10.
   It gives the host the three ACK bits, and the clock stops while the
   RX FIFO is full: the host must take them. The domain word starts a
   command only when the second word follows: the bus is quiet until it
   comes.

   [svi2_vr], the regulator's side, finds a START (SVD falling with SVC
   high), reads every bit as SVC rises, and holds SVD low from the
   falling edge before an ACK bit to the falling edge after it. It does
   not acknowledge byte 1 unless the fixed bits are 11000 and the last bit
   is 0, and then leaves the command alone; bytes 2 and 3 it always
   acknowledges. It hands the host a command only after the clock with
   SVD low and the STOP; anything else it drops, and looks for the next
   START. Two commands fill its RX FIFO, and while it is full the thread
   waits and misses commands: the host must take them promptly.

   [svi2_vr_svt] sends the reports the host gives it: START just after a
   rising edge of SVC, each bit just after a falling edge, then the clock
   with SVT low, and STOP just after the next rising edge; then a clock
   with SVT high before the next START, so that the reader has time to
   hand its report over. SVT stays high while the host gives nothing.
   [svi2_cpu_svt] finds a START on SVT (SVT falling with SVC high), reads
   each bit as SVC rises, reads 18 more bits or none by the first two,
   and gives the host a report only after the clock with SVT low and a
   STOP. It reads SVC from thread 0's own pin. Two reports fill its RX
   FIFO, and while it is full the thread waits and misses reports: the
   host must take them promptly.

   The regulator's two threads follow SVC as they see it, through the
   input synchroniser; they keep up with the processor's clock at any
   CLKDIV, 1 included (sim/test_svi2.ml runs them at 1 to 6 and 10). A
   tick of 125 ns (CLKDIV 5 at 40 MHz) is SVC at 500 kHz; regulators take
   SVC from 100 kHz to tens of MHz.

   Pins: the processor: P0 = SVC (push-pull), P1 = SVD (open-drain), P2 =
   SVT (input). The regulator: P3 = SVC (input), P4 = SVD (open-drain), P5
   = SVT (push-pull). Joined: P0 to P3, P1 to P4, P5 to P2. The lines are
   at the processor's I/O voltage, not the chip's: use level shifters.
   Config: [svi2_cpu_config], [svi2_cpu_svt_config], [svi2_vr_config],
   [svi2_vr_svt_config], all with the same CLKDIV, started together.

   Host protocol: thread 0: TX two words a command ([svi2_cpu_words]): the
   select bits (bit 1 VDD1, bit 0 VDD2), then byte 2 in bits 15-8 and byte
   3 in bits 7-0; RX one word a command, the three ACK bits (bit 2 the
   first), 1 where SVD was not held: 0 is every byte acknowledged.
   Thread 2: RX two words a command taken: byte 1, then bytes 2 and 3.
   Thread 3: TX a report ([svi2_report_words]): its bits 19-4, then its
   bits 3-0; or the one word 0x8000 for VOTF complete. Thread 1: RX the
   same, a report read (two words) or VOTF complete (0x8000). *)
let svi2_cpu =
  {|
        .side_set 1
        set pins, 1     side 1 [7]    ; SVD let go, SVC high
idle:   mov osr, null   side 0 [3]    ; 0..3: SVC low
        out null, 16    side 0 [3]    ; 4..7: the OSR emptied: autopull takes a word if there is one
        jmp !osre first side 1 [3]    ; 8..11: SVC high
        jmp idle        side 1 [3]    ; 12..15
first:  mov x, osr      side 1        ; 12: the select bits
        set y, 24       side 1        ; 13: 0b11000
        mov isr, null   side 1        ; 14
        in y, 5         side 1        ; 15
        in x, 2         side 0        ; 0: VDD1, then VDD2
        in null, 9      side 0        ; 1: then a 0: byte 1, in bits 15-8
        mov y, isr      side 0        ; 2
        mov isr, null   side 0 [4]    ; 3..7: the ACK bits go here
        nop             side 1 [7]    ; 8..15
second: mov osr, null   side 0 [3]    ; 0..3
        out null, 16    side 0 [3]    ; 4..7: bytes 2 and 3, if they have come
        jmp !osre start side 1 [3]    ; 8..11
        jmp second      side 1 [3]    ; 12..15
start:  set pins, 0     side 1        ; 12: START: SVD falls while SVC is high
        mov x, osr      side 1        ; 13: bytes 2 and 3
        mov osr, y      side 1        ; 14: byte 1
        set y, 7        side 1        ; 15
b1:     nop             side 0 [1]    ; 0..1
        out pins, 1     side 0 [5]    ; 2..7: the bit; a 1 lets SVD go
        jmp y-- b1      side 1 [7]    ; 8..15: read as SVC rises
        nop             side 0 [1]    ; 0..1
        set pins, 1     side 0 [5]    ; 2..7: SVD let go for the ACK bit
        nop             side 1 [1]    ; 8..9
        in pins, 1      side 1        ; 10: 0 if the regulator holds it
        mov osr, x      side 1        ; 11: byte 2
        set y, 7        side 1 [3]    ; 12..15
b2:     nop             side 0 [1]
        out pins, 1     side 0 [5]
        jmp y-- b2      side 1 [7]
        nop             side 0 [1]
        set pins, 1     side 0 [5]
        nop             side 1 [1]
        in pins, 1      side 1        ; 10: the second ACK
        mov osr, osr    side 1        ; 11: byte 3, on top since byte 2 went
        set y, 7        side 1 [3]
b3:     nop             side 0 [1]
        out pins, 1     side 0 [5]
        jmp y-- b3      side 1 [7]
        nop             side 0 [1]
        set pins, 1     side 0 [5]
        nop             side 1 [1]
        in pins, 1      side 1 [5]    ; 10..15: the third ACK
        nop             side 0 [1]    ; 0..1
        set pins, 0     side 0 [5]    ; 2..7: SVD low...
        nop             side 1 [3]    ; 8..11: ...through one more clock
        set pins, 1     side 1        ; 12: STOP: SVD rises while SVC is high
        push            side 1        ; 13: the ACK bits, to the host
        jmp idle        side 1 [1]    ; 14..15
|}
;;

let svi2_cpu_config ~clkdiv =
  { Isa.Thread_config.default with
    out_base = 1
  ; set_base = 1
  ; set_count = 1
  ; in_base = 1
  ; sideset_base = 0
  ; sideset_count = 1
  ; threshold = 16
  ; out_msb_first = true
  ; in_msb_first = true
  ; autopull = true
  ; clkdiv
  }
;;

(* A command's TX words for [svi2_cpu]: the domains it sets (VDD1, VDD2 or
   both), the VID, the power state bits (active low: 1 is full power), TFN,
   the load-line slope trim (3 is no change) and the offset trim (2 is no
   change). *)
let svi2_cpu_words
  ?(psi0_l = true)
  ?(psi1_l = true)
  ?(tfn = false)
  ?(load_line = 3)
  ?(offset = 2)
  ~vdd1
  ~vdd2
  vid
  =
  assert (vid >= 0 && vid < 256 && load_line >= 0 && load_line < 8 && offset >= 0 && offset < 4);
  let b = Bool.to_int in
  [ (b vdd1 lsl 1) lor b vdd2
  ; (b psi0_l lsl 15)
    lor ((vid lsr 1) lsl 8)
    lor ((vid land 1) lsl 7)
    lor (b psi1_l lsl 6)
    lor (b tfn lsl 5)
    lor (load_line lsl 2)
    lor offset
  ]
;;

(* The processor's telemetry reader: see [svi2_cpu]. X and Y are scratch;
   the ISR takes the bits; the OSR keeps bits 19-4 of a report while bits
   3-0 come, and is empty otherwise, which tells the two kinds apart at the
   end. *)
let svi2_cpu_svt =
  {|
hunt:   wait 1 pin 2            ; SVT idle (high)
        wait 0 pin 2            ; SVT falls...
        mov x, pins
        set y, 1                ; ...while SVC (P0) is high: START
        and x, y
        jmp !x hunt
        mov isr, null
        out null, 16            ; the OSR empty: nothing kept yet
        set y, 1                ; the first two bits
two:    wait 0 pin 0
        wait 1 pin 0            ; SVC rises: a bit
        in pins, 1
        jmp y-- two
        mov x, isr
        set y, 2
        jmp x!=y long
        in null, 14             ; 10: VOTF complete, 0x8000
        jmp end
long:   wait 0 pin 0            ; a report: bits 17-4
        wait 1 pin 0
        in pins, 1
        jmp !isrf long
        mov osr, isr            ; bits 19-4, kept
        mov isr, null
        set y, 3
low4:   wait 0 pin 0            ; bits 3-0
        wait 1 pin 0
        in pins, 1
        jmp y-- low4
end:    wait 0 pin 0            ; one more clock...
        wait 1 pin 0
        mov x, pins
        set y, 4                ; ...with SVT (P2) low
        and x, y
        jmp !x low
        jmp hunt
low:    wait 1 pin 2            ; SVT rises...
        mov x, pins
        set y, 1
        and x, y
        jmp !x hunt             ; ...while SVC is high: STOP
        jmp !osre both
        push                    ; VOTF complete
        jmp hunt
both:   mov x, isr              ; bits 3-0
        mov isr, null
        mov y, osr
        in y, 16
        push                    ; bits 19-4
        in x, 4
        push                    ; bits 3-0
        jmp hunt
|}
;;

let svi2_cpu_svt_config ~clkdiv =
  { Isa.Thread_config.default with in_base = 2; threshold = 16; in_msb_first = true; clkdiv }
;;

(* The regulator's command receiver: see [svi2_cpu]. Y counts bits and
   holds masks for [mov x, pins]: 8 is SVC (P3), 16 SVD (P4). The ISR
   takes the bits, 16 of bytes 2 and 3 filling it; the OSR keeps byte 1. *)
let svi2_vr =
  {|
hunt:   wait 1 pin 4            ; SVD let go
        wait 0 pin 4            ; SVD falls...
        mov x, pins
        set y, 8                ; ...while SVC (P3) is high: START
        and x, y
        jmp !x hunt
        mov isr, null
        set y, 4                ; the fixed bits: 5
pre:    wait 0 pin 3
        wait 1 pin 3            ; SVC rises: a bit
        in pins, 1
        jmp y-- pre
        mov x, isr
        set y, 24               ; 0b11000
        jmp x!=y hunt           ; not a command: no ACK
        set y, 2                ; VDD1, VDD2 and the 0
dom:    wait 0 pin 3
        wait 1 pin 3
        in pins, 1
        jmp y-- dom
        mov x, isr
        set y, 1
        and x, y
        jmp !x good
        jmp hunt                ; the last bit of byte 1 is not 0: no ACK
good:   mov osr, isr            ; byte 1, kept
        mov isr, null
        jmp ack
byte:   set y, 7                ; bytes 2 and 3
bits:   wait 0 pin 3
        wait 1 pin 3
        in pins, 1
        jmp y-- bits
ack:    wait 0 pin 3            ; SVC falls: the ACK bit comes
        set pins, 0             ; SVD held low: ACK
        wait 1 pin 3            ; read as SVC rises
        wait 0 pin 3
        set pins, 1             ; let go as SVC falls
        jmp !isrf byte          ; 16 bits in: bytes 2 and 3 have come
        wait 1 pin 3            ; one more clock...
        mov x, pins
        set y, 16               ; ...with SVD (P4) low
        and x, y
        jmp !x low
        jmp hunt
low:    wait 1 pin 4            ; SVD rises...
        mov x, pins
        set y, 8
        and x, y
        jmp !x hunt             ; ...while SVC is high: STOP
        mov x, isr              ; bytes 2 and 3
        mov isr, null
        mov y, osr
        in y, 8
        push                    ; byte 1
        in x, 16
        push                    ; bytes 2 and 3
        jmp hunt
|}
;;

let svi2_vr_config ~clkdiv =
  { Isa.Thread_config.default with
    set_base = 4
  ; set_count = 1
  ; in_base = 4
  ; threshold = 16
  ; in_msb_first = true
  ; clkdiv
  }
;;

(* The regulator's telemetry sender: see [svi2_cpu]. Y counts bits; X
   keeps bits 3-0 of a report while bits 19-4 go out of the OSR; the ISR's
   count says whether those 4 are still to come (full) or not. *)
let svi2_vr_svt =
  {|
next:   pull                    ; bits 19-4 of a report, or 0x8000
        mov isr, osr
        out x, 2
        set y, 2
        mov osr, isr
        jmp x!=y long
        set y, 1                ; 10: VOTF complete, 2 bits
        jmp go
long:   pull                    ; bits 3-0
        mov x, osr
        mov osr, isr            ; bits 19-4 to send first
        in null, 16             ; the ISR full: 4 bits to follow
        set y, 15
go:     wait 0 pin 3
        wait 1 pin 3            ; SVC (P3) rises...
        set pins, 0             ; ...START: SVT falls while it is high
bit:    wait 0 pin 3            ; SVC falls
        nop [1]
        out pins, 1             ; the bit, while SVC is low
        jmp y-- rise
        jmp !isrf last
        mov isr, null           ; bits 3-0 next
        mov osr, x
        out null, 12
        set y, 3
rise:   wait 1 pin 3            ; read as SVC rises
        jmp bit
last:   wait 1 pin 3
        wait 0 pin 3
        nop [1]
        set pins, 0             ; SVT low...
        wait 1 pin 3            ; ...through one more clock
        set pins, 1             ; STOP: SVT rises while SVC is high
        wait 0 pin 3
        wait 1 pin 3            ; and a clock with SVT idle
        jmp next
|}
;;

let svi2_vr_svt_config ~clkdiv =
  { Isa.Thread_config.default with
    out_base = 5
  ; set_base = 5
  ; set_count = 1
  ; threshold = 16
  ; out_msb_first = true
  ; clkdiv
  }
;;

(* A telemetry report's TX words for [svi2_vr_svt]: its 20 bits, given as
   bits 19-4 and bits 3-0. *)
let svi2_report_words report =
  assert (report >= 0 && report < 1 lsl 20 && report lsr 18 <> 2);
  [ report lsr 4; report land 0xF ]
;;

(* The 20 bits of a report: voltage and current of VDD1 (type 0) or VDD2
   (type 1), each a 9-bit voltage code and an 8-bit current. *)
let svi2_report ~vdd2 ~voltage ~current =
  assert (voltage >= 0 && voltage < 512 && current >= 0 && current < 256);
  (Bool.to_int vdd2 lsl 18) lor (voltage lsl 9) lor current
;;

(* Both voltages (type 3). *)
let svi2_report_voltages ~vdd1 ~vdd2 =
  assert (vdd1 >= 0 && vdd1 < 512 && vdd2 >= 0 && vdd2 < 512);
  (3 lsl 18) lor (vdd1 lsl 9) lor vdd2
;;

let svi2_votf = 0x8000

(* RVSWD, the two-wire debug interface of WCH's CH32V RISC-V
   microcontrollers: a debug probe reads and writes the registers of the
   chip's debug module (the RISC-V debug spec's DMI: a 7-bit address and 32
   bits of data) over SWCLK, a clock always from the probe, and SWDIO, a
   data line both ends drive, open-drain with a pull-up. WCH publishes no
   description of it. The framing here is the one in the bit-banged probe
   of ch32fun's minichlink (cnlohr/ch32fun, funprog/funprog_rvswdio.h, as
   cnlohr/esp32s2-cookbook implements it in bitbang_rvswdio_esp32s2.h:
   MCFWriteReg32 and MCFReadReg32 in mode 2, the one it uses for the
   CH32V20x and CH32V30x), which its authors worked out from the chips and
   from perigoso's sigrok decoder for RVSWD; that decoder names the same 52
   bits. The chip can be both ends at once, on four threads: [rvswd_probe]
   (thread 0) makes the clock and sends reads and writes, [rvswd_probe_rx]
   (thread 1) reads a read's answer, [rvswd_dm] (thread 2) is the debug
   module's side that takes writes and tells its host of reads, and
   [rvswd_dm_reply] (thread 3) answers reads. Each end has pins of its
   own, so the chip can also be one end only, to a real probe or a real
   chip.

   Idle, both lines are high. A frame is a START (SWDIO falls while SWCLK
   is high), 52 bits, one more clock with SWDIO low and a STOP (SWDIO rises
   while SWCLK is high). Otherwise SWDIO changes only while SWCLK is low,
   and a bit is its level as SWCLK rises. The bits, most significant
   first: 0-6 the address and 7 the op (1 write, 0 read), from the probe;
   8 their parity, even (the nine bits have an even number of ones); 9-11
   with SWDIO let go by both ends (ch32fun reads them and ignores them, so
   here they are left to the pull-up and read 1); 12 and 13, 0 from the
   probe; 14-45 the data, from the probe in a write and from the target in
   a read; 46 the data's parity, even, from the same end; 47-49 let go
   again; 50 a 1 and 51 a 0 from the probe. The CH32V103's longer frame
   (84 bits, the target echoing the address and giving a status) is not
   done.

   [rvswd_probe] makes SWCLK from side-set, a bit 16 ticks, low for 8 and
   high for 8 (ticks 0-7 and 8-15 in the comments): it changes SWDIO at
   tick 1, and makes START 4 ticks before the first fall and STOP 4 ticks
   after the last rise. It waits for a header word; a write's two data
   words it takes before the START, so a frame never stops half way. The
   parities come from the CRC register (polynomial 1: bit 0 is the parity
   of the bits OUT has sent), over what it means to send. In a read it
   lets SWDIO go from bit 14 to bit 50 and reads nothing itself:
   [rvswd_probe_rx] follows the frame on the probe's own pins (SWCLK as it
   is driven, SWDIO through the input synchroniser), skips writes, reads
   bits 14-46 of each read as SWCLK rises, and checks their parity on its
   CRC register, which follows IN.

   [rvswd_dm] and [rvswd_dm_reply] follow SWCLK through the input
   synchroniser and check the header's parity; a frame with it wrong they
   leave alone. [rvswd_dm] tells its host of each read as soon as the
   parity bit is in, and gives it a write only after the data's parity
   checks, the clock before STOP has SWDIO low and the STOP comes; any
   other write it drops. [rvswd_dm_reply] answers a read from the replies
   its host loads, an address and a value each, taken one a read in the
   order loaded: if the reply is for the address read it puts the value on
   SWDIO, a bit just after each fall of SWCLK, then its parity, and lets
   go at bit 47; a reply for another address is dropped, and then, as
   with no reply loaded, SWDIO is left to the pull-up and the probe reads
   all ones with the parity wrong. Its parity is made over the value it
   means to send, so a bit that something else forces on the wire shows
   as a parity error at the probe. Each reply comes in at once from the
   TX FIFO (autopull), so a host must load a reply whole, between reads.

   Timing: [sim/test_rvswd.ml] runs all four threads at one CLKDIV from 1
   to 6 and 10. A tick of 50 ns (CLKDIV 2 at 40 MHz) is SWCLK at 1.25 MHz.
   The debug module's threads need about 16 of their ticks a period of
   SWCLK; a faster probe needs them at a smaller CLKDIV than the probe's.

   Pins: the probe: P0 = SWCLK (push-pull), P1 = SWDIO (open-drain). The
   debug module: P2 = SWCLK (input), P3 = SWDIO (open-drain). Joined: P0 to
   P2, P1 to P3, with a pull-up on SWDIO. The lines are at the target's
   I/O voltage, 3.3 V on a CH32V: use level shifters if the chip's differ.
   Config: [rvswd_probe_config], [rvswd_probe_rx_config], [rvswd_dm_config]
   and [rvswd_dm_reply_config], all with the same CLKDIV, started
   together; each thread's CRC polynomial is 1.

   Host protocol: thread 0: TX a read as one word, the address in bits
   15-9 and bits 8-0 zero; a write as three, the address in bits 15-9, bit
   8 set and bits 7-0 zero, then data bits 31-16 and 15-0
   ([rvswd_read_words], [rvswd_write_words]). Thread 1: RX three words a
   read: data bits 31-16, 15-0, then 0 if the parity was right (1 if not,
   which is also what no answer gives: 0xFFFF, 0xFFFF, 1). Thread 2: RX a
   read as one word, the nine header bits as they came (bits 8-2 the
   address, bit 1 the op, bit 0 the parity); a write as three, the
   header the same way (bit 1 set), then data bits 31-16 and 15-0. Thread
   3: TX a reply as three words, the address, then bits 31-16 and 15-0
   ([rvswd_reply_words]). Each RX FIFO holds one frame's words: the host
   must take them before the next frame ends, or the thread misses
   frames. *)
let rvswd_probe =
  {|
        .side_set 1
        set pins, 1     side 1        ; SWDIO let go, SWCLK high
idle:   pull            side 1        ; a header word
        mov x, osr      side 1        ; kept in X
        out null, 7     side 1        ; the address shifted out...
        mov y, osr      side 1        ; ...leaves the op bit on top: 0 for a read
        mov isr, null   side 1        ; the ISR empty: a write
        jmp !y read     side 1
        pull            side 1        ; a write: data bits 31-16...
        mov y, osr      side 1        ; ...in Y,
        pull            side 1        ; bits 15-0...
        mov isr, osr    side 1        ; ...in the ISR
        jmp go          side 1
read:   in null, 16     side 1        ; the ISR full: a read
go:     mov osr, x      side 1        ; the header to send
        set x, 7        side 1 [7]
        set pins, 0     side 1        ; 12: START: SWDIO falls while SWCLK is high
        mov crc, null   side 1 [2]    ; 13..15: the parity from 0
hdr:    nop             side 0        ; 0: SWCLK falls
        out pins, 1     side 0 [6]    ; 1..7: the address, then the op
        jmp x-- hdr     side 1 [7]    ; 8..15: read as SWCLK rises
        mov x, crc      side 0        ; bit 8, 0: their parity (the register stops)
        mov pins, x     side 0 [6]    ; 1..7: the parity bit
        set x, 2        side 1 [7]
rel:    nop             side 0        ; bits 9-11, 0
        set pins, 1     side 0 [6]    ; 1..7: SWDIO let go
        jmp x-- rel     side 1 [7]
        nop             side 0        ; bit 12, 0
        set pins, 0     side 0 [6]    ; 1..7: 0, for bits 12 and 13
        mov crc, null   side 1 [7]    ; the parity from 0 again, for the data
        set x, 14       side 0 [7]    ; bit 13
        mov osr, y      side 1 [6]    ; 8..14: a write's bits 31-16
        jmp !isrf wh    side 1        ; 15: the ISR not full: a write
        set x, 31       side 0        ; a read: bit 14, 0
        set pins, 1     side 0 [6]    ; 1..7: SWDIO let go for the target's bits
        nop             side 1 [7]
rd:     nop             side 0 [7]    ; bits 15-46: the target's
        jmp x-- rd      side 1 [7]
tail:   nop             side 0        ; bit 47, 0
        set pins, 1     side 0 [6]    ; 1..7: SWDIO let go, for bits 47-50
        set x, 2        side 1 [7]
t2:     nop             side 0 [7]    ; bits 48-50
        jmp x-- t2      side 1 [7]
        nop             side 0        ; bit 51, 0
        set pins, 0     side 0 [6]    ; 1..7: 0
        nop             side 1 [7]
        nop             side 0 [7]    ; one more clock, SWDIO low
        nop             side 1 [3]    ; 8..11
        set pins, 1     side 1 [3]    ; 12..15: STOP: SWDIO rises while SWCLK is high
        jmp idle        side 1 [7]
wh:     nop             side 0        ; bits 14-28: the data, from bit 31
        out pins, 1     side 0 [6]
        jmp x-- wh      side 1 [7]
        nop             side 0        ; bit 29
        out pins, 1     side 0 [6]
        mov osr, isr    side 1 [7]    ; bits 15-0
wl:     nop             side 0        ; bits 30-45
        out pins, 1     side 0 [6]
        jmp !osre wl    side 1 [7]
        mov x, crc      side 0        ; bit 46, 0: the parity of the 32 bits
        mov pins, x     side 0 [6]
        jmp tail        side 1 [7]
|}
;;

let rvswd_probe_config ~clkdiv =
  { Isa.Thread_config.default with
    out_base = 1
  ; out_count = 1
  ; set_base = 1
  ; set_count = 1
  ; sideset_base = 0
  ; sideset_count = 1
  ; threshold = 16
  ; out_msb_first = true
  ; crc_poly = 1
  ; crc_init = 0
  ; clkdiv
  }
;;

(* The probe's reader: see [rvswd_probe]. Y counts bits; the ISR takes
   them; a wait with a timeout of 0 is a test of a pin that goes back to
   [hunt] if it fails. *)
let rvswd_probe_rx =
  {|
hunt:   wait 1 pin 1            ; SWDIO high
        wait 0 pin 1            ; SWDIO falls...
        wait 1 pin 0 timeout    ; ...while SWCLK (P0) is high: START
        set y, 6
adr:    wait 0 pin 0            ; the address: 7 clocks
        wait 1 pin 0
        jmp y-- adr
        wait 0 pin 0
        wait 1 pin 0            ; bit 7, the op:
        wait 0 pin 1 timeout    ; 1 is a write: not for this thread
        set y, 5
skip:   wait 0 pin 0            ; bits 8-13
        wait 1 pin 0
        jmp y-- skip
        mov crc, null
        mov isr, null
        set y, 31
data:   wait 0 pin 0            ; bits 14-45, the target's data
        wait 1 pin 0
        in pins, 1              ; as SWCLK rises
        jmp !isrf more
        push                    ; 16 bits, to the host
more:   jmp y-- data
        wait 0 pin 0
        wait 1 pin 0
        in pins, 1              ; bit 46, the parity bit
        mov y, crc              ; 0 if the 33 bits have an even number of ones
        mov isr, null
        in y, 1
        push                    ; 0: right; 1: wrong, or no answer
        jmp hunt
|}
;;

let rvswd_probe_rx_config ~clkdiv =
  { Isa.Thread_config.default with
    in_base = 1
  ; threshold = 16
  ; in_msb_first = true
  ; timeout = 0
  ; timeout_vector = 0
  ; crc_poly = 1
  ; crc_init = 0
  ; crc_in = true
  ; clkdiv
  }
;;

(* The debug module's listener: see [rvswd_probe]. X keeps the header, the
   OSR bits 31-16 of a write and the ISR bits 15-0; Y counts, and holds the
   parity the data should have. *)
let rvswd_dm =
  {|
hunt:   wait 1 pin 3            ; SWDIO high
        wait 0 pin 3            ; SWDIO falls...
        wait 1 pin 2 timeout    ; ...while SWCLK (P2) is high: START
        mov crc, null
        mov isr, null
        set y, 8
hdr:    wait 0 pin 2            ; the address, the op and the parity bit
        wait 1 pin 2
        in pins, 1              ; each as SWCLK rises
        jmp y-- hdr
        mov y, crc
        jmp !y good             ; an even number of ones
        jmp hunt                ; odd: the frame is left alone
good:   mov x, isr              ; X: the nine bits
        set y, 2
        and y, x
        jmp !y read             ; the op
        set y, 4
gap:    wait 0 pin 2            ; a write: bits 9-13
        wait 1 pin 2
        jmp y-- gap
        mov crc, null
        set y, 15
dh:     wait 0 pin 2            ; bits 31-16
        wait 1 pin 2
        in pins, 1
        jmp y-- dh
        mov osr, isr            ; kept
        set y, 15
dl:     wait 0 pin 2            ; bits 15-0
        wait 1 pin 2
        in pins, 1
        jmp y-- dl
        mov y, crc              ; their parity
        wait 0 pin 2
        wait 1 pin 2            ; bit 46, the parity bit:
        jmp !y even
        wait 1 pin 3 timeout    ; 1, or the write is dropped
        jmp end
even:   wait 0 pin 3 timeout    ; 0, or the write is dropped
end:    set y, 4
tail:   wait 0 pin 2            ; bits 47-51
        wait 1 pin 2
        jmp y-- tail
        wait 0 pin 2
        wait 1 pin 2            ; one more clock...
        wait 0 pin 3 timeout    ; ...with SWDIO low
        wait 1 pin 3            ; SWDIO rises...
        wait 1 pin 2 timeout    ; ...while SWCLK is high: STOP
        mov y, isr              ; bits 15-0
        mov isr, null
        in x, 9
        push                    ; the header
        mov x, osr
        in x, 16
        push                    ; bits 31-16
        in y, 16
        push                    ; bits 15-0
        jmp hunt
read:   push                    ; a read: its header, at once
        jmp hunt
|}
;;

let rvswd_dm_config ~clkdiv =
  { Isa.Thread_config.default with
    in_base = 3
  ; threshold = 16
  ; in_msb_first = true
  ; timeout = 0
  ; timeout_vector = 0
  ; crc_poly = 1
  ; crc_init = 0
  ; crc_in = true
  ; clkdiv
  }
;;

(* The debug module's answers: see [rvswd_probe]. The parity it checks is
   that of the address and the parity bit, the op left out: a read's op is
   0, so that is the header's parity, and a write's is 1, so a write with
   its parity right fails the check too, and one test turns away both.
   X keeps the address read, then each bit sent; Y counts. Between frames
   the OSR is empty or holds the address of the next reply, which autopull
   brought in when the last one's value had gone. *)
let rvswd_dm_reply =
  {|
hunt:   wait 1 pin 3            ; SWDIO high
        wait 0 pin 3            ; SWDIO falls...
        wait 1 pin 2 timeout    ; ...while SWCLK (P2) is high: START
        mov crc, null
        mov isr, null
        set y, 6
adr:    wait 0 pin 2            ; the address: 7 clocks
        wait 1 pin 2
        in pins, 1
        jmp y-- adr
        mov x, isr              ; X: the address
        wait 0 pin 2
        wait 1 pin 2            ; bit 7, the op, left out:
        wait 0 pin 2
        wait 1 pin 2            ; bit 8, the parity bit
        in pins, 1
        mov y, crc              ; 0 for a read with its parity right
        jmp !y good
        jmp hunt                ; a write, or the parity wrong: left alone
good:   jmp !osre have          ; a reply's address already in the OSR
        mov osr, null           ; if not, the OSR full of nothing,
        out null, 16            ; emptied: autopull takes a word if there is one
        jmp !osre have
        jmp hunt                ; no reply: SWDIO left alone
have:   mov y, osr              ; the reply's address
        jmp x!=y wrong
        out null, 16            ; its bits 31-16 (autopull)
        set y, 4
gap:    wait 0 pin 2            ; bits 9-13
        wait 1 pin 2
        jmp y-- gap
        mov crc, null
        set y, 31
bit:    wait 0 pin 2            ; SWCLK falls:
        out x, 1                ; the next bit (autopull: bits 15-0 after 16)
        mov pins, x             ; on SWDIO
        in x, 1                 ; and into the parity
        wait 1 pin 2            ; read as SWCLK rises
        jmp y-- bit
        mov y, crc              ; the parity of the 32 bits
        wait 0 pin 2
        mov pins, y             ; bit 46: the parity bit
        wait 1 pin 2
        wait 0 pin 2
        set pins, 1             ; bit 47: SWDIO let go
        jmp hunt
wrong:  out null, 16            ; a reply for another address: dropped,
        out null, 16            ; with its value
        out null, 16
        jmp hunt
|}
;;

let rvswd_dm_reply_config ~clkdiv =
  { Isa.Thread_config.default with
    out_base = 3
  ; out_count = 1
  ; set_base = 3
  ; set_count = 1
  ; in_base = 3
  ; threshold = 16
  ; out_msb_first = true
  ; in_msb_first = true
  ; autopull = true
  ; timeout = 0
  ; timeout_vector = 0
  ; crc_poly = 1
  ; crc_init = 0
  ; crc_in = true
  ; clkdiv
  }
;;

(* A read's and a write's TX words for [rvswd_probe]. *)
let rvswd_read_words address =
  assert (address >= 0 && address < 128);
  [ address lsl 9 ]
;;

let rvswd_write_words address value =
  assert (address >= 0 && address < 128 && value >= 0 && value < 1 lsl 32);
  [ (address lsl 9) lor 0x100; value lsr 16; value land 0xFFFF ]
;;

(* A reply's TX words for [rvswd_dm_reply]. *)
let rvswd_reply_words address value =
  assert (address >= 0 && address < 128 && value >= 0 && value < 1 lsl 32);
  [ address; value lsr 16; value land 0xFFFF ]
;;

(* The nine header bits as [rvswd_dm] gives them: the address, the op (1
   for a write) and their even parity. *)
let rvswd_header address ~write =
  assert (address >= 0 && address < 128);
  let a = (address lsl 1) lor Bool.to_int write in
  (a lsl 1) lor (Int.popcount a land 1)
;;

(* KeeLoq code hopping, as the Microchip HCS300 and HCS301 encoders send
   it (data sheet DS21143): the chip computes the KeeLoq cipher itself and
   sends each code word on one pin, as pulse-width modulation for an RF or
   IR transmitter. Four threads: [keeloq_cipher] (thread 0) holds the high
   half of the cipher's state and computes each round, [keeloq_tx] (thread
   1, chained to thread 0) sends code words, [keeloq_key] (thread 2) holds
   the 64-bit key and gives one bit of it a round, and [keeloq_low]
   (thread 3) holds the low half of the state, counts the rounds and starts
   and stops the other two.

   The cipher. KeeLoq is a 32-bit nonlinear feedback shift register: with
   the state's bits t(n) .. t(n+31) at round n, the bit shifted in at the
   top is t(n+32) = NLF(t(n+31), t(n+26), t(n+20), t(n+9), t(n+1)) xor
   t(n+16) xor t(n) xor k(n mod 64), where NLF(a, b, c, d, e) is bit
   16a+8b+4c+2d+e of 0x3A5C742E and k the key, bit 0 first. The plaintext
   is t(0) .. t(31) and after 528 rounds the state t(528) .. t(559) is
   the ciphertext.

   A code word is 66 bits, sent bit 0 first: the 32-bit hopping code (the
   ciphertext), the 28-bit serial number, the four button bits S3, S0, S1,
   S2, VLOW (battery low) and RPT (a repeated transmission). The hopping
   code's plaintext is, from bit 31 down, S2 S1 S0 S3, two overflow bits,
   10 discrimination bits and the 16-bit synchronisation counter. On the
   wire, with TE the basic pulse element: a preamble of 12 high pulses of
   1 TE with 1 TE low between (23 TE), a header of 10 TE low, the 66 bits,
   each 3 TE starting with a rising edge (1 TE high and 2 TE low for a 1, 2
   TE high and 1 TE low for a 0), and a guard time of 39 TE low: 270 TE in
   all. TE is 400 us with BSL set to 00 (833 bits a second), the time used
   here; 200 and 100 us are the other settings.

   Each round the threads show each other the state on pins, all in step at
   the same CLKDIV, 36 cycles a round. [keeloq_low] puts t(n) on P1, t(n+1)
   on P2 and t(n+9) on P3; [keeloq_key] puts k(n) on P0; [keeloq_cipher]
   puts t(n+16) on P5, reads the four pins, finds t(n+20), t(n+26) and
   t(n+31) in its own half with a tree of branches that leaves the 4 bits
   of the NLF table for them, shifts those by t(n+1) and t(n+9), and adds
   up the bit, t(n+16), k(n) and t(n) in its CRC register, set up as a
   parity bit (polynomial 1). The new bit goes in at the top of its half;
   [keeloq_low] takes t(n+16) from P5 in at the top of its own. The key
   thread keeps the key in its OSR, X, Y and ISR, sends 16 bits out of the
   OSR, collects them in its CRC register (polynomial 0x80000000, which
   only shifts) and turns the four words round, so the key is the same
   after every code word. [keeloq_low] raises RUN (P4) to start the 528
   rounds, when the other two show they are ready (P5 and P0 high), and
   lowers it after; the other two leave the round at once by the TIMEOUT 0
   [wait] on it. Then [keeloq_low] sends the low half of the ciphertext a
   bit at a time on P1, and [keeloq_cipher] gives the 66 bits to
   [keeloq_tx] through the chain: the hopping code (two words), the two
   words of serial number and buttons from the host, and VLOW and RPT
   moved to bits 14 and 15. 528 rounds take 19 008 cycles, 0.48 ms at 40
   MHz, while a code word takes 108 ms: the next one is ready long before,
   and code words follow each other with exactly the guard time between.
   P0 shows the key while the cipher runs: the chip emulates an encoder's
   signal, and is not a secure place for a key.

   [keeloq_tx] has a tick of TE / 16: 25 us (CLKDIV 1000 at 40 MHz) for TE
   400 us. Between code words RF (P6) is low.

   Pins: P0 the key's bit, P1 to P3 t(n), t(n+1), t(n+9), P4 RUN, P5 t(n+16)
   (all push-pull, between the threads only), P6 RF out (push-pull).
   Config: [keeloq_cipher_config], [keeloq_tx_config], [keeloq_key_config],
   [keeloq_low_config]; threads 0, 2 and 3 at the same CLKDIV and started
   together, CHAIN on.

   Host protocol: thread 2: TX the key, once, as four words
   ([keeloq_key_words]). For each code word ([keeloq_words]): thread 0, TX
   the plaintext's bits 31-16, then the serial number's bits 15-0, then
   its bits 27-16 with S3, S0, S1, S2 in bits 12-15, then VLOW (bit 0) and
   RPT (bit 1); then thread 3, TX the plaintext's bits 15-0. The four words
   to thread 0 must all be given before the one to thread 3. *)
let keeloq_cipher =
  {|
round:  wait 1 pin 4 timeout    ; 0: RUN low: the 528 rounds are done
        mov pins, isr           ; 1: t(n+16) to P5
        mov osr, isr            ; 2
        out null, 4             ; 3
        out y, 1                ; 4: c = t(n+20)
        jmp !y c0               ; 5
        out null, 5             ; 6
        out y, 1                ; 7: b = t(n+26)
        jmp !y c1b0             ; 8
        out null, 4             ; 9
        out y, 1                ; 10: a = t(n+31)
        jmp !y c1b1a0           ; 11
        set y, 3                ; 12: the NLF table's bits for a b c = 1 1 1
        jmp nlf                 ; 13
c1b1a0: set y, 7                ; 12: 0 1 1
        jmp nlf                 ; 13
c1b0:   out null, 4             ; 9
        out y, 1                ; 10
        jmp !y c1b0a0           ; 11
        set y, 5                ; 12: 1 0 1
        jmp nlf                 ; 13
c1b0a0: set y, 2                ; 12: 0 0 1
        jmp nlf                 ; 13
c0:     out null, 5             ; 6
        out y, 1                ; 7
        jmp !y c0b0             ; 8
        out null, 4             ; 9
        out y, 1                ; 10
        jmp !y c0b1a0           ; 11
        set y, 10               ; 12: 1 1 0
        jmp nlf                 ; 13
c0b1a0: set y, 4                ; 12: 0 1 0
        jmp nlf                 ; 13
c0b0:   out null, 4             ; 9
        out y, 1                ; 10
        jmp !y c0b0a0           ; 11
        set y, 12               ; 12: 1 0 0
        jmp nlf                 ; 13
c0b0a0: set y, 14 [1]           ; 12, 13: 0 0 0
nlf:    mov osr, y              ; 14
        mov x, pins             ; 15: k(n), t(n), t(n+1), t(n+9) on P0-P3
        set y, 4                ; 16
        and y, x                ; 17
        jmp !y e0               ; 18: e = t(n+1)
        out null, 1             ; 19
        jmp e1                  ; 20
e0:     nop [1]                 ; 19, 20
e1:     set y, 8                ; 21
        and y, x                ; 22
        jmp !y d0               ; 23: d = t(n+9)
        out null, 2             ; 24
        jmp d1                  ; 25
d0:     nop [1]                 ; 24, 25
d1:     mov crc, null           ; 26: the parity of what follows
        out null, 1             ; 27: the NLF bit
        mov osr, isr
        out null, 1             ; 29: t(n+16)
        mov osr, x
        out null, 1             ; 31: k(n)
        out null, 1             ; 32: t(n)
        mov y, crc              ; 33
        in y, 1                 ; 34: t(n+32), in at the top
        jmp round               ; 35
        .align
start:  set pins, 0             ; not ready
        jmp next
done:   set page, 1             ; the timeout vector: PAGE is 0
        set pins, 0             ; not ready
        mov y, isr              ; the hopping code's bits 31-16
        mov isr, null
low:    in pins, 1 [1]          ; its bits 15-0, from [keeloq_low] on P1
        jmp !isrf low
        push
        in y, 16
        push
        pull                    ; the serial number's bits 15-0
        mov x, osr
        in x, 16
        push
        pull                    ; its bits 27-16 and the buttons
        mov x, osr
        in x, 16
        push
        pull                    ; VLOW and RPT
        out x, 2
        in null, 14
        in x, 2
        push                    ; in bits 14 and 15
next:   pull                    ; the next plaintext's bits 31-16
        mov isr, osr
        set pins, 1             ; ready
        set page, 0
        wait 1 pin 4
        jmp round
|}
;;

(* Where [keeloq_cipher] starts, in its second page, and its timeout
   vector. *)
let keeloq_cipher_start = Asm.label keeloq_cipher "start"
let keeloq_cipher_done = Asm.label keeloq_cipher "done"

let keeloq_cipher_config ~clkdiv =
  { Isa.Thread_config.default with
    start = keeloq_cipher_start
  ; out_base = 5
  ; out_count = 1
  ; set_base = 5
  ; set_count = 1
  ; in_base = 1
  ; threshold = 16
  ; timeout_vector = keeloq_cipher_done
  ; timeout = 0
  ; crc_poly = 1
  ; crc_init = 0
  ; clkdiv
  }
;;

(* The code word sender: see [keeloq_cipher]. A tick is TE / 16. X holds
   the bit being sent, Y counts the words still to come. *)
let keeloq_tx =
  {|
        set pins, 0             ; RF off
next:   pull                    ; the hopping code's bits 15-0: waits between code words
        set y, 4                ; four words to follow
        set x, 11
pre:    set pins, 1 [15]        ; the preamble: 12 pulses of 1 TE high...
        set pins, 0 [14]
        jmp x-- pre             ; ...and 1 TE low
        set x, 7                ; the header: 10 TE low in all
hdr:    nop [15]
        jmp x-- hdr
        out x, 1                ; bit 0
        nop [5]
bit:    set pins, 1 [14]        ; 0: a bit starts by rising
        jmp !x zero             ; 15
        set pins, 0 [15]        ; 16: a 1: 1 TE high, 2 TE low
        jmp low                 ; 32
zero:   nop [15]                ; 16
        set pins, 0             ; 32: a 0: 2 TE high, 1 TE low
low:    jmp !osre have          ; 33
        jmp y-- more            ; 34
        set x, 18               ; 35: the 66 bits sent: the guard time
guard:  nop [15]
        nop [15]
        jmp x-- guard
        nop [4]
        jmp next                ; 39 TE low before the next preamble
more:   pull                    ; 35: the next word
        jmp !y last             ; 36
        out x, 1                ; 37
        nop [8]
        jmp bit                 ; 47
last:   out null, 14            ; 37: VLOW and RPT are in bits 14 and 15
        out x, 1                ; 38
        nop [7]
        jmp bit                 ; 47
have:   out x, 1                ; 34
        nop [11]
        jmp bit                 ; 47
|}
;;

let keeloq_tx_config ~clkdiv =
  { Isa.Thread_config.default with set_base = 6; set_count = 1; threshold = 16; clkdiv }
;;

(* The key ring: see [keeloq_cipher]. The OSR holds the key word being
   sent, X, Y and the ISR the next three. *)
let keeloq_key =
  {|
        set pins, 0             ; not ready
        pull                    ; key bits 31-16
        mov x, osr
        pull                    ; 47-32
        mov y, osr
        pull                    ; 63-48
        mov isr, osr
        pull                    ; 15-0
ready:  mov crc, null
        set pins, 1             ; ready
        wait 1 pin 4
round:  wait 1 pin 4 timeout    ; RUN low: the 528 rounds are done
        out pins, 1             ; k(n)
        jmp !osre hold
        mov osr, x              ; 16 bits sent: the next word...
        mov x, y
        mov y, isr
        mov isr, crc
        mov isr, crc            ; ...and the word sent, collected, to the back
        mov crc, null
        jmp pad
hold:   nop [6]
pad:    nop [15]
        nop [8]
        jmp round
done:   set pins, 0             ; the timeout vector: not ready
        mov crc, null
back:   out null, 1             ; 528 is 16 more than 8 times 64: turn the
        jmp !osre back          ; words one back
        mov osr, isr
        mov isr, y
        mov y, x
        mov x, crc
        mov x, crc
        jmp ready
|}
;;

let keeloq_key_done = Asm.label keeloq_key "done"

let keeloq_key_config ~clkdiv =
  { Isa.Thread_config.default with
    out_base = 0
  ; set_base = 0
  ; set_count = 1
  ; threshold = 16
  ; timeout_vector = keeloq_key_done
  ; timeout = 0
  ; crc_poly = 0x80000000
  ; crc_init = 0
  ; clkdiv
  }
;;

(* The low half of the state, and the rounds: see [keeloq_cipher]. Y
   counts groups of 16 rounds, the ISR's count the rounds in a group. *)
let keeloq_low =
  {|
        set pins, 0             ; RUN low
next:   mov isr, null
        set y, 1
        in y, 1
        in null, 10
        mov y, isr              ; 32: 33 groups of 16 rounds
        pull                    ; the plaintext's bits 15-0
        mov isr, osr
        mov pins, isr           ; t(0), t(1)
        mov osr, isr
        out null, 9
        out x, 1                ; t(9)
        wait 1 pin 5            ; the cipher thread ready
        wait 1 pin 0            ; the key thread ready
        jmp !x go0
        set pins, 3             ; RUN, and t(9)
        jmp go
go0:    set pins, 2 [1]
go:     nop [15]
        nop [3]
round:  in pins, 1              ; t(n+16), from P5
        mov pins, isr           ; t(n+1), t(n+2)
        mov osr, isr
        out null, 9
        out x, 1
        jmp !x zero
        set pins, 3             ; t(n+10)
        jmp count
zero:   set pins, 2 [1]
count:  jmp !isrf pad
        mov isr, isr
        jmp y-- pad2
        set pins, 0 [8]         ; 528 rounds: RUN low
send:   mov pins, isr           ; the ciphertext's bits 15-0, to P1
        in null, 1
        jmp !isrf send
        jmp next
pad:    nop [1]
pad2:   nop [15]
        nop [7]
        jmp round
|}
;;

let keeloq_low_config ~clkdiv =
  { Isa.Thread_config.default with
    out_base = 1
  ; out_count = 2
  ; set_base = 3
  ; set_count = 2
  ; in_base = 5
  ; threshold = 16
  ; clkdiv
  }
;;

(* The key's TX words for [keeloq_key], key bit 0 first on the air:
   bits 31-16, 47-32, 63-48, then 15-0. *)
let keeloq_key_words (key : Int64.t) =
  let w k = Int64.(to_int_exn (shift_right_logical key Int.(16 * k) land 0xFFFFL)) in
  [ w 1; w 2; w 3; w 0 ]
;;

(* The plaintext of a hopping code: buttons S2 S1 S0 S3 in bits 31-28,
   the overflow bits in 27-26, the discrimination value in 25-16 and the
   synchronisation counter in 15-0. [buttons] is S3 S2 S1 S0 from bit 3 down
   (S0 is bit 0). *)
let keeloq_plaintext ?(ovr = 0) ~buttons ~disc counter =
  assert (buttons >= 0 && buttons < 16 && ovr >= 0 && ovr < 4);
  assert (disc >= 0 && disc < 1024 && counter >= 0 && counter < 0x10000);
  let s k = (buttons lsr k) land 1 in
  (s 2 lsl 31)
  lor (s 1 lsl 30)
  lor (s 0 lsl 29)
  lor (s 3 lsl 28)
  lor (ovr lsl 26)
  lor (disc lsl 16)
  lor counter
;;

(* A code word's TX words: four for thread 0, then one for thread 3. *)
let keeloq_words ?(vlow = false) ?(rpt = false) ~serial ~buttons plaintext =
  assert (serial >= 0 && serial < 1 lsl 28 && buttons >= 0 && buttons < 16);
  assert (plaintext >= 0 && plaintext < 1 lsl 32);
  let s k = (buttons lsr k) land 1 in
  let b = Bool.to_int in
  ( [ plaintext lsr 16
    ; serial land 0xFFFF
    ; (serial lsr 16)
      lor (s 3 lsl 12)
      lor (s 0 lsl 13)
      lor (s 1 lsl 14)
      lor (s 2 lsl 15)
    ; b vlow lor (b rpt lsl 1)
    ]
  , [ plaintext land 0xFFFF ] )
;;

(* ADAT, the Alesis eight-channel digital audio interface (the "lightpipe"
   bit stream, sent over an optical fibre), as its transmitter, on two
   chained threads. A frame carries one sample period: eight channels of
   24-bit audio and four user bits, 256 bits, NRZI coded (a 1 turns the
   line over, a 0 leaves it). Ten 0s in a row are the sync: nowhere else
   are there more than four, because every four bits of data are preceded
   by a 1. In the order sent, a frame here is a 1; the ten 0s of the
   sync; a 1; the four user bits; then channels 1 to 8, each sample's 24
   bits as six nibbles, most significant first, each nibble after a 1:
   1 + 10 + 1 + 4 + 48 x 5 = 256. That is the order of Hans Baier's ADAT
   decoder (sigrok pull request 68), which the cocotb test uses, and of
   the published descriptions of the format (ten 0s and a 1 to
   synchronise, a 1 after every four bits); they name the first bit the
   last channel's closing 1 and start the frame at the sync, which is the
   same stream. The user bits go in the order the decoder reads them: the
   first is the most significant bit of the host's nibble.

   Standard ADAT is 48 kHz, 12.288 Mbit/s: 3.26 clocks of 40 MHz a bit.
   The chip cannot make that, so it does not: a bit here is 5 ticks
   exactly, and the frame rate is what that gives. At 40 MHz, CLKDIV 1 is
   8 Mbit/s and 31.25 kHz frames, CLKDIV 2 is 4 Mbit/s and 15.625 kHz,
   CLKDIV 5 is 1.6 Mbit/s and 6.25 kHz. A receiver that locks to 48 kHz
   ADAT will not take these rates; one that follows the stream's own
   rate, or a decoder told the rate, reads them.

   [adat_frame] (thread 0) builds the frame's 16 words in the ISR from
   the host's nibbles: the 1s, the sync's 0s, the user bits and the
   sample nibbles, with autopush handing over each word as its 16th bit
   goes in. Five-bit groups do not fit 16-bit words, so in every 80 bits
   three nibbles are split across a word's end, taken from the OSR in two
   parts. X supplies the 1s from its bit 0 and counts the three blocks of
   80 bits at once: 5, 3 and 1, two decrements a block. A frame takes it
   175 cycles; the line takes 1280, so it is always ahead, and waits on
   the full FIFO between them.

   [adat_line] (thread 1) puts the words on the line: each bit is an OUT
   to X, an exclusive-or into Y (Y's bit 0 is the line's level) and a
   [mov pins], 5 ticks a bit, every bit. It starts by setting the line
   low; the frame's first bit, a 1, raises it. Thread 0 keeps its FIFO
   full, so the line never waits on thread 0; if the host falls behind,
   the line stops where the next word is missing and holds its level,
   which a receiver reads as a lost sync.

   Pins: P0 = the line, push-pull (to an optical transmitter's input,
   such as a TOTX177, at its supply voltage). Config: [adat_frame_config]
   on thread 0; [adat_line_config] on thread 1, its CLKDIV setting the
   rate; CHAIN on. Enable the threads before making P0 an output, so that
   it starts low.

   Host protocol on thread 0's TX FIFO ([adat_words]): a stream of
   nibbles, four to a word, the first in bits 15-12. Each frame is 49 of
   them: the four user bits, then each channel's sample, channel 1 first,
   most significant nibble first. A frame need not start a word: four
   frames are 49 words. At CLKDIV 1 that is 383,000 words a second, more
   than the host port carries, so the driver plays up to 83 frames from
   the packet buffer; at CLKDIV 5 (6.25 kHz) it is 77,000, and a host
   that pushes them as they go must keep up with that. *)
let adat_frame =
  {|
frame:  set x, 5                ; X: 5, 3, 1 for the three blocks, bit 0 always 1
        in x, 1                 ; the 1 before the sync
        in null, 10             ; the sync: ten 0s
        in x, 1                 ; its 1
        out y, 4                ; the user bits
        in y, 4                 ; the frame's first word
block:  in x, 1                 ; 0, the 1 before a nibble
        out y, 4
        in y, 4                 ; 1-4
        in x, 1                 ; 5
        out y, 4
        in y, 4                 ; 6-9
        in x, 1                 ; 10
        out y, 4
        in y, 4                 ; 11-14
        in x, 1                 ; 15: a word
        out y, 4
        in y, 4                 ; 16-19
        in x, 1                 ; 20
        out y, 4
        in y, 4                 ; 21-24
        in x, 1                 ; 25
        out y, 4
        in y, 4                 ; 26-29
        in x, 1                 ; 30
        out y, 1
        in y, 1                 ; 31: a word
        out y, 3
        in y, 3                 ; 32-34
        in x, 1                 ; 35
        out y, 4
        in y, 4                 ; 36-39
        in x, 1                 ; 40
        out y, 4
        in y, 4                 ; 41-44
        in x, 1                 ; 45
        out y, 2
        in y, 2                 ; 46-47: a word
        out y, 2
        in y, 2                 ; 48-49
        in x, 1                 ; 50
        out y, 4
        in y, 4                 ; 51-54
        in x, 1                 ; 55
        out y, 4
        in y, 4                 ; 56-59
        in x, 1                 ; 60
        out y, 3
        in y, 3                 ; 61-63: a word
        out y, 1
        in y, 1                 ; 64
        in x, 1                 ; 65
        out y, 4
        in y, 4                 ; 66-69
        in x, 1                 ; 70
        out y, 4
        in y, 4                 ; 71-74
        in x, 1                 ; 75
        out y, 4
        in y, 4                 ; 76-79: a word
        jmp x-- dec             ; X down by two: 3, 1, then 0xFFFF
dec:    jmp x-- block
        jmp frame
|}
;;

let adat_frame_config =
  { Isa.Thread_config.default with
    threshold = 16
  ; out_msb_first = true
  ; in_msb_first = true
  ; autopull = true
  ; autopush = true
  }
;;

(* ADAT's line: see [adat_frame]. *)
let adat_line =
  {|
        mov pins, null          ; the line low until the first bit
bit:    out x, 1                ; @period 5
        xor y, x                ; a 1 turns the line over
        mov pins, y [1]         ; Y's bit 0: the level
        jmp bit
|}
;;

let adat_line_config ~clkdiv =
  { Isa.Thread_config.default with
    out_base = 0
  ; out_count = 1
  ; threshold = 16
  ; out_msb_first = true
  ; autopull = true
  ; clkdiv
  }
;;

(* The TX words for [adat_frame]: each frame's user bits (0 to 15) and its
   eight 24-bit samples, as a stream of nibbles four to a word, the last
   word filled with 0s. *)
let adat_words frames =
  let nibbles =
    List.concat_map frames ~f:(fun (user, samples) ->
      assert (user >= 0 && user < 16 && List.length samples = 8);
      user
      :: List.concat_map samples ~f:(fun s ->
        assert (s >= 0 && s < 1 lsl 24);
        List.init 6 ~f:(fun k -> (s lsr (20 - (4 * k))) land 0xF)))
  in
  List.chunks_of nibbles ~length:4
  |> List.map ~f:(fun q -> List.foldi (List.take (q @ [ 0; 0; 0 ]) 4) ~init:0 ~f:(fun i w n -> w lor (n lsl (12 - (4 * i)))))
;;

(* Telink SWire, the single-wire debug and programming interface of
   Telink's TLSR BLE SoCs (TLSR825x, TLSR826x and others): a master (SWM,
   a programmer) reads and writes the memory and registers of a slave
   (SWS, the SoC) over one open-drain wire pulled up, idle high. The
   framing and timing follow Telink's description of SWM and SWS (chapter
   7 of its TLSR datasheets, copied with its figure 7-1 in pvvx's TLSRPGM
   repository, TelinkSWire) and pvvx's TlsrComProg825x, which makes the
   master's frames from a UART (sws_code_blk). The chip can be both ends
   at once: the master ([swire_master], thread 0, P0) and a slave
   ([swire_slave], thread 1, P1), both open-drain. On a board P0 and P1
   are the same wire, or each goes to a wire of its own.

   Time is counted in units; a bit is 5 units, and always begins with the
   line pulled low: a 0 is 1 unit low and 4 high, a 1 is 4 units low and 1
   high. The master sends frames of ten such cells back to back: a cmd
   bit (1 only in START and END), a byte, most significant bit first, and
   the end, 1 unit low (TlsrComProg sends it as a 0 cell). A transaction
   is START (cmd 1, 0x5A), the address, most significant byte first (2
   bytes on TLSR826x, 3 on TLSR825x), RW_ID (bit 7 set for a read, bits
   6-0 the slave's ID), then for a write the data bytes, written at the
   address and on, and END (cmd 1, 0xFF). For a read, after RW_ID the
   master pulls the line low for 1 unit and lets go; once the line has
   been high longer than it was low, the slave sends a byte, 8 cells, and
   1 unit low, and lets go. The master asks for each byte so, and ends
   with END. Frames may have gaps between them; cells inside one may not.

   A unit is 4 ticks, a bit 20: CLKDIV 2 at 40 MHz is 1 Mbit/s (a unit of
   200 ns), CLKDIV 1 is Telink's fastest, 2 Mbit/s. Both ends read a bit
   2 units after its fall, when any 0 has ended and no 1 has.

   [swire_master] sends each frame its host gives exactly as above, and
   for a read sends the trigger and reads the slave's byte, waiting up to
   10 units ([timeout] 40 ticks) for each of its falls; if the slave does
   not answer, or stops part way, the host is given 0xFFFF for that byte.
   It leaves the line high a unit or more between a byte and the next
   trigger. Frames whose words are in its FIFO follow each other 2 ticks
   apart; while the host is late the line stays high, which SWire allows
   between frames. The host makes the transactions
   ([swire_master_words]), so the address width, the ID, and a lone END
   or any other command are the host's to choose.

   [swire_slave] is a slave with no memory of its own: its host keeps it.
   It hands its host every frame the master sends, as the frame is (the
   cmd bit in bit 8), START and END included, so the host sees where each
   transaction begins and ends, its address, RW_ID and the bytes written;
   and it answers reads with the bytes its host has given it, in order, or
   not at all if there is none (a master then times out). It counts the
   address bytes after START to know which frame is RW_ID; the host gives
   that count (2 or 3) as its first word. A START anywhere begins a new
   transaction; a frame that stops part way (no edge within 30 ticks,
   [timeout]) is dropped: the slave gives its host 0x200 in its place and
   waits for the line to go high ([swire_slave_lost]). It does not compare
   RW_ID's ID with one of its own: it is the only slave on the wire. Its
   host must take its words promptly: four frames fill its RX FIFO, and
   while it is full the thread waits and misses cells. It keeps up with
   frames sent back to back, as TlsrComProg sends them, at CLKDIV 1 and
   up, and answers a trigger about 4 units after it ends.

   Pins: P0 = the master's SWire, P1 = the slave's, both open-drain.
   Config: [swire_master_config] and [swire_slave_config], the same
   CLKDIV.

   Host protocol:
     master TX: one word a frame: bits 8-0 the cmd bit and the byte
                ([swire_start] 0x15A, [swire_end] 0x1FF, a byte); or bit 9
                set and bits 7-0 the number of bytes to read, less 1
                ([swire_master_read]).
     master RX: each byte read, or 0xFFFF where the slave did not answer.
     slave TX : first the number of address bytes, 2 or 3; then each byte
                to answer a read with, in bits 15-8 ([swire_slave_words]).
     slave RX : every frame from the master, bits 8-0 as sent; 0x200 for
                a frame dropped part way. *)
let swire_master =
  {|
next:   pull                    ; a frame, or a read
        out null, 6
        out x, 1                ; bit 9: a read
        jmp !x frame
        out null, 1
        out x, 8                ; how many bytes, less 1
rbyte:  set pins, 0 [3]         ; 0..3: the read trigger, 1 unit low
        set pins, 1             ; 4: let go
        mov isr, null           ; 5
        set y, 7                ; 6
        wait 1 pin 0 timeout    ; 7: seen high again, through the synchroniser
rbit:   wait 0 pin 0 timeout    ; s: the slave's bit; none within 10 units: [none]
        nop [6]                 ; s+1..s+7
        in pins, 1              ; s+8: 2 units in, high for a 0
        wait 1 pin 0 timeout
        jmp y-- rbit
        wait 0 pin 0 timeout    ; its end, 1 unit low
        wait 1 pin 0 timeout
        mov y, isr              ; the byte, complemented
        not y
        mov isr, null
        in y, 8
        push                    ; the byte
gap:    jmp x-- rbyte [3]       ; a unit or more high before the next trigger
        jmp next
frame:  mov y, osr              ; the cmd bit and the byte, on top
        not y
        mov osr, y              ; complemented: a 0 lets the line go; 1s after them
        set y, 9                ; ten cells: cmd, the byte, the end (a 0 cell)
cell:   set pins, 0 [3]         ; 0..3: every cell begins 1 unit low
        out pins, 1 [11]        ; 4..15: a 1 holds it, 4 units in all
        set pins, 1 [2]         ; 16..18
        jmp y-- cell            ; 19
        jmp next
none:   mov y, null             ; the timeout vector: no byte, or part of one
        not y
        mov isr, null
        in y, 16
        push                    ; 0xFFFF
        wait 1 pin 0            ; the line let go
        jmp gap
|}
;;

let swire_master_none = Asm.label swire_master "none"

(* A unit of 4 ticks: [clkdiv] is the clock over 20 times the bit rate. *)
let swire_master_config ~clkdiv =
  { Isa.Thread_config.default with
    out_base = 0
  ; set_base = 0
  ; set_count = 1
  ; in_base = 0
  ; threshold = 16
  ; out_msb_first = true
  ; in_msb_first = true
  ; timeout = 40
  ; timeout_vector = swire_master_none
  ; clkdiv
  }
;;

let swire_start = 0x15A
let swire_end = 0x1FF

(* The master's TX word for a read of [n] bytes, 1 to 256. *)
let swire_master_read n =
  assert (n >= 1 && n <= 256);
  0x200 lor (n - 1)
;;

type swire_op =
  | Swire_write of int list
  | Swire_read of int

(* A transaction's TX words for [swire_master]: START, [address] in
   [addr_bytes] bytes, RW_ID with the slave's [id], the bytes written or
   one read of [n], and END. *)
let swire_master_words ?(id = 0) ~addr_bytes ~address op =
  assert (addr_bytes >= 1 && addr_bytes <= 3 && address >= 0 && address < 1 lsl (8 * addr_bytes));
  assert (id >= 0 && id < 128);
  let header =
    List.init addr_bytes ~f:(fun k -> (address lsr (8 * (addr_bytes - 1 - k))) land 0xFF)
  in
  let body =
    match op with
    | Swire_write data ->
      assert (List.for_all data ~f:(fun b -> b >= 0 && b < 256));
      id :: data
    | Swire_read n -> [ 0x80 lor id; swire_master_read n ]
  in
  (swire_start :: header) @ body @ [ swire_end ]
;;

(* The slave: see [swire_master]. The OSR keeps the number of address
   bytes, except while RW_ID or a byte to send is in it, when Y (and the
   ISR) keep it. X says what the next frame is: 31 outside a transaction
   or writing, all ones reading (a frame whose cmd bit is 0 is then a read
   trigger), N to 1 address bytes still to come, 0 RW_ID next; 29 for a
   command while its cells come in. Its timeout vector is in its second
   page, which it reaches with PAGE still 0, so its jumps are to page 0. *)
let swire_slave =
  {|
        pull                    ; the number of address bytes, kept in the OSR
norm:   set x, 31               ; no transaction
frame:  wait 0 pin 1            ; s: a frame's first cell, its cmd bit
        mov isr, null [6]       ; s+1..s+7
        in pins, 1              ; s+8: 2 units in, low for a 1: a command
        mov y, isr              ; s+9
        jmp !y cmd              ; s+10
        not y, x                ; s+11: 0 while reading
        jmp y-- cells           ; s+12: not reading: a frame
        mov y, osr              ; s+13: a read trigger. The count aside
        out null, 16            ; s+14: autopull: the next byte, if the host has given one
        jmp !osre send          ; s+15
        jmp back                ; none: no answer
send:   mov x, osr              ; s+16: the byte in bits 15-8
        not x                   ; s+17
        mov osr, x              ; s+18: complemented: a 0 lets the line go
        set x, 7                ; s+19
sbit:   set pins, 0 [3]         ; s+20: 0..3: every cell begins 1 unit low
        out pins, 1 [11]        ; 4..15: a 1 holds it, 4 units in all
        set pins, 1 [2]         ; 16..18
        jmp x-- sbit            ; 19: X all ones after the last: reading still
        set pins, 0 [3]         ; the end, 1 unit low
        set pins, 1
back:   mov osr, y              ; the count back
        jmp frame
cmd:    set x, 29               ; a command
cells:  wait 1 pin 1 timeout    ; the first cell's low over
        set y, 7                ; the byte, most significant bit first
bit:    wait 0 pin 1 timeout    ; s
        nop [6]                 ; s+1..s+7
        in pins, 1              ; s+8: high for a 0
        wait 1 pin 1 timeout
        jmp y-- bit
        wait 0 pin 1 timeout    ; the end
        mov y, isr              ; the frame, complemented
        not y
        mov isr, null
        in y, 9                 ; the frame as sent
        set y, 29
        jmp x!=y data
        mov y, isr              ; a command: to the host, whatever it is
        push
        set x, 21               ; 0b10101...
        in x, 5
        set x, 10               ; ...1010: 0x15A, START
        in x, 4
        mov x, isr
        jmp x!=y norm           ; END, or another: the transaction is over
        mov x, osr              ; START: the address bytes next
        jmp frame
data:   set y, 31
        jmp x!=y head
put:    push                    ; a byte written, or an address byte
        jmp frame
head:   jmp x-- put             ; an address byte
        mov y, osr              ; X was 0, all ones now: RW_ID. The count aside
        mov osr, isr
        push
        mov isr, y
        out null, 8
        out y, 1                ; bit 7: 1 for a read
        mov osr, isr            ; the count back
        jmp !y norm             ; a write: bytes to write next
        jmp frame               ; a read: triggers next
        .align
        .page 0
lost:   mov isr, null           ; the timeout vector: a frame stopped part way
        set y, 1
        in y, 1
        in null, 9
        push                    ; 0x200, for the host
        wait 1 pin 1            ; the line high
        jmp norm
|}
;;

let swire_slave_lost = Asm.label swire_slave "lost"

let swire_slave_config ~clkdiv =
  { Isa.Thread_config.default with
    out_base = 1
  ; set_base = 1
  ; set_count = 1
  ; in_base = 1
  ; threshold = 16
  ; out_msb_first = true
  ; in_msb_first = true
  ; autopull = true
  ; timeout = 30
  ; timeout_vector = swire_slave_lost
  ; clkdiv
  }
;;

(* The slave's TX words: the number of address bytes, then the bytes to
   answer reads with. *)
let swire_slave_words ~addr_bytes bytes =
  assert (addr_bytes = 2 || addr_bytes = 3);
  assert (List.for_all bytes ~f:(fun b -> b >= 0 && b < 256));
  addr_bytes :: List.map bytes ~f:(fun b -> b lsl 8)
;;

(* TM1637, the LED display driver of Titan Micro Electronics found on most
   4-digit 7-segment modules, and the two-wire bus a microcontroller drives
   it with: CLK, always from the controller, and DIO, open-drain, which both
   ends pull low. The chip can be both ends at once, on three threads:
   [tm1637_ctl] (thread 2) is the controller, and the TM1637 is
   [tm1637_bus] (thread 0), its serial interface, and [tm1637_regs]
   (thread 1), its command decoder, fed by CHAIN. Each end has pins of its
   own, so a chip can also be one end only; on one chip the two ends are
   joined outside.

   The bus, from the TM1637 data sheet (V2.4): DIO changes only while CLK
   is low, except that DIO falling while CLK is high is a START and DIO
   rising while CLK is high a STOP. Each byte is 8 bits, least significant
   first, read as CLK rises, and a ninth clock: the TM1637 pulls DIO low
   from the falling edge of the 8th clock and lets it go at the end of the
   9th, its ACK. There is no device address. The first byte after START is
   a command, told by B7 and B6:
     01  data command: B1 B0 00 write the display, 10 read the keys; B2 0
         the address goes up after each byte, 1 it stays (fixed); B3 test
         mode.
     11  address command: B2-B0 the display register, C0H to C5H, the
         bytes that follow written from there; at C6H and above they are
         ignored until a good address comes.
     10  display control: B3 display on, B2-B0 the pulse width, 1/16, 2/16,
         4/16, 10/16 to 14/16.
   A display is written as three transactions, each START, bytes, STOP:
   the data command, the address command and the digits, the display
   control. To read the keys the controller sends the data command 0x42,
   and the TM1637 answers with one byte, least significant bit first, each
   bit put on DIO after a falling edge of CLK, then its ACK: S0-S2 the
   segment line (SG1 is 111, SG8 000), K1 and K2 low for the key line of a
   key that is down, the other bits 1; 0xFF is no key. The data sheet asks
   for CLK under 250 kHz for that, and at most 500 kHz otherwise.

   [tm1637_ctl] makes CLK from side-set, 8 ticks a clock, low for 4 and
   high for 4 (ticks 0-3 and 4-7 in the comments), and puts each bit on
   DIO at tick 1. START is DIO falling 4 ticks before CLK first falls,
   STOP DIO rising 4 ticks after CLK rises, after a clock with DIO low.
   It sends every byte the same way, so a byte it reads is one it sends as
   0xFF, every bit letting DIO go; it reads DIO at tick 6 of every clock,
   the ACK at tick 4 of the ninth, and gives the host what it read. While
   the host has not given the next byte, CLK stays low; while the RX FIFO
   is full, high. A tick of 1 us (CLKDIV 40 at 40 MHz) is CLK at 125 kHz,
   which reads the keys within the data sheet's limit.

   [tm1637_bus] finds START (DIO falling with CLK high), reads each bit as
   CLK rises and pulls DIO low from the 8th falling edge of CLK to the 9th:
   it acknowledges every byte. It hands thread 1 each byte, the first after
   START marked as a command. A key read is a command of the form 01xx
   xx1x: it then takes the newest key image the host has given, puts its
   8 bits on DIO one after each falling edge and acknowledges them too. It
   looks for STOP only where it may come, as CLK rises for what would be the
   first bit of a byte: then a polling loop watches DIO and CLK together,
   DIO first, so that DIO moving just after CLK falls is not taken for a
   STOP. It reads CLK through the input synchroniser: it answers 3 or 4
   clocks after an edge, so a controller's CLK must stay low or high at
   least that long, and it needs about 25 clocks between the 8th and the
   9th falling edges of a command to decide whether to read the keys. A
   STOP or START in the middle of a byte is not seen (the data sheet has
   none), and nor is a START with no STOP before it.

   [tm1637_regs] keeps the TM1637's state: the address mode, the address,
   and whether the bytes of this transaction are display data, which they
   are only after an address command. It hands the host each write of a
   display register (C0H to C5H) and each display control: the host keeps
   the six registers. The address goes up after each byte unless the mode
   is fixed, and stops at C6H, where writes are ignored.

   Pins: the TM1637: P0 = CLK (input), P1 = DIO (open-drain). The
   controller: P2 = CLK (push-pull), P3 = DIO (open-drain). Joined: P2 to
   P0, P1 and P3 as one wire, with a pull-up (TM1637 modules have one).
   Config: [tm1637_bus_config], [tm1637_regs_config] (both every cycle),
   [tm1637_ctl_config ~clkdiv], CHAIN on; the TM1637's threads started
   before or with the controller.

   Host protocol: thread 2: TX one word a byte ([tm1637_ctl_words]): the
   byte, 0xFF to read one, and bit 8 set on the last of a transaction, which
   then ends with STOP; RX one word a byte: what DIO carried, the byte sent
   or the byte read, and bit 8 set if it was not acknowledged. Thread 0: TX
   the key image, one byte ([tm1637_key]); the newest given counts at each
   key read, and the image stays until the host gives another (0xFF, no
   key, until then). Thread 1: RX one word an update: (address << 8) | byte
   for a write of C0H + address, or 0x800 | the command for display
   control. Thread 1 waits while its RX FIFO is full, and thread 0 while
   CHAIN cannot take a byte, which leaves the bus: the host must take the
   updates as they come (8 fit between the two FIFOs). *)
let tm1637_bus =
  {|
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
|}
;;

let tm1637_bus_rest = Asm.label tm1637_bus "rest"

let tm1637_bus_config =
  { Isa.Thread_config.default with
    out_base = 1
  ; set_base = 1
  ; set_count = 1
  ; in_base = 1
  ; threshold = 8
  ; autopull = true
  ; timeout = 0
  ; timeout_vector = tm1637_bus_rest
  }
;;

(* The TM1637's command decoder: see [tm1637_bus]. Y is its state: the
   address in bits 2-0, 1 in bit 3 for fixed addresses, 1 in bit 4 while the
   bytes are display data. The ISR keeps the byte while the OSR takes it
   apart; X is scratch. *)
let tm1637_regs =
  {|
next:   pull                    ; from thread 0: a byte, bit 8 set for a command
        mov isr, osr            ; kept
        out null, 8
        out x, 1
        jmp !x data
        set x, 15               ; a command: no more display data...
        and y, x                ; ...unless it is an address command
        mov osr, isr
        out null, 6
        out x, 2                ; X = B7 B6
        jmp !x next             ; 00: no such command
        jmp x-- one
one:    jmp !x mode             ; 01: data command
        jmp x-- two
two:    jmp !x show             ; 10: display control
        set x, 8                ; 11: address command; the mode stays
        and y, x
        mov osr, isr
        out x, 3                ; B2-B0: the address
        or y, x
        set x, 16               ; the bytes that follow are display data
        or y, x
        jmp next
mode:   set x, 7                ; the address stays; the mode is B2
        and y, x
        mov osr, isr
        out null, 2
        out x, 1
        jmp !x next             ; 0: the address goes up after each byte
        set x, 8                ; 1: it stays
        or y, x
        jmp next
show:   mov x, isr              ; display control: 0x800 | the command
        mov isr, null
        in x, 8
        set x, 8
        in x, 4
        push
        jmp next
data:   set x, 16
        and x, y
        jmp !x next             ; not after an address command: ignored
        set x, 4
        and x, y
        jmp !x ok
        set x, 2
        and x, y
        jmp !x ok
        jmp next                ; C6H or C7H: ignored
ok:     mov x, isr              ; the byte
        mov isr, null
        in x, 8
        set x, 7
        and x, y                ; its address
        in x, 3
        push                    ; (address << 8) | byte, to the host
        set x, 8
        and x, y
        jmp !x up
        jmp next                ; fixed: the address stays
up:     not y                   ; Y + 1: the next address
        jmp y-- inc
inc:    not y
        jmp next
|}
;;

let tm1637_regs_config = { Isa.Thread_config.default with threshold = 16 }

(* The controller: see [tm1637_bus]. Y counts bits; X takes the STOP flag. *)
let tm1637_ctl =
  {|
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
|}
;;

let tm1637_ctl_config ~clkdiv =
  { Isa.Thread_config.default with
    out_base = 3
  ; set_base = 3
  ; set_count = 1
  ; in_base = 3
  ; sideset_base = 2
  ; sideset_count = 1
  ; threshold = 16
  ; clkdiv
  }
;;

(* One transaction's TX words for [tm1637_ctl]: its bytes, 0xFF for each
   to read, STOP after the last. *)
let tm1637_ctl_words bytes =
  assert ((not (List.is_empty bytes)) && List.for_all bytes ~f:(fun b -> b >= 0 && b < 256));
  let n = List.length bytes in
  List.mapi bytes ~f:(fun i b -> b lor (Bool.to_int (i = n - 1) lsl 8))
;;

(* The byte a key read gives while the key at segment line [sg] (1 to 8)
   and key line K1 or K2 ([k2]) is down, from the data sheet's table: SG1
   with K1 is 0xF7. *)
let tm1637_key ~k2 ~sg =
  assert (sg >= 1 && sg <= 8);
  0xE0 lor (if k2 then 0x08 else 0x10) lor (8 - sg)
;;

let tm1637_no_key = 0xFF

(* Onkyo RI (Remote Interactive), the control link between Onkyo audio
   components: one signal on the tip of a 3.5 mm jack, the sleeve ground,
   at logic levels (5 V TTL), low while idle and high in a pulse. A
   message is a 12-bit code, most significant bit first, in pulse-distance
   code: a header (3 ms high, 1 ms low), then each bit a 1 ms pulse
   followed by 1 ms low for a 0 or 2 ms low for a 1, then a footer (a
   1 ms pulse) and 20 ms low before the next message. There is no
   published specification; these are the times of docbender's OnkyoRI
   library for Arduino (Onkyo_send_blocking/OnkyoRI.cpp), the public
   description followed here. What the codes mean depends on the component; Janusz
   Kostorz's decoder for sigrok has a list of them (0x02F amplifier
   power on, 0x020 amplifier input CD, 0xF1B CD play). A component that
   sends codes to another (a CD player switching the amplifier to its
   input when it starts to play) and one that takes them are both here,
   on two threads with programs of their own.

   [onkyo_ri_tx] sends: the host gives each code and the program makes
   every edge, exactly: the header, the bits, the footer and the 20 ms
   gap after it, which it keeps before the next header even when the
   next code is already waiting. Each bit is read from the OSR in its
   pulse, and the low after the pulse is one of two loops.

   [onkyo_ri_rx] receives, from another component or from the sender on
   the same chip: it takes a rise as a header's only if the line is still
   high 1.8 ms later (a bit's pulse is 1 ms), then reads each bit 1.5 ms
   after its pulse ends, half way between a 0's next pulse and a 1's: the
   line high again is a 0, still low a 1. [in pins] keeps those levels in
   the ISR, so the code is their complement. After the 12th bit's low
   comes the footer's pulse, and then the line must stay low: no rise for
   3.6 ms after the footer ends (any bit's low is 2 ms at most), which a
   [wait ... timeout] measures. Every other wait inside a message has
   the same time limit, 2 ms (TIMEOUT 40): a header that stays high more
   than 4 ms, a low after the header or a pulse longer than about 2 ms, or
   a 1's low longer than 3.5 ms, and the message is dropped. One
   vector takes every timeout and tells the end of a message from a
   message cut short by Y, which holds 31 only while the footer's low is
   timed. A good code goes to the host; nothing is said of a bad one. A
   code waits in the RX FIFO until the host takes it, and while four wait
   the receiver misses what comes.

   Pins: P0 = the sender's line, push-pull; P1 = the receiver's input.
   On one chip the two are joined (the test joins them); a chip that is
   only one component uses one of them, the other's program not loaded.
   An RI jack carries 5 V logic: a 3.3 V chip needs a level shifter, or a
   divider on its input. Config: [onkyo_ri_tx_config]: set_base 0,
   set_count 1; threshold 16; out most significant bit first.
   [onkyo_ri_rx_config]: in_base 1; threshold 16; in most significant bit
   first; timeout 40, timeout_vector [onkyo_ri_rx_tmo]. Both: a tick of
   50 us (CLKDIV 2000 at 40 MHz, 500 at 10 MHz). Enable the sender before
   making P0 push-pull: the program drives it low.

   Host protocol: TX (sender), one word a code, the code in bits 11-0
   ([onkyo_ri_words]). RX (receiver), one word a code received, in bits
   11-0. *)
let onkyo_ri_tx =
  {|
start:  set pins, 0             ; 0: the line low, 20 ms before a header
        set y, 4                ; 1
gap:    set x, 10               ; five turns of 79 ticks: 2..396
gw:     jmp x-- gw [6]
        jmp y-- gap
        pull                    ; 397: the code, in bits 11-0 (waits for the host)
        out null, 4             ; 398: bits 15-12 are not sent
        set y, 11               ; 399: twelve bits
        set pins, 1 [14]        ; 0..14: the header, 3 ms high
        set x, 10               ; 15
hh:     jmp x-- hh [3]          ; 16..59
        set pins, 0 [15]        ; 0..15: and 1 ms low
        nop [3]                 ; 16..19
pulse:  set pins, 1 [15]        ; 0..15: a bit's pulse, 1 ms
        out x, 1 [1]            ; 16..17: the bit, most significant first
        jmp !x zero [1]         ; 18..19
        set pins, 0 [15]        ; 0..15: a 1, 2 ms low
        set x, 6                ; 16
ow:     jmp x-- ow [2]          ; 17..37
        jmp next                ; 38
zero:   set pins, 0 [15]        ; 0..15: a 0, 1 ms low
        nop [2]                 ; 16..18
next:   jmp y-- pulse           ; 19 or 39
        set pins, 1 [15]        ; 0..15: the footer, a 1 ms pulse
        nop [2]                 ; 16..18
        jmp start               ; 19
|}
;;

let onkyo_ri_rx =
  {|
hunt:   wait 0 pin 1            ; the line low
        wait 1 pin 1            ; 0: it rises: a header, perhaps
        set x, 16               ; 1
hw:     jmp x-- hw [1]          ; 2..35
        mov x, pins             ; 36: 1.8 ms on,
        set y, 2                ; P1
        and x, y
        jmp !x hunt             ; low again: not a header
        wait 0 pin 1 timeout    ; the header ends, within 2 ms more
        wait 1 pin 1 timeout    ; and after its low, the first bit's pulse
        set y, 11               ; twelve bits
        mov isr, null
bit:    wait 0 pin 1 timeout    ; 0: the pulse ends
        set x, 13               ; 1
bl:     jmp x-- bl [1]          ; 2..29
        in pins, 1              ; 30: 1.5 ms on, high again: a 0; still low: a 1
        wait 1 pin 1 timeout    ; the next pulse (there already after a 0)
        jmp y-- bit
        wait 0 pin 1 timeout    ; 0: the footer's pulse ends
        set y, 31               ; 1: a timeout now is the message's end
        set x, 13               ; 2
fl:     jmp x-- fl [1]          ; 3..30
        wait 1 pin 1 timeout    ; 31: no pulse for 2 ms more: the end
        jmp hunt                ; a pulse: a 13th bit, not a code
tmo:    set x, 31               ; every timeout: the end, or a message cut short?
        jmp x!=y hunt
        mov x, isr              ; the levels read, a 0 for each 1
        not x
        mov isr, null
        in x, 12
        push                    ; the code, to the host
        jmp hunt
|}
;;

let onkyo_ri_rx_tmo = Asm.label onkyo_ri_rx "tmo"

let onkyo_ri_tx_config ~clkdiv =
  { Isa.Thread_config.default with
    set_base = 0
  ; set_count = 1
  ; threshold = 16
  ; out_msb_first = true
  ; clkdiv
  }
;;

let onkyo_ri_rx_config ~clkdiv =
  { Isa.Thread_config.default with
    in_base = 1
  ; threshold = 16
  ; in_msb_first = true
  ; timeout = 40
  ; timeout_vector = onkyo_ri_rx_tmo
  ; clkdiv
  }
;;

(* A code's TX word: the 12 bits as they are. *)
let onkyo_ri_words code =
  assert (code >= 0 && code < 0x1000);
  [ code ]
;;

(* FrSky PXX1: two chained threads, zero host CRC work.
   Thread 0 (pxx1_crc, clkdiv=0, out_msb_first=false, in_msb_first=true,
   threshold=16, crc_poly=0x8408, crc_init=0, CHAIN=1) forwards each payload
   byte 0x000..0x0FF to thread 1 while updating the 16-bit table-driven CRC
   using the hardware CRC register (8 reflected steps of 0x8408) and the
   1-cycle xor instruction. On 0x100 (end of frame) it appends crc_hi, crc_lo,
   and 0x100, then resets the CRC to 0. *)
let pxx1_crc =
  {|
loop:   mov isr, x              ; save 16-bit crc
        pull                    ; host word: 0x000..0x0FF byte, or 0x100 EOF
        out y, 8                ; y = byte b
        out x, 8                ; x = 0 for byte, 1 for EOF
        jmp !x data
        mov osr, isr            ; EOF: split 16-bit crc into hi and lo
        out y, 8                ; y = crc_lo
        out x, 8                ; x = crc_hi
        in x, 16                ; isr = crc_hi (isr_count = 16)
        push                    ; send crc_hi to thread 1
        in y, 16                ; isr = crc_lo (isr_count = 16)
        push                    ; send crc_lo to thread 1
        set x, 1
        in x, 8
        in null, 8              ; isr = 0x100 (isr_count = 16, EOF marker)
        push
        set x, 0                ; reset crc = 0 for next frame
        jmp loop
data:   mov osr, isr            ; osr = 16-bit crc = (H << 8) | L
        in y, 16                ; isr = byte b (isr_count = 16)
        push                    ; forward byte b to thread 1
        out x, 8                ; x = L, osr = H
        in x, 8                 ; isr = L
        in null, 8              ; isr = L << 8 (autopush off)
        out x, 8                ; x = H
        xor x, y                ; x = H ^ b
        mov osr, x
        mov crc, null           ; reset hardware CRC to 0
        set x, 7
crc_bit: out null, 1            ; 8 reflected steps of 0x8408 -> T[H ^ b]
        jmp x-- crc_bit
        mov x, crc              ; x = T[H ^ b]
        mov y, isr              ; y = L << 8
        xor x, y                ; x = T[H ^ b] ^ (L << 8)
        jmp loop
|}
;;

(* Thread 1 (pxx1_tx, clkdiv=25 at 50 MHz -> 0.5 us/tick, set_base=pin,
   set_count=1, out_msb_first=true, threshold=16): idles high, sends an
   unstuffed 0x7E opening flag, transmits all bytes from thread 0 MSB-first
   with bit-stuffing (0 after five consecutive 1s), and sends an unstuffed
   0x7E closing flag on 0x100. Low pulse = 16 ticks (8 us), 0 bit = 32 ticks
   (16 us), 1 bit = 48 ticks (24 us), zero jitter across every branch. *)
let pxx1_tx =
  {|
idle:   set pins, 1
        pull                    ; wait for first payload byte
        out y, 8                ; osr[15:8] = byte 0, osr_count = 8
        set pins, 0 [15]        ; opening 0x7E: bit 0 = 0 (16 low + 16 high)
        set pins, 1 [14]
        set x, 5                ; 6 iterations for six 1 bits
open_1: set pins, 0 [15]        ; 16 low + 32 high = 48 ticks
        set pins, 1 [15]
        nop [14]
        jmp x-- open_1
send_0: set pins, 0 [15]        ; bit 7 of 0x7E or data/stuff 0: 16 low
        set pins, 1 [5]         ; + 6 high
        set x, 5                ; + 1 = 23 ticks; next_bit takes 9 -> 32
next_bit:
        jmp !x stuff_0          ; t0
        jmp !osre have_bit      ; t1
        pull                    ; t2
        out y, 8                ; t3: y = 0 for data, 1 for 0x100 EOF
        jmp !y shift_bit        ; t4
        nop [2]                 ; t5..t7
        jmp close_7e            ; t8 -> close_7e at t9
have_bit:
        nop [1]                 ; t2..t3
        jmp shift_bit           ; t4 -> shift_bit at t5
shift_bit:
        out y, 1                ; t5
        jmp !y bit_is_0         ; t6
        nop                     ; t7
        jmp send_1              ; t8 -> send_1 at t9
bit_is_0:
        nop                     ; t7
        jmp send_0              ; t8 -> send_0 at t9
stuff_0:
        nop [6]                 ; t1..t7
        jmp send_0              ; t8 -> send_0 at t9
send_1: set pins, 0 [15]        ; 16 low
        set pins, 1 [15]        ; + 16 high
        nop [5]                 ; + 6 high
        jmp x-- next_bit        ; + 1 = 39 ticks; next_bit takes 9 -> 48
close_7e:
        set pins, 0 [15]        ; closing 0x7E: bit 0 = 0 (32 ticks)
        set pins, 1 [14]
        set x, 5
close_1: set pins, 0 [15]       ; six 1 bits (48 ticks each)
        set pins, 1 [15]
        nop [14]
        jmp x-- close_1
        set pins, 0 [15]        ; bit 7 = 0 (32 ticks)
        set pins, 1 [15]
        jmp idle
|}
;;

let all =
  [ "uart_tx", uart_tx
  ; "echo", echo
  ; "i2c_controller", i2c_controller
  ; "spi_controller", spi_controller
  ; "spi_mode1", spi_mode1
  ; "spi_mode2", spi_mode2
  ; "spi_mode3", spi_mode3
  ; "spi_fast", spi_fast
  ; "i2c", i2c
  ; "uart_rx", uart_rx ~pin:0
  ; "i2c_target", i2c_target
  ; "spi_target", spi_target
  ; "jtag", jtag
  ; "swd", swd
  ; "usb", usb
  ; "onewire", onewire
  ; "ps2_rx", ps2_rx
  ; "ps2_tx", ps2_tx
  ; "can_rx", can_rx
  ; "can_tx", can_tx
  ; "i2s_tx", i2s_tx
  ; "dmx_tx", dmx_tx
  ; "wiegand_tx", wiegand_tx
  ; "nec_tx", nec_tx
  ; "mdio", mdio
  ; "dali_tx", dali_tx
  ; "rc5_tx", rc5_tx
  ; "wiegand_rx", wiegand_rx
  ; "nec_rx", nec_rx
  ; "dali_rx", dali_rx
  ; "rc5_rx", rc5_rx
  ; "microwire", microwire
  ; "cec", cec
  ; "ir_tx", ir_tx
  ; "stepper", stepper
  ; "dht", dht
  ; "bitstream", bitstream
  ; "tdm_tx", tdm_tx
  ; "tlc5620", tlc5620
  ; "sirc_tx", sirc_tx
  ; "sle4442", sle4442
  ; "pwm", pwm
  ; "nes_pad", nes_pad
  ; "sbus_tx", sbus_tx
  ; "dshot", dshot
  ; "xy2_x", xy2_x
  ; "xy2_y", xy2_y
  ; "caliper", caliper
  ; "i3c", i3c
  ; "sent_tx", sent_tx
  ; "j1850_tx", j1850_tx
  ; "cjtag", cjtag
  ; "pjdl", pjdl ~mode:4
  ; "lfast", lfast
  ; "mil1553_bc", mil1553_bc
  ; "mil1553_mon", mil1553_mon
  ; "arinc429_tx", arinc429_tx
  ; "spacewire_chars", spacewire_chars
  ; "spacewire_ds", spacewire_ds
  ; "iso7816", iso7816
  ; "iso7816_clk", iso7816_clk
  ; "knx_tx", knx_tx
  ; "mvb", mvb
  ; "ltc", ltc
  ; "dcc", dcc
  ; "opentherm", opentherm
  ; "adb_host", adb_host
  ; "adb_keyboard", adb_keyboard ~address:2
  ; "joybus_console", joybus_console
  ; "joybus_controller", joybus_controller
  ; "iebus_master", iebus_master
  ; "iebus_slave", iebus_slave
  ; "railcom_station", railcom_station
  ; "railcom_decoder", railcom_decoder
  ; "railcom_sender", railcom_sender
  ; "railcom_detector", railcom_detector
  ; "kaseikyo_tx", kaseikyo_tx
  ; "denon_tx", denon_tx
  ; "lego_pf", lego_pf
  ; "rc_mm", rc_mm
  ; "fdxb", fdxb
  ; "mfm_encode", mfm_encode
  ; "mfm_write", mfm_write
  ; "bissc_master", bissc_master
  ; "bissc_slave", bissc_slave
  ; "hdq_host", hdq_host
  ; "hdq_gauge", hdq_gauge
  ; "svi2_cpu", svi2_cpu
  ; "svi2_cpu_svt", svi2_cpu_svt
  ; "svi2_vr", svi2_vr
  ; "svi2_vr_svt", svi2_vr_svt
  ; "rvswd_probe", rvswd_probe
  ; "rvswd_probe_rx", rvswd_probe_rx
  ; "rvswd_dm", rvswd_dm
  ; "rvswd_dm_reply", rvswd_dm_reply
  ; "keeloq_cipher", keeloq_cipher
  ; "keeloq_tx", keeloq_tx
  ; "keeloq_key", keeloq_key
  ; "keeloq_low", keeloq_low
  ; "adat_frame", adat_frame
  ; "adat_line", adat_line
  ; "swire_master", swire_master
  ; "swire_slave", swire_slave
  ; "tm1637_bus", tm1637_bus
  ; "tm1637_regs", tm1637_regs
  ; "tm1637_ctl", tm1637_ctl
  ; "onkyo_ri_tx", onkyo_ri_tx
  ; "onkyo_ri_rx", onkyo_ri_rx
  ; "rc6_tx", rc6_tx
  ; "em4100_tx", em4100_tx
  ; "qi_tx", qi_tx
  ; "morse_tx", morse_tx
  ; "pxx1_crc", pxx1_crc
  ; "pxx1_tx", pxx1_tx
  ]
