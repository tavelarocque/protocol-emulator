"""Score receiver evidence only. No wire decoding or host-side CRC verdict."""
import json
from pathlib import Path
import sys


def verdict(rx, frame, expected):
    data = frame["delivered"]
    if rx == "can":
        error = (frame["ir"] & 128) or frame["ecc"]
    elif rx == "uart":
        error = frame["frame_error"] or frame["overrun_error"]
    elif rx == "usb":
        # Score the device's SIE and EP0 FIFO directly. The host's
        # descriptor readback is retained as a separate diagnostic.
        pids = frame["pids"]
        error = not pids or any(s & 3 for _, s in frame["status"])
        data = [byte for _, byte in frame["fifo"]]
        if data:
            data = (pids[0][1] if pids else None, data)
        expected = (expected["handshake"], expected["request"])
    elif rx == "sbus":
        error = any(e in ("Parity error", "Frame error") for _, _, e in frame["errors"])
    elif rx in ("i2c", "spi", "i2cslave"):
        error = False
    elif rx == "u16550":
        # Overrun, parity, framing or break in any line status read.
        error = any(lsr & 0x1E for _, lsr in frame["lsr"])
    elif rx in ("ueuart", "wbuart"):
        # wbuart: o_parity_err, o_frame_err or o_break in any clock.
        error = frame["rx_error"]
    elif rx == "fpgacan":
        # The core's only signal: it acknowledges a frame or it does not.
        error = not frame["acked"]
    elif rx == "lin":
        # The pre-registered list: UART frame errors, identifier parity,
        # checksum and the decoder's Error state. "Sync is not 0x55" is
        # recorded but is not on that list (docs/scorecard2.md, deviation 11).
        error = any(e != "Sync is not 0x55" for _, _, e in frame["errors"])
    elif rx == "dmx":
        error = bool(frame["errors"])
    else:
        raise ValueError(rx)
    if error:
        return "caught"
    if not data:
        return "missed"
    if data != expected:
        return "silently accepted"
    return "no effect"


def classify(record):
    rx, expected = record["receiver"], record["expected"]
    if verdict(rx, record["clean"], expected) != "no effect":
        raise ValueError("bad baseline")
    if verdict(rx, record["followup"], expected) != "no effect":
        return "receiver hung"
    return verdict(rx, record["armed"], expected)


if __name__ == "__main__":
    for path in sys.argv[1:]:
        record = json.loads(Path(path).read_text())
        outcome = classify(record)
        print(path, outcome)
        if outcome != record["outcome"]:
            raise SystemExit("classification mismatch")
