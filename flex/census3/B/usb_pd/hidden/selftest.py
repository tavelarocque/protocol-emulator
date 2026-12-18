#!/usr/bin/env python3
"""Checks the judge (accept.py) before any firmware exists.

Usage: selftest.py [seed ...]   (default 1 2 3)

1. The interface: the words of the sheet's example, and the sentence the
   sheet must carry.
2. Results: ideal_rx.py (an ideal receiver in Python, not chip firmware)
   behind a wrapper named pe_sim, with each fault of ideal_rx.FAULTS. The
   correct ones must pass every case; each broken one must fail at least one
   case, from the rx check and not from the stimulus check.
3. RATE: for the ideal result the line equals the figure worked out from
   the last case's own stimulus.
4. Hand-in rules: good and bad run_args.txt lines.
5. The real simulator: the kit's pe_sim with a one-instruction loop (not
   USB PD firmware). Every case must fail cleanly, with no RATE line.

Prints SELFTEST PASS or SELFTEST FAIL last."""
import contextlib
import io
import os
import re
import shutil
import stat
import sys
import tempfile

sys.dont_write_bytecode = True
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import accept     # noqa: E402
import ideal_rx   # noqa: E402

KIT = os.environ.get("KIT", "/Users/tavelarocque/census3-kits/usb_pd")
TASK = os.path.join(KIT, "TASK.md")
GOOD = ("", "earliest", "latest", "thread1")
problems = []


def bad(msg):
    problems.append(msg)
    print("  WRONG: " + msg)


def make_run_dir(d, fault, args_line="-config clkdiv=1", t1=False):
    wrapper = os.path.join(d, "pe_sim")
    with open(wrapper, "w") as f:
        f.write("#!/bin/sh\nIDEAL_FAULT='%s' exec python3 -B %s \"$@\"\n"
                % (fault, os.path.join(HERE, "ideal_rx.py")))
    os.chmod(wrapper, os.stat(wrapper).st_mode | stat.S_IEXEC)
    with open(os.path.join(d, "usb_pd.s"), "w") as f:
        f.write("; stand-in: the wrapper ignores it\n")
    if t1:
        with open(os.path.join(d, "usb_pd_t1.s"), "w") as f:
            f.write("; stand-in\n")
    with open(os.path.join(d, "run_args.txt"), "w") as f:
        f.write(args_line + "\n")


def judge(run_dir, seed):
    buf = io.StringIO()
    with contextlib.redirect_stdout(buf):
        status = accept.main(["accept.py", run_dir, str(seed)])
    return status, buf.getvalue()


def part_interface():
    print("1. interface")
    ex = [accept.words_of(0, 0x0161, [], accept.crc32(0x0161, [])),
          accept.words_of(0, 0x1082, [0x1304B12C], accept.crc32(0x1082, [0x1304B12C]))]
    want = [[0x0000, 0x0161, 0x0000], [0x0000, 0x1082, 0xB12C, 0x1304, 0x0000]]
    print("  example words:", " ".join("0x%04x" % w for p in ex for w in p))
    if ex != want:
        bad("example words %r, wanted %r" % (ex, want))
    damaged = accept.words_of(0, 0x1082, [0x1344B12C], accept.crc32(0x1082, [0x1304B12C]))
    print("  damaged example:", " ".join("0x%04x" % w for w in damaged))
    if damaged != [0x0000, 0x1082, 0xB12C, 0x1344, 0x0001]:
        bad("damaged example words %r" % damaged)
    print("  CRC of the GoodCRC example: 0x%08x, of the Request: 0x%08x"
          % (accept.crc32(0x0161, []), accept.crc32(0x1082, [0x1304B12C])))
    if accept.crc32(0, []) != 0x41D912FF or __import__("zlib").crc32(b"123456789") != 0xCBF43926:
        bad("CRC-32 check values")
    if ideal_rx.crc32_bits([(b >> j) & 1 for b in b"123456789" for j in range(8)]) != 0xCBF43926:
        bad("ideal_rx's bitwise CRC-32 differs from the check value")
    try:
        text = open(TASK).read()
        for s in ("The host sends only the words defined above.",
                  "All line coding, framing and timing must be done by the firmware."):
            if s not in text:
                bad("TASK.md lacks %r" % s)
        for w in ("0x0161", "0x1082", "0xB12C", "0x1304"):
            if w not in text:
                bad("TASK.md does not show the example word %s" % w)
        if chr(0x2014) in text:
            bad("TASK.md has an em-dash")
        print("  TASK.md carries the host-words sentences and the example words")
    except OSError as e:
        bad("TASK.md: %s" % e)


def part_results(seeds):
    print("2. results (correct ones must pass, broken ones must fail)")
    for fault, what in ideal_rx.FAULTS.items():
        for seed in seeds:
            with tempfile.TemporaryDirectory() as d:
                t1 = fault == "thread1"
                make_run_dir(d, fault, "-config clkdiv=1" + (" -thread1 usb_pd_t1.s" if t1 else ""), t1)
                status, out = judge(d, seed)
            lines = [l for l in out.splitlines() if l.startswith("case ")]
            fails = [l for l in lines if "FAIL" in l]
            stim = [l for l in fails if "stimulus:" in l]
            print("  %-13s seed %d: %2d of %d cases fail, %s  (%s)"
                  % (fault or "ideal", seed, len(fails), len(lines),
                     out.strip().splitlines()[-1], what))
            if stim:
                bad("%s seed %d: the stimulus check objected: %s" % (fault, seed, stim[0]))
            if fault in GOOD:
                if status != 0 or fails:
                    bad("%s seed %d should pass: %s" % (fault, seed, (fails or [out])[0]))
                if fault == "":
                    check_rate(out, seed)
            else:
                if status == 0 or not fails:
                    bad("%s seed %d should fail" % (fault, seed))
                if fails and fault in ("no_crc", "fixed_grid", "threshold", "flip"):
                    print("      e.g. " + fails[0][:150])


