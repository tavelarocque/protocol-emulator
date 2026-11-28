# Notes: low-speed USB host firmware

## Result, up front
I did not finish a working packet engine. `usb_ls.s` is a 3-instruction placeholder that drains
the host words and keeps OE# high. It sends no packets and pushes no words, so it fails every
functional check. I am handing it in this way on purpose instead of handing in code I have not
tested. Most of the session went into the receive-timing analysis below, and that left no budget
to write and debug the full program.

## What I read
- TASK.md, in full and in parts.
- isa.md, in full and in parts (I read it twice: once at the start, and again later to check the CRC, wait and mov semantics).
- Nothing outside this folder.

## pe_sim runs (5 in total)
1. `./pe_sim run x -help`: showed the run options (-config, -mode, -tx, -inputs, -stimulus, -cycles). It has no option for the bit sampler, so the sampler cannot be used.
2. `run t/t1.s` with stimulus t/s1.txt: timing probe. A pin write by the instruction in cycle c shows at c+1. Inputs are seen 2 cycles late. A `wait ... timeout` with T started at cycle w checks cycles w..w+T, and the vector instruction runs at w+T+1.
3. `asm t/t2.s`: the assembler accepts `.side_set`, `side V`, `set page`, numeric jmp targets, `.page` and `.align`.
4. `run t/t2.s`: confirmed four things. A CRC read gives the low half, then the frozen high half, then 0. `mov isr,isr` resets the ISR count and keeps its content. `jmp y--` at 0 wraps Y to 0xFFFF. Side-set works with 2 bits, which leaves a delay range of 0..3.
5. `asm usb_ls.s`: the placeholder assembles to 3 words.

I also wrote my own Python scripts. None of them run the simulator.
- t/crc.py: reference CRC5/CRC16. It matches every example in TASK.md.
- t/search.py: tested whether the CRC16 register can produce CRC5 bits. It can only after about 5800 zero bits, so that is not usable.
- t/winsim*.py: a model of edge-window receive timing, used to measure how much lateness the receiver tolerates.

## Design (as far as it got)
- Transmit: side-set (2 bits on VPO/VMO) so that every instruction holds the line level, with one copy of the slot code per level and an 8-cycle slot. The ones counter lives in Y. Word boundaries come from `!osre` with threshold 8. `set pins` drives OE#. CRC16 comes from the hardware register (poly 0xA001, init 0xFFFF, inverted output), restarted after the PID. CRC5 is done in software: I found a scheme with 11 rotations of a 16-bit word through OSR and ISR that keeps the message bits intact and leaves msg|crc5<<11 ready to send (about 28 words).
- Receive: one page per line level, with the page-relative timeout vector handling 1-bits. A 3-cycle wait window sits at 8m-1 cycles after the last edge. The design needs: a 2-byte lag so that the CRC is not pushed, a marker bit to form 0x100|byte, an SE0 check before each lagged push, and special handling for the PID.

## Main finding: receive is at the edge of what this core can do
With a device bit time of 7.88 cycles and timeout 2, the receiver has no timing slack at all. Any cycle by which a wait window starts late adds to the detection lateness, and that lateness never comes back down during runs of 1s. The per-byte work (marker, justify, save, lagged push, SE0 check) needs about 5-7 instructions. Only 4 registers exist, and the push must use the ISR in the single cycle gap between bytes, so that work cannot be spread over the bits of the next byte. My timing model gives these packet failure rates at 7.88 cycles, depending on how late the "first bit after a byte" event runs: about 0.03% at lateness 2/2, 3.4% at 2/3, and 25-30% at 3/3 or 2/4. I could not find a layout within 4 pages that reaches 2/2 and still detects SE0. The PID (type nibble only) and the SE0 dispatch each need one more flag that no register is free to hold.

## Program length
3 instructions (placeholder). The planned full design was estimated at 190-230 words.

## Confusing or possibly wrong in isa.md
- It never says what `push` does when the ISR count is 0 (no word, or a word of 0).
- "ISR count ... stops at 16" combined with "!isrf reads full until a push": I had to test that writes of `isr` reset the count.
- The CRC freeze behaviour (a read stops the register following data until it is written) is easy to miss. It also makes the register useless as general storage.
- isa.md documents the bit sampler, but pe_sim offers no way to configure it. For receiving NRZI with drift it would have been the natural tool.
- The timeout vector is a single full address while `jmp` is page-relative. That is powerful, but it means all timeout dispatch has to go through PAGE, and with only 4 pages it is the main limit on the design.

## Rule breaks
None that I know of.
