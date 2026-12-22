#!/usr/bin/env bash
# Re-run most of the checks behind the claims in docs/submission.md, in order, and
# print one line per claim. Stops at nothing: a failed stage is reported and
# the rest still run. Exit status is the number of failed stages.
#
#   ./reproduce.sh          everything that needs no layout build
#   ./reproduce.sh quick    skip the OCaml suite (random tests and the proof, the long part)
#
# Needs, all set up in docs/running.md: opam with the packages there
# (js_of_ocaml included), z3, Node 22 or newer, Icarus Verilog, Python 3.13 or older
# with `pip install -r test/requirements.txt`, and yowasp-yosys (pip) for the
# memory stage, which fails without it. With sigrok-cli installed and
# test/extra_decoders.sh run, the cocotb stage also has outside decoders
# judge the protocols; without them those verdicts are skipped. The board
# emulation (Verilator, Node 22), the RTL-to-netlist proof, and SDF
# timing-annotated gate-level simulation (`make -C test GATES=yes SDF=<sdf>`)
# run in CI; section 8 of docs/design-and-verification.md has their commands.
set -u
cd "$(dirname "$0")"
mode="${1:-full}"
dune() { if command -v dune >/dev/null 2>&1; then command dune "$@"; else opam exec -- dune "$@"; fi; }
log=_reproduce; mkdir -p "$log"
fails=0; summary=""
stage() { # stage <id> <claim> <command...>
  local id="$1" claim="$2"; shift 2
  local t0=$SECONDS
  printf '%-10s %s ... ' "$id" "$claim"
  if "$@" >"$log/$id.log" 2>&1; then r=ok; else r=FAIL; fails=$((fails+1)); fi
  printf '%s (%ds)\n' "$r" $((SECONDS-t0))
  summary="$summary$r  $id  $claim\n"
}
missing=""
for t in python3 z3 iverilog; do command -v $t >/dev/null 2>&1 || missing="$missing $t"; done
command -v dune >/dev/null 2>&1 || command -v opam >/dev/null 2>&1 || missing="$missing dune/opam"
[ -n "$missing" ] && echo "missing tools:$missing (stages that need them will fail)"

examples() { for f in examples/*.s; do _build/default/bin/pe_sim.exe asm "$f" >/dev/null || return 1; done; }
blind() { for s in 1 2 3; do PE_SIM=_build/default/bin/pe_sim.exe python3 examples/ws2812/accept.py examples/ws2812 $s || return 1; done; }
cocotb() { make -C test clean >/dev/null 2>&1; (cd test && make && python3 -m cocotb_tools.check_results results.xml); }
census() { python3 flex/run_on_chip.py; }

stage build    "RTL, firmware images and examples build from source"       dune build
if [ "$mode" != quick ]; then
stage ocaml    "ISA, lockstep, coverage, firmware and the whole-chip proof" dune runtest --force
fi
stage examples "every example program assembles"                           examples
stage memory   "the memories in the proofs equal IHP's models of the SRAMs" python3 formal/sram_equiv.py
stage figures  "timing diagrams match the reference model"                 python3 docs/figures.py --check
stage blind    "blind-written WS2812 firmware passes its hidden test"      blind
stage drift    "generated files match the committed copies"                git diff --exit-code src/ test/ examples/ docs/playground.html
stage cocotb   "chip-level tests, third-party devices and the host driver" cocotb
stage census   "blind census firmware matches reference model on RTL"      census

printf '\n%b' "$summary"
echo "logs: $log/"
exit $fails
