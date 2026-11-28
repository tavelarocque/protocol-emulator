#!/usr/bin/env python3
"""Checks the judge (accept.py) before any firmware exists.

Usage: python3 -B selftest.py [seed ...]

1. The interface: the words in the task sheet's examples are the ones
   accept.py builds, and the sheet contains them.
2. The encoders: accept.py's CRCs (a reflected loop) equal ideal_wave.py's
   (the textbook register, most significant bit first) on random inputs,
   and both give the sheet's CRC and stuffing examples.
3. The example: the sheet's table and stimulus lines equal accept.py's
   schedule and stimulus.
4. Waveforms: ideal_wave.py's ideal host passes, with every knob at the
   edges of what the sheet allows; each named fault fails. On every seed.
5. RATE: for the ideal, accept.py's span equals the generator's own.
6. Hand-in rules: run_args.txt files that must be accepted or refused.
7. The real simulator: the kit's pe_sim with two programs that are not USB
   firmware, through accept.py's main; every case must fail cleanly.

Prints a line per check and SELFTEST PASS or SELFTEST FAIL."""
import os
import random
import shutil
import subprocess
import sys
import tempfile

sys.dont_write_bytecode = True
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import accept as A          # noqa: E402
import ideal_wave as W      # noqa: E402

KIT = os.path.join(os.path.dirname(os.path.dirname(HERE)), "kits", "usb_ls")
problems = []


def ok(cond, what):
    print(("ok    " if cond else "WRONG ") + what)
    if not cond:
        problems.append(what)


def sheet():
    with open(os.path.join(KIT, "TASK.md")) as f:
        return " ".join(f.read().split())


def example():
    return A.cases_for(1)[0][1]


def check_interface():
    text = sheet()
    case = example()
    words = A.tx_words(case)
    ok(words == [0x1000, 0, 0x0005, 0x002A, 0, 0, 0, 0, 0, 0x3000], "example TX words")
    ok("0x1000, 0x0000, 0x0005, 0x002A, 0x0000, 0x0000, 0x0000, 0x0000, 0x0000" in text,
       "the sheet prints the SETUP words")
    ok(A.rx_words(case) == [0x0002, 0x000B], "example RX words")
    ok("pushes 0x0002 (the ACK) and 0x000B" in text, "the sheet prints the example's RX words")
    out = {"period": 8.0, "transactions": [A.T("OUT", 5, 2, "ACK", data=[0x12, 0x34], toggle="DATA1")]}
    ok(A.tx_words(out) == [0x2905, 0x0002, 0x0012, 0x0034], "OUT example words")
    ok("0x2905, 0x0002, 0x0012, 0x0034" in text, "the sheet prints the OUT words")
    inn = {"period": 8.0, "transactions": [A.T("IN", 5, 1, "DATA0", rdata=[0xA1, 0x07])]}
    ok(A.tx_words(inn) == [0x3085] and A.rx_words(inn) == [0x0003, 0x01A1, 0x0107], "IN example words")
    ok("is 0x3085" in text and "0x0003, 0x01A1, 0x0107" in text, "the sheet prints the IN words")
    nak = {"period": 8.0, "transactions": [A.T("IN", 5, 1, "NAK")]}
    ok(A.rx_words(nak) == [0x000A], "NAK word")
    ok([A.PID[p] & 0xF for p in ("ACK", "NAK", "STALL", "DATA0", "DATA1")] == [2, 0xA, 0xE, 3, 0xB]
       and "So ACK is 0x0002, NAK 0x000A, STALL 0x000E, DATA0 0x0003 and DATA1 0x000B" in text,
       "the PID words in the sheet")
    ok(all(("%s 0x%02X" % (p, A.PID[p])) in text for p in ("OUT", "IN", "SETUP", "DATA0", "DATA1",
                                                          "ACK", "NAK", "STALL")), "the PID bytes in the sheet")
    ok("The host sends only the words defined above. All line coding, framing and timing must be done "
       "by the firmware." in text, "the sheet's payload-only sentence")


def bits(s):
    return [int(c) for c in s]


