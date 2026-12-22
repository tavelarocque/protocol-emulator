#!/usr/bin/env python3
"""Replay the scorecard's saved captures through sigrok's stock decoders.

The rules are in docs/scorecard-sigrok-prereg.md and, for batch 2 (round 2's
SPI and i2cSlave captures), the batch 2 entry of the deviation log in
docs/scorecard-sigrok.md. This file follows them.

    python sigrok_replay.py --jobs 6             # batch 1: both passes, write records
    python sigrok_replay.py --batch 2 --jobs 6   # batch 2
    python sigrok_replay.py --audit              # re-audit saved records offline
    python sigrok_replay.py --audit --summary    # and print the report's tables

Run from scorecard/. It reads results/<receiver>/ (round 1) and
results2/<receiver>/ (round 2) and never writes there. Records go in
results-sigrok/<view>/. The run needs sigrok-cli; the audit needs only Python.
"""
import argparse
import hashlib
import json
import os
import subprocess
import sys
import tempfile
from collections import Counter, defaultdict
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent
RESULTS = HERE / "results"
RESULTS2 = HERE / "results2"
OUT = HERE / "results-sigrok"
TIMEOUT = 60

# ---------------------------------------------------------------- decoders

DECODER_FILES = ["can/pd.py", "uart/pd.py", "i2c/pd.py",
                 "usb_signalling/pd.py", "usb_packet/pd.py", "spi/pd.py"]
DECODER_SHA256 = {
    "can/pd.py": "4cd5b39d4e9c4bbafa0c77d79025a5ce6d99d14306362bf94930be41a074e9ff",
    "uart/pd.py": "51a29d0e51f9af21a60bcee2d2fb66410c90e348010ab3ab44898bdc1e97da62",
    "i2c/pd.py": "bd28a545d42d61b2c82688d8a3c056d09af3c968890312159fbc01dc807ea6ba",
    "usb_signalling/pd.py": "91c38c1de1fb3bedaac5c22d380ce8ecdce88d0accba4a1abf19e33207b9f4a9",
    "usb_packet/pd.py": "0768f95149c6d6a0dbf36ca254bfb5c4f9800cccb0602a558d43bbff7cbbf72f",
    "spi/pd.py": "57d988e806614821d8aff561eca2f723f8a789e3b334755e8e97471e47bb212d",
}

# ------------------------------------------------------------------ views

STACKS = {
    "can": ("can:can_rx=0:nominal_bitrate=250000:fast_bitrate=250000:sample_point=75",
            "can=sof:eof:id:ext-id:full-id:ide:reserved-bit:rtr:srr:dlc:crc-sequence:"
            "crc-delimiter:ack-slot:ack-delimiter:data",
            "can=warnings", "can"),
    "uart": ("uart:rx=0:baudrate=250000:data_bits=8:parity=none:stop_bits=1.0:"
             "bit_order=lsb-first:format=hex",
             "uart=rx-data", "uart=rx-warnings:rx-parity-err:rx-break", "uart"),
    "i2c": ("i2c:scl=0:sda=1:address_format=shifted",
            "i2c=start:repeat-start:stop:ack:nack:address-read:address-write:"
            "data-read:data-write",
            "i2c=warnings", "i2c"),
    "usb": ("usb_signalling:dp=0:dm=1:signalling=low-speed,usb_packet:signalling=low-speed",
            "usb_packet=sync-ok:pid:framenum:addr:ep:crc5-ok:data:crc16-ok:packet-out:"
            "packet-in:packet-sof:packet-setup:packet-data0:packet-data1:packet-data2:"
            "packet-mdata:packet-ack:packet-nak:packet-stall:packet-nyet:packet-pre:"
            "packet-err:packet-split:packet-ping:packet-reserved",
            "usb_signalling=error,usb_packet=sync-err:crc5-err:crc16-err:packet-invalid",
            "usb_signalling,usb_packet"),
    "spi": ("spi:clk=0:mosi=1:cs=2:cs_polarity=active-low:cpol=0:cpha=0:"
            "bitorder=msb-first:wordsize=8",
            "spi=mosi-data:mosi-transfer", "spi=warnings", "spi"),
}

CAN_CLEAN = ["Start of frame", "Identifier: 291 (0x123)",
             "Identifier extension bit: standard frame", "Reserved bit 0: 0",
             "Remote transmission request: data frame", "Data length code: 3",
             "Data byte 0: 0x01", "Data byte 1: 0x02", "Data byte 2: 0x03",
             "CRC-15 sequence: 0x1cb9", "CRC delimiter: 1", "ACK slot: NACK",
             "ACK delimiter: 1", "End of frame"]
