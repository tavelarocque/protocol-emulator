# The chip-level tests

[`test.py`](test.py) drives the whole chip through its SPI port and its
pins, with [cocotb](https://docs.cocotb.org) on Icarus Verilog. For the setup
of everything else, see [`docs/running.md`](../docs/running.md).

## What you need

- Icarus Verilog (`iverilog`) and Python 3.11 or later.
- `pip install -r requirements.txt`, in a virtual environment.
- For the outside decoders: `sigrok-cli`, then `bash extra_decoders.sh`,
  which fetches the decoders sigrok does not ship, each at a fixed commit
  (one, the IRMP infrared library, is C and is compiled: on Ubuntu it needs
  `libglib2.0-dev` and `python3-dev`).
  Without them the tests still run, and the decoder's part is skipped. Set
  `REQUIRE_SIGROK=1`, as CI does, to fail instead of skipping.

## Running them

```sh
make                                            # every test
make COCOTB_TESTCASE=test_uart_tx,test_can      # only these
make COCOTB_TEST_MODULES=test_bringup           # the bring-up kit, on the RTL
```

`python3 -m cocotb_tools.check_results results.xml` exits non-zero if a test
failed. The waveform is `tb.fst` (GTKWave or Surfer; `tb.gtkw` lays it out).

## On the gate netlist

CI does this after every layout (`gl_test` and `gl_sdf` in
[`gds.yaml`](../.github/workflows/gds.yaml), which has the exact commands). By
hand it needs the netlist from a layout run's `tt_submission` artifact, copied
to `gate_level_netlist.v`, IHP's cell models under `PDK_ROOT`, and the two
patches `gds.yaml` makes to them; then `make GATES=yes`, or
`make GATES=yes SDF=<file>` with the cells' delays.

## What else is here

- `*.hex`: the firmware images, written by `dune build`.
- `sram_model/`: IHP's behavioural models of the SRAM macros.
- `sigrok.py`: hands recorded pins to sigrok's decoders.
- `board_emu/`: the host driver in MicroPython on an emulated demo board.
- `third_party/` and `usbhostslave/`: device models and cores by other
  people, used only in tests.
