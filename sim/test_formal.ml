(* Formal verification of the core.

   1. The combinational spec (sim/spec_step.ml) is checked against the
      reference model (model/isa.ml) on every one of the 65,536 instruction
      words, each from a random state with random inputs and configuration.
      This anchors the spec to the model everything else is tested against.

   2. The equivalence proof. Hardcaml's sequential equivalence checker
      cuts two circuits at their registers, so every register becomes a free
      variable, pairs the registers by name, and asks a SAT solver whether
      any state and any inputs make a next state or an output differ. UNSAT
      is a proof that one clock of one equals one clock of the other, from
      every state, including states no run could reach.

      Three proofs:
      - Datapath: the core built with its real datapath in both threads
        against the same core with the spec datapath substituted.
      - Whole core: the RTL core against [Spec_core], an independent
        description of everything around the datapaths too (program memory,
        synchronisers, pin levels, clock dividers, FIFOs, CHAIN, pin
        priority, pads), written from the documentation and the reference
        model with the spec datapath inside. This covers the composition of
        the two threads, which the first proof shares between both sides.
        What the two sides do share: register names, widths and the FIFO's
        state encoding, which the checker needs to pair them.
      - Whole chip: the top level (SPI host port, register file and the
        core) against [Spec_top], which wraps [Spec_core] in an independent
        description of the host port and register map. With this, the proof
        reaches from the Tiny Tapeout input pins to the output pins.

   3. Test the proof: every planted RTL bug must make it SAT, with a
      counterexample. A proof that cannot fail proves nothing. Against the
      whole-core spec, the composition bugs (pin priority, fetch port,
      CHAIN, synchroniser bypass) are now caught by logic written
      separately, not by the absence of the bug on the other side. *)

open! Core
open! Hardcaml
module Isa = Pe_model.Isa
module P = Pe_hw.Pe_core
module Spec_bits = Spec_step.Make (Bits)
module Spec_signal = Spec_step.Make (Signal)
module Core_circuit = Circuit.With_interface (P.I) (P.O)

(* --- 1. Spec against the reference model ---------------------------------- *)

type sample =
  { word : int
  ; state : int P.Thread_state.t
  ; lines : int
  ; tx_head : int option (* None = TX FIFO empty *)
  ; rx_full : bool
  ; tick : bool (* false: between clock-divider ticks *)
  ; config : Isa.Thread_config.t
  }

let random_sample rs word =
  let r n = Random.State.int rs n in
  let config =
    { Isa.Thread_config.start = r Isa.program_size
    ; out_base = r 8
    ; out_count = 1 + r 8
    ; set_base = r 8
    ; set_count = 1 + r 8
    ; in_base = r 8
    ; threshold = 1 + r 16
    ; timeout_vector = r Isa.program_size
    ; timeout = (if r 2 = 0 then r 4 else r 65536)
    ; sideset_base = r 8
    ; sideset_count = r 4
    ; clkdiv = r 4
    ; out_msb_first = r 2 = 0
    ; in_msb_first = r 2 = 0
    ; autopull = r 2 = 0
    ; autopush = r 2 = 0
    ; crc_poly = (r 65536 lsl 16) lor r 65536
    ; crc_init = (r 65536 lsl 16) lor r 65536
    ; crc_invert = r 2 = 0
    ; crc_in = r 2 = 0
    }
  in
  let state =
    { P.Thread_state.pc = r Isa.program_size
    ; page = r Isa.num_pages
    ; x = (if r 4 = 0 then 0 else r 65536)
    ; y = (if r 4 = 0 then 0 else r 65536)
    ; isr = r 65536
    ; isr_count = r 17
    ; osr = r 65536
    ; osr_count = r 17
    ; delay_left = (if r 5 = 0 then r 16 else 0)
    ; waiting = r 2
    ; wait_count = (if r 2 = 0 then r 4 else r 65536)
    ; crc = (r 65536 lsl 16) lor r 65536
    ; crc_run = r 4 > 0 |> Bool.to_int
    ; pin_out = r 256
    }
  in
  { word
  ; state
  ; lines = r 256
  ; tx_head = (if r 2 = 0 then None else Some (r 65536))
  ; rx_full = r 2 = 0
  ; tick = r 4 > 0
  ; config
  }
;;

type observed =
  { next : int P.Thread_state.t
  ; pull : bool
  ; push : int option
  }
