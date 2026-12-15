# Round 3, Part B: the organiser's judging log

Each hand-in judged by the organiser: kit hashes checked against KIT-hashes3.txt and TASK-hashes3.txt, then the hidden accept.py on seeds 1 to 5, then the programmer's transcript read for any path outside its kit. Times UTC.

## Departures

- **usb_pd, first attempt abandoned.** Launched 2026-12-15 00:51 (task-sheet hash recorded 00:51:40). The session read TASK.md and isa.md, listed its own folder and ran `./pe_sim run -help` once, all inside the kit. At 00:59 it ended on the agent environment's usage quota ("You have reached your Antigravity quota for this period"), before writing any file. The kit afterwards held only TASK.md, isa.md and pe_sim, with TASK.md's hash unchanged. No other programmer was launched. Decision (Tave, 2026-12-14 20:17 Vancouver): a fresh attempt once the quota resets, as a new session with the same brief word for word; the abandoned attempt is not a hand-in and is not counted.

## Main branch during Part B

- **v2.5 merged into main.** Merge commit 6342304 (made 2026-12-15 14:40 UTC), pushed to origin/main together with this entry at 19:21 UTC, on Tave's approval (2026-12-15 12:19 Vancouver). From this push, main carries the four-thread isa.md (SHA-256 e1bef456...), not the isa.md the kits were built from. The Part B kits are unchanged. Checked just before the push, all 16 kit folders under ~/census3-kits (Part A and Part B) hold isa.md 7b73f596... and pe_sim 2897858c..., the hashes recorded in KIT-hashes3.txt (committed in 30a3ea9) before the merge. The merge changed no file under flex/census3. The programmers work only inside their kit and never see the repository, so the frozen kits are what they program against.

## Hand-ins

| Protocol | Result | Length | Words | Runs | Programmer | Notes |
|---|---|---|---|---|---|---|
