# Protocol emulator ISA, v2.6

This document describes the instruction set in prose. The normative version
is the executable model in `model/isa.ml`: where the two disagree, the model
wins and this document is the bug. Every hardware implementation of the core
is checked against that model. Paths named in this document are files in the
repository.

## Design goals

The core exists to bit-bang hardware protocols (UART, SPI, I2C, later JTAG,
SWD, PS/2) in firmware, loaded after fabrication. Three properties drive
every decision:

1. **Timing is visible in the source.** Every instruction takes exactly one
   clock cycle (one tick of its clock divider, with `clkdiv`), plus its
   delay field, unless it is explicitly waiting (on a pin, an empty FIFO,
   or a full FIFO). You can count cycles by reading the program.
2. **Protocol bugs fail safe.** Waits can time out instead of hanging the
   core forever when a bus wedges.
3. **The spec is executable and total.** Every 16-bit word decodes to a
   defined instruction, so the hardware can be differentially tested against
   the model on uniformly random program memory.

The architecture follows the RP2040's PIO. The first five rows are what it
adds; in the others at least one of the other three is ahead. The page
behind each cell is in [`comparison.md`](comparison.md).

<!-- compare:begin -->
| | This chip | RP2040 PIO | RP2350 PIO | TI PRU (AM335x) |
|---|---|---|---|---|
| A wrong bit on the wire, program unchanged | the injector: inverts one pin for a set number of clocks after the edge the host names | no hardware that counts edges; software can invert a pad (`OUTOVER`) | the same | none: the program's output register drives the pins |
| Recovering a sender's clock | the bit sampler, beside the program: four clocks to a bit are enough | in the program: the datasheet's Manchester receiver takes 12 clocks to a bit | the same | in the program; a shift register samples at a fixed rate |
| CRC | a register in each thread, any polynomial up to 32 bits, fed by the bits as they shift | not in PIO; the DMA controller does CRC-32 and CRC-16-CCITT on the words it moves | the same | CRC-32 in its Ethernet port; otherwise in the program |
| A wait that gives up | in the `wait` instruction: the host sets a limit, and the program jumps when it runs out | `WAIT` has no limit; a polling loop can count one, or the host can force a jump | the same | a wait is a polling loop, which can count its own limit |
| Open-drain pins | a mode of the pin: writing 1 releases it | by switching the pin's direction in the program | the same | none: a pin is an output or an input |
| Program memory | 256 words of 16 bits for each thread | 32 words of 16 bits, shared by four state machines | the same | 8 KB for each core, 2,048 instructions |
| Clock | 40 MHz | 133 MHz, or 200 MHz at a raised core voltage | 150 MHz | 200 MHz |
| Bit timing | a whole-number clock divider, and counted loops | a fractional clock divider, in steps of 1/256, and counted loops | the same | counted loops |
| Delay in an instruction | 0 to 15 clocks, less the bits side-set takes | 0 to 31 clocks, less the bits side-set takes | the same | none: a delay is more instructions |
| FIFOs | 4 words of 16 bits each way | 4 words of 32 bits each way, or 8 in one direction | the same | none: 8 KB of data memory for each core and 12 KB shared |
| Data behind the FIFOs | 1,024 words of 16 bits, played or recorded by the chip | 264 KB of memory, by DMA | 520 KB of memory, by DMA | the processor's whole memory, by load and store |
| Arithmetic | count down, and, or, xor, not, on 16 bits | count down, invert, reverse, on 32 bits | the same | a general-purpose 32-bit core: add, subtract, shift, logic, multiply |
| Programs at once | 4 threads | 8 state machines | 12 state machines | 2 cores |
| Pins for protocols | 8 | 30 | 30 or 48, by package | 16 out and 17 in for each core |
<!-- compare:end -->

## Machine state

- **Program memory:** 256 words of 16 bits for each thread, in four pages
  of 64. The host writes any of the four memories, or several at once;
  by default a write goes to the memories of threads 0 and 1, which gives
  two threads sharing one program. The memories are SRAM: reset does not clear them, and what they
  hold before the host loads them is undefined.
- **Threads:** 4 (v2.5; 2 before). Each has its own PC, PAGE,
  configuration, registers, FIFOs and program memory, so every thread
  executes an instruction every cycle.
- **`PAGE`**, 2 bits per thread: the page a `jmp` lands in (see `jmp`).
- **Per-thread registers**, all 16 bits:
  - `X`, `Y`: scratch and loop counters.
  - `OSR` (output shift register), with a count of bits shifted out since
    the last refill.
  - `ISR` (input shift register), with a count of bits shifted in since the
    last push.
  - When a thread is started, X and Y are 0, the ISR is empty and the OSR
    is empty: its count stands at `threshold`, so the first `out` with
    `autopull` fetches a word, and without it a `pull` comes first.
- **FIFOs**, 4 entries of 16 bits per thread:
  - TX FIFO: host to thread.
  - RX FIFO: thread to host.
- **Pins:** 8, each configured by the host as `input`, `push-pull`, or
  `open-drain`. A single shared output register drives them and resets to
  all ones, which is idle-high for UART and released for open-drain.

### Pin levels

| Mode | Pin's output bit = 0 | Pin's output bit = 1 |
|---|---|---|
| input | external level | external level |
| push-pull | 0 | 1 |
| open-drain | 0 | external level (released) |

For open-drain, writing 0 drives the line low and writing 1 releases it.
That is exactly I2C's wired-AND bus.

Because the output register resets to all ones, a push-pull pin is high
from the moment the host makes it push-pull until the firmware first writes
it. For a line that idles low (WS2812, for one), enable the thread before
making the pin push-pull, and have the firmware start by driving it low and
holding it there long enough to count as a reset.

### Input synchroniser

"External level" above means the level after the input synchroniser. A
signal from another device can change at any moment relative to the core
clock, and a flip-flop that samples it mid-change can hang between 0 and 1
for a while before settling (metastability), long enough for two parts of
the logic to read it differently. So every protocol pin's input passes
through two flip-flops in series before any logic uses it: a level that
arrives during cycle t is seen by the threads in cycle t + 2. The first
flop may go metastable; it has a whole cycle to settle before the second
samples it.

