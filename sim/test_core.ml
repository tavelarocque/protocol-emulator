(* Differential test: the Hardcaml core against the ISA reference model, on
   random programs. The harness is sim/lockstep.ml.

   Each trial draws a random program for each thread (uniformly random 16-bit words, so
   every encoding including reserved ones gets exercised), a random
   configuration for each of the two threads and a random pin-mode
   assignment, then runs both implementations in lockstep with random pin
   inputs, random host FIFO traffic on both threads, and threads being
   enabled and disabled at random, comparing the full architectural state of
   both threads and the shared pins after every cycle. The two threads run
   from the same memory, so they often execute overlapping code and fight
   over the same pins, which is what tests the composition. *)

open! Core
module Rtl = Pe_hw.Pe_core

let trials = 400
let cycles_per_trial = 300
let run_trial ?coverage ?mutation ~seed ~cycles () =
  Lockstep.run_random ?coverage ?mutation ~seed ~cycles ()
;;

let%test_unit "RTL core matches the ISA model on random programs" =
  for seed = 0 to trials - 1 do
    match run_trial ~seed ~cycles:cycles_per_trial () with
    | None -> ()
    | Some divergence -> raise_s divergence
  done
;;

(* What the random programs actually exercised across the whole run. A
   behaviour with a zero count here is untested, however green the
   differential test is. *)
