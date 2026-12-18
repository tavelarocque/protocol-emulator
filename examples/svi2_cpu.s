; svi2_cpu: generated from model/firmware.ml by bin/firmware_src.ml.
; Assemble or run it with pe_sim (bin/pe_sim.ml). Names in [brackets]
; are definitions in model/firmware.ml.
;
; SVI2, the serial VID interface 2.0 of AMD processors: the bus on which a
; processor (the master) sets the voltages of its voltage regulator (the
; slave) and the regulator reports back. Three wires: SVC, the clock,
; always from the processor; SVD, data, open-drain, from the processor,
; which the regulator holds low to acknowledge; SVT, telemetry, from the
; regulator. The chip can be both ends at once, on four threads:
; [svi2_cpu] (thread 0) makes the clock and sends commands,
; [svi2_cpu_svt] (thread 1) reads the telemetry, [svi2_vr] (thread 2)
; takes and acknowledges commands, and [svi2_vr_svt] (thread 3) sends
; telemetry. Each end has pins of its own, so a chip can also be one end
; only; on one chip the two ends are joined outside.
;
; SVD works as I2C does. A command is a START (SVD falls while SVC is
; high), 27 bits, each read by the regulator as SVC rises, and a STOP
; (SVD rises while SVC is high); SVD changes only while SVC is low,
; except at START and STOP. The 27 bits are three bytes, most
; significant bit first, each followed by an ACK bit in which the
; processor lets SVD go and the regulator holds it low if it takes the
; byte. After the third ACK the processor holds SVD low through one more
; clock and then makes the STOP. Byte 1 is the fixed 11000, the VDD1
; select bit, the VDD2 select bit and a 0; byte 2 is PSI0_L and VID bits
; 7-1; byte 3 is VID bit 0, PSI1_L, TFN (telemetry control), the
; load-line slope trim (3 bits) and the offset trim (2 bits). The VID
; sets the voltage of the domains selected: 1.55 V less 6.25 mV for each
; step, 0xF8 to 0xFF off. A regulator acts on a command only after its
; STOP.
;
; SVT is framed the same way, with the regulator driving it: START, the
; bits, one more clock with SVT low, STOP. A telemetry report is 20 bits:
; 2 for its type (00 voltage and current of VDD1, 01 the same of VDD2, 11
; both voltages), then a 9-bit voltage, then 11 more bits (a 0 and an
; 8-bit current, or the other domain's voltage). Two bits, 10, are
; instead VOTF complete: the regulator has reached the voltage it was
; last given. SVC runs all the time, so the regulator can report
; whenever it has something; the two wires are read independently, and
; a report may be sent while a command is.
;
; [svi2_cpu] makes SVC from side-set, a period of 16 ticks, low for 8
; and high for 8 (ticks 0-7 and 8-15 in the comments). It changes SVD at
; tick 2, and makes START and STOP at tick 12. While it has no command it
; looks once a period for one: autopull refills the OSR when an OUT
; empties it, if the host has given a word, and [jmp !osre] tells which;
; so it never waits on the FIFO and the clock never stops. It builds
; byte 1 in the ISR from the fixed bits and the host's two select bits,
; sends the three bytes from the OSR, and reads each ACK bit at tick 10.
; It gives the host the three ACK bits, and the clock stops while the
; RX FIFO is full: the host must take them. The domain word starts a
; command only when the second word follows: the bus is quiet until it
; comes.
;
; [svi2_vr], the regulator's side, finds a START (SVD falling with SVC
; high), reads every bit as SVC rises, and holds SVD low from the
; falling edge before an ACK bit to the falling edge after it. It does
; not acknowledge byte 1 unless the fixed bits are 11000 and the last bit
; is 0, and then leaves the command alone; bytes 2 and 3 it always
; acknowledges. It hands the host a command only after the clock with
; SVD low and the STOP; anything else it drops, and looks for the next
; START. Two commands fill its RX FIFO, and while it is full the thread
; waits and misses commands: the host must take them promptly.
;
; [svi2_vr_svt] sends the reports the host gives it: START just after a
; rising edge of SVC, each bit just after a falling edge, then the clock
; with SVT low, and STOP just after the next rising edge; then a clock
; with SVT high before the next START, so that the reader has time to
; hand its report over. SVT stays high while the host gives nothing.
; [svi2_cpu_svt] finds a START on SVT (SVT falling with SVC high), reads
; each bit as SVC rises, reads 18 more bits or none by the first two,
; and gives the host a report only after the clock with SVT low and a
; STOP. It reads SVC from thread 0's own pin. Two reports fill its RX
; FIFO, and while it is full the thread waits and misses reports: the
; host must take them promptly.
;
; The regulator's two threads follow SVC as they see it, through the
; input synchroniser; they keep up with the processor's clock at any
; CLKDIV, 1 included (sim/test_svi2.ml runs them at 1 to 6 and 10). A
; tick of 125 ns (CLKDIV 5 at 40 MHz) is SVC at 500 kHz; regulators take
; SVC from 100 kHz to tens of MHz.
;
; Pins: the processor: P0 = SVC (push-pull), P1 = SVD (open-drain), P2 =
; SVT (input). The regulator: P3 = SVC (input), P4 = SVD (open-drain), P5
; = SVT (push-pull). Joined: P0 to P3, P1 to P4, P5 to P2. The lines are
; at the processor's I/O voltage, not the chip's: use level shifters.
; Config: [svi2_cpu_config], [svi2_cpu_svt_config], [svi2_vr_config],
; [svi2_vr_svt_config], all with the same CLKDIV, started together.
;
; Host protocol: thread 0: TX two words a command ([svi2_cpu_words]): the
; select bits (bit 1 VDD1, bit 0 VDD2), then byte 2 in bits 15-8 and byte
; 3 in bits 7-0; RX one word a command, the three ACK bits (bit 2 the
; first), 1 where SVD was not held: 0 is every byte acknowledged.
; Thread 2: RX two words a command taken: byte 1, then bytes 2 and 3.
; Thread 3: TX a report ([svi2_report_words]): its bits 19-4, then its
; bits 3-0; or the one word 0x8000 for VOTF complete. Thread 1: RX the
; same, a report read (two words) or VOTF complete (0x8000).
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
