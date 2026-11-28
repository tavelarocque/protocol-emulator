# Task: JTAG (IEEE 1149.1) controller firmware for the protocol emulator

You are writing firmware for a small programmable I/O chip, the protocol
emulator. You have never seen its source. Everything you may use is in this
directory:

- `isa.md`: the instruction set, its timing and the assembler syntax. It
  mentions files elsewhere in a repository (`model/...`, `hw/...`,
  `docs/info.md`); you do not have them and must not look for them.
- `pe_sim`: the assembler and a simulator of the chip (the reference model
  the hardware is checked against every cycle). `./pe_sim asm FILE.s`
  assembles; `./pe_sim run FILE.s -help` explains how to run a program on
  thread 0 with a configuration, pin modes and words pushed to the TX FIFO,
  and prints every change of the pins' outputs, with the cycle number.

Rules for this test, which is measuring how easy the chip is to program:
- Read only the files in this directory, and write only here. Do not open
  anything elsewhere on the machine (no repository, no other firmware, no
  searching the filesystem). Your general knowledge of JTAG (IEEE 1149.1)
  and of similar programmable I/O blocks is fine.
- Keep `notes.md` as you go: what you read, your design, every run of
  `pe_sim`, every mistake you found and how. Be honest; the notes are part of
  the result.

## What to build

Firmware for thread 0 that makes the chip a JTAG controller: the side of an
IEEE 1149.1 test access port (TAP) that a debug probe or a boundary-scan
tester plays. The chip drives TCK, TMS and TDI, reads TDO, walks the TAP's
state machine, and runs the commands the host asks for: a reset, an
instruction register (IR) scan, a data register (DR) scan, and idle clocks.
It hands every bit the TAP shifts out to the host microcontroller. The
chip's core clock is 50 MHz: one cycle is 20 ns, and the thread may run
every cycle.

The receiver is a logic analyser's JTAG decoder together with a test that
checks the timing below. Everything you need to know is here.

### Pins

| Pin | Signal | Mode | Driven by |
|---|---|---|---|
| P0 | TCK, the test clock | push-pull (`-mode 0=pp`) | chip |
| P1 | TMS, test mode select | push-pull (`-mode 1=pp`) | chip |
| P2 | TDI, test data in (to the TAP) | push-pull (`-mode 2=pp`) | chip |
| P3 | TDO, test data out (from the TAP) | input (the default) | TAP |
| P4 to P7 | unused | input (the default) | nobody |

The modes in the table are required. There is no TRST line. When the TAP
does not drive TDO, a pull-up holds it at 1.

### The TAP and its state machine

The TAP is a 16-state machine that moves on every rising edge of TCK, to
one of two next states chosen by the level of TMS at that edge:

| State | Next with TMS 0 | Next with TMS 1 |
|---|---|---|
| Test-Logic-Reset | Run-Test/Idle | Test-Logic-Reset |
| Run-Test/Idle | Run-Test/Idle | Select-DR-Scan |
| Select-DR-Scan | Capture-DR | Select-IR-Scan |
| Capture-DR | Shift-DR | Exit1-DR |
| Shift-DR | Shift-DR | Exit1-DR |
| Exit1-DR | Pause-DR | Update-DR |
| Pause-DR | Pause-DR | Exit2-DR |
| Exit2-DR | Shift-DR | Update-DR |
| Update-DR | Run-Test/Idle | Select-DR-Scan |
| Select-IR-Scan | Capture-IR | Test-Logic-Reset |
| Capture-IR | Shift-IR | Exit1-IR |
| Shift-IR | Shift-IR | Exit1-IR |
| Exit1-IR | Pause-IR | Update-IR |
| Pause-IR | Pause-IR | Exit2-IR |
| Exit2-IR | Shift-IR | Update-IR |
| Update-IR | Run-Test/Idle | Select-DR-Scan |

Five rising edges with TMS 1 bring the TAP to Test-Logic-Reset from any
state. In Capture-xR the selected register loads its value; at each rising
edge that leaves Shift-xR (to Shift-xR again or to Exit1-xR) the register
shifts by one bit: it takes TDI's level at that edge as its new bit and
the controller reads TDO's level at that edge as the bit shifted out.
Shifting is least significant bit first, both ways. Update-xR latches what
was shifted in.

### The four commands, as TMS paths

Every command starts and ends in Run-Test/Idle, and each is exactly this
row of TCK pulses, TMS given at each rising edge in order:

| Command | TMS at each rising edge | Pulses |
|---|---|---|
| Reset | 1, 1, 1, 1, 1 (to Test-Logic-Reset), then 0 (to Run-Test/Idle) | 6 |
| IR scan of n bits | 1 (Select-DR-Scan), 1 (Select-IR-Scan), 0 (Capture-IR), 0 (Shift-IR); then n pulses that shift bits 0 to n-1, with TMS 0 on the first n-1 and 1 on the last (to Exit1-IR); then 1 (Update-IR), 0 (Run-Test/Idle) | n + 6 |
| DR scan of n bits | 1 (Select-DR-Scan), 0 (Capture-DR), 0 (Shift-DR); then n pulses that shift bits 0 to n-1, TMS 0 on the first n-1 and 1 on the last (to Exit1-DR); then 1 (Update-DR), 0 (Run-Test/Idle) | n + 5 |
| Idle of m clocks | 0, m times (the TAP stays in Run-Test/Idle) | m |

