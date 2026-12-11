#!/usr/bin/env python3
"""An ideal cJTAG OScan1 probe, as a waveform and a list of rx words: NOT
chip firmware.

This stands in for pe_sim when the judge itself is being checked. It is
called the way accept.py calls the simulator,

    ideal_wave.py [--fault NAME] run ANY.s -tx FILE -stimulus FILE -cycles N [ignored ...]

and prints, in the simulator's format, the chip's outputs ("pins CYCLE XX":
TCKC on P0, the chip's TMSC output on P1, the other bits 1) and the words
it pushes ("rx CYCLE WORD", decimal). The TX words are the task sheet's; it
reads them back into scans in its own way (scans_of below, written apart
from accept.py's tx_words) and exits with an error, which the judge counts
as a failure, if they are not what the sheet says. The TDO bits it pushes
are not taken from the test's scans: it reads them from the stimulus file,
3 cycles after each rising edge of a TDO bit it makes, as the chip would
read the TMSC pin.

It is written apart from accept.py and builds the waveform differently: it
spells the start-up out as a list of TMSC levels and escapes, walks the
host's scans through the TAP's state names, keeps its own count of TCKC
periods, and draws both lines into per-cycle arrays. By default each of
the chip's bits goes out 8 cycles after the falling edge of its period,
and TMSC is released 4 cycles after the falling edge of a TDO bit.

--fault changes the waveform in one named way (FAULTS below), to show that
the judge fails what it should. Some names are not faults but waveforms at
the very edge of what the task sheet allows, which must still pass."""
import sys

FIRST_FALL, PERIOD, HIGH_AT = 1000, 50, 25

# name: (must the judge pass it?, what it is)
FAULTS = {
    "none":       (True,  "ideal: bits out 8 cycles after each fall, TMSC released 4 cycles after a TDO bit's fall, TDO read 3 cycles after its rise"),
    "jitter2":    (True,  "every TCKC edge alternately 2 cycles early and 2 late (the limit)"),
    "late2":      (True,  "every TCKC edge 2 cycles late"),
    "escjit2":    (True,  "escape edges alternately 2 cycles early and 2 late"),
    "setup1":     (True,  "each bit put out in the cycle before TCKC rises (the latest allowed)"),
    "hold1":      (True,  "each bit put out in the cycle after TCKC falls (the earliest allowed)"),
    "release10":  (True,  "TMSC released 10 cycles after a TDO bit's fall (the latest allowed)"),
    "endlow":     (True,  "one more TCKC fall after the last packet, at its place, then TCKC low"),
    "pushlate":   (True,  "every rx word pushed at the very end of the run"),
    "lowglitch":  (True,  "a one-cycle TMSC pulse while TCKC is low, before each of the chip's bits is set"),
    "flipbit":    (False, "the last TDI bit of the last scan inverted"),
    "tdinoinv":   (False, "TDI sent as it is in the nTDI bit, not inverted"),
    "msbfirst":   (False, "TDI shifted, and TDO put together, most significant bit first"),
    "rxwrong":    (False, "the last rx word has its lowest bit inverted"),
    "rxmissing":  (False, "the last rx word is not pushed"),
    "rxextra":    (False, "one extra rx word, 0, after the last"),
    "readatfall": (False, "TDO read just after the fall that starts its bit, before the target drives it"),
    "late3":      (False, "the 60th TCKC period's fall and rise 3 cycles late"),
    "early3":     (False, "the 60th TCKC period's fall and rise 3 cycles early"),
    "period51":   (False, "TCKC periods of 51 cycles: the error adds up"),
    "athigh":     (False, "each bit put out 2 cycles after TCKC rises, while it is high"),
    "atfall":     (False, "each bit put out in the very cycle TCKC falls"),
    "atrise":     (False, "each bit put out in the very cycle TCKC rises"),
    "noreleasel": (False, "TMSC not released for TDO bits: the TMS bit is held through them"),
    "release11":  (False, "TMSC released 11 cycles after a TDO bit's fall"),
    "sel7":       (False, "a selection escape of 7 TMSC edges (1149.7 allows it; the sheet fixes 6)"),
    "reset7":     (False, "a reset escape of 7 TMSC edges, which is a selection escape"),
    "noreset":    (False, "no reset escape and no JScan0 TAP reset: the selection escape comes first"),
    "oacmsb":     (False, "OAC, EC and CP sent most significant bit first"),
    "escedge3":   (False, "the third edge of the selection escape 3 cycles late"),
    "noidle":     (False, "no idle packet after each scan"),
    "pausepath":  (False, "each scan leaves Shift through Exit1, Pause, Exit2 and Update (one packet more)"),
    "irasdr":     (False, "every IR scan sent along the DR path"),
    "shortscan":  (False, "TMS 1 one bit early: one bit fewer shifted"),
    "stray":      (False, "a TMSC pulse while TCKC is high after the last packet"),
    "extraclk":   (False, "one more TCKC period after the last packet"),
    "rx1":        (False, "the rx words pushed by thread 1, with no thread 1 in run_args.txt"),
}


