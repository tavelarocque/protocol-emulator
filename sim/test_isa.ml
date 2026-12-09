(* Tests for the ISA reference model, the assembler, and the first firmware.

   The model will become the oracle for the hardware core, so it gets the
   same treatment as hardware: exhaustive checks where the space is small,
   Quickcheck where it is not, and independent oracles for behaviour. *)

open! Core
module Isa = Pe_model.Isa
module Asm = Pe_model.Asm
module Firmware = Pe_model.Firmware
module Uart_model = Pe_model.Uart_model

(* --- Encoding ----------------------------------------------------------- *)

(* All 65,536 instruction words: decode is total, and re-encoding a decoded
   instruction gives back an equivalent instruction. *)
let%test_unit "every 16-bit word decodes, and encode/decode round-trips" =
  for w = 0 to Isa.word_mask do
    let i = Isa.Instruction.decode w in
    [%test_result: Isa.Instruction.t] (Isa.Instruction.decode (Isa.Instruction.encode i)) ~expect:i
  done
;;

(* All 65,536 words again: the disassembler emits text the assembler reads
   back to the same instruction. *)
let%test_unit "disassemble then assemble round-trips for every word" =
  for w = 0 to Isa.word_mask do
    let i = Isa.Instruction.decode w in
    let text = Isa.Instruction.to_string i in
    match Asm.assemble text with
    | [| j |] -> [%test_result: Isa.Instruction.t] j ~expect:i ~message:text
    | _ -> raise_s [%message "expected one instruction" (text : string)]
  done
;;

(* A label may be written in any case, like everything else on the line. A
   blind programmer found that [Loop:] followed by [jmp Loop] was rejected:
   the line was read in lower case but the label was stored as written. *)
let%test_unit "labels are not case-sensitive" =
  let lower = Asm.assemble "loop:\n  nop\n  jmp x-- loop\n" in
  List.iter
    [ "Loop:\n  nop\n  jmp x-- Loop\n"
    ; "LOOP:\n  NOP\n  JMP X-- loop\n"
    ; "loop:\n  nop\n  jmp x--, LOOP\n"
    ]
    ~f:(fun text ->
      [%test_result: Isa.Instruction.t array] (Asm.assemble text) ~expect:lower ~message:text);
  match Asm.assemble "Loop:\n  nop\nloop:\n  nop\n" with
  | exception _ -> ()
  | _ -> failwith "two labels differing only in case were accepted"
;;

let%test_unit "assembler rejects bad input" =
  List.iter
    [ "jmp nowhere"
    ; "set pins, 32"
    ; "wait 2 pin 0"
    ; "out pins, 17"
    ; "nop [16]"
    ; "frobnicate"
    ; "a: nop\na: nop"
    ]
    ~f:(fun src ->
      match Asm.assemble src with
      | _ -> raise_s [%message "assembler accepted bad input" (src : string)]
      | exception _ -> ())
;;

(* --- Semantics ---------------------------------------------------------- *)

let all_input = Array.create ~len:Isa.num_pins Isa.Pin_mode.Input

(* These tests are about instruction semantics, so pins are read directly;
   the synchroniser has its own test below. *)
let machine ?(pin_modes = all_input) ?(configs = [ Isa.Thread_config.default ]) src =
  let m = Isa.create ~program:(Asm.assemble src) ~pin_modes ~threads:configs in
  Isa.set_sync_bypass m 0xFF;
  m
;;

let run m ~cycles ~inputs =
  for _ = 1 to cycles do
    Isa.step m ~inputs
  done
;;

let%test_unit "jmp x-- runs its loop body x+1 times" =
  let m = machine "set x, 5\nloop: jmp x-- loop\nnop" in
  (* 1 cycle for SET, then 6 iterations of the JMP. *)
  run m ~cycles:6 ~inputs:0;
  [%test_result: int] (Isa.thread m 0).pc ~expect:1;
  run m ~cycles:1 ~inputs:0;
  [%test_result: int] (Isa.thread m 0).pc ~expect:2
;;

let%test_unit "delay field adds idle cycles after the instruction" =
  let m = machine "nop [3]\nnop" in
  run m ~cycles:4 ~inputs:0;
  [%test_result: int] (Isa.thread m 0).pc ~expect:1;
  run m ~cycles:1 ~inputs:0;
  [%test_result: int] (Isa.thread m 0).pc ~expect:2
;;

