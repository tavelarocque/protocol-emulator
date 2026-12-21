# v2.6 output fault injector: specification (draft 2, 2026-12-18)

Status: built, laid out and signed off as v2.6 (see [`metrics.md`](../metrics.md#v26-the-output-injector)).
This is the draft the RTL was built from; the text below is kept as written.

## Purpose

The injector damages one output pin's waveform at the pads while the firmware runs unchanged. It
is armed by an edge count and fires once. One feature covers three cases:

- **Delay an edge.** Offset 0, length D: the K-th edge reaches the pad D cycles late.
- **Runt glitch.** Offset O, length 1 to a few cycles, in a stable stretch of the waveform.
- **Flip a bit.** Offset O, length equal to one bit time, at a known bit position.

It does not touch any thread, the FIFOs, the CRC, program memory, the scheduler, internal pin
readback or capture. Only the pads see the damage.

## Definitions

- `L(t)`: the architectural pin register (`pin_out`) during cycle t. This is unchanged from v2.5.
- `P(t)`: the new physical pin register, which drives the pads. With the injector off,
  `P(t) = L(t)` for all t, including through reset. Both reset to `0xFF`.
- Target pin `p`. An edge on p at cycle t means `L(t)[p] <> L(t-1)[p]`. A rising edge goes from
  0 to 1, a falling edge from 1 to 0.
- Pads, as in v2.5 but computed from P instead of L:
  - `oe[p] = (mode p = push-pull) or (mode p = open-drain and P[p] = 0)`
  - `out[p] = (mode p = push-pull) and P[p]`
  - An input-mode target therefore shows no effect at the pad, which is allowed.
- Every architectural use of the pins still reads L: thread pin reads (push-pull readback,
  open-drain `L AND ext`), capture (`phys_lines`) and the sampler. An open-drain target still
  sees the damage through the external line, since its readback includes the pad.

## Registers (global, independent of PAIR)

| Addr | Name | Bits | Meaning |
|---|---|---|---|
| 0x65 | INJ_CTRL (r/w) | [2:0] | target pin p |
| | | [4:3] | edge filter: 0 either, 1 rising, 2 falling, 3 either (same as 0) |
| | | [5] | arm: 1 arms (see below), 0 disarms |
| | | [7:6] | reserved, read back as written, no effect |
| | | [15:8] | K, edges to count (1 to 255) |
| 0x66 | INJ_TIME (r/w) | [7:0] | D, window length in cycles (0 to 255) |
| | | [15:8] | O, offset from the K-th edge in cycles (0 to 255) |
| 0x70 | INJ_STATUS (r) | [0] | armed (counting edges, or in the offset or window) |
| | | [1] | window active, `W(t)` (read as P differs from L) |
| | | [2] | fired: the window completed since the last arm |
| | | [3] | overlap: another edge on p after the K-th edge, before the window ended |
| | | [11:4] | edges still to count |

Today 0x65, 0x66 and 0x70 read 0 and ignore writes. Writes to them in v2.5 did nothing, so
v2.6 is bit-identical to v2.5 for any host that never writes them.

## Behaviour

Let `t_a` be the first cycle in which a write of INJ_CTRL takes effect (the register holds the
new value from t_a on).

1. **Arm.** A write with arm = 1 and K >= 1 resets the injector: armed = 1, remaining = K,
   fired = 0, overlap = 0, and any window in progress is cancelled from t_a. A write with
   arm = 0, or with K = 0, disarms: armed = 0, and the window is cancelled from t_a. Fired,
   overlap and the remaining count keep their values when disarming.
2. **Count.** While armed and still counting, each edge on p at cycle `t >= t_a + 1` that
   passes the filter decrements remaining. The edge that takes remaining from 1 to 0 is the
   K-th edge, at cycle `t_e`.
3. **Window.** For `c = t - t_e`, `W(t) = 1` exactly when `O <= c < O + D`. O and D are read
   live, so a write of INJ_TIME takes effect from the cycle after it. Software should not
   write INJ_TIME while armed, but if it does the result is still defined.
4. **Output.**
   - `P(t)[p] = L(t)[p] XOR W(t)`;
   - every other bit of P equals L.
   - At `t_e` with O = 0 and D >= 1, `P(t_e)[p] = L(t_e - 1)[p]`, so the edge is delayed by
     exactly D cycles, provided no other edge falls inside the window.
5. **Finish.** At the first cycle with `c >= O + D`, armed drops to 0 and fired rises to
   1. With D = 0 this happens at `c = O`, and P never differs from L. It is `>=`, not `=`,
   so that a live INJ_TIME write moving the end behind c still closes the window (draft 1
   said `=`, which would have left the injector armed for ever; found in the RTL draft).
   The injector is one-shot: a new arm write is needed to fire again.
6. **Overlap.** Any edge on p (of either direction, filter ignored) at a cycle t with
   `t_e < t < t_e + O + D` sets overlap = 1. Inside the window the inversion follows the
   logical level, so an edge inside the window also reaches the pad inverted. That is the
   defined result, and the overlap flag says it happened.
7. **Mode changes** while armed are allowed. The pads follow the formulas above from cycle to
   cycle.
8. **Reset:** INJ_CTRL = 0, INJ_TIME = 0, disarmed, W = 0, fired = 0, overlap = 0, P = 0xFF.

## Register-level definition (what the proofs pair)

The proofs start from every state of every register, reachable or not, so the next value of
each injector register is fixed here, not only what the pads show.

State: `remaining` (8 bits), `elapsed` (9), `armed`, `after` (the phase after the K-th edge),
`fired`, `overlap`, and `P` (8, reset 0xFF). The others reset to 0.

Each clock, with `L` the pin register, `L'` its next value, `C` and `T` INJ_CTRL and INJ_TIME
as they will be after this edge, and `w` a write of INJ_CTRL landing on this edge:

- `p = C[2:0]`, `K = C[15:8]`, `O = T[15:8]`, `D = T[7:0]`, `end = O + D` (9 bits).
- `e`: an edge on p, `L[p] <> L'[p]`. It passes the filter when the filter is 1 and `L[p] = 0`,
  2 and `L[p] = 1`, or 0 or 3.
- **A write** (`w`): `armed' = C[5] and K <> 0`, `after' = 0`, `elapsed' = 0`, `W' = 0`. When
  arming, `remaining' = K`, `fired' = 0`, `overlap' = 0`; otherwise those three keep.
- **Otherwise, after the K-th edge** (`after = 1`, whatever `armed` holds): `c = elapsed + 1`,
  stopping at 511. `W' = (O <= c < end)`. `overlap' = overlap or (e and c < end)`. If
  `c >= end` the window is done: `armed' = 0`, `after' = 0`, `fired' = 1`, `elapsed' = 0`.
  Otherwise `elapsed' = c` and the rest keep.
- **Otherwise, counting** (`armed = 1`): an edge that passes the filter takes
  `remaining' = remaining - 1`, modulo 256. If remaining was 1 it is the K-th edge: `c = 0`,
  `W' = (O = 0 and D >= 1)`, and either `end = 0` (done at once: `armed' = 0`, `fired' = 1`)
  or `after' = 1`. `elapsed' = 0`.
- **Otherwise** (idle) everything keeps, and `elapsed' = 0`, `W' = 0`.
- `P' = L'` with bit p XORed with `W'`.
- INJ_STATUS is `remaining @ overlap @ fired @ (P <> L) @ armed`, MSB first.

## Implementation notes (RTL)

- It sits in Pe_core next to the pads. `P` is a new 8-bit register loaded with
  `final_pins XOR (W_next << p)`. It is not an XOR after the registers, so the pad cannot
  glitch when L and W change on the same edge.
- The edge for the count is detected on the next-state value: `final_pins[p] <> pin_out[p]`
  and armed. The target-pin selection and the counter's terminal condition are computed
  ahead of time, so no wide compare sits on the `final_pins` path.
- State: the counter (8), the cycle counter c (9), armed, fired, overlap, a phase bit
  (counting or after t_e), and P (8). That is about 29 flops, plus 32 configuration bits.
- Top: registers at 0x65, 0x66 and 0x70 (read-only). 0x70 is not in any thread's bank. The
  read table already covers up to 0x75.

## Reference model and pe_sim

- `model/isa.ml`: a new `Injector` record in the machine, stepped once a cycle after the
  threads, taking (L previous, L next) and producing P. `Isa.pin_out` stays the architectural
  L. A new `Isa.pads` gives P.
- `pe_sim`: a new flag `-inject pin=,edge=,count=,offset=,length=`, armed at cycle 0 (so
  `t_a = 0`). The "pins" lines print P, which equals L when the flag is absent, so every
  existing trace is unchanged. Register access over SPI is modelled in the top-level
  simulation only.
- The census kits are frozen and keep v2.4's pe_sim. This feature is not in any kit.

## Proofs

- `sim/spec_step.ml`: no change.
- `sim/spec_core.ml`: an independently written description of the injector state machine, P
  and the new pad formula. The proof pairs the new registers by name.
- `sim/spec_top.ml`: the three registers, their read-back and the wiring into the core.
- `gl_equiv`: pair the new registers, then rerun the base case and the induction step.
- SRAM equivalence: unchanged, rerun.
- `sim/lockstep.ml`: compare pads (P, oe, out) as well as L, against the model, with random
  arm and time values.
- A legacy-mode check: with 0x65, 0x66 and 0x70 never written, P = L in every reachable state.
  This is a SAT check that the injector registers stay at reset and P tracks L. It catches a
  shared mistake in the RTL and the spec, which equivalence alone would not.

## Planted bugs (new, each must be caught)

1. Fires on the (K-1)-th edge.
2. Fires on the (K+1)-th edge.
3. Edge filter inverted: rising counts as falling.
4. Wrong target: injects on pin p+1.
5. Window one cycle short (D-1).
6. Window one cycle long (D+1).
7. Offset one cycle early (O-1).
8. Counts edges it has itself injected (counts on P, not L).
9. Re-arms itself after firing (not one-shot).
10. Disarm write does not cancel an active window.
11. An open-drain target drives high (oe from L, not P, or out uses P under open-drain).
12. With the injector off, P lags L by one cycle (adds a cycle of latency).
13. Overlap is not set for an edge inside the window.
14. Injection leaks into L (the architectural register sees the damage).

## Tests

- **Model:** directed cases for every rule above; a random lockstep of RTL against the model
  with random K, O, D, filter, pin and mode.
- **cocotb, through SPI:**
  - every pin;
  - both filters;
  - K = 1 and K = 255;
  - D = 0, 1 and 255; O = 0 and 255;
  - an edge inside the window (overlap);
  - disarm mid-window, then re-arm;
  - reset mid-window;
  - an open-drain target;
  - a concurrent unrelated firmware on other pins, checked unchanged.
- **Gate-level:** the cocotb test joins the gate-level suite, and one case joins the 3-corner
  SDF set (it watches for unintended short pulses between clock edges).
- **Demonstration:** an unchanged UART firmware, then the same image with the injector set to
  flip one data bit. sigrok's `uart` decoder, run on the pads, reports the changed byte or a
  frame error, and a disabled-injector run is the control. A second case moves one SPI SCK
  edge.

## Gates (from Tave, 2026-12-18)

- RTL, reference model, proofs and planted bugs green locally by Dec 23.
- The full flow by Dec 26: 3 proofs, all planted bugs, 161 + new gate-level tests, precheck,
  LVS, STA at 3 corners at 40 MHz, plus the 48 MHz MVB check. This needs a layout run, which
  needs Tave's yes to push.
- Otherwise drop the feature and keep the signed-off v2.5 layout.
