#!/usr/bin/env python3
"""Checks the judge (accept.py) for the DMX512 transmitter. No chip firmware
is involved.

Usage: selftest.py [seed ...]        (default: seeds 1 2 3 7 11)

1. The interface. accept.tx_words must turn the task sheet's own example
   into the words printed in the sheet (../../kits/dmx512/TASK.md).
2. The example. The edges the sheet's example table lists must be the
   judge's ideal (accept.slot_edges, placed by the example's lengths) and
   the generator's.
3. The waveforms. For every waveform in ideal_wave.FAULTS it builds a
   stand-in hand-in folder whose `pe_sim` is a wrapper script around
   ideal_wave.py (an ideal waveform generator, not chip firmware), runs
   accept.py on it from end to end exactly as on a real hand-in, and
   compares the verdict with the one that waveform must get. Waveforms that
   must pass run on every seed given; the broken ones on the first two
   (each judge run takes about 25 s, most of it the decoder reading the
   512-slot packets sample by sample). The stand-in reads the judge's TX
   words back into packets by the task sheet's rules, in its own code, so
   a judge that built the words wrongly would fail the ideal waveform.
4. The RATE line, against the ideal generator's own edge list.
5. The hand-in rules: a run_args.txt with a flag other than -config and
   -mode, or that leaves P0 other than push-pull, is refused.
6. The real simulator, with two programs that are not DMX512 firmware: one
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
from concurrent.futures import ThreadPoolExecutor

sys.dont_write_bytecode = True
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import accept  # noqa: E402
import ideal_wave  # noqa: E402

KIT = os.path.join(HERE, "..", "..", "kits", "dmx512")
SHEET_EXAMPLE = ([[0x00, 0x01, 0xC3], [0x17, 0x41]], [0x0000, 0x0001, 0x01C3, 0x0017, 0x0141],
                 "0x0000, 0x0001, 0x01C3, 0x0017, 0x0141")
N_CASES = 15
WORKERS = max(1, os.cpu_count() or 1)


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
    with open(os.path.join(d, "dmx512.s"), "w") as f:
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
    with open(os.path.join(d, "dmx512.s"), "w") as f:
        f.write(program)
    return d


def judge(d, seed, env):
    run = subprocess.run([sys.executable, "-B", os.path.join(HERE, "accept.py"), d, str(seed)],
                         capture_output=True, text=True, env=env)
    return run, run.stdout.splitlines()


def sheet_table_edges(sheet):
    """The edges the sheet's example table lists, in order."""
    part = sheet.split("An example.")[1].split("That is")[0]
    out = []
    for line in part.splitlines():
        if line.startswith("| ") and "---" not in line and "Edges at" not in line:
            out += [int(n) for n in re.findall(r"\b(\d+) \((?:fall|rise)\)", line.split("|")[2])]
    return out