n is 2 to 32 for an IR scan (IEEE 1149.1 asks for at least 2 instruction
bits) and 1 to 32 for a DR scan; m is 1 to 255. TDI matters only at the n
pulses that shift a bit (its level there is that bit); at every other pulse
the TAP does not read TDI and it may be anything. TMS matters at every
pulse.

This narrows JTAG on purpose. The Pause states, which a scan may pass
through to wait in the middle, are never used: the receiver's decoder
counts one bit too many in a scan that passes through them. A scan never
goes from Update-xR straight to the next Select-DR-Scan; it always returns
to Run-Test/Idle first, so that every command looks the same wherever it
falls in a run. Every run starts with a reset, because the TAP's state at
power-up is not known to the controller.

### When the pulses happen

The TAP is scripted in advance and cannot react to the chip: it does not
watch TCK. So the sheet fixes when every TCK pulse happens. TCK idles low
between pulses (IEEE 1149.1 guarantees that a TAP keeps its state while
TCK is stopped at 0), and a pulse is one high phase of TCK.

Time is divided into slots of 50 cycles (1 us, a TCK of 1 MHz), numbered
s = 0, 1, 2, ... The pulse of slot s rises at cycle 2000 + 50s and falls
25 cycles later, at 2025 + 50s; those are its places. Commands are
numbered in the order the host asks for them. Command 0's first pulse is
in slot 0. A command's pulses take consecutive slots. After each command's
last pulse comes one idle slot with no pulse, and the next command's first
pulse is in the slot after that. So if a command's first pulse is in slot s
and it has p pulses, the next command's first pulse is in slot s + p + 1.

TCK is high when the run starts (the outputs reset to 1). It must be driven
low no later than cycle 100 and stay low until slot 0. That first fall is
not a JTAG event: the TAP moves only on rising edges.

Timing limits, all checked:

1. Every rising edge must be within +-2 cycles (+-40 ns) of its place, and
   every falling edge within +-2 cycles of its place, counted from cycle 0
   of the run: an error must not add up.
2. TCK has no other edges: the first fall, then exactly one pulse in each
   slot of a command, none in an idle slot, and none after the last
   command's idle slot. After it TCK stays low until the run ends.
3. Setup and hold. In `pe_sim`'s output, if TCK first shows high at cycle E
   and first shows low again at cycle F, no `pins` line at a cycle from
   E - 1 to F - 1 may show a change of TMS, and, for the pulses that shift
   a bit, of TDI. So TMS and TDI are set at least 2 cycles (40 ns) before
   TCK rises and held while it is high; they may change in cycle F, when
   TCK falls, or later. The bit the TAP reads is the level in cycle E.

### The TAP

The TAP drives TDO only in Shift-IR and Shift-DR. The bit read at a
rising edge is on TDO from 3 cycles after the place of the falling edge
before that rising edge until 3 cycles after the place of the falling edge
of the same pulse; at all other times TDO is left to the pull-up. So bit 0
of a scan appears 3 cycles after the falling edge of the pulse that enters
Shift-xR, and the TAP lets TDO go 3 cycles after the falling edge of the
pulse that leaves it. This is the usual JTAG rule: the TAP changes TDO on
the falling edge of TCK, the controller reads it on the rising edge. The
firmware must read every bit from the TDO pin; nothing else carries it.

In an IR scan the TAP's first two bits out are 1 and then 0, as IEEE
1149.1 requires of the instruction register's capture; every other bit,
of every scan, can be anything.

### An example

The host asks for a reset, an IR scan of 4 bits shifting in 0x2, and a DR
scan of 8 bits shifting in 0xA5. The TAP shifts out 0x5 in the IR scan and
0x3C in the DR scan.

| Slot | Rising edge at cycle | Command | TMS | TDI shifted in | TDO read | TAP moves to |
|---|---|---|---|---|---|---|
| 0 to 4 | 2000 to 2200 | 0, reset | 1 each | | | Test-Logic-Reset at the latest after slot 4 |
| 5 | 2250 | 0, reset | 0 | | | Run-Test/Idle |
| 6 | none | idle | | | | |
| 7 | 2350 | 1, IR scan | 1 | | | Select-DR-Scan |
| 8 | 2400 | 1 | 1 | | | Select-IR-Scan |
| 9 | 2450 | 1 | 0 | | | Capture-IR |
| 10 | 2500 | 1 | 0 | | | Shift-IR |
| 11 to 14 | 2550 to 2700 | 1, bits 0 to 3 | 0, 0, 0, 1 | 0, 1, 0, 0 | 1, 0, 1, 0 | Shift-IR, then Exit1-IR at slot 14 |
| 15 | 2750 | 1 | 1 | | | Update-IR |
| 16 | 2800 | 1 | 0 | | | Run-Test/Idle |
| 17 | none | idle | | | | |
| 18 | 2900 | 2, DR scan | 1 | | | Select-DR-Scan |
| 19 | 2950 | 2 | 0 | | | Capture-DR |
| 20 | 3000 | 2 | 0 | | | Shift-DR |
| 21 to 28 | 3050 to 3400 | 2, bits 0 to 7 | 0 seven times, then 1 | 1, 0, 1, 0, 0, 1, 0, 1 | 0, 0, 1, 1, 1, 1, 0, 0 | Shift-DR, then Exit1-DR at slot 28 |
| 29 | 3450 | 2 | 1 | | | Update-DR |
| 30 | 3500 | 2 | 0 | | | Run-Test/Idle |
| 31 | none | idle | | | | |