let wait_program =
  {|
        set y, 7            ; Y must survive the timed wait untouched
        wait 1 pin 2 timeout
        set x, 1            ; pin went high in time
hang1:  jmp hang1
        set x, 2            ; address 4: timeout vector
hang2:  jmp hang2
|}
;;

let wait_config = { Isa.Thread_config.default with timeout_vector = 4; timeout = 5 }

let%test_unit "wait with timeout: pin arrives in time" =
  let m = machine ~configs:[ wait_config ] wait_program in
  run m ~cycles:20 ~inputs:0b100;
  [%test_result: int] (Isa.thread m 0).x ~expect:1
;;

let%test_unit "wait with timeout: pin never arrives, jump to timeout vector" =
  let m = machine ~configs:[ wait_config ] wait_program in
  run m ~cycles:20 ~inputs:0;
  [%test_result: int] (Isa.thread m 0).x ~expect:2;
  [%test_result: int] (Isa.thread m 0).y ~expect:7
;;

let%test_unit "wait with timeout: stalls exactly TIMEOUT cycles before giving up" =
  for timeout = 0 to 12 do
    let m =
      machine ~configs:[ { wait_config with timeout } ] wait_program
    in
    (* Cycle 1 runs SET; the wait then stalls [timeout] cycles and jumps on
       the next, so the PC reaches the vector after 2 + timeout cycles. *)
    run m ~cycles:(1 + timeout) ~inputs:0;
    [%test_result: int] (Isa.thread m 0).pc ~expect:1 ~message:(sprintf "T=%d still waiting" timeout);
    run m ~cycles:1 ~inputs:0;
    [%test_result: int] (Isa.thread m 0).pc ~expect:4 ~message:(sprintf "T=%d jumped" timeout)
  done
;;

let%test_unit "each timed wait gets a fresh budget" =
  (* Two timed waits back to back: the second must not inherit the first's
     spent budget. Pin 2 rises after 3 cycles in the first wait. *)
  let m =
    machine
      ~configs:[ { Isa.Thread_config.default with timeout_vector = 5; timeout = 6 } ]
      {|
        wait 1 pin 2 timeout
        wait 0 pin 2 timeout
        set x, 1
hang1:  jmp hang1
        nop
        set x, 2            ; address 5: timeout vector
hang2:  jmp hang2
|}
  in
  run m ~cycles:3 ~inputs:0;
  run m ~cycles:1 ~inputs:0b100;
  (* Now in the second wait with the pin high: it should time out after a
     full budget of 6 stalled cycles, not sooner. *)
  run m ~cycles:6 ~inputs:0b100;
  [%test_result: int] (Isa.thread m 0).pc ~expect:1;
  run m ~cycles:1 ~inputs:0b100;
  [%test_result: int] (Isa.thread m 0).pc ~expect:5
;;

let%test_unit "synchroniser: a pin change is seen two cycles later, or at once if bypassed" =
  (* Pin 2 rises; count the cycles until a WAIT on it completes. *)
  let cycles_to_see ~bypass =
    let m =
      Isa.create
        ~program:(Asm.assemble "wait 0 pin 2\nwait 1 pin 2\nhang: jmp hang")
        ~pin_modes:all_input
        ~threads:[ Isa.Thread_config.default ]
    in
    Isa.set_sync_bypass m (if bypass then 0b100 else 0);
    (* Low long enough to flush the reset value through the synchroniser
       and pass the first wait. *)
    run m ~cycles:4 ~inputs:0;
    [%test_result: int] (Isa.thread m 0).pc ~expect:1;
    let n = ref 0 in
    while (Isa.thread m 0).pc = 1 do
      Isa.step m ~inputs:0b100;
      incr n
    done;
    !n
  in
  [%test_result: int] (cycles_to_see ~bypass:true) ~expect:1;
  [%test_result: int] (cycles_to_see ~bypass:false) ~expect:3
;;

let%test_unit "synchroniser: the threads' own output on a pin is read back at once" =
  (* Push-pull pin 0: SET writes it, and the very next cycle's WAIT sees it,
     synchroniser or not. *)
  let pin_modes = Array.copy all_input in
  pin_modes.(0) <- Isa.Pin_mode.Push_pull;
  let m =
    Isa.create
      ~program:(Asm.assemble "set pins, 0\nwait 0 pin 0\nset x, 1\nhang: jmp hang")
      ~pin_modes
      ~threads:[ Isa.Thread_config.default ]
  in
  run m ~cycles:3 ~inputs:0xFF;
  [%test_result: int] (Isa.thread m 0).x ~expect:1
;;

