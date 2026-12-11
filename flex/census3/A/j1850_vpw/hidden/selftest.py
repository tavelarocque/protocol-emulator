#!/usr/bin/env python3
"""Checks the judge (accept.py) before any firmware exists.

Usage: selftest.py [seed ...]   (default seeds 1 2 3)

1. Interface: tx_words gives the words the task sheet prints, and the
   sheet's CRC values are SAE J1850's.
2. Example: the sheet's symbol table equals the judge's symbol lengths and
   the generator's edges, which are computed differently.
3. Waveforms: ideal_wave.py's waveforms, good and broken, fed straight to
   accept.judge on several runs per seed: every good one must pass, every
   broken one must fail.
4. End to end: accept.py's main on a run folder whose pe_sim is a wrapper
   that prints ideal_wave's output for the words it is given (good, and
   broken), so the words, the run, the RATE line and the verdict line are
   checked; the RATE figure is checked against the generator's own edges.
5. Hand-in rules: run_args.txt files, good and bad.
6. The real simulator: the kit's pe_sim with two programs that are not
   J1850 firmware; every case must fail cleanly, with no RATE line.

Prints what it did and SELFTEST PASS or SELFTEST FAIL."""
import os
import random
import re
import shutil
import stat
import subprocess
import sys
import tempfile

sys.dont_write_bytecode = True
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import accept  # noqa: E402
import ideal_wave  # noqa: E402

KIT = os.environ.get("J1850_KIT", "/Users/tavelarocque/census3-kits/j1850_vpw")
TASK = os.path.join(KIT, "TASK.md")
problems = []


def expect(cond, what):
    if not cond:
        problems.append(what)
        print("  WRONG: " + what)


def edges_of(text):
    return [c for c, _ in accept.p0_changes(text)[1:]]


# ------------------------------------------------------------ 1. interface

def check_interface():
    print("1. interface")
    sheet = open(TASK).read()
    frames = [[0x48, 0x6B, 0x10, 0x41, 0x00], [0x6C, 0x10, 0xF1, 0x22, 0x11, 0x9A]]
    words = accept.tx_words(frames)
    text = ", ".join("0x%04X" % w for w in words)
    print("   sheet's words:", text)
    flat = " ".join(sheet.split())
    expect(text in flat, "the sheet does not print the words %s" % text)
    expect(accept.crc8(b"123456789") == 0x4B, "CRC-8 of 123456789 is not 0x4B")
    expect(ideal_wave.crc_j1850(b"123456789") == 0x4B, "generator CRC of 123456789 is not 0x4B")
    expect(accept.crc8(frames[0]) == 0xBE and "CRC is 0xBE" in flat, "the example's CRC is not 0xBE")
    rng = random.Random(5)
    for _ in range(3000):
        d = [rng.randrange(256) for _ in range(rng.randint(1, 11))]
        if accept.crc8(d) != ideal_wave.crc_j1850(d):
            expect(False, "the two CRC implementations differ on %s" % d)
            break
    expect("The host sends only the words defined above.\nAll line coding, framing and timing must be done by the firmware." in sheet,
           "the sheet lacks the payload-only sentences")


# -------------------------------------------------------------- 2. example

def check_example():
    print("2. the sheet's example")
    sheet = open(TASK).read()
    frame = [0x48, 0x6B, 0x10, 0x41, 0x00]
    rows = re.findall(r"^\| (SOF|k = (\d+)[^|]*) \|[^|]*\| (active|passive) \| (\d+) \| (\d+) \| (\d+) \|$",
                      sheet, re.M)
    limits = accept.symbol_limits(frame)
    starts = [0]
    for _, nom, _ in limits:
        starts.append(starts[-1] + nom)
    gen = edges_of(ideal_wave.wave([frame], start=6000))[1:]  # [0]: the fall from the reset level
    gen = [e - gen[0] for e in gen]
    expect(len(rows) == 19, "found %d rows of the example table, wanted 19" % len(rows))
    for name, k, level, length, frm, to in rows:
        i = 0 if name == "SOF" else int(k) + 1
        lvl = "active" if i == 0 or (i - 1) % 2 == 1 else "passive"
        expect(int(length) == limits[i][1], "row %s: length %s, judge says %d" % (name, length, limits[i][1]))
        expect(int(frm) == starts[i] and int(to) == starts[i + 1], "row %s: from/to differ" % name)
        expect(int(frm) == gen[i] and int(to) == gen[i + 1], "row %s: generator differs" % name)
        expect(level == lvl, "row %s: level %s" % (name, level))
    expect(len(gen) == 50 and gen[-1] == 48080, "generator: %d edges, last %d" % (len(gen), gen[-1]))
    expect(accept.frame_cycles(frame) == 48080, "frame_cycles is not 48080")
    print("   %d rows match the judge and the generator; 50 edges, frame ends at 48080" % len(rows))


# ------------------------------------------------------------ 3. waveforms

