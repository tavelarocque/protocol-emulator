open! Core
open! Hardcaml
module Isa = Pe_model.Isa
module Inj = Isa.Injector
module Rtl = Pe_hw.Pe_core
module Run = Pe_model.Sim_run

let arm t ~logical ~pin ~edge ~count ~offset ~length =
  Inj.write_time t ((offset lsl 8) lor length);
  Inj.write_ctrl t ~logical ((count lsl 8) lor 0x20 lor (edge lsl 3) lor pin)
;;

let%test_unit "reset, off and arm boundary, filters, terminal count and one-shot" =
  for pin = 0 to 7 do
    for edge = 0 to 3 do
      List.iter [ 1; 2; 255 ] ~f:(fun count ->
        let t = Inj.create () in
        assert (t.ctrl = 0 && t.time = 0 && Inj.status t = 0 && t.pads = 255);
        let mask = 1 lsl pin in
        let low = 255 lxor mask in
        Inj.step t ~previous:255 ~logical:low;
        assert (t.pads = low);
        arm t ~logical:low ~pin ~edge ~count ~offset:0 ~length:1;
        assert (Inj.status t = (count lsl 4) + 1);
        let trigger = match edge with 1 -> (2 * count) - 1 | 2 -> 2 * count | _ -> count in
        for n = 1 to trigger + 8 do
          let previous, logical = if n % 2 = 1 then low, 255 else 255, low in
          Inj.step t ~previous ~logical;
          [%test_result: int] t.pads ~expect:(if n = trigger then previous else logical);
          if n = trigger then assert (Inj.status t = 3);
          if n > trigger then assert (Inj.status t = 4)
        done)
    done
  done
;;

let%test_unit "offset and length endpoints, including zero duration and 9-bit sums" =
  List.iter [ 0; 1; 255 ] ~f:(fun offset ->
    List.iter [ 0; 1; 255 ] ~f:(fun length ->
      let t = Inj.create () in
      arm t ~logical:255 ~pin:0 ~edge:0 ~count:1 ~offset ~length;
      for c = 0 to 520 do
        let logical = (c land 127) lsl 1 in
        Inj.step t ~previous:(if c = 0 then 255 else ((c - 1) land 127) lsl 1) ~logical;
        let active = offset <= c && c < offset + length in
        assert (t.pads = logical lor Bool.to_int active);
        assert (Inj.status t = (if c >= offset + length then 4 else if active then 3 else 1))
      done))
;;

let%test_unit "overlap ignores direction in offset and window, excludes finish" =
  List.iter [ 1; 2; 3; 4 ] ~f:(fun rise ->
    let t = Inj.create () in
    arm t ~logical:1 ~pin:0 ~edge:2 ~count:1 ~offset:2 ~length:2;
    for c = 0 to 4 do
      let level c = Bool.to_int (c < 0 || c >= rise) in
      Inj.step t ~previous:(level (c - 1)) ~logical:(level c);
      assert (Bool.equal t.overlap (rise < 4 && c >= rise));
      assert (t.pads = level c lxor Bool.to_int (c = 2 || c = 3))
    done;
    Inj.write_ctrl t ~logical:1 0;
    assert (Inj.status t = (if rise = 4 then 4 else 12)))
;;

let%test_unit "disarm or re-arm during inversion, zero K, sticky flags" =
  let t = Inj.create () in
  let start () = arm t ~logical:1 ~pin:0 ~edge:0 ~count:1 ~offset:0 ~length:9 in
  start ();
  Inj.step t ~previous:1 ~logical:0;
  Inj.step t ~previous:0 ~logical:1;
  assert (Inj.status t = 11 && t.pads = 0);
  Inj.write_ctrl t ~logical:1 0x20;
  assert (Inj.status t = 8 && t.pads = 1);
  start ();
  assert (Inj.status t = 17);
  Inj.step t ~previous:1 ~logical:0;
  Inj.write_ctrl t ~logical:0 0x120;
  assert (Inj.status t = 17 && t.pads = 0);
  Inj.step t ~previous:0 ~logical:1;
  assert (t.pads = 0);
  Inj.write_ctrl t ~logical:1 0x100;
  assert (Inj.status t = 0 && t.pads = 1);
  start ();
  Inj.write_ctrl t ~logical:1 0;
  assert (Inj.status t = 16)
