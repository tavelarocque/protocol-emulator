(* Host-only experiment. Exercise the unchanged image via the real SPI slave,
   with the packet SRAM, FIFO and shared output register all in the loop. *)
open! Core
open Pe_test
open Test_top
module A = Top.Addr

(* Redirect the next timed wait to the existing even-entry PULL. Leave the
   FIFO empty until CTRL is off. This is a stable acknowledgement, unlike
   sampling the PC in the pulse loop and hoping a later stop is safe. *)
let park h =
  write h A.timeout_vector Firmware.eth_tx_origin;
  let rec poll n =
    if n = 0 then failwith "no park acknowledgement";
    let s = status h in
    assert (s land 0x87 = 0x80);
    if s lsr 8 <> Firmware.eth_tx_origin then poll (n - 1)
  in
  poll 100
;;

let () =
  (* 40 MHz core, 1.25 MHz SCK. The harness takes 52 half periods per
     transaction. Add a small host pause between four-word batches. *)
  let h = create ~half:16 () in
  Array.iteri (Firmware.eth_tx_image ()) ~f:(fun a instr ->
    if a mod 64 = 0 then write h A.load (0x10 lor (a / 64));
    write h (a mod 64) (Isa.Instruction.encode instr));
  configure h ~thread:0 { (Firmware.eth_tx_config ~odd:false) with start = Firmware.eth_tx_link };
  write h A.pin_modes 5;
  write h A.ctrl 1;
  Queue.clear h.trace;
  let now () = Queue.length h.trace in
  let frame = Test_ethernet.random_frame (Random.State.make [| 802; 3; 14 |]) 1514 in
  let words = Firmware.eth_tx_words frame in
  wait h 630_000;
  write h A.buf_ctrl 0;
  write h A.buf_ptr 0;
  let upload = now () in
  List.iteri words ~f:(fun k w ->
    if k > 0 && k mod 4 = 0 then wait h 128;
    write h A.buf_data w);
  let uploaded = now () in
  [%test_result: int] (read h A.buf_ptr) ~expect:757;
  write h A.buf_ptr 0;
  write h A.buf_end (List.length words);
  write h A.start Firmware.eth_tx_origin;
  park h;
  let stopped = now () in
  write h A.ctrl 0;
  write h A.timeout_vector Firmware.eth_tx_tick;
  write h A.buf_ctrl 1;
  let restart = now () in
  write h A.ctrl 1;
  wait h 49_000;
  [%test_result: int] (status h lsr 8) ~expect:(Firmware.eth_tx_link + 1);
  (* Issue the shutdown request during the first post-frame pulse. The
     last SCK rise is at 48 half periods, then two synchronizer clocks. *)
  let commit = (48 * h.half) + 2 in
  let preamble = restart + commit + 1 + 3 in
  let idle = preamble + (32 * (1514 + 12)) + 12 in
  let shutdown = idle + 640_021 + 2 in
  wait h (shutdown - commit - now ());
  park h;
  let off = now () in
  write h A.ctrl 0;
  wait h 2000;
  assert (status h land 0x80 = 0);
  let trace = Queue.to_array h.trace |> Array.map ~f:(fun (v, oe) ->
    assert (oe land 3 = 3 && v land 3 <> 3);
    v land 3)
  in
  let quiet a b =
    for t = a to b - 1 do
      assert (trace.(t) = 0)
    done
  in
  quiet stopped restart;
  quiet off (Array.length trace);
  match Test_ethernet.stretches trace with
  | [ (a, 4, Some 1); (b, 4, Some 1); (s, len, None); (c, 4, Some 1) ] ->
    assert (upload <= a && b + 4 <= uploaded);
    [%test_result: int] (b - a) ~expect:640_026;
    [%test_result: int] s ~expect:preamble;
    [%test_result: int] (c - (s + len)) ~expect:640_021;
    [%test_result: int] (shutdown - c) ~expect:2;
    let packet = Array.sub trace ~pos:s ~len:(len + 16) in
    (match Test_ethernet.receive packet ~from:0 with
     | Ok got -> [%test_result: int list] got ~expect:frame
     | Error reason -> failwith reason);
    printf
      "Upload %d clocks, NLP starts %d and %d, gap %d clocks, width 4 clocks.\n\
       Decoded %d bytes with good FCS, post-frame silence %d clocks.\n\
       Shutdown requested at pulse offset %d, both pins stayed low after stop.\n"
      (uploaded - upload) a b (b - a) (List.length frame) (c - s - len) (shutdown - c)
  | other -> raise_s [%message "unexpected waveform" (other : (int * int * int option) list)]
;;
