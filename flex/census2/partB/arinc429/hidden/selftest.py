#!/usr/bin/env python3
"""Checks the judge (accept.py) for the ARINC 429 transmitter. No chip
firmware is involved.

Usage: selftest.py [seed ...]        (default: seed 1)

1. The interface. accept.tx_words must turn the task sheet's two examples
   into the words printed in the sheet (../../kits/arinc429/TASK.md).
2. The example. accept.word_bits for the sheet's word must be the bits the
   sheet's table lists, and the generator's packed word must give the same.
3. The waveforms. For every waveform in ideal_wave.FAULTS it builds a
   stand-in hand-in folder whose `pe_sim` is a wrapper script around
   ideal_wave.py (an ideal waveform generator, not chip firmware), runs
   accept.py on it from end to end exactly as on a real hand-in, and
   compares the verdict with the one that waveform must get. The stand-in
   reads the judge's TX words back into ARINC 429 words by the task sheet's
   rules, in its own code, so a judge that built the words wrongly would
   fail the ideal waveform.
4. The RATE line, against the ideal generator's own changes.
5. The hand-in rules: a run_args.txt with a flag other than -config and
   -mode, or without P0 and P1 push-pull, or with another pin made an
   output, is refused.
6. The real simulator, with two programs that are not ARINC 429 firmware:
   one that never writes a pin (both left high from reset), and one that
   drives both pins low once and then does nothing. The command line and
   the word file must be accepted, and every case must fail cleanly.

The stand-in folders are made inside this folder and removed afterwards.
Exit status 0 only if everything is as expected."""
import os
import re
import stat
import subprocess
import sys
import tempfile

sys.dont_write_bytecode = True
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import accept  # noqa: E402
import ideal_wave  # noqa: E402

KIT = os.path.join(HERE, "..", "..", "kits", "arinc429")
EXAMPLE = (0o203, 2, 0x5A3C1, 1)
GOOD_ARGS = "-mode 0=pp -mode 1=pp\n"


def n_cases(seed):
    return len(accept.cases_for(seed))


def stand_in(parent, fault, run_args=GOOD_ARGS, name=None):
    d = os.path.join(parent, name or fault)
    os.mkdir(d)
    sim = os.path.join(d, "pe_sim")
    with open(sim, "w") as f:
        f.write('#!/bin/sh\nexec "%s" -B "%s" --fault %s "$@"\n'
                % (sys.executable, os.path.join(HERE, "ideal_wave.py"), fault))
    os.chmod(sim, os.stat(sim).st_mode | stat.S_IXUSR)
    with open(os.path.join(d, "run_args.txt"), "w") as f:
        f.write(run_args)
    with open(os.path.join(d, "arinc429.s"), "w") as f:
        f.write("; placeholder: the stand-in simulator never reads this file\n")
    return d


def real_sim_folder(parent, name, program, run_args=GOOD_ARGS):
    d = os.path.join(parent, name)
    os.mkdir(d)
    sim = os.path.join(d, "pe_sim")
    with open(sim, "w") as f:
        f.write('#!/bin/sh\nexec "%s" "$@"\n' % os.path.abspath(os.path.join(KIT, "pe_sim")))
    os.chmod(sim, os.stat(sim).st_mode | stat.S_IXUSR)
    with open(os.path.join(d, "run_args.txt"), "w") as f:
        f.write(run_args)
    with open(os.path.join(d, "arinc429.s"), "w") as f:
        f.write(program)
    return d


def judge(d, seed, env):
    run = subprocess.run([sys.executable, "-B", os.path.join(HERE, "accept.py"), d, str(seed)],
                         capture_output=True, text=True, env=env)
    return run, run.stdout.splitlines()


def sheet_example_bits(sheet):
    """The bits the sheet's example table lists, in order."""
    out = []
    for line in sheet.splitlines():
        cells = [c.strip() for c in line.split("|")]
        if len(cells) == 6 and re.match(r"\d+( to \d+)?$", cells[1]) and re.match(r"[01]( [01])*$", cells[4]):
            out += [int(b) for b in cells[4].split()]
    return out


