# ZipCPU rxuart error flags, standalone

Written for the later addition to scorecard round 2
([docs/scorecard2-addendum.md](../../../../docs/scorecard2-addendum.md),
results in
[docs/scorecard2.md](../../../../docs/scorecard2.md#later-addition-zipcpu-rxuart)).
It uses no chip, no firmware and no injector. It drives the vendored files
in `..`, unmodified, with UART characters built from the format: a low
start bit, 8 data bits LSB first, an even parity bit if enabled, one or
two high stop bits, 100 clocks a bit. Each case sends `3A C5 5A` back to
back and then 40 idle bit times. The fault, if any, is on `C5`.

- `tb_rxuart.v` drives `rxuart.v` alone in 8E2 (the scorecard's setting,
  `i_setup` = `4D000064`), 8N1 (`40000064`) and 8E1 (`45000064`). It
  prints every `o_wr` with `o_data` and the three flags in that clock,
  and every rising edge of a flag.
- `tb_wbuart.v` puts the author's bus wrapper `wbuart.v` (with `ufifo.v`
  and `txuart.v`) around the same receiver and reads the RXDATA register
  every clock or every 7 clocks, as software would. RXDATA bit 8 (S) is
  clear when the low byte holds a received byte, bit 9 (P) is the parity
  error, bit 10 (F) the frame error (`doc/src/spec.tex` upstream).
- `run.sh` builds both, writes `out/rxuart.log` and `out/wbuart.log` with
  the tool versions in `out/versions.json`, and exits non-zero if any
  result differs from the expected one. It also checks which scorecard
  cells (`scorecard/results2/wbuart/`) have no flag in any `o_wr` clock.

## What the specification says

`doc/src/spec.tex` in the pinned repository, the port table of `rxuart`:
`o_wr` is "True if a word was received. At this time, o_data, o_break,
o_parity_err, and o_frame_err will also be valid." Its text: "while the
strobe is high, the o_frame_err will indicate whether or not there was a
framing error (i.e., no stop bit), and o_parity_err will indicate whether
or not the parity matched." Of the RXDATA register: "The F and P fields
indicate that a frame error or parity error has been detected. These bits
are not self clearing, but rather are cleared by writing 1's to them."

## Results (RTL simulation of the pinned version)

`rxuart.v` alone:

| Case | Flags | `o_wr` for `C5` | `5A` |
|---|---|---|---|
| 8E2, clean | none | at the second stop bit, flags low | delivered |
| 8E2, parity bit wrong | `o_parity_err` from the parity sample | at the second stop bit, `o_parity_err` high | delivered |
| 8E2, second stop bit low | `o_frame_err` in the `o_wr` clock | at the second stop bit, `o_frame_err` high | lost |
| 8E2, first stop bit low | `o_frame_err` for one clock at the stop sample, no `o_wr` then | 1,607 clocks after the line's last edge, flags low | lost |
| 8N1, stop bit low | `o_frame_err` for one clock, no `o_wr` then | 1,607 clocks after the last edge, flags low | lost |
| 8E1, parity bit wrong | `o_parity_err` for 101 clocks; it clears in the clock `o_wr` is high | after the stop bit, flags low | delivered |

`wbuart.v` (RXDATA as read):

| Case | Every clock | Every 7 clocks |
|---|---|---|
| 8E2, parity bit wrong | `C5` read with P = 1; P stays set | the same |
| 8E2, second stop bit low | one read shows F = 1 with no byte; `C5` read with F = 0 | no read shows F; `C5` read with F = 0 |
| 8E2, first stop bit low | one read shows F = 1 with no byte; `C5` read 16 bit times after the line goes quiet, F = 0 | no read shows F |
| 8E1, parity bit wrong | no read shows P; `C5` read with P = 0 | the same |
| 8E1, stop bit low | one read shows F = 1 | no read shows F |

So, in RTL simulation of the pinned version:

- A character whose first (or only) stop bit is low is delivered with
  `o_wr` 16 bit times after the line goes quiet, with `o_frame_err` low.
  The flag was high for one clock at the stop sample, with no `o_wr`. The
  characters that follow it back to back are lost while the core waits for
  an idle line, which its source intends.
- With one stop bit and parity, `o_parity_err` is low in the `o_wr`
  clock of a character with wrong parity.
- In `wbuart.v`, P is kept only if the parity flag is high in an `o_wr`
  clock, which happens with two stop bits but not with one. F is the live
  one-clock flag, not the kept `r_rx_ferr`, which is assigned but never
  read; a reader sees F only if it reads in that clock.

These differ from the specification quoted above. The receiver does
detect the errors (its flags go high); what does not match is when the
flags are valid relative to `o_wr`, and what RXDATA keeps.

## Upstream

Read only; nothing was posted. [Issue
14](https://github.com/ZipCPU/wbuart32/issues/14), opened on 2026-11-13 by
another user and open on 2026-12-21, reports, at the same commit: the
parity flag cleared before `o_wr` with one stop bit, so RXDATA's P cannot
be set (a comment of 2026-11-23 adds that with two stop bits it does reach
RXDATA); a frame error on the stop bit pulsing for one clock with `rx_stb`
coming later with the flag low; and `r_rx_ferr` never being read. It also
reports a parity polarity difference between `txuart` and `rxuart`, which
this test does not use. The author replied "Investigating ..." the same
day, and on 2026-11-15 said a fix might take a week or two. Upstream
`master` has no commit after the pinned one, and no fork has a change of
its own to this logic in `rxuart.v` or `wbuart.v` (checked 2026-12-21).
What this test adds to the issue: with two stop bits, a frame error on the
second is valid at `o_wr`, though RXDATA still does not keep it, and one
on the first is not.