I2C_CLEAN = ["Start", "Write", "Address write: 2A", "NACK", "Data write: 5A", "NACK",
             "Data write: A5", "NACK", "Stop"]
USB_CLEAN = (["SYNC: 00000001", "PID: DATA0"]
             + ["Databyte: %s" % b for b in "80 06 00 01 00 00 12 00".split()]
             + ["CRC16: 0xF4E0", "DATA0 [ 80 06 00 01 00 00 12 00 ]"])
UART_CLEAN = "54 68 65 20 71 75 69 63 6B 20 62 72 6F 77 6E 20".split()
SPI_CLEAN = ["5A", "A5", "3C", "C3", "5A A5 3C C3"]
I2CS_CLEAN = ["Start", "Write", "Address write: 3C", "NACK", "Data write: 00", "NACK",
              "Data write: 5A", "NACK", "Data write: A5", "NACK", "Stop"]


def bus(lines):
    return [t.replace("NACK", "ACK") for t in lines]


# view: receiver, protocol stack, sample rate, packed bits for channels 0.., clean
# content. A tuple of bits is their OR. Batch 2 views read round 2's records.
VIEWS = {
    "can": dict(rx="can", stack="can", rate=10_000_000, bits=[8], clean=CAN_CLEAN),
    "uart": dict(rx="uart", stack="uart", rate=10_000_000, bits=[0], clean=UART_CLEAN),
    "i2c": dict(rx="i2c", stack="i2c", rate=10_000_000, bits=[1, 8], clean=I2C_CLEAN),
    "usb": dict(rx="usb", stack="usb", rate=12_000_000, bits=[0, 1], clean=USB_CLEAN),
    "can-bus": dict(rx="can", stack="can", rate=10_000_000, bits=[0], clean=bus(CAN_CLEAN)),
    "i2c-bus": dict(rx="i2c", stack="i2c", rate=10_000_000, bits=[1, 0], clean=bus(I2C_CLEAN)),
    "spi": dict(rx="spi", stack="spi", rate=10_000_000, bits=[1, 8, 2], clean=SPI_CLEAN,
                src="results2", family="spi"),
    "i2cslave": dict(rx="i2cslave", stack="i2c", rate=10_000_000, bits=[1, 8],
                     clean=I2CS_CLEAN, src="results2", family="i2c"),
    "i2cslave-bus": dict(rx="i2cslave", stack="i2c", rate=10_000_000, bits=[1, 0],
                         clean=bus(I2CS_CLEAN), src="results2", family="i2c"),
}
PRIMARY = ["can", "uart", "i2c", "usb"]
SECONDARY = ["can-bus", "i2c-bus"]
BATCH2 = ["spi", "i2cslave", "i2cslave-bus"]


def family(view):
    return VIEWS[view].get("family", VIEWS[view]["rx"])


def src(view):
    return HERE / VIEWS[view].get("src", "results") / VIEWS[view]["rx"]


def channel(value, spec):
    if isinstance(spec, tuple):
        return max((value >> b) & 1 for b in spec)
    return (value >> spec) & 1
CLASSES = ["crash or exception", "error annotation", "silent misdecode", "no change"]


def commands(view):
    v = VIEWS[view]
    stack, content, errors, full = STACKS[v["stack"]]
    inp = "binary:numchannels=%d:samplerate=%d" % (len(v["bits"]), v["rate"])
    return {k: ["sigrok-cli", "-i", "IN", "-I", inp, "-P", stack, "-A", a,
                "--protocol-decoder-samplenum"]
            for k, a in (("content", content), ("errors", errors), ("full", full))}


# ------------------------------------------------------------- conversion

def edges(wire, mask, level=None):
    return [t for (_, old), (t, new) in zip(wire, wire[1:])
            if (old ^ new) & mask and (level is None or bool(new & mask) == level)]


def span(view, frame):
    """The decoded span, in chip clocks: [start, end)."""
    wire = frame["wire"]
    assert wire[0][0] == 0 and wire[-1][0] < frame["cycles"]
    if VIEWS[view]["rx"] == "usb":
        hf = edges(wire, 4, False)
        return hf[0], hf[1] + 16
    return 0, frame["cycles"]


def convert(view, frame):
    """One byte per chip clock, channel i in bit i, each level held."""
    bits = VIEWS[view]["bits"]
    start, end = span(view, frame)
    out = bytearray(end - start)
    wire = frame["wire"]
    j, cur = 0, 0
    for k in range(start, end):
        while j < len(wire) and wire[j][0] <= k:
            cur = sum(channel(wire[j][1], b) << i for i, b in enumerate(bits))
            j += 1
        out[k - start] = cur
    return bytes(out), (start, end)


