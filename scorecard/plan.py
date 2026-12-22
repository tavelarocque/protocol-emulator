"""Bit boundaries and injector settings from a clean register and bus trace."""
from bisect import bisect_right
from statistics import mode

BITS = dict(can=40, uart=40, usb=8, i2c=19, sbus=100,
            u16550=100, ueuart=40, fpgacan=40, spi=40, i2cslave=36, lin=104, dmx=40,
            wbuart=100)
PIN = dict(can=1, uart=0, usb=2, i2c=0, sbus=0,
           u16550=0, ueuart=0, fpgacan=1, spi=1, i2cslave=0, lin=0, dmx=0,
           wbuart=0)
ROUND1 = ("can", "uart", "usb", "i2c", "sbus")
ROUND2 = ("u16550", "ueuart", "fpgacan", "spi", "i2cslave", "lin", "dmx")
# Added to round 2 after its results were known (docs/scorecard2-addendum.md).
# Records in results2/, run on its own.
ADDENDUM = ("wbuart",)
# Round 2 receivers that reuse a round 1 frame and its positions.
FRAME = dict(u16550="sbus", ueuart="uart", fpgacan="can", wbuart="sbus")
# Characters swept after the break and mark, for the DMX512 engine.
CHARACTERS = dict(lin=7, dmx=5)
# Thread clock divider of the I2C controller.
I2C_DIV = dict(i2c=1, i2cslave=2)
FAULTS = ("null", "flip", "hold")


def edges(wire, mask, level=None):
    return [t for (_, old), (t, new) in zip(wire, wire[1:])
            if (old ^ new) & mask and (level is None or bool(new & mask) == level)]


def boundaries(rx, wire, bit):
    reg = edges(wire, 512)
    start = reg[0]
    rx = FRAME.get(rx, rx)
    if rx in CHARACTERS:
        # Break (falling edge), mark after break (rising), then characters
        # of a start bit, 8 data and 2 stop bits; each starts with a falling
        # edge, at least 11 bit times after the one before.
        falls = edges(wire, 512, False)
        assert falls[0] == reg[0] and reg[1] < falls[1] == reg[2]
        starts = [reg[2]]
        while len(starts) < CHARACTERS[rx]:
            starts.append(next(t for t in falls if t >= starts[-1] + 11 * bit))
        return [t + j * bit for t in starts for j in range(11)]
    if rx == "spi":
        # MOSI is set one thread tick (half an SCK period) before the SCK
        # rise that samples it.
        rises = edges(wire, 2, True)
        assert len(rises) == 32
        starts = [t - bit // 2 for t in rises]
        inside = [t for t in reg if starts[0] <= t <= starts[-1]]
        assert set(inside) <= set(starts), (inside, starts)
        return starts
    if rx == "can":
        # The clean receiver asserts its ACK a few clocks after the
        # nominal slot boundary. ACK + delimiter + seven EOF bits.
        ack, release = edges(wire, 2)
        assert release - ack == bit
        count = round((ack - start) / bit) + 9
    elif rx == "uart":
        # The transmitter has a one-clock PULL after each stop bit.
        starts = [start + n * (10 * bit + 1) for n in range(16)]
        assert set(starts) <= set(reg)
        return [t + j * bit for t in starts for j in range(10)]
    elif rx == "usb":
        # Only the second host packet, including both SE0 bits and J.
        start = edges(wire, 4, True)[1]
        end = edges(wire, 4, False)[1]
        count, remainder = divmod(end - start, bit)
        assert remainder == 0 and end - 3 * bit in edges(wire, 16, True)
    elif rx in ("i2c", "i2cslave"):
        # H=4. OUT, MOV, five JMP cycles, then SET releases SCL, each one
        # thread tick (I2C_DIV clocks). The long low times while waiting
        # for new FIFO words are idle.
        rises = edges(wire, 2, True)
        lead = 7 * I2C_DIV[rx]
        n = 9 * (3 if rx == "i2c" else 4)  # address and data bytes, each with its ACK
        assert len(rises) == n + 1 and mode(b - a for a, b in zip(rises, rises[1:])) == bit
        starts = [start] + [t - lead for t in rises[:n]] + [reg[-1]]
        assert set(reg) - set(starts) == {rises[-1] - lead}  # prepare STOP
        return starts
    elif rx == "sbus":
        count = 96
    else:
        raise ValueError(rx)
    return [start + j * bit for j in range(count)]


def plan(rx, frame, bit):
    wire = frame["wire"]
    reg = edges(wire, 512)
    hold_edges = set(reg if rx == "usb" else edges(wire, 1))
    assert all((v >> 9) == (v >> 8 & 1) for _, v in wire)
    rows = []
    for position, t in enumerate(boundaries(rx, wire, bit)):
        k = bisect_right(reg, t)
        offset = t - reg[k - 1]
        row = dict(position=position, start=t)
        for fault, d in zip(FAULTS, (0, bit, round(bit * 0.6))):
            if fault == "hold" and t not in hold_edges:
                cell = "no edge"
            elif (fault == "hold" and offset) or not 1 <= k <= 255 or offset > 255 or d > 255:
                # K = 0 (no edge of the pin before the bit) cannot be armed.
                cell = "unreachable"
            else:
                if k < len(reg) and reg[k] < t + d:
                    raise ValueError(f"{rx} {position} {fault} would overlap")
                cell = dict(pin=PIN[rx], edge=0, count=k, offset=offset, length=d)
            row[fault] = cell
        rows.append(row)
    return rows


def select(rx, rows, full=False):
    for fault, n in zip(FAULTS, (5, 3, 3)):
        eligible = [row["position"] for row in rows if isinstance(row[fault], dict)]
        if not full:
            eligible = [eligible[round((len(eligible) - 1) * i / (n - 1))] for i in range(n)]
            if rx == "usb" and fault == "hold":
                # Keep the original smoke positions and cover the VO return to J.
                eligible = sorted(set(eligible) | {0, 47, 91, 98})
            if rx == "i2c" and fault == "flip":
                # Also exercise a write becoming a read (clock stretch).
                eligible.insert(1, 8)
        for pos in eligible:
            yield fault, pos


def check_window(frame, settings):
    """Independently compare the whole observed pad/register delta to K/O/D."""
    wire = frame["wire"]
    start = edges(wire, 512)[settings["count"] - 1] + settings["offset"]
    end = start + settings["length"]
    delta = [t for (u, old), (t, new) in zip(wire, wire[1:])
             if ((old ^ new) >> 8) in (1, 2)]
    assert delta == ([start, end] if start != end else []), (settings, delta)
    return start