GOOD = [
    ("ideal", {}),
    ("every pulse at its upper limit", dict(sof=2020, short=660, long=1300)),
    ("every pulse at its lower limit", dict(sof=1980, short=620, long=1260)),
    ("every pulse jittered by up to 2 us", dict(jitter=20)),
    ("gaps of exactly 3000", dict(gap=3000)),
    ("gaps of exactly 20000", dict(gap=20000)),
    ("first SOF at cycle 4000", dict(start=4000)),
    ("first SOF at cycle 20000", dict(start=20000)),
    ("P0 driven low at cycle 100", dict(low_at=100)),
]
BAD = [(f, dict(fault=f)) for f in ideal_wave.FAULTS] + [
    ("gaps of 2999", dict(gap=2999)),
    ("gaps of 20001", dict(gap=20001)),
    ("first SOF at cycle 3999", dict(start=3999)),
    ("first SOF at cycle 20001", dict(start=20001)),
    ("P0 driven low at cycle 101", dict(low_at=101)),
    ("P0 left high until just before the first SOF", dict(low_at=None)),
    ("every short symbol 61 us", dict(short=610)),
    ("every long symbol 131 us", dict(long=1310)),
    ("SOF 197 us", dict(sof=1970)),
]
NEED_TWO = ("glitch_in_gap", "gaps of 2999", "gaps of 20001", "gaps of exactly 3000", "gaps of exactly 20000")


def make(frames, opts, seed):
    o = dict(opts)
    if "jitter" in o:
        o["jitter"] = (random.Random(seed), o["jitter"])
    return ideal_wave.wave(frames, **o)


def check_waveforms(seeds):
    print("3. waveforms")
    verdicts = 0
    for seed in seeds:
        cases = accept.cases_for(seed)
        runs = [cases[1], cases[3], cases[5], cases[6 + 1 + (seed % 4) * 2]]
        for cname, frames in runs:
            cycles = accept.run_cycles(frames)
            for name, opts in GOOD + BAD:
                if name in NEED_TWO and len(frames) < 2:
                    continue
                errs = accept.judge(frames, make(frames, opts, seed), cycles)
                verdicts += 1
                good = (name, opts) in GOOD
                if good:
                    expect(not errs, "seed %d, %s, %s: failed: %s" % (seed, cname, name, errs[:2]))
                else:
                    expect(bool(errs), "seed %d, %s, %s: passed" % (seed, cname, name))
                if seed == seeds[0] and cname == runs[0][0]:
                    kinds = sorted({e.split(":")[0] for e in errs})
                    print("   %-48s %s %s" % (name, "pass" if not errs else "FAIL",
                                              "(" + ", ".join(kinds) + ": " + errs[0][:90] + ")" if errs else ""))
    print("   %d verdicts on %d seeds, %d good and %d broken waveforms"
          % (verdicts, len(seeds), len(GOOD), len(BAD)))


# ------------------------------------------------------------ 4. end to end

FAKE_SIM = r'''#!/usr/bin/env python3
import os, sys
sys.dont_write_bytecode = True
sys.path.insert(0, %r)
import ideal_wave
a = sys.argv
tx = a[a.index("-tx") + 1]
cycles = int(a[a.index("-cycles") + 1])
words = [int(l, 0) for l in open(tx) if l.strip()]
frames, cur = [], []
for w in words:
    cur.append(w & 0xFF)
    if w & 0x100:
        frames.append(cur); cur = []
opts = eval(os.environ.get("FAKE_OPTS", "{}"))
sys.stdout.write(ideal_wave.wave(frames, cycles=cycles, **opts))
'''


def run_accept(run_dir, seed, env=None):
    out = subprocess.run([sys.executable, "-B", os.path.join(HERE, "accept.py"), run_dir, str(seed)],
                         capture_output=True, text=True, env=env, timeout=3600)
    return out.returncode, out.stdout


def fake_dir(d, args="-mode 0=pp"):
    with open(os.path.join(d, "pe_sim"), "w") as f:
        f.write(FAKE_SIM % HERE)
    os.chmod(os.path.join(d, "pe_sim"), 0o755)
    open(os.path.join(d, "j1850_vpw.s"), "w").write("; not firmware: the fake simulator ignores it\n")
    open(os.path.join(d, "run_args.txt"), "w").write(args + "\n")


