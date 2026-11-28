#!/usr/bin/env python3
"""Checks the judge (accept.py) for the SBUS transmitter. No chip firmware is
involved.

Usage: selftest.py [seed ...]        (default: seed 1)

1. The interface. accept.tx_words must turn the task sheet's own example
   into the words printed in the sheet (../../kits/sbus/TASK.md).
2. The example. accept.frame_bytes must give the 25 bytes the sheet prints,
   accept.ideal_offsets the transitions its table lists for the first three
   bytes and the total it states, and ideal_wave (written apart) the same.
3. The waveforms. For every waveform in ideal_wave.FAULTS it builds a
   stand-in hand-in folder whose `pe_sim` is a wrapper script around
   ideal_wave.py (an ideal waveform generator, not chip firmware), runs
   accept.py on it from end to end exactly as on a real hand-in, and
   compares the verdict with the one that waveform must get. The stand-in
   reads the judge's TX words back into frames by the task sheet's rules,
   in its own code, so a judge that built the words wrongly would fail the
   ideal waveform.
4. The RATE line, against the ideal generator's own transition list.
5. The hand-in rules: a run_args.txt with a flag other than -config and
   -mode, without P0 push-pull, or with another pin made an output, is
   refused.
6. The real simulator, with two programs that are not SBUS firmware: one
   that never writes P0 (left high from reset), and one that drives P0 low
   and then does nothing. The command line and the word file must be
   accepted, and every case must fail cleanly.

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

KIT = os.path.join(HERE, "..", "..", "kits", "sbus")
EXAMPLE = ([172, 992, 1811, 1000] + [1024] * 12, [1, 0, 0, 1])
EXAMPLE_WORDS = [0x00AC, 0x03E0, 0x0713, 0x03E8] + [0x0400] * 12 + [0x0009]
EXAMPLE_WORDS_TEXT = "0x00AC, 0x03E0, 0x0713, 0x03E8, then 0x0400 twelve times, then 0x0009"
N_CASES = 14


def stand_in(parent, fault, run_args="-mode 0=pp\n", name=None):
    d = os.path.join(parent, name or fault)
    os.mkdir(d)
    sim = os.path.join(d, "pe_sim")
    with open(sim, "w") as f:
        f.write('#!/bin/sh\nexec "%s" -B "%s" --fault %s "$@"\n'
                % (sys.executable, os.path.join(HERE, "ideal_wave.py"), fault))
    os.chmod(sim, os.stat(sim).st_mode | stat.S_IXUSR)
    with open(os.path.join(d, "run_args.txt"), "w") as f:
        f.write(run_args)
    with open(os.path.join(d, "sbus.s"), "w") as f:
        f.write("; placeholder: the stand-in simulator never reads this file\n")
    return d


def real_sim_folder(parent, name, program, run_args="-mode 0=pp\n"):
    d = os.path.join(parent, name)
    os.mkdir(d)
    sim = os.path.join(d, "pe_sim")
    with open(sim, "w") as f:
        f.write('#!/bin/sh\nexec "%s" "$@"\n' % os.path.abspath(os.path.join(KIT, "pe_sim")))
    os.chmod(sim, os.stat(sim).st_mode | stat.S_IXUSR)
    with open(os.path.join(d, "run_args.txt"), "w") as f:
        f.write(run_args)
    with open(os.path.join(d, "sbus.s"), "w") as f:
        f.write(program)
    return d


def judge(d, seed, env):
    run = subprocess.run([sys.executable, "-B", os.path.join(HERE, "accept.py"), d, str(seed)],
                         capture_output=True, text=True, env=env)
    return run, run.stdout.splitlines()


def sheet_table_offsets(raw):
    """The transitions the sheet's example table lists, in order."""
    out = []
    for line in raw.splitlines():
        if line.startswith("| 0x"):
            out += [int(n) for n in re.findall(r"\b(\d+) \((?:rise|fall)\)", line.split("|")[3])]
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
    expect(accept.tx_words([EXAMPLE]) == EXAMPLE_WORDS and EXAMPLE_WORDS_TEXT in sheet,
           "interface: the sheet's example gives the words printed in the sheet (%s)" % EXAMPLE_WORDS_TEXT)
    expect(accept.tx_words([([5] * 16, [0, 1, 1, 0])])[-1] == 0x6 and len(accept.tx_words([EXAMPLE] * 3)) == 51,
           "interface: 17 words a frame, flags bit 0 ch17, bit 1 ch18, bit 2 frame lost, bit 3 failsafe")
    printed = re.search(r"\n    ((?:[0-9A-F]{2} ){24}[0-9A-F]{2})\n", raw)
    got_bytes = " ".join("%02X" % b for b in accept.frame_bytes(EXAMPLE))
    gen_bytes = " ".join("%02X" % b for b in ideal_wave.sbus_bytes(*EXAMPLE, "none"))
    expect(printed is not None and printed.group(1) == got_bytes == gen_bytes,
           "example: the sheet's 25 bytes are the judge's and the generator's (%s)" % got_bytes)
    ideal = accept.ideal_offsets(EXAMPLE)
    table = sheet_table_offsets(raw)
    expect(table == [o for o in ideal if o < 3600] and len(table) == 14,
           "example: the sheet's table for its first three bytes is the judge's ideal (%d transitions)" % len(table))
    expect("The whole frame has %d transitions" % len(ideal) in sheet,
           "example: the sheet states the frame's %d transitions" % len(ideal))
    gen = ideal_wave.toggles([EXAMPLE])[1:]
    expect([c - gen[0] for c in gen] == ideal,
           "example: the generator's transitions for the example are the judge's ideal")
    expect(all(len(accept.logical_bits(fr)) == 300 for _, frs in accept.cases_for(1) for fr in frs)
           and len(accept.cases_for(1)) == N_CASES,
           "frame: 300 bits, 25 bytes of 12, in every case; %d cases" % N_CASES)

    with tempfile.TemporaryDirectory(prefix="selftest_", dir=HERE) as parent:
        env = dict(os.environ, TMPDIR=parent)
        print()
        print("%-12s %-4s %-8s %-6s %-7s %-8s %-7s %s"
              % ("waveform", "seed", "expected", "judge", "cases", "waveform", "decoder", ""))
        print("%-12s %-4s %-8s %-6s %-7s %-8s %-7s %s"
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
                              and passed == (not failed) and len(cases) == N_CASES
                              and len(rates) == (1 if len(failed) < len(cases) else 0)
                              and (not rates or lines[-2] == rates[0])
                              and not any("judge:" in l for l in cases))
                ok = consistent and passed == should_pass
                wrong += not ok
                print("%-12s %-4d %-8s %-6s %-7s %-8s %-7s %s%s"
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
                    want = "RATE bytes=%d cycles=%d" % (23 * len(last_case), t[-1] - t[0])
                    print()
                    expect(rates == [want], "seed %d: %s, as the generator's transitions give"
                           % (seed, rates[0] if rates else "no RATE line"))
                    print()
        print()
        for n, (text, good) in enumerate([("-mode 0=pp -config clkdiv=10\n", True),
                                          ("-mo 0=pp\n", True),
                                          ("-mode 0=pp -mode 3=in\n", True),
                                          ("-mode 0=pp -tx other.txt\n", False),
                                          ("-mode 0=pp -t other.txt\n", False),
                                          ("-mode 0=pp -cycles 5\n", False),
                                          ("-mode 0=pp -inputs 0xff\n", False),
                                          ("-mode 0=pp -stimulus s.txt\n", False),
                                          ("-mode 0=pp -c clkdiv=1\n", False),
                                          ("-mode 0=pp\n-config clkdiv=1\n", False),
                                          ("-mode\n", False),
                                          ("-config clkdiv=10\n", False),
                                          ("-mode 0=od\n", False),
                                          ("-mode 0=pp -mode 1=pp\n", False),
                                          ("-mode 0=pp -mode 7=od\n", False),
                                          ("-mode 0=push\n", False)]):
            d = stand_in(parent, "none", run_args=text, name="args%d" % n)
            run, lines = judge(d, seeds[0], env)
            got = run.returncode == 0 and lines[-1] == "ACCEPT PASS"
            refused = run.returncode == 1 and lines[-1] == "ACCEPT FAIL" and lines[0].startswith("setup: FAIL")
            expect(got if good else refused,
                   "run_args.txt %r: %s" % (text, "accepted" if good else lines[0][:90]))
        # The real simulator, with programs that are not SBUS firmware.
        for name, program, said in [
                ("real_idle_high",
                 "; Not SBUS firmware: one instruction that loops on itself and drives no pin.\n"
                 "idle:   jmp idle\n",
                 "FAIL: waveform: P0 is not driven low by cycle 100"),
                ("real_low_only",
                 "; Not SBUS firmware: drives P0 low once, then loops on itself.\n"
                 "        set pins, 0\n"
                 "idle:   jmp idle\n",
                 "FAIL: waveform: 0 separate bursts")]:
            d = real_sim_folder(parent, name, program)
            run, lines = judge(d, seeds[0], env)
            cases = [l for l in lines if l.startswith("case ")]
            expect(run.returncode == 1 and lines[-1] == "ACCEPT FAIL" and len(cases) == N_CASES
                   and all(said in l for l in cases)
                   and not any(l.startswith("RATE") for l in lines) and not run.stderr.strip(),
                   "real pe_sim, %s: every case fails cleanly, no RATE line (%s)"
                   % (name, cases[0][:110] if cases else run.stdout[:100] + run.stderr[:100]))
    print("SELFTEST PASS" if not wrong else "SELFTEST FAIL: %d wrong" % wrong)
    return 1 if wrong else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