;;

let%test_unit "live timing moves the window, and an end moved behind c still closes it" =
  let t = Inj.create () in
  arm t ~logical:1 ~pin:0 ~edge:0 ~count:1 ~offset:0 ~length:5;
  Inj.step t ~previous:1 ~logical:0;
  assert (t.pads = 1);
  Inj.write_time t 0x0203;
  let tick () = Inj.step t ~previous:0 ~logical:0 in
  tick ();
  assert (t.pads = 0);
  tick ();
  assert (t.pads = 1);
  Inj.write_time t 3;
  tick ();
  assert (Inj.status t = 4 && t.pads = 0);
  arm t ~logical:0 ~pin:0 ~edge:0 ~count:1 ~offset:0 ~length:5;
  Inj.step t ~previous:0 ~logical:1;
  Inj.write_time t 0;
  Inj.step t ~previous:1 ~logical:1;
  assert (Inj.status t = 4 && t.pads = 1);
  for _ = 1 to 520 do
    Inj.step t ~previous:1 ~logical:1;
    assert (Inj.status t = 4 && t.pads = 1)
  done
;;

let%test_unit "only pads see damage, even across mode changes, thread reads and capture" =
  let m =
    Isa.create
      ~program:(Pe_model.Asm.assemble "set pins, 0\nin pins, 1\npush\nhang: jmp hang")
      ~threads:[ Isa.Thread_config.default ]
      ~pin_modes:(Array.create ~len:8 Isa.Pin_mode.Push_pull)
  in
  Isa.set_capture m { Isa.Capture_config.off with mask = 1 };
  Isa.set_buffer_end m 8;
  Isa.set_buffer m ~mode:Capture ~thread:0;
  arm m.injector ~logical:255 ~pin:0 ~edge:0 ~count:1 ~offset:0 ~length:10;
  let step () = Isa.step m ~inputs:255 in
  step ();
  assert (Isa.pin_out m = 254 && Isa.pads m = 255);
  step ();
  step ();
  assert (m.buffer_ptr = 2 && m.buffer.(1) land 255 = 254);
  [%test_result: int option] (Isa.pop_rx m ~thread:0) ~expect:(Some 0);
  m.pin_modes.(0) <- Open_drain;
  step ();
  assert (Isa.lines m ~inputs:255 = 254 && Isa.pad_lines m ~inputs:255 = 255);
  assert (Isa.pad_lines m ~inputs:254 = 254);
  m.pin_modes.(0) <- Input;
  step ();
  assert (Isa.pad_lines m ~inputs:254 = 254 && Isa.pad_lines m ~inputs:255 = 255)
;;

let%test_unit "pe_sim arms at cycle zero and reports a pad change even without an L change" =
  let run ?inject () =
    let trace = Queue.create () in
    Run.run ?inject
      ~threads:[ { program = Pe_model.Asm.assemble "set pins, 0\nhang: jmp hang"
                 ; config = Isa.Thread_config.default; tx = [] } ]
      ~pin_modes:(Run.modes_of_flags [ "0=pp" ]) ~cycles:5 ~inputs:255 ~stimulus:[]
      ~emit:(Queue.enqueue trace) ();
    Queue.to_list trace
  in
  [%test_result: string list] (run ()) ~expect:[ "pins 0 ff"; "pins 1 fe" ];
  let inject = Run.injector_of_string "pin=0,edge=falling,count=1,offset=0,length=2" in
  [%test_result: string list] (run ~inject ()) ~expect:[ "pins 0 ff"; "pins 3 fe" ]
;;

(* Drive the pad block directly, independent of the instruction generator.
   Check both registers, status and both pad signals at every clock. *)
