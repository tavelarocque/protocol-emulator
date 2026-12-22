# Video: two minutes

For Tave to record: the words, the pictures, and the command or file
behind each picture. Everything shown is simulation, formal proof or a
layout, and the words say so. The pictures in [assets/](assets/) are
pre-rendered by [make_assets.py](make_assets.py) from evidence already in
the repository. Each is a 1920x1080 PNG in two versions:
[assets/dark/](assets/dark/), to match the dark terminal of shot 1 (use
these), and [assets/light/](assets/light/), if the cut goes light. The HTML
behind each is in [assets/html/](assets/html/).

On the day, follow the one-page
[recording-checklist.md](recording-checklist.md).

It opens on the glitch and climbs to the CAN finding: the same firmware,
one flipped bit, and a third-party controller stores the next clean frame
wrong.

## Shot list

| # | Time | Picture | Source |
|---|---|---|---|
| 1 | 0:00 to 0:10 | The terminal: clean, damaged, clean, with sigrok's PARITY ERROR in red | Live: `python3 docs/video/glitch_take.py --pause 2`. Fallback: [glitch-terminal.png](assets/dark/glitch-terminal.png) |
| 2 | 0:10 to 0:16 | The flipped bit as a waveform | [glitch.png](assets/dark/glitch.png) |
| 3 | 0:16 to 0:34 | Block diagram, then the layout in 3D: one Spin | [architecture.png](assets/dark/architecture.png), then live `open docs/chip.html` and Spin. Still: [layout-3d.png](assets/dark/layout-3d.png) |
| 4 | 0:34 to 0:52 | The census numbers | [census.png](assets/dark/census.png), from [`docs/tour.html#census`](../tour.html) |
| 5 | 0:52 to 1:12 | Scorecard heatmaps: SBUS, USB, then UART | [scorecard-sbus.png](assets/dark/scorecard-sbus.png), [scorecard-usb.png](assets/dark/scorecard-usb.png), [scorecard-uart.png](assets/dark/scorecard-uart.png) |
| 6 | 1:12 to 1:30 | The CAN heatmap. Hold on the red cells | [scorecard-can.png](assets/dark/scorecard-can.png) |
| 7 | 1:30 to 1:44 | The byte buffer: frame 1 leaves `11` behind, frame 2 lands one slot late | [can-buffer.png](assets/dark/can-buffer.png) |
| 8 | 1:44 to 1:55 | The reproduction: vendored file in red, patched copy in green; then OpenCores issues #18 and #29 | [can-repro.png](assets/dark/can-repro.png), then [upstream.png](assets/dark/upstream.png) (or the live [issue #18](https://opencores.org/projects/can/issues/18)) |
| 9 | 1:55 to 2:00 | The README's first screen, then the claim and the repository's address | [README on GitHub](https://github.com/tavelarocque/protocol-emulator#readme), then [end-card.png](assets/dark/end-card.png) |

## The words

About 320, at a steady pace. Leave a beat where a paragraph ends.

**1. Cold open (0:00).** Same firmware. Same message. Three times. The
second time, a hardware injector, separate from the firmware, flips one
bit at the pin. sigrok, a decoder I didn't write, catches it.

**2. The bit (0:10).** One bit: 0x37 became 0x3F.

**3. The chip (0:16).** This is my Tiny Tapeout entry: a protocol
emulator that can also act as the faulty part. Four small threads read pins, write pins and
count clocks. Nothing in the hardware knows UART or CAN. A protocol is a
program you load. It's designed for tapeout, and timing closes at
40 megahertz.

**4. Flexibility (0:34).** Is it flexible? I didn't get to pick the
protocols. I pre-registered a blind census. AI agents given only a task
sheet, the instruction manual and a simulator wrote the programs, and
hidden tests, judged by outside decoders, scored them. Twenty-six of the
twenty-seven protocols the outside lists chose passed, twenty of them at
full wire speed with the chip clocked at or below its forty megahertz
limit. Sixty of sixty-two passed overall.

**5. The scorecard (0:52).** Then I aimed the injector at receivers I
didn't write: four open-source cores and sigrok's decoders. I published
the predictions first. Every reachable bit of one test frame was flipped once and
held once.
SBUS and USB caught almost everything. UART and I2C have no check on their
data, so they passed damaged bytes on without a word.

**6. CAN (1:12).** Then CAN. The OpenCores controller flagged nearly every
flip. But nine times, the next frame came out wrong. Same
firmware, one flipped bit, and the clean frame after it was acknowledged,
then stored with stale bytes.

**7. Why (1:30).** The controller forgets to reset one counter when a
frame fails. The next frame lands one slot late, and the host reads the
old byte.

**8. Not my chip (1:44).** To rule out my chip, I took it away: frames
built from the spec, straight into the controller. Same bug. Someone
reported it in 2009. It was never fixed.

**9. Close (1:55).** All of this is RTL simulation, every number linked
to its evidence.

## Before recording

```
dune build
python3 docs/video/glitch_take.py            # must end clean, one error, clean
test/third_party/can/repro/run.sh            # vendored file wrong, patched copy right
python3 docs/video/make_assets.py            # re-renders assets/ (needs Chrome; --only NAME for one frame)
python3 docs/summary.py --check              # the numbers on screen are right
```

- `sigrok-cli` and `iverilog` must be installed.
- Screen at 1920x1080, terminal text at 20 points or more, dark
  background. Hide bookmarks, notifications and the shell's prompt path.
- Open every page and run every command once first, so nothing loads on
  camera.
- `run.sh` rewrites the VCDs in `test/third_party/can/repro/out/` with a
  new date line. Restore them with `git checkout` if nothing else changed.

## Shot by shot

**1 and 2, the glitch.** `--pause 2` waits two seconds before each
message, so the three results land under "three times". It is one run of
the reference model, and the red line is what sigrok said about it. The
script stops with an error if sigrok says anything else. The same flip on
the chip's RTL is `test_glitch_sbus`.

**3, the chip.** The 3D page is v2.5's layout and has no injector in it,
so do not linger. Press Spin, let it turn once, and cut.

**5, the scorecard.** The heatmap colours: green caught, orange silently
accepted, red failed follow-up, pale blue no effect. The numbers behind
"almost everything":

- SBUS caught 80 of 80 flips and 40 of 40 holds.
- USB caught 96 of 99 flips and 77 of 78 holds.
- UART silently accepted all 128 data-bit flips.

All of them are in [`docs/scorecard.md`](../scorecard.md).

**6, CAN.**

- "Nearly every flip": all 63 flips from SOF through the CRC delimiter
  raised a bus-error interrupt, and so did the four reachable flips after
  the ACK. Only the flip of the ACK slot, which the receiver drives itself,
  had no effect.
- "Nine of them": nine flips, plus the SOF hold, left the next clean frame
  stored wrong. The scorecard counts these ten as failed follow-ups.
- The controller decided all of this through its own registers. No
  checker of this project's was involved.

**7, why.** The buffer picture is drawn from the reproduction's log
(`out/original.log`), not by hand. The counter is `byte_cnt`, in
`can_bsp.v` lines 1017 to 1032. "One slot late" is the K = 1 case. Other
aborts leave more slots behind; see [`docs/can-finding.md`](../can-finding.md).

**8, not my chip.** The reproduction uses no chip, firmware or injector.
The testbench builds the frames from the CAN 2.0A spec and drives the
controller's RX pin. The patch goes into a copy of the file; the vendored
original is untouched. "Someone reported it in 2009" is OpenCores issue
#18. Issue #29 reported it again in 2013. Both are still open, and
neither patch was applied. Show issue #18's page from a browser; it is
public and needs no sign-in.

## Words to keep to

- "In RTL simulation". Never "on hardware", "in silicon", "on an FPGA",
  "taped out" or "fabricated".
- "Designed for tapeout" and "timing closes at 40 megahertz". Never
  "runs at".
- The injector is separate from the firmware. Do not call it "blind".
- The programs of the census were written by AI agents. Do not say
  "people" or "engineers".
- Say the CAN controller "stored the frame wrong" or "returned stale
  bytes". Do not say it "crashed", or that a car or product is affected.
  It was reported upstream in 2009 and 2013. Never say "discovered",
  "new", "unknown bug" or "zero-day".
- The competition is Jane Street's. Nothing here is endorsed by them.
- If a number changes before the video is recorded, the README is right
  and this page is wrong.