Each pulse falls 25 cycles after it rises. The TAP puts the IR scan's bit
0 (a 1, the pull-up's level already) on TDO from cycle 2528, 3 cycles after
the falling edge of slot 10, which enters Shift-IR; it pulls TDO low for
bit 1 from 2578, lets it go for bit 2 from 2628, pulls it low for bit 3
from 2678, and lets go at 2728, 3 cycles after the falling edge of slot 14,
which leaves Shift-IR. In the DR scan it pulls TDO low from 3028 to 3128
(bits 0 and 1), lets it go for bits 2 to 5, pulls it low from 3328 to 3428
(bits 6 and 7), and lets go.

### The host interface

The host (a microcontroller) feeds the chip 16-bit words through the TX FIFO
(4 deep) and reads 16-bit words back from the RX FIFO. What the words mean
is fixed by this sheet:

- A reset: one word, 0x1000.
- An IR scan of n bits (n from 2 to 32): the word 0x2000 plus n, then the
  bits to shift in, in data words.
- A DR scan of n bits (n from 1 to 32): the word 0x3000 plus n, then the
  bits to shift in, in data words.
- An idle of m clocks (m from 1 to 255): one word, 0x4000 plus m.
- Data words: one word for n up to 16, two for n from 17 to 32. Bit k of
  the scan (bit 0 is shifted first) is bit k mod 16 of data word k div 16.
  Bits beyond the scan's n are 0.
- The words of one command follow those of the command before with nothing
  between them. A run's first command is always a reset; resets and idles
  may come again later.
- For every IR scan and every DR scan, the firmware pushes the bits the TAP
  shifted out to the RX FIFO, packed the same way: one word for n up to 16,
  two for n from 17 to 32, bit k of the scan (bit 0 read first) in bit
  k mod 16 of word k div 16, every bit beyond n 0. Those words, in the order
  of the scans, and no other words. A reset or an idle pushes nothing.

So the example above arrives as the five words 0x1000, 0x2004, 0x0002,
0x3008, 0x00A5, and the firmware pushes 0x0005, then 0x003C. A DR scan of
20 bits shifting in 0xABCDE is the three words 0x3014, 0xBCDE, 0x000A, and
the TAP's 20 bits come back as two words.

The host sends only the words defined above.
All line coding, framing and timing must be done by the firmware.

The TMS paths of every command, the shift bits' TMS, putting every TDI bit
out in order, reading TDO, the pulses, the idle slots and putting the TDO
bits together into words are the firmware's: nothing in a word says what a
line does or when.

A run is 1 to 12 commands. The test writes the run's words to one file,
one per line, and the TAP's levels to another, and runs
`./pe_sim run jtag.s -tx FILE -stimulus FILE2 -cycles N` followed by the
arguments in `run_args.txt`, from reset, once for each run. If the slot in
which another command would start (the slot after the last command's idle
slot) is S, then N is 2000 + 50 x (S + 2); for the example, S is 32 and N
is 3700. The stimulus file has lines `CYCLE HEX`, bit k of HEX being the
level outside on Pk (P3 is TDO; the bits of the other pins mean nothing
here and are 1); for the example it is

    0 ff
    2578 f7
    2628 ff
    2678 f7
    2728 ff
    3028 f7
    3128 ff
    3328 f7
    3428 ff

The rx words may be pushed at any time in the run, as long as they come in
order. In the simulator, the TX FIFO is refilled as soon as it has room, so
you do not need to worry about the host being slow. When the words have
run out, the chip must leave TCK low.

## What to hand in (all in this directory)

1. `jtag.s`: the program.
2. `run_args.txt`: one line with the extra arguments for `pe_sim run`: the
   `-config` and `-mode` flags your program needs, and no other flag. Not
   `-tx`, `-stimulus` or `-cycles`: the test gives those.
3. `notes.md`, as above, ending with: the program's length in instructions,
   and anything about the chip that was confusing or that you think is
   wrong in `isa.md`.

Test your work with `pe_sim` until you are confident. Then stop: it will be
checked by a separate test that decodes the bus the way the receiver above
would, measures where every edge falls, and compares the words you push
with the bits the TAP sent, on runs you have not seen.
