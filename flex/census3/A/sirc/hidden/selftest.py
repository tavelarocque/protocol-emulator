#!/usr/bin/env python3
"""Checks the hidden SIRC judge before any firmware exists.

Usage: selftest.py [seed ...]   (default: 1 2 3)

1. Interface: accept.tx_words gives the words the task sheet prints for its
   example, and the sheet holds that text.
2. Example: the sheet's table of bursts equals the judge's ideal rises and
   the generator's own.
3. IRMP's reading of repeated frames: accept.irmp_wants against IRMP itself
   on sequences built to hit its repetition rules.
4. Waveforms: for every case of each seed, the ideal waveform passes; on
   two cases per seed every named fault of ideal_wave.py gets the verdict
   it should, and which check caught it is printed.
5. RATE: the line for the ideal waveform equals the generator's own figure.
6. The whole judge, end to end: accept.py run on a folder whose pe_sim is a
   stand-in that prints the ideal waveform for the words it is given (not
   firmware: it never reads the program), then one with a fault.
7. Hand-in rules: run_args.txt files that must be accepted or refused.
8. The real simulator: the kit's pe_sim with two programs that are not SIRC
   firmware (one loops without writing P0, one drives P0 low and loops),
   one of them also with a thread 1; every case must fail cleanly."""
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

KIT = "/Users/tavelarocque/census3-kits/sirc"
TASK = os.path.join(KIT, "TASK.md")
bad = []


def check(ok, what):
    print("  %s: %s" % ("ok" if ok else "WRONG", what))
    if not ok:
        bad.append(what)


def tup(frames):
    return [(f.nbits, f.command, f.address, f.ext) for f in frames]


def verdict(frames, fault, rng=None):
    out = ideal_wave.waveform(tup(frames), fault, rng)
    cycles = accept.run_cycles(frames)
    return accept.judge(frames, out, cycles), out


