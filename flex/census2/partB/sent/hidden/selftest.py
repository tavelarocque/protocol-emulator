#!/usr/bin/env python3
"""Checks the judge (accept.py) for the SENT transmitter. No chip firmware
is involved.

Usage: selftest.py [seed ...]        (default: seed 1)

1. The interface. accept.tx_words must turn the task sheet's own example
   into the words printed in the sheet (../../kits/sent/TASK.md).
2. The CRC. accept.crc4 (a shift register) must equal the decoder's own
   crc4 (SAE J2716's table walk, in the decoder folder) and ideal_wave's
   table built from polynomial division, on the decoder's own test vectors,
   the sheet's check values and 100,000 random frames.
3. The example. The falls in the sheet's table must be the judge's ideal
   places for that frame, and the generator's.
4. The waveforms. For every waveform in ideal_wave.FAULTS it builds a
   stand-in hand-in folder whose `pe_sim` is a wrapper script around
   ideal_wave.py (an ideal waveform generator, not chip firmware), runs
   accept.py on it from end to end exactly as on a real hand-in, and
   compares the verdict with the one that waveform must get.
5. The RATE line, against the generator's own edge list.
6. The hand-in rules: run_args.txt with a flag other than -config and
   -mode, or without P0 push-pull, is refused.
7. The real simulator, with two programs that are not SENT firmware: one
   that never writes P0, and one that drives P0 low and then does nothing.
   The command line and the word file must be accepted, and every case
   must fail cleanly.

The stand-in folders are made inside this folder and removed afterwards.
Exit status 0 only if everything is as expected."""
import importlib.util
import os
import random
import re
import stat
import subprocess
import sys
import tempfile
from concurrent.futures import ThreadPoolExecutor

sys.dont_write_bytecode = True
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import accept  # noqa: E402
import ideal_wave  # noqa: E402

KIT = os.path.join(HERE, "..", "..", "kits", "sent")
EXAMPLE = (0x6, [0x1, 0x2, 0x3, 0xA, 0xB, 0xC])
SHEET_WORDS = ([EXAMPLE, (0x9, [0x4, 0x0, 0xD, 0x2, 0x7, 0xF])],
               [0x6123, 0x0ABC, 0x940D, 0x027F], "0x6123, 0x0ABC, 0x940D, 0x027F")
N_CASES = 16
JOBS = int(os.environ.get("SELFTEST_JOBS", "8"))  # judges run at once


