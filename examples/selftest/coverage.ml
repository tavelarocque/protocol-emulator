(* Count single-bit changes visible in the same four masked capture records
   as the host reads. Use the model behind pe_sim so even noncanonical
   instruction encodings can be supplied without reassembly. *)
open! Core
module Isa = Pe_model.Isa

let measure program =
  let threads = List.init 4 ~f:(fun set_base -> { Isa.Thread_config.default with set_base }) in
  let pin_modes = Pe_model.Sim_run.modes_of_flags [ "0=pp"; "1=pp"; "2=pp"; "3=pp" ] in
  let run ?fault () =
    let m = Isa.create ~program ~pin_modes ~threads in
    Option.iter fault ~f:(fun (thread, pc, bit) ->
      let w = Isa.Instruction.encode program.(pc) in
      m.programs.(thread).(pc) <- Isa.Instruction.decode (w lxor (1 lsl bit)));
    Isa.set_capture m { mask = 15; trig_pin = 0; trig_level = false; trig_en = true };
    Isa.set_buffer_end m 4;
    Isa.set_buffer m ~mode:Capture ~thread:0;
    let seen = Array.make_matrix ~dimx:4 ~dimy:256 false in
    (* The last heartbeat fills even a stuck-low trace by clock 769.
       With no trigger there is no result. *)
    while (not (Isa.cap_done m)) && Isa.cycle m < 800 do
      if Option.is_none fault then
        Array.iteri m.threads ~f:(fun t (th : Isa.Thread.t) ->
          if th.delay_left = 0 then seen.(t).(th.pc) <- true);
      Isa.step m ~inputs:255
    done;
    if Option.is_none fault then
      Array.iteri seen ~f:(fun t visited ->
        assert (Array.for_all visited ~f:Fn.id);
        printf "thread %d executed all 256 addresses\n" t);
    List.init (Isa.buffer_ptr m) ~f:(fun i -> m.buffer.(i) land 0xff0f)
  in
  let expected = run () in
  (* Initial low, two 256-cycle heartbeats, then all high at 674. *)
  assert (List.equal Int.equal expected [ 0; 0xff00; 0xff00; 0xa10f ]);
  let detected = ref 0 in
  for thread = 0 to 3 do
    let count = ref 0 in
    for pc = 0 to 255 do
      for bit = 0 to 15 do
        let got = run ~fault:(thread, pc, bit) () in
        if not (List.equal Int.equal got expected) then Int.incr count
      done
    done;
    printf "thread %d: %d / 4096\n%!" thread !count;
    detected := !detected + !count
  done;
  printf "Detected %d / 16384 (%.3f%%)\n" !detected (Float.of_int !detected *. 100. /. 16384.)
;;

let () = measure (Pe_model.Asm.assemble (In_channel.read_all "examples/selftest/memory.s"))
