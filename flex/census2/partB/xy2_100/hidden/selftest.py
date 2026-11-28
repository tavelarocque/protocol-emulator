#!/usr/bin/env python3
"""Checks the XY2-100 judge before any firmware exists.

Usage: selftest.py [seed ...]

  1. the interface: tx_words gives the words the task sheet prints for its
     example, and the sheet's example frame bits are the judge's;
  2. the code: accept.frame_bits equals ideal_wave.bits_of (computed another
     way) on 2000 random words;
  3. waveforms: for each seed, every GOOD waveform of ideal_wave.py must pass
     the judge and every BAD one must fail, and it says which of the two
     checks (waveform, decoder) caught each;
  4. RATE: the span the judge measures equals the generator's own;
  5. hand-in rules: run_args.txt lines that must be accepted or refused;
  6. the real simulator: the kit's pe_sim with two programs that are not
     XY2-100 firmware (one never writes a pin, one drives P0 to P3 low once)
     must fail every case cleanly, with no RATE line.
Last line SELFTEST PASS or SELFTEST FAIL."""
import os
import random
import shutil
import subprocess
import sys
import tempfile

sys.dont_write_bytecode = True
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import accept  # noqa: E402
import ideal_wave  # noqa: E402

KIT = os.path.join(os.path.dirname(os.path.dirname(HERE)), "kits", "xy2_100")
problems = []


def bad(msg):
    problems.append(msg)
    print("  WRONG: " + msg)


def interface():
    print("interface")
    words = accept.tx_words([(0x2A3C, 0xC0DE), (0x8000, 0x7FFF)])
    if words != [0x2A3C, 0xC0DE, 0x8000, 0x7FFF]:
        bad("tx_words gives %s" % [hex(w) for w in words])
    with open(os.path.join(KIT, "TASK.md")) as f:
        sheet = f.read()
    for text in ("0x2A3C, 0xC0DE, 0x8000, 0x7FFF",
                 "0 0 1 0010101000111100 0", "0 0 1 1100000011011110 1",
                 "The host sends only the words defined above.",
                 "All line coding, framing and timing must be done by the firmware."):
        if text not in sheet:
            bad("the task sheet lacks %r" % text)
    for word, text in ((0x2A3C, "0 0 1 0010101000111100 0"), (0xC0DE, "0 0 1 1100000011011110 1")):
        b = accept.frame_bits(word)
        mine = "%d %d %d %s %d" % (b[0], b[1], b[2], "".join(map(str, b[3:19])), b[19])
        if mine != text:
            bad("frame_bits(0x%04X) is %s, the sheet says %s" % (word, mine, text))
    print("  ok" if not problems else "")


def code():
    print("code")
    rng = random.Random(5)
    for _ in range(2000):
        w = rng.randrange(65536)
        if accept.frame_bits(w) != ideal_wave.bits_of(w):
            bad("frame_bits(0x%04X) differs from the generator" % w)
            return
        if sum(accept.frame_bits(w)) % 2:
            bad("frame 0x%04X has odd parity" % w)
            return
    print("  ok: 2000 words")


def waveforms(seed):
    print("waveforms, seed %d" % seed)
    rng = random.Random(seed)
    pairs = [(rng.randrange(65536), rng.randrange(65536)) for _ in range(rng.randint(3, 6))]
    cycles = accept.run_cycles(pairs)
    n_good = n_bad = 0
    for name, kw in ideal_wave.GOOD.items():
        out = ideal_wave.wave(pairs, cycles, **kw)
        errs = accept.judge(pairs, out, cycles)
        if errs:
            bad("seed %d: good waveform %r fails: %s" % (seed, name, errs[:2]))
        else:
            n_good += 1
            print("  pass, as it must: %s" % name)
    for fault in ideal_wave.BAD:
        out = ideal_wave.wave(pairs, cycles, fault)
        errs = accept.judge(pairs, out, cycles)
        if not errs:
            bad("seed %d: broken waveform %r passes" % (seed, fault))
        else:
            n_bad += 1
            kinds = sorted({e.split(":")[0] for e in errs})
            print("  fail, as it must: %s [%s] %s" % (fault, "+".join(kinds), errs[0][:110]))
    print("  %d good passed, %d broken failed, of %d and %d"
          % (n_good, n_bad, len(ideal_wave.GOOD), len(ideal_wave.BAD)))
    out = ideal_wave.wave(pairs, cycles)
    moved = [c for c, _ in accept.pin_changes(out)[1:]]
    if accept.span(out) != moved[-1] - moved[0]:
        bad("RATE span differs")
    else:
        print("  RATE bytes=%d cycles=%d" % (4 * len(pairs), accept.span(out)))
    return n_good, n_bad