[@@deriving sexp_of, equal]

let run_model s =
  let program =
    Array.init Isa.program_size ~f:(fun a ->
      Isa.Instruction.decode (if a = s.state.pc then s.word else 0))
  in
  (* All pins as inputs, so the pin levels the thread sees are exactly
     [s.lines]. *)
  let m =
    Isa.create
      ~program
      ~pin_modes:(Array.create ~len:Isa.num_pins Isa.Pin_mode.Input)
      ~threads:[ s.config ]
  in
  (* The spec is one step of a thread given the levels it sees, so read the
     pins directly, without the synchroniser in front. *)
  Isa.set_sync_bypass m 0xFF;
  let th = Isa.thread m 0 in
  th.pc <- s.state.pc;
  th.page <- s.state.page;
  th.x <- s.state.x;
  th.y <- s.state.y;
  th.isr <- s.state.isr;
  th.isr_count <- s.state.isr_count;
  th.osr <- s.state.osr;
  th.osr_count <- s.state.osr_count;
  th.delay_left <- s.state.delay_left;
  th.waiting <- s.state.waiting = 1;
  th.wait_count <- s.state.wait_count;
  th.crc <- s.state.crc;
  th.crc_run <- s.state.crc_run = 1;
  (* A thread is between ticks while its divider counter is non-zero. *)
  th.div_count <- (if s.tick then 0 else 1);
  m.pin_out <- s.state.pin_out;
  Option.iter s.tx_head ~f:(Queue.enqueue th.tx_fifo);
  if s.rx_full then for k = 1 to Isa.fifo_depth do Queue.enqueue th.rx_fifo k done;
  let tx_before = Queue.length th.tx_fifo
  and rx_before = Queue.length th.rx_fifo in
  Isa.step m ~inputs:s.lines;
  { next =
      { P.Thread_state.pc = th.pc
      ; page = th.page
      ; x = th.x
      ; y = th.y
      ; isr = th.isr
      ; isr_count = th.isr_count
      ; osr = th.osr
      ; osr_count = th.osr_count
      ; delay_left = th.delay_left
      ; waiting = Bool.to_int th.waiting
      ; wait_count = th.wait_count
      ; crc = th.crc
      ; crc_run = Bool.to_int th.crc_run
      ; pin_out = Isa.pin_out m
      }
  ; pull = Queue.length th.tx_fifo < tx_before
  ; push =
      (if Queue.length th.rx_fifo > rx_before
       then Some (Queue.to_list th.rx_fifo |> List.last_exn)
       else None)
  }
;;

let run_spec s =
  let b w v = Bits.of_int ~width:w v in
  let state = P.Thread_state.map2 P.Thread_state.port_widths s.state ~f:b in
  let c = s.config in
  let out =
    Spec_bits.step
      state
      { P.Step_in.enable = Bits.vdd
      ; tick = Bits.of_bool s.tick
      ; instr = b 16 s.word
      ; lines = b 8 s.lines
      ; tx_empty = Bits.of_bool (Option.is_none s.tx_head)
      ; tx_head = b 16 (Option.value s.tx_head ~default:0)
      ; rx_full = Bits.of_bool s.rx_full
      ; start = b P.pc_bits c.start
      ; out_base = b 3 c.out_base
      ; out_count = b 4 c.out_count
      ; set_base = b 3 c.set_base
      ; set_count = b 4 c.set_count
      ; in_base = b 3 c.in_base
      ; threshold = b 5 c.threshold
      ; timeout_vector = b P.pc_bits c.timeout_vector
      ; timeout = b 16 c.timeout
      ; sideset_base = b 3 c.sideset_base
      ; sideset_count = b 2 c.sideset_count
      ; out_msb_first = Bits.of_bool c.out_msb_first
      ; in_msb_first = Bits.of_bool c.in_msb_first
      ; autopull = Bits.of_bool c.autopull
      ; autopush = Bits.of_bool c.autopush
      ; crc_poly = b 32 c.crc_poly
      ; crc_init = b 32 c.crc_init
      ; crc_invert = Bits.of_bool c.crc_invert
      ; crc_in = Bits.of_bool c.crc_in
      }
  in
  { next = P.Thread_state.map out.next ~f:Bits.to_int
  ; pull = Bits.to_bool out.pull
  ; push = Option.some_if (Bits.to_bool out.push) (Bits.to_int out.push_value)
  }
