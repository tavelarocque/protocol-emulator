# Keeping 10BASE-T link pulses alive during SPI upload

**Recommendation.** Leave thread 0 running while loading the entire packet.
Once the frame is ready, redirect the next idle timeout to the existing
blocking `pull side 0` at PC 51. With an empty FIFO this parks the thread
with both outputs low until the host can stop it safely. Restart at 51 or
53 with playback enabled. **Zero firmware words change.** The host has to
finish the short handoff promptly once it requests the park. It can pause
arbitrarily during the long upload. The simulated maximum upload contained
two 100 ns pulses spaced 16.000650 ms apart.

This is a design and a [Hardcaml SPI prototype](../sim/nlp/ethernet_nlp.ml).
The shipping [EthernetTx.send](../host/more_protocols.py) still stops before
upload. No changes to the RTL, firmware image or production driver.

## Why this works

- [Buffer.load](../host/more_protocols.py) already writes `BUF_CTRL=0`,
  `BUF_PTR=0` and a batch of `BUF_DATA` words. Mode 0 gives the host the
  SRAM port. Each accepted data write advances the pointer. No play,
  record or capture can use it in that mode. The idle code uses only the
  thread's program memory, Y, timer and TD+ readback.
- [Pe_core](../hw/pe_core.ml) gates program writes with the thread enable
  in `loading`. In contrast, `host_write = i.buf_write &: left_to_host`
  depends on mode 0 alone. [Top](../hw/top.ml) connects the SPI strobes
  to these separate memories. Its banked configuration registers remain
  writable while running. A timed wait takes the **current** full-width
  vector on expiry (see `target` in Pe_core). A simultaneous SPI register update takes effect on
  the following clock, so at worst one ordinary tick occurs first.
- The [ISA](isa.md) has no nonblocking FIFO probe. `jmp !osre` tests
  OSR occupancy, and autopull needs an `out`. An empty `pull` stalls,
  so inserting it in the idle loop would kill the pulses. Here the
  **vector write** is the request. The stalled pull is the acknowledgement.
  No token or extra pin is needed. Starting playback alone would fill
  four FIFO slots and stop there.
- A timeout changes PC but leaves PAGE at 1. Simply feeding the parked
  pull would send the jump at 52 to the wrong page. Disabling the thread
  reloads PC and PAGE from START, clears the shifting state and restores
  the CRC state. It **does not flush the FIFO or clear the output latch**.
  Sampling PC 114 and immediately issuing STOP is unsafe. PC 117 can
  already be visible during the three delay clocks with TD+ still high.

## Host transaction

Assume a clean reset or a previous clean completion, one serialized owner
of the buffer and P0/P1, thread 0 only, PAIR 0, CHAIN clear and no sampler
overriding P0. Configure once as in the [board notes](info.md), at 40 MHz,
starting at 113 with vector 115. The linked hex includes padding through
address 50, so load it at 0. Select bank 0 before configuring CRC.
Do not run the constructor's unconditional stop again on a live transmitter.

1. Wait for the previous send to finish. Require enabled, PC 113 through
   117, TX level zero and, for a previous play, pointer at its expected
   end. PC in that range means the data path has finished, even during a
   pulse. Reject a busy or contaminated FIFO before touching the buffer.
2. Use the existing padding and packing (60 through 1514 bytes after
   padding, no FCS, leading zero byte for odd lengths). Keep CTRL at 1
   through all writes. Stage pointer, end and START while still running.
   START is only sampled for initialization while disabled.
3. Request the park and poll STATUS until enabled at 51 with TX empty.
   Leave playback off. A real driver should bound the poll, fail on an
   unexpected state and never fall back to a blind stop. Exclude concurrent
   `sent()`, `send()` and other register users during the handoff.
4. Batch the final four writes. Stopping first guarantees a fresh PAGE
   before the FIFO can feed the pull. Playback prefills while disabled.
   After the final CTRL write the existing `sent()` PC check works again.

