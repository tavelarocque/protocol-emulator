#!/usr/bin/env python3
"""Checks the judge (accept.py) for the digital caliper. No chip firmware is
involved.

Usage: selftest.py [seed ...]        (default: seed 1)

1. The interface. accept.tx_words must turn the task sheet's own example
   into the words printed in the sheet (../../kits/caliper/TASK.md), and
   the example packet's bits and decoder text must be the sheet's.
2. The waveforms. For every waveform in ideal_wave.FAULTS it builds a
   stand-in hand-in folder whose `pe_sim` is a wrapper script around
   ideal_wave.py (an ideal waveform generator, not chip firmware), runs
   accept.py on it from end to end exactly as on a real hand-in, and
   compares the verdict with the one that waveform must get. The stand-in
   reads the judge's TX words back into readings by the task sheet's rules,
   in its own code, so a judge that built the words wrongly would fail the
   ideal waveform.
3. The RATE line, against the ideal generator's own edge list.
4. The hand-in rules: a run_args.txt with a flag other than -config and
   -mode, or without P0 and P1 push-pull, is refused.
5. The real simulator, with two programs that are not caliper firmware:
   one that loops and never writes a pin, and one that drives P0 low once
   and loops. The command line and the word file must be accepted, and
   every case must fail cleanly.

The stand-in folders are made inside this folder and removed afterwards.
Exit status 0 only if everything is as expected."""
import concurrent.futures
import os
import stat
import subprocess
import sys
import tempfile

sys.dont_write_bytecode = True
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import accept  # noqa: E402
import ideal_wave  # noqa: E402

KIT = os.path.join(HERE, "..", "..", "kits", "caliper")
GOOD_ARGS = "-mode 0=pp -mode 1=pp\n"
N_CASES = 14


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
    with open(os.path.join(d, "caliper.s"), "w") as f:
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
    with open(os.path.join(d, "caliper.s"), "w") as f:
        f.write(program)
    return d


def judge(d, seed, env):
    run = subprocess.run([sys.executable, "-B", os.path.join(HERE, "accept.py"), d, str(seed)],
                         capture_output=True, text=True, env=env)
    return run, run.stdout.splitlines()