Both flip-flops hold 1 when the chip is reset, as an idle bus would read.
So in the first two cycles after reset every synchronised input reads
high, whatever level is on the pin: a pin held low from the start is
seen to fall in cycle 2.

The host can bypass the synchroniser per pin (SYNC_BYPASS). That is only
safe for a signal known to be stable whenever it is sampled, and it is
needed only where two cycles of delay are too many: the side-set SPI
controller samples MISO one clock after SCK falls, so it bypasses MISO,
which the slave changes only after that falling edge. A thread's own
output is read back without delay on a push-pull pin, and so is a 0 it
drives on an open-drain pin. On a released open-drain pin a thread reads
the external level, which passes through the synchroniser: another device
pulling the line low, or letting it go, is seen two cycles late.

### Per-thread configuration (written by the host)

| Field | Meaning |
|---|---|
| `start` | initial PC, anywhere in the thread's memory. While the thread is disabled, PAGE is the page `start` is in |
| `out_base`, `out_count` | first pin for `out pins` and `mov pins`; pin count for `mov pins` only (`out pins, n` writes `n` pins) |
| `set_base`, `set_count` | first pin and pin count for `set pins` |
| `in_base` | first pin for `in pins` |
| `threshold` | bits per word (1 to 16): when the OSR counts as empty and the ISR as full; one setting for both registers |
| `timeout_vector` | jump target when a `wait ... timeout` expires: a full address, so it can be in any page. PAGE is not changed by the jump |
| `timeout` | cycles (0 to 65535) a `wait ... timeout` may stall before it expires |
| `sideset_base`, `sideset_count` | first side-set pin, and how many of the delay field's top bits (0 to 3) are side-set values |
| `clkdiv` | 16 bits, 0 to 65535: the thread runs one cycle in every `clkdiv` (0 and 1: every cycle). Between those ticks it does nothing at all, so delays and wait timeouts count in ticks |
| `out_msb_first`, `in_msb_first` | shift direction (SHIFT register). OUT: take bits from the top of the OSR and shift it left. IN: shift the ISR left, new bits entering at the bottom. Off by default, which is least significant bit first |
| `autopull`, `autopush` | the OSR refills and the ISR empties by themselves (see `out` and `in`). Off by default |
| `crc_poly`, `crc_init` | the CRC register's polynomial, written low power first (bit 0 is the coefficient of the highest power), and the value it starts from; 32 bits each |
| `crc_invert`, `crc_in` | the CRC register reads inverted; it follows the bits IN shifts, not OUT's |

Pin ranges wrap modulo 8.

## Cycle semantics

On every clock cycle:

1. All threads see the same snapshot of pin levels, taken at the start of
   the cycle.
2. Each thread then does one of three things:
   - counts down its remaining delay, or
   - stalls (stays on the same instruction, no delay applied), or
   - executes its instruction, moves its PC, and loads its delay counter from
     the instruction's delay field.
3. Pin writes take effect at the end of the cycle. If two threads write the
   same pin in the same cycle, the higher-numbered thread wins.

A thread with `clkdiv` above 1 takes step 2 only on its ticks, one cycle in
every `clkdiv`; on other cycles it holds its whole state. Its first tick is
the first cycle it is enabled.

### The CRC register

Each thread has a 32-bit CRC register. It takes one bit from every OUT the
thread executes, whatever its destination (`out null` included), or, with
`crc_in`, from every IN and from no OUT. The bit is the first one that
instruction shifted: the lowest of its bits, or the highest with
`out_msb_first` (`in_msb_first` for IN). Protocols with a CRC shift one bit
at a time, so that is every bit. If the bit differs from the register's
bit 0, the register shifts right and the polynomial is added; otherwise it
only shifts. So a program that takes a host word apart with OUT while a CRC
is running feeds the register those bits too: unpack such words before the
CRC starts.

With the polynomial written low power first, that one rule is the CRC of
Ethernet (0xEDB88320, from all ones, sent inverted), USB (0xA001 for its
CRC-16) and CAN (its 15-bit polynomial reversed, from zero, with the bytes
shifted most significant bit first). A CRC narrower than 32 bits uses the
register's low bits.

`crc_poly` and `crc_init` are both in the register's own order, bit 0 being
the coefficient of the highest power: the reverse of the usual way of
writing them, so USB's CRC-16 polynomial 0x8005 is written 0xA001. The
register cannot be loaded: writing `crc` starts it from `crc_init` whatever
value is written, so a frozen register cannot be resumed where it stopped.
With `crc_poly` 1 and `crc_init` 0, bit 0 is the parity of the bits taken
so far (the SBUS firmware keeps its parity this way).

The register starts from `crc_init` whenever the thread is disabled, and
again whenever `mov` writes `crc`, from any source (`mov crc, null`). A read
with `mov` does not restart it: it gives the low 16 bits, shifts the
register down by 16, and freezes it, so it takes no more bits until the
next write of `crc` (see `mov`).

A read gives 16 bits, the low half first: CRC-32 of `123456789`
(0xCBF43926) reads 0x3926, then 0xCBF4, then 0 (0xFFFF with
`crc_invert`). Because the register shifts right, its bit 0 holds the
coefficient of the remainder's highest power. For a CRC sent least
significant bit first (Ethernet, USB) that is the usual value. For one
defined most significant bit first (CAN, CRC-8 0x07, CRC-16/XMODEM) the
register's low bits are the usual value bit-reversed, with the first bit
to send in bit 0: CRC-8 0x07 of `123456789` (check value 0xF4), with
`crc_poly` 0xE0 and the bytes shifted MSB first, reads 0x2F. A thread
that shifts OUT least significant bit first sends it as it is. With
`out_msb_first`, or to give the host the usual value, reverse it through
the ISR, which shifts the other way by default:

```
        mov osr, crc      ; 0x002F
        out null, 8       ; MSB first: the CRC's 8 bits now on top
        set y, 7
rev:    out x, 1          ; the register's bit 7 first
        in x, 1           ; IN LSB first: the first bit in ends lowest
        jmp y-- rev
        push              ; 0x00F4
```

### The packet buffer

