(* Joybus, both ends on one chip ([Firmware.joybus_console] on thread 0,
   [Firmware.joybus_controller] on thread 1, their open-drain pins wired
   together), against a reader of the line written here from the Joybus
   rules: a bit is a cell that starts with the line falling, 4 us long (5
   us from a GameCube console); a 0 is low for three quarters of it, a 1
   for one quarter, most significant bit first; a message's last cell is
   its stop bit, low for a quarter cell from the console and for 2 us from
   a controller, after which the line stays high. The controller answers
   within 50 us of the console's stop bit (the console here waits that
   long). A wired GameCube controller answers 0x00 and 0xFF with its
   identity, 0x40 (a poll, three bytes) with 8 bytes of state and 0x41
   (origin) with 10. The cocotb test runs the same firmware on the RTL and
   the gate netlist, read by two Joybus decoders for sigrok that this
   project did not write. *)

open! Core
module Isa = Pe_model.Isa
module Asm = Pe_model.Asm
module Firmware = Pe_model.Firmware

type who =
  | Console
  | Controller
[@@deriving sexp_of, equal, compare]

type message = who * int list [@@deriving sexp_of, equal, compare]

(* The line, one level per sample, [per_us] samples a microsecond: its low
   pulses as (fall, rise). *)
let lows (line : bool array) =
  let n = Array.length line in
  let rec go t fell acc =
    if t >= n
    then List.rev acc
    else (
      match fell, line.(t) with
      | None, false when t > 0 && line.(t - 1) -> go (t + 1) (Some t) acc
      | Some f, true -> go (t + 1) None ((f, t) :: acc)
      | _ -> go (t + 1) fell acc)
  in
  go 0 None []
;;

(* The messages on the line, and how long after each console stop bit
   the answer began (in samples). A message's falls are evenly spaced, 4
   or 5 us apart, and it ends at the first fall that is not; every low but
   the last is a quarter or three quarters of that cell. *)
