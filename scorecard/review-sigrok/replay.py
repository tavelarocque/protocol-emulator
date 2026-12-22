"""Reviewer's independent replay (docs/review-scorecard-sigrok.md).

Own conversion of round 1 and round 2 captures, own command lines typed from
the pre-registration and deviation entry 5, compared with the saved records:
input SHA-256 and, for each of the three calls, exit code, stderr and stdout.

    python3 review-sigrok/replay.py . TMPDIR          # a seeded sample, 188 runs
    ALL=1 python3 review-sigrok/replay.py . TMPDIR    # every capture, 4,473 runs

Run from scorecard/. Needs sigrok-cli 0.7.2 and libsigrokdecode 0.5.3.
"""
import json, os, sys, hashlib, subprocess, tempfile, random, glob
from concurrent.futures import ThreadPoolExecutor

SC = sys.argv[1]   # scorecard/
TMP = sys.argv[2]

# view -> (source dir, channel bits, numch, rate, stack, content, errors, full)
CAN_S = "can:can_rx=0:nominal_bitrate=250000:fast_bitrate=250000:sample_point=75"
CAN_A = ("can=sof:eof:id:ext-id:full-id:ide:reserved-bit:rtr:srr:dlc:crc-sequence:crc-delimiter:"
         "ack-slot:ack-delimiter:data", "can=warnings", "can")
UART_S = "uart:rx=0:baudrate=250000:data_bits=8:parity=none:stop_bits=1.0:bit_order=lsb-first:format=hex"
UART_A = ("uart=rx-data", "uart=rx-warnings:rx-parity-err:rx-break", "uart")
I2C_S = "i2c:scl=0:sda=1:address_format=shifted"
I2C_A = ("i2c=start:repeat-start:stop:ack:nack:address-read:address-write:data-read:data-write",
         "i2c=warnings", "i2c")
USB_S = "usb_signalling:dp=0:dm=1:signalling=low-speed,usb_packet:signalling=low-speed"
USB_A = ("usb_packet=sync-ok:pid:framenum:addr:ep:crc5-ok:data:crc16-ok:packet-out:packet-in:packet-sof:"
         "packet-setup:packet-data0:packet-data1:packet-data2:packet-mdata:packet-ack:packet-nak:"
         "packet-stall:packet-nyet:packet-pre:packet-err:packet-split:packet-ping:packet-reserved",
         "usb_signalling=error,usb_packet=sync-err:crc5-err:crc16-err:packet-invalid",
         "usb_signalling,usb_packet")
SPI_S = "spi:clk=0:mosi=1:cs=2:cs_polarity=active-low:cpol=0:cpha=0:bitorder=msb-first:wordsize=8"
SPI_A = ("spi=mosi-data:mosi-transfer", "spi=warnings", "spi")
V = {
    "can": ("results/can", [8], 10_000_000, CAN_S, CAN_A),
    "can-bus": ("results/can", [0], 10_000_000, CAN_S, CAN_A),
    "uart": ("results/uart", [0], 10_000_000, UART_S, UART_A),
    "i2c": ("results/i2c", [1, 8], 10_000_000, I2C_S, I2C_A),
    "i2c-bus": ("results/i2c", [1, 0], 10_000_000, I2C_S, I2C_A),
    "usb": ("results/usb", [0, 1], 12_000_000, USB_S, USB_A),
    "spi": ("results2/spi", [1, 8, 2], 10_000_000, SPI_S, SPI_A),
    "i2cslave": ("results2/i2cslave", [1, 8], 10_000_000, I2C_S, I2C_A),
    "i2cslave-bus": ("results2/i2cslave", [1, 0], 10_000_000, I2C_S, I2C_A),
}


def to_bytes(view, frame):
    wire, n = frame["wire"], frame["cycles"]
    bits = V[view][1]
    lo, hi = 0, n
    if view == "usb":
        falls = [t for (t0, a), (t, b) in zip(wire, wire[1:]) if (a & 4) and not (b & 4)]
        lo, hi = falls[0], falls[1] + 16
    # expand
    lv = bytearray(n)
    for i, (t, x) in enumerate(wire):
        t2 = wire[i + 1][0] if i + 1 < len(wire) else n
        byte = 0
        for ch, b in enumerate(bits):
            byte |= ((x >> b) & 1) << ch
        lv[t:t2] = bytes([byte]) * (t2 - t)
    return bytes(lv[lo:hi])


