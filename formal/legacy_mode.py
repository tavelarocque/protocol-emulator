#!/usr/bin/env python3
# SPDX-FileCopyrightText: © 2026 Tave La Rocque
# SPDX-License-Identifier: Apache-2.0
"""With the injector never written, the pads show exactly the pin register.

The equivalence proofs in sim/test_formal.ml compare the RTL with an
independent spec. A mistake made the same way on both sides would pass them.
This proves one property of the RTL directly, the one that makes v2.6 a
drop-in for v2.5: if the host never writes INJ_CTRL (0x65) or INJ_TIME
(0x66), the physical pin register P equals the pin register L in every
cycle after a reset, so the pads are driven exactly as before.

Two Yosys proofs on src/protocol_emulator.v, with the SRAM macros cut as in
gl_equiv (each output an arbitrary word):

  base   from any state, after one clock with rst_n low: P = L, the
         injector is disarmed and idle, and both registers hold 0;
  step   with both registers holding 0 in two cycles, if P = L and the
         injector is disarmed and idle in the first, the same holds in the
         second, for any state and any inputs.

"Never written" is stated as "both registers hold 0", which is what they
reset to. A write of 0 is allowed too; it changes nothing.

It then plants a bug (P loads the previous L, one cycle late) and requires
the step to fail, so the proof is shown to be able to fail.

Usage: legacy_mode.py [--yosys CMD]
"""

import argparse
import os
import shutil
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
U = "\\u_protocol_emulator."

SETUP = """read_verilog sram_cut.v project.v protocol_emulator.v
hierarchy -top tt_um_tavelarocque_protocol_emulator
proc; flatten; opt_clean
expose -input w:*.cut[*]
async2sync
"""

# The invariant: P = L, disarmed, not after a K-th edge, cycle count 0, and
# no counted edge waiting to be applied.
INVARIANT = [
    (U + "inj_pads", U + "pin_out"),
    (U + "inj_armed", "0"),
    (U + "inj_after", "0"),
    (U + "inj_elapsed", "0"),
    (U + "inj_seen", "0"),
]
NEVER_WRITTEN = [(U + "cfg_inj_ctrl", "0"), (U + "cfg_inj_time", "0")]


def prove(at_1, always, then):
    args = ["sat -seq 2"]
    args += [f"-set {a} {b}" for a, b in always]
    args += [f"-set-at 1 {a} {b}" for a, b in at_1]
    args += ["-prove-skip 1"]
    args += [f"-prove {a} {b}" for a, b in then]
    return SETUP + " ".join(args + ["-verify"]) + "\n"


BASE = prove([("rst_n", "0")], [], INVARIANT + NEVER_WRITTEN)
STEP = prove(INVARIANT, NEVER_WRITTEN, INVARIANT)

# The planted bug: in the cycles it is not being reset, P takes L as it was,
# not as it will be.
PLANT_FROM = "inj_pads <= _"
PLANT_TO = "inj_pads <= pin_out; // planted: "


def run(yosys, rtl, script, workdir):
    for f in ("gl_equiv/sram_cut.v", "src/project.v"):
        shutil.copy(os.path.join(ROOT, f), workdir)
    with open(os.path.join(workdir, "protocol_emulator.v"), "w") as out:
        out.write(rtl)
    with open(os.path.join(workdir, "proof.ys"), "w") as out:
        out.write(script)
    r = subprocess.run(
        yosys + ["-q", "proof.ys"], cwd=workdir, capture_output=True, text=True
    )
    return r.returncode == 0


def plant(rtl):
    # The generated register: "if (clear) inj_pads <= <ones>; else
    # inj_pads <= <next>;". The planted bug replaces <next>.
    lines = rtl.split("\n")
    hits = [n for n, l in enumerate(lines) if PLANT_FROM in l]
    if len(hits) != 2 or lines[hits[1] - 1].strip() != "else":
        sys.exit(f"cannot find P's next-value assignment ({len(hits)} candidates)")
    n = hits[1]
    lines[n] = lines[n].replace(PLANT_FROM, PLANT_TO + "_", 1)
    return "\n".join(lines)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--yosys", default="yowasp-yosys")
    a = ap.parse_args()
    yosys = a.yosys.split()
    with open(os.path.join(ROOT, "src", "protocol_emulator.v")) as f:
        rtl = f.read()
    ok = True
    with tempfile.TemporaryDirectory() as d:
        for name, script, rtl_used, expect in [
            ("base", BASE, rtl, True),
            ("step", STEP, rtl, True),
            ("step, P one cycle late (planted)", STEP, plant(rtl), False),
        ]:
            passed = run(yosys, rtl_used, script, d)
            verdict = "proved" if passed else "counterexample"
            good = passed == expect
            ok &= good
            print(f"{name:36s} {verdict}{'' if good else '  <-- WRONG'}")
    sys.exit(0 if ok else 1)


if __name__ == "__main__":
    main()
