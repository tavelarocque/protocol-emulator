#!/usr/bin/env python3
"""Checks the judge (accept.py) for the DShot600 transmitter. No chip
firmware is involved.

Usage: selftest.py [seed ...]        (default: seed 1)

1. The interface. accept.tx_words must turn the task sheet's examples into
   the words printed in the sheet (../../kits/dshot/TASK.md).
2. The examples. The checksums and bits the sheet prints must be the judge's
   and the generator's (which computes them differently), and the sheet's
   table of 32 edges for value 1500 must be the judge's ideal and the
   generator's.
3. The decoder alone, on the generator's ideal capture, gives exactly
   accept.decoder_wants (so the judge's expectation of the decoder is
   measured, not assumed), for every value 0 to 2047 with both telemetry
   bits, in runs of 8 frames.
4. The waveforms. For every waveform in ideal_wave.FAULTS it builds a
   stand-in hand-in folder whose `pe_sim` is a wrapper script around
   ideal_wave.py (an ideal waveform generator, not chip firmware), runs
   accept.py on it from end to end exactly as on a real hand-in, and
   compares the verdict with the one that waveform must get.
5. The RATE line, against the ideal generator's own transition list.
6. The hand-in rules: a run_args.txt with a flag other than -config and
   -mode, or without -mode 0=pp, is refused.
7. The real simulator, with two programs that are not DShot firmware: one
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

KIT = os.path.join(HERE, "..", "..", "kits", "dshot")
SHEET_EXAMPLE = ([(1500, 0), (10, 1)], [0x05DC, 0x800A], "0x05DC, 0x800A")
N_CASES = 15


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
    with open(os.path.join(d, "dshot.s"), "w") as f:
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
    with open(os.path.join(d, "dshot.s"), "w") as f:
        f.write(program)
    return d


def judge(d, seed, env):
    run = subprocess.run([sys.executable, "-B", os.path.join(HERE, "accept.py"), d, str(seed)],
                         capture_output=True, text=True, env=env)
    return run, run.stdout.splitlines()


def sheet_table(raw):
    """The sheet's example table: (sent bits, rises, falls)."""
    rows = {}
    for line in raw.splitlines():
        cells = [c.strip() for c in line.strip().strip("|").split("|")]
        if cells and cells[0] in ("Sent", "Rise", "Fall"):
            rows[cells[0]] = [int(c) for c in cells[1:]]
    return rows.get("Sent"), rows.get("Rise"), rows.get("Fall")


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
    frames, words, text = SHEET_EXAMPLE
    expect(accept.tx_words(frames) == words and text in sheet,
           "interface: the task sheet's examples give the words printed in the sheet (%s)" % text)
    expect(ideal_wave.frames_of(words) == frames,
           "interface: the generator reads those words back as the sheet's frames")
    expect(accept.tx_words([(2047, 1), (0, 0)]) == [0x87FF, 0],
           "interface: bit 15 is the telemetry bit, bits 14..11 stay 0")
    expect(all(accept.checksum(v, t) == ideal_wave.crc4(v, t) for v in range(2048) for t in (0, 1)),
           "checksum: the judge's and the generator's agree on all 4096 inputs")
    expect(accept.checksum(1500, 0) == 8 and accept.checksum(10, 1) == 4
           and "".join(map(str, accept.frame_bits(1500, 0))) == "1011101110001000"
           and "".join(map(str, accept.frame_bits(10, 1))) == "0000000101010100"
           and "10111011100 0 1000" in sheet and "00000001010 1 0100" in sheet,
           "examples: the sheet's checksums (8 and 4) and bit strings are the judge's")
    sent, rises, falls = sheet_table(raw)
    ideal = accept.ideal_offsets(accept.frame_bits(1500, 0))
    expect(sent == accept.frame_bits(1500, 0) and rises == ideal[0::2] and falls == ideal[1::2]
           and len(ideal) == 32 and "32 transitions" in sheet,
           "example: the sheet's table for value 1500 is the judge's ideal (%d edges)" % len(ideal))
    gen = ideal_wave.toggles([(1500, 0)])[1:]
    expect([c - gen[0] for c in gen] == ideal,
           "example: the generator's edges for value 1500 are the judge's ideal")
    expect(accept.run_cycles([(0, 0)] * 3) == 4800 + 3 * 6080,
           "cycles: N is 4800 plus 6080 a frame, as the sheet says")

    # 3. The decoder on every value, from the generator's ideal waveform.
    bad = 0
    allframes = [(v, t) for v in range(2048) for t in (0, 1)]
    for i in range(0, len(allframes), 8):
        chunk = allframes[i:i + 8]
        cycles = accept.run_cycles(chunk)
        changes = accept.p0_changes(ideal_wave.pins_text(chunk, cycles))
        got = accept.sigrok_annotations(changes, cycles)
        want = [a for v, t in chunk for a in accept.decoder_wants(v, t)]
        bad += got != want
        if got != want and bad == 1:
            print("      first disagreement at frames %r: %r" % (chunk, got[:40]))
    expect(bad == 0, "decoder: all 4096 frames, ideal, decode to exactly accept.decoder_wants "
           "(%d of 512 runs differ)" % bad)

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
                              and passed == (not failed) and len(cases) == N_CASES
                              and len(rates) == (1 if len(failed) < len(cases) else 0)
                              and (not rates or lines[-2] == rates[0])
                              and not any("judge:" in l for l in cases))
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
                    want = "RATE bytes=%d cycles=%d" % (len(last_case) * 12 // 8, t[-1] - t[0])
                    print()
                    expect(rates == [want], "seed %d: %s, as the generator's transitions give"
                           % (seed, rates[0] if rates else "no RATE line"))
                    print()
        print()
        for n, (text, good) in enumerate([("-mode 0=pp -config clkdiv=8\n", True),
                                          ("-mo 0=pp\n", True),
                                          ("-mode 0=pp -tx other.txt\n", False),
                                          ("-mode 0=pp -t other.txt\n", False),
                                          ("-mode 0=pp -cycles 5\n", False),
                                          ("-mode 0=pp -inputs ff\n", False),
                                          ("-mode 0=pp -stimulus s.txt\n", False),
                                          ("-mode 0=pp -c clkdiv=1\n", False),
                                          ("-mode 0=pp\n-config clkdiv=1\n", False),
                                          ("-mode\n", False),
                                          ("-config clkdiv=8\n", False),
                                          ("-mode 0=od\n", False),
                                          ("-mode 1=pp\n", False)]):
            d = stand_in(parent, "none", run_args=text, name="args%d" % n)
            run, lines = judge(d, seeds[0], env)
            got = run.returncode == 0 and lines[-1] == "ACCEPT PASS"
            refused = run.returncode == 1 and lines[-1] == "ACCEPT FAIL" and lines[0].startswith("setup: FAIL")
            expect(got if good else refused,
                   "run_args.txt %r: %s" % (text, "accepted" if good else lines[0][:90]))
        # The real simulator, with programs that are not DShot firmware.
        for name, program, said in [
                ("real_idle_high",
                 "; Not DShot firmware: one instruction that loops on itself and drives no pin.\n"
                 "idle:   jmp idle\n",
                 "FAIL: waveform: P0 is not driven low by cycle 100"),
                ("real_low_only",
                 "; Not DShot firmware: drives P0 low once, then loops on itself.\n"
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