;;

let%test_unit "spec equals the reference model on all 65,536 instruction words" =
  let rs = Random.State.make [| 2027 |] in
  for pass = 1 to 2 do
    for word = 0 to Isa.word_mask do
      let s = random_sample rs word in
      let model = run_model s
      and spec = run_spec s in
      if not (equal_observed model spec)
      then
        raise_s
          [%message
            "spec and model disagree"
              (pass : int)
              ~instruction:(Isa.Instruction.to_string (Isa.Instruction.decode word) : string)
              (word : int)
              (model : observed)
              (spec : observed)]
    done
  done
;;

(* --- 2. The proof ---------------------------------------------------------- *)

let rtl ?mutation () = Core_circuit.create_exn ~name:"core" (P.create ~memory:Proof ?mutation)
let spec () = Core_circuit.create_exn ~name:"core" (P.create ~memory:Proof ~datapath:Spec_signal.step)

let prove a b =
  let open Hardcaml_verify in
  let sec = Sec.create a b |> Or_error.ok_exn in
  match Sec.circuits_equivalent sec |> Or_error.ok_exn with
  | Unsat -> "UNSAT: equivalent"
  | Sat _ as r ->
    if Sys.getenv "PE_SHOW_CEX" |> Option.is_some
    then print_s [%sexp (r : Sec.Equivalence_result.t)];
    "SAT: counterexample found"
;;

let%expect_test "RTL core is equivalent to the spec (SAT proof)" =
  print_endline (prove (rtl ()) (spec ()));
  [%expect {| UNSAT: equivalent |}]
;;

let spec_core ?planted_chain_bug () =
  Core_circuit.create_exn ~name:"core" (Spec_core.create ?planted_chain_bug)
;;

let%expect_test "the whole RTL core is equivalent to the independent spec core" =
  print_endline (prove (rtl ()) (spec_core ()));
  [%expect {| UNSAT: equivalent |}]
;;

(* The proof compares the RTL with the spec core's own composition logic: a
   bug planted on the spec's side breaks it, and the RTL with the same bug
   planted matches the bugged spec. *)
let%expect_test "a bug planted in the spec core breaks the whole-core proof" =
  print_endline (prove (rtl ()) (spec_core ~planted_chain_bug:true ()));
  print_endline
    (prove (rtl ~mutation:Chain_ignores_full ()) (spec_core ~planted_chain_bug:true ()));
  [%expect {|
    SAT: counterexample found
    UNSAT: equivalent
    |}]
;;

(* The injector's state is kept in a deferred form (Spec_core.Injector.Late):
   an edge is noted in a flag and applied one clock later. Both sides of the
   proofs above keep it that way, so they cannot show that the form is only a
   form. This does: from every deferred state, under every input, one step and
   then bringing the state up to date gives what bringing it up to date and
   then one step of the plain description gives, the pad's inversion
   included. Both forms are all 0 after a reset, so they never part. *)
module Injector_forms = struct
  module I = struct
    type 'a t =
      { f : 'a Spec_core.Injector.Late.t [@rtlprefix "f_"]
      ; inj : 'a P.Injector_in.t [@rtlprefix "i_"]
      ; l : 'a [@bits 8]
      ; next_l : 'a [@bits 8]
      }
    [@@deriving hardcaml]
  end

  module O = struct
    type 'a t =
      { s : 'a Spec_core.Injector.State.t [@rtlprefix "s_"]
      ; inverted : 'a
      }
    [@@deriving hardcaml]
  end

  module C = Circuit.With_interface (I) (O)
  open Spec_core.Injector

  let plain (i : _ I.t) : _ O.t =
    let s, inverted = next (now i.f) i.inj ~l:i.l ~l':i.next_l in
    { s; inverted }
  ;;

  (* [forget] plants a bug: one of the three flags is never set. *)
  let deferred ?forget (i : _ I.t) : _ O.t =
    let f, inverted = step i.f i.inj ~l:i.l ~l':i.next_l in
    let f =
      match forget with
      | None -> f
      | Some `Seen -> { f with seen = Signal.gnd }
      | Some `Nil -> { f with nil = Signal.gnd }
      | Some `Also -> { f with also = Signal.gnd }
    in
    { s = now f; inverted }
  ;;

  let circuit create = C.create_exn ~name:"injector" create
end

let%expect_test "the injector's deferred form is equivalent to the plain one" =
  let open Injector_forms in
  print_endline (prove (circuit deferred) (circuit plain));
  List.iter [ `Seen; `Nil; `Also ] ~f:(fun forget ->
    print_endline (prove (circuit (deferred ~forget)) (circuit plain)));
  [%expect
    {|
    UNSAT: equivalent
    SAT: counterexample found
    SAT: counterexample found
    SAT: counterexample found
    |}]
