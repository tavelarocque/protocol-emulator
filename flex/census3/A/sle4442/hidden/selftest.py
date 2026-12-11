#!/usr/bin/env python3
"""Checks the judge (accept.py) before any firmware exists.

Usage: selftest.py [seed ...]   (default seeds 1 2 3)

1. The interface and the sheet's example: accept.py's words, schedule and
   stimulus equal what TASK.md prints.
2. The decoder: the ideal bus decodes as wanted on every case; a card byte
   changed in the stimulus changes what it reads (it is not blind).
3. Every case of every seed: the ideal reader and the variants that keep
   the sheet's rules pass; every named fault fails.
4. The whole judge, through main(), with a stand-in pe_sim that prints the
   ideal reader's output: ACCEPT PASS and a RATE line equal to the
   generator's own span; and with a fault: ACCEPT FAIL.
5. The hand-in rules: run_args.txt files accepted and refused.
6. The real simulator (the kit's pe_sim) with two programs that are not
   SLE 4442 firmware: every case fails cleanly, no RATE line.
Prints SELFTEST PASS or SELFTEST FAIL."""
import io
import os
import contextlib
import shutil
import stat
import subprocess
import sys
import tempfile

sys.dont_write_bytecode = True
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import accept as A          # noqa: E402
import ideal_wave as W      # noqa: E402

KIT = os.environ.get("SLE4442_KIT", "/Users/tavelarocque/census3-kits/sle4442")
problems = []


def expect(ok, what):
    print("  %s: %s" % ("ok" if ok else "WRONG", what))
    if not ok:
        problems.append(what)


def section(title):
    print("\n== " + title)


def interface():
    section("interface and the sheet's example")
    card, ops = A.example_card(), [("reset",), ("cmd", A.RD_MAIN, 0xFC, 0x00)]
    expect(A.tx_words(ops) == [0x0100, 0x0230, 0x00FC], "TX words 0x0100, 0x0230, 0x00FC")
    expect(A.rx_words(card, ops) == [0xA2, 0x13, 0x10, 0x91, 0x5A, 0x0F, 0xC3, 0x81],
           "RX words A2 13 10 91 5A 0F C3 81")
    expect(A.tx_words([("cmd", A.RD_PROT, 0x12, 0x34)]) == [0x0234, 0x3412],
           "Read Protection with address 0x12, data 0x34 is 0x0234, 0x3412")
    sched = A.schedule(card, ops)
    expect(sched["next"] == 95 and A.run_cycles(card, ops) == 26750, "S = 95, N = 26750")
    p = sched["pulses"]
    expect(sched["rst"] == [(2000, 2250)] and p[0][:2] == (2060, 2185), "reset: RST 2000-2250, CLK 2060-2185")
    expect([x[:2] for x in p[1:33]] == [(2500 + 250 * k, 2625 + 250 * k) for k in range(32)], "ATR pulses")
    expect(p[33][:3] == (10750, 10875, "start"), "start pulse in slot 35 at 10750")
    expect([x[4] for x in p[34:42]] == [0, 0, 0, 0, 1, 1, 0, 0], "control 0x30 LSB first")
    expect([x[4] for x in p[42:50]] == [0, 0, 1, 1, 1, 1, 1, 1], "address 0xFC LSB first")
    expect(p[58][:3] == (17000, 17125, "stop"), "stop pulse at 17000")
    expect(p[59][0] == 17250 and p[-1][:3] == (25250, 25375, "extra") and len(p) == 1 + 32 + 26 + 33,
           "32 data pulses from 17250, the last pulse at 25250")
    want = ["%d %02x" % (c, v) for c, v in A.stimulus(card, ops)]
    with open(os.path.join(KIT, "TASK.md")) as f:
        task = f.read()
    block = task.split("for the example it is\n\n", 1)[1].split("\n\n", 1)[0]
    printed = [l.strip() for l in block.splitlines()]
    expect(printed == want, "the stimulus printed in TASK.md equals the judge's (%d lines)" % len(want))
    for text in ("0x0100, 0x0230, 0x00FC", "0x00A2, 0x0013, 0x0010, 0x0091, 0x005A, 0x000F,",
                 "S is 95 and N is 26750", "The host sends only the words defined above.\n"
                 "All line coding, framing and timing must be done by the firmware."):
        expect(text in task, "TASK.md says %r" % text.split("\n")[0])