def decoder_crc4():
    path = os.path.join(accept.DECODERS, "sae_j2716_sent", "crc4.py")
    spec = importlib.util.spec_from_file_location("sent_crc4", path)
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod.crc4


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
    with open(os.path.join(d, "sent.s"), "w") as f:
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
    with open(os.path.join(d, "sent.s"), "w") as f:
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
        raw = f.read()
    sheet = " ".join(raw.split())
    frames, words, text = SHEET_WORDS
    expect(accept.tx_words(frames) == words and text in sheet
           and "the two words 0x6123, 0x0ABC" in sheet,
           "interface: the task sheet's example gives the words printed in the sheet (%s)" % text)
    expect(ideal_wave.frames_of(accept.tx_words(frames)) == frames,
           "interface: the generator reads the judge's words back into the same frames")

    dec = decoder_crc4()
    vectors = [([5, 3, 14, 5, 3, 14], 15), ([7, 4, 8, 7, 4, 8], 3), ([4, 10, 12, 4, 10, 12], 10),
               ([7, 8, 15, 7, 8, 15], 5), ([9, 1, 13, 9, 1, 13], 6), ([0] * 6, 5), (EXAMPLE[1], 8)]
    expect(all(accept.crc4(d) == c == dec(d) == ideal_wave.crc(0, d) for d, c in vectors)
           and "C = 5" in sheet and "C = 15" in sheet and "gives C = 8" in sheet,
           "CRC: the decoder's test vectors and the sheet's check values (5, 15, 8)")
    rng = random.Random(2716)
    bad = 0
    for _ in range(100_000):
        d = [rng.randrange(16) for _ in range(6)]
        bad += not (accept.crc4(d) == dec(d) == ideal_wave.crc(rng.randrange(16), d))
    expect(bad == 0, "CRC: judge, decoder and generator agree on 100000 random frames (%d differ)" % bad)
    legacy = sum(accept.crc4(d) != dec(d, legacy=True) for d, _ in vectors)
    expect(legacy >= 6, "CRC: the judge's CRC is not the legacy one (%d of 7 vectors differ)" % legacy)

    rows = [l for l in raw.splitlines() if re.match(r"\| (calibration|status|D\d|CRC|pause) ", l)]
    table = [int(l.split("|")[4]) for l in rows]
    ticks = accept.nibble_ticks(*EXAMPLE)
    ideal = [30 * sum(ticks[:i]) for i in range(10)]
    gen = [c for c, v in ideal_wave.edges([EXAMPLE]) if v == 0]
    expect(table == ideal and [c - gen[0] for c in gen] == ideal
           and [int(l.split("|")[3]) for l in rows[:9]] == ticks,
           "example: the sheet's table is the judge's ideal and the generator's (falls %s)" % table)

    with tempfile.TemporaryDirectory(prefix="selftest_", dir=HERE) as parent:
        env = dict(os.environ, TMPDIR=parent)
        print()
        print("%-11s %-4s %-8s %-6s %-7s %-8s %-7s %s"
              % ("waveform", "seed", "expected", "judge", "cases", "waveform", "decoder", ""))
        print("%-11s %-4s %-8s %-6s %-7s %-8s %-7s %s"
              % ("", "", "", "", "failed", "check", "check", "what it is"))
        folders = {fault: stand_in(parent, fault) for fault in ideal_wave.FAULTS}
        jobs = [(fault, seed) for fault in ideal_wave.FAULTS for seed in seeds]
        with ThreadPoolExecutor(max_workers=JOBS) as pool:
            results = dict(zip(jobs, pool.map(lambda j: judge(folders[j[0]], j[1], env), jobs)))
        for fault, (should_pass, what) in ideal_wave.FAULTS.items():
            for seed in seeds:
                run, lines = results[(fault, seed)]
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
                if fault == "none":
                    last_case = accept.cases_for(seed)[-1][1]
                    e = ideal_wave.edges(last_case)
                    want = "RATE bytes=%d cycles=%d" % (7 * len(last_case) // 2, e[-1][0] - e[0][0])
                    print()
                    expect(rates == [want], "seed %d: %s, as the generator's edges give"
                           % (seed, rates[0] if rates else "no RATE line"))
                    print()
        print()
        for n, (text, good) in enumerate([("-mode 0=pp -config clkdiv=15\n", True),
                                          ("-mo 0=pp -mode 1=od\n", True),
                                          ("-mode 0=od\n", False),
                                          ("-config clkdiv=15\n", False),
                                          ("-mode 0=pp -mode 0=od\n", False),
                                          ("-mode 0=pp -tx other.txt\n", False),
                                          ("-mode 0=pp -t other.txt\n", False),
                                          ("-mode 0=pp -cycles 5\n", False),
                                          ("-mode 0=pp -inputs 0xff\n", False),
                                          ("-mode 0=pp -stimulus s.txt\n", False),
                                          ("-mode 0=pp -c clkdiv=1\n", False),
                                          ("-mode 0=pp\n-config clkdiv=1\n", False),
                                          ("-mode\n", False)]):
            d = stand_in(parent, "none", run_args=text, name="args%d" % n)
            run, lines = judge(d, seeds[0], env)
            got = run.returncode == 0 and lines[-1] == "ACCEPT PASS"
            refused = run.returncode == 1 and lines[-1] == "ACCEPT FAIL" and lines[0].startswith("setup: FAIL")
            expect(got if good else refused,
                   "run_args.txt %r: %s" % (text, "accepted" if good else lines[0][:100]))
        for name, program, said in [
                ("real_idle_high",
                 "; Not SENT firmware: one instruction that loops on itself and drives no pin.\n"
                 "idle:   jmp idle\n",
                 "FAIL: waveform: P0 never falls"),
                ("real_low_only",
                 "; Not SENT firmware: drives P0 low once, then loops on itself.\n"
                 "        set pins, 0\n"
                 "idle:   jmp idle\n",
                 "FAIL: waveform: P0 is low at the end of the run")]:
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
