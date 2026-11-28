#!/usr/bin/env python3
"""An ideal I2C controller, as a waveform and a list of rx words: NOT chip firmware.

This stands in for pe_sim when the judge itself is being checked. It is
called the way accept.py calls the simulator,

    ideal_wave.py [--fault NAME] run ANY.s -tx FILE -stimulus FILE -cycles N [ignored ...]

and prints, in the simulator's format, the chip's outputs ("pins CYCLE XX":
SDA on P0, SCL on P1, the other bits 1) and the words it pushes
("rx CYCLE WORD", decimal).

It is written apart from accept.py and works the other way round: it does not
know the test's transactions. It reads the task sheet's TX words itself
(exiting with an error, which the judge counts as a failure, if they break the
sheet's rules), drives the bus as a controller would, and learns everything
the target does from the stimulus file, as the chip would from its pins: the
acknowledge bits and the read bytes are the SDA line's level at each rising
edge of SCL it makes, and a stretch is SCL still low after it let go; it waits
for SCL to rise and gives up 30 ms after letting go. Places come from the
sheet's rules as it reads them: the grid of 104 cycles from the first START at
cycle 1000, restarted at the line's rise after every stretch.

--fault changes the waveform in one named way (FAULTS below), to show that
the judge fails what it should. Some names are not faults but waveforms at the
very edge of what the task sheet allows, which must still pass."""
import bisect
import sys

S0, PERIOD, LOW, HIGH = 1000, 104, 56, 48
HD_STA, SU_STO, SU_STA, BUF = 48, 48, 56, 104
SDA, SCL = 0, 1
GIVE_UP = 300_000

FAULTS = {
    "none":       (True,  "ideal: every edge on its place, SDA set 10 cycles after each fall, timeout after 30 ms"),
    "jitter2":    (True,  "every SCL edge and every START/Sr/STOP edge alternately 2 late and 2 early"),
    "late2":      (True,  "every SCL release, so every edge after it, 2 cycles late (until a stretch re-anchors)"),
    "early2":     (True,  "every SCL release 2 cycles early"),
    "lat8":       (True,  "after a stretch, every edge 8 cycles late (the window)"),
    "latm8":      (True,  "after a stretch, every edge 8 cycles early (the window; SCL high 40 after the stretch)"),
    "dat3":       (True,  "SDA changed 3 cycles after each SCL fall (the earliest allowed)"),
    "dat34":      (True,  "SDA changed 34 cycles after each SCL fall (the latest allowed)"),
    "to_min":     (True,  "gives up 25 ms after letting SCL go (the earliest allowed)"),
    "to_max":     (True,  "gives up 35 ms after letting SCL go (the latest allowed)"),
    "pushlate":   (True,  "every rx word pushed only at the end of its transaction (the timeout word on time)"),
    "flipbit":    (False, "the last bit the controller sends in the run inverted"),
    "lsbfirst":   (False, "data bytes written and read least significant bit first"),
    "rwflip":     (False, "the R/W bit of every address byte inverted"),
    "acklast":    (False, "the last byte of a read acknowledged instead of NACKed"),
    "nackall":    (False, "every byte of a read NACKed"),
    "rxwrong":    (False, "the last read byte pushed with bit 0 inverted"),
    "rxmissing":  (False, "the last rx word not pushed"),
    "rxextra":    (False, "one extra rx word, 0, at the end"),
    "status1":    (False, "the done word pushed as 0x0001 instead of 0x0100"),
    "nosr":       (False, "a STOP and a new START where a repeated START was asked"),
    "late3":      (False, "the sixth SCL fall of the run 3 cycles late"),
    "early3":     (False, "the sixth SCL fall of the run 3 cycles early"),
    "period105":  (False, "a clock of 105 cycles: the error adds up"),
    "nosync":     (False, "ignores stretching: clocks on as if SCL had risen"),
    "to_early":   (False, "gives up 1 cycle before 25 ms"),
    "to_late":    (False, "gives up 1 cycle after 35 ms"),
    "to_never":   (False, "never gives up: waits for the stretch to end and carries on"),
    "to_nostop":  (False, "after giving up, does not pull SDA low, so no STOP follows"),
    "dat2":       (False, "SDA changed 2 cycles after each SCL fall"),
    "dat35":      (False, "SDA changed 35 cycles after each SCL fall"),
    "lowshort":   (False, "after a stretch, falls 8 late and releases 2 early: SCL low 46 cycles"),
    "highshort":  (False, "after a stretch, releases 8 late and falls 8 early: SCL high 32 cycles"),
    "hdshort":    (False, "after a stretch, START's SDA fall 8 late and the first SCL fall 1 early: hold 39"),
    "stopearly3": (False, "the first STOP's SDA rise 3 cycles early"),
    "sdaglitch":  (False, "a one-cycle SDA pulse while SCL is high in the 20th clock"),
    "sclglitch":  (False, "a one-cycle SCL low pulse in the high phase of the 20th clock"),
    "startglitch": (False, "SDA pulled low for one cycle at cycle 5, before the first START"),
    "sdalowend":  (False, "SDA left low 100 cycles before the end of the run"),
    "nackgoon":   (False, "after a data byte is not acknowledged, writes the rest of the bytes"),
    "nodiscard":  (False, "after a NACK, does not throw away the transaction's remaining words"),
}