def decoder():
    section("the decoder reads the scripted card, and is not blind")
    card, ops = A.example_card(), [("reset",), ("cmd", A.RD_MAIN, 0xFC, 0x00)]
    cycles = A.run_cycles(card, ops)
    out = A.ideal_outputs(card, ops, cycles)
    levels = A.per_cycle(A.stimulus(card, ops), cycles, 0xFF)
    got = A.sigrok_annotations(*A.lines_of(out, levels))
    print("  decoder on the sheet's example: " + " | ".join(got))
    expect(got == A.want_annotations(card, ops), "the example decodes as wanted")
    other = dict(card, mem=list(card["mem"]))
    other["mem"][0xFE] ^= 0x04
    levels2 = A.per_cycle(A.stimulus(other, ops), cycles, 0xFF)
    expect(A.check_decoder(card, ops, out, levels2) != [],
           "a card byte changed in the stimulus fails the decoder check")
    other = dict(card, mem=list(card["mem"]))
    other["mem"][1] ^= 0x80
    levels3 = A.per_cycle(A.stimulus(other, ops), cycles, 0xFF)
    expect(A.check_decoder(card, ops, out, levels3) != [],
           "an ATR byte changed in the stimulus fails the decoder check")


def ideal_stdout(card, ops, cycles, opts):
    return W.generate(card, ops, cycles, opts)


def waveforms(seeds):
    section("waveforms, every case of seeds %s" % " ".join(map(str, seeds)))
    passes = fails = na = 0
    for seed in seeds:
        for name, card, ops in A.cases_for(seed):
            cycles = A.run_cycles(card, ops)
            bad = A.check_stimulus(card, ops)
            if bad:
                expect(False, "seed %d %s: the ideal bus does not decode: %s" % (seed, name, bad[0]))
                continue
            ideal = ideal_stdout(card, ops, cycles, {})
            for vname, opts in W.VARIANTS.items():
                errs = A.judge(card, ops, ideal_stdout(card, ops, cycles, opts), cycles)
                if errs:
                    expect(False, "seed %d %s: variant %r fails: %s" % (seed, name, vname, errs[0]))
                passes += 1
            for fname, opts in W.FAULTS.items():
                text = ideal_stdout(card, ops, cycles, opts)
                if text == ideal:
                    na += 1
                    continue
                errs = A.judge(card, ops, text, cycles)
                if not errs:
                    expect(False, "seed %d %s: fault %r passes" % (seed, name, fname))
                if seed == seeds[0] and name == "every read, card output delay 1.0 us":
                    print("  fault %-42s -> %s" % (fname, errs[0][:110] if errs else "PASSES"))
                fails += 1
    expect(True, "%d passing waveforms judged (%d variants per case), %d faulty ones judged, "
                 "%d faults not applicable to a case (e.g. no Read Main Memory in it)"
           % (passes, len(W.VARIANTS), fails, na))


STAND_IN = r'''#!/usr/bin/env python3
import os, sys
sys.dont_write_bytecode = True
sys.path.insert(0, %(here)r)
import accept as A, ideal_wave as W
args = sys.argv[2:]
get = lambda f: args[args.index(f) + 1]
tx = [int(l) for l in open(get("-tx")) if l.strip()]
stim = [(int(a), int(b, 16)) for a, b in (l.split() for l in open(get("-stimulus")) if l.strip())]
cycles = int(get("-cycles"))
fault = os.environ.get("STAND_IN_FAULT")
for name, card, ops in A.cases_for(int(os.environ["STAND_IN_SEED"])):
    if A.tx_words(ops) == tx and A.stimulus(card, ops) == stim and A.run_cycles(card, ops) == cycles:
        opts = W.FAULTS[fault] if fault else {}
        sys.stdout.write(W.generate(card, ops, cycles, opts))
        break
else:
    sys.exit("stand-in: no case matches")
'''