let%test_unit "wait without timeout stalls forever" =
  let m = machine "wait 1 pin 2\nset x, 1" in
  run m ~cycles:1000 ~inputs:0;
  [%test_result: int] (Isa.thread m 0).pc ~expect:0
;;

let%test_unit "open-drain pin: 0 drives low, 1 releases to whatever is outside" =
  let pin_modes = Array.copy all_input in
  pin_modes.(3) <- Isa.Pin_mode.Open_drain;
  let configs = [ { Isa.Thread_config.default with set_base = 3 } ] in
  let m = machine ~pin_modes ~configs "set pins, 0\nset pins, 1\nhang: jmp hang" in
  let level ~inputs = (Isa.lines m ~inputs lsr 3) land 1 in
  run m ~cycles:1 ~inputs:0xFF;
  [%test_result: int] (level ~inputs:0xFF) ~expect:0;
  run m ~cycles:1 ~inputs:0xFF;
  [%test_result: int] (level ~inputs:0xFF) ~expect:1;
  (* Released, but another device on the bus is pulling it low. *)
  [%test_result: int] (level ~inputs:0x00) ~expect:0
;;

let%test_unit "two threads writing one pin: higher-numbered thread wins" =
  let pin_modes = Array.copy all_input in
  pin_modes.(0) <- Isa.Pin_mode.Push_pull;
  let configs =
    [ Isa.Thread_config.default; { Isa.Thread_config.default with start = 2 } ]
  in
  let m =
    machine ~pin_modes ~configs "a: set pins, 0\njmp a\nb: set pins, 1\njmp b"
  in
  run m ~cycles:1 ~inputs:0;
  [%test_result: int] (Isa.pin_out m land 1) ~expect:1
;;

let%test_unit "in/push: bits shifted in LSB-first come out right-justified" =
  let m =
    machine
      {|
        set x, 1
        in x, 1            ; bit 0 = 1
        set x, 0
        in x, 1            ; bit 1 = 0
        set x, 1
        in x, 1            ; bit 2 = 1
        push
hang:   jmp hang
|}
  in
  run m ~cycles:20 ~inputs:0;
  [%test_result: int option] (Isa.pop_rx m ~thread:0) ~expect:(Some 0b101)
;;

let%test_unit "out: bits leave the OSR LSB-first" =
  let m = machine "pull\nout x, 3\nout y, 5\nhang: jmp hang" in
  assert (Isa.push_tx m ~thread:0 0b10110_011);
  run m ~cycles:10 ~inputs:0;
  [%test_result: int] (Isa.thread m 0).x ~expect:0b011;
  [%test_result: int] (Isa.thread m 0).y ~expect:0b10110
;;

(* --- First firmware: UART TX on the model, judged by the UART oracles ---- *)

let uart_tx_machine ?(source = Firmware.uart_tx) () =
  let pin_modes = Array.copy all_input in
  pin_modes.(0) <- Isa.Pin_mode.Push_pull;
  Isa.create
    ~program:(Asm.assemble source)
    ~pin_modes
    ~threads:[ Isa.Thread_config.default ]
;;

(* Feed [divisor - 4] then [bytes] to the FIFO as space allows, and record
   the TX pin on every cycle. *)
let run_uart_tx ?source ~divisor ~bytes () =
  let m = uart_tx_machine ?source () in
  let pending = Queue.of_list ((divisor - 4) :: bytes) in
  let cycles = 32 + (List.length bytes * ((10 * divisor) + 8)) + (2 * divisor) in
  (* An explicit loop, not List.init: List.init does not promise to call its
     function in index order, and this function has side effects. *)
  let trace = Queue.create () in
  for _ = 1 to cycles do
    (match Queue.peek pending with
     | Some v -> if Isa.push_tx m ~thread:0 v then ignore (Queue.dequeue pending : int option)
     | None -> ());
    Isa.step m ~inputs:0;
    Queue.enqueue trace (Isa.lines m ~inputs:0 land 1 = 1)
  done;
  Queue.to_list trace
;;

let%test_unit "UART TX firmware: exact 8N1 waveform for random bytes and baud rates" =
  Quickcheck.test
    (Quickcheck.Generator.both (Int.gen_incl 0 255) (Int.gen_incl 4 64))
    ~trials:300
    ~sexp_of:[%sexp_of: int * int]
    ~f:(fun (byte, divisor) ->
      let line = run_uart_tx ~divisor ~bytes:[ byte ] () in
      let start =
        match List.findi line ~f:(fun _ level -> not level) with
        | Some (i, _) -> i
        | None -> raise_s [%message "no start bit"]
      in
      (* Line is idle-high before the frame. *)
      [%test_result: bool] (List.for_all (List.take line start) ~f:Fn.id) ~expect:true;
      let frame = List.sub line ~pos:start ~len:(10 * divisor) in
      [%test_result: bool list] frame ~expect:(Uart_model.frame ~divisor byte))
