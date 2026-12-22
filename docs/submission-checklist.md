# Submission checklist

The [competition page](https://blog.janestreet.com/protocol-emulator-asic-competition/)
as it stood on 22 December 2026, one row for each thing it requires or
advises, with where the evidence is and its state. The deadline is 11:59 pm,
anywhere on Earth, 18 January 2027. The final submission form was not yet on
the page.

**Met** means the evidence was opened and checked on that date. **Gap** and
**Differs** rows are explained under the tables. The layout evidence is the
`gds` workflow's run
[50935898563](https://github.com/tavelarocque/protocol-emulator/actions/runs/50935898563)
on commit dcf95f7.

## What to submit

| The page asks for | Evidence | State |
|---|---|---|
| A link to a public repository | [github.com/tavelarocque/protocol-emulator](https://github.com/tavelarocque/protocol-emulator), public | Met |
| Open source | [`LICENSE`](../LICENSE), Apache 2.0; third-party test models keep their own licences, named in their folders | Met |
| RTL | [`hw/`](../hw) (Hardcaml) and the Verilog it generates, [`src/protocol_emulator.v`](../src/protocol_emulator.v); CI fails if the two differ | Met |
| Tests | [`test/test.py`](../test/test.py), 168 chip-level tests; [`sim/`](../sim), the OCaml tests and proofs | Met; all pass in CI on dcf95f7 |
| A passing GDS from the Tiny Tapeout flow | the `gds` job of the run above | Met |
| A passing precheck | the `precheck` job: ten checks, all passing, KLayout DRC among them | Met, and passed again on 22 December with that day's tools and PDK (note 1) |
| Architecture documentation | [`architecture.md`](architecture.md), [`design-and-verification.md`](design-and-verification.md) | Met |
| Instruction-set documentation | [`isa.md`](isa.md), v2.6 | Met |
| An assembler or toolchain | [`model/asm.ml`](../model/asm.ml), used through [`pe_sim`](../bin/pe_sim.ml), and the [playground](https://tavelarocque.github.io/protocol-emulator/playground.html) with nothing to install | Met |
| Example programs for the protocols supported | [`examples/`](../examples), one file to a protocol engine | Met; Ethernet's two files were missing and were added on 22 December |
| A write-up of the verification approach | [`submission.md`](submission.md) section 4, [`design-and-verification.md`](design-and-verification.md), [`verification-layers.md`](verification-layers.md) | Met |
| How AI tools were used | [`submission.md`](submission.md#6-how-i-used-ai-tools) section 6 | Met |
| The verification tools described | [`design-and-verification.md`](design-and-verification.md) section 8, [`running.md`](running.md) | Met |
| A video or demo (optional) | the playground, the [tour](https://tavelarocque.github.io/protocol-emulator/tour.html) and the [demo](demo.html) are public; the video has a script and frames in [`video/`](video) | **Gap:** the video is not recorded |
| One entry to a team; the submission form | the form is to be added to the page | Open: nothing to fill in yet |

## The project files

| The page or the template asks for | What is there | State |
|---|---|---|
| `info.yaml`: 8x4 tiles | `tiles: "8x4"` | Met |
| A clock that closes timing | `clock_hz: 40000000`; `CLOCK_PERIOD` 25 ns in [`src/config.json`](../src/config.json); slack +3.73 ns setup at the slow corner, +0.060 ns hold at the fast one | Met |
| Pinout | 3 inputs, 8 outputs and 8 bidirectional pins named as in the RTL and [`info.md`](info.md); `ui[3]` to `ui[7]` unused and blank | Met |
| Title, author, language, top module, source files | filled in; the three source files exist | Met |
| A description that matches v2.6 | "a four-thread PIO-style CPU; UART, SPI, I2C, JTAG, SWD, USB, 1-Wire, PS/2, CAN as firmware over SPI" | Met: true of v2.6. It names neither Ethernet nor the injector |
| [`info.md`](info.md), the datasheet | the register map agrees with [`isa.md`](isa.md) and the host driver, and the word counts with the images | Met; the injector was only in the register table, and is now described with an example |
| Reset puts the design in a known state | `rst_n` clears every register on the next clock edge; the memories are not cleared | Met; the datasheet did not say that reset needs the clock running, or that a deselected design must be loaded again, and now does |
| External parts documented | [`info.md`](info.md), "External hardware" | Met; Ethernet's need for an accurate clock was added |

## Protocols the page names

All results are simulation; the test names are in [`test/test.py`](../test/test.py).

| Protocol | State |
|---|---|
| UART, common rates | Met, both directions; the bit time is a number the host loads |
| SPI, modes 0 to 3 | Met: a controller for each mode, and a device for mode 0. Mode 2 was missing and was added on 22 December, checked on the reference model with sigrok ([`examples/spi_mode2`](../examples/spi_mode2)); it has no chip-level test |
| I2C, 100 and 400 kHz | Met, controller and target |
| Several protocols at once; controller and target roles (a plus) | Met: `test_four_protocols_four_threads`; I2C and SPI in both roles |
| Low-speed USB (stretch) | Met as a host. The chip does the line coding's clock recovery and end of packet; the host computer does CRCs, bit stuffing and NRZI |
| 10 Mbit Ethernet (stretch) | Met, sending and receiving, with the Manchester code, CRC-32 and clock recovery on the chip. The receiver needs a clean, short link |
| JTAG, SWD, PS/2, CAN | Met |

## The flow, against the template and the page's advice

Compared with `ttihp-verilog-template` at
[3b87b05](https://github.com/TinyTapeout/ttihp-verilog-template/commit/3b87b05b738e62103995470f655c4d218d6407fb)
(3 December), `tt-gds-action` at its `ttihp27a` tag
([715292c](https://github.com/TinyTapeout/tt-gds-action/commit/715292c32fb10dbb8efe8e4378e66828e6977c05),
8 December), and `ttihp-cmos5l-sram-example` at 15ac9bc. Nothing in the flow
was changed for this list.

| Item | Here | State |
|---|---|---|
| The GDS, precheck and viewer actions | pinned to `df73a1e`, the `ttihp27a` tag before 3 December | **Differs** (1) |
| LibreLane and the PDK | 3.1.0.dev4 and PDK 89d42ee; the tag now has 3.1.0rc1, and PDK e73adb4 in the precheck | **Differs** (1) |
| Runner and helper actions | `ubuntu-24.04`, `checkout@v6`, `setup-python@v6`; the template has `ubuntu-26.04` and `v7` | **Differs** (2) |
| The docs workflow's `pdk` | not given, so it takes the action's default, `sky130A`; the template now passes `ihp-sg13cmos5l` | **Differs** (3) |
| cocotb | 2.0.1; the template has 2.1.0 | **Differs** (2) |
| Gate-level test | a job of its own in six parts, with the outside decoders, in place of the template's `gl_test` action; `gl_sdf` and `gl_equiv` are added | Differs on purpose: one job passed GitHub's 6-hour limit |
| Layout settings | `FP_IO_HLENGTH`, `FP_PDN_VPITCH` and the like, the older names; the template renamed them on 25 November | **Differs** (2) |
| The `fpga` workflow | off, as in the template | Same |
| SRAM power straps | the `ExtendPowerStripes` step and its files are the example's, unchanged; it ran after the power grid was made, on all five macros | Met |
| Not editing only the LEF | the macros' LEF and GDS are the PDK's own | Met |
| LVS matches | "Circuits match uniquely", 30,423 nets on each side | Met |
| The IR-drop report says all shapes are connected | "All shapes on net VPWR are connected", and the same for VGND; worst drop 0.10 mV and 0.09 mV at the typical corner | Met |
| Magic DRC errors only inside the macros | Magic DRC is off, as in the example; the precheck runs KLayout's | Met |
| A custom SDC file | none: LibreLane's default constraints, with the clock on `clk` | Not needed |
| Gate-level simulation (strongly advised) | 168 of 168 tests; 36 of 36 with the layout's cell delays | Met |
| Under GitHub's 6-hour limit | the layout took 79 minutes; the longest job 4 hours 20 minutes | Met |

**1. The pinned action.** The tag moved to newer tools after this layout was
signed off, and a new LibreLane lays the chip out again with different
slack; hold has only 0.060 ns to spare. The page says Tiny Tapeout plans no
change to 8x4 that would mean re-hardening, and that it will help the
winners re-harden for a newer flow. The pin is therefore safe for the
layout.

It does not hold the precheck back either. On 22 December the finished
layout from the run above was put through the tag's own precheck, with
PDK e73adb4 and the newest `tt-support-tools`
([a329b99](https://github.com/TinyTapeout/tt-support-tools/commit/a329b99ef7e38e8c7953c06e2a02fb94bf67dbdd)):
all ten checks pass
([run 51148327157](https://github.com/tavelarocque/protocol-emulator/actions/runs/51148327157)).

**2. Versions.** These do not touch the layout. The checks pass with the
versions here.

**3. The docs workflow.** It checks `info.yaml` and builds the datasheet, and
it passes. With the default it checks against another process's rules.

`src/config.json` turns two of LibreLane's errors into warnings, as the SRAM
example does: the power-grid check that runs before the straps are added
(so its count is large and means nothing), and Magic's "illegal overlaps"
over the macros' outlines (128). The IR-drop report, LVS and the precheck,
which come later, are the ones to read.

## The setup instructions, followed from a fresh clone

A new session that had not worked on the project cloned commit f8bcb0c on 22
December into an empty folder, on a Mac (Apple M5 Pro, 18 cores), and
followed the README and [`running.md`](running.md) to the letter.

**Three steps failed as written:**

- `dune build` stopped because js_of_ocaml was not in the install list.
- cocotb 2.0.1 refused the Mac's Python 3.15; it takes 3.13 or older.
- The board emulation did not build on macOS.

With each worked around:

| Check | Result | Time |
|---|---|---|
| Clone, opam switch and packages | works | about 4 minutes |
| `dune build` | works; every generated file, the Verilog included, is the same as the committed one | 7 s |
| `dune runtest`, the OCaml suite and proofs | passes | 72 minutes |
| Eight chip-level tests by name, three with the added decoders | 8 of 8 pass | about a minute |
| The injector example and every `examples/*.s` | output as documented | seconds |
| The RTL-to-netlist proof on the v2.6 layout's netlist | proved, and all five planted bugs caught | 4 minutes |
| `formal/sram_equiv.py`, the memory proofs | both memories proved and one of two planted bugs caught; **stopped before the second** because the disk was nearly full | 11 minutes |
| The emulated board, USB | passes, with the numbers CI prints | 31 s |
| The emulated board, every other protocol | 7 of 8; the SPI flash scenario cannot find its file when the checkout's path is over 98 characters | 46 s |
| The CAN controller's reproduction | all expected results | 10 s |
| The README's links | all resolve on this branch | |

**Not run:** `./reproduce.sh`, the full 168-test cocotb suite, and the
gate-level simulation, which are too heavy for that machine. All but
`./reproduce.sh` itself pass in CI on commit dcf95f7.

Then fixed: the clone command, the missing packages, the Python version,
sigrok-cli and the added decoders, where the netlist and the Liberty file
come from, the times, how to run one test, the emulated board's numbers, and
in code the board emulation's build on a Mac and its limit on the length of
the path.

**A second fresh session** followed the corrected instructions the same day,
from a new clone of commit 9daf706 on the same Mac:

| Check | Result | Time |
|---|---|---|
| Clone, opam switch and packages | works as written | about 3 minutes |
| `dune build`, and the example tests in place of the whole suite | works as written | 9 s |
| The Python environment and two chip-level tests by name | 2 of 2 pass | 17 s |
| The added decoders, then `test_cjtag`, which needs one | passes | 49 s |
| The netlist proof, from the download on | proved, and all five planted bugs caught | 3 minutes |
| The emulated board: every protocol, then USB | 8 of 8, from a path over 128 characters; USB with CI's numbers | 80 s |
| The two injector tests on the RTL, the injector example, the CAN reproduction | pass | 30 s |
| `docs/summary.py`, `docs/figures.py` and `flex/counts.py`, each with `--check`; the SPI mode 2 check | pass | seconds |
| The assembler and simulator, as in [`examples/README.md`](../examples/README.md#try-one) | output as printed there | seconds |

Three steps still tripped over the text: the netlist was unpacked into a
folder that then stopped `dune build`, `brew install node@22` puts no `node`
on the path, and one command was written for another folder. These were fixed
afterwards. The netlist section and the example were then run again as they
now stand, with `dune build` after them, in a checkout that was already set
up; the whole page has not been followed a third time.

**Left as it is:** a test whose outside decoder is missing passes, and some
do not say so. `REQUIRE_SIGROK=1`, which CI sets, makes it fail.
