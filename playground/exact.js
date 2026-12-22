// The exactness check: the reference model compiled to JavaScript (what
// docs/playground.html runs) against the native pe_sim, on the same
// programs, configurations, TX words and stimuli. Every preset of the
// playground runs both ways, once printing the output register and once
// the wire levels (-lines, what the playground draws), and the two outputs
// must be identical line for line. Every example program must also
// assemble to the same words both ways.
//
// Usage: node exact.js pe_js.bc.js pe_sim.exe presets.json EXAMPLES_DIR fault.js
// `dune test` runs it (playground/dune).

"use strict";
const fs = require("fs");
const os = require("os");
const path = require("path");
const { execFileSync } = require("child_process");
const assert = require("node:assert/strict");

const [model, peSim, presetsFile, examples, faultFile] = process.argv.slice(2).map((p) => path.resolve(p));
const faultExample = require(faultFile);
const pe = require(model).peModel;
const presets = JSON.parse(fs.readFileSync(presetsFile, "utf8"));
const dir = fs.mkdtempSync(path.join(os.tmpdir(), "pe-exact-"));
let failures = 0;

function fail(what) {
  failures++;
  console.error("exact.js: " + what);
}

function firstDifference(a, b) {
  const x = a.split("\n"), y = b.split("\n");
  for (let i = 0; i < Math.max(x.length, y.length); i++)
    if (x[i] !== y[i]) return "line " + (i + 1) + ": native " + JSON.stringify(x[i]) + ", JavaScript " + JSON.stringify(y[i]);
  return "none";
}

// Independent settings for pe_sim. As in examples/glitch/glitch.py,
// sbus_case counts the edge to idle at reset before the 31 message edges.
const flips = {
  sbus: ["pin=0,edge=0,count=32,offset=0,length=100", 0x2020, 100, "0x37", "0x3F", "Parity error"],
  can:  ["pin=1,edge=2,count=8,offset=0,length=160", 0x0831, 160, "0x02", "0x06", "CRC error"],
  uart: ["pin=0,edge=0,count=11,offset=0,length=87", 0x0b20, 87, "0x65", "0x6D", ""]
};
function checkFault(p, args) {
  const [inject, ctrl, time, before, after, error] = flips[p.id];
  const f = faultExample(pe, p), damaged = f.run(f.selected, "flip");
  assert.equal(damaged.inject, inject);
  assert.deepEqual(damaged.registers, [ctrl, time]);
  assert.equal(f.clean.verdict.value, before);
  assert.equal(damaged.verdict.value, after);
  assert.equal(damaged.verdict.error, error);
  for (const lines of [false, true]) {
    const native = execFileSync(peSim, args.concat("-inject", inject, lines ? ["-lines"] : []), { encoding: "utf8" });
    const js = lines ? damaged : pe.run({ ...p, lines, inject });
    assert.equal(js.output, native, p.id + ": injected " + (lines ? "lines" : "pins"));
  }
  // Exercise every button and both hold levels. Check every cycle,
  // including the clocks on either side of the selected window.
  const samples = t => {
    const a = new Uint8Array(p.cycles);
    for (const e of t.edges) a.fill(e.level, e.at);
    return a;
  };
  const original = samples(f.clean);
  for (const [i, c] of f.cells.entries()) {
    if (c.offset > 255) {
      assert.throws(() => f.run(i, "flip"), /offset/i);
      continue;
    }
    const flipped = f.run(i, "flip"), expected = original.slice();
    expected.fill(1 - c.level, c.at, c.at + f.period);
    assert.deepEqual(samples(flipped), expected, p.id + " " + c.label);
    assert.equal(f.run(i, String(c.level)).output, f.clean.output);
    assert.equal(f.run(i, String(1 - c.level)).output, flipped.output);
    if (c.label === "Stuff") assert.match(flipped.verdict.error, /Stuff error/);
    if (c.label === "P") assert.equal(flipped.verdict.error, "Parity error");
    if (c.label === "S") assert.equal(flipped.verdict.error, "Start bit error");
    if (c.label.startsWith("T")) assert.equal(flipped.verdict.error, "Stop bit error");
  }
  console.log("exact.js: " + p.id + " injected pins and lines identical, " + before + " to " + after + ", " + (error || "pass"));
}
for (const id of Object.keys(flips)) assert(presets.some(p => p.id === id), "missing " + id);