def check_encoders():
    rng = random.Random(5)
    same5 = same16 = True
    for _ in range(2000):
        f = [rng.randrange(2) for _ in range(11)]
        same5 &= A.crc5(f) == W.crc_msb_first(f, 0x05, 5)
        d = [rng.randrange(2) for _ in range(8 * rng.randint(0, 8))]
        same16 &= A.crc16(d) == W.crc_msb_first(d, 0x8005, 16)
    ok(same5, "CRC5: accept.py and ideal_wave.py agree on 2000 random tokens")
    ok(same16, "CRC16: accept.py and ideal_wave.py agree on 2000 random data fields")
    for addr, ep, want in ((0, 0, "01000"), (42, 1, "00111"), (5, 2, "11111")):
        f = A.lsb_bits(addr, 7) + A.lsb_bits(ep, 4)
        ok(A.crc5(f) == bits(want), "the sheet's CRC5 for ADDR %d, ENDP %d" % (addr, ep))
    ok(A.crc16([]) == [0] * 16, "the sheet's CRC16 of no bytes")
    d = [b for x in (0x12, 0x34) for b in A.lsb_bits(x, 8)]
    ok(A.crc16(d) == bits("1100111100011100"), "the sheet's CRC16 of 0x12, 0x34")
    raw = A.token_bits("OUT", 127, 15)
    ok("".join(map(str, raw)) == "00000001100001111111111111100010", "the sheet's ADDR 127 token, raw")
    ok("".join(map(str, A.stuff(raw))) == "0000000110000111111011111101100010",
       "the sheet's ADDR 127 token on the line")
    ok(W.stuffed(W.raw_bits("token", "OUT", (127, 15))) == A.stuff(raw), "the generator stuffs it the same")
    ack = "".join(A.NAMES[s] for s in A.nrzi(A.stuff(A.handshake_bits("ACK"))))
    ok(ack == "KJKJKJKKJJKJJKKK", "the sheet's ACK on the bus")
    ok(A.stuff([1] * 6) == [1] * 6 + [0], "a stuff bit even right before the EOP")


def check_example():
    text = sheet()
    case = example()
    s = A.schedule(case)
    tok, dat, ack, tok1, dev1, cack = s
    got = [tok["place"], tok["place"] + 8 * len(tok["bits"]), dat["place"],
           dat["place"] + 8 * len(dat["bits"]), ack["start"], ack["se0"], ack["se0_end"], ack["release"],
           tok1["place"], tok1["place"] + 8 * len(tok1["bits"]), dev1["start"], dev1["se0"],
           dev1["se0_end"], cack["not_before"], cack["window"][0], cack["window"][1]]
    ok(got == [3000, 3256, 3304, 4072, 4118, 4246, 4262, 4271, 5762, 6018, 6074, 6330, 6346, 6355, 6362, 6398],
       "the example's schedule: %s" % got)
    for n in got:
        ok(str(n) in text, "the sheet mentions cycle %d" % n)
    ok(A.run_cycles(case) == 7846 and "7846 for the example" in text, "N = 7846")
    st = A.stimulus(s)[:4]
    ok(st == [(0, 0xF7), (4118, 0xEF), (4126, 0xF7), (4134, 0xEF)], "the example's stimulus")
    ok("0 f7 4118 ef 4126 f7 4134 ef" in text, "the sheet prints the stimulus lines")
    ok(len(tok["bits"]) == 32 and len(dat["bits"]) == 96 and len(tok1["bits"]) == 32,
       "the example needs no stuff bit")


PASSING = [
    ("ideal", {}),
    ("packets 2 early", {"shift": -2}),
    ("packets 2 late", {"shift": 2}),
    ("ACK 16 after the device's SE0, OE# 9 after it", {"ack_lag": 16, "lead": 7}),
    ("ACK 52 after the device's SE0", {"ack_lag": 52}),
    ("OE# 1 before", {"lead": 1}),
    ("OE# 16 before", {"lead": 16, "ack_lag": 26}),
    ("SE0 of 15, OE# 8 after", {"se0": 15, "tail": 8}),
    ("SE0 of 18, OE# 12 after, 2 late", {"se0": 18, "tail": 12, "shift": 2}),
    ("rx words all at the end", {"rx_at_end": True}),
]


def rich_case(rng):
    """A run that every fault can bite on: a control read with a NAK, an
    interrupt OUT NAKed, an interrupt IN, a STALL."""
    desc = [rng.randrange(256) for _ in range(10)]
    ts = A.control_read(rng.randrange(128), A.setup_bytes(0x80, 0x06, 0x0200, 0, 10),
                        [desc[:8], desc[8:]], naks={1})
    ts += [A.T("OUT", 9, 2, "NAK", data=[0xFF] * 8, toggle="DATA0"),
           A.T("IN", 9, 1, "DATA1", rdata=[rng.randrange(256) for _ in range(rng.randint(1, 8))]),
           A.T("IN", 9, 1, "STALL")]
    case = {"period": 8 * (1 + rng.uniform(-A.DEV_RATE, A.DEV_RATE)), "transactions": A.spread(ts, rng)}
    return case


