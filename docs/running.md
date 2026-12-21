# Running the checks

`./reproduce.sh` re-runs most of the checks that need no layout build and
prints one pass or fail line for each (about 15 minutes for the OCaml suite
and proofs, about 40 for the two memory proofs, then about 25 for the cocotb
suite). It does not run the injector scorecard
([`scorecard.md`](scorecard.md#reproduce)) or the standalone CAN
reproduction ([`can-finding.md`](can-finding.md)).

## OCaml: the RTL, the reference model and the proofs

Uses a dedicated opam switch on OCaml 5.3.0 (Hardcaml's waveform viewer does
not build on 5.4 yet).

```
opam switch create hardcaml ocaml-base-compiler.5.3.0
opam switch link hardcaml          # run inside the repository
eval $(opam env)
opam install hardcaml hardcaml_waveterm hardcaml_verify ppx_hardcaml ppx_jane core dune
dune build      # build, regenerate src/protocol_emulator.v and test/*.hex
dune runtest    # run the OCaml verification suite (formal proof needs z3: brew install z3)
dune promote    # accept expect-test output after checking the diff
```

## The chip-level tests

The cocotb tests need Icarus Verilog and `pip install -r test/requirements.txt`,
then `cd test && make`.

## The gate netlist

The RTL-to-netlist proof needs Yosys (`pip install yowasp-yosys`), the
netlist from a layout build's `tt_submission` artifact and IHP's
standard-cell Liberty file:

```
python3 gl_equiv/check.py --netlist <netlist.v> --lib <cells.lib> --mutants --yosys yowasp-yosys
```

## The demo board

The board emulation needs Verilator and Node 22: `make -C test/board_emu`,
then `node run_usb.mjs` there (see
[`test/board_emu/README.md`](../test/board_emu/README.md)).
