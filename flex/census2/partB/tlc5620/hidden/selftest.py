#!/usr/bin/env python3
"""Checks the judge (accept.py) before any firmware exists.

Usage: selftest.py [seed ...]   (default: 1 2 3 7 11)

1. The interface: tx_words gives the words printed in TASK.md's example,
   and TASK.md contains that text and the sentences the brief requires.
2. The example: the bits and the decoder lines in TASK.md's example equal
   what the judge computes.
3. Waveforms from ideal_wave.py: the ideal and the other passing variants
   must pass, every broken one must fail. Per seed, every passing variant
   is judged on every case of that seed, and every fault on one case of
   that seed chosen to suit it. Which check caught each fault is printed.
4. The RATE line on an ideal waveform equals the generator's own span.
5. The hand-in rules: good and bad run_args.txt files.
6. The real simulator: two programs that are not TLC5620 firmware (one
   loops and never writes a pin; one drives P0 low once and loops), run
   through accept.main on the kit's pe_sim. Both must fail every case,
   cleanly, with no RATE line.
7. End to end: accept.main on a stand-in simulator that prints the ideal
   waveform for the words it is given passes, with a RATE line.
Prints SELFTEST PASS or SELFTEST FAIL."""
import contextlib
import io
import os
import random
import shutil
import subprocess
import sys
import tempfile

sys.dont_write_bytecode = True
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import accept as A  # noqa: E402
import ideal_wave as I  # noqa: E402

KIT = os.path.normpath(os.path.join(HERE, "..", "..", "kits", "tlc5620"))
EXAMPLE = [(1, True, 0xA5, False), (2, False, 0x3C, True)]
problems = []


def bad(msg):
    problems.append(msg)
    print("  WRONG: " + msg)


def check_interface():
    print("1. interface")
    words = A.tx_words(EXAMPLE)
    if words != [0x03A5, 0x0C3C]:
        bad("tx_words(example) = %s" % [hex(w) for w in words])
    task = open(os.path.join(KIT, "TASK.md")).read()
    for text in ("0x03A5", "0x0C3C",
                 "The host sends only the words defined above.",
                 "All line coding, framing and timing must be done by the firmware."):
        if text not in task:
            bad("TASK.md does not contain %r" % text)
    if chr(0x2014) in task:
        bad("TASK.md contains an em-dash")
    print("  words %s" % ", ".join("0x%04X" % w for w in words))


def check_example():
    print("2. the sheet's example")
    task = open(os.path.join(KIT, "TASK.md")).read()
    bits = ["".join(map(str, A.write_bits(w))) for w in EXAMPLE]
    if bits != ["01110100101", "10000111100"]:
        bad("write_bits(example) = %s" % bits)
    for b in bits:
        if b not in task.replace(" ", "").replace("\n", ""):
            bad("TASK.md does not show the bits %s" % b)
    for line in A.decoder_wants(EXAMPLE):
        if len(line) > 1 and not line.startswith("Falling edge") and line not in task:
            bad("TASK.md does not show the decoder line %r" % line)
    out, cycles = I.build(EXAMPLE)
    if A.judge(EXAMPLE, out, cycles):
        bad("the ideal example waveform fails: %s" % A.judge(EXAMPLE, out, cycles))
    print("  bits %s" % ", ".join(bits))


def suits(fault, writes):
    _, need = I.FAULTS[fault]
    if fault in ("clk_during_load", "ldac_late", "gap_too_long") and len(writes) < 2:
        return False
    if fault == "lsb_first":
        code = writes[0][2]
        if code == int("{:08b}".format(code)[::-1], 2):
            return False  # a palindrome: reversing it changes nothing
    if need is None:
        return True
    return writes[0][3] == need


def check_waveforms(seeds):
    print("3. waveforms")
    verdicts = 0
    for seed in seeds:
        cases = A.cases_for(seed)
        rng = random.Random(seed * 1000 + 17)
        for fault, (should_pass, _) in I.FAULTS.items():
            if should_pass:
                chosen = cases
            else:
                fit = [c for c in cases if suits(fault, c[1])]
                if not fit:
                    bad("seed %d: no case suits %s" % (seed, fault))
                    continue
                chosen = [rng.choice(fit)]
            for name, writes in chosen:
                out, cycles = I.build(writes, fault, 0)
                errs = A.judge(writes, out, cycles)
                verdicts += 1
                if should_pass and errs:
                    bad("seed %d, %s, case %r: should pass, got %s" % (seed, fault, name, errs[:2]))
                elif not should_pass and not errs:
                    bad("seed %d, %s, case %r: should fail, passed" % (seed, fault, name))
                elif not should_pass:
                    kinds = sorted({e.split(":")[0] for e in errs})
                    print("  seed %d %-17s fails (%s): %s" % (seed, fault, "+".join(kinds), errs[0][:110]))
    print("  %d verdicts" % verdicts)


def check_rate(seeds):
    print("4. RATE")
    for seed in seeds:
        name, writes = A.cases_for(seed)[-1]
        out, _ = I.build(writes)
        regs = A.parse_pins(out)
        moved = [c for (c, v), (_, u) in zip(regs[1:], regs) if (v ^ u) & 0x0F]
        want = moved[-1] - moved[0]
        if A.span(out) != want:
            bad("seed %d: span %s, generator %d" % (seed, A.span(out), want))
        print("  seed %d: RATE bytes=%d cycles=%d" % (seed, len(writes), A.span(out)))