def check_waveforms(seeds):
    caught = {}
    for seed in seeds:
        rng = random.Random(seed)
        cases = [("rich", rich_case(rng))]
        cases += [c for c in A.cases_for(seed) if c[0] in ("bit stuffing everywhere: address 127, endpoint 15, bytes 0xFF",
                                                         "a device 1.5% slow", "a device 1.5% fast")]
        cases.append(A.cases_for(seed)[8 + rng.randrange(8)])
        for cname, case in cases:
            cyc = A.run_cycles(case)
            for name, knobs in PASSING:
                out = W.wave(case, **knobs)
                errs = A.judge(case, out, cyc)
                ok(not errs, "seed %d, %s: %s passes%s" % (seed, cname, name, (": " + errs[0]) if errs else ""))
                if name == "ideal":
                    ok(A.span(A.parse_sim(out)[0]) == W.span(out),
                       "seed %d, %s: RATE cycles = %s" % (seed, cname, W.span(out)))
        _, case = cases[0]
        cyc = A.run_cycles(case)
        for fault in W.FAULTS:
            out = W.wave(case, fault=fault)
            errs = A.judge(case, out, cyc)
            ok(bool(errs), "seed %d, fault %r fails: %s" % (seed, fault, errs[0][:110] if errs else "PASSED"))
            caught.setdefault(fault, set()).update(e.split(":")[0] for e in errs)
    print("which checks caught each fault:")
    for fault in W.FAULTS:
        print("    %-28s %s" % (fault, ", ".join(sorted(caught.get(fault, ())))))


def check_args():
    good = ["-mode 0=pp -mode 1=pp -mode 2=pp",
            "-config clkdiv=1,crc_poly=0xA001 -mode 0=pp -mode 1=pp -mode 2=pp -mode 3=in",
            "-m 0=pp -m 1=pp -m 2=pp -con sideset_base=0"]
    bad = ["-mode 0=pp -mode 1=pp", "-mode 0=pp -mode 1=pp -mode 2=od", "-mode 0=od -mode 1=pp -mode 2=pp",
           "-mode 0=pp -mode 1=pp -mode 2=pp -mode 3=pp", "-mode 0=pp -mode 1=pp -mode 2=pp -mode 4=od",
           "-mode 0=pp -mode 1=pp -mode 2=pp -tx f", "-mode 0=pp -mode 1=pp -mode 2=pp -stimulus f",
           "-mode 0=pp -mode 1=pp -mode 2=pp -cycles 5", "-mode 0=pp -mode 1=pp -mode 2=pp -inputs 0xff",
           "-mode 0=pp -mode 1=pp -mode 2=pp -config", "-mode 0=pp -mode 1=pp -mode 2=pp -t 1",
           "-mode 0=pp -mode 1=pp -mode 2=pp -c clkdiv=2"]
    for line in good:
        a = line.split()
        p = A.args_problem(a) or A.modes_problem(A.modes_of(a))
        ok(p is None, "run_args accepted: %s" % line)
    for line in bad:
        a = line.split()
        p = A.args_problem(a)
        if p is None:
            try:
                p = A.modes_problem(A.modes_of(a))
            except ValueError as e:
                p = str(e)
        ok(p is not None, "run_args refused: %s (%s)" % (line, p))


def check_simulator():
    pe_sim = os.path.join(KIT, "pe_sim")
    programs = {
        "idle": ("loop: jmp loop\n", "-mode 0=pp -mode 1=pp -mode 2=pp"),
        "OE# low once": ("set pins, 0\nloop: jmp loop\n",
                         "-config set_base=2,set_count=1 -mode 0=pp -mode 1=pp -mode 2=pp"),
    }
    for name, (prog, args) in programs.items():
        with tempfile.TemporaryDirectory() as d:
            os.symlink(pe_sim, os.path.join(d, "pe_sim"))
            with open(os.path.join(d, "usb_ls.s"), "w") as f:
                f.write(prog)
            with open(os.path.join(d, "run_args.txt"), "w") as f:
                f.write(args + "\n")
            run = subprocess.run([sys.executable, "-I", "-B", os.path.join(HERE, "accept.py"), d, "3"],
                                 capture_output=True, text=True, timeout=1200)
        lines = run.stdout.splitlines()
        cases = [l for l in lines if l.startswith("case ")]
        clean = all(": FAIL: " in l and "judge:" not in l and "simulator:" not in l for l in cases)
        ok(run.returncode == 1 and lines[-1] == "ACCEPT FAIL" and len(cases) == 16 and clean
           and not any(l.startswith("RATE") for l in lines),
           "real pe_sim, %s program: all %d cases fail cleanly, no RATE (%s)"
           % (name, len(cases), cases[0][:140] if cases else run.stdout[-200:]))


def main(argv):
    seeds = [int(a) for a in argv[1:]] or [1]
    check_interface()
    check_encoders()
    check_example()
    for line in A.cases_for(seeds[0]):
        bad = A.check_stimulus(line[1])
        ok(not bad, "judge's own ideal bus passes: %s%s" % (line[0], (": " + bad[0]) if bad else ""))
    check_waveforms(seeds)
    check_args()
    check_simulator()
    print("SELFTEST PASS" if not problems else "SELFTEST FAIL (%d)" % len(problems))
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