# ---------------------------------------------------------------- running

def env():
    e = dict(os.environ)
    e.pop("SIGROKDECODE_DIR", None)  # stock decoders only
    return e


def call(cmd, path):
    argv = [path if a == "IN" else a for a in cmd]
    try:
        p = subprocess.run(argv, capture_output=True, text=True, timeout=TIMEOUT, env=env())
        return dict(exit=p.returncode, stderr=p.stderr, lines=p.stdout.splitlines(),
                    timed_out=False)
    except subprocess.TimeoutExpired as exc:
        out = exc.stdout.decode() if isinstance(exc.stdout, bytes) else (exc.stdout or "")
        err = exc.stderr.decode() if isinstance(exc.stderr, bytes) else (exc.stderr or "")
        return dict(exit=None, stderr=err, lines=out.splitlines(), timed_out=True)


def replay(view, frame, tmpdir):
    data, (s, e) = convert(view, frame)
    sha = hashlib.sha256(data).hexdigest()
    fd, path = tempfile.mkstemp(suffix=".bin", dir=tmpdir)
    with os.fdopen(fd, "wb") as f:
        f.write(data)
    try:
        calls = {k: call(cmd, path) for k, cmd in commands(view).items()}
    finally:
        os.unlink(path)
    return dict(span=[s, e], input_sha256=sha, calls=calls)


# --------------------------------------------------------- classification

def text(line):
    return line.split(": ", 1)[1] if ": " in line else line


def parse(line):
    """'START-END INSTANCE: TEXT' -> (start, end, instance, text)."""
    head, txt = line.split(": ", 1)
    rng, inst = head.split(" ", 1)
    ss, es = rng.split("-")
    return int(ss), int(es), inst, txt


def crashed(calls):
    for c in calls.values():
        if c["timed_out"] or c["exit"] != 0:
            return True
        if "Traceback" in c["stderr"]:
            return True
        if any(l.startswith("srd:") for l in c["stderr"].splitlines()):
            return True
    return False


USB_FIELDS = ("SYNC: ", "PID: ", "Frame: ", "Address: ", "Endpoint: ", "CRC5: ",
              "Databyte: ", "CRC16: ")


def vanished_frame(rx, content):
    if rx == "can":
        return not any(t.startswith("Identifier: ") for t in content)
    if rx == "uart":
        return not content
    if rx == "i2c":
        return not any(t.startswith("Address") for t in content)
    if rx == "spi":  # no data word (two hex digits)
        return not any(len(t) == 2 for t in content)
    if rx == "usb":  # packet texts are the content lines that are not field texts
        return not any(not t.startswith(USB_FIELDS) for t in content)
    raise ValueError(rx)


def classify(view, run):
    calls = run["calls"]
    content = [text(l) for l in calls["content"]["lines"]]
    if crashed(calls):
        return "crash or exception", False
    if calls["errors"]["lines"]:
        return "error annotation", False
    if content != VIEWS[view]["clean"]:
        return "silent misdecode", vanished_frame(family(view), content)
    return "no change", False


# ----------------------------------------------------------------- regions

def can_fields():
    """Field name of every wire position of the clean CAN frame, and its level."""
    ident, data, crc = 0x123, [1, 2, 3], 0x1cb9
    fields = [("SOF", [0]), ("ID", [(ident >> (10 - k)) & 1 for k in range(11)]),
              ("RTR", [0]), ("IDE", [0]), ("r0", [0]),
              ("DLC", [(3 >> (3 - k)) & 1 for k in range(4)]),
              ("data", [(b >> (7 - k)) & 1 for b in data for k in range(8)]),
              ("CRC", [(crc >> (14 - k)) & 1 for k in range(15)])]
    out, run = [], []
    for name, bits in fields:
        for b in bits:
            out.append((name, b))
            run.append(b)
            if len(run) >= 5 and len(set(run[-5:])) == 1:
                out.append(("stuff", 1 - b))
                run = [1 - b]
    out += [("CRC delimiter", 1), ("ACK slot", 1), ("ACK delimiter", 1)] + [("EOF", 1)] * 7
    return out