Equivalent host code, with the lock held and the above checks and packing
already done, inside `EthernetTx`:

```python
chip = self.chip
bank = chip.bank(0)
self.buffer.load(words)
chip.write(pe.BUF_PTR, 0)
chip.write(pe.BUF_END, len(words))
chip.write(pe.START + bank, self.START + 2 * odd)
chip.write(pe.TIMEOUT_VECTOR + bank, self.START)  # always park at 51
for _ in range(512):  # also bound elapsed time in the board driver
    s = chip.status(0)
    if not s["enabled"] or s["tx_level"]:
        raise RuntimeError("unexpected Ethernet TX state")
    if s["pc"] == self.START:
        break
else:
    raise RuntimeError("Ethernet TX park unconfirmed")
chip.write_many([(pe.CTRL, 0), (pe.TIMEOUT_VECTOR + bank, self.TICK),
                 (pe.BUF_CTRL, 1), (pe.CTRL, 1)])
```

For intentional shutdown wait for frame completion, leave the buffer off,
use the same park request and acknowledgement, then write CTRL 0 and
leave it there. To resume idle later, restore vector 115 and START 113
while disabled. On an ambiguous bus error, re-establish the actual state
before retrying. A raw asynchronous `Chip.stop()` can still freeze either
pin high. Only the acknowledged sequence has the low guarantee.

## Timing and the wire

The [unchanged firmware](../model/firmware.ml) uses 25 ns clocks.

| PC | Action | Clocks |
| --- | --- | ---: |
| 113 | Set Y to 9 and drive both low | 1 |
| 114 | Wait for the thread's own low TD+ to read high | 64,001 |
| 115 | Decrement Y and branch back for ten total waits | 1 per wait |
| 116 | Drive TD+ high and TD- low with delay 3 | 4 |
| 117 | Drive both low and jump to 113 | 1 |

Rising edges are separated by `4 + 1 + 1 + 10*(64001 + 1) = 640026`
clocks. Silence from a pulse's falling edge lasts 640022 clocks. The first
pulse after the frame's start-of-idle waveform comes 640021 clocks after
the pair returns to zero. The firmware retains the three four-clock high
instructions at 110 through 112. A final bit that ends high adds its
two high clocks to that 300 ns interval.

A request during a pulse cannot interrupt it. The next timeout takes
at most one more wait plus the branch, pulse and loop setup (under
1.601 ms). At that timeout the pair is already low. Budget **less than
7.99 ms from park to preamble** to cover the worst case in which the
tenth wait would otherwise have emitted a pulse at about 16.001 ms.
The four writes cost about 84 us at the documented PIO rate, plus status
polling and software overhead. Prebuild the batch and bound scheduling
pauses here. An indefinite host stall after parking can still lose link.

## What Clause 14 requires

