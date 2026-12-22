# Recording checklist (one page)

Follow top to bottom. The words come from [script.md](script.md). If
a number here differs from the README, the README is right.

## 1. Set up (10 min)

- [ ] Run from the repository root, with the virtual environment active:
  `source .venv/bin/activate`, then `eval $(opam env)`.
- [ ] Run these once. Each must finish without an error:
  ```
  dune build
  python3 docs/summary.py --check
  test/third_party/can/repro/run.sh        # must end "All expected results seen."
  git checkout test/third_party/can/repro/out   # puts back the VCDs it re-dated
  python3 docs/video/glitch_take.py        # clean, one PARITY ERROR, clean
  ```
- [ ] Set the display to 1920x1080 (System Settings, Displays), or plan
  to scale the recording to 1080p when exporting.
- [ ] Terminal: dark theme, Menlo or SF Mono at 22 pt, full screen. Type
  `PROMPT='$ '` and then `clear`, so no path shows.
- [ ] Turn on Do Not Disturb. Hide the Dock and the browser's bookmarks.
- [ ] Open `docs/chip.html` in the browser once, so it has loaded before
  you record. Open [issue #18](https://opencores.org/projects/can/issues/18)
  in a second tab.

## 2. Record the live shots (Cmd-Shift-5, Record Entire Screen)

| Shot | Do this | Keep |
|---|---|---|
| 1 | `clear`, then `python3 docs/video/glitch_take.py --pause 2` | from Enter until the third message is shown, about 10 s |
| 3b | In the browser on `docs/chip.html`, press Spin once | one full turn, about 8 s |
| 8b (optional) | Issue #18's tab, scroll slowly to the 2009 date | about 4 s |

If shot 1 fails on camera, use `assets/dark/glitch-terminal.png`. If
the 3D page stutters, use `assets/dark/layout-3d.png`.

## 3. Record the voice (one take per paragraph, quiet room)

Read at a steady pace, with a beat where each paragraph ends.

| Start | Line | Picture |
|---|---|---|
| 0:00 | Same firmware. Same message. Three times. The second time, a hardware injector, separate from the firmware, flips one bit at the pin. sigrok, a decoder I didn't write, catches it. | shot 1 (live) |
| 0:10 | One bit: 0x37 became 0x3F. | `glitch.png` |
| 0:16 | This is my Tiny Tapeout entry: a protocol emulator that can also act as the faulty part. Four small threads read pins, write pins and count clocks. Nothing in the hardware knows UART or CAN. A protocol is a program you load. It's designed for tapeout, and timing closes at 40 megahertz. | `architecture.png`, then shot 3b |
| 0:34 | Is it flexible? I didn't get to pick the protocols. I pre-registered a blind census. AI agents given only a task sheet, the instruction manual and a simulator wrote the programs, and hidden tests, judged by outside decoders, scored them. Twenty-six of the twenty-seven protocols the outside lists chose passed, twenty of them at full wire speed with the chip clocked at or below its forty megahertz limit. Sixty of sixty-two passed overall. | `census.png` |
| 0:52 | Then I aimed the injector at receivers I didn't write: four open-source cores and sigrok's decoders. I published the predictions first. Every reachable bit of one test frame was flipped once and held once. SBUS and USB caught almost everything. UART and I2C have no check on their data, so they passed damaged bytes on without a word. | `scorecard-sbus.png`, `scorecard-usb.png`, `scorecard-uart.png`, about 6 s each |
| 1:12 | Then CAN. The OpenCores controller flagged nearly every flip. But nine times, the next frame came out wrong. Same firmware, one flipped bit, and the clean frame after it was acknowledged, then stored with stale bytes. | `scorecard-can.png`; hold on the red cells |
| 1:30 | The controller forgets to reset one counter when a frame fails. The next frame lands one slot late, and the host reads the old byte. | `can-buffer.png` |
| 1:44 | To rule out my chip, I took it away: frames built from the spec, straight into the controller. Same bug. Someone reported it in 2009. It was never fixed. | `can-repro.png`, then `upstream.png` (or shot 8b) |
| 1:55 | All of this is RTL simulation, every number linked to its evidence. | the README on GitHub, then `end-card.png` |

## 4. Edit

- [ ] Drop in the stills from `docs/video/assets/dark/` (or `light/` if
  the cut goes light; don't mix the two), in the order in the table.
  Every still is already 1920x1080: place it at 100%, with no zoom or
  crop.
- [ ] Cut on the line's start time; a half-second fade between stills is
  enough.
- [ ] Hold `end-card.png` for the last 3 s, with no voice over it.
- [ ] Watch it once, checking every number you hear against the picture.

## 5. Export

- [ ] H.264 MP4, 1920x1080, 30 fps, about 12 Mbit/s.
- [ ] Audio AAC, 48 kHz, 192 kbit/s, peaks around -3 dB.
- [ ] Two minutes or a little under. File name `protocol-emulator.mp4`.

Don't say: "on hardware", "in silicon", "taped out", "fabricated", "runs
at", "discovered", "new bug", "zero-day", "crashed", or that the injector
is "blind". Jane Street has not endorsed any of this.
