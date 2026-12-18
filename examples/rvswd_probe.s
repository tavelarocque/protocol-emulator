; rvswd_probe: generated from model/firmware.ml by bin/firmware_src.ml.
; Assemble or run it with pe_sim (bin/pe_sim.ml). Names in [brackets]
; are definitions in model/firmware.ml.
;
; RVSWD, the two-wire debug interface of WCH's CH32V RISC-V
; microcontrollers: a debug probe reads and writes the registers of the
; chip's debug module (the RISC-V debug spec's DMI: a 7-bit address and 32
; bits of data) over SWCLK, a clock always from the probe, and SWDIO, a
; data line both ends drive, open-drain with a pull-up. WCH publishes no
; description of it. The framing here is the one in the bit-banged probe
; of ch32fun's minichlink (cnlohr/ch32fun, funprog/funprog_rvswdio.h, as
; cnlohr/esp32s2-cookbook implements it in bitbang_rvswdio_esp32s2.h:
; MCFWriteReg32 and MCFReadReg32 in mode 2, the one it uses for the
; CH32V20x and CH32V30x), which its authors worked out from the chips and
; from perigoso's sigrok decoder for RVSWD; that decoder names the same 52
; bits. The chip can be both ends at once, on four threads: [rvswd_probe]
; (thread 0) makes the clock and sends reads and writes, [rvswd_probe_rx]
; (thread 1) reads a read's answer, [rvswd_dm] (thread 2) is the debug
; module's side that takes writes and tells its host of reads, and
; [rvswd_dm_reply] (thread 3) answers reads. Each end has pins of its
; own, so the chip can also be one end only, to a real probe or a real
; chip.
;
; Idle, both lines are high. A frame is a START (SWDIO falls while SWCLK
; is high), 52 bits, one more clock with SWDIO low and a STOP (SWDIO rises
; while SWCLK is high). Otherwise SWDIO changes only while SWCLK is low,
; and a bit is its level as SWCLK rises. The bits, most significant
; first: 0-6 the address and 7 the op (1 write, 0 read), from the probe;
; 8 their parity, even (the nine bits have an even number of ones); 9-11
; with SWDIO let go by both ends (ch32fun reads them and ignores them, so
; here they are left to the pull-up and read 1); 12 and 13, 0 from the
; probe; 14-45 the data, from the probe in a write and from the target in
; a read; 46 the data's parity, even, from the same end; 47-49 let go
; again; 50 a 1 and 51 a 0 from the probe. The CH32V103's longer frame
; (84 bits, the target echoing the address and giving a status) is not
; done.
;
; [rvswd_probe] makes SWCLK from side-set, a bit 16 ticks, low for 8 and
; high for 8 (ticks 0-7 and 8-15 in the comments): it changes SWDIO at
; tick 1, and makes START 4 ticks before the first fall and STOP 4 ticks
; after the last rise. It waits for a header word; a write's two data
; words it takes before the START, so a frame never stops half way. The
; parities come from the CRC register (polynomial 1: bit 0 is the parity
; of the bits OUT has sent), over what it means to send. In a read it
; lets SWDIO go from bit 14 to bit 50 and reads nothing itself:
; [rvswd_probe_rx] follows the frame on the probe's own pins (SWCLK as it
; is driven, SWDIO through the input synchroniser), skips writes, reads
; bits 14-46 of each read as SWCLK rises, and checks their parity on its
; CRC register, which follows IN.
;
; [rvswd_dm] and [rvswd_dm_reply] follow SWCLK through the input
; synchroniser and check the header's parity; a frame with it wrong they
; leave alone. [rvswd_dm] tells its host of each read as soon as the
; parity bit is in, and gives it a write only after the data's parity
; checks, the clock before STOP has SWDIO low and the STOP comes; any
; other write it drops. [rvswd_dm_reply] answers a read from the replies
; its host loads, an address and a value each, taken one a read in the
; order loaded: if the reply is for the address read it puts the value on
; SWDIO, a bit just after each fall of SWCLK, then its parity, and lets
; go at bit 47; a reply for another address is dropped, and then, as
; with no reply loaded, SWDIO is left to the pull-up and the probe reads
; all ones with the parity wrong. Its parity is made over the value it
; means to send, so a bit that something else forces on the wire shows
; as a parity error at the probe. Each reply comes in at once from the
; TX FIFO (autopull), so a host must load a reply whole, between reads.
;
; Timing: [sim/test_rvswd.ml] runs all four threads at one CLKDIV from 1
; to 6 and 10. A tick of 50 ns (CLKDIV 2 at 40 MHz) is SWCLK at 1.25 MHz.
; The debug module's threads need about 16 of their ticks a period of
; SWCLK; a faster probe needs them at a smaller CLKDIV than the probe's.
;
; Pins: the probe: P0 = SWCLK (push-pull), P1 = SWDIO (open-drain). The
; debug module: P2 = SWCLK (input), P3 = SWDIO (open-drain). Joined: P0 to
; P2, P1 to P3, with a pull-up on SWDIO. The lines are at the target's
; I/O voltage, 3.3 V on a CH32V: use level shifters if the chip's differ.
; Config: [rvswd_probe_config], [rvswd_probe_rx_config], [rvswd_dm_config]
; and [rvswd_dm_reply_config], all with the same CLKDIV, started
; together; each thread's CRC polynomial is 1.
;
; Host protocol: thread 0: TX a read as one word, the address in bits
; 15-9 and bits 8-0 zero; a write as three, the address in bits 15-9, bit
; 8 set and bits 7-0 zero, then data bits 31-16 and 15-0
; ([rvswd_read_words], [rvswd_write_words]). Thread 1: RX three words a
; read: data bits 31-16, 15-0, then 0 if the parity was right (1 if not,
; which is also what no answer gives: 0xFFFF, 0xFFFF, 1). Thread 2: RX a
; read as one word, the nine header bits as they came (bits 8-2 the
; address, bit 1 the op, bit 0 the parity); a write as three, the
; header the same way (bit 1 set), then data bits 31-16 and 15-0. Thread
; 3: TX a reply as three words, the address, then bits 31-16 and 15-0
; ([rvswd_reply_words]). Each RX FIFO holds one frame's words: the host
; must take them before the next frame ends, or the thread misses
; frames.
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