def region(rx, pos):
    """(region, sub-label, group) from the pre-registration's region table."""
    if rx == "can":
        sub = can_fields()[pos][0]
        if pos == 0:
            return "SOF", sub, 2
        if pos <= 61:
            return "ID to CRC", sub, 2
        if pos == 63:
            return "ACK slot", sub, 1
        return "delimiters and EOF", sub, 3
    if rx == "uart":
        j = pos % 10
        sub = "char %d" % (pos // 10)
        if j == 0:
            return "start", sub, 3
        if j == 9:
            return "stop", sub, 3
        return "data", sub, 1
    if rx == "i2c":
        sub = (["START"] + ["address"] * 7 + ["R/W", "ACK"] + ["data"] * 8 + ["ACK"]
               + ["data"] * 8 + ["ACK", "STOP"])[pos]
        return sub if sub != "R/W" else "address", sub, 1
    if rx == "spi":
        return "data", "byte %d" % (pos // 8), 1
    if rx == "i2cslave":
        sub = (["START"] + ["address"] * 7 + ["R/W", "ACK"]
               + (["data"] * 8 + ["ACK"]) * 3 + ["STOP"])[pos]
        return sub if sub != "R/W" else "address", sub, 1
    if rx == "usb":
        if pos < 8:
            return "SYNC", "SYNC", 3
        if pos < 16:
            return "PID", "PID", 3
        if pos < 96:
            return "data and CRC16", "data" if pos < 80 else "CRC16", 3
        return "EOP", "EOP SE0" if pos < 98 else "EOP J", 3
    raise ValueError(rx)


def origin(rx, frame, bit=None):
    wire = frame["wire"]
    if rx == "spi":  # as round 2's verify.py: half an SCK period before the first rise
        return edges(wire, 2, True)[0] - bit // 2
    return edges(wire, 4, True)[1] if rx == "usb" else edges(wire, 512)[0]


def level(wire, t, mask):
    v = wire[0][1]
    for u, x in wire:
        if u > t:
            break
        v = x
    return 1 if v & mask else 0


def labels(rx, record, rows):
    """Fault-side facts that need no decoder: hold edge, register comparison."""
    pos = record["position"]
    off = rows[pos]["start"] - rows[0]["start"]
    clean, armed = record["clean"], record["armed"]
    co, ao = origin(rx, clean, record["bit"]), origin(rx, armed, record["bit"])
    t = co + off
    out = {}
    if record["fault"] == "hold":
        before, after = level(clean["wire"], t - 1, 512), level(clean["wire"], t, 512)
        out["edge"] = "rising" if after > before else "falling" if after < before else None
    # The chip's logical register (bit 9), aligned at the origin.
    cr = [u - co for u in edges(clean["wire"], 512)]
    ar = [u - ao for u in edges(armed["wire"], 512)]
    if rx == "usb":  # through DATA0 and its EOP
        n = len(rows) * record["bit"]
        cr = [u for u in cr if 0 <= u < n]
        ar = [u for u in ar if 0 <= u < n]
    out["register_same"] = cr == ar
    if rx == "can":
        if cr == ar:
            out["can"] = None
        else:
            recessive = level(clean["wire"], t + record["bit"] // 2, 512) == 1
            later = [u for u in ar if u > off]
            own = record["fault"] == "flip" and recessive and not later
            out["can"] = "stopped by its own bit" if own else "receiver-influenced"
    return out


# ------------------------------------------------------- group 3 examination

def sample_level(data, sample, ch):
    if 0 <= sample < len(data):
        return (data[sample] >> ch) & 1
    return None


def exam_can(reg_sub, lines, data):
    """CAN: the delimiter or EOF bits the decoder read, at its 75% sample."""
    anns = [parse(l) for l in lines if l.startswith(tuple("0123456789"))]
    anns = [a for a in anns if a[2].startswith("can")]
    bits = [a for a in anns if a[3] in ("0", "1")]
    reads = []
    for ss, es, inst, txt in anns:
        if reg_sub == "CRC delimiter" and txt.startswith("CRC delimiter: "):
            reads.append(("CRC delimiter", [ss + 30]))
        elif reg_sub == "ACK delimiter" and txt.startswith("ACK delimiter: "):
            reads.append(("ACK delimiter", [ss + 30]))
        elif reg_sub == "EOF" and txt == "End of frame":
            before = [b for b in bits if b[0] + 30 <= es]
            reads.append(("EOF", [b[0] + 30 for b in before[-7:]]))
    out = []
    for name, samples in reads:
        lv = [sample_level(data, s, 0) for s in samples]
        dec = [next((b[3] for b in bits if b[0] + 30 == s), None) for s in samples]
        out.append(dict(check=name, samples=samples, levels=lv, decoder_read=dec,
                        rule="recessive (1)", met=all(x == 1 for x in lv)
                        and all(d == "1" for d in dec)))
    return out


def exam_uart(lines, data, clean_starts):
    """UART: start and stop samples (mid-bit) of every frame not at a clean start."""
    anns = [parse(l) for l in lines]
    out = []
    starts = [a for a in anns if a[3] == "Start bit"]
    stops = [a for a in anns if a[3] == "Stop bit"]
    for st in starts:
        s = st[0] + 20
        if s in clean_starts:
            continue
        stop = next((p for p in stops if p[0] > st[0]), None)
        lv = sample_level(data, s, 0)
        item = dict(check="start bit", samples=[s], levels=[lv], rule="low (0)", met=lv == 0)
        out.append(item)
        if stop is not None:
            q = stop[0] + 20
            lq = sample_level(data, q, 0)
            out.append(dict(check="stop bit", samples=[q], levels=[lq], rule="high (1)",
                            met=lq == 1))
    return out


USB_PIDS = {"10000111", "10010110", "10100101", "10110100", "11000011", "11010010",
            "11100001", "11110000", "01001011", "01011010", "01111000", "01101001",
            "00111100", "00011110", "00101101", "00001111"}


def crc16_usb(bits):
    crc = 0xFFFF
    for b in bits:
        crc = (crc >> 1) ^ 0xA001 if (crc & 1) ^ b else crc >> 1
    return crc ^ 0xFFFF


def usb_packets(lines):
    """Packets from usb_signalling's bit, symbol, SOP and EOP annotations."""
    anns = sorted((parse(l) for l in lines if " usb_signalling" in l.split(":", 1)[0]),
                  key=lambda a: a[0])
    packets, cur = [], None
    for ss, es, inst, txt in anns:
        if txt == "SOP":
            cur = dict(start=ss, bits=[], end=None, ending=None)
        elif cur is None:
            continue
        elif txt in ("0", "1"):
            cur["bits"].append((txt, ss, es))
        elif txt in ("EOP", "EOP Error", "Bit stuff error"):
            cur["end"], cur["ending"] = es, txt
            packets.append(cur)
            cur = None
    if cur is not None:
        packets.append(cur)
    return packets


def exam_usb(lines):
    """USB: SYNC, PID, CRC16 and EOP checks, recomputed on the bits the decoder read."""
    out = []
    for p in usb_packets(lines):
        b = "".join(x for x, _, _ in p["bits"])
        sp = lambda i, j: [p["bits"][i][1], p["bits"][j - 1][2]] if len(b) >= j else None
        out.append(dict(check="SYNC", span=sp(0, 8), read=b[:8], rule="00000001",
                        met=b[:8] == "00000001"))
        pid = b[8:16]
        out.append(dict(check="PID", span=sp(8, 16), read=pid, rule="in the PID table",
                        met=pid in USB_PIDS))
        if pid[:2] == "11" and len(b) >= 32:
            body, crc = b[16:-16], b[-16:]
            ok = len(body) % 8 == 0 and crc16_usb([int(x) for x in body]) == sum(
                int(x) << i for i, x in enumerate(crc))
            out.append(dict(check="CRC16", span=[p["bits"][16][1], p["bits"][-1][2]],
                            read="%d data bits, CRC field %s" % (len(body), crc),
                            rule="whole bytes and CRC16 matches", met=ok))
        out.append(dict(check="EOP", span=[p["start"], p["end"]], read=p["ending"],
                        rule="SE0 then J (EOP)", met=p["ending"] == "EOP"))
    return out


def examine(view, record, run, data, clean_run):
    rx = VIEWS[view]["rx"]
    _, sub, _ = region(rx, record["position"])
    lines = run["calls"]["full"]["lines"]
    if rx == "can":
        checks = exam_can(sub, lines, data)
    elif rx == "uart":
        clean_starts = {parse(l)[0] + 20 for l in clean_run["calls"]["full"]["lines"]
                        if l.endswith(": Start bit")}
        # clean and armed spans both start at clock 0; align the clean starts
        shift = origin(rx, record["armed"], record["bit"]) - origin(rx, record["clean"], record["bit"])
        checks = exam_uart(lines, data, {s + shift for s in clean_starts})
    elif rx == "usb":
        checks = exam_usb(lines)
    else:
        return None
    if not checks:
        verdict = "check not read"
    elif all(c["met"] for c in checks):
        verdict = "check not violated"
    else:
        verdict = "check violated, no error printed"
    return dict(checks=checks, verdict=verdict)


# ---------------------------------------------------------------- records

def gate_file(view):
    return next(src(view).glob("gate-*.json"))


def points(view):
    return sorted(p for p in src(view).glob("*-*.json")
                  if p.name.split("-")[0] in ("flip", "hold", "null"))


def jobs_for(view):
    gate = json.loads(gate_file(view).read_text())
    for i, fr in enumerate(gate["frames"]):
        yield ("gate-%02d" % i, "frame", fr)
    for path in points(view):
        rec = json.loads(path.read_text())
        for which in ("clean", "armed", "followup"):
            yield (path.stem, which, rec[which])


def digest(run):
    return hashlib.sha256(json.dumps(run["calls"], sort_keys=True).encode()).hexdigest()


def build_records(view, pass1, pass2):
    """Assemble the record of every gate frame and point of one view."""
    rx = VIEWS[view]["rx"]
    rows = json.loads((src(view) / "plan.json").read_text())
    gate = json.loads(gate_file(view).read_text())
    meta = {k: v for k, v in common(view).items() if k not in ("view", "receiver",
                                                                 "clean_content")}
    recs = {}

    def run_entry(key, which, frame):
        r1, r2 = pass1[(view,) + key], pass2[(view,) + key]
        cls, van = classify(view, r1)
        e = dict(capture=which, span=r1["span"], input_sha256=r1["input_sha256"],
                 calls=r1["calls"], cls=cls, vanished=van,
                 content=[text(l) for l in r1["calls"]["content"]["lines"]],
                 repeat_identical=digest(r1) == digest(r2) and r1["input_sha256"] == r2["input_sha256"],
                 repeat_sha256=digest(r2))
        return e

    for i, fr in enumerate(gate["frames"]):
        name = "gate-%02d" % i
        recs[name] = dict(view=view, receiver=rx, name=name, kind="gate", index=i,
                          **meta, run=run_entry((name, "frame"), "frame", fr))
    for path in points(view):
        rec = json.loads(path.read_text())
        name = path.stem
        reg, sub, grp = region(rx, rec["position"])
        runs = {w: run_entry((name, w), w, rec[w]) for w in ("clean", "armed", "followup")}
        armed = runs["armed"]
        r = dict(view=view, receiver=rx, name=name, kind=rec["fault"],
                 fault=rec["fault"], position=rec["position"], settings=rec["settings"], **meta,
                 region=reg, sub=sub, group=grp, cls=armed["cls"], vanished=armed["vanished"],
                 labels=labels(rx, rec, rows), runs=runs, exam=None)
        if armed["cls"] == "silent misdecode" and grp == 3:
            data, _ = convert(view, rec["armed"])
            r["exam"] = examine(view, rec, armed, data, runs["clean"])
        recs[name] = r
    return recs


def common(view):
    v = VIEWS[view]
    return dict(view=view, receiver=v["rx"], samplerate=v["rate"],
                channels={"channel %d" % i: ("packed bit %d" % b if isinstance(b, int) else
                                             "packed bits %s, ORed" % " and ".join(map(str, b)))
                          for i, b in enumerate(v["bits"])},
                commands={k: " ".join(c) for k, c in commands(view).items()},
                clean_content=v["clean"])


def write_records(view, recs):
    d = OUT / view
    d.mkdir(parents=True, exist_ok=True)
    for old in d.glob("*.json"):
        old.unlink()
    (d / "view.json").write_text(json.dumps(common(view), indent=1) + "\n")
    for name, r in recs.items():
        (d / (name + ".json")).write_text(json.dumps(r, indent=1) + "\n")


# --------------------------------------------------------------- decoders

def decoder_dir():
    p = subprocess.run(["brew", "--prefix", "libsigrokdecode"], capture_output=True, text=True)
    base = Path(p.stdout.strip()).resolve()
    return base / "share" / "libsigrokdecode" / "decoders", base.name


def check_decoders():
    d, version = decoder_dir()  # all six files, batch 1's five and spi/pd.py
    got = {f: hashlib.sha256((d / f).read_bytes()).hexdigest() for f in DECODER_FILES}
    bad = {f: h for f, h in got.items() if h != DECODER_SHA256[f]}
    if bad:
        sys.exit("decoder source differs from the pre-registration: %s" % bad)
    return dict(libsigrokdecode=version, sha256=got,
                note="Paths are under share/libsigrokdecode/decoders/ of the Homebrew "
                     "libsigrokdecode install. They match the pre-registration and, for "
                     "spi/pd.py, the batch 2 entry of the deviation log.")


# -------------------------------------------------------------------- run

def run(args):
    dec = check_decoders()
    OUT.mkdir(exist_ok=True)
    (OUT / "decoders.json").write_text(json.dumps(dec, indent=2) + "\n")
    name = "versions-batch2.json" if args.batch == 2 else "versions.json"
    subprocess.run([sys.executable, str(ROOT / "test" / "tool_versions.py"),
                    str(OUT / name)], check=True)
    views = args.views
    work = [(view,) + j for view in views for j in jobs_for(view)]
    tmp = tempfile.mkdtemp(prefix="sigrok-replay-")
    passes = []
    for n in (1, 2):
        def one(item):
            view, name, which, frame = item
            return (view, name, which), replay(view, frame, tmp)
        with ThreadPoolExecutor(args.jobs) as pool:
            res = dict(pool.map(one, work))
        print("pass %d: %d runs" % (n, len(res)), flush=True)
        passes.append(res)
    os.rmdir(tmp)
    for view in views:
        recs = build_records(view, passes[0], passes[1])
        write_records(view, recs)
        print("%s: %d records" % (view, len(recs)), flush=True)


# ------------------------------------------------------------------ audit

def load(view):
    d = OUT / view
    return {p.stem: json.loads(p.read_text()) for p in sorted(d.glob("*.json"))
            if p.name != "view.json"}


def audit_view(view, check_inputs=True):
    """Re-derive every class, label and control from the saved outputs."""
    rx = VIEWS[view]["rx"]
    recs = load(view)
    rows = json.loads((src(view) / "plan.json").read_text())
    gate = json.loads(gate_file(view).read_text())
    saved = json.loads((OUT / view / "view.json").read_text())
    assert saved == common(view), view
    problems = []
    expected = {"gate-%02d" % i for i in range(len(gate["frames"]))} | {p.stem for p in points(view)}
    assert set(recs) == expected, (view, set(recs) ^ expected)

    def check_run(name, e, frame):
        cls, van = classify(view, e)
        if (cls, van) != (e["cls"], e["vanished"]):
            problems.append("%s %s: class %s/%s saved %s/%s" % (name, e["capture"], cls, van,
                                                                e["cls"], e["vanished"]))
        if e["content"] != [text(l) for l in e["calls"]["content"]["lines"]]:
            problems.append("%s %s: content" % (name, e["capture"]))
        if check_inputs:
            data, sp = convert(view, frame)
            if hashlib.sha256(data).hexdigest() != e["input_sha256"] or list(sp) != e["span"]:
                problems.append("%s %s: input differs" % (name, e["capture"]))
        if (digest(e) == e["repeat_sha256"]) != e["repeat_identical"]:
            problems.append("%s %s: repeat flag" % (name, e["capture"]))

    for i, fr in enumerate(gate["frames"]):
        check_run("gate-%02d" % i, recs["gate-%02d" % i]["run"], fr)
    for path in points(view):
        rec = json.loads(path.read_text())
        r = recs[path.stem]
        for w in ("clean", "armed", "followup"):
            check_run(path.stem, r["runs"][w], rec[w])
        reg = region(rx, rec["position"])
        if (r["region"], r["sub"], r["group"]) != reg:
            problems.append("%s: region" % path.stem)
        if r["labels"] != labels(rx, rec, rows):
            problems.append("%s: labels" % path.stem)
        if r["cls"] != r["runs"]["armed"]["cls"] or r["vanished"] != r["runs"]["armed"]["vanished"]:
            problems.append("%s: class copy" % path.stem)
        want = None
        if r["cls"] == "silent misdecode" and r["group"] == 3:
            data, _ = convert(view, rec["armed"])
            want = examine(view, rec, r["runs"]["armed"], data, r["runs"]["clean"])
        if json.loads(json.dumps(want)) != r["exam"]:
            problems.append("%s: exam" % path.stem)
    return recs, problems


def controls(view, recs):
    """Clean, null and repeat controls. Returns a list of failures."""
    fails = []
    for name, r in recs.items():
        runs = [("frame", r["run"])] if r["kind"] == "gate" else list(r["runs"].items())
        for w, e in runs:
            if not e["repeat_identical"]:
                fails.append((name, w, "repeat differs"))
            if w in ("frame", "clean", "followup"):
                c = e["calls"]
                ok = (all(x["exit"] == 0 and not x["stderr"] and not x["timed_out"]
                          for x in c.values())
                      and not c["errors"]["lines"] and e["content"] == VIEWS[view]["clean"])
                if not ok:
                    fails.append((name, w, "clean control: %s" % e["cls"]))
        if r["kind"] == "null":
            e = r["runs"]["armed"]
            stderr = any(x["stderr"] for x in e["calls"].values())
            if e["cls"] != "no change" or stderr:
                fails.append((name, "armed", "null control: %s" % e["cls"]))
    return fails


def stderr_notes(recs):
    out = []
    for name, r in recs.items():
        runs = [("frame", r["run"])] if r["kind"] == "gate" else list(r["runs"].items())
        for w, e in runs:
            for k, c in e["calls"].items():
                if c["stderr"]:
                    out.append((name, w, k, c["stderr"][:300]))
    return out


def pct(n, d):
    return "%d (%.1f%%)" % (n, 100.0 * n / d) if d else "0"


def summary(view, recs):
    pts = [r for r in recs.values() if r["kind"] in ("flip", "hold")]
    print("\n### %s\n" % view)
    print("| Fault | Region | Counted | Crash | Error | Silent | of which vanished | No change |")
    print("|---|---|---:|---:|---:|---:|---:|---:|")
    order = []
    for r in sorted(pts, key=lambda r: r["position"]):
        if r["region"] not in order:
            order.append(r["region"])
    for fault in ("flip", "hold"):
        tot = Counter()
        for reg in order + ["all"]:
            sel = [r for r in pts if r["fault"] == fault and (reg == "all" or r["region"] == reg)]
            if not sel:
                continue
            c = Counter(r["cls"] for r in sel)
            v = sum(1 for r in sel if r["vanished"])
            print("| %s | %s | %d | %d | %d | %d | %d | %d |" % (
                fault, reg, len(sel), c["crash or exception"], c["error annotation"],
                c["silent misdecode"], v, c["no change"]))
    print("\nSilent misdecodes by group:")
    g = Counter((r["fault"], r["group"]) for r in pts if r["cls"] == "silent misdecode")
    for fault in ("flip", "hold"):
        print("  %s: group 1 %d, group 2 %d, group 3 %d" % (fault, g[(fault, 1)], g[(fault, 2)],
                                                         g[(fault, 3)]))
    nulls = [r for r in recs.values() if r["kind"] == "null"]
    print("nulls: %s" % dict(Counter(r["cls"] for r in nulls)))
    if VIEWS[view]["rx"] == "can":
        lab = [(r["name"], r["labels"]["can"]) for r in recs.values()
               if r["kind"] != "gate" and r["labels"]["can"]]
        print("CAN labels:", lab)
    regs = Counter(r["labels"]["register_same"] for r in recs.values() if r["kind"] != "gate")
    print("register same as clean:", dict(regs))
    for r in pts:
        if r["exam"]:
            print("group 3 exam %s %s: %s" % (r["name"], r["sub"], r["exam"]["verdict"]))
    print("\nPer point (position class vanished sub edge first-differing content):")
    for r in sorted(pts, key=lambda r: (r["fault"], r["position"])):
        clean = VIEWS[view]["clean"]
        cont = r["runs"]["armed"]["content"]
        diff = next((i for i, (a, b) in enumerate(zip(cont, clean)) if a != b),
                    min(len(cont), len(clean)))
        errs = [text(l) for l in r["runs"]["armed"]["calls"]["errors"]["lines"]][:2]
        print("  %s %3d %-18s %-5s %-14s %-7s %s | %s" % (
            r["fault"], r["position"], r["cls"], "V" if r["vanished"] else "", r["sub"],
            r["labels"].get("edge") or "", cont[diff:diff + 3], errs))


def audit(args):
    dec = json.loads((OUT / "decoders.json").read_text())
    assert all(DECODER_SHA256[f] == h for f, h in dec["sha256"].items()), "decoders.json differs"
    bad = False
    for view in args.views:
        recs, problems = audit_view(view, check_inputs=not args.fast)
        fails = controls(view, recs)
        notes = stderr_notes(recs)
        n_runs = sum(1 if r["kind"] == "gate" else 3 for r in recs.values())
        print("%s: %d records, %d runs; audit problems %d; control failures %d; "
              "stderr texts %d" % (view, len(recs), n_runs, len(problems), len(fails),
                                   len(notes)))
        for p in problems[:20]:
            print("  PROBLEM", p)
        for f in fails[:20]:
            print("  CONTROL", f)
        for n in notes[:20]:
            print("  STDERR", n)
        bad |= bool(problems) or bool(fails)
        if args.summary:
            summary(view, recs)
    sys.exit(1 if bad else 0)


def main():
    ap = argparse.ArgumentParser(description=__doc__,
                                 formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--jobs", type=int, default=6)
    ap.add_argument("--batch", type=int, choices=(1, 2), default=1)
    ap.add_argument("--views", nargs="+", choices=list(VIEWS))
    ap.add_argument("--audit", action="store_true", help="re-audit saved records offline")
    ap.add_argument("--fast", action="store_true", help="audit without re-converting inputs")
    ap.add_argument("--summary", action="store_true", help="with --audit, print tables")
    args = ap.parse_args()
    if args.jobs > 6:
        sys.exit("at most 6 workers")
    if not args.views:
        args.views = BATCH2 if args.batch == 2 else PRIMARY + SECONDARY
    if args.batch == 1 and set(args.views) & set(BATCH2) and not args.audit:
        sys.exit("batch 2 views need --batch 2")
    audit(args) if args.audit else run(args)


if __name__ == "__main__":
    main()