[IEEE Std 802.3-2012, 14.2.1.1, p. 328](https://www.my-wire.de/schnittstellenbeschreibung/ethernet.pdf#page=382)
defines the 8 to 24 ms interval as **silence** in TP_IDL. After a packet
and the start-of-idle waveform, silence comes first. A frame interrupts
the sequence. Do not enforce an NLP-to-NLP deadline across a packet or
send a catch-up pulse after it. Idle can end at any pulse phase. At most
the first transmitted bit may be affected, subject to the DO-to-TD limits
of two lost bits and two bit times of steady-state propagation. There is
no mandatory 8 ms wait from NLP to frame. This integrated generator
schedules the entire preamble after parking, with no data in flight on
an external DO interface. Its host queue delay would be inappropriate
in a transparent MAU carrying a live DO stream.

[14.2.1.7](https://www.my-wire.de/schnittstellenbeschreibung/ethernet.pdf#page=384)
gives a 50 to 150 ms receiver link-loss timer in the absence of both
received activity and pulses. Exceeding 24 ms of idle silence violates
the transmitter timing but does not by itself prove link loss.
[14.3.1.2.1, Figures 14-11 to 14-13](https://www.my-wire.de/schnittstellenbeschreibung/ethernet.pdf#page=396)
specifies electrical templates and loads. Four digital clocks high
cannot establish conformance through the board resistors and magnetics.
This analysis covers normal pulses, excluding Clause 28 negotiation.

## Why keep one pin writer

Thread 1, 2 or 3 could run the pulse code while 0 is stopped. It would
still need to relinquish both pins before 0 transmits. Higher-numbered
threads win same-clock writes, including **every stalled wait** driving
side 0. A concurrent idle thread would erase Manchester transitions
even between pulses. Swapping enable bits atomically in CTRL during a
high interval could truncate a pulse. A safe variant parks the helper
low first, then swaps enables, and keeps the helper off while 0 resumes
its own pulse loop. That adds a second program, configuration and owner
without removing the handoff. CHAIN routes RX0 to TX1 only. It provides
no pin arbitration and would conflict with using TX1 as an empty park
if RX0 produced words.

## Reproduction and coverage

From the repository root with the Hardcaml opam switch active, run

```sh
opam exec -- dune exec sim/nlp/ethernet_nlp.exe
opam exec -- dune exec bin/firmware_hex.exe -- eth_tx | cmp - test/eth_tx.hex
```

The standalone experiment runs the existing [Test_top](../sim/test_top.ml)
SPI harness and [independent Ethernet receiver](../sim/test_ethernet.ml).
The assembled image matched the checked-in hex byte for byte. A separate
mock-port check of the Python snippet covered the even and odd START
writes and verified that a missing acknowledgement, disabled thread or
nonempty FIFO at the poll prevented STOP. Only the even maximum frame
was exercised through the simulated hardware in this experiment.

The SPI clock is 1.25 MHz, matching the 12.5 MHz [PioPort](../host/protocol_emulator.py)
write loop's five PIO ticks per half-cycle. The harness uses 52 half-cycles
per transfer (20.8 us versus about 21 us documented), with an explicit
3.2 us pause between four-word batches. This models SPI traffic, without
attempting to reproduce MicroPython scheduling. The [chip limit](info.md)
of 5 MHz at 40 MHz is faster than the board scenario.

**Measured at the simulated output pins.** All 757 data writes, including
189 pauses, spanned 654016 clocks (16.3504 ms). Two complete positive
pulses fell inside the upload. They lasted four clocks each (100 ns)
and their rising edges were 640026 clocks (16.000650 ms) apart.
The only subsequent activity was one intact 1514-byte frame and one
four-clock pulse after 640021 clocks (16.000525 ms) of post-frame
silence. The receiver checked every Manchester cell, preamble, delimiter,
payload, FCS and start of idle. A shutdown vector write committed two
clocks into that last pulse. Both pins remained driven low across the
acknowledged stops, including over 2000 clocks after shutdown.

**Additional directed tests before changing the driver**

- Run the Python sequence through cocotb for padded, even and odd lengths
  including 61, 1513 and 1514 bytes. Repeat sends without resetting. Check
  FIFO empty, pointer at end, one FCS per frame and the frame gap.
- Sweep request commits around the last wait expiry, every high clock
  and the return low. Check complete pulses, silence and exactly one
  decoded frame. Repeat for shutdown and check output enables and levels
  until restart. Include a raw stop in mid-pulse as a negative control.
- Vary SPI phase and speed through 5 MHz, add multi-period pauses during
  loading, and measure the park-to-launch bound under host scheduling
  stress. Inject busy/stale FIFOs, a missing acknowledgement and competing
  buffer requests. Require rejection without early playback or blind STOP.
- Scope the loaded differential pair for the Clause 14 waveform and
  silence limits, then check link retention on a fixed 10BASE-T partner.