def main(argv):
    seeds = [int(s) for s in argv] or [1]
    wrong = 0

    def expect(ok, what):
        nonlocal wrong
        wrong += not ok
        print("%-5s %s" % ("ok" if ok else "WRONG", what))

    with open(os.path.join(KIT, "TASK.md")) as f:
        raw = f.read()
    sheet = " ".join(raw.split())
    expect(accept.tx_words([EXAMPLE]) == [0x0683, 0x368F] and "the two words 0x0683, 0x368F" in sheet,
           "interface: the sheet's example word gives the TX words printed in the sheet (0x0683, 0x368F)")
    expect(accept.tx_words([(0o001, 0, 0, 0)]) == [0x0001, 0x0000] and "the two words 0x0001, 0x0000" in sheet,
           "interface: label 001 with all else 0 gives 0x0001, 0x0000, as the sheet says")
    expect(ideal_wave.words_of(accept.tx_words([EXAMPLE, (5, 1, 0x7FFFF, 2)])) == [list(EXAMPLE), [5, 1, 0x7FFFF, 2]],
           "interface: the generator reads the judge's words back to the same fields")
    table = sheet_example_bits(raw)
    bits = accept.word_bits(EXAMPLE)
    packed = ideal_wave.packed(*EXAMPLE)
    expect(table == bits and len(bits) == 32 and sum(bits) % 2 == 1
           and [(packed >> k) & 1 for k in range(32)] == bits,
           "example: the sheet's table, the judge's bits and the generator's packed word agree (%s)"
           % "".join(map(str, bits)))

    with tempfile.TemporaryDirectory(prefix="selftest_", dir=HERE) as parent:
        env = dict(os.environ, TMPDIR=parent)
        print()
        print("%-11s %-4s %-8s %-6s %-7s %-8s %-7s %s"
              % ("waveform", "seed", "expected", "judge", "cases", "waveform", "decoder", ""))
        print("%-11s %-4s %-8s %-6s %-7s %-8s %-7s %s"
              % ("", "", "", "", "failed", "check", "check", "what it is"))
        for fault, (should_pass, what) in ideal_wave.FAULTS.items():
            d = stand_in(parent, fault)
            for seed in seeds:
                run, lines = judge(d, seed, env)
                last = lines[-1] if lines else ""
                cases = [l for l in lines if l.startswith("case ")]
                failed = [l for l in cases if ": FAIL" in l]
                rates = [l for l in lines if l.startswith("RATE ")]
                passed = run.returncode == 0
                consistent = (last == ("ACCEPT PASS" if passed else "ACCEPT FAIL")
                              and passed == (not failed) and len(cases) == n_cases(seed)
                              and len(rates) == (1 if len(failed) < len(cases) else 0)
                              and (not rates or lines[-2] == rates[0]))
                ok = consistent and passed == should_pass
                wrong += not ok
                print("%-11s %-4d %-8s %-6s %-7s %-8s %-7s %s%s"
                      % (fault, seed, "pass" if should_pass else "fail",
                         "pass" if passed else "fail",
                         "%d/%d" % (len(failed), len(cases)),
                         "objects" if any("waveform:" in l for l in failed) else "-",
                         "objects" if any("decoder:" in l for l in failed) else "-",
                         what, "" if ok else "   <-- WRONG VERDICT"))
                if not ok:
                    sys.stdout.write(run.stdout + run.stderr)
                if fault == "none":
                    last_case = accept.cases_for(seed)[-1][1]
                    t = ideal_wave.toggles(last_case)
                    want = "RATE bytes=%d cycles=%d" % (4 * len(last_case), t[-1][0] - t[1][0])
                    print()
                    expect(rates == [want], "seed %d: %s, as the generator's changes give"
                           % (seed, rates[0] if rates else "no RATE line"))
                    print()
        print()
        for n, (text, good) in enumerate([
                ("-mode 0=pp -mode 1=pp -config clkdiv=10\n", True),
                ("-mo 1=pp -m 0=pp -co clkdiv=10,set_count=2\n", True),
                ("-mode 0=pp -mode 1=pp -mode 2=in\n", True),
                ("-mode 0=pp -mode 1=pp -tx other.txt\n", False),
                ("-mode 0=pp -mode 1=pp -t other.txt\n", False),
                ("-mode 0=pp -mode 1=pp -cycles 5\n", False),
                ("-mode 0=pp -mode 1=pp -inputs 0xff\n", False),
                ("-mode 0=pp -mode 1=pp -stimulus s.txt\n", False),
                ("-mode 0=pp\n", False),
                ("-mode 0=pp -mode 1=od\n", False),
                ("-mode 0=pp -mode 1=pp -mode 2=pp\n", False),
                ("-mode 0=pp -mode 1=pp -mode 7=od\n", False),
                ("-mode 0=pp\n-mode 1=pp\n", False),
                ("-mode 0=pp -mode\n", False)]):
            d = stand_in(parent, "none", run_args=text, name="args%d" % n)
            run, lines = judge(d, seeds[0], env)
            got = run.returncode == 0 and lines[-1] == "ACCEPT PASS"
            refused = run.returncode == 1 and lines[-1] == "ACCEPT FAIL" and lines[0].startswith("setup: FAIL")
            expect(got if good else refused,
                   "run_args.txt %r: %s" % (text, "accepted" if good else lines[0][:100]))
        # The real simulator, with programs that are not ARINC 429 firmware.
        for name, program, args, said in [
                ("real_idle_high",
                 "; Not ARINC 429 firmware: one instruction that loops on itself and drives no pin.\n"
                 "idle:   jmp idle\n",
                 GOOD_ARGS,
                 "FAIL: waveform: P0 and P1 are not both low by cycle 100"),
                ("real_low_only",
                 "; Not ARINC 429 firmware: drives P0 and P1 low once, then loops on itself.\n"
                 "        set pins, 0\n"
                 "idle:   jmp idle\n",
                 "-mode 0=pp -mode 1=pp -config set_count=2\n",
                 "FAIL: waveform: 0 separate words")]:
            d = real_sim_folder(parent, name, program, args)
            run, lines = judge(d, seeds[0], env)
            cases = [l for l in lines if l.startswith("case ")]
            expect(run.returncode == 1 and lines[-1] == "ACCEPT FAIL" and len(cases) == n_cases(seeds[0])
                   and all(said in l for l in cases)
                   and not any(l.startswith("RATE") for l in lines) and not run.stderr.strip(),
                   "real pe_sim, %s: every case fails cleanly, no RATE line (%s)"
                   % (name, cases[0][:120] if cases else run.stdout[:100] + run.stderr[:100]))
    print("SELFTEST PASS" if not wrong else "SELFTEST FAIL: %d wrong" % wrong)
    return 1 if wrong else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