A memory of 1024 words of 16 bits that can stand in for the host at one end
of one thread's FIFOs. The host fills it or reads it back while it is off.
Set to play, it is the source of one thread's TX FIFO: in any cycle that
starts with the pointer short of the end and that FIFO not full, one word
moves from the buffer into the FIFO and the pointer moves on. Set to
record, it is the sink of one thread's RX FIFO in the same way. The thread
cannot tell: it pulls and pushes as it always did, with a host that never
falls behind. That is what a protocol faster than the host port needs, and
10 Mbit Ethernet takes 625,000 words a second where the port can carry
260,000.

While the buffer plays into a FIFO the host cannot push to it, and while it
records from one the host cannot pop it. An end the chain owns (thread 1's
TX FIFO, thread 0's RX FIFO) is not the buffer's: it does nothing there.
The pointer wraps from 1023 to 0. Like the program memories the buffer is
SRAM: it answers a cycle after it is asked, and in a cycle in which it is
written it is not asked, so nothing is played in the cycle after a write.
Reset does not clear it.

**On-chip capture (v2.4).** Set to mode 3, the buffer records the 8
protocol pins itself, every clock cycle, without any thread or FIFO.
`CAP_CTRL` chooses which pins are watched and an optional trigger: a pin
and a level to wait for. When the capture starts (at once, or when the
trigger pin reaches its level) it writes one word; after that it writes
one each time a watched pin changes, and one after 256 cycles without a
change. Each word is `{delta[7:0], pins[7:0]}`: the levels of all 8 pins,
and the cycles since the previous word, less one. It stops when the
pointer reaches the end; `CAP_STATUS` and `uo_out[7]` then show that it is
done, and the host reads the words back a word at a time with the buffer
off. No FIFO is touched, so every thread can run a protocol while their
pins are recorded.

### The bit sampler

One block of hardware in front of the threads, for line codes too fast for
a thread to follow edge by edge. Recovering a sender's clock means timing
its edges, and a thread that needs a few instructions per edge cannot do
that for a bit that lasts four clocks. The sampler does that one job, and
hands the threads bits; everything after that is still firmware.

It listens to one pin and looks at it twice per clock cycle, on the rising
edge and on the falling edge, so at 40 MHz it has a sample every 12.5 ns.
Figures in this section are at 40 MHz, the clock the Ethernet tests use,
unless they say 50 MHz; at 50 MHz a sample is 10 ns.
(The falling-edge sample is the only flip-flop in the chip clocked on that
edge. It passes through a second, rising-edge flip-flop before any logic
uses it, as every input does.) Its three timing numbers count samples.

The sampler keeps a phase: the number of samples since the last edge it
accepted. Each sample:

- If the level changed and the phase has reached `blank`, the edge is
  accepted and the phase starts again from 0. An edge before that is
  ignored.
- Otherwise, if the phase has reached `wrap`, a bit time has gone by with
  no edge. Up to `misses` times in a row the phase starts again from 0
  anyway, so the bits keep coming at the pace of the last edge; after that
  the carrier is lost, and nothing more is recovered until the next edge.
  With `misses` at 7 the carrier is never lost.
- Otherwise the phase moves on by one.

A sample that leaves the phase at `sample`, with the carrier there, is a
recovered bit (its opposite, with `invert`).

That is enough for the two common families of code. Manchester code has an
edge in the middle of every bit and sometimes one between bits: with
`blank` at about three quarters of a bit the sampler locks to the middle
edges and ignores the others, the level just after a middle edge is the
bit, and one bit time without an edge is the end of the transmission
(`misses` 0). NRZ code has edges only between bits and not between equal
ones: `blank` 0 so that every edge restarts the phase, `sample` half a bit,
`wrap` one sample short of a bit, and as many `misses` as the code allows
equal bits in a row.

While the carrier is there, the recovered bits shift through an 8-bit
history, first bit lowest. With the sync word on, bits are passed on to the
threads only after the history has held that word: for Ethernet 0xD5, the
last byte before a frame. So link pulses, noise, and a transmission joined
half way through reach no thread.

A bit that is passed on shows on two pins as the threads see them, whatever
those pins' modes and whatever is on them outside: the bit on the sampler's
own pin, held until the next one, and a pulse one cycle long on the pin
after it (pin 0 after pin 7). A thread takes the bits with instructions it
already has: `wait 1 pin` on the pulse, `in pins, 1` for the bit, and
`wait ... timeout` on the pulse to find the end. Two edges are never
accepted less than `blank` + 1 samples apart, so with `blank` 5 the pulses
are at least three cycles apart and a three-instruction loop always keeps
up.

Three more settings fit it to slower lines and to codes with stuff bits.
All three are 0 after reset, which is everything above.

- **A prescaler.** With `prescale` n, from 1 to 1023, a sample is n whole
  clock cycles: the sampler looks at its pin once every n cycles, at the
  rising edge only. The three timing numbers still count samples, so a bit
  can last up to 32 n cycles: CAN at 125 kbit/s on a 10 MHz clock is 20
  samples of 4 cycles. The pulse for a bit then lasts until the next
  sample, n cycles, so a thread whose clock divider is also n sees each
  pulse in exactly one of its ticks, and its delays count samples.
- **A shift.** With `shift` k the recovered bit shows k pins on from the
  sampler's own pin and the pulse on the pin after that (counting round
  from 7 to 0). The input pin then still shows the line itself, for a
  thread that has to read it as it is: a CAN transmitter, which must see
  what the bus is doing now and not what the last bit was.
- **Stuff bits.** Some codes never send more than n equal bits in a row:
  after n of them the sender puts in one bit of the opposite level, which
  carries nothing. With `stuff` n, from 1 to 7, the sampler counts the run
  of equal recovered bits, and a bit that follows a run of exactly n and
  is their opposite is taken out: it is not passed on, does not enter the
  history, and counts as the first bit of the next run. A bit that follows
  a run of n and is the same again was not stuffing (an idle line, an
  end-of-frame mark, an error flag): it is passed on like any other, and
  so is every bit after it up to and including the next one that differs,
  which starts a run of one. So a frame that begins after an idle line
  begins with a bit that is passed on.