;;

(* --- 2b. The whole chip ------------------------------------------------------ *)

module Top_circuit = Circuit.With_interface (Pe_hw.Top.I) (Pe_hw.Top.O)

let top ?mutation () = Top_circuit.create_exn ~name:"chip" (Pe_hw.Top.create ~memory:Proof ?mutation)

let spec_top ?plant () =
  Top_circuit.create_exn ~name:"chip" (Spec_top.create ?plant)
;;

let%expect_test "the whole chip (host port, registers, core) equals the independent spec" =
  print_endline (prove (top ()) (spec_top ()));
  [%expect {| UNSAT: equivalent |}]
;;

let%expect_test "bugs planted in the chip spec each break the proof" =
  List.iter Spec_top.Plant.all ~f:(fun plant ->
    printf
      "%-24s %s\n"
      (Sexp.to_string (Spec_top.Plant.sexp_of_t plant))
      (prove (top ()) (spec_top ~plant ())));
  [%expect
    {|
    Status_levels_swapped    SAT: counterexample found
    Pop_on_write             SAT: counterexample found
    |}]
;;

let%expect_test "every planted host-port bug is refuted by the whole-chip proof" =
  List.iter Pe_hw.Top.Mutation.all ~f:(fun mutation ->
    printf
      "%-24s %s\n"
      (Sexp.to_string (Pe_hw.Top.Mutation.sexp_of_t mutation))
      (prove (top ~mutation ()) (spec_top ())));
  [%expect {|
    Miso_shifts_early        SAT: counterexample found
    Load_writes_both         SAT: counterexample found
    |}]
;;

(* --- 3. The proof can fail ------------------------------------------------- *)

let%expect_test "every planted RTL bug is refuted with a counterexample" =
  List.iter P.Mutation.all ~f:(fun mutation ->
    printf
      "%-28s %s\n"
      (Sexp.to_string (P.Mutation.sexp_of_t mutation))
      (prove (rtl ~mutation ()) (spec ())));
  [%expect {|
    Xdec_never_decrements        SAT: counterexample found
    Wait_timeout_ignores_budget  SAT: counterexample found
    Delay_field_ignored          SAT: counterexample found
    Set_pins_count_off_by_one    SAT: counterexample found
    Push_not_right_justified     SAT: counterexample found
    Pin_priority_inverted        SAT: counterexample found
    Fetch_port_crossed           SAT: counterexample found
    Chain_ignores_full           SAT: counterexample found
    Push_ignores_in_direction    SAT: counterexample found
    Sync_bypass_inverted         SAT: counterexample found
    Jump_ignores_page            SAT: counterexample found
    Write_lands_while_running    SAT: counterexample found
    No_hold_after_write          SAT: counterexample found
    Autopull_ignores_empty       SAT: counterexample found
    Autopush_ignores_full        SAT: counterexample found
    Crc_ignores_direction        SAT: counterexample found
    Crc_read_keeps_running       SAT: counterexample found
    Play_ignores_full            SAT: counterexample found
    Play_past_end                SAT: counterexample found
    Record_keeps_host_pop        SAT: counterexample found
    Play_after_write             SAT: counterexample found
    Sampler_samples_swapped      SAT: counterexample found
    Sampler_blank_one_short      SAT: counterexample found
    Sampler_passes_before_sync   SAT: counterexample found
    Sampler_keeps_carrier        SAT: counterexample found
    Sampler_pulse_on_wrong_pin   SAT: counterexample found
    Sampler_prescale_one_long    SAT: counterexample found
    Sampler_prescaled_takes_both SAT: counterexample found
    Sampler_shift_ignored        SAT: counterexample found
    Sampler_pulse_not_held       SAT: counterexample found
    Sampler_stuff_one_late       SAT: counterexample found
    Sampler_stuff_drops_any      SAT: counterexample found
    Sampler_stuff_bit_not_counted SAT: counterexample found
    Alu_xor_uses_or              SAT: counterexample found
    Capture_ignores_mask         SAT: counterexample found
    Capture_ignores_trigger      SAT: counterexample found
    Capture_delta_wraps_early    SAT: counterexample found
    Inj_count_early              SAT: counterexample found
    Inj_count_late               SAT: counterexample found
    Inj_filter_inverted          SAT: counterexample found
    Inj_wrong_pin                SAT: counterexample found
    Inj_window_short             SAT: counterexample found
    Inj_window_long              SAT: counterexample found
    Inj_offset_early             SAT: counterexample found
    Inj_counts_pads              SAT: counterexample found
    Inj_rearms                   SAT: counterexample found
    Inj_disarm_ignored           SAT: counterexample found
    Inj_drain_high               SAT: counterexample found
    Inj_off_lags                 SAT: counterexample found
    Inj_misses_overlap           SAT: counterexample found
    Inj_leaks_into_logical       SAT: counterexample found
    |}]