let%expect_test "coverage of the differential test" =
  let coverage = Lockstep.create_coverage () in
  for seed = 0 to trials - 1 do
    ignore (run_trial ~coverage ~seed ~cycles:cycles_per_trial () : Sexp.t option)
  done;
  let table = coverage.basic in
  let required =
    [ "jmp (always)"; "jmp !x"; "jmp x--"; "jmp !y"; "jmp y--"; "jmp x!=y"
    ; "jmp !osre"; "jmp !isrf"; "wait: condition met"; "wait: stalled"
    ; "wait: stalled, spending timeout budget"; "wait: timed out"; "in pins"
    ; "in x"; "in y"; "in null"; "out pins"; "out x"; "out y"; "out null"; "push"
    ; "push: stalled, RX full"; "pull"; "pull: stalled, TX empty"; "mov to x"
    ; "mov to y"; "mov to pins"; "mov to isr"; "mov to osr"; "mov to null"
    ; "mov to crc"; "mov from crc"
    ; "in: waiting, RX full (autopush)"; "in: filled the ISR and pushed it (autopush)"
    ; "out: waiting for a word (autopull)"; "out: fetched a word (autopull)"
    ; "out: emptied the OSR and refilled it (autopull)"
    ; "mov (reserved -> nop)"; "set pins"; "set x"; "set y"
    ; "set page"; "nop"; "(delay cycle)"; "(side-set driving pins)"
    ; "(thread disabled)"; "(both threads enabled)"
    ; "(program write to a stopped thread)"
    ; "(program write to a running thread: ignored)"
    ; "(held: memory written last cycle)"
    ; "(both threads drive pins in one cycle)"; "(between divider ticks)"
    ; "(chain moved a word)"; "(chain blocked: thread 1 TX full)"
    ; "(buffer played a word)"; "(buffer recorded a word)"; "(buffer: at its end)"
    ; "(buffer: play waits, TX full)"; "(buffer: the chain owns that FIFO)"
    ; "(buffer: no play in the cycle after a write)"
    ; "(sampler: edge accepted)"; "(sampler: edge accepted: carrier found)"
    ; "(sampler: edge ignored)"; "(sampler: bit time without an edge: carried on)"
    ; "(sampler: bit time without an edge: carrier lost)"; "(sampler: bit passed on)"
    ; "(sampler: bit held back before the sync word)"; "(sampler: sync word seen)"
    ; "(sampler: both samples of a cycle are bits)"; "(sampler: a WAIT sees its pulse)"
    ; "(sampler: a WAIT sees no pulse)"; "(sampler: a WAIT looks at its bit)"
    ; "(sampler: an IN takes its bit)"; "(sampler: prescaled: a sample)"
    ; "(sampler: prescaled: a cycle between samples)"
    ; "(sampler: looked at on pins shifted from its input)"
    ; "(sampler: stuff bit taken out)"; "(sampler: a run longer than the stuffing allows)"
    ]
  in
  List.iter required ~f:(fun key ->
    if not (Hashtbl.mem table key) then raise_s [%message "coverage hole" (key : string)]);
  let total = Hashtbl.data table |> List.sum (module Int) ~f:Fn.id in
  Hashtbl.to_alist table
  |> List.sort ~compare:(fun (a, _) (b, _) -> String.compare a b)
  |> List.iter ~f:(fun (key, n) ->
    printf "%-40s %6d  %5.1f%%\n" key n (100. *. Float.of_int n /. Float.of_int total));
  (* The cross bins: combinations that random programs reach rarely or
     never. Coverage closure (test_closure.ml) targets the weak ones. *)
  print_endline "";
  List.iter Lockstep.all_cross_bins ~f:(fun bin ->
    printf "%-50s %6d\n" bin (Hashtbl.find coverage.cross bin |> Option.value ~default:0));
  [%expect {|
    (between divider ticks)                  110538   11.2%
    (both threads drive pins in one cycle)    35503    3.6%
    (both threads enabled)                   104432   10.6%
    (buffer played a word)                     1836    0.2%
    (buffer recorded a word)                    304    0.0%
    (buffer: at its end)                       7453    0.8%
    (buffer: no play in the cycle after a write)    224    0.0%
    (buffer: play waits, TX full)             44381    4.5%
    (buffer: the chain owns that FIFO)         7524    0.8%
    (chain blocked: thread 1 TX full)          5400    0.5%
    (chain moved a word)                        554    0.1%
    (delay cycle)                             82012    8.3%
    (held: memory written last cycle)           265    0.0%
    (program write to a running thread: ignored)   2262    0.2%
    (program write to a stopped thread)        5413    0.6%
    (sampler: a WAIT looks at its bit)        13462    1.4%
    (sampler: a WAIT sees its pulse)            225    0.0%
    (sampler: a WAIT sees no pulse)           11424    1.2%
    (sampler: a run longer than the stuffing allows)    275    0.0%
    (sampler: an IN takes its bit)              395    0.0%
    (sampler: bit held back before the sync word)   1940    0.2%
    (sampler: bit passed on)                   3424    0.3%
    (sampler: bit time without an edge: carried on)   6408    0.7%
    (sampler: bit time without an edge: carrier lost)   1119    0.1%
    (sampler: both samples of a cycle are bits)     19    0.0%
    (sampler: edge accepted)                  11029    1.1%
    (sampler: edge accepted: carrier found)    1433    0.1%
    (sampler: edge ignored)                   32573    3.3%
    (sampler: looked at on pins shifted from its input)   6086    0.6%
    (sampler: prescaled: a cycle between samples)  27594    2.8%
    (sampler: prescaled: a sample)            18365    1.9%
    (sampler: stuff bit taken out)              270    0.0%
    (sampler: sync word seen)                   193    0.0%
    (side-set driving pins)                  152365   15.5%
    (thread disabled)                         32379    3.3%
    add                                         892    0.1%
    add (immediate)                             620    0.1%
    alu (reserved -> nop)                      2953    0.3%
    and                                         789    0.1%
    and (immediate)                             907    0.1%
    in null                                    2316    0.2%
    in pins                                    2045    0.2%
    in x                                       2129    0.2%
    in y                                       2280    0.2%
    in: filled the ISR and pushed it (autopush)   2040    0.2%
    in: waiting, RX full (autopush)            7735    0.8%
    jmp !isrf                                  2203    0.2%
    jmp !osre                                  2728    0.3%
    jmp !x                                     2299    0.2%
    jmp !y                                     2112    0.2%
    jmp (always)                               3062    0.3%
    jmp x!=y                                   2661    0.3%
    jmp x--                                    1866    0.2%
    jmp y--                                    1815    0.2%
    mov (reserved -> nop)                      2763    0.3%
    mov from crc                               1272    0.1%
    mov to crc                                 1152    0.1%
    mov to isr                                 1061    0.1%
    mov to null                                1040    0.1%
    mov to osr                                 1122    0.1%
    mov to pins                                1144    0.1%
    mov to x                                   1168    0.1%
    mov to y                                   1207    0.1%
    nop                                        1311    0.1%
    or                                          640    0.1%
    or (immediate)                              725    0.1%
    out null                                   2148    0.2%
    out pins                                   2275    0.2%
    out x                                      2149    0.2%
    out y                                      2361    0.2%
    out: emptied the OSR and refilled it (autopull)   1861    0.2%
    out: fetched a word (autopull)              546    0.1%
    out: waiting for a word (autopull)        11993    1.2%
    pull                                       5196    0.5%
    pull: stalled, TX empty                   37781    3.8%
    push                                       5364    0.5%
    push: stalled, RX full                    11572    1.2%
    set page                                   2396    0.2%
    set pins                                   3151    0.3%
    set x                                      2712    0.3%
    set y                                      2872    0.3%
    sub                                         667    0.1%
    sub (immediate)                             727    0.1%
    wait: condition met                        8583    0.9%
    wait: stalled                             69884    7.1%
    wait: stalled, spending timeout budget    18251    1.9%
    wait: timed out                            2708    0.3%
    xor                                         805    0.1%
    xor (immediate)                             747    0.1%

    pins: both threads write the same pin                3699
    chain: move into thread 1 TX holding 0                251
    chain: move into thread 1 TX holding 1                 88
    chain: move into thread 1 TX holding 2                 63
    chain: move into thread 1 TX holding 3                152
    chain: move in a cycle thread 1 pulls                   6
    chain: move in a cycle thread 0 pushes                 11
    chain: thread 0 PUSH stalled behind a full chain      548
    divider: timed wait expires on a divided thread       393
    divider: delay counted on a divided thread           8506
    divider: side-set on a divided thread               15430
    enable: disabled during a delay                       184
    enable: disabled during a timed wait                   32
    enable: disabled between divider ticks                193
    side-set: driven during a stall                     40891
    fifo: both threads stalled on FIFOs                  1978
    |}]