;;

let%test_unit "UART TX firmware: back-to-back bytes decode with a real receiver" =
  Quickcheck.test
    (Quickcheck.Generator.both
       (Quickcheck.Generator.list_non_empty (Int.gen_incl 0 255))
       (Int.gen_incl 4 48))
    ~trials:200
    ~sexp_of:[%sexp_of: int list * int]
    ~f:(fun (bytes, divisor) ->
      let bytes = List.take bytes 6 in
      let line = run_uart_tx ~divisor ~bytes () in
      [%test_result: (int list, Uart_model.Decode_error.t) Result.t]
        (Uart_model.decode ~divisor line)
        ~expect:(Ok bytes))
;;

(* Planted firmware bugs, kept here so the suite fails if a change blinds
   these tests. Each is judged by both oracles above: the cycle-exact
   waveform and a real (mid-bit sampling) receiver. The counts show what a
   receiver alone would miss. *)
let%expect_test "planted UART TX firmware bugs: each is caught, and by which oracle" =
  let mutate ~pattern ~with_ =
    let m = String.substr_replace_first Firmware.uart_tx ~pattern ~with_ in
    assert (not (String.equal m Firmware.uart_tx));
    m
  in
  let cases = List.init 300 ~f:(fun k -> (k * 37) % 256, 4 + (k % 61)) in
  List.iter
    [ ( "start bit one clock short"
      , mutate ~pattern:"set pins, 0 [1]     ; start bit" ~with_:"set pins, 0         ; start bit" )
    ; ( "wrong loop condition"
      , mutate ~pattern:"jmp !osre bit" ~with_:"jmp !x bit   " )
    ]
    ~f:(fun (name, source) ->
      let exact, receiver =
        List.fold cases ~init:(0, 0) ~f:(fun (exact, receiver) (byte, divisor) ->
          let line = run_uart_tx ~source ~divisor ~bytes:[ byte ] () in
          let exact_ok =
            match List.findi line ~f:(fun _ level -> not level) with
            | None -> false
            | Some (start, _) ->
              List.length line >= start + (10 * divisor)
              && [%equal: bool list]
                   (List.sub line ~pos:start ~len:(10 * divisor))
                   (Uart_model.frame ~divisor byte)
          in
          let receiver_ok =
            match Uart_model.decode ~divisor line with
            | Ok [ b ] -> b = byte
            | Ok _ | Error _ -> false
          in
          ( (exact + if exact_ok then 0 else 1)
          , receiver + if receiver_ok then 0 else 1 ))
      in
      if exact = 0 then raise_s [%message "planted bug survived" name];
      printf
        "%-26s exact waveform caught %3d/%d   receiver caught %3d/%d\n"
        name
        exact
        (List.length cases)
        receiver
        (List.length cases));
  [%expect {|
    start bit one clock short  exact waveform caught 300/300   receiver caught   0/300
    wrong loop condition       exact waveform caught 298/300   receiver caught 298/300
    |}]
;;

(* --- Side-set ------------------------------------------------------------ *)

let side_config ~n =
  { Isa.Thread_config.default with sideset_base = 2; sideset_count = n; set_base = 2 }
;;

let%test_unit "side-set drives its pins and wins over the instruction's own write" =
  let m =
    machine ~configs:[ side_config ~n:1 ] ".side_set 1\nset pins, 0 side 1\nhang: jmp hang side 1"
  in
  run m ~cycles:1 ~inputs:0;
  [%test_result: int] ((Isa.pin_out m lsr 2) land 1) ~expect:1
;;

let%test_unit "side-set is driven while the instruction stalls" =
  let m = machine ~configs:[ side_config ~n:1 ] ".side_set 1\npull side 0\nnop side 1" in
  run m ~cycles:1 ~inputs:0;
  (* Still stalled on the empty FIFO, but the side pin went low. *)
  [%test_result: int] (Isa.thread m 0).pc ~expect:0;
  [%test_result: int] ((Isa.pin_out m lsr 2) land 1) ~expect:0
;;