def rules():
    print("hand-in rules")
    base = "-mode 0=pp -mode 1=pp -mode 2=pp -mode 3=pp"
    good = [base, base + " -config clkdiv=5,out_base=2,out_count=2", "-conf set_count=4 -m 0=pp -m 1=pp -m 2=pp -m 3=pp",
            base + " -mode 4=in"]
    worse = [base + " -tx f", base + " -cycles 9", base + " -inputs 0x0", base + " -stimulus f",
             base + " -t f", "-mode 0=pp -mode 1=pp -mode 2=pp", "-mode 0=pp -mode 1=od -mode 2=pp -mode 3=pp",
             base + " -mode 5=pp", base + " -config", base + " -mode 0=xx", base + " -h", base + " -c set_count=4"]
    import shlex
    for g in good:
        p = accept.args_problem(shlex.split(g))
        if p:
            bad("good run_args %r refused: %s" % (g, p))
    for w in worse:
        if not accept.args_problem(shlex.split(w)):
            bad("bad run_args %r accepted" % w)
    print("  %d good accepted and %d bad refused, unless WRONG above" % (len(good), len(worse)))


def real_simulator():
    print("the real simulator")
    progs = {"idle": "spin:   jmp spin\n",
             "low_once": "start:  set pins, 0\nhold:   jmp hold\n"}
    for name, text in progs.items():
        with tempfile.TemporaryDirectory() as d:
            os.symlink(os.path.join(KIT, "pe_sim"), os.path.join(d, "pe_sim"))
            with open(os.path.join(d, "xy2_100.s"), "w") as f:
                f.write(text)
            with open(os.path.join(d, "run_args.txt"), "w") as f:
                f.write("-config set_count=4 -mode 0=pp -mode 1=pp -mode 2=pp -mode 3=pp\n")
            out = subprocess.run([sys.executable, "-B", os.path.join(HERE, "accept.py"), d, "1"],
                                 capture_output=True, text=True)
        lines = out.stdout.splitlines()
        cases = [l for l in lines if l.startswith("case ")]
        if out.returncode == 0 or lines[-1:] != ["ACCEPT FAIL"] or any("RATE" in l for l in lines) \
                or any(" PASS" in l for l in cases) or any("judge:" in l for l in cases) or len(cases) != len(accept.cases_for(1)):
            bad("non-firmware program %s: %s" % (name, out.stdout[-400:] + out.stderr[-300:]))
        else:
            print("  %s: %d cases, all failed cleanly; first: %s" % (name, len(cases), cases[0][:120]))


FAKE = """#!/usr/bin/env python3
# A stand-in for pe_sim that prints an ideal waveform (ideal_wave.py) for
# the words it is given. Not chip firmware: it never assembles anything.
import sys
sys.dont_write_bytecode = True
sys.path.insert(0, %r)
import ideal_wave
a = sys.argv
words = [int(l, 0) for l in open(a[a.index("-tx") + 1]) if l.strip()]
pairs = list(zip(words[0::2], words[1::2]))
sys.stdout.write(ideal_wave.wave(pairs, int(a[a.index("-cycles") + 1]), %r, jitter=True))
"""


def end_to_end():
    print("end to end, through accept.py's main with a stand-in simulator")
    for fault, want in ((None, 0), ("one X bit flipped", 1), ("hold 4", 1)):
        with tempfile.TemporaryDirectory() as d:
            sim = os.path.join(d, "pe_sim")
            with open(sim, "w") as f:
                f.write(FAKE % (HERE, fault))
            os.chmod(sim, 0o755)
            open(os.path.join(d, "xy2_100.s"), "w").close()
            with open(os.path.join(d, "run_args.txt"), "w") as f:
                f.write("-mode 0=pp -mode 1=pp -mode 2=pp -mode 3=pp\n")
            out = subprocess.run([sys.executable, "-B", os.path.join(HERE, "accept.py"), d, "4"],
                                 capture_output=True, text=True)
        lines = out.stdout.splitlines()
        rate = [l for l in lines if l.startswith("RATE")]
        if out.returncode != want or (want == 0 and (lines[-1] != "ACCEPT PASS" or not rate)) \
                or (want == 1 and lines[-1] != "ACCEPT FAIL"):
            bad("end to end, %s: %s" % (fault or "ideal", out.stdout[-500:] + out.stderr[-300:]))
        else:
            print("  %s: %s, %s" % (fault or "ideal (jittered)", lines[-1], rate[0] if rate else "no RATE line"))


def main(argv):
    seeds = [int(a) for a in argv[1:]] or [1]
    interface()
    code()
    tg = tb = 0
    for s in seeds:
        g, b = waveforms(s)
        tg, tb = tg + g, tb + b
    print("waveforms in all: %d good passed, %d broken failed, of %d and %d"
          % (tg, tb, len(ideal_wave.GOOD) * len(seeds), len(ideal_wave.BAD) * len(seeds)))
    rules()
    end_to_end()
    real_simulator()
    print("SELFTEST PASS" if not problems else "SELFTEST FAIL (%d)" % len(problems))
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