let circuit ?mutation () =
  let open Signal in
  let spec = Reg_spec.create ~clock:(input "clock" 1) ~clear:(input "clear" 1) () in
  let d = wire 8 in
  let pin_out = reg (Reg_spec.override spec ~clear_to:(ones 8)) d in
  let logical_d, physical, oe, out, status =
    Rtl.injector ?mutation ~spec ~ctrl:(input "ctrl" 16) ~time:(input "time" 16)
      ~write_ctrl:(input "write_ctrl" 1) ~pin_out
      ~final_pins:(input "final_pins" 8) ~pin_modes:(input "modes" 16) ()
  in
  d <== logical_d;
  Circuit.create_exn ~name:"injector"
    [ output "logical" pin_out; output "physical" physical; output "oe" oe
    ; output "out" out; output "status" status ]
  |> Cyclesim.create
;;

exception Mismatch of string * int * int [@@deriving sexp]

let compare_cycles ?mutation () =
  let sim = circuit ?mutation () in
  let put name width n = Cyclesim.in_port sim name := Bits.of_int ~width n in
  let get name = Bits.to_int !(Cyclesim.out_port sim name) in
  let model = ref (Inj.create ()) in
  let previous = ref 255 in
  let cycle ?(reset = false) ?write ?time ?(modes = 0x5555) logical =
    let t = !model in
    Option.iter time ~f:(Inj.write_time t);
    put "clear" 1 (Bool.to_int reset);
    put "ctrl" 16 (Option.value write ~default:t.ctrl);
    put "time" 16 t.time;
    put "write_ctrl" 1 (Bool.to_int (Option.is_some write));
    put "final_pins" 8 logical;
    put "modes" 16 modes;
    Cyclesim.cycle sim;
    if reset
    then (model := Inj.create (); previous := 255)
    else (
      (match write with
       | Some v -> Inj.write_ctrl t ~logical v
       | None -> Inj.step t ~previous:!previous ~logical);
      previous := logical);
    let t = !model in
    let oe = ref 0 and out = ref 0 in
    for pin = 0 to 7 do
      let mask = 1 lsl pin in
      match (modes lsr (2 * pin)) land 3 with
      | 1 -> oe := !oe lor mask; out := !out lor (mask land t.pads)
      | 2 when t.pads land mask = 0 -> oe := !oe lor mask
      | _ -> ()
    done;
    List.iter
      [ "logical", !previous; "physical", t.pads; "oe", !oe; "out", !out
      ; "status", Inj.status t ]
      ~f:(fun (name, expected) ->
        let actual = get name in
        if actual <> expected then raise (Mismatch (name, actual, expected)))
  in
  cycle ~reset:true 255;
  cycle
;;

let%test_unit "injector RTL agrees on random timing, filters, mode changes and cancellations" =
  let cycle = compare_cycles () in
  let rng = Random.State.make [| 26 |] in
  let random = Random.State.int rng in
  for trial = 0 to 99 do
    let count = if trial % 2 = 0 then 1 else 1 + random 255 in
    cycle ~write:((count lsl 8) lor 0x20 lor random 32) ~time:(random 65536) (random 256);
    for c = 1 to 1600 do
      let time = if random 400 = 0 then Some (random 65536) else None in
      let write = if c = 150 && trial % 3 = 0 then Some 0 else None in
      cycle ?time ?write ~modes:(random 65536) (random 256)
    done
  done
;;

let directed ?mutation () =
  let cycle = compare_cycles ?mutation () in
  cycle 254;
  cycle ~write:0x228 ~time:0x0203 255;
  List.iter [ 254; 255; 254; 255; 255; 255; 255; 255; 255 ] ~f:(fun v -> cycle v);
  cycle ~write:0x120 ~time:5 255;
  cycle ~modes:0x5556 254;
  cycle 255;
  cycle ~write:0 255;
  cycle ~write:0x120 255;
  cycle 254;
  cycle ~reset:true 254
;;

let%test_unit "directed pad waveforms detect all 14 injector mutations" =
  directed ();
  let mutants =
    List.filter Rtl.Mutation.all ~f:(fun m ->
      String.is_prefix (Sexp.to_string (Rtl.Mutation.sexp_of_t m)) ~prefix:"Inj_")
  in
  assert (List.length mutants = 14);
  List.iter mutants ~f:(fun mutation ->
    match directed ~mutation () with
    | exception Mismatch _ -> ()
    | () -> raise_s [%message "survived" (mutation : Rtl.Mutation.t)])
;;