def make_run_dir(d, program="l: jmp l\n", run_args="-mode 0=pp -mode 1=pp -mode 2=od\n", t1=None):
    with open(os.path.join(d, "sle4442.s"), "w") as f:
        f.write(program)
    with open(os.path.join(d, "run_args.txt"), "w") as f:
        f.write(run_args)
    if t1 is not None:
        with open(os.path.join(d, "sle4442_t1.s"), "w") as f:
            f.write(t1)


def run_main(run_dir, seed, env=None):
    buf = io.StringIO()
    old = dict(os.environ)
    os.environ.update(env or {})
    try:
        with contextlib.redirect_stdout(buf):
            status = A.main(["accept.py", run_dir, str(seed)])
    finally:
        os.environ.clear()
        os.environ.update(old)
    return status, buf.getvalue()


def whole_judge(seeds):
    section("the whole judge through main(), with a stand-in pe_sim printing the ideal reader")
    for seed in seeds:
        with tempfile.TemporaryDirectory() as d:
            make_run_dir(d, run_args="-mode 0=pp -mode 1=pp -mode 2=od -config clkdiv=5 "
                                     "-sampler enable=0 -bypass 0x04 -thread1 sle4442_t1.s -config1 clkdiv=1\n",
                         t1="l: jmp l\n")
            sim = os.path.join(d, "pe_sim")
            with open(sim, "w") as f:
                f.write(STAND_IN % {"here": HERE})
            os.chmod(sim, os.stat(sim).st_mode | stat.S_IEXEC)
            status, text = run_main(d, seed, {"STAND_IN_SEED": str(seed)})
            lines = text.strip().splitlines()
            ok = status == 0 and lines[-1] == "ACCEPT PASS"
            expect(ok, "seed %d: ideal reader, ACCEPT PASS (%d cases)" % (seed, len(lines) - 2))
            if not ok:
                print(text)
            card, ops = A.cases_for(seed)[-1][1:]
            cycles = A.run_cycles(card, ops)
            ev, _, _ = W.ideal_events(card, ops, {})
            times = sorted(c for c, _, _ in ev if c < cycles)
            want = "RATE bytes=%d cycles=%d" % (A.payload_bytes(card, ops), times[-1] - times[0])
            expect(want in lines, "seed %d: %s" % (seed, want))
            if seed == seeds[0]:
                print("    " + "\n    ".join(lines))
            for fault in ("command bytes MSB first", "one CLK edge 6 late", "an rx word missing"):
                status, text = run_main(d, seed, {"STAND_IN_SEED": str(seed), "STAND_IN_FAULT": fault})
                lines = text.strip().splitlines()
                failed = [l for l in lines if l.startswith("case ") and ": FAIL: " in l]
                expect(status == 1 and lines[-1] == "ACCEPT FAIL" and failed,
                       "seed %d: fault %r, ACCEPT FAIL (%d of %d cases fail)"
                       % (seed, fault, len(failed), len([l for l in lines if l.startswith("case ")])))