// The runs.
const coverage = { threads2: [], threads4: [], stimulus: [], long: [], rx: new Set(), firmware: new Set() };
for (const p of presets) {
  const file = (name, text) => { const f = path.join(dir, p.id + "." + name); fs.writeFileSync(f, text); return f; };
  const args = ["run", file("0.s", p.threads[0].source), "-cycles", String(p.cycles), "-inputs", p.inputs, "-bypass", p.bypass];
  if (p.threads[0].config) args.push("-config", p.threads[0].config);
  args.push("-tx", file("0.tx", p.threads[0].tx));
  for (const m of p.modes) args.push("-mode", m);
  if (p.stimulus) args.push("-stimulus", file("stim", p.stimulus));
  for (let k = 1; k < p.threads.length; k++) {
    args.push("-thread" + k, file(k + ".s", p.threads[k].source), "-tx" + k, file(k + ".tx", p.threads[k].tx));
    if (p.threads[k].config) args.push("-config" + k, p.threads[k].config);
  }
  for (const lines of [false, true]) {
    const native = execFileSync(peSim, lines ? args.concat(["-lines"]) : args, { encoding: "utf8", maxBuffer: 1 << 28 });
    const r = pe.run({ threads: p.threads, modes: p.modes, cycles: p.cycles, inputs: p.inputs, stimulus: p.stimulus, bypass: p.bypass, lines });
    if (!r.ok) { fail(p.id + ": JavaScript run failed: " + r.message); continue; }
    const kind = lines ? "-lines" : "pins";
    if (r.output !== native) fail(p.id + " (" + kind + "): outputs differ, first at " + firstDifference(native, r.output));
    else {
      const n = native.split("\n").length - 1;
      console.log("exact.js: " + p.id.padEnd(8) + " " + kind.padEnd(6) + " " + String(p.cycles).padStart(7) + " cycles, " + String(n).padStart(5) + " lines, identical");
    }
    if (native.split("\n").some((l) => l.startsWith("rx"))) coverage.rx.add(p.id);
  }
  if (flips[p.id]) checkFault(p, args);
  if (p.threads.length === 2) coverage.threads2.push(p.id);
  if (p.threads.length === 4) coverage.threads4.push(p.id);
  if (p.stimulus) coverage.stimulus.push(p.id);
  for (const t of p.threads) {
    coverage.firmware.add(t.firmware);
    const words = pe.assemble(t.source);
    if (words.ok && words.words.length >= 100) coverage.long.push(p.id);
  }
}

// What the check must cover, so that dropping a preset cannot quietly
// narrow it.
if (coverage.firmware.size < 10) fail("only " + coverage.firmware.size + " firmware programs compared; at least 10 are required");
if (!coverage.threads2.length) fail("no preset runs two threads");
if (!coverage.threads4.length) fail("no preset runs all four threads");
if (!coverage.stimulus.length) fail("no preset has a stimulus");
if (!coverage.long.length) fail("no preset has a long program (100 words or more)");
if (coverage.rx.size < 3) fail("RX words compared in only " + coverage.rx.size + " presets");

// The assembler on every example program.
let assembled = 0;
const sources = fs.readdirSync(examples).filter((f) => f.endsWith(".s")).map((f) => path.join(examples, f));
sources.push(path.join(examples, "ws2812", "ws2812.s"));
for (const f of sources) {
  const native = execFileSync(peSim, ["asm", f], { encoding: "utf8" });
  const r = pe.assemble(fs.readFileSync(f, "utf8"));
  if (!r.ok) { fail(f + ": JavaScript assembler failed: " + r.message); continue; }
  const js = r.words.map((w) => w + "\n").join("");
  if (js !== native) fail(f + ": assembled words differ, first at " + firstDifference(native, js));
  else assembled++;
}
// And an error, at its line.
const bad = pe.assemble("nop\n  set pins, 1\n  jmp nowhere_at_all\n");
if (bad.ok || bad.line !== 3) fail("an assembly error is not reported at its line: " + JSON.stringify(bad));

fs.rmSync(dir, { recursive: true, force: true });
console.log("exact.js: " + presets.length + " presets (" + coverage.firmware.size + " programs; two threads: " + coverage.threads2.join(", ") +
  "; four threads: " + coverage.threads4.join(", ") +
  "; stimulus: " + coverage.stimulus.join(", ") + "; long: " + coverage.long.join(", ") + "; RX words: " + [...coverage.rx].join(", ") + "), each run both ways; " +
  assembled + " of " + sources.length + " example programs assemble to the same words");
if (failures) { console.error("exact.js: " + failures + " failures"); process.exit(1); }