;;

(* Test the test: every planted bug must make the RTL diverge from the model
   within the same budget the real test uses. Datapath bugs are planted in
   thread 1 only, so this also shows the second thread is really exercised. The count shows how many
   random programs it took, a rough measure of how hard each bug is to hit. *)
let%expect_test "every planted bug in the core is caught" =
  List.iter Rtl.Mutation.all ~f:(fun mutation ->
    let first_failure =
      List.find (List.init trials ~f:Fn.id) ~f:(fun seed ->
        Option.is_some (run_trial ~mutation ~seed ~cycles:cycles_per_trial ()))
    in
    match first_failure with
    | None -> raise_s [%message "mutant survived" (mutation : Rtl.Mutation.t)]
    | Some seed ->
      printf
        "%-28s caught by program #%d\n"
        (Sexp.to_string (Rtl.Mutation.sexp_of_t mutation))
        (seed + 1));
  [%expect {|
    Xdec_never_decrements        caught by program #7
    Wait_timeout_ignores_budget  caught by program #2
    Delay_field_ignored          caught by program #1
    Set_pins_count_off_by_one    caught by program #2
    Push_not_right_justified     caught by program #1
    Pin_priority_inverted        caught by program #2
    Fetch_port_crossed           caught by program #1
    Chain_ignores_full           caught by program #8
    Push_ignores_in_direction    caught by program #2
    Sync_bypass_inverted         caught by program #1
    Jump_ignores_page            caught by program #2
    Write_lands_while_running    caught by program #1
    No_hold_after_write          caught by program #3
    Autopull_ignores_empty       caught by program #3
    Autopush_ignores_full        caught by program #15
    Crc_ignores_direction        caught by program #10
    Crc_read_keeps_running       caught by program #1
    Play_ignores_full            caught by program #2
    Play_past_end                caught by program #4
    Record_keeps_host_pop        caught by program #28
    Play_after_write             caught by program #7
    Sampler_samples_swapped      caught by program #1
    Sampler_blank_one_short      caught by program #1
    Sampler_passes_before_sync   caught by program #2
    Sampler_keeps_carrier        caught by program #2
    Sampler_pulse_on_wrong_pin   caught by program #1
    Sampler_prescale_one_long    caught by program #1
    Sampler_prescaled_takes_both caught by program #1
    Sampler_shift_ignored        caught by program #1
    Sampler_pulse_not_held       caught by program #6
    Sampler_stuff_one_late       caught by program #1
    Sampler_stuff_drops_any      caught by program #1
    Sampler_stuff_bit_not_counted caught by program #1
    Alu_sub_adds                 caught by program #2
    |}]
;;
