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
    ; "set page"; "alu xor"; "alu and"; "alu or"; "alu not"; "nop"
    ; "(delay cycle)"; "(side-set driving pins)"
    ; "(thread disabled)"; "(both threads enabled)"
    ; "(program write to a stopped thread)"
    ; "(program write to a running thread: ignored)"
    ; "(held: memory written last cycle)"
    ; "(both threads drive pins in one cycle)"; "(between divider ticks)"
    ; "(chain moved a word)"; "(chain blocked: thread 1 TX full)"
    ; "(buffer played a word)"; "(buffer recorded a word)"; "(buffer: capture active)"
    ; "(buffer: at its end)"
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
    (between divider ticks)                   57862    9.1%
    (both threads drive pins in one cycle)    11294    1.8%
    (both threads enabled)                   103121   16.2%
    (buffer played a word)                     1815    0.3%
    (buffer recorded a word)                    257    0.0%
    (buffer: at its end)                       9821    1.5%
    (buffer: capture active)                   7124    1.1%
    (buffer: no play in the cycle after a write)    318    0.1%
    (buffer: play waits, TX full)             46628    7.3%
    (buffer: the chain owns that FIFO)        13158    2.1%
    (chain blocked: thread 1 TX full)          4110    0.6%
    (chain moved a word)                        346    0.1%
    (delay cycle)                             38515    6.1%
    (held: memory written last cycle)           138    0.0%
    (program write to a running thread: ignored)   1106    0.2%
    (program write to a stopped thread)        2913    0.5%
    (sampler: a WAIT looks at its bit)         5599    0.9%
    (sampler: a WAIT sees its pulse)             96    0.0%
    (sampler: a WAIT sees no pulse)            4354    0.7%
    (sampler: a run longer than the stuffing allows)    343    0.1%
    (sampler: an IN takes its bit)              345    0.1%
    (sampler: bit held back before the sync word)   2083    0.3%
    (sampler: bit passed on)                   3879    0.6%
    (sampler: bit time without an edge: carried on)   6479    1.0%
    (sampler: bit time without an edge: carrier lost)   1133    0.2%
    (sampler: both samples of a cycle are bits)    191    0.0%
    (sampler: edge accepted)                  10844    1.7%
    (sampler: edge accepted: carrier found)    1458    0.2%
    (sampler: edge ignored)                   31852    5.0%
    (sampler: looked at on pins shifted from its input)   3620    0.6%
    (sampler: prescaled: a cycle between samples)  27923    4.4%
    (sampler: prescaled: a sample)            19966    3.1%
    (sampler: stuff bit taken out)              453    0.1%
    (sampler: sync word seen)                   202    0.0%
    (side-set driving pins)                   72688   11.4%
    (thread disabled)                         17373    2.7%
    alu and                                     579    0.1%
    alu not                                     624    0.1%
    alu or                                      561    0.1%
    alu xor                                     650    0.1%
    in null                                     918    0.1%
    in pins                                    1132    0.2%
    in x                                       1109    0.2%
    in y                                       1118    0.2%
    in: filled the ISR and pushed it (autopush)    878    0.1%
    in: waiting, RX full (autopush)            4519    0.7%
    jmp !isrf                                  1071    0.2%
    jmp !osre                                   706    0.1%
    jmp !x                                      868    0.1%
    jmp !y                                      994    0.2%
    jmp (always)                               1468    0.2%
    jmp x!=y                                   1080    0.2%
    jmp x--                                     730    0.1%
    jmp y--                                     880    0.1%
    mov (reserved -> nop)                      1197    0.2%
    mov from crc                                590    0.1%
    mov to crc                                  648    0.1%
    mov to isr                                  486    0.1%
    mov to null                                 513    0.1%
    mov to osr                                  401    0.1%
    mov to pins                                 586    0.1%
    mov to x                                    399    0.1%
    mov to y                                    503    0.1%
    nop                                        2653    0.4%
    out null                                   1007    0.2%
    out pins                                   1040    0.2%
    out x                                       963    0.2%
    out y                                      1044    0.2%
    out: emptied the OSR and refilled it (autopull)    824    0.1%
    out: fetched a word (autopull)              252    0.0%
    out: waiting for a word (autopull)         9521    1.5%
    pull                                       2453    0.4%
    pull: stalled, TX empty                   20397    3.2%
    push                                       2370    0.4%
    push: stalled, RX full                     7415    1.2%
    set page                                    967    0.2%
    set pins                                   1114    0.2%
    set x                                      1517    0.2%
    set y                                      1323    0.2%
    wait: condition met                        3699    0.6%
    wait: stalled                             31153    4.9%
    wait: stalled, spending timeout budget     9775    1.5%
    wait: timed out                            1417    0.2%

    pins: both threads write the same pin                5693
    chain: move into thread 1 TX holding 0                167
    chain: move into thread 1 TX holding 1                 56
    chain: move into thread 1 TX holding 2                 42
    chain: move into thread 1 TX holding 3                 81
    chain: move in a cycle thread 1 pulls                   3
    chain: move in a cycle thread 0 pushes                  4
    chain: thread 0 PUSH stalled behind a full chain      872
    divider: timed wait expires on a divided thread       584
    divider: delay counted on a divided thread          10103
    divider: side-set on a divided thread               15426
    enable: disabled during a delay                       191
    enable: disabled during a timed wait                   63
    enable: disabled between divider ticks                198
    side-set: driven during a stall                     38133
    fifo: both threads stalled on FIFOs                   877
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
    Xdec_never_decrements        caught by program #1
    Wait_timeout_ignores_budget  caught by program #3
    Delay_field_ignored          caught by program #1
    Set_pins_count_off_by_one    caught by program #1
    Push_not_right_justified     caught by program #17
    Pin_priority_inverted        caught by program #1
    Fetch_port_crossed           caught by program #1
    Chain_ignores_full           caught by program #1
    Push_ignores_in_direction    caught by program #8
    Sync_bypass_inverted         caught by program #1
    Jump_ignores_page            caught by program #1
    Write_lands_while_running    caught by program #1
    No_hold_after_write          caught by program #7
    Autopull_ignores_empty       caught by program #2
    Autopush_ignores_full        caught by program #11
    Crc_ignores_direction        caught by program #1
    Crc_read_keeps_running       caught by program #3
    Play_ignores_full            caught by program #1
    Play_past_end                caught by program #8
    Record_keeps_host_pop        caught by program #7
    Play_after_write             caught by program #3
    Sampler_samples_swapped      caught by program #1
    Sampler_blank_one_short      caught by program #1
    Sampler_passes_before_sync   caught by program #1
    Sampler_keeps_carrier        caught by program #1
    Sampler_pulse_on_wrong_pin   caught by program #2
    Sampler_prescale_one_long    caught by program #1
    Sampler_prescaled_takes_both caught by program #1
    Sampler_shift_ignored        caught by program #1
    Sampler_pulse_not_held       caught by program #11
    Sampler_stuff_one_late       caught by program #1
    Sampler_stuff_drops_any      caught by program #1
    Sampler_stuff_bit_not_counted caught by program #1
    Alu_xor_uses_or              caught by program #4
    Capture_ignores_mask         caught by program #2
    Capture_ignores_trigger      caught by program #4
    Capture_delta_wraps_early    caught by program #191
    |}]
;;