let%test_unit "side-set splits the delay field: value on top, delay below" =
  let m =
    machine
      ~configs:[ side_config ~n:2 ]
      ".side_set 2\nnop side 2 [3]\nnop side 1\nhang: jmp hang side 1"
  in
  let program = Asm.assemble ".side_set 2\nnop side 2 [3]" in
  [%test_result: int] program.(0).delay ~expect:((2 lsl 2) lor 3);
  run m ~cycles:1 ~inputs:0;
  [%test_result: int] ((Isa.pin_out m lsr 2) land 3) ~expect:2;
  [%test_result: int] (Isa.thread m 0).delay_left ~expect:3;
  run m ~cycles:4 ~inputs:0;
  [%test_result: int] (Isa.thread m 0).pc ~expect:2;
  [%test_result: int] ((Isa.pin_out m lsr 2) land 3) ~expect:1
;;

let%test_unit "assembler enforces side-set syntax" =
  List.iter
    [ "nop side 1" (* side without .side_set *)
    ; ".side_set 1\nnop" (* missing side *)
    ; ".side_set 1\nnop side 2" (* value too wide *)
    ; ".side_set 2\nnop side 0 [4]" (* delay too wide after side-set *)
    ; "nop\n.side_set 1" (* directive after the first instruction *)
    ; ".side_set 4"
    ]
    ~f:(fun src ->
      match Asm.assemble src with
      | _ -> raise_s [%message "assembler accepted bad side-set input" (src : string)]
      | exception _ -> ())
;;

(* --- Pages (v2.0) -------------------------------------------------------- *)

(* 70 words in a row, so the program runs off page 0 into page 1. *)
let long_program ~tail = String.concat ~sep:"\n" (List.init 66 ~f:(fun _ -> "nop") @ tail)

let%test_unit "a program longer than a page: the pc runs on, PAGE stays, set page moves it" =
  let m =
    machine
      (long_program
         ~tail:
           [ "set x, 7" (* word 66, in page 1 *)
           ; "set page, 1"
           ; "jmp there"
           ; "nop"
           ; "there: set y, 9" (* word 70 *)
           ; "set page, 0"
           ; "jmp 0"
           ])
  in
  let th = Isa.thread m 0 in
  run m ~cycles:67 ~inputs:0;
  (* Fell from word 63 into word 64 and on; PAGE is still where START was. *)
  [%test_result: int * int * int] (th.pc, th.page, th.x) ~expect:(67, 0, 7);
  run m ~cycles:2 ~inputs:0;
  [%test_result: int * int] (th.pc, th.page) ~expect:(70, 1);
  run m ~cycles:3 ~inputs:0;
  [%test_result: int * int * int] (th.pc, th.page, th.y) ~expect:(0, 0, 9)
;;

let%test_unit "PAGE starts as the page START is in; a timeout does not change it" =
  let program = Asm.assemble ~origin:130 "wait 1 pin 0 timeout\nhang: jmp hang" in
  let image = Array.append (Array.create ~len:130 Isa.unloaded) program in
  let m =
    Isa.create
      ~program:image
      ~pin_modes:all_input
      ~threads:[ { Isa.Thread_config.default with start = 130; timeout = 0; timeout_vector = 5 } ]
  in
  Isa.set_sync_bypass m 0xFF;
  let th = Isa.thread m 0 in
  [%test_result: int * int] (th.pc, th.page) ~expect:(130, 2);
  (* Pin 0 is low and the budget is 0: the wait jumps to the vector, a full
     address in page 0, and PAGE is left at 2. *)
  run m ~cycles:1 ~inputs:0;
  [%test_result: int * int] (th.pc, th.page) ~expect:(5, 2);
  (* Word 5 is unloaded, "jmp 0": it goes to word 0 of page 2. *)
  run m ~cycles:1 ~inputs:0;
  [%test_result: int] th.pc ~expect:128
;;

let%test_unit "the assembler refuses a jump out of the page PAGE holds" =
  List.iter
    [ long_program ~tail:[ "far: nop"; "jmp far" ] (* far is in page 1, PAGE is 0 *)
    ; "back: nop\n" ^ long_program ~tail:[ "set page, 1"; "jmp back" ] (* back is in page 0 *)
    ; "jmp 64" (* a numeric target is a place in the page *)
    ]
    ~f:(fun src ->
      match Asm.assemble src with
      | _ -> raise_s [%message "assembler accepted a jump across pages" (src : string)]
      | exception _ -> ());
  (* And accepts it once PAGE is set. *)
  ignore
    (Asm.assemble (long_program ~tail:[ "far: nop"; "set page, 1"; "jmp far" ])
     : Isa.Instruction.t array)