let messages ~per_us line =
  let pulses = lows line in
  let cell_ok c = c = 4 * per_us || c = 5 * per_us in
  let rec split cur cell acc = function
    | [] -> List.rev (if List.is_empty cur then acc else List.rev cur :: acc)
    | ((f, _) as p) :: rest ->
      (match cur, cell with
       | [], _ -> split [ p ] None acc rest
       | [ (f', _) ], None when cell_ok (f - f') -> split (p :: cur) (Some (f - f')) acc rest
       | (f', _) :: _, Some c when f - f' = c -> split (p :: cur) cell acc rest
       | _ -> split [ p ] None (List.rev cur :: acc) rest)
  in
  let read group =
    let falls = List.map group ~f:fst in
    let cells = List.map (List.zip_exn (List.drop_last_exn falls) (List.tl_exn falls)) ~f:(fun (a, b) -> b - a) in
    let stop_f, stop_r = List.last_exn group in
    let stop = stop_r - stop_f in
    match cells with
    | [] -> Error (sprintf "a lone low of %d samples at %d" stop stop_f)
    | cell :: _ ->
      let bits =
        List.map (List.drop_last_exn group) ~f:(fun (f, r) ->
          if 4 * (r - f) = cell then Ok 1 else if 4 * (r - f) = 3 * cell then Ok 0 else Error (sprintf "a low of %d samples at %d" (r - f) f))
      in
      match Result.all bits with
      | Error e -> Error e
      | Ok bits ->
        let who =
          if 4 * stop = cell then Ok Console else if stop = 2 * per_us then Ok Controller else Error (sprintf "a stop bit of %d samples at %d" stop stop_f)
        in
        if List.length bits % 8 <> 0 || List.is_empty bits
        then Error (sprintf "%d bits at %d" (List.length bits) (fst (List.hd_exn group)))
        else
          Result.map who ~f:(fun who ->
            ( who
            , List.map (List.chunks_of bits ~length:8) ~f:(fun b -> List.fold b ~init:0 ~f:(fun v k -> (v lsl 1) lor k))
            , fst (List.hd_exn group)
            , stop_r ))
  in
  let rec check acc = function
    | [] -> Ok (List.rev acc)
    | g :: rest ->
      (match read g with
       | Error e -> Error e
       | Ok m -> check (m :: acc) rest)
  in
  Result.bind (check [] (split [] None [] pulses)) ~f:(fun ms ->
    (* A controller's message answers the console's just before it, and
       begins within 50 us of its stop bit. *)
    let rec gaps prev acc = function
      | [] -> Ok (List.rev acc)
      | (Controller, _, start, _) :: rest ->
        (match prev with
         | Some (Console, ended) when start - ended <= 50 * per_us -> gaps None ((start - ended) :: acc) rest
         | _ -> Error (sprintf "a controller's message at %d answers nothing" start))
      | (Console, _, _, ended) :: rest -> gaps (Some (Console, ended)) acc rest
    in
    Result.map (gaps None [] ms) ~f:(fun g -> List.map ms ~f:(fun (w, b, _, _) -> (w, b)), g))
;;

let identity = [ 0x09; 0x00; 0x03 ]

(* What a GameCube controller answers, given the states it holds. *)
let answers commands states =
  let states = ref states in
  List.map commands ~f:(fun c ->
    let next () =
      match !states with
      | s :: rest ->
        states := rest;
        s
      | [] -> failwith "no state left"
    in
    match c with
    | 0x00 :: _ | 0xFF :: _ -> Some identity
    | 0x40 :: _ -> Some (next ())
    | 0x41 :: _ -> Some (next () @ [ 0; 0 ])
    | _ -> None)
;;

(* How many bytes the console asks for. *)
let answer_length = function
  | (0x00 | 0xFF) :: _ -> 3
  | 0x01 :: _ -> 4
  | 0x40 :: _ -> 8
  | 0x41 :: _ -> 10
  | _ -> 3
;;

type result =
  { line : (message list * int list, string) Result.t (* the messages, and each answer's delay in samples *)
  ; heard : (int list * bool) list (* what the console's RX words say: the answer, and its status *)
  }
[@@deriving sexp_of]

(* The chip as both ends: the console sends [commands], the controller has
   [states] queued in order, a 0.25 us tick at [clkdiv] clocks, and the
   line sampled every clock. *)
let run ?(console = Firmware.joybus_console) ?(controller = Firmware.joybus_controller) ?(clkdiv = 1) ~states commands =
  let m =
    Isa.create_separate
      ~programs:[| Asm.assemble console; Asm.assemble controller |]
      ~pin_modes:(Array.init Isa.num_pins ~f:(fun i -> if i < 2 then Isa.Pin_mode.Open_drain else Input))
      ~threads:
        [ { (Firmware.joybus_console_config ~clkdiv) with timeout_vector = Asm.label console "fail" }
        ; { (Firmware.joybus_controller_config ~clkdiv) with timeout_vector = Asm.label controller "idle" }
        ]
  in
  let to_console =
    Queue.of_list (List.concat_map commands ~f:(fun c -> Firmware.joybus_console_words ~command:c ~answer:(answer_length c)))
  in
  (* One state more than the commands take: a controller with none queued
     is deaf, by design, and the last command may be an identify. *)
  let to_controller =
    Queue.of_list (List.concat_map (states @ [ List.init 8 ~f:(fun _ -> 0) ]) ~f:Firmware.joybus_controller_words)
  in
  let per_us = 4 * clkdiv in
  let us = List.sum (module Int) commands ~f:(fun c -> (4 * ((8 * (List.length c + answer_length c)) + 2)) + 90) + 50 in
  let line = Array.create ~len:(us * per_us) true in
  let rx = Queue.create () in
  let feed q thread =
    match Queue.peek q with
    | Some v -> if Isa.push_tx m ~thread v then ignore (Queue.dequeue q : int option)
    | None -> ()
  in
  for t = 0 to (us * per_us) - 1 do
    feed to_console 0;
    feed to_controller 1;
    (* The wire: low if either end pulls it. *)
    let bus = Isa.pin_out m land 3 = 3 in
    let inputs = if bus then 0xFF else 0xFC in
    Isa.step m ~inputs;
    line.(t) <- Isa.pin_out m land 3 = 3;
    Option.iter (Isa.pop_rx m ~thread:0) ~f:(Queue.enqueue rx)
  done;
  let rx = ref (Queue.to_list rx) in
  let heard =
    List.map commands ~f:(fun c ->
      let a = answer_length c in
      let n = ((a + 1) / 2) + 1 in
      let words = List.take !rx n in
      rx := List.drop !rx n;
      Firmware.joybus_console_answer ~answer:a words)
  in
  { line = messages ~per_us line; heard }
;;

(* What the line and the console must show for [commands]. *)
let expect ~per_us ~states commands =
  let a = answers commands states in
  let msgs = List.concat_map (List.zip_exn commands a) ~f:(fun (c, a) -> (Console, c) :: Option.to_list (Option.map a ~f:(fun a -> Controller, a))) in
  let heard =
    List.map (List.zip_exn commands a) ~f:(fun (c, a) ->
      match a with
      | Some a -> a, true
      | None -> List.init (answer_length c) ~f:(fun _ -> 0), false)
  in
  msgs, heard, per_us
;;

let agrees r (msgs, heard, _) =
  match r.line with
  | Ok (m, _) -> [%equal: message list] m msgs && [%equal: (int list * bool) list] r.heard heard
  | Error _ -> false
;;

(* A GameCube starting up: identify, origin, then polls (the last with the
   rumble motor on); a reset; and an N64 button read, which a GameCube
   controller does not answer. *)
let session = [ [ 0x00 ]; [ 0x41 ]; [ 0x40; 0x03; 0x00 ]; [ 0x40; 0x03; 0x01 ]; [ 0xFF ]; [ 0x01 ] ]

let states =
  [ [ 0x00; 0x80; 0x80; 0x80; 0x80; 0x80; 0x00; 0x00 ] (* at rest *)
  ; [ 0x01; 0x80; 0xC0; 0x80; 0x80; 0x80; 0x00; 0x00 ] (* A, the stick right *)
  ; [ 0x12; 0x90; 0x80; 0x20; 0x80; 0x80; 0x40; 0x00 ] (* B, Start, Z, the stick down, L a quarter in *)
  ]
;;

let%test_unit "programs: 33 and 64 + 23 words" =
  [%test_result: int * int]
    (Array.length (Asm.assemble Firmware.joybus_console), Array.length (Asm.assemble Firmware.joybus_controller))
    ~expect:(33, 87)
;;

let%test_unit "the timeout vectors are where the configs say" =
  [%test_result: int * int]
    (Firmware.joybus_console_fail, Firmware.joybus_controller_idle)
    ~expect:(Asm.label Firmware.joybus_console "fail", Asm.label Firmware.joybus_controller "idle")
;;

let%expect_test "a GameCube session, at 4 MHz and at 40 MHz" =
  List.iter [ 1; 10 ] ~f:(fun clkdiv ->
    let r = run ~clkdiv ~states session in
    if not (agrees r (expect ~per_us:(4 * clkdiv) ~states session)) then print_s [%sexp (r : result)]);
  let r = run ~states session in
  (match r.line with
   | Ok (msgs, gaps) ->
     List.iter msgs ~f:(fun (who, bytes) ->
       printf "%-10s %s\n" (match who with Console -> "console" | Controller -> "controller") (String.concat ~sep:" " (List.map bytes ~f:(sprintf "%02x"))));
     printf "answers begin %s us after the console's stop bit\n" (String.concat ~sep:", " (List.map gaps ~f:(fun g -> sprintf "%.2f" (Float.of_int g /. 4.))))
   | Error e -> print_endline e);
  List.iter r.heard ~f:(fun (bytes, ok) ->
    printf "heard %s %s\n" (String.concat ~sep:" " (List.map bytes ~f:(sprintf "%02x"))) (if ok then "ok" else "no answer"));
  [%expect {|
    console    00
    controller 09 00 03
    console    41
    controller 00 80 80 80 80 80 00 00 00 00
    console    40 03 00
    controller 01 80 c0 80 80 80 00 00
    console    40 03 01
    controller 12 90 80 20 80 80 40 00
    console    ff
    controller 09 00 03
    console    01
    answers begin 5.25, 5.25, 5.25, 5.25, 5.25 us after the console's stop bit
    heard 09 00 03 ok
    heard 00 80 80 80 80 80 00 00 00 00 ok
    heard 01 80 c0 80 80 80 00 00 ok
    heard 12 90 80 20 80 80 40 00 ok
    heard 09 00 03 ok
    heard 00 00 00 00 no answer
    |}]
;;

let%test_unit "random sessions: identify, reset, polls, origins and commands it does not answer" =
  let byte = Int.gen_incl 0 255 in
  let command =
    Quickcheck.Generator.union
      [ Quickcheck.Generator.return [ 0x00 ]
      ; Quickcheck.Generator.return [ 0xFF ]
      ; Quickcheck.Generator.return [ 0x41 ]
      ; Quickcheck.Generator.map2 (Int.gen_incl 0 7) (Int.gen_incl 0 3) ~f:(fun mode rumble -> [ 0x40; mode; rumble ])
      ; Quickcheck.Generator.map
          (Quickcheck.Generator.filter byte ~f:(fun b -> not (List.mem [ 0x00; 0x40; 0x41; 0xFF ] b ~equal:Int.equal)))
          ~f:(fun b -> [ b ])
      ]
  in
  Quickcheck.test
    (Quickcheck.Generator.both
       (Quickcheck.Generator.list_with_length 5 command)
       (Quickcheck.Generator.list_with_length 5 (Quickcheck.Generator.list_with_length 8 byte)))
    ~trials:20
    ~sexp_of:[%sexp_of: int list list * int list list]
    ~f:(fun (commands, states) ->
      let r = run ~states commands in
      if not (agrees r (expect ~per_us:4 ~states commands))
      then raise_s [%message "disagrees" (commands : int list list) (r : result)])
;;

(* The controller alone, with a GameCube console written here on the
   line: 5 us cells, a 1 low for 1.25 us, a 0 for 3.75 us, the stop bit
   1.25 us; a command every 400 us. *)
let gamecube_console ?(controller = Firmware.joybus_controller) ~states commands =
  let clkdiv = 1 in
  let per_us = 4 in
  let m =
    Isa.create_separate
      ~programs:[| Asm.assemble controller |]
      ~pin_modes:(Array.init Isa.num_pins ~f:(fun i -> if i = 1 then Isa.Pin_mode.Open_drain else Input))
      ~threads:[ { (Firmware.joybus_controller_config ~clkdiv) with timeout_vector = Asm.label controller "idle" } ]
  in
  let n = 400 * per_us * (List.length commands + 1) in
  let console = Array.create ~len:n true in
  List.iteri commands ~f:(fun i c ->
    let bits = List.concat_map c ~f:(fun b -> List.init 8 ~f:(fun k -> (b lsr (7 - k)) land 1)) in
    List.iteri (bits @ [ 1 ]) ~f:(fun k b ->
      let s = ((i + 1) * 400 * per_us) + (k * 5 * per_us) in
      for t = s to s + (if b = 1 then 5 else 15) - 1 do
        console.(t) <- false
      done));
  let pending = Queue.of_list (List.concat_map (states @ [ List.init 8 ~f:(fun _ -> 0) ]) ~f:Firmware.joybus_controller_words) in
  let line = Array.create ~len:n true in
  for t = 0 to n - 1 do
    (match Queue.peek pending with
     | Some v -> if Isa.push_tx m ~thread:0 v then ignore (Queue.dequeue pending : int option)
     | None -> ());
    let bus = console.(t) && Isa.pin_out m land 2 = 2 in
    Isa.step m ~inputs:(if bus then 0xFF else 0xFD);
    line.(t) <- console.(t) && Isa.pin_out m land 2 = 2
  done;
  messages ~per_us line
;;

let%expect_test "the controller answers a GameCube's 5 us bits" =
  let commands = List.take session 5 in
  let want, _, _ = expect ~per_us:4 ~states commands in
  (match gamecube_console ~states commands with
   | Ok (msgs, gaps) ->
     printf "%s; answers begin %s us after the stop bit\n"
       (if [%equal: message list] msgs want then "as a controller answers" else "WRONG")
       (String.concat ~sep:", " (List.map gaps ~f:(fun g -> sprintf "%.2f" (Float.of_int g /. 4.))))
   | Error e -> print_endline e);
  [%expect {| as a controller answers; answers begin 4.75, 4.75, 4.75, 4.75, 4.75 us after the stop bit |}]
;;

let%expect_test "planted bugs" =
  let want = expect ~per_us:4 ~states session in
  let caught ?console ?controller () = not (agrees (run ?console ?controller ~states session) want) in
  let fw good ~pattern ~with_ =
    let s = String.substr_replace_first good ~pattern ~with_ in
    assert (not (String.equal s good));
    s
  in
  let con = fw Firmware.joybus_console
  and ctl = fw Firmware.joybus_controller in
  printf "the programs as they are: %s\n" (if caught () then "WRONG" else "right");
  List.iter
    [ "console: a stop bit of 1.5 us", `Console (con ~pattern:"mov isr, null [1]" ~with_:"mov isr, null [3]")
    ; "console: a 0 held low 2.75 us", `Console (con ~pattern:"out pins, 1 [7]" ~with_:"out pins, 1 [6]")
    ; ( "console: the answer read as the fall is seen"
      , `Console (con ~pattern:"        nop [5]\n        in pins, 1" ~with_:"        nop\n        in pins, 1") )
    ; "console: the answer read 1.25 us late", `Console (con ~pattern:"nop [5]" ~with_:"nop [10]")
    ; ( "console: a command's second word not pulled"
      , `Console (con ~pattern:"        pull                    ; 3" ~with_:"        nop                     ; 3") )
    ; "console: the answer's length not kept", `Console (con ~pattern:"        mov isr, x" ~with_:"        nop")
    ; "console: the last word not filled", `Console (con ~pattern:"pad:    jmp !x stat" ~with_:"pad:    jmp stat")
    ; "console: no answer reported as one", `Console (con ~pattern:"set y, 1 " ~with_:"set y, 0 ")
    ; "controller: a stop bit of 1 us", `Controller (ctl ~pattern:"stop:   set pins, 0 [7]" ~with_:"stop:   set pins, 0 [3]")
    ; "controller: a bit's low 1.25 us", `Controller (ctl ~pattern:"sbit:   set pins, 0 [3]" ~with_:"sbit:   set pins, 0 [4]")
    ; "controller: three words to a state", `Controller (ctl ~pattern:"set x, 3 " ~with_:"set x, 2 ")
    ; "controller: identity's third byte 0x02", `Controller (ctl ~pattern:"iword:  set y, 3" ~with_:"iword:  set y, 2")
    ; "controller: the host's word not given back", `Controller (ctl ~pattern:"mov osr, x [4]" ~with_:"nop [4]")
    ; "controller: origin without its two zeros", `Controller (ctl ~pattern:"orig:   mov isr, null" ~with_:"orig:   in null, 16")
    ; "controller: one edge too many counted in a poll", `Controller (ctl ~pattern:"poll:   set y, 15" ~with_:"poll:   set y, 16")
    ; "controller: reset not answered", `Controller (ctl ~pattern:"jmp !y rst" ~with_:"nop")
    ; "controller: the command read 1.25 us late", `Controller (ctl ~pattern:"cbit:   nop [4]" ~with_:"cbit:   nop [9]")
    ; "controller: 0x40 built as 0x20", `Controller (ctl ~pattern:"in null, 5" ~with_:"in null, 4")
    ]
    ~f:(fun (name, which) ->
      let c =
        match which with
        | `Console s -> caught ~console:s ()
        | `Controller s -> caught ~controller:s ()
      in
      printf "%-48s %s\n" name (if c then "caught" else "MISSED"));
  [%expect {|
    the programs as they are: right
    console: a stop bit of 1.5 us                    caught
    console: a 0 held low 2.75 us                    caught
    console: the answer read as the fall is seen     caught
    console: the answer read 1.25 us late            caught
    console: a command's second word not pulled      caught
    console: the answer's length not kept            caught
    console: the last word not filled                caught
    console: no answer reported as one               caught
    controller: a stop bit of 1 us                   caught
    controller: a bit's low 1.25 us                  caught
    controller: three words to a state               caught
    controller: identity's third byte 0x02           caught
    controller: the host's word not given back       caught
    controller: origin without its two zeros         caught
    controller: one edge too many counted in a poll  caught
    controller: reset not answered                   caught
    controller: the command read 1.25 us late        caught
    controller: 0x40 built as 0x20                   caught
    |}]
;;