def die(msg):
    sys.stderr.write("ideal_wave: %s\n" % msg)
    sys.exit(3)


class Bus:
    def __init__(self, stim, n):
        self.n = n
        self.ssda = bytearray(n)
        self.sscl = bytearray(n)
        cur, k = 0xFF, 0
        for c in range(n):
            while k < len(stim) and stim[k][0] <= c:
                cur = stim[k][1]
                k += 1
            self.ssda[c] = cur & 1
            self.sscl[c] = (cur >> 1) & 1
        self.ev = {SDA: [(0, 1)], SCL: [(0, 1)]}

    def set(self, pin, c, v):
        bisect.insort(self.ev[pin], (c, v))

    def own(self, pin, c):
        lst = self.ev[pin]
        k = bisect.bisect_right(lst, (c, 2)) - 1
        return lst[k][1]

    def line(self, pin, c):
        return self.own(pin, c) & (self.ssda if pin == SDA else self.sscl)[c]


class Timeout(Exception):
    pass


class Ctl:
    def __init__(self, bus, words, fault):
        self.bus, self.words, self.f = bus, list(words), fault
        self.rx = []
        self.after = False      # a stretch has happened
        self.nfall = 0
        self.nclock = 0
        self.jit = 0
        self.queue = []         # pushlate

    def word(self):
        if not self.words:
            return None
        return self.words.pop(0)

    def off(self, kind):
        f = self.f
        if f == "jitter2":
            self.jit += 1
            return 2 if self.jit % 2 else -2
        if f == "late2" and kind == "rel":
            return 2
        if f == "early2" and kind == "rel":
            return -2
        if self.after:
            if f == "lat8":
                return 8
            if f == "latm8":
                return -8
            if f == "lowshort":
                return {"fall": 8, "rel": -2}.get(kind, 0)
            if f == "highshort":
                return {"fall": -8, "rel": 8}.get(kind, 0)
        return 0

    def push(self, c, w):
        if self.f == "pushlate" and w != 0x0400:
            self.queue.append(w)
        else:
            self.rx.append((c, w))

    def flush(self, c):
        for w in self.queue:
            self.rx.append((c, w))
        self.queue = []

    def dat(self):
        return {"dat3": 3, "dat34": 34, "dat2": 2, "dat35": 35}.get(self.f, 10)

    def clock(self, Fp, value, first=False):
        """One SCL low phase and the rise after it. value: the SDA level to
        drive (1 releases). Returns (SDA at the rise, next fall's place,
        rise's place, actual release cycle)."""
        b = self.bus
        self.nfall += 1
        self.nclock += 1
        Fa = Fp + self.off("fall")
        if first and self.after and self.f == "hdshort":
            Fa = Fp - 1
        if self.nfall == 6 and self.f == "late3":
            Fa += 3
        if self.nfall == 6 and self.f == "early3":
            Fa -= 3
        b.set(SCL, Fa, 0)
        b.set(SDA, Fa + self.dat(), value)
        rp = Fp + LOW
        ra = rp + self.off("rel")
        b.set(SCL, ra, 1)
        if self.f == "nosync":
            R, stretched = ra, False
        else:
            R = ra
            while R < b.n and b.sscl[R] == 0:
                R += 1
            stretched = R > ra
            limit = {"to_min": 250_000, "to_max": 350_000, "to_early": 249_999,
                     "to_late": 350_001, "to_never": 10 ** 9}.get(self.f, GIVE_UP)
            if stretched and R - ra > limit:
                raise Timeout(ra, ra + limit, R)
            if R >= b.n:
                die("SCL never rises")
        sample = b.line(SDA, R)
        if stretched:
            self.after = True
            Rp = R
        else:
            Rp = rp
        if self.nclock == 20 and self.f == "sclglitch":
            b.set(SCL, Rp + 20, 0)
            b.set(SCL, Rp + 21, 1)
        if self.nclock == 20 and self.f == "sdaglitch":
            v = b.own(SDA, Rp)
            b.set(SDA, Rp + 20, 1 - v)
            b.set(SDA, Rp + 21, v)
        nxt = Rp + HIGH + (1 if self.f == "period105" else 0)
        return sample, nxt, Rp, ra

    def run(self):
        b = self.bus
        S, sr = S0, False
        while True:
            h = self.word()
            if h is None:
                break
            if h >> 13:
                die("header word 0x%04x has bits 15..13 set" % h)
            addr, rd, n, rs = h & 0x7F, (h >> 7) & 1, (h >> 8) & 0xF, (h >> 12) & 1
            if n == 0:
                die("header word 0x%04x asks for 0 bytes" % h)
            if not sr:
                b.set(SDA, S + self.off("sda") + (8 if (self.after and self.f == "hdshort") else 0), 0)
            Fp = S + HD_STA
            left = 0 if rd else n
            try:
                wire = (addr << 1) | (rd ^ (1 if self.f == "rwflip" else 0))
                first = True
                for k in range(8):
                    v = (wire >> (7 - k)) & 1
                    _, Fp, _, _ = self.clock(Fp, v, first=first)
                    first = False
                ack, Fp, _, _ = self.clock(Fp, 1)
                status = 0x0100
                if ack:
                    status = 0x0200
                elif rd:
                    for q in range(1, n + 1):
                        byte = 0
                        for k in range(8):
                            s, Fp, Rp, _ = self.clock(Fp, 1)
                            byte = (byte << 1) | s if self.f != "lsbfirst" else byte | (s << k)
                        if self.f == "rxwrong" and q == n:
                            byte ^= 1
                        self.push(Rp + 1, byte)
                        a = 0 if q < n else 1
                        if self.f == "acklast":
                            a = 0
                        if self.f == "nackall":
                            a = 1
                        _, Fp, _, _ = self.clock(Fp, a)
                else:
                    for q in range(1, n + 1):
                        w = self.word()
                        left -= 1
                        if w is None or w >> 8:
                            die("data word %r is missing or has bits 15..8 set" % w)
                        if self.f == "lsbfirst":
                            w = int("{:08b}".format(w)[::-1], 2)
                        for k in range(8):
                            v = (w >> (7 - k)) & 1
                            if self.f == "flipbit" and not self.words and q == n and k == 7 and not rs:
                                v ^= 1
                            _, Fp, _, _ = self.clock(Fp, v)
                        ack, Fp, _, _ = self.clock(Fp, 1)
                        if ack and self.f != "nackgoon":
                            status = 0x0300
                            break
                        if ack:
                            status = 0x0300
                if status != 0x0100 and self.f != "nodiscard":
                    for _ in range(left):
                        self.word()
                stop = not rs or status != 0x0100 or self.f == "nosr"
                if status == 0x0100 and self.f == "status1":
                    status = 0x0001
                if stop:
                    _, Fp, Rp, _ = self.clock(Fp, 0)
                    e = Rp + SU_STO + self.off("sda")
                    if self.f == "stopearly3" and not getattr(self, "stopped", False):
                        e -= 3
                    self.stopped = True
                    b.set(SDA, e, 1)
                    self.push(e, status)
                    self.flush(e)
                    S, sr = Rp + SU_STO + BUF, False
                else:
                    _, Fp, Rp, _ = self.clock(Fp, 1)
                    S = Rp + SU_STA
                    b.set(SDA, S + self.off("sda"), 0)
                    self.push(S, status)
                    self.flush(S)
                    sr = True
            except Timeout as e:
                ra, gave, R = e.args
                self.flush(gave)
                self.push(gave, 0x0400)
                if self.f != "to_nostop":
                    b.set(SDA, gave, 0)
                if self.f != "nodiscard":
                    for _ in range(left if not rd else 0):
                        self.word()
                stopc = R + SU_STO + self.off("sda")
                b.set(SDA, stopc, 1)
                self.flush(stopc)
                self.after = True
                S, sr = R + SU_STO + BUF, False
        if self.f == "rxmissing" and self.rx:
            self.rx.pop()
        if self.f == "rxextra":
            self.rx.append((b.n - 2, 0))
        if self.f == "startglitch":
            b.set(SDA, 5, 0)
            b.set(SDA, 6, 1)
        if self.f == "sdalowend":
            b.set(SDA, b.n - 100, 0)