;;

let%test_unit "each thread runs its own memory" =
  let m =
    Isa.create_separate
      ~programs:[| Asm.assemble "set x, 1\nh: jmp h"; Asm.assemble "set x, 2\nh: jmp h" |]
      ~pin_modes:all_input
      ~threads:[ Isa.Thread_config.default; Isa.Thread_config.default ]
  in
  run m ~cycles:1 ~inputs:0;
  [%test_result: int * int] ((Isa.thread m 0).x, (Isa.thread m 1).x) ~expect:(1, 2)
;;

let%test_unit "a program write: ignored while the thread runs, and holds it a cycle after" =
  let m = machine "set x, 1\nh: jmp h" in
  let th = Isa.thread m 0 in
  let set_x_5 = (Asm.assemble "set x, 5").(0) in
  run m ~cycles:2 ~inputs:0;
  [%test_result: bool] (Isa.write_program m ~thread:0 ~addr:0 set_x_5) ~expect:false;
  Isa.set_enabled m ~thread:0 false;
  run m ~cycles:1 ~inputs:0;
  [%test_result: bool] (Isa.write_program m ~thread:0 ~addr:0 set_x_5) ~expect:true;
  (* Enabled at once, but held for this cycle; the next one runs the new word. *)
  Isa.set_enabled m ~thread:0 true;
  run m ~cycles:1 ~inputs:0;
  [%test_result: int * int] (th.pc, th.x) ~expect:(0, 0);
  run m ~cycles:1 ~inputs:0;
  [%test_result: int * int] (th.pc, th.x) ~expect:(1, 5)
;;

(* --- 1-cycle bitwise ALU & mode-3 capture (v2.4) ------------------------- *)

let%test_unit "1-cycle bitwise ALU: xor, and, or, not (2-arg and 1-arg)" =
  let m =
    machine
      {|
        set x, 22
        set y, 13
        xor x, y            ; x = 27
        and y, x            ; y = 9
        or x, y             ; x = 27
        not y               ; y = 0xFFF6
        not x, y            ; x = 0x0009
hang:   jmp hang
|}
  in
  let th = Isa.thread m 0 in
  run m ~cycles:7 ~inputs:0;
  [%test_result: int * int] (th.x, th.y) ~expect:(0x0009, 0xFFF6)
;;

let%test_unit "mode-3 capture: trigger, edge-timestamp RLE, heartbeat at delta 255" =
  let m = machine "hang: jmp hang" in
  Isa.set_buffer_ptr m 0;
  Isa.set_buffer_end m 4;
  Isa.set_capture m { mask = 0x01; trig_pin = 0; trig_level = true; trig_en = true };
  Isa.set_buffer m ~mode:Capture ~thread:0;
  (* Pin 0 low: waiting for trigger, nothing captured yet. *)
  run m ~cycles:5 ~inputs:0x00;
  [%test_result: int * bool] (Isa.buffer_ptr m, m.cap_triggered) ~expect:(0, false);
  (* Pin 0 rises: triggers and writes initial sample (delta = 0, pins = 0x01). *)
  run m ~cycles:1 ~inputs:0x01;
  [%test_result: int * bool] (Isa.buffer_ptr m, m.cap_triggered) ~expect:(1, true);
  (* Hold steady for 3 cycles, then fall on cycle 4: delta = 3, pins = 0x00. *)
  run m ~cycles:3 ~inputs:0x01;
  run m ~cycles:1 ~inputs:0x00;
  [%test_result: int] (Isa.buffer_ptr m) ~expect:2;
  (* Hold steady for 256 cycles: emits heartbeat at delta = 255, pins = 0x00. *)
  run m ~cycles:256 ~inputs:0x00;
  [%test_result: int] (Isa.buffer_ptr m) ~expect:3;
  (* One more edge fills buffer to buf_end = 4 and asserts cap_done. *)
  run m ~cycles:1 ~inputs:0x01;
  [%test_result: int * bool] (Isa.buffer_ptr m, Isa.cap_done m) ~expect:(4, true);
  Isa.set_buffer m ~mode:Off ~thread:0;
  Isa.set_buffer_ptr m 0;
  let words = Array.init 4 ~f:(fun _ -> Option.value_exn (Isa.read_buffer m)) |> Array.to_list in
  [%test_result: int list] words ~expect:[ 0x0001; 0x0300; 0xFF00; 0x0001 ]
;;