How much jitter it stands is set by the sample spacing and nothing else.
Each edge resets the phase, so what matters is the distance between two
neighbouring edges. With the settings for 10 Mbit Manchester at 40 MHz
(`blank` 5, `sample` 1, `wrap` 11), the edge between two bits may show one
sample late and still be ignored, and a middle edge may show two samples
early and still be accepted: 12.5 ns one way and 25 ns the other. At
50 MHz (`blank` 7, `sample` 2, `wrap` 14) it is 20 ns both ways. IEEE 802.3
asks a 10BASE-T receiver to accept edges up to 13.5 ns from where they
belong, which is 27 ns between neighbours (IEEE Std 802.3-2012, clause
14.3.1.3.1, "Receiver differential input signals"; the 13.5 ns covers the
encoder, the AUI cable, the transmitting MAU, the twisted pair and noise,
as budgeted in Annex B.4.1, and the UNH-IOL Clause 14 MAU test suite
checks it as test 14.2.2); this sampler does not meet that,
and no setting of it can, because a 12.5 ns or 10 ns sample is too coarse.
It receives from a sender with clean edges over a short cable.
`sim/test_ethernet_rx.ml` measures it: at 40 MHz every frame arrives with
each edge up to 6 ns off, at 50 MHz up to 10 ns.

### The output injector

A fault on demand, for testing what is at the other end of the wire. The
host names one pin, an edge on it to count to, and a window of clock cycles
after that edge; during the window the pin's pad shows the opposite of what
the program wrote. The program does not change, and on a push-pull pin it
cannot tell (an open-drain pin is read back from the line).

The thread's pin writes go to the pin register, as ever. The pads are driven
from a second register, loaded on the same clock edge with the same value,
except that the target pin is inverted while the window is open. So with the
injector off the pads are what they were in v2.5, cycle for cycle, and an
injected change starts and ends on a clock edge like any other pin change.

`INJ_CTRL` (`0x65`) says where:

| Bits | Field | Meaning |
|---|---|---|
| [2:0] | pin | the target pin |
| [4:3] | edge | which edges count: 1 rising, 2 falling, 0 or 3 either |
| [5] | arm | 1 arms, 0 disarms |
| [7:6] | | reserved: read back as written, no effect |
| [15:8] | K | which edge to act on, 1 to 255; 0 disarms |

`INJ_TIME` (`0x66`) says when, in whole clock cycles: [7:0] D, how long the
window is, and [15:8] O, how long after the edge it opens, each 0 to 255.
Both are counted in clock cycles and not in the thread's ticks, whatever its
clock divider.

- **Arming.** Writing `INJ_CTRL` with arm set and K not 0 starts the count
  again from K, clears the two flags below, and cancels a window that is
  open. Edges are counted from the cycle after the write takes effect.
- **Counting.** An edge is a change of the pin register, not of the pad, so
  the injector never counts an edge it made itself, and an edge counts even
  if the pin is an input at the time.
- **The window.** If the K-th edge changes the pin register in cycle t, the
  pad is inverted in cycles t + O to t + O + D - 1. With O = 0 that holds
  the edge back by D cycles; with D one bit time, the bit that edge begins
  goes out as its opposite. With O larger and D small it is a short glitch
  inside a level. With D = 0 nothing is inverted, and the count still ends.
- **One shot.** When the window closes the injector is disarmed, and it does
  nothing more until `INJ_CTRL` is written again.
- **Disarming** (arm 0, or K 0) puts the pad back at once, window or no
  window, and keeps the flags and the count for the host to read.

`INJ_STATUS` (`0x70`, read only): bit 0, armed (counting, waiting for the
window, or in it); bit 1, the pad is inverted now; bit 2, fired, a window
has run to its end since the last arming; bit 3, overlap, the pin register
changed again between the K-th edge and the end of the window; [11:4], the
edges still to count. Inside the window the pad is the opposite of the pin
register, whatever that does, so a second edge there also comes out
inverted. That is defined, but it is no longer one edge moved or one bit
flipped, and overlap is how the host knows.

**Writing `INJ_TIME` while armed.** The two numbers are read live: a write
counts from the cycle in which it takes effect, and cycles already past are
not taken back. Made longer, an open window stays open longer. Made so short
that its end has already gone by, it closes at once, with fired set. (It
closes on the first cycle at or after its end, not only on the exact one, so
no write can leave it open or armed for good.) The host driver's
`inject_arm` avoids the question: it disarms, writes `INJ_TIME`, then arms.

**What sees the fault.** Only the pads, and whatever is connected to them.
A thread reading a push-pull pin reads the pin register, and so does the
on-chip capture, so neither sees it there; an open-drain pin is read from
the line, so there they do. FIFOs, the CRC register and the timing of every
thread are untouched. A push-pull pin shows the opposite level, an
open-drain one is released where it would have pulled low and pulls low
where it would have been released, and an input pin shows nothing.

**Limits.** One pin and one window at a time. A window is at most 255
cycles, so inverting a whole bit needs a bit time of at most 255 cycles: at
40 MHz, 157 kbit/s or faster, and slower protocols need a slower clock. The
window moves in steps of one clock cycle and is digital: no voltages, no
edge rates, nothing shorter than a cycle.

[`examples/glitch`](../examples/glitch) uses it on a CAN frame and an SBUS
message. The definition down to each register's next value, which the
equivalence proofs check, is in
[`v2.6/injector-spec.md`](v2.6/injector-spec.md).

### Chaining threads

With the host's CHAIN bit set, thread 0's RX FIFO feeds thread 1's TX FIFO:
in any cycle that starts with the first non-empty and the second not full,
one word moves across. Like every FIFO rule, this is judged at the start of
the cycle, so a word thread 0 pushes reaches thread 1 two cycles later at
the earliest. While chained, the host cannot pop thread 0's RX FIFO or push
to thread 1's TX FIFO. This is what lets one thread's protocol feed another
with no host in the data path (`Firmware.Bridge`: I2C reads in, SPI out).

## Encoding

```
 15  13 12   9 8                 0
+------+------+-------------------+
|  op  | delay|     operands      |
+------+------+-------------------+
```

