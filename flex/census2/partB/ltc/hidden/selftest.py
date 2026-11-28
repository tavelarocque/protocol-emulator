#!/usr/bin/env python3
"""Checks the judge (accept.py) for the LTC sender. No chip firmware is
involved.

Usage: selftest.py [seed ...]        (default: seed 1)

1. The interface and the example. accept.tx_words must turn the task
   sheet's example into the words the sheet prints, and the example's bits,
   polarity bit and transition count must be the ones the sheet gives.
2. The waveforms. For every waveform in FAULTS it builds a stand-in hand-in
   folder whose `pe_sim` is a wrapper around ideal_wave.py (an ideal LTC
   sender as a waveform generator, not chip firmware, which reads the
   judge's TX words back into frames in its own code), runs accept.py on it
   from end to end exactly as on a real hand-in, and compares the verdict
   with the one that waveform must get.
3. The RATE line, against the ideal generator's own output.
4. The hand-in rules: run_args.txt with a flag other than -config and
   -mode, without P0 push-pull, or with another pin made an output, is
   refused.
5. The real simulator, with two programs that are not LTC firmware: one
   that never writes a pin, and one that drives P0 low once and then does
   nothing. The command line and the word file must be accepted and every
   case must fail cleanly.

The stand-in folders are made in a temporary folder and removed afterwards.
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

KIT = os.path.join(HERE, "..", "..", "kits", "ltc")
GOOD_ARGS = "-mode 0=pp\n"

# (fault, must the judge pass it, what it is)
FAULTS = [
    ("none", True, "ideal: line left high from reset, first frame at cycle 5000"),
    ("start_low", True, "ideal, but P0 driven low at cycle 1 first"),
    ("jitter2", True, "every transition 0 to 2 cycles off its ideal place, both ways"),
    ("wrong_bit", False, "one user bit of the last frame flipped (polarity bit made right for it)"),
    ("late_mid", False, "one mid-bit transition 3 cycles late"),
    ("drift", False, "bits of 501 cycles: each edge close to the last, the error adds up"),
    ("no_polarity", False, "polarity bit never set: frames begin at either level"),
    ("no_close", False, "no closing transition after the last bit"),
    ("gap", False, "one extra bit time between the first two frames"),
    ("msb_first", False, "every field sent most significant bit first"),
    ("bad_sync", False, "sync word with one bit wrong"),
    ("swap_words", False, "user groups sent where the time belongs and back"),
    ("seconds_for_frames", False, "seconds digits where the frame digits belong"),
    ("early_start", False, "first frame at cycle 1500"),
    ("late_start", False, "first frame at cycle 20500"),
    ("two_setup", False, "P0 changes twice before cycle 100"),
    ("glitch_before", False, "a 10-cycle pulse before the first frame"),
    ("stray_after", False, "a stray pulse after the closing transition"),
]

ok_all = True


def report(ok, text):
    global ok_all
    ok_all &= ok
    print("%-5s %s" % ("ok" if ok else "FAIL", text))


def make_folder(parent, name, sim_cmd, program, run_args=GOOD_ARGS):
    d = os.path.join(parent, name)
    os.mkdir(d)
    sim = os.path.join(d, "pe_sim")
    with open(sim, "w") as f:
        f.write("#!/bin/sh\nexec %s \"$@\"\n" % sim_cmd)
    os.chmod(sim, os.stat(sim).st_mode | stat.S_IXUSR)
    with open(os.path.join(d, "run_args.txt"), "w") as f:
        f.write(run_args)
    with open(os.path.join(d, "ltc.s"), "w") as f:
        f.write(program)
    return d


def stand_in(parent, fault, run_args=GOOD_ARGS, name=None):
    cmd = '"%s" -B "%s" --fault %s' % (sys.executable, os.path.join(HERE, "ideal_wave.py"), fault)
    return make_folder(parent, name or fault, cmd,
                       "; placeholder: the stand-in simulator never reads this file\n", run_args)


def run_judge(folder, seed):
    out = subprocess.run([sys.executable, "-B", os.path.join(HERE, "accept.py"), folder, str(seed)],
                         capture_output=True, text=True, timeout=3600)
    return out.returncode, out.stdout


def check_example():
    frames = accept.EXAMPLE
    words = accept.tx_words(frames)
    report(words == [0x4512, 0x051E, 0x0123, 0xA37C],
           "interface: the example 01:23:45:12, groups E 1 5 0 C 7 3 A, is the words %s"
           % ", ".join("0x%04X" % w for w in words))
    bits = accept.frame_bits(frames[0])
    sheet = ("0100 0111 1000 1000 1010 1010 0010 0000 1100 0011 0100 1110 1000 1100 0001 0101 "
             "0011 1111 1111 1101").replace(" ", "")
    report("".join(map(str, bits)) == sheet,
           "example: its 80 bits are the sheet's, polarity bit (59) %d, %d ones" % (bits[59], sum(bits)))
    n = len(accept.ideal_offsets(frames))
    report(n == 119, "example: 80 + 38 = 118 transitions in the frame and 1 closing one (%d)" % n)
    report(accept.run_cycles(frames) == 70000, "example: N = 70000 for one frame")
    # The polarity bit takes both values among the fixed cases.
    seen = {accept.frame_bits(f)[59] for _, fr in accept.cases_for(1) for f in fr}
    report(seen == {0, 1}, "cases: the polarity bit is 0 in some frames and 1 in others")
    # No valid frame holds the sync pattern anywhere but at its end.
    for _, fr in accept.cases_for(1):
        b = accept.run_bits(fr)
        hits = [k for k in range(len(b) - 15) if b[k:k + 16] == accept.SYNC]
        if hits != [80 * j + 64 for j in range(len(fr))]:
            report(False, "cases: a sync pattern inside a frame")
            break
    else:
        report(True, "cases: the sync pattern appears only where each frame's sync word is")


def main(argv):
    seeds = [int(a) for a in argv[1:]] or [1]
    check_example()
    with tempfile.TemporaryDirectory(dir=HERE) as tmp:
        print()
        print("%-20s %-4s %-8s %-6s %-7s %-9s %-8s %s" %
              ("waveform", "seed", "expected", "judge", "cases", "waveform", "decoder", "what it is"))
        print("%-20s %-4s %-8s %-6s %-7s %-9s %-8s" % ("", "", "", "", "failed", "check", "check"))
        for seed in seeds:
            for fault, should_pass, what in FAULTS:
                folder = stand_in(tmp, fault, name="%s_%d" % (fault, seed))
                code, out = run_judge(folder, seed)
                passed = code == 0 and out.strip().endswith("ACCEPT PASS")
                cases = [l for l in out.splitlines() if l.startswith("case ")]
                failed = [l for l in cases if ": FAIL" in l]
                wave = "fail" if any("waveform:" in l for l in failed) else "-"
                dec = "fail" if any("decoder:" in l for l in failed) else "-"
                bad_judge = any("judge:" in l or "simulator:" in l for l in cases)
                good = passed == should_pass and not bad_judge and len(cases) == 14
                print("%-20s %-4d %-8s %-6s %-7s %-9s %-8s %s" %
                      (fault, seed, "pass" if should_pass else "fail", "pass" if passed else "fail",
                       "%d/%d" % (len(failed), len(cases)), wave, dec, what))
                if not good:
                    report(False, "%s seed %d: judge said %s; output:\n%s" % (fault, seed,
                           "pass" if passed else "fail", out))
                if fault == "none" and passed:
                    m = re.search(r"RATE bytes=(\d+) cycles=(\d+)", out)
                    last = accept.cases_for(seed)[-1][1]
                    want_cycles = len(last) * accept.FRAME  # first transition to the closing one
                    report(m is not None and int(m.group(1)) == 8 * len(last)
                           and int(m.group(2)) == want_cycles,
                           "seed %d: %s, as the generator's output gives (%d bytes, %d cycles)"
                           % (seed, m.group(0) if m else "no RATE line", 8 * len(last), want_cycles))
                if fault == "none" and seed == seeds[0]:
                    print("      (the ideal run, seed %d, as the judge printed it:)" % seed)
                    for line in out.splitlines():
                        print("      | " + line)
        print()
        for name, args in [("tx_flag", "-mode 0=pp -tx x"), ("cycles_prefix", "-mode 0=pp -cyc 5"),
                           ("stimulus", "-mode 0=pp -stimulus s"), ("no_mode", "-config clkdiv=1"),
                           ("p0_od", "-mode 0=od"), ("p1_out", "-mode 0=pp -mode 1=pp"),
                           ("two_lines", "-mode 0=pp\n-mode 1=in")]:
            folder = stand_in(tmp, "none", run_args=args + "\n", name="args_" + name)
            code, out = run_judge(folder, 1)
            report(code != 0 and out.startswith("setup: FAIL"),
                   "hand-in rules: run_args.txt %r is refused (%s)" % (args, out.splitlines()[0][13:][:70]))
        sim = '"%s"' % os.path.abspath(os.path.join(KIT, "pe_sim"))
        for name, program in [
                ("idle", "; not LTC firmware: never writes a pin\nl: jmp l\n"),
                ("low_once", "; not LTC firmware: drives P0 low once, then nothing\n"
                             "    set pins, 0\nl: jmp l\n")]:
            folder = make_folder(tmp, "real_" + name, sim, program)
            code, out = run_judge(folder, 1)
            cases = [l for l in out.splitlines() if l.startswith("case ")]
            clean = (len(cases) == 14 and all(": FAIL: waveform:" in l for l in cases)
                     and not any("judge:" in l or "simulator:" in l for l in cases))
            report(code != 0 and clean,
                   "real simulator, %s: every case fails cleanly (%s)"
                   % (name, cases[0].split(": FAIL: ")[-1] if cases else out[:80]))
    print()
    print("SELFTEST PASS" if ok_all else "SELFTEST FAIL")
    return 0 if ok_all else 1


if __name__ == "__main__":
    sys.exit(main(sys.argv))