def main(argv):
    seeds = [int(s) for s in argv] or [1, 2, 3, 7, 11]
    wrong = 0

    def expect(ok, what):
        nonlocal wrong
        wrong += not ok
        print("%-5s %s" % ("ok" if ok else "WRONG", what), flush=True)

    with open(os.path.join(KIT, "TASK.md")) as f:
        raw = f.read()
    sheet = " ".join(raw.split())
    packets, words, text = SHEET_EXAMPLE
    expect(accept.tx_words(packets) == words and text in sheet,
           "interface: the task sheet's example gives the words printed in the sheet (%s)" % text)
    expect(accept.tx_words([[0, 7]]) == [0, 0x107] and accept.tx_words([[0x17]]) == [0x117]
           and accept.tx_words([[1, 2], [3, 4, 5]]) == [1, 0x102, 3, 4, 0x105],
           "interface: bit 8 only on the last byte of each packet, the start code first; "
           "a start code alone is one word")
    # The example: BREAK 8800, MAB 800, MTBF 200, slots 0x00 0x01 0xC3.
    ideal = [0, 8800]
    s = 9600
    for byte in (0x00, 0x01, 0xC3):
        ideal += [s + o for o in accept.slot_edges(byte)]
        s += accept.SLOT + 200
    table = sheet_table_edges(raw)
    expect(table == ideal and len(ideal) == 12 and "That is 12 edges" in sheet,
           "example: the sheet's table is the judge's ideal (%d edges)" % len(ideal))
    expect(accept.slot_bits(0xC3) == [0, 1, 1, 0, 0, 0, 0, 1, 1, 1, 1]
           and "0xC3 as 1, 1, 0, 0, 0, 0, 1, 1" in sheet,
           "example: 0xC3 goes out least significant bit first, as the sheet says")
    gen = []
    s = 9600
    for byte in (0x00, 0x01, 0xC3):
        high = True
        for k, lv in enumerate(ideal_wave.slot_levels(byte, "none")):
            if lv != high:
                gen.append(s + k * ideal_wave.BIT)
                high = lv
        s += 2400
    expect([0, 8800] + gen == ideal, "example: the generator's slot edges are the judge's ideal")

    with tempfile.TemporaryDirectory(prefix="selftest_", dir=HERE) as parent:
        env = dict(os.environ, TMPDIR=parent)
        jobs = []
        for fault, (should_pass, what) in ideal_wave.FAULTS.items():
            d = stand_in(parent, fault)
            for seed in (seeds if should_pass else seeds[:2]):
                jobs.append((fault, should_pass, what, d, seed))
        pool = ThreadPoolExecutor(WORKERS)
        results = pool.map(lambda j: judge(j[3], j[4], env), jobs)
        print()
        print("%-11s %-4s %-8s %-6s %-7s %-8s %-7s %s"
              % ("waveform", "seed", "expected", "judge", "cases", "waveform", "decoder", ""))
        print("%-11s %-4s %-8s %-6s %-7s %-8s %-7s %s"
              % ("", "", "", "", "failed", "check", "check", "what it is"))
        rate_lines = []
        for (fault, should_pass, what, d, seed), (run, lines) in zip(jobs, results):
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
            sys.stdout.flush()
            if not ok:
                sys.stdout.write(run.stdout + run.stderr)
            if fault == "none":
                last_case = accept.cases_for(seed)[-1][1]
                t = ideal_wave.toggles(last_case)
                want = "RATE bytes=%d cycles=%d" % (sum(len(p) for p in last_case), t[-1] - t[0])
                rate_lines.append((seed, rates, want))
        pool.shutdown()
        print()
        for seed, rates, want in rate_lines:
            expect(rates == [want], "seed %d: %s, as the generator's edges give"
                   % (seed, rates[0] if rates else "no RATE line"))
        print()
        for n, (text, good) in enumerate([("-mode 0=pp -config clkdiv=8\n", True),
                                          ("-mo 0=pp\n", True),
                                          ("-mode 0=pp -mode 1=pp -config set_base=0\n", True),
                                          ("-config clkdiv=8\n", False),
                                          ("-mode 0=od\n", False),
                                          ("-mode 0=pp -mode 0=in\n", False),
                                          ("-mode 0=pp -tx other.txt\n", False),
                                          ("-mode 0=pp -t other.txt\n", False),
                                          ("-mode 0=pp -cycles 5\n", False),
                                          ("-mode 0=pp -inputs 0xff\n", False),
                                          ("-mode 0=pp -stimulus s.txt\n", False),
                                          ("-mode 0=pp -c clkdiv=1\n", False),
                                          ("-mode 0=pp\n-config clkdiv=1\n", False),
                                          ("-mode\n", False)]):
            d = stand_in(parent, "none", run_args=text, name="args%d" % n)
            if good:
                # only the setup matters here: a whole judge run is not needed
                args = __import__("shlex").split(text)
                got = accept.args_problem(args) is None
                expect(got, "run_args.txt %r: accepted" % text)
                continue
            run, lines = judge(d, seeds[0], env)
            refused = run.returncode == 1 and lines[-1] == "ACCEPT FAIL" and lines[0].startswith("setup: FAIL")
            expect(refused, "run_args.txt %r: %s" % (text, lines[0][:100]))
        # The real simulator, with programs that are not DMX512 firmware.
        for name, program, said in [
                ("real_idle_high",
                 "; Not DMX512 firmware: one instruction that loops on itself and drives no pin.\n"
                 "idle:   jmp idle\n",
                 "FAIL: waveform: packet 0: no BREAK"),
                ("real_low_only",
                 "; Not DMX512 firmware: drives P0 low once, then loops on itself.\n"
                 "        set pins, 0\n"
                 "idle:   jmp idle\n",
                 "FAIL: waveform: packet 0: the BREAK never ends")]:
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