`delay` (0 to 15) is the number of extra idle cycles after the instruction
completes. With side-set enabled (`sideset_count = n > 0`), the top `n` bits
of this field are side-set values and only the low `4 - n` bits are delay.

### Side-set

Side-set drives up to three pins as a side effect of any instruction, so a
clock edge costs no instruction of its own. With `sideset_count = n`, the
top `n` bits of the delay field are written to `n` pins starting at
`sideset_base` (wrapping modulo 8) on every cycle the instruction executes:
including cycles where it stalls, but not delay cycles. If the instruction
also writes those pins, side-set wins.

In assembly, `.side_set n` before the first instruction makes the
assembler put side-set values in the delay field, and from then on every
instruction must say `side V`. The thread only applies them if the host also
sets SIDESET (`sideset_count = n` and `sideset_base`); without that, the
thread reads those bits as delay and the pins never change.

```
        .side_set 1
        out pins, 1   side 0   ; MOSI out, SCK low
        in pins, 1    side 1   ; SCK high, sample MISO
```

The encoding of the 16-bit word is unchanged; side-set only changes how the
thread interprets the delay field, so with `sideset_count = 0` everything is
exactly v1.

| op | Mnemonic | Operand bits |
|---|---|---|
| 000 | `jmp cond, addr` | `[8:6]` cond, `[5:0]` addr |
| 001 | `wait pol pin n [timeout]` | `[8]` pol, `[7:5]` pin, `[4]` timeout |
| 010 | `in src, count` | `[8:7]` src, `[3:0]` count (0 means 16) |
| 011 | `out dst, count` | `[8:7]` dst, `[3:0]` count (0 means 16) |
| 100 | `push` / `pull` | `[8]` 0 = push, 1 = pull |
| 101 | `mov dst, src` | `[8:6]` dst, `[5:3]` src |
| 110 | `set dst, value` | `[8:7]` dst, `[4:0]` value |
| 111 | `nop` / bitwise ALU (`xor`, `and`, `or`, `not`) | `[8:6]` sub-op (0 = `nop`, 1 = `xor`, 2 = `and`, 3 = `or`, 4 = `not`, 5..7 = `nop`), `[5]` dst (`0` = `x`, `1` = `y`), `[4]` src (`0` = `x`, `1` = `y`) |

Operand values: for `in` src and `out` dst, `pins` 0, `x` 1, `y` 2,
`null` 3; for `set` dst, `pins` 0, `x` 1, `y` 2, `page` 3; for `mov`, `x` 0,
`y` 1, `pins` 2, `isr` 3, `osr` 4, `null` 5, `crc` 6; for bitwise ALU
(`xor d, s`, `and d, s`, `or d, s`, `not d, s` or `not d`), `x` 0, `y` 1.
Conditions are numbered in the `jmp` table below.

Unused operand bits are ignored. Reserved encodings decode as `nop` (their
delay field still applies): `mov` with source or destination 7, and opcode
`111` with sub-op `0` or `5..7` (`0xE000` stays `nop`).

## Assembler syntax

One instruction per line:

```
label:  op operands  side V  [delay]   ; comment
```

- A comment runs from `;` to the end of the line.
- Operands are separated by spaces or commas: `jmp x-- loop` and
  `jmp x--, loop` are the same line.
- A label is a name followed by `:`, before an instruction or on a line of
  its own, and names the next instruction. A jump target is a label or a
  number, a place within the current page.
- Mnemonics, operands and labels are not case-sensitive.
- Numbers are decimal, or hexadecimal with `0x`.
- `[n]` at the end of the line is the delay: the instruction then takes
  `1 + n` ticks. `n` is 0 to 15, or 0 to 7, 3 or 1 once `.side_set` has
  taken 1, 2 or 3 bits of the field. The delay applies to every
  instruction, a `jmp` included whether or not it is taken.
- After `.side_set N`, every instruction says `side V`, before the delay if
  there is one: `out pins, 1  side 1 [3]`.
- Directives, each on a line of its own: `.side_set N`, `.align` and
  `.page N` (see `jmp` below).

`bin/pe_sim.ml` is the assembler and a simulator of the reference model as
one command-line tool. `pe_sim asm FILE.s` prints the words in hex, one
per line. `pe_sim run FILE.s` runs the program on thread 0:

- `-config k=v,...` sets the thread's configuration, with the field names
  of the per-thread configuration table. What is not set is 0 or off, except `out_count` 1,
  `set_count` 1 and `threshold` 8. Values are decimal or `0x` hex. The
  on/off fields take 0 for off and any other number for on:
  `autopull=1`, not `autopull=true`.
- `-mode P=pp|od|in`, once per pin, makes pin P push-pull, open-drain or
  an input (the default): `-mode 0=pp`.
- `-tx FILE` gives the host's TX words, one per line, decimal or `0x` hex.
  A word is pushed as soon as the FIFO has room.
- `-inputs 0xNN` is what the input pins read (bit k is pin Pk; 0xFF if
  not given). Write the `0x`: without it the number is decimal, so
  `-inputs 10` is 0x0A. `-stimulus FILE` changes the levels over time:
  each line is `CYCLE HEX` (here the `0x` may be left out), in increasing
  cycle order, and holds until the next line's cycle.
- `-cycles N` is how long to run (100,000 if not given).
- `-lines` prints the level on each wire instead of the output register,
  as `lines CYCLE XX`: inputs as given, open-drain pins as the wired AND.
  This is what the playground ([`playground.html`](playground.html)) draws.
- `-bypass 0xNN` sets SYNC_BYPASS: those input pins are read without the
  two-cycle synchroniser.
- `-sampler k=v,...` configures the hardware bit sampler (`enable`, `pin`,
  `invert`, `sync_enable`, `misses`, `blank`, `sample`, `wrap`, `sync`,
  `prescale`, `shift`, `stuff`). Passing any non-empty list enables it
  unless `enable=0` is given.
- `-inject pin=P,edge=E,count=K,offset=O,length=D` arms the output injector
  at cycle 0. The `pins` lines then show the pads, damage included, and not
  the output register.
- `-thread1 FILE.s` runs a second program on thread 1, from its own
  program memory, with `-config1` and `-tx1`; its words print as
  `rx1 CYCLE WORD`.

