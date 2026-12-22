# Running the checks

```
git clone https://github.com/tavelarocque/protocol-emulator
cd protocol-emulator
```

`./reproduce.sh` re-runs most of the checks that need no layout build and
prints one pass or fail line for each. Allow two hours or more: on an
18-core Apple M5 Pro the OCaml suite took 72 minutes and the memory proofs
more than 11, and in CI the chip-level tests take 68. It needs the first
two sections below, and Yosys (`pip install yowasp-yosys`) for the memory
proofs. It does not run the injector scorecard
([`scorecard.md`](scorecard.md#reproduce)) or the standalone CAN
reproduction ([`can-finding.md`](can-finding.md)).

CI runs all of this on Ubuntu 24.04. On macOS everything here works but one
library for the infrared tests, marked below.

## OCaml: the RTL, the reference model and the proofs

You need opam (run `opam init` once if it is new), z3 and Node 22 or newer. On
macOS: `brew install opam z3 node gmp pkg-config`. On Ubuntu:
`apt install opam z3 libgmp-dev pkg-config zlib1g-dev`, and Node from
[nodejs.org](https://nodejs.org).

The project uses its own opam switch on OCaml 5.3.0 (Hardcaml's waveform
viewer does not build on 5.4 yet). Making it takes about four minutes.

```
opam switch create hardcaml ocaml-base-compiler.5.3.0
opam switch link hardcaml          # run inside the repository
eval $(opam env)
opam pin add -n -y js_of_ocaml-compiler 6.2.0
opam pin add -n -y js_of_ocaml 6.2.0
opam install hardcaml hardcaml_waveterm hardcaml_verify ppx_hardcaml ppx_jane core dune js_of_ocaml-compiler js_of_ocaml
dune build      # build, regenerate src/protocol_emulator.v and test/*.hex: seconds
dune runtest    # the OCaml verification suite and the proofs: over an hour
dune promote    # accept expect-test output after checking the diff
```

js_of_ocaml compiles the reference model for the playground; without it
`dune build` stops with an error. `dune runtest` uses z3 for the proofs and
Node to check that the playground's model matches the native one.

## The chip-level tests

You need Icarus Verilog (`brew install icarus-verilog`, or
`apt install iverilog`) and **Python 3.13 or older**: cocotb 2.0.1 refuses
anything newer. CI uses 3.11.

```
python3.13 -m venv .venv && . .venv/bin/activate
pip install -r test/requirements.txt
cd test
make COCOTB_TESTCASE=test_echo,test_glitch_sbus    # a few tests by name: seconds
make                                               # all 168: about an hour
cd ..
```

Many of these tests hand the recorded pins to decoders other people wrote.
For that, install sigrok-cli (`brew install sigrok-cli`, or
`apt install sigrok-cli`), then fetch the decoders its package does not
include (under a minute, 115 MB):

```
bash test/extra_decoders.sh
```

**Without sigrok-cli or those decoders the tests still pass, but the outside
decoder's verdict is skipped, and not every test says so.** Set
`REQUIRE_SIGROK=1`, as CI does, to make a missing decoder a failure. The
script builds the IRMP library only on Linux, so on macOS the infrared tests
that use it fail with that setting.

## The gate netlist

The RTL-to-netlist proof needs Yosys (`pip install yowasp-yosys`), the
netlist of the v2.6 layout, and IHP's standard-cell Liberty file. The
netlist is in the `tt_submission` artifact of
[run 50585162473](https://github.com/tavelarocque/protocol-emulator/actions/runs/50585162473),
kept until 20 March 2027. GitHub lets you download it only when logged in,
here with the `gh` command. The Liberty file comes from IHP's open PDK, at
the revision the layout used. From the top of the repository:

```
gh run download 50585162473 -R tavelarocque/protocol-emulator -n tt_submission -D _gl
rev=$(python3 -c "import json; print(json.load(open('_gl/tt_submission/pdk.json'))['PDK_VERSION'])")
lib=ihp-sg13cmos5l/libs.ref/sg13cmos5l_stdcell/lib/sg13cmos5l_stdcell_typ_1p20V_25C.lib
git init -q _pdk && cd _pdk
git remote add origin https://github.com/IHP-GmbH/IHP-Open-PDK.git
git sparse-checkout set --no-cone "$lib"
git fetch -q --depth 1 --filter=blob:none origin "$rev" && git checkout -q FETCH_HEAD
cd ..
python3 gl_equiv/check.py --netlist _gl/tt_submission/tt_um_tavelarocque_protocol_emulator.v --lib "_pdk/$lib" --mutants --yosys yowasp-yosys
```

The proof and its five planted bugs take about four minutes. Keep the two
folder names as they are: dune skips a folder whose name starts with `_`, and
the submission holds a `dune` file that would stop `dune build`.

## The demo board

The board emulation needs Verilator (`brew install verilator`, or
`apt install verilator`) and Node 22 or newer. It builds in seconds and runs in about
two minutes.

```
make -C test/board_emu
cd test/board_emu && node run_board.mjs && node run_usb.mjs
```

See [`test/board_emu/README.md`](../test/board_emu/README.md).
