#!/usr/bin/env python3
"""Checks the judge (accept.py) for the LFAST with SIPI sender. No chip
firmware is involved.

Usage: selftest.py [seed ...]        (default: seed 1)

1. The interface and the example. accept.tx_words must turn the task
   sheet's example into the words printed in the sheet
   (../../kits/lfast/TASK.md); the CRCs, the LFAST headers and the list of
   changes the sheet prints for its example must be the judge's; the judge's
   CRC must give the sheet's check value.
2. The waveforms. For every waveform in ideal_wave.FAULTS it builds a
   stand-in hand-in folder whose `pe_sim` is a wrapper script around
   ideal_wave.py (an ideal waveform generator, not chip firmware), runs
   accept.py on it from end to end exactly as on a real hand-in, and
   compares the verdict with the one that waveform must get. The stand-in
   reads the judge's TX words back into frames by the task sheet's rules,
   in its own code, so a judge that built the words wrongly would fail the
   ideal waveform.
3. The RATE line, against the ideal generator's own transition list.
4. The hand-in rules: a run_args.txt with a flag other than -config and
   -mode, or one that does not make P0 push-pull, is refused.
5. The real simulator, with two programs that are not LFAST firmware: one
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
from binascii import crc_hqx

sys.dont_write_bytecode = True
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import accept  # noqa: E402
import ideal_wave  # noqa: E402

KIT = os.path.join(HERE, "..", "..", "kits", "lfast")
F = accept.make_frame
EXAMPLE = [F(0x06, 5, 2, 0x00034A5C, [0x13, 0x57, 0x9B, 0xDF]), F(0x12, 0, 3)]
EXAMPLE_WORDS = [0x02A6, 0x0003, 0x4A5C, 0x1357, 0x9BDF, 0x0312]
EXAMPLE_TEXT = "0x02A6, 0x0003, 0x4A5C, 0x1357, 0x9BDF, 0x0312"
N_CASES = 14
GOOD_ARGS = "-mode 0=pp\n"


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
    with open(os.path.join(d, "lfast.s"), "w") as f:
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
    with open(os.path.join(d, "lfast.s"), "w") as f:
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
    expect(accept.tx_words(EXAMPLE) == EXAMPLE_WORDS and EXAMPLE_TEXT in sheet,
           "interface: the task sheet's example gives the words printed in the sheet (%s)" % EXAMPLE_TEXT)
    expect(accept.tx_words([F(0x17, 1, 1, None, list(range(32)))])
           == [0x0137] + [(2 * i << 8) | (2 * i + 1) for i in range(16)]
           and accept.tx_words([F(0x00, 7, 3, 0xDEAD0001)]) == [0x03E0, 0xDEAD, 0x0001],
           "interface: a streaming write is 17 words, a read 3, the command word's fields in place")
    expect(accept.crc16(b"123456789") == 0x29B1 == crc_hqx(b"123456789", 0xFFFF)
           and "0x29B1" in sheet,
           "CRC: the judge's CRC-16 gives the sheet's check value 0x29B1, as crc_hqx does")
    b1, b2 = accept.sipi_bytes(EXAMPLE[0]), accept.sipi_bytes(EXAMPLE[1])
    expect(b1 == [0xA6, 0x04, 0, 3, 0x4A, 0x5C, 0x13, 0x57, 0x9B, 0xDF, 0xDC, 0x7F]
           and b2 == [0x12, 0x06, 0x18, 0xD8]
           and "0xDC7F, sent as DC 7F" in sheet and "its CRC is 0x18D8" in sheet,
           "example: the SIPI bytes and CRCs in the sheet are the judge's")
    bits = accept.frame_bits(EXAMPLE[1])
    shown = re.search(r"\n    (1010100001001011 .*?)\n", raw).group(1).replace(" ", "")
    expect("".join(map(str, bits)) == shown and len(bits) == 57
           and len(accept.frame_bits(EXAMPLE[0])) == 121,
           "example: the sheet's 57 bits for the JTAG ID frame are the judge's; the write is 121 bits")
    listed = re.search(r"the first a rise and the last a fall:\s+([\d,\s]+)", raw).group(1)
    listed = [int(n) for n in re.findall(r"\d+", listed)]
    ideal = accept.ideal_offsets(bits)
    gen = ideal_wave.toggles([ideal_wave.frames_of(accept.tx_words([EXAMPLE[1]]))[0]])[1:]
    expect(listed == ideal == [c - gen[0] for c in gen] and len(ideal) == 28
           and "28 changes" in sheet,
           "example: the sheet's 28 changes are the judge's ideal and the generator's")
    headers = {len(accept.sipi_bytes(F(c, 0, 0, 0 if a else None, [0] * d if d else None))):
               int("".join(map(str, accept.frame_bits(F(c, 0, 0, 0 if a else None,
                                                         [0] * d if d else None))[16:24])), 2)
               for c, (_, a, d) in accept.COMMANDS.items()}
    expect(headers == {4: 0x28, 8: 0x48, 12: 0x68, 36: 0xE8}
           and all(("| 0x%02X |" % c) in raw for c in accept.COMMANDS),
           "headers: every command's LFAST header is the sheet's (%s)"
           % ", ".join("%d bytes 0x%02X" % kv for kv in sorted(headers.items())))

    with tempfile.TemporaryDirectory(prefix="selftest_", dir=HERE) as parent:
        env = dict(os.environ, TMPDIR=parent)
        print()
        print("%-11s %-4s %-8s %-6s %-7s %-8s %-7s %s"
              % ("waveform", "seed", "expected", "judge", "cases", "waveform", "decoder", ""))
        print("%-11s %-4s %-8s %-6s %-7s %-8s %-7s %s"
              % ("", "", "", "", "failed", "check", "check", "what it is"))
        folders = {fault: stand_in(parent, fault) for fault in ideal_wave.FAULTS}
        with ThreadPoolExecutor(max_workers=8) as pool:
            verdicts = {(fault, seed): pool.submit(judge, folders[fault], seed, env)
                        for fault in ideal_wave.FAULTS for seed in seeds}
        for fault, (should_pass, what) in ideal_wave.FAULTS.items():
            for seed in seeds:
                run, lines = verdicts[(fault, seed)].result()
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
                    t = ideal_wave.toggles(ideal_wave.frames_of(accept.tx_words(last_case)))
                    want = "RATE bytes=%d cycles=%d" % (
                        sum(len(accept.sipi_body(f)) for f in last_case), t[-1] - t[0])
                    print()
                    expect(rates == [want], "seed %d: %s, as the generator's transitions give"
                           % (seed, rates[0] if rates else "no RATE line"))
                    print()
        print()
        for n, (text, good) in enumerate([("-mode 0=pp -config clkdiv=2\n", True),
                                          ("-mo 0=pp\n", True),
                                          ("-mode 0=pp -mode 1=pp\n", True),
                                          ("-config clkdiv=2\n", False),
                                          ("-mode 0=od\n", False),
                                          ("-mode 0=pp -mode 0=in\n", False),
                                          ("-mode 0=pp -tx other.txt\n", False),
                                          ("-mode 0=pp -t other.txt\n", False),
                                          ("-mode 0=pp -cycles 5\n", False),
                                          ("-mode 0=pp -inputs ff\n", False),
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
        # The real simulator, with programs that are not LFAST firmware.
        for name, program, said in [
                ("real_idle_high",
                 "; Not LFAST firmware: one instruction that loops on itself and drives no pin.\n"
                 "idle:   jmp idle\n",
                 "FAIL: waveform: P0 is not driven low by cycle 100"),
                ("real_low_only",
                 "; Not LFAST firmware: drives P0 low once, then loops on itself.\n"
                 "        set pins, 0\n"
                 "idle:   jmp idle\n",
                 "FAIL: waveform: frame 0: no change of P0")]:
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