Threads start already enabled in `pe_sim run`, with no post-write hold
cycle (unlike a hardware host SPI load). The first `-tx` word is queued
into the TX FIFO before cycle 0 executes (one word per cycle while the
FIFO has room), and the thread executes its first instruction in cycle 0.
It prints one line per event, CYCLE in decimal:

- `pins CYCLE XX`: the output register in hex, bit k for pin Pk. The first
  line, `pins 0 ff`, is the starting state, not a change; after it a line
  comes whenever the register changes. The value is the one at the start
  of that cycle: a write made by the instruction that runs in cycle c
  shows as `pins c+1`. It is what the chip drives, not the level on the
  line: a 1 on an open-drain pin is released whatever the line does, and
  an input pin shows its bit of the register, which drives nothing. What
  a thread reads (`in pins`, `wait`, `mov x, pins`) is the line, as in
  the table of pin levels.
- `rx CYCLE WORD`: a word the thread pushed in that cycle, in decimal:
  `rx 7 770` is 0x0302.

## Instructions

**`jmp [cond] addr`** jumps if the condition holds, otherwise falls through
to the next instruction. `addr` is 6 bits, a place within a page; the jump
goes to word `addr` of page `PAGE`, that is to `PAGE × 64 + addr`.

`PAGE` is the page `start` is in when the thread starts, and after that
only `set page, n` changes it. Running off the end of one page into the
next does not, and neither does a wait timing out. So a program of up to 64
words placed in one page, with `start` in that page, never needs to think
about pages, and runs the same in any of them; that is every program
written before v2.0. A longer program crosses to another page by falling
into it or with `set page, n` then `jmp`, two instructions. The assembler
follows PAGE down the listing and rejects a jump to a label in any other
page. It follows the listing, not the flow of control, so two directives
say what it cannot see: `.page n` on a line of its own means the lines
below are reached with PAGE = n, and `.align` fills with `nop` to the next
page boundary and means the same of that page.

| cond | Syntax | Holds when |
|---|---|---|
| 0 | (none) | always |
| 1 | `!x` | X = 0 |
| 2 | `x--` | X ≠ 0 before the decrement; X is decremented either way (wrapping) |
| 3 | `!y` | Y = 0 |
| 4 | `y--` | as `x--`, on Y |
| 5 | `x!=y` | X ≠ Y |
| 6 | `!osre` | OSR not empty: bits shifted out < threshold |
| 7 | `!isrf` | ISR not full: bits shifted in < threshold |

A loop `l: jmp x-- l` entered with X = n takes exactly n + 1 cycles.

**`wait pol pin n [timeout]`** stalls until pin `n` reads `pol`. `n` is
the pin's own number, 0 to 7, not counted from `in_base`: `wait 0 pin 2`
waits for P2 whatever `in_base` is.

- Without `timeout`, it can stall forever.
- With `timeout`, a hidden per-thread counter is the budget, counted in
  ticks (cycles divided by `clkdiv`). It loads from the `timeout` register
  when the wait starts stalling and counts down each stalled tick; when it
  is already 0 and the pin is still wrong, the thread jumps to
  `timeout_vector` (and applies any `[delay]` on the `wait` instruction).
  A wait with `timeout = T` therefore stalls for T ticks at most and jumps
  on tick T + 1 (with T = 0, at once), so when the pin never matches, the
  first instruction at `timeout_vector` executes T + 1 + delay ticks after
  the wait began. X and Y are untouched, so firmware can keep using them
  for bit timing, and every timed wait starts with a fresh budget.

**`in src, count`** shifts the low `count` bits of `src` into the ISR.
`src` is one of:

- `pins`: from `in_base` up, bit k being pin `in_base + k`
- `x` or `y`
- `null`: zeros

By default the ISR shifts right and the new bits enter at the top, so the
first bit in ends lowest once pushed: after `set x, 5` and `in x, 4` the
ISR holds 0x5000. With `in_msb_first` it shifts left instead and new bits
enter at the bottom (0x0005). `push` right-justifies either way; `mov`
reads the register as it stands.

The ISR's count goes up by `count` and stops at 16. Without `autopush`, an
`in` at or past the threshold still shifts, the oldest bits falling out,
and `!isrf` reads full until a `push` or a write of `isr`.

With `autopush`, an `in` that brings the ISR's count to the threshold
pushes it in the same cycle, as `push` would, and clears it. If the RX FIFO
is full, that `in` stalls instead, with nothing shifted.

**`out dst, count`** shifts `count` bits out of the OSR, least significant
bit first by default; with `out_msb_first` it takes them from the top and
shifts the OSR left. `dst` is one of:

- `pins`: `count` pins (8 at most) written from `out_base` up, wrapping from
  P7 to P0. `out_count` is not used.
- `x` or `y`: the bits arrive right-justified, the rest of the register 0
- `null`: discarded

With `out_msb_first` the bits come from bit 15 of the OSR downward,
whatever `threshold` is, so a host sending fewer than 16 bits per word
puts them at the top of the word. `threshold` only decides when the OSR
counts as empty, for `!osre` and `autopull`. Without `autopull`, an `out`
past that point still shifts: it gives what is left of the 16-bit word,
then zeros.

With `autopull`, an `out` that empties the OSR refills it from the TX FIFO
in the same cycle, if the FIFO has a word, so a program can shift bits
without a gap and never execute a `pull`. An `out` that finds the OSR empty
spends that tick fetching a word instead (or waiting for one), and runs on
the next. If the FIFO is empty, the OSR stays empty and that next `out`
stalls until a word arrives, with no timeout. `jmp !osre` never stalls, so
it can tell first whether a word came.

**`push`** sends the bits shifted in since the last push to the RX FIFO,
right-justified, then clears the ISR. It stalls while the RX FIFO is full.
It sends as many bits as the ISR's count, whatever `threshold` is: 3 after
`in x, 3`, and after 24 the last 16 (with threshold 8, `in x, 8` of 1, 2
and 3 then `push` sends 0x0302). A write of `isr` also sets the count to
0, so `mov isr, x` then `push` sends 0; `in x, 16` then `push` sends X.
With nothing shifted in since the last push, it sends a word of 0.

