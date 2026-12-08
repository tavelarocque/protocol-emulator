(* Prints examples/TIMING.md: for every firmware in model/firmware.ml, how
   long one turn of each of its loops takes, worked out from the program by
   timing/timing.ml. Generated and promoted by examples/dune, so it cannot
   drift from the firmware. *)

open! Core
module Timing = Pe_timing.Timing

let () =
  let rows =
    List.map Pe_model.Firmware.all ~f:(fun (name, source) -> name, Timing.report source)
  in
  let loops = List.concat_map rows ~f:(fun (_, r) -> r) in
  let count f = List.count loops ~f:(fun (_, _, v) -> f v) in
  let fixed = count (function Timing.Fixed _ -> true | _ -> false) in
  let varies = count (function Timing.Varies _ -> true | _ -> false) in
  let not_fixed = count (function Timing.Not_fixed _ -> true | _ -> false) in
  let counted = count (function Timing.Counted _ -> true | _ -> false) in
  print_string
    {|# How long each loop takes

Generated from model/firmware.ml by bin/firmware_timing.ml, with the timing
checker in timing/timing.ml; CI regenerates it and fails if it differs.

An instruction takes one tick plus its delay field, unless it stalls on a
pin or a FIFO, so the time of a path through a program can be read off the
listing. For every label that starts a loop, the checker follows every path
through one turn of the loop and adds up its ticks; a counted loop inside it
(`l: ... jmp x-- l`) takes its counter plus one turns. `x` and `y` are the
registers' values when the turn starts, and a tick is one clock cycle, or
`clkdiv` cycles.

**fixed** means every path through the turn takes that time, whatever
branch the data takes, as long as the FIFOs keep up: that is what makes a
protocol's bit time exact. **varies** lists the times of the paths that
differ (a protocol whose bits differ in length, or a branch that does not
change the line). **not fixed** means a path waits for a pin, or counts a
value the program reads, so its time is set from outside. Counted loops
themselves are listed only in the totals.

A comment `; @period EXPR` on a label's line declares that loop's time, and
`pe_sim asm` then refuses the program if any path disagrees. The checker is
tested against the reference model on 300 random programs (timing.ml).

|};
  printf
    "%d programs, %d loops: %d fixed, %d varying, %d not fixed, and %d counted loops.\n"
    (List.length rows)
    (List.length loops)
    fixed
    varies
    not_fixed
    counted;
  List.iter rows ~f:(fun (name, report) ->
    let shown =
      List.filter report ~f:(fun (_, _, v) ->
        match v with
        | Timing.Counted _ -> false
        | _ -> true)
    in
    if not (List.is_empty shown)
    then (
      printf "\n## %s\n\n| Loop | One turn |\n|---|---|\n" name;
      List.iter shown ~f:(fun (label, _, v) ->
        let what =
          match v with
          | Timing.Fixed t -> sprintf "fixed: %s ticks" (Timing.Lin.to_string t)
          | v -> Timing.describe v
        in
        printf "| `%s` | %s |\n" label what)))
;;
