; onkyo_ri_tx: generated from model/firmware.ml by bin/firmware_src.ml.
; Assemble or run it with pe_sim (bin/pe_sim.ml). Names in [brackets]
; are definitions in model/firmware.ml.
;
; Onkyo RI (Remote Interactive), the control link between Onkyo audio
; components: one signal on the tip of a 3.5 mm jack, the sleeve ground,
; at logic levels (5 V TTL), low while idle and high in a pulse. A
; message is a 12-bit code, most significant bit first, in pulse-distance
; code: a header (3 ms high, 1 ms low), then each bit a 1 ms pulse
; followed by 1 ms low for a 0 or 2 ms low for a 1, then a footer (a
; 1 ms pulse) and 20 ms low before the next message. There is no
; published specification; these are the times of docbender's OnkyoRI
; library for Arduino (Onkyo_send_blocking/OnkyoRI.cpp), the public
; description followed here. What the codes mean depends on the component; Janusz
; Kostorz's decoder for sigrok has a list of them (0x02F amplifier
; power on, 0x020 amplifier input CD, 0xF1B CD play). A component that
; sends codes to another (a CD player switching the amplifier to its
; input when it starts to play) and one that takes them are both here,
; on two threads with programs of their own.
;
; [onkyo_ri_tx] sends: the host gives each code and the program makes
; every edge, exactly: the header, the bits, the footer and the 20 ms
; gap after it, which it keeps before the next header even when the
; next code is already waiting. Each bit is read from the OSR in its
; pulse, and the low after the pulse is one of two loops.
;
; [onkyo_ri_rx] receives, from another component or from the sender on
; the same chip: it takes a rise as a header's only if the line is still
; high 1.8 ms later (a bit's pulse is 1 ms), then reads each bit 1.5 ms
; after its pulse ends, half way between a 0's next pulse and a 1's: the
; line high again is a 0, still low a 1. [in pins] keeps those levels in
; the ISR, so the code is their complement. After the 12th bit's low
; comes the footer's pulse, and then the line must stay low: no rise for
; 3.6 ms after the footer ends (any bit's low is 2 ms at most), which a
; [wait ... timeout] measures. Every other wait inside a message has
; the same time limit, 2 ms (TIMEOUT 40): a header that stays high more
; than 4 ms, a low after the header or a pulse longer than about 2 ms, or
; a 1's low longer than 3.5 ms, and the message is dropped. One
; vector takes every timeout and tells the end of a message from a
; message cut short by Y, which holds 31 only while the footer's low is
; timed. A good code goes to the host; nothing is said of a bad one. A
; code waits in the RX FIFO until the host takes it, and while four wait
; the receiver misses what comes.
;
; Pins: P0 = the sender's line, push-pull; P1 = the receiver's input.
; On one chip the two are joined (the test joins them); a chip that is
; only one component uses one of them, the other's program not loaded.
; An RI jack carries 5 V logic: a 3.3 V chip needs a level shifter, or a
; divider on its input. Config: [onkyo_ri_tx_config]: set_base 0,
; set_count 1; threshold 16; out most significant bit first.
; [onkyo_ri_rx_config]: in_base 1; threshold 16; in most significant bit
; first; timeout 40, timeout_vector [onkyo_ri_rx_tmo]. Both: a tick of
; 50 us (CLKDIV 2000 at 40 MHz, 500 at 10 MHz). Enable the sender before
; making P0 push-pull: the program drives it low.
;
; Host protocol: TX (sender), one word a code, the code in bits 11-0
; ([onkyo_ri_words]). RX (receiver), one word a code received, in bits
; 11-0.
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