def handin_rules():
    section("run_args.txt")
    good = [
        "-mode 0=pp -mode 1=pp -mode 2=od",
        "-mode 0=pp -mode 1=pp -mode 2=od -config clkdiv=5,sideset_base=1,sideset_count=1",
        "-mod 0=pp -mod 1=pp -mod 2=od -sampler pin=2,prescale=5 -bypass 0x04",
        "-mode 0=pp -mode 1=pp -mode 2=od -thread1 sle4442_t1.s -config1 in_base=2",
        "-mode 2=od -mode 1=pp -mode 0=pp -mode 5=pp",
    ]
    bad = [
        "",
        "-mode 0=pp -mode 1=pp",
        "-mode 0=pp -mode 1=pp -mode 2=pp",
        "-mode 0=od -mode 1=pp -mode 2=od",
        "-mode 0=pp -mode 1=pp -mode 2=od -tx words.txt",
        "-mode 0=pp -mode 1=pp -mode 2=od -tx1 words.txt",
        "-mode 0=pp -mode 1=pp -mode 2=od -cycles 5",
        "-mode 0=pp -mode 1=pp -mode 2=od -stimulus s.txt",
        "-mode 0=pp -mode 1=pp -mode 2=od -inputs 0xff",
        "-mode 0=pp -mode 1=pp -mode 2=od -lines",
        "-mode 0=pp -mode 1=pp -mode 2=od -c clkdiv=5",
        "-mode 0=pp -mode 1=pp -mode 2=od -thread1 other.s",
        "-mode 0=pp -mode 1=pp -mode 2=od -config",
        "-mode 0=pp -mode 1=pp -mode 2=od\n-config clkdiv=5",
    ]
    for args, want in [(a, True) for a in good] + [(a, False) for a in bad]:
        with tempfile.TemporaryDirectory() as d:
            make_run_dir(d, run_args=args + "\n", t1="l: jmp l\n" if "sle4442_t1" in args else None)
            shutil.copy(os.path.join(KIT, "pe_sim"), os.path.join(d, "pe_sim"))
            # setup only: a judge with no cases
            saved = A.cases_for
            A.cases_for = lambda seed: []
            try:
                status, text = run_main(d, 1)
            finally:
                A.cases_for = saved
            accepted = "setup: FAIL" not in text
            expect(accepted == want, "%s %r%s" % ("accepted" if want else "refused", args,
                                                  "" if accepted == want else ": " + text.strip()))
    with tempfile.TemporaryDirectory() as d:
        make_run_dir(d, run_args="-mode 0=pp -mode 1=pp -mode 2=od -thread1 sle4442_t1.s\n")
        shutil.copy(os.path.join(KIT, "pe_sim"), os.path.join(d, "pe_sim"))
        saved = A.cases_for
        A.cases_for = lambda seed: []
        try:
            status, text = run_main(d, 1)
        finally:
            A.cases_for = saved
        expect("setup: FAIL" in text, "refused: -thread1 sle4442_t1.s with the file missing")


def real_simulator():
    section("the kit's pe_sim, with two programs that are not SLE 4442 firmware")
    programs = {
        "loops, writes no pin": "l: jmp l\n",
        "drives P0 to P2 low once, then loops": "set pins, 0\nl: jmp l\n",
    }
    for name, prog in programs.items():
        with tempfile.TemporaryDirectory() as d:
            make_run_dir(d, program=prog,
                         run_args="-mode 0=pp -mode 1=pp -mode 2=od -config set_base=0,set_count=3 "
                                  "-thread1 sle4442_t1.s -sampler pin=2,prescale=5\n",
                         t1="l: jmp l\n")
            shutil.copy(os.path.join(KIT, "pe_sim"), os.path.join(d, "pe_sim"))
            status, text = run_main(d, 1)
            lines = text.strip().splitlines()
            cases = [l for l in lines if l.startswith("case ")]
            clean = all(": FAIL: waveform:" in l for l in cases)
            expect(status == 1 and lines[-1] == "ACCEPT FAIL" and clean and len(cases) == 14
                   and not any(l.startswith("RATE") for l in lines),
                   "%s: %d cases, each a waveform failure, ACCEPT FAIL, no RATE" % (name, len(cases)))
            print("    " + cases[0][:150])


def main(argv):
    seeds = [int(a) for a in argv[1:]] or [1, 2, 3]
    interface()
    decoder()
    waveforms(seeds)
    whole_judge(seeds)
    handin_rules()
    real_simulator()
    print("\nSELFTEST PASS" if not problems else "\nSELFTEST FAIL (%d)" % len(problems))
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
