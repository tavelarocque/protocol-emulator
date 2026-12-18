; mfm_write: generated from model/firmware.ml by bin/firmware_src.ml.
; Assemble or run it with pe_sim (bin/pe_sim.ml). Names in [brackets]
; are definitions in model/firmware.ml.
;
; MFM, the write data line ([mfm_encode] on thread 0 makes the cells):
; each word from thread 0 is 16 cells, the first lowest, 0 for a flux
; transition. A cell is 8 ticks; a transition is a pulse of 2 ticks low,
; as a floppy drive's write data input takes it (it is active low and
; reverses the head's current at each pulse's leading edge). Between
; transitions the line is high, and so it stays when thread 0 has no
; word ready.
;
; Pins: P0 = the write data line, push-pull (to the drive through a
; non-inverting open-collector buffer such as a 7407, as the drive's
; input is pulled up). Config: [mfm_write_config]: out_base 0, set_base 0, set_count 1;
; threshold 16; autopull; a tick of an eighth of a half cell: 125 ns at
; 500 kbit/s (CLKDIV 5 at 40 MHz, 1 at 8 MHz), 250 ns at 250 kbit/s
; (CLKDIV 10 at 40 MHz).
cell:   out pins, 1 [1]         ; 0..1: a transition is a pulse low
        set pins, 1 [4]         ; 2..6
        jmp cell                ; 7
