# Video: three minutes

For Tave to record: the words, the pictures, and the command or page behind
each picture. Nothing here is rendered. Everything shown is simulation,
formal proof or a layout, and the words say so.

## The shots

| # | Time | Picture | Where it comes from |
|---|---|---|---|
| 1 | 0:00 to 0:18 | The README's first screen, then a slow scroll down the protocol table | [README on GitHub](https://github.com/tavelarocque/protocol-emulator#readme), then its [Protocols](../../README.md#protocols) section |
| 2 | 0:18 to 0:40 | The block diagram, full screen | [`docs/img/architecture.svg`](../img/architecture.svg) |
| 3 | 0:40 to 1:02 | The layout in 3D. Spin; Explode; then click Thread 0, Packet buffer and capture, and Pin register and priority in the list | `open docs/chip.html` |
| 4 | 1:02 to 1:30 | The playground. Run the UART preset, change one line, run again; then four protocols at once | `open docs/playground.html#uart`, then `#four` |
| 5 | 1:30 to 2:08 | The terminal: clean, damaged, clean, with sigrok's PARITY ERROR in red. Then the CAN result | `python3 docs/video/glitch_take.py --pause 4`, then `python3 examples/glitch/glitch.py` |
| 6 | 2:08 to 2:41 | A task sheet; its hidden test passing, case by case; then the census table | [`TASK.md`](../../flex/census/usb_power_delivery/TASK.md), the replay below, then [`docs/tour.html#census`](../tour.html) |
| 7 | 2:41 to 3:00 | The table of numbers, then the repository's address | [Verification in one table](../../README.md#verification-in-one-table) |

## The words

About 380, at an unhurried pace. Pause where a paragraph ends.

**1. The problem.** Every piece of electronics speaks some protocol, and
there are hundreds. A chip with UART and SPI built in knows those two, for
ever. Jane Street asked for a small chip that can learn the next one after
it's been made.

**2. The chip.** This is my entry. Inside are four small processors that do
one thing: read pins, write pins, and count clock cycles. Nothing in the
hardware knows what UART or CAN is. A protocol is a program of at most 256
instructions, loaded over SPI. So far it has a hundred of them.

**3. The layout.** This is the version 2.5 layout, from the same tools
that make a Tiny Tapeout chip. The big blocks are memory: one program
memory for each thread, and a packet buffer. Around them are about thirty
thousand logic cells. It's designed for tapeout, and timing closes at
40 megahertz.

**4. The playground.** Here is the UART program, running in a browser on
the model the hardware is checked against. I change one line, so the stop
bit is twice as long, and run it again. New protocol setting, same chip.
And here are four different protocols at once, one on each thread.

**5. The glitch.** Now my favourite part. If you're testing a device, you
also want to send it something broken. Same program, same message, three
times. First, clean. Then I ask the chip to flip one bit on its way out.
sigrok, a decoder I didn't write, reports a parity error in exactly that
byte. Third time, clean again. The program never knew. On a CAN frame, the
same trick breaks the checksum.

**6. The census.** How do you prove a chip is flexible? Not with protocols
you picked yourself. So I published the rules first. The protocols came from
two decoder catalogues I didn't write, and later from my own list, with
public randomness making the draws. Then AI agents that had never seen this
project wrote the programs, from a task sheet and the manual. A hidden test
judged each one. Sixty of sixty-two passed, and both failures are written
up.

**7. Close.** The write-up links every claim to the file behind it. There's
no silicon yet: this is simulation, proof and layout. The code, the tests
and that browser playground are all in the repository. Try it yourself.

## Before recording

```
dune build
python3 docs/video/glitch_take.py      # must end clean, one error, clean
python3 docs/summary.py --check        # the numbers on screen are right
```

- `sigrok-cli` must be installed for shot 5.
- Screen at 1920x1080, browser zoom 125%, terminal text at 20 points or
  more, 100 columns wide, dark background. Hide bookmarks, notifications
  and the shell's prompt path.
- Open every page and run every command once first, so nothing loads on
  camera.

## Shot by shot

**3, the layout.** The page opens with I2C to SPI running. Press Spin, wait
one turn, press Explode, press it again, then click the three blocks. Keep
Fill off (the Fill button), so that the logic shows. This page is v2.5's
layout and has no injector in it, which is why the words name the version.
If v2.6's layout is signed off and the page is rebuilt from it, change "2.5"
to "2.6" and check the cell count against
[`metrics.md`](../metrics.md).

**4, the playground.** In the UART program, find the line near the end

```
stop:   jmp x-- stop
```

and type ` [1]` after it, so that each pass of the loop takes two cycles.
Press Run: the stop bit is now two bit times long, and the gaps between the
characters open up. "Back to the preset" undoes it. Then choose Four at
once, press Run, and press Fit whole run.

**5, the glitch.** `--pause 4` waits four seconds before each message, which
matches the words. It is one run of the reference model, and the red line is
what sigrok said about it; the script stops with an error if sigrok says
anything else. From `glitch.py`, show these two lines:

```
  can_check, clean: data 01 02 03, CRC received 0x1CB9, computed 0x1CB9: CRC right
  can_check, damaged: data 01 06 03, CRC received 0x1CB9, computed 0x428A: CRC error
```

`can_check` is this project's own checker, not sigrok (sigrok prints a CAN
CRC and does not check it), so do not say "an outside decoder" over the CAN
lines. For a waveform in place of the terminal, use
`glitch_take.py --vcd /tmp/glitch.vcd` and open the file in PulseView with
its UART decoder: 100000 baud, even parity, 2 stop bits, RX inverted.

**6, the census.** This replays a program written blind in round 1, USB
Power Delivery, against the hidden test that judged it. It takes about a
second:

```
cp -r flex/census/usb_power_delivery/full /tmp/pd
cp _build/default/bin/pe_sim.exe /tmp/pd/pe_sim
python3 flex/census/usb_power_delivery/hidden/accept.py /tmp/pd 1
```

The last line is `ACCEPT PASS`.

## Words to keep to

- "Designed for tapeout" and "timing closes at 40 megahertz". Never "runs
  at", "taped out" or "fabricated".
- The programs of the census were written by AI agents. Do not say "people"
  or "engineers".
- The competition is Jane Street's; nothing here is endorsed by them.
- If a number changes before the video is recorded, the README is right
  and this page is wrong.
