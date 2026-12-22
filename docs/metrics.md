# Layout metrics

## The numbers, in one table

The README and [`submission.md`](submission.md) quote this table and no
other: [`summary.py`](summary.py) copies it into both, and CI fails if a copy
differs, if a test count is not what `test/test.py` holds, if the planted
bugs do not add up, or if a layout figure is not in the tables below.

<!-- summary:begin -->
| What was checked | Result | Evidence |
|---|---|---|
| One clock of the chip's RTL equals one clock of a separate specification, for every state and every input (it shares the RTL's interface types; its injector part was written after reading the RTL) | proved (SAT) | [`sim/test_formal.ml`](../sim/test_formal.ml) |
| The gate netlist equals the RTL, after layout | proved, 2,772 signals (v2.6 layout) | [`gl_equiv/`](../gl_equiv) |
| Chip-level tests through the SPI port and the pins, on the RTL | 168 | [`test/test.py`](../test/test.py) |
| Of those, judged by a decoder this project did not write | 135, and in 132 a fault on the wire must change the verdict | [`test/sigrok.py`](../test/sigrok.py) |
| The chip-level tests on the gate netlist | 168 of 168 (v2.6 layout) | [`gl_test`](../.github/workflows/gds.yaml) |
| Tests with the layout's cell delays, at three corners | 36 of 36 (v2.6 layout) | [`gl_sdf`](../.github/workflows/gds.yaml) |
| Blind census, three pre-registered rounds: hand-ins that pass their hidden test, judged by an outside decoder | 60 of 62 | [`flex/RESULTS3.md`](../flex/RESULTS3.md) and the two before it |
| Those 60, and the pilot's 3 programs, replayed on the RTL: the same pin events on the same clock as the reference model, and the same received words (`census_rtl`) | 63 of 63 | [`flex/run_on_chip.py`](../flex/run_on_chip.py) |
| The 24 of those 60 first judged at 48 or 50 MHz, re-judged at 40 MHz under a pre-registered rule: at the task's wire rate, only with the wire slowed, failing | 11, 10, 3 | [`flex/REJUDGE40-RESULTS.md`](../flex/REJUDGE40-RESULTS.md) |
| Bugs planted on purpose, all caught | 755: 63 hardware, 3 specification, 14 driver, 675 firmware | [`verification-layers.md`](verification-layers.md) |
| Setup slack at 40 MHz, slow corner | +3.73 ns (v2.6 layout) | [`metrics.md`](metrics.md) |
| Hold slack, fast corner | +0.060 ns (v2.6 layout) | [`metrics.md`](metrics.md) |
| DRC, LVS, antenna, slew and capacitance violations; Tiny Tapeout precheck | 0; passes (v2.6 layout) | [`metrics.md`](metrics.md) |
<!-- summary:end -->

## Every layout

From the GDS build reports. Timing is checked at each build's target clock
at the worst (slow, hot) corner: 50 MHz (20 ns) for the 6x4 builds, 40 MHz
(25 ns) for v1.4 on the ttihp27a flow, 50 MHz again from v2.0 to v2.4,
and 40 MHz (25 ns) for v2.5 and v2.6, with four threads. The tests in this repository
run the chip at 10 MHz for most protocols, 12 MHz for USB, 25 MHz for
LFAST, 36 MHz for MVB and 40 MHz for Ethernet, ADAT, SWire and TM1637, so
none is above the 40 MHz target. (MVB's test ran at 48 MHz until its
program was rewritten for 36; below.)

**Retired:** "timing closes at 50 MHz", claimed for v2.0 to v2.4. From
v2.5 the claim is 40 MHz.