# ------------------------------------------------------------ the host side

def scans_of(words):
    """The task sheet's words back into [(kind, n, tdi)]: a command word
    (bits 15..12: 1 for a DR scan, 2 for an IR scan; bits 5..0: n, 1 to 32;
    bits 11..6: 0), then n TDI bits in ceil(n / 16) words, first bit lowest."""
    out, i = [], 0
    while i < len(words):
        w = words[i]
        kind = {1: "DR", 2: "IR"}.get(w >> 12)
        n = w & 0x3F
        if kind is None or (w >> 6) & 0x3F or not 1 <= n <= 32:
            sys.exit("ideal_wave: %#06x is not a command word" % w)
        nw = (n + 15) // 16
        data = words[i + 1:i + 1 + nw]
        if len(data) != nw:
            sys.exit("ideal_wave: the words end inside a scan")
        tdi = 0
        for k, d in enumerate(data):
            tdi |= d << (16 * k)
        if tdi >> n:
            sys.exit("ideal_wave: TDI word with bits above n set")
        out.append((kind, n, tdi))
        i += 1 + nw
    return out


def read_stimulus(path, cycles):
    """The target's levels on TMSC (P1), one per cycle."""
    changes = []
    with open(path) as f:
        for line in f:
            if line.strip():
                c, v = line.split()
                changes.append((int(c), int(v, 16)))
    lvl, cur, j = [], 1, 0
    for c in range(cycles):
        while j < len(changes) and changes[j][0] <= c:
            cur = (changes[j][1] >> 1) & 1
            j += 1
        lvl.append(cur)
    return lvl


# ---------------------------------------------------------------- the probe

# TAP state names, for walking each scan from Run-Test/Idle.
NEXT = {("RTI", 1): "SDR", ("SDR", 0): "CDR", ("SDR", 1): "SIR", ("SIR", 0): "CIR",
        ("CDR", 0): "ShDR", ("CIR", 0): "ShIR", ("ShDR", 0): "ShDR", ("ShIR", 0): "ShIR",
        ("ShDR", 1): "E1DR", ("ShIR", 1): "E1IR", ("E1DR", 1): "UDR", ("E1IR", 1): "UIR",
        ("E1DR", 0): "PDR", ("E1IR", 0): "PIR", ("PDR", 1): "E2DR", ("PIR", 1): "E2IR",
        ("E2DR", 1): "UDR", ("E2IR", 1): "UIR", ("UDR", 0): "RTI", ("UIR", 0): "RTI",
        ("RTI", 0): "RTI"}


def periods(scans, fault):
    """[(what, value)]: what is "bit" (the chip's TMSC level, value), "esc"
    (value = (level, edges)) or "tdo" (value = None outside Shift, or the
    index of the TDO bit in its scan, counted from 0)."""
    p = []
    reset_edges = 7 if fault == "reset7" else 8
    sel_edges = 7 if fault == "sel7" else 6
    if fault != "noreset":
        p.append(("esc", (1, reset_edges)))
        p += [("bit", 1)] * 5 + [("bit", 0)]
    p.append(("esc", (0, sel_edges)))
    code = "0011" + "0001" + "0000"            # OAC 1100b, EC 1000b, CP 0000b, LSB first
    if fault == "oacmsb":
        code = "1100" + "1000" + "0000"
    p += [("bit", int(c)) for c in code]

    def packet(tdi, tms, tdo):
        ntdi = tdi if fault == "tdinoinv" else 1 - tdi
        p.extend([("bit", ntdi), ("bit", tms), ("tdo", tdo)])

    for _ in range(5):
        packet(0, 1, None)
    packet(0, 0, None)
    for s, (kind, n, tdi) in enumerate(scans):
        if fault == "irasdr":
            kind = "DR"
        state = "RTI"
        tms_seq = [1] if kind == "DR" else [1, 1]
        tms_seq += [0, 0]
        for t in tms_seq:
            packet(0, t, None)
            state = NEXT[(state, t)]
        assert state in ("ShDR", "ShIR")
        bits = [(tdi >> k) & 1 for k in range(n)]
        if fault == "msbfirst":
            bits = bits[::-1]
        if fault == "flipbit" and s == len(scans) - 1:
            bits[-1] ^= 1
        last = n - 2 if fault == "shortscan" and n >= 2 else n - 1
        for k in range(last + 1):
            t = 1 if k == last else 0
            packet(bits[k], t, k)
            state = NEXT[(state, t)]
        path = [0, 1, 1, 0] if fault == "pausepath" else [1, 0]
        for t in path:
            packet(0, t, None)
            state = NEXT[(state, t)]
        assert state == "RTI", state
        if fault != "noidle":
            packet(0, 0, None)
    return p