def check_args():
    print("5. hand-in rules")
    good = ["-mode 0=pp -mode 1=pp -mode 2=pp -mode 3=pp",
            "-config clkdiv=10,out_count=1 -mode 0=pp -mode 1=pp -mode 2=pp -mode 3=pp -mode 4=pp"]
    badones = ["-mode 0=pp -mode 1=pp -mode 2=pp -mode 3=pp -tx f",
               "-mode 0=pp -mode 1=pp -mode 2=pp -mode 3=pp -t f",
               "-mode 0=pp -mode 1=pp -mode 2=pp -mode 3=pp -cycles 9",
               "-mode 0=pp -mode 1=pp -mode 2=pp -mode 3=pp -inputs 0xff",
               "-mode 0=pp -mode 1=pp -mode 2=pp -mode 3=pp -stimulus f",
               "-c 1 -mode 0=pp -mode 1=pp -mode 2=pp -mode 3=pp",
               "-mode 0=pp -mode 1=pp -mode 2=pp -mode 3=pp\n-config clkdiv=2",
               "-mode 0=pp -mode 1=pp -mode 2=pp -mode",
               "-mode 0=pp -mode 1=pp -mode 2=pp",
               "-mode 0=pp -mode 1=od -mode 2=pp -mode 3=pp"]
    with tempfile.TemporaryDirectory() as d:
        for f in ("pe_sim",):
            os.symlink(os.path.join(KIT, f), os.path.join(d, f))
        with open(os.path.join(d, "tlc5620.s"), "w") as f:
            f.write("loop: jmp loop\n")
        for text, ok in [(g, True) for g in good] + [(b, False) for b in badones]:
            with open(os.path.join(d, "run_args.txt"), "w") as f:
                f.write(text + "\n")
            buf = io.StringIO()
            with contextlib.redirect_stdout(buf):
                status = A.main(["accept.py", d, "1"]) if not ok else None
            if ok:
                # A good file must get past setup: check the setup step alone.
                args = A.shlex.split(text)
                if A.args_problem(args) or A.modes_problem(A.modes_of(args)):
                    bad("good run_args %r refused" % text)
            else:
                first = buf.getvalue().splitlines()[0]
                if status == 0 or not first.startswith("setup: FAIL"):
                    bad("bad run_args %r not refused at setup: %s" % (text, first))
    print("  %d good accepted, %d bad refused" % (len(good), len(badones)))


def check_simulator():
    print("6. the real simulator")
    progs = {"never writes a pin": "loop: jmp loop\n",
             "drives P0 low once": "set pins, 0\nloop: jmp loop\n"}
    for what, src in progs.items():
        with tempfile.TemporaryDirectory() as d:
            os.symlink(os.path.join(KIT, "pe_sim"), os.path.join(d, "pe_sim"))
            with open(os.path.join(d, "tlc5620.s"), "w") as f:
                f.write(src)
            with open(os.path.join(d, "run_args.txt"), "w") as f:
                f.write("-mode 0=pp -mode 1=pp -mode 2=pp -mode 3=pp\n")
            buf = io.StringIO()
            with contextlib.redirect_stdout(buf):
                status = A.main(["accept.py", d, "1"])
            lines = buf.getvalue().splitlines()
            cases = [l for l in lines if l.startswith("case ")]
            fails = [l for l in cases if ": FAIL: " in l]
            if status == 0 or lines[-1] != "ACCEPT FAIL" or any(l.startswith("RATE") for l in lines):
                bad("program that %s: not a clean ACCEPT FAIL" % what)
            if len(fails) != len(cases) or not cases:
                bad("program that %s: %d of %d cases failed" % (what, len(fails), len(cases)))
            if any("judge:" in l or "simulator:" in l for l in cases):
                bad("program that %s: the judge or simulator fell over: %s" % (what, cases[0]))
            print("  program that %s: %d of %d cases fail; first: %s"
                  % (what, len(fails), len(cases), cases[0][:120]))


FAKE_SIM = """#!/usr/bin/env python3
# Stands in for pe_sim: prints ideal_wave's waveform for the TX words it is
# given. Not chip firmware: it proves accept.main's whole path can pass.
import sys
sys.path.insert(0, %r)
import ideal_wave as I
a = sys.argv
words = [int(l, 0) for l in open(a[a.index("-tx") + 1]) if l.strip()]
writes = [((w >> 9) & 3, bool(w & 0x100), w & 0xFF, bool(w & 0x800)) for w in words]
sys.stdout.write(I.build(writes)[0])
"""


def check_end_to_end():
    print("7. end to end, with a stand-in simulator that prints the ideal waveform")
    with tempfile.TemporaryDirectory() as d:
        sim = os.path.join(d, "pe_sim")
        with open(sim, "w") as f:
            f.write(FAKE_SIM % HERE)
        os.chmod(sim, 0o755)
        open(os.path.join(d, "tlc5620.s"), "w").close()
        with open(os.path.join(d, "run_args.txt"), "w") as f:
            f.write("-mode 0=pp -mode 1=pp -mode 2=pp -mode 3=pp\n")
        buf = io.StringIO()
        with contextlib.redirect_stdout(buf):
            status = A.main(["accept.py", d, "5"])
        lines = buf.getvalue().splitlines()
        if status != 0 or lines[-1] != "ACCEPT PASS" or not lines[-2].startswith("RATE "):
            bad("the ideal waveform through accept.main: %s" % lines[-3:])
        print("  " + "; ".join(lines[-2:]))


def main(argv):
    seeds = [int(a) for a in argv[1:]] or [1, 2, 3, 7, 11]
    check_interface()
    check_example()
    check_waveforms(seeds)
    check_rate(seeds)
    check_args()
    check_simulator()
    check_end_to_end()
    print("SELFTEST PASS" if not problems else "SELFTEST FAIL (%d wrong)" % len(problems))
    return 0 if not problems else 1


if __name__ == "__main__":
    sys.exit(main(sys.argv))