**`pull`** loads the OSR from the TX FIFO and marks it full. It stalls while
the TX FIFO is empty. It always takes a new word, also with `autopull` on
and bits still in the OSR.

**`mov dst, src`** copies a 16-bit value.

- Locations: `x`, `y`, `pins`, `isr`, `osr`, `null`, `crc`.
- Reading `pins` gives the 8 pin levels in bits 0 to 7, bit k for pin Pk;
  bits 8 to 15 read 0.
- Reading `crc` gives the CRC register's low 16 bits (inverted, with
  `crc_invert`). The register then holds its high 16 bits in its low half,
  so a second read gives those, and it takes no more bits until `crc` is
  next written. Writing `crc`, from any source, starts it again from
  `crc_init`. `mov crc, crc` reads it, then starts it again from
  `crc_init`.
- Writing `pins` writes `out_count` pins from `out_base`.
- Reading `isr` or `osr` gives all 16 bits as they stand (see `in`), and
  leaves the register and its count alone.
- `mov isr, isr` and `mov osr, osr` keep the contents and reset the count:
  the ISR then counts as empty, the OSR as full.
- Writing `isr` or `osr` resets that register's shift count to 0: the ISR
  then counts as empty, the OSR as full.

**`set dst, value`** writes a 5-bit immediate to `pins` (`set_count` pins
from `set_base`), `x`, `y` or `page` (the value modulo 4).

**`xor dst, src`, `and dst, src`, `or dst, src`, `not dst, src`** (v2.4)
combine `x` and `y` bit by bit in one cycle: `dst` becomes `dst` XOR, AND
or OR `src`, or for `not` the complement of `src`; `not dst` complements
`dst` in place. Each operand is `x` or `y`, so `xor x, x` clears X. They
are encoded in opcode `111`, which before v2.4 was only `nop`; `nop`
(`0xE000`) is unchanged. They were added for FrSky PXX1, whose CRC takes a
byte at a time from a table (`pxx1_crc` in `model/firmware.ml`).

Every write of several pins, by `set pins`, `out pins`, `mov pins` or
side-set, puts bit k of the value on pin `base + k`, wrapping from P7 to
P0. No instruction inverts a pin: a program that toggles one keeps the
level in its flow of control, or in a register it writes back with
`mov pins`.

## Host interface

The host talks to the chip over a small SPI slave port on the dedicated
input/output pins: 3 inputs (SCK, CS, MOSI) and 1 output (MISO). Through it
the host:

- writes program memory, 64 words at a time: a LOAD register names the
  page and which threads' memories a write goes to (threads 0 and 1, by
  default; the assembler can place each thread's program at its own
  origin in one image). A write to the memory of an enabled thread is
  ignored. After a write to a stopped thread's memory, that thread is held
  in its initial state for one more cycle even if the host enables it at
  once: the memory answers a cycle after it is asked, and in a cycle with
  a write it is not asked for the thread's first instruction
- writes each thread's configuration, in two identical register banks
  that a PAIR register points at threads 0 and 1 or at threads 2 and 3
- sets the pin modes, shared by all threads
- enables threads through one CTRL register, so a single write can start or
  stop any of them in the same cycle
- pushes to each thread's TX FIFO and pops from its RX FIFO
- fills the packet buffer and reads it back, a word at a time at its
  pointer, and sets it playing into a thread or recording from one
- sets the bit sampler's pin, timing and sync word, and reads whether it
  has a carrier
- sets the packet buffer capturing the pins (v2.4): which pins, and an
  optional trigger; it reads whether the capture has started and whether
  it is done, which `uo_out[7]` also shows
- arms the output injector (v2.6): one pin, an edge to count to and a
  window; it reads whether it has fired
- reads status (FIFO levels, PCs)

The register map is in `docs/info.md` and `hw/top.ml`.

## Example: UART TX

`model/firmware.ml` contains a complete 8N1 transmitter in 15 instructions.

1. The host first sends `divisor - 4` (cycles per bit, minus the loop
   overhead).
2. Then it sends one byte per FIFO word.
3. Every bit is exactly `divisor` cycles.

The test suite checks this cycle for cycle against an ideal waveform, and
with an independent mid-bit-sampling receiver, over random bytes and baud
rates.

## Revision history

- **v1.** Program memory grew from 32 to 64 words, and the jump address
  field from 5 to 6 bits (bit 5 was unused in v0, so every v0 program
  encodes identically). The wait timeout moved from Y to a dedicated counter
  loaded from a new `timeout` register. Both changes came from writing the
  I2C controller: it did not fit in 32 words, and with the budget in Y it
  could never be longer than one half bit-period, far shorter than the
  milliseconds real I2C devices may stretch the clock.

- **v1.1.** Side-set, configured per thread through a new SIDESET register.
  The SPI controller written without it needs 9 cycles per bit at full
  speed; with it, 2 (`model/firmware.ml`, `spi_fast`). That is also what
  makes the low-speed USB stretch goal possible at all: at 10 MHz a USB
  low-speed bit is about 6.7 cycles.