| Design | Std cells | Utilisation (6x4; 8x4 from v1.4 on the ttihp27a flow) | Setup slack | Hold slack |
|--------|-----------|-------------------|-------------|------------|
| UART bring-up | 328 | 0.5% | +12.4 ns | +0.17 ns |
| Full chip v0 (SPI + 1-thread core, 32 words) | 8,002 | 12.5% | +6.3 ns | +0.14 ns |
| Full chip v1.1 (1 thread, 64 words, side-set) | 11,838 | 19.1% | +3.87 ns | +0.13 ns |
| Full chip v1.3 (2 threads, divider, CHAIN, input synchronisers) | 17,665 | 27.2% | +0.77 ns | +0.12 ns |
| Full chip v1.4 (adds shift direction), first build | 18,830 | 28.3% | **−0.14 ns** | +0.12 ns |
| Full chip v1.4, current build (same logic; registers named for the formal proofs) | 18,817 | 28.3% | +1.19 ns | +0.12 ns |
| Full chip v1.4 on the ttihp27a flow, 8x4, 25 ns target | 17,925 | 20.8% | +6.85 ns | +0.12 ns |
| **Full chip v2.0** (program memory in two SRAM macros), 8x4, 20 ns target | 10,359, and 2 macros | 13.4% | about +4 ns | met |
| Full chip v2.1 (adds the packet buffer in a third macro, autopull and autopush, the CRC register), 8x4, 20 ns target | 13,787, and 3 macros | 22.9% | met | met |
| Full chip v2.2 (adds the bit sampler), 8x4, 20 ns target | 14,083, and 3 macros | 23.3% | met | met |
| Full chip v2.3 (adds the sampler's prescaler, pin shift and stuff-bit removal), 8x4, 20 ns target, first layout | 14,837, and 3 macros | 23.8% | +1.71 ns | +0.10 ns |
| Full chip v2.3, laid out again with wider repair margins | 15,065, and 3 macros | 23.8% | +1.24 ns | +0.10 ns |
| **Full chip v2.4** (adds 1-cycle bitwise ALU and mode-3 RLE capture, one sample a clock), 8x4, 20 ns target | 15,588, and 3 macros | 27.7% (18.5% stdcells) | +0.50 ns | +0.12 ns |
| **Full chip v2.5** (four threads, each with its own program memory), 8x4, 25 ns target | 29,589, and 5 macros | 46.5% (36.4% stdcells) | +4.45 ns | +0.094 ns |
| **Full chip v2.6** (adds the output injector), 8x4, 25 ns target | 30,367, and 5 macros | 47.4% (37.4% stdcells) | +3.73 ns | +0.060 ns |

The first v1.4 build missed 50 MHz by 0.14 ns on one path, at the slow
corner only (1.08 V, 125 °C). The current build, the same logic with its
registers named for the formal proofs, meets 50 MHz at every corner with
1.19 ns to spare at the slow one. A 1.3 ns swing with no logic change is
placement varying from one layout run to the next, so a margin of a
nanosecond or so is thin, and v2.4's +0.50 ns is thinner. Until v2.5 the
chip declared 10 MHz to Tiny Tapeout (`info.yaml`; 100 ns, about 80 ns of
slack in every build), and "timing closes at 50 MHz" meant only what static
timing analysis reported for the layout; v2.5 declares the 40 MHz its
layout targets. The 20 ns target was left as it was rather than relaxed to make the
report clean, until the move to Tiny Tapeout's ttihp27a flow, the one the
IHP shuttle uses. That flow's LibreLane (3.1.0.dev4) changed its default
synthesis strategy from AREA 0 to DELAY 4, which buffers and duplicates
logic: the same RTL routed with 4.4 m of wire rather than 1.5 m. On 6x4
tiles, one such build failed setup, two were still detail-routing when
GitHub stopped them at 6 hours, and one routed in over 5 hours and then
failed setup at the slow corner even at 25 ns. The older LibreLane cannot be
pinned: on this flow it has no CMOS5L support. The layout now sets
`SYNTH_STRATEGY` back to AREA 0 and takes the 8x4 tiles the competition
allows: 17,925 cells at 20.8% utilisation, 0.97 m of wire, routed with no
violations in under 3 hours, no setup or hold violations at any corner. The
target is 25 ns (40 MHz, still more than three times the 12 MHz USB needs)
for margin.

On v1.4, one signoff warning remains and is left in. At the slow corner only (1.08 V,
125 C), 36 pins on 9 high-fanout nets switch more slowly than the cell
library's limit: 3.33 ns at worst against 2.51 ns. The typical and fast
corners are clean, and setup slack at that same slow corner is +6.85 ns.
Two repairs were tried and measured: a second repair pass after global
routing, which found nothing because the resizer checks the typical corner,
and a 40% repair margin, which resized 17 nets, added an hour to the build
and did not clear the warning. Neither is kept. Two more were tried on
branches: a buffer every 200 um of wire (`slew-wirelen`), whose layout was
still running when GitHub stopped it at 6 hours, and repair at all three
corners with a fan-out limit of 8 (`slew-corners`), which finished in 3
hours with the same warning at the same corner.

Every v1.4 build has 0 DRC and 0 LVS errors and passes the
Tiny Tapeout precheck and the cocotb suite on the gate-level netlist,
including the third-party controller tests that drive the chip as an I2C and
an SPI device; from the current build on, the netlist is also formally
proven equal to the RTL. On 6x4 tiles a two-thread layout took
4 to 5 hours, most of it detailed routing (v1.1 took 91 minutes); on 8x4 it
takes under 3.

## v2.0: the program memory in SRAM

v1.4 kept its program in flip-flops: 64 words of 16 bits, 1,024 of the
chip's 1,796 flip-flops, read through two 64-way multiplexers. Two
measurements showed that memory could not grow. A flip-flop memory of 256
words with 16-deep FIFOs (`spike-256`) placed at 52% utilisation and then
could not be routed: 6.7 m of wire, Metal3 at 153% of its capacity, and
detailed routing stopped by GitHub at 6 hours. The same at 128 words with
the FIFOs left alone (`spike-128`) was also stopped at 6 hours. A design
on this shuttle gets a single horizontal signal layer, and the read
multiplexers of a memory that size need more of it than there is.

v2.0 puts each thread's program in one of IHP's SRAM macros
(`RM_IHPSG13_1P_256x16_c2_bm_bist`, 256 words of 16 bits), placed and
powered with Tiny Tapeout's SRAM example. A thread can now run a program
four times as long, and the two threads no longer share: eight times the
memory in all. The layout got smaller and faster:

| | v1.4 | v2.0 |
|---|---|---|
| Program memory | 64 words, shared, flip-flops | 256 words per thread, SRAM |
| Standard cells | 17,925 | 10,359 |
| Flip-flops | 1,796 | 796 |
| SRAM macros | none | 2, each 2% of the die |
| Utilisation | 20.8% | 13.4% |
| Wire | 0.97 m | 0.44 m |
| Layout time (the gds job) | under 3 hours | 20 to 30 minutes |
| Clock target met at every corner | 25 ns | 20 ns |

The 10,359 cells are 796 flip-flops, 6,847 gates of more than one input,
484 inverters, 2,060 buffers the tools added to repair timing, 139 clock
buffers and inverters, 23 other buffers and 10 antenna diodes. The power
report gives 3.2 mW at 50 MHz.

**The clock target was chosen by measurement.** The same RTL was laid out
at three targets. All three met setup and hold at all three corners with
no violations:

| Target | Slack between flip-flops, slow corner | Reported power |
|---|---|---|
| 25 ns (40 MHz) | about 9 ns | 2.6 mW |
| 20 ns (50 MHz) | about 4 ns | 3.2 mW |
| 16 ns (62.5 MHz) | under 1 ns | 4.0 mW |

The slack figures are approximate because the build log cuts the table's
digits off; the exact numbers are in each build's report files. 20 ns is
the target kept: it leaves a margin that 16 does not. The lesson from v1.4
stands, that slack within about a nanosecond moves from one layout run to
the next, so 62.5 MHz is not claimed. 50 MHz is what static timing
analysis says the layout can do, not something a test has shown: the
simulations then had no gate delays in them, whatever clock they ran.
`gl_sdf` runs 11 tests on the netlist with each cell's delay from the
layout, at all three corners, but without the wires' delays or setup and
hold checks, which static timing analysis covers.

**A correction.** Until 3e1bfb6 (2026-12-12), `gl_sdf` ran the fast
corner three times. From its first run (8c9c0b3, 2026-11-28) the three
corners shared one Icarus Verilog build, and Icarus fixes the corner when
it compiles, so the slow and typical runs reused the fast corner's build
and its SDF file. Every "33 of 33" published before then, v2.4's
included, was 11 of 11 at the fast corner. Each corner now builds on its
own, and the job fails unless its log shows that corner's SDF file and
its own `-Tmin`, `-Ttyp` or `-Tmax`. The first run that did, on the v2.5
layout, passed 11 of 11 at each corner.

**Signoff warnings on v2.0.** They were explained and repaired on v2.3:
see "v2.3 laid out again" below. As first written: the checker reports
maximum-slew and maximum-capacitance warnings at all three corners, where
v1.4 had a slew warning at the slow corner only and none for capacitance.
Before repair the tools counted 32 slew and 10 capacitance violations; the
final table shows 4 capacitance violations at each corner. That they appear
at every corner and arrived with the macros points at the SRAM's pins, but
this has not been confirmed from the report files. Setup and hold are
unaffected: no violations at any corner.

On v2.0, LVS and the antenna check pass in the layout flow, and the Tiny
Tapeout precheck passes: it runs IHP's KLayout design-rule deck on the
finished layout. The flow's own Magic design-rule step is switched off,
because Magic flags the insides of the SRAM macro. Its overlap check
counts 52 illegal overlaps, all at the macros: Magic reads a macro from
its outline, not its contents, and sees the power stripes that cross it as
overlapping it. Tiny Tapeout's SRAM example sets the same two options. The
whole cocotb suite passes on the gate-level netlist with IHP's own model
of the SRAM, and the netlist is proven equal to the RTL after every
layout.

## v2.1 to v2.3: the packet buffer, the bit sampler and its settings

Two revisions added hardware for 10 Mbit Ethernet
([`isa.md`](isa.md), revision history). v2.1 added a third SRAM macro,
`RM_IHPSG13_1P_1024x16_c2_bm_bist`, 1024 words of 16 bits, as the packet
buffer, with the logic that plays it and records into it, the automatic
refill of the shift registers and a 32-bit CRC register for each thread.
v2.2 added the bit sampler.

v2.3 gave the sampler three settings, for CAN: a prescaler, a pin shift
and stuff-bit removal.

| | v2.0 | v2.1 | v2.2 | v2.3 |
|---|---|---|---|---|
| Standard cells | 10,359 | 13,787 | 14,083 | 14,837 |
| Flip-flops | 796 | 1,022 | 1,076 | 1,107 |
| SRAM macros | 2 | 3 | 3 | 3 |
| Utilisation | 13.4% | 22.9% | 23.3% | 23.8% |
| Wire | 0.44 m | 0.69 m | 0.70 m | 0.75 m |
| Reported power at 50 MHz | 3.2 mW | 4.1 mW | 4.3 mW | 4.5 mW |
| Setup and hold at 20 ns, every corner | met | met | met | met |
| Detailed routing, first run | 5 passes | 6 passes, then the router jumped to its 17th setting | 5 passes, cleared on iteration 8 | 5 passes, cleared on iteration 7 |
| Detailed routing time | about 12 minutes | 30 minutes | 18 minutes | 18 minutes |
| Layout time (the gds job) | 20 to 30 minutes | 37 minutes | 37 minutes | 42 minutes |

The 14,837 cells of v2.3 are 1,107 flip-flops, 9,771 gates of more than
one input, 793 inverters, 2,913 buffers the tools added to repair timing,
191 clock buffers and inverters, 23 other buffers and 39 antenna diodes.
Most of what v2.1 added is registers and the multiplexers that read them:
each thread's CRC register, polynomial and start value are 96 flip-flops.
The bit sampler was 54 flip-flops and about 300 cells in all on v2.2.
v2.3 added 31 flip-flops: 15 in the sampler (a 10-bit count for the
prescaler, a 4-bit run length and the level of the run) and its new
16-bit register. The cell count rose by 754, of which 389 are inverters
(404 on v2.2, 793 now) and 275 are gates. That is more than the new logic
needs, and why synthesis chose so many more inverters has not been looked
into.

**Routing has less room than the utilisation suggests.** v2.1's and
v2.2's placements both began with about 5% of the router's tiles over
capacity and v2.3's with about 6%, where v2.0's began with 0.5%. v2.1's detailed routing did not
clear its violations in its usual passes and the router escalated to a
later, more aggressive setting before it did; v2.2 and v2.3, each
slightly larger, needed only a few iterations after their five passes,
clearing on the 8th and the 7th. That difference is one
placement against another, not a trend: the lesson from v1.4 is that
layout runs vary, and a design this close to a hard run can have one.

**The falling-edge flip-flop.** The bit sampler takes one sample of its
pin on the falling clock edge; every other flip-flop in the chip is on the
rising edge. The cell library has no falling-edge flip-flop, so synthesis
used the ordinary one behind a clock inverter. Static timing analysis
checks the half-cycle paths into it (from the pin, and from the register
that selects the pin) and out of it (to the rising-edge flip-flop that
takes its value), and reports no setup or hold violation at any corner.

**Exact slack is known for v2.3, not for v2.1 and v2.2.** The build log
cuts the slack figures off, so the layout job now prints the checker's
report files into its log. On the first v2.3 layout the worst setup slack
is 1.71 ns at the slow corner (1.08 V, 125 C), 4.36 ns at the typical
corner and 4.90 ns at the fast one; the worst hold slack is 0.10 ns, at
the fast corner. The slowest path begins at a read of an SRAM macro: at
the slow corner the macro's output arrives 5.4 ns after the clock. For
v2.1 and v2.2 the checker reports no violations at 20 ns at any corner,
and their report files have not been read. Ethernet needs 40 MHz, 25 ns,
so it has 5 ns more than the 20 ns figure.

**The same warnings as v2.0.** Maximum-slew and maximum-capacitance
warnings are reported at all three corners in all three builds. The next
section explains them and repairs them on v2.3. The overlap check counts
78 illegal overlaps on v2.1 and 80 on v2.2 and on v2.3, where v2.0 with
two macros had 52. On v2.3 all 80 are one kind, Magic's "obsm4 and
metal4": a macro's Metal4 obstruction under the Metal4 power stripes that
cross it. Twenty-six for each macro accounts for 78 and not for 80; the
other two are the same kind, and which stripes they belong to has not
been looked up. LVS, the antenna
check and the Tiny Tapeout precheck, which runs IHP's KLayout design-rule
deck on the whole layout, pass on all three.

After each of the three layouts the netlist is proven equal to the RTL
(1,538 signals on v2.3: every output, all 1,107 flip-flops and every pin
of the three memories), and the whole cocotb suite, 76 tests on v2.3,
passes on the gate-level netlist, the Ethernet tests at a 40 MHz clock.
Those simulations have no gate delays in them: the speed rests on static
timing analysis.

## v2.3 laid out again: the signoff warnings, explained and repaired

The warnings that arrived with the SRAM macros were on the macros' pins,
as suspected, and the final v2.3 layout no longer has them. The RTL is
v2.3's, unchanged; five layout settings changed. v2.4 kept those settings.

**What they were.** The checker's reports name every pin. On the first
v2.3 layout:

| | Fast corner | Slow corner | Typical corner |
|---|---|---|---|
| Pins over the capacitance limit | 16 | 15 | 15 |
| Pins over the slew limit | 2 | 14 | 3 |

Every capacitance violation is a data output of an SRAM macro. The
macro's timing table for an output ends at 64 fF, the tools take the end
of the table as the pin's limit, and the worst output drove 102 fF. The
slew violations are on five address and data inputs of the macros, whose
table ends at 0.48 ns at the typical corner and 0.60 ns at the slow one
(the worst input saw 1.52 ns there), and, at the slow corner only, nine
pins of one ordinary net at 2.77 ns against the cell library's 2.51 ns.

**Why the tools left them.** The flow repairs slew and capacitance after
placement, from an estimate of each wire. The estimate counts a wire's
capacitance to ground. The extracted layout has almost as much again
between neighbouring wires: 70.8 pF to ground and 62.9 pF of coupling.
So a net the tool considers repaired, at no more than 80% of its limit,
can end far over it: 80% of 64 fF is 51 fF, and the worst output measured
102 fF. The cell library's own limits, 0.3 pF and 2.5 ns, are loose
enough that this rarely shows. The macros' are not.

**What was tried.** Three more layouts of the same RTL, each on a branch:

| | First layout | A second repair after global routing, 25% margin (`sram-repair`) | Both repairs with margins of 60% and 75% (`sram-margins`, kept) | A buffer placed beside every SRAM pin (`sram-eco`) |
|---|---|---|---|---|
| Capacitance violations, fast / slow / typical | 16 / 15 / 15 | 13 / 11 / 12 | 0 / 0 / 0 | 0 / 0 / 0 |
| Slew violations, fast / slow / typical | 2 / 14 / 3 | 2 / 9 / 3 | 0 / 0 / 0 | 0 / 4 / 0 |
| Setup slack, slow corner | 1.71 ns | 1.93 ns | 1.24 ns | 1.85 ns |
| Hold slack, fast corner | 0.104 ns | 0.105 ns | 0.104 ns | 0.106 ns |
| Buffers added to repair timing | 2,913 | 2,970 | 3,154 | 2,970, and the 128 placed |
| Detailed routing cleared on iteration | 7 | 5 | 18 | 9 |
| The gds job | 37 to 42 minutes | 53 minutes | 69 minutes | 46 minutes |

A second repair pass at a margin near the default did little, because it
repairs to the same estimate. Margins wide enough to cover the coupling
cleared every violation, the ordinary net included. The buffers placed by
hand, a `buf_8` after each of the 48 data outputs and a `buf_2` before each
of 80 inputs, also cleared every macro pin and left four
pins of one ordinary net over the slew limit at the slow corner (2.89 ns
against 2.51 ns). They are 128 coordinates that would have to be moved
by hand if a macro moved. The margins were taken: settings in
`src/config.json` and nothing placed by hand. All four layouts pass LVS,
the precheck, the proof that the netlist equals the RTL and the 76 tests
on the netlist.

**What the margins cost.**

| | First layout | The final v2.3 layout |
|---|---|---|
| Standard cells | 14,837 | 15,065 |
| Buffers added to repair timing | 2,913 | 3,154 |
| Antenna diodes | 39 | 26 |
| Utilisation at floorplanning, and laid out | 23.8%, 27.0% | 23.8%, 27.2% |
| Wire | 0.75 m | 0.76 m |
| Setup slack, slow / typical / fast corner | 1.71 / 4.36 / 4.90 ns | 1.24 / 4.40 / 4.92 ns |
| Hold slack, fast corner | 0.10 ns | 0.10 ns |
| Slew and capacitance violations | 29 at the slow corner, 18 at each of the others | none |
| Detailed routing | 18 minutes | 44 minutes |
| The gds job | 37 to 42 minutes | 69 minutes |

The flip-flops, gates, inverters and clock cells are the same in both:
only the repair buffers and the diodes differ. The utilisation the other
tables give is the figure at floorplanning, before the tools add buffers.

Half a nanosecond of setup slack went at the slow corner, and routing was
harder. The router's five usual passes left 75 violations; two were still
there from its 7th iteration to its 16th, and it cleared them on its
18th, after the same jump to its 17th setting that v2.1's first layout
made. A design this close to a hard run can have one, and this is one.
The flow repeats itself exactly: the first v2.3 layout and a second one
of the same sources agreed in every pass's violation count and to the
micrometre of wire (748,366 um). So a rebuild of these sources gives this
layout again, and a change to the RTL starts from a routing run with
little to spare and 1.24 ns at the slow corner. At the time,
two tests ran the chip at 48 and 50 MHz (MVB and LFAST; LFAST's now uses
25 MHz and MVB's 36); the rest ask for 40 MHz at most, which has 5 ns more.

**What the reports also show.** They list 83 pins that drive more than
the eight loads the flow aims for (140 on the first layout), nearly all
of them the last buffers of the clock tree, with up to 16 loads each. That target is the flow's own; no signoff check is made on it, and
it is noted here because the report prints it. The 80 overlap notes are
unchanged, as they should be: they are the power stripes over the macros,
described above.

**Still not explained:** the 389 inverters that v2.3's synthesis added.
The checker now reports no setup, hold, slew or capacitance violation at
any corner.

## v2.4: ALU and pin capture

v2.4 adds a 1-cycle bitwise ALU and on-chip capture of the pins into the
packet buffer, with v2.3's final layout settings. From the CI run of
commit 542bdd4 (the `gds`, `precheck`, `gl_equiv`, `gl_test` and `gl_sdf`
jobs) and the layout's `metrics.csv`:

| | v2.4 |
|---|---|
| Standard cells | 15,588, and 3 SRAM macros |
| Flip-flops | 1,137 |
| Utilisation | 27.7% (18.5% standard cells) |
| Wire | 0.83 m |
| Setup slack, slow corner, 20 ns target | +0.50 ns |
| Hold slack, fast corner | +0.12 ns |
| Reported power | 4.56 mW |
| Slew, capacitance and antenna violations; LVS and routing DRC errors | 0 |
| Tiny Tapeout precheck | passes |
| Netlist proven equal to the RTL (`gl_equiv`) | 1,569 signals: every output, all 1,137 flip-flops and every pin of the three memories |
| cocotb suite on the gate-level netlist (`gl_test`) | 134 of 134 |
| Netlist with the layout's cell delays (`gl_sdf`) | 11 of 11 at the fast corner only (the job ran that corner three times; see the correction above); 14,233 cells and 32,391 delay paths |
| The gds job | about 44 minutes |

Setup slack fell from v2.3's 1.24 ns to 0.50 ns. As the sections above
say, slack within about a nanosecond moves from one layout run to the
next; 50 MHz is what static timing analysis says this layout can do, not
something a test has shown. The reports list 85 pins that drive more than
the flow's target of eight loads (83 on v2.3), all of them the last
buffers of the clock tree; no signoff check is made on it.

## v2.5: four threads, at 25 ns

v2.5 doubles the threads to four, each with its own 256-word program
memory, so the chip holds five SRAM macros. v2.4's two-thread layout
met 50 MHz with 0.50 ns to spare; the four-thread layout targets 25 ns
(40 MHz), and `info.yaml` declares 40 MHz. From the CI run of commit 4081b16 (the
`gds`, `precheck`, `gl_equiv`, `gl_test` and `gl_sdf` jobs, run
49188340567) and the layout's `metrics.json`:

| | v2.5 |
|---|---|
| Standard cells | 29,589, and 5 SRAM macros |
| Flip-flops | 2,033 |
| Utilisation | 46.5% (36.4% standard cells) |
| Wire | 1.51 m |
| Setup slack at a 25 ns target, slow / typical / fast | +4.45 / +5.85 / +6.36 ns |
| Hold slack, fast / typical / slow | +0.094 / +0.270 / +0.574 ns |
| Reported power | 6.37 mW |
| Slew, capacitance and antenna violations; LVS and routing DRC errors | 0 |
| Tiny Tapeout precheck | passes |
| Netlist proven equal to the RTL (`gl_equiv`) | 2,713 signals: every output, every flip-flop and every input of the five memories |
| cocotb suite on the gate-level netlist (`gl_test`) | 161 of 161 (run 49641255120, c72338a) |
| Netlist with the layout's cell delays (`gl_sdf`) | 11 of 11 at each of the three corners, each compiled for its own delays; 27,201 cells and 60,832 delay paths |
| The gds job | about 80 minutes (105 on `repair-eco`) |

**48 MHz, checked on this layout.** The MVB test ran the chip at 48 MHz
then, above the 40 MHz target (it now runs at 36 MHz). Static timing analysis of the same layout
was run again at 20.833 ns with nothing else changed: the layout's own
netlist, parasitics, libraries and SDC, in LibreLane 3.1.0.dev4's own
container (workflow `sta48` on its own branch, run 49422804916, reading
gds run 49309858352's logs). The SDC's input and output delays are 20% of
the period, so they shrink with it. Run first at 25 ns, it gives the
layout's own figures to the last digit.

| Corner | Setup slack, 25 ns | Setup slack, 20.833 ns | Hold slack (both) |
|---|---|---|---|
| Slow (1.08 V, 125 C) | +4.4536 ns | +0.2866 ns | +0.5737 ns |
| Typical (1.20 V, 25 C) | +5.8497 ns | +4.5996 ns | +0.2699 ns |
| Fast (1.32 V, -40 C) | +6.3632 ns | +5.1131 ns | +0.0936 ns |

48 MHz is met at every corner, by 0.29 ns at the slow one. That is a check
of this layout, not a clock claimed: slack moves by about a nanosecond from
one layout run to the next, so the claim stays 40 MHz.

### The signoff warnings, and how they were cleared

The first four-thread layout at a 25 ns target (commit e272808, built
again unchanged as 3e1bfb6) left three warnings: sram3's data output
`A_DOUT[8]` driving 69.4 fF against the macro's 64 fF limit at every
corner, and, at the slow corner only, both ends of one ordinary net over
the 2.51 ns slew limit (2.73 ns at `_32707_/Y`, 2.74 ns at `wire130/A`).
The repair after global routing already ran, with v2.3's margins of 60%
and 75%. Both leftovers are long wires, where the repair's estimate,
which counts a wire's capacitance to ground and not to its neighbours,
falls furthest short.

Two changes, each tried on its own branch first, clear all three. The
repair now buffers any wire longer than 400 um
(`GRT_DESIGN_REPAIR_MAX_WIRE_LENGTH`, branch `repair-wirelen`), which
cleared the slew warning but not the capacitance one: that pin drove a
single buffer the repair placed away from it, and the wire between them
was nearly the whole load (66.5 fF extracted before, 71.8 fF after). So
a buffer is now placed by hand beside the pin, with the step v2.3's
`sram-eco` branch used for every SRAM pin (above), just before detailed
routing so no later repair moves it (branch `repair-eco`). The pin now
drives 2.8 fF of wire and that buffer's input. On the same RTL, from CI
runs 49026499200, 49062169551 and 49128676155:

| | Neither (3e1bfb6) | Wire limit (56e1868) | Both (b3d15ee, kept) |
|---|---|---|---|
| Setup slack, slow / typical / fast | +3.74 / +5.81 / +6.34 ns | +4.62 / +5.85 / +6.37 ns | +4.45 / +5.85 / +6.36 ns |
| Hold slack, fast / typical / slow | +0.106 / +0.303 / +0.648 ns | +0.094 / +0.270 / +0.573 ns | +0.094 / +0.270 / +0.574 ns |
| Slew warnings, slow corner | 2 pins, one net | 0 | 0 |
| Capacitance warnings, every corner | 1 (`sram3/A_DOUT[8]`, 69.4 fF) | 1 (the same pin, 74.4 to 74.8 fF) | 0 |
| Utilisation (standard cells) | 46.0% (35.8%) | 46.5% (36.4%) | 46.5% (36.4%) |
| Buffers added to repair timing | 6,143 | 6,629 | 6,629, and the one placed by hand |
| LVS, antenna and routing DRC | clean | clean | clean |
| Tiny Tapeout precheck, `gl_equiv` | pass | pass | pass |
| `gl_sdf`, 11 tests at each corner | 33 of 33 | 33 of 33 | 33 of 33 |
| `gl_test` | 136 of 136 | 140 of 140 (the four tests added since) | 140 of 140 |
| Reported power | 6.36 mW | 6.37 mW | 6.37 mW |
| The gds job | 65 minutes | 85 minutes | 105 minutes |

The kept layout has no signoff warnings at any corner. Its slow-corner
setup slack is 0.17 ns below the wire limit's alone; the worst path
starts at sram0, not through the new buffer, so this is the run-to-run
movement the sections above describe, and it is still 0.72 ns above the
first layout. Hold slack at the fast corner is 0.013 ns below the first
layout's, at +0.094 ns.

## v2.6: the output injector

v2.6 adds the output injector to v2.5: 61 flip-flops, three registers and
a second pin register in front of the pads. From the CI run of commit
f03385f (the `gds`, `precheck`, `gl_equiv`, `gl_test` and `gl_sdf` jobs,
run 50513893061) and the layout's `metrics.json`:

| | v2.6 | v2.5, for comparison |
|---|---|---|
| Standard cells | 30,367, and 5 SRAM macros | 29,589, and 5 |
| Flip-flops | 2,094 | 2,033 |
| Utilisation | 47.4% (37.4% standard cells) | 46.5% (36.4%) |
| Wire | 1.62 m | 1.51 m |
| Setup slack at a 25 ns target, slow / typical / fast | +3.73 / +6.66 / +6.88 ns | +4.45 / +5.85 / +6.36 ns |
| Hold slack, fast / typical / slow | +0.060 / +0.224 / +0.510 ns | +0.094 / +0.270 / +0.574 ns |
| Reported power (OpenSTA `report_power` after routing: typical corner, 1.20 V, 25 C, 25 ns clock, extracted wiring, the tool's default switching activity, SRAM macros included) | 6.55 mW | 6.37 mW |
| Slew, capacitance and antenna violations; LVS and routing DRC errors | 0 | 0 |
| Tiny Tapeout precheck | passes | passes |
| Power grid (the flow's IR-drop report after routing, typical corner) | every shape on VPWR and on VGND connected; worst drop 0.10 mV and 0.09 mV (run 50935898563, dcf95f7, whose layout is this one again) | not recorded here |
| Netlist proven equal to the RTL (`gl_equiv`) | 2,772 signals | 2,713 signals |
| cocotb suite on the gate-level netlist (`gl_test`) | 168 of 168 (run 50585162473, a51d77c, whose layout is this one again) | 161 of 161 |
| Netlist with the layout's cell delays (`gl_sdf`) | 12 of 12 at each of the three corners (36 of 36) | 11 of 11 (33 of 33) |
| The gds job | 115 minutes | about 80 minutes |

It took two repairs to get there. The injector watches the pins, so its
edge counter sits at the end of the chip's longest path:

| gds run | First layout (2226143, 50378896869) | Setup margin (a1b9e1b, 50444541910) | And three buffers (f03385f, 50513893061, kept) |
|---|---|---|---|
| Setup slack, slow corner | **-0.06 ns**, 5 paths | +3.70 ns | +3.73 ns |
| Hold slack, fast corner | +0.038 ns | +0.062 ns | +0.060 ns |
| Slew violations, slow corner | 0 | **1** (`sram2/A_WEN`, 0.621 ns against 0.595) | 0 |

- **The setup margin.** The flow's setup repair runs before routing, where
  it saw about 6 ns of slack on those paths and so did nothing. It is now
  asked for 9 ns (`PL_RESIZER_SETUP_SLACK_MARGIN`). The worst path is no
  longer the injector's: it starts at a program memory, as v2.5's does.
- **The buffers.** In that layout one weak buffer drove a memory's write
  enable, seven gates and about 200 um of wire. A buffer now sits beside
  that pin, and beside two read enables with nearly as much wire on a weak
  driver, placed by the step that v2.5 uses for `sram3/A_DOUT[8]`.

Another layout tried the other way round, with the injector counting its
edge one clock later (branch `v26-inj-pipe`, run 50460794272). It also
closed, at +3.64 ns, and left the same pin over its slew limit, so the RTL
was left as it was.

**What v2.6 costs in margin.** 0.72 ns of setup slack at the slow corner
and 0.034 ns of hold slack at the fast one, against v2.5. Both are still
met, and slack moves by about a nanosecond from one layout run to the next.

**The thinnest margin is hold, at the fast corner: +0.060 ns.** That is 60
ps, met, and less than v2.5's 94 ps. Setup has far more room, +3.73 ns at
the slow corner. No chip-level test clocks the chip above 40 MHz (the
fastest is 40 MHz itself; the USB device model beside it has its own 48 MHz
clock).

**MVB, from 48 MHz to 36.** In the runs above the MVB test clocked the chip
at 48 MHz, over the 40 MHz target, and this layout was not expected to meet
that: v2.5's lost 4.17 ns at the slow corner between 25 ns and 20.833 ns,
which off v2.6's +3.73 ns leaves about -0.4 ns. The program now makes a half
bit in 12 clocks instead of 16, so its 1.5 Mbit/s comes from 36 MHz. At
that clock the test passes on the RTL and, run on a workstation, on this
layout's netlist (f03385f), without delays and with the cells' delays at all
three corners. No test now runs the chip above 40 MHz.