def main(argv):
    seeds = [int(s) for s in argv] or [1]
    wrong = 0

    def expect(ok, what):
        nonlocal wrong
        wrong += not ok
        print("%-5s %s" % ("ok" if ok else "WRONG", what))

    with open(os.path.join(KIT, "TASK.md")) as f:
        sheet = " ".join(f.read().split())
    ex = [(2540, 1, 0), (2469, 0, 1)]
    expect(accept.tx_words(ex) == [0x09EC, 0x0001, 0x09A5, 0x0002]
           and "0x09EC, 0x0001, 0x09A5, 0x0002" in sheet,
           "interface: the task sheet's example gives the words printed in the sheet")
    expect(accept.tx_words([(65535, 1, 1), (0, 0, 0)]) == [0xFFFF, 3, 0, 0],
           "interface: magnitude word then flags word, bit 0 negative, bit 1 inches")
    bits = "".join(map(str, accept.packet_bits(ex[0])))
    expect(bits == "001101111001" + "0000" + "0000" + "1000"
           and "001101111001 0000 0000 1 0 0 0" in sheet,
           "example: the packet for -25.40 mm is the sheet's bits (%s)" % bits)
    expect(accept.decoder_text(ex[0]) == "-25.4mm" and "`-25.4mm`" in sheet
           and accept.decoder_text(ex[1]) == "1.2345in",
           "example: the decoder texts are -25.4mm and 1.2345in")
    word = ideal_wave.packed(ex[0], "none")
    expect([(word >> k) & 1 for k in range(24)] == accept.packet_bits(ex[0]),
           "example: the generator's packed word gives the judge's bits")
    expect(accept.run_cycles([1]) == 1_100_000 and accept.run_cycles([1] * 6) == 6_150_000
           and "1,100,000 + 1,010,000 x (n - 1)" in sheet,
           "interface: -cycles as the sheet gives it")

    with tempfile.TemporaryDirectory(prefix="selftest_", dir=HERE) as parent:
        env = dict(os.environ, TMPDIR=parent)
        print()
        print("%-11s %-4s %-8s %-6s %-7s %-8s %-7s %s"
              % ("waveform", "seed", "expected", "judge", "cases", "waveform", "decoder", ""))
        print("%-11s %-4s %-8s %-6s %-7s %-8s %-7s %s"
              % ("", "", "", "", "failed", "check", "check", "what it is"))
        jobs = []
        for fault in ideal_wave.FAULTS:
            d = stand_in(parent, fault)
            for seed in seeds:
                jobs.append((fault, seed, d))
        with concurrent.futures.ThreadPoolExecutor(max_workers=3) as pool:
            results = list(pool.map(lambda j: judge(j[2], j[1], env), jobs))
        for (fault, seed, _), (run, lines) in zip(jobs, results):
            should_pass, what = ideal_wave.FAULTS[fault]
            last = lines[-1] if lines else ""
            cases = [l for l in lines if l.startswith("case ")]
            failed = [l for l in cases if ": FAIL" in l]
            rates = [l for l in lines if l.startswith("RATE ")]
            passed = run.returncode == 0
            consistent = (last == ("ACCEPT PASS" if passed else "ACCEPT FAIL")
                          and passed == (not failed) and len(cases) == N_CASES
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
        print()
        for seed in seeds:
            _, lines = results[[j[0:2] for j in jobs].index(("none", seed))]
            rates = [l for l in lines if l.startswith("RATE ")]
            last_case = accept.cases_for(seed)[-1][1]
            ev = sorted(c for c, _, _ in ideal_wave.waveform(last_case, "none") if c > 0)
            want = "RATE bytes=%d cycles=%d" % (3 * len(last_case), ev[-1] - ev[0])
            expect(rates == [want], "seed %d: %s, as the generator's edges give"
                   % (seed, rates[0] if rates else "no RATE line"))
        print()
        for n, (text, good) in enumerate([("-mode 0=pp -mode 1=pp -config clkdiv=25\n", True),
                                          ("-mo 0=pp -mo 1=pp\n", True),
                                          ("-mode 0=pp\n", False),
                                          ("-mode 0=pp -mode 1=od\n", False),
                                          ("-mode 0=pp -mode 1=pp -tx other.txt\n", False),
                                          ("-mode 0=pp -mode 1=pp -t other.txt\n", False),
                                          ("-mode 0=pp -mode 1=pp -cycles 5\n", False),
                                          ("-mode 0=pp -mode 1=pp -inputs ff\n", False),
                                          ("-mode 0=pp -mode 1=pp -stimulus s.txt\n", False),
                                          ("-mode 0=pp -mode 1=pp -c clkdiv=1\n", False),
                                          ("-mode 0=pp -mode 1=pp\n-config clkdiv=1\n", False),
                                          ("-mode\n", False)]):
            d = stand_in(parent, "none", run_args=text, name="args%d" % n)
            if good:
                run, lines = judge(d, seeds[0], env)
                got = run.returncode == 0 and lines[-1] == "ACCEPT PASS"
                expect(got, "run_args.txt %r: accepted" % text)
            else:
                run, lines = judge(d, seeds[0], env)
                refused = (run.returncode == 1 and lines[-1] == "ACCEPT FAIL"
                           and lines[0].startswith("setup: FAIL"))
                expect(refused, "run_args.txt %r: %s" % (text, lines[0][:100]))
        # The real simulator, with programs that are not caliper firmware.
        for name, program, said in [
                ("real_idle",
                 "; Not caliper firmware: one instruction that loops on itself and drives no pin.\n"
                 "idle:   jmp idle\n",
                 "FAIL: waveform: CLK has 0 pulses"),
                ("real_low_only",
                 "; Not caliper firmware: drives the set pin (P0) low once, then loops on itself.\n"
                 "        set pins, 0\n"
                 "idle:   jmp idle\n",
                 "FAIL: waveform: CLK is low at the end of the run")]:
            d = real_sim_folder(parent, name, program)
            run, lines = judge(d, seeds[0], env)
            cases = [l for l in lines if l.startswith("case ")]
            expect(run.returncode == 1 and lines[-1] == "ACCEPT FAIL" and len(cases) == N_CASES
                   and all(said in l for l in cases)
                   and not any(l.startswith("RATE") for l in lines) and not run.stderr.strip(),
                   "real pe_sim, %s: every case fails cleanly, no RATE line (%s)"
                   % (name, cases[0][:120] if cases else run.stdout[:100] + run.stderr[:100]))
    print("SELFTEST PASS" if not wrong else "SELFTEST FAIL: %d wrong" % wrong)
    return 1 if wrong else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