- **Hardware: two threads.** Not an ISA change: the spec and model always
  had two threads. The chip now builds both, with per-thread register banks
  (thread 1's at 0x50), one read port per thread into the shared memory, and
  the pin rule above built structurally (thread 1's datapath starts from
  thread 0's result). Programs written for one thread run unchanged.

- **v1.2.** A clock divider per thread (CLKDIV) and CHAIN. Both came from
  trying to build an I2C-to-SPI bridge. The first I2C controller spent 16
  of its 49 words on delay loops, so it could not fit in memory beside the
  SPI controller and had no room for reads. With the divider, the new
  controller (`Firmware.i2c`) does reads and writes in 25 words, with the
  bit rate set by the divider (6 ticks a bit). CHAIN removes the host from
  the bridge's data path. With CLKDIV at 0 and CHAIN clear, everything
  behaves exactly as v1.1.

- **v1.3.** Input synchronisers on the protocol pins, with a per-pin bypass
  (SYNC_BYPASS). Found by reviewing the design for silicon rather than for
  simulation: the SPI host port was synchronised from the start, but the
  protocol pins went straight into the threads, which simulation can never
  show is a problem. Every pin read is now two cycles later unless bypassed.
  Existing firmware is unaffected except the side-set SPI controller, which
  bypasses MISO (a test shows it fails without the bypass).

- **v1.4.** Shift direction per thread (SHIFT register), for OUT and IN
  separately. Before it, OUT and IN both shifted right, so data always left
  least significant bit first and arrived that way: every MSB-first
  protocol (SPI, I2C) needed the host to bit-reverse every byte, and a
  thread could not bridge an MSB-first protocol into an LSB-first one. With
  SHIFT set, the side-set SPI controller takes and returns plain bytes. The
  last hardware change before the design freeze.

- **v2.0.** Program memory in SRAM, one memory of 256 words per thread,
  where v1.4 had 64 words of flip-flops shared by both. The flip-flop
  memory could not grow: on this process a design gets one horizontal
  routing layer, and the read multiplexers of a 128-word memory already
  would not route in the time allowed, a 256-word one not at all. An SRAM
  macro of 256 words takes 2% of the die. It can read one word a clock, so
  each thread has its own; it registers its address, so it is given the pc
  the thread will have next cycle, and each thread still executes one
  instruction every cycle. Three things changed for firmware and the host:
  - `jmp` still holds 6 bits, so a PAGE register per thread supplies the
    rest, and `set page, n` (until now a reserved encoding, a NOP) sets it.
    `start` and `timeout_vector` are full addresses.
  - A LOAD register says where program writes go. It resets to "both
    memories, page 0", so a host that never touches it loads and runs a
    v1.4 image exactly as before.
  - Memory is not cleared by reset, a write to a running thread's memory
    is ignored, and a thread is held for one cycle after a write to its
    memory.
  Every v1.4 program encodes and runs identically.

- **v2.1.** Three additions, each off unless the host turns it on, so
  every earlier program runs as before. They came from writing 10 Mbit
  Ethernet, which is 4 clocks a bit at 40 MHz:
  - Autopull and autopush. There is no clock in which to fetch a word, so
    the OSR has to refill itself.
  - The packet buffer. No host port can supply 625,000 words a second, so
    a third SRAM plays a frame into the FIFO, or records one from it.
  - A CRC register per thread, with the polynomial the host's to set, and
    `mov` to read it (location 6, until now reserved and a NOP). A CRC-32
    cannot be computed by firmware in 4 clocks a bit. The same register
    gives USB's and CAN's CRCs.
  The CRC register takes one bit an instruction. Sixteen, with a free
  polynomial, was more than the equivalence proof could finish.

- **v2.2.** The bit sampler: clock recovery in hardware, for 10 Mbit
  Ethernet receive. Off unless the host turns it on, and no instruction
  changed: what it recovers appears on two pins. It came from working out
  what a thread can do in the 4 clocks a bit lasts at 40 MHz. A thread can
  take a bit that is handed to it, with one IN, and still count it and run
  the CRC. It cannot find the bit: that needs the time of each edge to a
  fraction of a bit, and 4 samples a bit leave no margin at all at some
  alignments of the two clocks. So the sampler looks on both clock edges,
  8 samples a bit, and does only the timing. Its numbers are registers, in
  samples, so the same block recovers other Manchester and NRZ codes up to
  a quarter of the clock rate.

- **v2.3.** Three settings on the bit sampler, in one new register and all
  off after reset: a prescaler, a shift of the pins its bits show on, and
  the removal of stuff bits. No instruction changed. They came from
  writing a CAN node that acknowledges. Its receiver has to decode a frame
  as it arrives, on a clock recovered from the bus. v2.2's sampler
  recovers one, but only for bits of 16 clocks or less, where the host
  port cannot carry a frame's words: hence the prescaler. A transmitter
  needs the line as it is while the receiver needs the bits: hence the
  shift. And following stuff bits in firmware takes a run counter, a field
  counter, the last level and a scratch register at once, which is two
  more than a thread has: hence their removal, in the block that already
  does the line coding.

- **v2.4.** Two additions, both backward-compatible with every v2.3 program
  and register default. First, a 1-cycle bitwise ALU (`xor`, `and`, `or`,
  `not` on `x` and `y`) in the previously unused operand bits of opcode
  `111` (`0xE000` remains `nop`), unlocking table-driven byte CRCs such as
  FrSky PXX1 on-chip (68 of 68 catalogue protocols). Second, on-chip RLE
  edge-timestamp capture, one sample a clock (`BUF_CTRL` mode 3, `CAP_CTRL` at `0x57`,
  `CAP_STATUS` at `0x5E`, `cap_done` on `uo_out[7]`) reusing the existing
  1024x16 SRAM buffer with no new SRAM macros and leaving both threads'
  FIFOs free.

- **v2.5.** Hardware only: four threads instead of two, each with its own
  256-word SRAM program memory, so the chip holds four memories in all. No
  instruction changes, and every v2.4 program and register default works
  as before. CTRL gains bits 3 and 4 to enable threads 2 and 3; LOAD's
  bits 4 to 7 choose which of the four memories a program write goes to;
  BUF_CTRL's thread field grows to [3:2]; a new PAIR register at `0x60`
  points the two register banks at threads 0 and 1 (0) or 2 and 3 (1).
  When several threads write one pin in the same cycle, the highest-numbered
  wins. The clock target is 40 MHz (25 ns), so the capture, which samples
  every clock cycle, resolves 25 ns.

- **v2.6.** The output injector: three registers (`INJ_CTRL` at `0x65`,
  `INJ_TIME` at `0x66`, `INJ_STATUS` at `0x70`) that held nothing before.
  No instruction changed, and off after reset, it leaves every pad as in
  v2.5 in every cycle (`formal/legacy_mode.py` proves it). No protocol
  needed it. It is for the other use of a protocol emulator, testing the
  device at the other end: what a receiver does with a wrong bit can only
  be seen by sending it one.

## Open questions for review

- **Fractional divider.** PIO's divider has 8 fractional bits; this one is
  an integer. UART baud rates that do not divide the clock still need the
  X/Y loop for fine timing.
- **IRQ / thread sync.** Not in v0. Full-duplex UART does not need it; SPI
  with separate RX and TX threads might.