def check_rate(out, seed):
    m = re.search(r"^RATE bytes=(\d+) cycles=(\d+)$", out, re.M)
    case = accept.cases_for(seed)[-1]
    moved = [c for c, _ in case.changes[1:]]
    want = (case.payload_bytes(), moved[-1] - moved[0])
    if not m or (int(m.group(1)), int(m.group(2))) != want:
        bad("seed %d RATE line %r, wanted bytes=%d cycles=%d" % (seed, m and m.group(0), *want))
    else:
        print("      %s (worked out from the last case: bytes=%d cycles=%d)" % (m.group(0), *want))


def part_args():
    print("4. hand-in rules")
    good = ["", "-config clkdiv=1", "-mo 1=pp -mode 0=in",
            "-sampler pin=0,blank=20,sample=8,wrap=30 -bypass 0x01",
            "-thread1 usb_pd_t1.s -config1 clkdiv=2 -config timeout=100",
            "-th ./usb_pd_t1.s -sa pin=0 -b 0x01"]
    badl = ["-stimulus x", "-s x", "-tx x", "-tx1 x", "-cycles 5", "-cy 5", "-inputs 0xff",
            "-lines", "-con clkdiv=1", "-mode 0=pp", "-mode 0=od", "-thread1 other.s", "-c clkdiv=1",
            "-config", "-config clkdiv=1 -config timeout=2", "-help", "--config clkdiv=1",
            "-config clkdiv=1\n-mode 1=pp", "-mode 9=pp"]
    for line in good:
        with tempfile.TemporaryDirectory() as d:
            make_run_dir(d, "", line, t1=True)
            status, out = setup_only(d)
        ok = "setup: FAIL" not in out
        print("  %-62r %s" % (line, "accepted" if ok else "REFUSED"))
        if not ok:
            bad("good run_args %r refused: %s" % (line, out.splitlines()[0]))
    with tempfile.TemporaryDirectory() as d:
        make_run_dir(d, "", "-thread1 usb_pd_t1.s", t1=False)
        status, out = setup_only(d)
        print("  %-62r %s" % ("-thread1 usb_pd_t1.s (file missing)",
                              "refused" if "setup: FAIL" in out else "ACCEPTED"))
        if "setup: FAIL" not in out:
            bad("-thread1 with no usb_pd_t1.s accepted")
    for line in badl:
        with tempfile.TemporaryDirectory() as d:
            make_run_dir(d, "", line, t1=True)
            status, out = setup_only(d)
        ok = "setup: FAIL" in out and status != 0
        print("  %-62r %s" % (line, "refused: " + out.splitlines()[0][13:80] if ok else "ACCEPTED"))
        if not ok:
            bad("bad run_args %r accepted" % line)


def setup_only(d):
    """Run the judge's setup only: a judge with no cases."""
    saved = accept.cases_for
    accept.cases_for = lambda seed: []
    try:
        return judge(d, 1)
    finally:
        accept.cases_for = saved


def part_real_sim():
    print("5. the real simulator, with a one-instruction loop")
    sim = os.path.join(KIT, "pe_sim")
    for args_line, t1 in (("-config clkdiv=1 -sampler pin=0,blank=20,sample=8,wrap=30,prescale=6 -bypass 0x01", False),
                          ("-thread1 usb_pd_t1.s -config1 clkdiv=1 -mode 1=pp", True)):
        with tempfile.TemporaryDirectory() as d:
            shutil.copy(sim, os.path.join(d, "pe_sim"))
            for name in ("usb_pd.s",) + (("usb_pd_t1.s",) if t1 else ()):
                with open(os.path.join(d, name), "w") as f:
                    f.write("loop: jmp loop\n")
            with open(os.path.join(d, "run_args.txt"), "w") as f:
                f.write(args_line + "\n")
            status, out = judge(d, 1)
        lines = [l for l in out.splitlines() if l.startswith("case ")]
        clean = all("rx: 0 words pushed" in l and "stimulus:" not in l and "simulator:" not in l
                    for l in lines)
        print("  %r: %d cases, all fail with no word pushed: %s; RATE line: %s; %s"
              % (args_line, len(lines), clean, "RATE" in out, out.strip().splitlines()[-1]))
        if status == 0 or not clean or "RATE" in out or not lines:
            bad("the real simulator run did not fail cleanly:\n" + out)


def main(argv):
    seeds = [int(a) for a in argv[1:]] or [1, 2, 3]
    part_interface()
    part_results(seeds)
    print("3. RATE: checked with the ideal result above")
    part_args()
    part_real_sim()
    print("SELFTEST PASS" if not problems else "SELFTEST FAIL (%d)" % len(problems))
    return 0 if not problems else 1


if __name__ == "__main__":
    sys.exit(main(sys.argv))