def main(seeds):
    sheet = open(TASK).read()
    flat = " ".join(sheet.split())
    F = accept.Frame

    print("1. interface")
    ex = [F(12, 0x13, 0x04), F(15, 0x2A, 0x97), F(20, 0x39, 0x1A, 0xE2)]
    words = ", ".join("0x%04X" % w for w in accept.tx_words(ex))
    check(words == "0x000C, 0x0013, 0x0004, 0x000F, 0x002A, 0x0097, 0x0014, 0x0039, 0x001A, 0x00E2",
          "tx_words of the sheet's example: %s" % words)
    check(("arrive as the ten words " + words) in flat, "the sheet prints those words")
    check("The host sends only the words defined above. All line coding, framing and timing must be done by the firmware." in flat,
          "the sheet's payload-only sentence")

    print("2. the sheet's example table")
    rows = re.findall(r"^\| (start|command bit \d|address bit \d) \|\s*(\d?)\s*\| (\d) \| (\d+) \| ([\d,]+) \| ([\d,]+) \|$",
                      sheet, re.M)
    f = F(12, 0x13, 0x04)
    want = []
    rises = accept.ideal_rises([f])
    for m, (u, n) in enumerate(accept.frame_marks(f)):
        rs = [r for r, k, mm, p in rises if mm == m]
        want.append(("start" if m == 0 else accept.where(f, m), "" if m == 0 else str(f.bits()[m - 1]),
                      str(n), str(24 * n), "{:,}".format(rs[0]), "{:,}".format(rs[-1])))
    check(rows == want, "the table's %d rows equal the judge's ideal rises" % len(rows))
    gen = [c for c, v in accept.p0_changes(ideal_wave.waveform(tup([f])))[1:] if v == 1]
    check([g - gen[0] for g in gen] == [r for r, _, _, _ in rises],
          "the generator's rises equal the judge's (%d rises)" % len(gen))
    u, n = accept.frame_marks(f)[-1]
    check(u + n == 32 and (u + n) * accept.UNIT == 192_000 and "takes 32 units and ends at cycle 192,000" in flat,
          "the frame takes 32 units, ending at 192,000, as the sheet says")

    print("3. IRMP and repeated frames")
    seqs = [[F(12, 0x12, 0x04)] * 6,
            [F(12, 1, 2), F(12, 1, 2), F(12, 3, 2), F(12, 1, 2)],
            [F(20, 0x10, 5, 1), F(20, 0x10, 5, 9), F(20, 0x10, 5, 1), F(20, 0x10, 5, 9), F(20, 0x10, 5, 1)],
            [F(15, 0x22, 0x80), F(15, 0x22, 0x80), F(12, 0x22, 0x00), F(15, 0x22, 0x80)]]
    for frames in seqs:
        out = ideal_wave.waveform(tup(frames))
        cycles = accept.run_cycles(frames)
        got = accept.run_decoder("ir_irmp:polarity=active-high",
                                 accept.demodulate(accept.p0_changes(out), cycles), cycles)
        check(got == accept.irmp_wants(frames), "IRMP on %s: %d reports, %s"
              % (frames, len(got), "; ".join(g.split("Command: ")[1] for g in got)))

    print("4. waveforms")
    for seed in seeds:
        print(" seed %d" % seed)
        cases = accept.cases_for(seed)
        for name, frames in cases:
            errs, _ = verdict(frames, None)
            check(not errs, "ideal, %s: %s" % (name, errs[:2] or "pass"))
        for name, frames in (cases[4], cases[-1]):
            print("  on %r (%d frames)" % (name, len(frames)))
            for fault in ideal_wave.FAULTS_PASS:
                errs, _ = verdict(frames, fault, random.Random(seed))
                check(not errs, "must pass, %s: %s" % (fault, errs[:2] or "pass"))
            for fault in ideal_wave.FAULTS_FAIL:
                if len(frames) < 2 and fault in ("a frame missing", "frames 1000 cycles too close",
                                                 "frames 3 cycles too far apart"):
                    print("  (skipped, %s: needs two frames)" % fault)
                    continue
                errs, _ = verdict(frames, fault, random.Random(seed))
                kinds = sorted({e.split(":")[0] for e in errs})
                check(bool(errs), "must fail, %s: caught by %s: %s"
                      % (fault, "+".join(kinds) or "nothing", errs[0][:110] if errs else ""))

    print("5. RATE")
    for seed in seeds:
        name, frames = accept.cases_for(seed)[-1]
        out = ideal_wave.waveform(tup(frames))
        moved = [c for c, _ in accept.p0_changes(out)[1:]]
        check(accept.span(out) == moved[-1] - moved[0] and accept.span(out) > 0,
              "seed %d, %s: RATE bytes=%d cycles=%d" % (seed, name, sum(f.payload_bytes() for f in frames),
                                                        accept.span(out)))

    print("6. the whole judge, with a stand-in simulator printing the ideal waveform")
    for fault, want_rc in ((None, 0), ("one rise 3 cycles late", 1)):
        with tempfile.TemporaryDirectory() as d:
            stand_in(d, fault)
            for nm in ("sirc.s", "sirc_t1.s"):
                open(os.path.join(d, nm), "w").write("; not used by the stand-in\n")
            open(os.path.join(d, "run_args.txt"), "w").write(
                "-config clkdiv=25 -mode 0=pp -thread1 sirc_t1.s -config1 clkdiv=1 -sampler enable=0 -bypass 0x00\n")
            r = subprocess.run([sys.executable, "-B", os.path.join(HERE, "accept.py"), d, str(seeds[0])],
                               capture_output=True, text=True)
            lines = r.stdout.strip().splitlines()
            print("    " + "\n    ".join(lines[-4:]))
            check(r.returncode == want_rc and lines[-1] == ("ACCEPT PASS" if want_rc == 0 else "ACCEPT FAIL"),
                  "fault %s: exit %d, %s" % (fault, r.returncode, lines[-1]))
            if want_rc == 0:
                check(sum(l.endswith(": PASS") for l in lines) == 16 and any(l.startswith("RATE ") for l in lines),
                      "16 cases pass and a RATE line is printed")
            else:
                check(all("FAIL" in l for l in lines if l.startswith("case ")), "every case fails")

    print("7. hand-in rules")
    good = ["-mode 0=pp", "-config clkdiv=25,set_base=0 -mode 0=pp",
            "-mode 0=pp -thread1 sirc_t1.s -config1 clkdiv=5 -sampler enable=0 -bypass 0x00",
            "-mod 0=pp -samp enable=0 -thread sirc_t1.s"]
    badargs = ["-mode 0=pp -tx x.txt", "-mode 0=pp -tx1 x.txt", "-mode 0=pp -cycles 5",
               "-mode 0=pp -inputs 0xff", "-mode 0=pp -stimulus s.txt", "-mode 0=pp -lines",
               "-mode 0=pp -c clkdiv=2", "-mode 0=pp\n-config clkdiv=2", "-mode",
               "-config clkdiv=25", "-mode 0=od", "-mode 0=pp -mode 0=in",
               "-mode 0=pp -thread1 other.s", "-mode 0=pp -thread1 sirc_t1.s (missing)",
               "-mode 0=pp --config clkdiv=2", "-mode 0=pp -help x",
               "-mod 0=pp -conf clkdiv=2"]
    for text, ok in [(g, True) for g in good] + [(b, False) for b in badargs]:
        with tempfile.TemporaryDirectory() as d:
            for nm in ("pe_sim", "sirc.s"):
                open(os.path.join(d, nm), "w").write("")
            if "(missing)" not in text:
                open(os.path.join(d, "sirc_t1.s"), "w").write("")
            open(os.path.join(d, "run_args.txt"), "w").write(text.replace(" (missing)", "") + "\n")
            setup, _ = accept.setup_problems(d)
        check(bool(setup) != ok, "%r: %s" % (text, setup[0] if setup else "accepted"))

    print("8. the real simulator, with programs that are not SIRC firmware")
    progs = {"never writes P0": "loop:   jmp loop\n",
             "drives P0 low once": "        set pins, 0\nloop:   jmp loop\n"}
    for label, prog in progs.items():
        for t1 in (False, True):
            with tempfile.TemporaryDirectory() as d:
                shutil.copy(os.path.join(KIT, "pe_sim"), os.path.join(d, "pe_sim"))
                open(os.path.join(d, "sirc.s"), "w").write(prog)
                args = "-mode 0=pp"
                if t1:
                    open(os.path.join(d, "sirc_t1.s"), "w").write("loop:   jmp loop\n")
                    args += " -thread1 sirc_t1.s -config1 clkdiv=3"
                open(os.path.join(d, "run_args.txt"), "w").write(args + "\n")
                r = subprocess.run([sys.executable, "-B", os.path.join(HERE, "accept.py"), d, str(seeds[0])],
                                   capture_output=True, text=True)
                lines = r.stdout.strip().splitlines()
                cases = [l for l in lines if l.startswith("case ")]
                clean = all("FAIL: waveform:" in l and "simulator:" not in l and "judge:" not in l
                            for l in cases)
                check(r.returncode == 1 and lines[-1] == "ACCEPT FAIL" and len(cases) == 16 and clean
                      and not any(l.startswith("RATE") for l in lines),
                      "%s%s: 16 cases fail on the waveform, no RATE; first: %s"
                      % (label, ", with thread 1" if t1 else "", cases[0][:120] if cases else lines))

    print("SELFTEST PASS" if not bad else "SELFTEST FAIL: %d wrong" % len(bad))
    return 1 if bad else 0


def stand_in(d, fault):
    """A pe_sim stand-in for step 6: reads the -tx words, rebuilds the frames
    from the sheet's interface and prints ideal_wave's waveform for them."""
    path = os.path.join(d, "pe_sim")
    with open(path, "w") as f:
        f.write("#!%s\n" % sys.executable)
        f.write("import sys\nsys.dont_write_bytecode = True\nsys.path.insert(0, %r)\n" % HERE)
        f.write("import ideal_wave\n")
        f.write("a = sys.argv\nwords = [int(w, 0) for w in open(a[a.index('-tx') + 1]).read().split()]\n")
        f.write("frames = []\n")
        f.write("while words:\n")
        f.write("    n = words.pop(0); c = words.pop(0); ad = words.pop(0)\n")
        f.write("    frames.append((n, c, ad, words.pop(0) if n == 20 else None))\n")
        f.write("sys.stdout.write(ideal_wave.waveform(frames, %r))\n" % fault)
    os.chmod(path, os.stat(path).st_mode | stat.S_IEXEC)


if __name__ == "__main__":
    sys.exit(main([int(s) for s in sys.argv[1:]] or [1, 2, 3]))