def run(view, data):
    _, bits, rate, stack, (ca, ea, fa) = V[view]
    fd, p = tempfile.mkstemp(dir=TMP, suffix=".bin")
    os.write(fd, data); os.close(fd)
    out = {}
    for k, a in (("content", ca), ("errors", ea), ("full", fa)):
        r = subprocess.run(["sigrok-cli", "-i", p, "-I", "binary:numchannels=%d:samplerate=%d" % (len(bits), rate),
                            "-P", stack, "-A", a, "--protocol-decoder-samplenum"],
                           capture_output=True, text=True, timeout=60)
        out[k] = (r.returncode, r.stderr, r.stdout.splitlines())
    os.unlink(p)
    return out


def job(item):
    view, name, which = item
    src = os.path.join(SC, V[view][0], name + ".json")
    rec = json.load(open(src)) if not name.startswith("gate") else None
    if name.startswith("gate"):
        g = json.load(open(glob.glob(os.path.join(SC, V[view][0], "gate-*.json"))[0]))
        frame = g["frames"][int(name.split("-")[1])]
    else:
        frame = rec[which]
    data = to_bytes(view, frame)
    mine = run(view, data)
    saved = json.load(open(os.path.join(SC, "results-sigrok", view, name + ".json")))
    e = saved["run"] if name.startswith("gate") else saved["runs"][which]
    ok_sha = hashlib.sha256(data).hexdigest() == e["input_sha256"]
    diffs = [k for k in mine if (mine[k][0], mine[k][1], mine[k][2]) !=
             (e["calls"][k]["exit"], e["calls"][k]["stderr"], e["calls"][k]["lines"])]
    return view, name, which, ok_sha, diffs, saved.get("cls", "gate")


def main():
    random.seed(20261221)
    items = []
    must = {"uart": ["flip-150", "hold-150", "flip-140", "hold-149", "flip-159", "flip-000"],
            "can": ["flip-003", "flip-006", "flip-010", "flip-011", "flip-012", "flip-013", "flip-014",
                    "flip-015", "flip-063", "flip-065", "hold-026", "flip-000", "hold-000"],
            "usb": ["flip-096", "flip-097", "flip-098", "hold-098"],
            "i2c": ["flip-000", "hold-000", "flip-028", "hold-017"],
            "i2cslave": ["flip-008", "flip-000", "hold-000", "hold-026", "flip-037"],
            "i2cslave-bus": ["flip-008"], "spi": ["hold-002"]}
    per = {"can": 20, "uart": 25, "i2c": 15, "usb": 25, "can-bus": 10, "i2c-bus": 8,
           "spi": 12, "i2cslave": 12, "i2cslave-bus": 6}
    for view, k in per.items():
        names = sorted(os.path.basename(f)[:-5] for f in glob.glob(os.path.join(SC, V[view][0], "*.json"))
                       if os.path.basename(f).split("-")[0] in ("flip", "hold", "null"))
        pick = set(must.get(view, [])) | set(random.sample(names, k))
        for n in sorted(pick):
            items.append((view, n, "armed"))
        items.append((view, random.choice(names), "clean"))
        items.append((view, random.choice(names), "followup"))
        items.append((view, "gate-%02d" % random.randrange(10), "frame"))
    if os.environ.get("ALL"):
        items = []
        for view in V:
            names = sorted(os.path.basename(f)[:-5] for f in glob.glob(os.path.join(SC, V[view][0], "*.json"))
                           if os.path.basename(f).split("-")[0] in ("flip", "hold", "null"))
            items += [(view, n, w) for n in names for w in ("clean", "armed", "followup")]
            items += [(view, "gate-%02d" % i, "frame") for i in range(10)]
    with ThreadPoolExecutor(8) as ex:
        res = list(ex.map(job, items))
    bad = [r for r in res if not r[3] or r[4]]
    armed = [r for r in res if r[2] == "armed"]
    from collections import Counter
    print("runs", len(res), "armed", len(armed), "by view", Counter(r[0] for r in armed))
    print("armed by class", Counter(r[5] for r in armed))
    print("mismatches", bad)


main()
