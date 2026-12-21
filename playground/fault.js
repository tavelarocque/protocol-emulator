// Fixed examples. Only peModel.run drives the pads. The controls choose
// pe_sim -inject arguments from the clean trace, then the checkers read
// both traces on the same bit clock, including a damaged start bit.
"use strict";
function faultExample(model, preset) {
  const can = preset.id === "can", sbus = preset.id === "sbus";
  const pin = preset.pins[0].pin, period = can ? 160 : sbus ? 100 : 87;
  const byte = sbus ? 6 : 1;

  function trace(inject) {
    const r = model.run({ ...preset, lines: true, inject });
    if (!r.ok) throw Error(r.message);
    const edges = [];
    let level;
    for (const line of r.output.split("\n")) {
      const [kind, cycle, value] = line.split(" ");
      if (kind !== "lines") continue;
      const v = (parseInt(value, 16) >> pin) & 1;
      if (v !== level) edges.push({ at: +cycle, level: v });
      level = v;
    }
    return { edges, output: r.output, registers: r.registers };
  }

  const clean = trace();
  // SBUS first drives low at reset. UART has one extra clock between bytes.
  const start = clean.edges[sbus ? 2 : 1].at +
    (can ? 0 : byte * (sbus ? 12 * period : 10 * period + 1));
  const labels = ["S", "D0", "D1", "D2", "D3", "D4", "D5", "D6", "D7",
    ...(sbus ? ["P", "T1", "T2"] : ["T"])];
  const hex = (v, n = 2) => "0x" + v.toString(16).toUpperCase().padStart(n, "0");

  function serial(bits) {
    const b = bits.map(v => sbus ? 1 - v : v);
    const data = b.slice(1, 9);
    const value = data.reduce((a, v, i) => a | (v << i), 0);
    const odd = sbus && (data.reduce((a, v) => a + v, b[9]) & 1);
    const error = b[0] ? "Start bit error" : odd ? "Parity error" :
      b.slice(sbus ? 10 : 9).includes(0) ? "Stop bit error" : "";
    return { value: hex(value), error };
  }

  // Standard CAN data frame, SOF through CRC. Keep the clean wire
  // positions for the zoomed byte, including any intervening stuff bit.
  function checkCan(bits) {
    const body = [], positions = [];
    let last = -1, run = 0, end = Infinity;
    for (const [i, b] of bits.entries()) {
      if (run === 5) {
        if (b === last) return { error: "Stuff error at wire bit " + i };
        last = b;
        run = 1;
      } else {
        run = b === last ? run + 1 : 1;
        last = b;
        positions.push(i);
        body.push(b);
        if (body.length === 19) end = 19 + 8 * number(body.slice(15)) + 15;
      }
      if (body.length === end && run !== 5) {
        let crc = 0;
        for (const bit of body.slice(0, -15)) {
          const feedback = (crc >> 14) ^ bit;
          crc = ((crc << 1) & 0x7fff) ^ (feedback ? 0x4599 : 0);
        }
        const sent = number(body.slice(-15));
        const first = 19 + 8 * byte;
        return {
          positions: positions.slice(first, first + 8),
          value: hex(number(body.slice(first, first + 8))),
          error: crc === sent ? "" : "CRC error",
          detail: "CRC " + hex(sent, 4) + ", computed " + hex(crc, 4)
        };
      }
    }
    return { error: "Incomplete frame" };
  }
  function number(bits) { return bits.reduce((v, b) => 2 * v + b, 0); }

  function read(t) {
    let k = 0;
    // Up to 58 unstuffed bits plus stuffing for the three-byte CAN frame.
    t.bits = Array.from({ length: can ? 73 : labels.length }, (_, i) => {
      const mid = start + i * period + Math.floor(period / 2);
      while (t.edges[k + 1] && t.edges[k + 1].at <= mid) k++;
      return t.edges[k].level;
    });
    t.verdict = can ? checkCan(t.bits) : serial(t.bits);
    return t;
  }
  read(clean);
  if (clean.verdict.error) throw Error(clean.verdict.error);
  let first = 0;
  if (can) {
    const pos = clean.verdict.positions;
    first = pos[0];
    labels.length = 0;
    for (let i = first; i <= pos[7]; i++) {
      labels.push(pos.includes(i) ? "D" + (7 - pos.indexOf(i)) : "Stuff");
    }
  }

  const cells = labels.map((label, i) => {
    const wire = first + i, at = start + wire * period;
    const prior = clean.edges.slice(1).filter(e => e.at <= at);
    const trigger = prior[prior.length - 1], offset = at - trigger.at;
    // As in glitch.can_plan, use the falling-edge filter on a falling
    // CAN trigger. SBUS counts either edge, including the move to idle.
    const edge = can && !trigger.level ? 2 : 0;
    const count = edge ? prior.filter(e => !e.level).length : prior.length;
    if (clean.edges.some(e => e.at > at && e.at < at + period))
      throw Error("The selected bit is not stable");
    return { label, wire, at, edge, count, offset, level: clean.bits[wire] };
  });

  function run(i, mode) {
    const c = cells[i];
    if (c.offset > 255) throw Error("Offset exceeds INJ_TIME");
    // Hold is a request for a level on a stable bit. A zero-length
    // window fires without changing a pad already at that level.
    const length = mode === "flip" || Number(mode) !== c.level ? period : 0;
    const inject = "pin=" + pin + ",edge=" + c.edge + ",count=" + c.count +
      ",offset=" + c.offset + ",length=" + length;
    return { ...read(trace(inject)), inject, length };
  }

  return { clean, cells, period, pin, byte, run, cycles: preset.cycles,
    selected: labels.indexOf(can ? "D2" : "D3") };
}

if (typeof module !== "undefined") module.exports = faultExample;