;;

let%expect_test "every planted RTL bug is refuted by the whole-core spec" =
  List.iter P.Mutation.all ~f:(fun mutation ->
    printf
      "%-28s %s\n"
      (Sexp.to_string (P.Mutation.sexp_of_t mutation))
      (prove (rtl ~mutation ()) (spec_core ())));
  [%expect
    {|
    Xdec_never_decrements        SAT: counterexample found
    Wait_timeout_ignores_budget  SAT: counterexample found
    Delay_field_ignored          SAT: counterexample found
    Set_pins_count_off_by_one    SAT: counterexample found
    Push_not_right_justified     SAT: counterexample found
    Pin_priority_inverted        SAT: counterexample found
    Fetch_port_crossed           SAT: counterexample found
    Chain_ignores_full           SAT: counterexample found
    Push_ignores_in_direction    SAT: counterexample found
    Sync_bypass_inverted         SAT: counterexample found
    Jump_ignores_page            SAT: counterexample found
    Write_lands_while_running    SAT: counterexample found
    No_hold_after_write          SAT: counterexample found
    Autopull_ignores_empty       SAT: counterexample found
    Autopush_ignores_full        SAT: counterexample found
    Crc_ignores_direction        SAT: counterexample found
    Crc_read_keeps_running       SAT: counterexample found
    Play_ignores_full            SAT: counterexample found
    Play_past_end                SAT: counterexample found
    Record_keeps_host_pop        SAT: counterexample found
    Play_after_write             SAT: counterexample found
    Sampler_samples_swapped      SAT: counterexample found
    Sampler_blank_one_short      SAT: counterexample found
    Sampler_passes_before_sync   SAT: counterexample found
    Sampler_keeps_carrier        SAT: counterexample found
    Sampler_pulse_on_wrong_pin   SAT: counterexample found
    Sampler_prescale_one_long    SAT: counterexample found
    Sampler_prescaled_takes_both SAT: counterexample found
    Sampler_shift_ignored        SAT: counterexample found
    Sampler_pulse_not_held       SAT: counterexample found
    Sampler_stuff_one_late       SAT: counterexample found
    Sampler_stuff_drops_any      SAT: counterexample found
    Sampler_stuff_bit_not_counted SAT: counterexample found
    Alu_xor_uses_or              SAT: counterexample found
    Capture_ignores_mask         SAT: counterexample found
    Capture_ignores_trigger      SAT: counterexample found
    Capture_delta_wraps_early    SAT: counterexample found
    Inj_count_early              SAT: counterexample found
    Inj_count_late               SAT: counterexample found
    Inj_filter_inverted          SAT: counterexample found
    Inj_wrong_pin                SAT: counterexample found
    Inj_window_short             SAT: counterexample found
    Inj_window_long              SAT: counterexample found
    Inj_offset_early             SAT: counterexample found
    Inj_counts_pads              SAT: counterexample found
    Inj_rearms                   SAT: counterexample found
    Inj_disarm_ignored           SAT: counterexample found
    Inj_drain_high               SAT: counterexample found
    Inj_off_lags                 SAT: counterexample found
    Inj_misses_overlap           SAT: counterexample found
    Inj_leaks_into_logical       SAT: counterexample found
    |}]
;;