def waveform(scans, stim, cycles, fault):
    """(TCKC per cycle, the chip's TMSC per cycle, [(cycle, rx word)])."""
    clk = [1] * cycles
    dat = [1] * cycles
    per = periods(scans, fault)
    period = 51 if fault == "period51" else PERIOD
    off = {"setup1": HIGH_AT - 1, "hold1": 1, "atfall": 0, "atrise": HIGH_AT,
           "athigh": HIGH_AT + 2}.get(fault, 8)
    rel = {"release10": 10, "release11": 11}.get(fault, 4)
    edge_no = [0]

    def jit(ideal):
        k = edge_no[0]
        edge_no[0] += 1
        if fault == "jitter2":
            return ideal + (2 if k % 2 else -2)
        if fault == "late2":
            return ideal + 2
        return ideal

    def setlvl(arr, start, value):
        for c in range(max(start, 0), cycles):
            arr[c] = value

    unit = 0
    tdo_bits = {}                 # (scan number, bit index) -> bit read
    reads = []                    # (cycle, bit index in scan, scan number)
    scan_no, prev_tdo_idx = -1, None
    lvl = 1
    for n_p, (what, value) in enumerate(per):
        f_ideal = FIRST_FALL + period * unit
        f = jit(f_ideal)
        r = jit(f_ideal + HIGH_AT)
        if n_p == 60 and fault == "late3":
            f, r = f + 3, r + 3
        if n_p == 60 and fault == "early3":
            f, r = f - 3, r - 3
        setlvl(clk, f, 0)
        setlvl(clk, r, 1)
        if what == "bit":
            if fault == "lowglitch" and n_p > 0:
                dat[f + 3] = 1 - lvl
            lvl = value
            setlvl(dat, f + off, lvl)
        elif what == "esc":
            lvl, edges = value
            setlvl(dat, f + off, lvl)
            for j in range(1, edges + 1):
                e = f_ideal + period * j
                if fault == "escjit2":
                    e += 2 if j % 2 else -2
                if fault == "escedge3" and j == 3 and edges in (6, 7):
                    e += 3
                lvl ^= 1
                setlvl(dat, e, lvl)
            unit += edges
        else:
            if fault != "noreleasel":
                lvl = 1
                setlvl(dat, f + rel, 1)
            if value is not None:
                if value == 0:
                    scan_no += 1
                at = f + 2 if fault == "readatfall" else r + 3
                line = dat[at] & stim[at]
                reads.append((at, value, scan_no, line))
        unit += 1
    end = FIRST_FALL + period * unit
    if fault in ("endlow", "extraclk"):
        setlvl(clk, end, 0)
    if fault == "extraclk":
        setlvl(clk, end + HIGH_AT, 1)
    if fault == "stray":
        r_last = FIRST_FALL + period * (unit - 1) + HIGH_AT
        dat[r_last + 100] = 0

    # Put the TDO bits together into words, as the scans' lengths say.
    rx = []
    by_scan = {}
    for at, idx, s, b in reads:
        by_scan.setdefault(s, []).append((at, idx, b))
    for s in sorted(by_scan):
        bits = by_scan[s]
        n = len(bits)
        word, count, k = 0, 0, 0
        order = range(n - 1, -1, -1) if fault == "msbfirst" else range(n)
        vals = [bits[i][2] for i in order]
        for k in range(n):
            word |= vals[k] << (k % 16)
            if k % 16 == 15 or k == n - 1:
                rx.append((bits[k][0] + 1, word))
                word = 0
    return clk, dat, rx


def main(argv):
    fault = "none"
    if len(argv) > 2 and argv[1] == "--fault":
        fault = argv[2]
        argv = argv[:1] + argv[3:]
    if fault not in FAULTS:
        sys.exit("ideal_wave: unknown fault %r" % fault)
    opts = {}
    i = 3
    while i < len(argv):
        if argv[i] in ("-tx", "-stimulus", "-cycles") and i + 1 < len(argv):
            opts[argv[i]] = argv[i + 1]
            i += 2
        else:
            i += 1
    cycles = int(opts["-cycles"])
    with open(opts["-tx"]) as f:
        words = [int(l, 0) for l in f.read().split()]
    scans = scans_of(words)
    stim = read_stimulus(opts["-stimulus"], cycles)
    clk, dat, rx = waveform(scans, stim, cycles, fault)
    if fault == "rxwrong" and rx:
        rx[-1] = (rx[-1][0], rx[-1][1] ^ 1)
    if fault == "rxmissing" and rx:
        rx = rx[:-1]
    if fault == "rxextra" and rx:
        rx.append((rx[-1][0] + 1, 0))
    if fault == "pushlate":
        rx = [(cycles - 1, w) for _, w in rx]
    events = []
    prev = None
    for c in range(cycles):
        v = 0xFC | (dat[c] << 1) | clk[c]
        if v != prev:
            events.append((c, 0, 0, "pins %d %02x" % (c, v)))
            prev = v
    events += [(c, 1, k, "%s %d %d" % ("rx1" if fault == "rx1" else "rx", c, w))
               for k, (c, w) in enumerate(rx)]
    for _, _, _, text in sorted(events):
        print(text)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