def frames_of(words):
    """The stand-in's own reading of the TX words: [(addr, read, n, restart, data)]."""
    out, w = [], list(words)
    while w:
        h = w.pop(0)
        rd, n = (h >> 7) & 1, (h >> 8) & 0xF
        data = [] if rd else [w.pop(0) for _ in range(n)]
        out.append((h & 0x7F, bool(rd), n, bool((h >> 12) & 1), data))
    return out


def main(argv):
    fault = "none"
    if len(argv) > 2 and argv[1] == "--fault":
        fault = argv[2]
        argv = argv[:1] + argv[3:]
    if fault not in FAULTS:
        die("unknown fault %s" % fault)
    opts = {}
    k = 3
    while k < len(argv) - 1:
        if argv[k] in ("-tx", "-stimulus", "-cycles"):
            opts[argv[k]] = argv[k + 1]
        k += 2 if argv[k].startswith("-") else 1
    with open(opts["-tx"]) as f:
        words = [int(l, 0) for l in f.read().split()]
    with open(opts["-stimulus"]) as f:
        stim = [(int(a), int(v, 16)) for a, v in (l.split() for l in f if l.strip())]
    n = int(opts["-cycles"])
    bus = Bus(stim, n)
    ctl = Ctl(bus, words, fault)
    ctl.run()
    # merge both pins into the output register's lines
    ev = sorted([(c, SDA, v) for c, v in bus.ev[SDA][1:]] + [(c, SCL, v) for c, v in bus.ev[SCL][1:]])
    cur = {SDA: 1, SCL: 1}
    lines = ["pins 0 ff"]
    last = 0xFF
    k = 0
    while k < len(ev):
        c = ev[k][0]
        while k < len(ev) and ev[k][0] == c:
            cur[ev[k][1]] = ev[k][2]
            k += 1
        v = 0xFC | cur[SDA] | (cur[SCL] << 1)
        if v != last and c < n:
            lines.append("pins %d %02x" % (c, v))
            last = v
    for c, w in sorted(ctl.rx, key=lambda x: x[0]):
        if c < n:
            lines.append("rx %d %d" % (c, w))
    print("\n".join(lines))


if __name__ == "__main__":
    main(sys.argv)