def check_end_to_end(seeds):
    print("4. end to end, through a fake pe_sim that prints ideal_wave's output")
    with tempfile.TemporaryDirectory() as d:
        fake_dir(d)
        for seed in seeds:
            rc, out = run_accept(d, seed)
            last = out.strip().splitlines()
            expect(rc == 0 and last[-1] == "ACCEPT PASS", "seed %d: the ideal did not pass:\n%s" % (seed, out))
            m = re.search(r"^RATE bytes=(\d+) cycles=(\d+)$", out, re.M)
            frames = accept.cases_for(seed)[-1][1]
            e = edges_of(ideal_wave.wave(frames, cycles=accept.run_cycles(frames)))
            want = (sum(len(f) for f in frames), e[-1] - e[0])
            expect(m and (int(m.group(1)), int(m.group(2))) == want,
                   "seed %d: RATE line %s, wanted bytes=%d cycles=%d" % (seed, m and m.group(0), *want))
            print("   seed %d: %s, %s" % (seed, last[-1], m.group(0) if m else "no RATE"))
            if seed == seeds[0]:
                print("   " + "\n   ".join(last))
        for name, opts in (("flip_bit", dict(fault="flip_bit")), ("every short symbol 67 us", dict(short=670)),
                           ("rx_word", dict(fault="rx_word"))):
            env = dict(os.environ, FAKE_OPTS=repr(opts))
            rc, out = run_accept(d, seeds[0], env)
            nfail = len(re.findall(r": FAIL", out))
            expect(rc != 0 and out.strip().endswith("ACCEPT FAIL") and nfail == 14,
                   "end to end, %s: rc %d, %d cases failed" % (name, rc, nfail))
            print("   broken (%s): %d of 14 cases fail, %s" % (name, nfail, out.strip().splitlines()[-1]))


# ---------------------------------------------------------- 5. hand-in rules

def check_args():
    print("5. run_args.txt")
    good = ["-mode 0=pp", "-config clkdiv=10 -mode 0=pp",
            "-mode 0=pp -sampler enable=1,pin=1 -bypass 0x02 -config1 clkdiv=1 -thread1 j1850_vpw_t1.s",
            "-mod 0=pp -th j1850_vpw_t1.s -sa enable=0", "-mode 0=in -mode 0=pp"]
    bad = ["", "-mode 0=od", "-mode 1=pp", "-mode 0=pp -tx w.txt", "-mode 0=pp -tx1 w.txt",
           "-mode 0=pp -cycles 5", "-mode 0=pp -inputs 0xff", "-mode 0=pp -stimulus s.txt",
           "-mode 0=pp -lines", "-mode 0=pp -help", "-mode 0=pp -c 1", "-mode 0=pp -t x",
           "-mode", "-mode 0=pp -thread1 other.s", "-mode 0=pp -mode 0=in", "0=pp"]
    with tempfile.TemporaryDirectory() as d:
        open(os.path.join(d, "j1850_vpw_t1.s"), "w").write("")
        for g in good:
            p = accept.args_problem(g.split(), d)
            expect(p is None, "good run_args %r refused: %s" % (g, p))
        for b in bad:
            p = accept.args_problem(b.split(), d)
            expect(p is not None, "bad run_args %r accepted" % b)
        p = accept.args_problem("-mode 0=pp -thread1 j1850_vpw_t1.s".split(), HERE)
        expect(p is not None, "-thread1 accepted with no j1850_vpw_t1.s present")
        # two lines, through main
        fake_dir(d)
        open(os.path.join(d, "run_args.txt"), "w").write("-mode 0=pp\n-config clkdiv=10\n")
        rc, out = run_accept(d, 1)
        expect(rc != 0 and out.startswith("setup: FAIL"), "two-line run_args.txt accepted")
    print("   %d good accepted, %d bad refused, a two-line file refused, -thread1 with no file refused"
          % (len(good), len(bad)))


# ------------------------------------------------------- 6. the real pe_sim

NOT_FIRMWARE = {
    "idle": "loop:   jmp loop\n",
    "low": "        set pins, 0\nloop:   jmp loop\n",
}


def check_real_sim():
    print("6. the kit's pe_sim with two programs that are not J1850 firmware")
    sim = os.path.join(KIT, "pe_sim")
    for name, prog in NOT_FIRMWARE.items():
        with tempfile.TemporaryDirectory() as d:
            os.symlink(sim, os.path.join(d, "pe_sim"))
            open(os.path.join(d, "j1850_vpw.s"), "w").write(prog)
            open(os.path.join(d, "run_args.txt"), "w").write("-mode 0=pp\n")
            rc, out = run_accept(d, 1)
            lines = out.strip().splitlines()
            nfail = sum(1 for l in lines if l.startswith("case") and ": FAIL" in l)
            judge_err = sum(1 for l in lines if "judge:" in l or "simulator:" in l)
            expect(rc != 0 and nfail == 14 and judge_err == 0 and "RATE" not in out,
                   "%s: rc %d, %d failed, %d judge/simulator errors" % (name, rc, nfail, judge_err))
            print("   %s: %d of 14 cases fail cleanly, no RATE line; e.g. %s" % (name, nfail, lines[0][:150]))


def main(argv):
    seeds = [int(s) for s in argv[1:]] or [1, 2, 3]
    if not os.path.isdir(os.path.join(accept.EXTRA_DIR, "sae_j1850_vpw")):
        print("no decoder in %s" % accept.EXTRA_DIR)
        return 1
    check_interface()
    check_example()
    check_waveforms(seeds)
    check_end_to_end(seeds)
    check_args()
    check_real_sim()
    print("SELFTEST PASS" if not problems else "SELFTEST FAIL (%d problems)" % len(problems))
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
