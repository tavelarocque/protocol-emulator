(* TI's HDQ with the chip at both ends of one wire: the host
   ([Firmware.hdq_host], thread 0, P0) and a fuel gauge
   ([Firmware.hdq_gauge], thread 1, P1), both open-drain and joined as on
   a board, the gauge's registers kept by a driver played here. Against
   them, a reader of the wire written from TI's bq27000 data sheet
   (SLUS556D) and application report SLUA408A: a break is the line low
   190 us or more, then high 40 us or more (the break recovery); then the
   command byte, least significant bit first, the R/W bit (bit 7) last;
   every bit a cell that begins with the line low: the host's 1 low for
   at most 50 us, its 0 for 86 to 145 us, its cells 190 us or more from
   fall to fall; after a write command, the data byte the same way; after
   a read command, the gauge's byte, its first fall 190 to 320 us after
   the R/W bit's fall (measured from that fall, SLUA408A says), its 1 low
   32 to 50 us, its 0 80 to 145 us, its cells 190 to 250 us. A read with
   no answer is followed by the host's next break. The chip's own times
   are checked exactly too: a break of 250 us, a recovery of 60, a 1 of
   40, a 0 of 115, every cell 210 and the answer 300 us after the R/W
   bit. The cocotb test runs the same firmware on the RTL, judged by
   nicolas17's HDQ decoder for sigrok, which this project did not
   write. *)

open! Core
module Isa = Pe_model.Isa
module Asm = Pe_model.Asm
module Firmware = Pe_model.Firmware

type exchange =
  { address : int
  ; write : bool
  ; data : int option (* a write's data, a read's answer; None: no answer *)
  }
[@@deriving sexp_of, equal, compare]

(* What the chip did with time, in microseconds: every low's length,
   every cell inside a byte (fall to fall), every break recovery and
   every answer's delay after its R/W bit. *)
type times =
  { lows : int list
  ; cells : int list
  ; recoveries : int list
  ; answers : int list
  }
[@@deriving sexp_of, equal, compare]

let within (a, b) v = v >= a && v <= b

(* The exchanges on [line], one sample every 5 us (a tick), and the
   times seen, or the first thing the data sheet has no place for. *)
let read_wire (line : bool array) =
  let n = Array.length line in
  (* Every low, as (fall, length), in microseconds. *)
  let lows =
    let acc = ref [] in
    let t = ref 0 in
    while !t < n do
      if not line.(!t)
      then (
        let s = !t in
        while !t < n && not line.(!t) do
          incr t
        done;
        acc := (5 * s, 5 * (!t - s)) :: !acc)
      else incr t
    done;
    Array.of_list (List.rev !acc)
  in
  let m = Array.length lows in
  let fall i = fst lows.(i) in
  let len i = snd lows.(i) in
  let exception Bad of string in
  let bad fmt = ksprintf (fun s -> raise (Bad s)) fmt in
  let cells = ref [] in
  let recoveries = ref [] in
  let answers = ref [] in
  (* A byte from lows [i] to [i+7], least significant bit first, each low
     a 1 within [one] or a 0 within [zero], cells within [cell]. *)
  let byte i ~one ~zero ~cell =
    if i + 7 >= m then bad "a byte cut short at %d us" (if i < m then fall i else 5 * n);
    List.fold (List.range 0 8) ~init:0 ~f:(fun acc k ->
      let j = i + k in
      let v =
        if within one (len j)
        then 1
        else if within zero (len j)
        then 0
        else bad "a low of %d us at %d" (len j) (fall j)
      in
      if k > 0
      then (
        let c = fall j - fall (j - 1) in
        if not (within cell c) then bad "a cell of %d us at %d" c (fall (j - 1));
        cells := c :: !cells);
      acc lor (v lsl k))
  in
  let host_one = 1, 50
  and host_zero = 86, 145
  and host_cell = 190, Int.max_value in
  let exchanges = ref [] in
  let i = ref 0 in
  try
    while !i < m do
      let b = !i in
      if len b < 190 then bad "a low of %d us at %d where a break belongs" (len b) (fall b);
      if b + 1 >= m then bad "a break and nothing after it";
      let r = fall (b + 1) - (fall b + len b) in
      if r < 40 then bad "a break recovery of %d us at %d" r (fall b);
      recoveries := r :: !recoveries;
      let command = byte (b + 1) ~one:host_one ~zero:host_zero ~cell:host_cell in
      let address = command land 0x7F
      and write = command land 0x80 <> 0 in
      let rw = b + 8 in
      (* The fall after a byte's last cell: no sooner than [least] us. *)
      let after j ~least =
        if j + 1 < m && fall (j + 1) - fall j < least
        then bad "a fall %d us after a bit at %d" (fall (j + 1) - fall j) (fall j)
      in
      if write
      then (
        if rw + 1 < m then cells := (fall (rw + 1) - fall rw) :: !cells;
        after rw ~least:190;
        let d = byte (rw + 1) ~one:host_one ~zero:host_zero ~cell:host_cell in
        after (rw + 8) ~least:190;
        exchanges := { address; write; data = Some d } :: !exchanges;
        i := rw + 9)
      else if rw + 1 >= m || len (rw + 1) >= 190
      then (
        (* No answer: the next thing is a break. *)
        after rw ~least:190;
        exchanges := { address; write; data = None } :: !exchanges;
        i := rw + 1)
      else (
        let a = fall (rw + 1) - fall rw in
        if not (within (190, 320) a) then bad "an answer %d us after its R/W bit at %d" a (fall rw);
        answers := a :: !answers;
        let d = byte (rw + 1) ~one:(32, 50) ~zero:(80, 145) ~cell:(190, 250) in
        after (rw + 8) ~least:190;
        exchanges := { address; write; data = Some d } :: !exchanges;
        i := rw + 9)
    done;
    let sorted l = List.dedup_and_sort l ~compare in
    Ok
      ( List.rev !exchanges
      , { lows = sorted (Array.to_list (Array.map lows ~f:snd))
        ; cells = sorted !cells
        ; recoveries = sorted !recoveries
        ; answers = sorted !answers
        } )
  with
  | Bad s -> Error s
;;

type command =
  | Read of int
  | Write of int * int
[@@deriving sexp_of]

(* The host and the gauge on one wire, [clkdiv] clocks a tick, the host
   given [commands]. The gauge's driver keeps [registers] (128 bytes) and
   answers the gauge's k-th address [latency k] ticks after it comes (None:
   never). Without [gauge], the host is alone on the wire. Returns what
   is read on the wire, the host's RX words, and the writes the gauge's
   driver was given, as (address, data). *)
let run
  ?(host = Firmware.hdq_host)
  ?(gauge = Some Firmware.hdq_gauge)
  ?(clkdiv = 1)
  ?(latency = fun _ -> Some 20)
  ~registers
  commands
  =
  let registers = Array.copy registers in
  let programs, threads =
    let h = { (Firmware.hdq_host_config ~clkdiv) with timeout_vector = Asm.label host "none" } in
    match gauge with
    | None -> [| Asm.assemble host |], [ h ]
    | Some g ->
      ( [| Asm.assemble host; Asm.assemble g |]
      , [ h; { (Firmware.hdq_gauge_config ~clkdiv) with timeout_vector = Asm.label g "brk" } ] )
  in
  let m =
    Isa.create_separate
      ~programs
      ~pin_modes:(Array.init Isa.num_pins ~f:(fun i -> if i < 2 then Isa.Pin_mode.Open_drain else Input))
      ~threads
  in
  let pending =
    Queue.of_list
      (List.map commands ~f:(function
         | Read a -> Firmware.hdq_host_words a
         | Write (a, d) -> Firmware.hdq_host_words ~data:d a))
  in
  let ticks = (1000 * List.length commands) + 400 in
  let line = Array.create ~len:ticks true in
  let host_rx = Queue.create () in
  let writes = Queue.create () in
  let replies = Queue.create () (* (cycle due, word) *) in
  let requests = ref 0 in
  for c = 0 to (ticks * clkdiv) - 1 do
    (match Queue.peek pending with
     | Some v -> if Isa.push_tx m ~thread:0 v then ignore (Queue.dequeue pending : int option)
     | None -> ());
    (match Queue.peek replies with
     | Some (due, v) when due <= c ->
       if Isa.push_tx m ~thread:1 v then ignore (Queue.dequeue replies : (int * int) option)
     | _ -> ());
    let out = Isa.pin_out m in
    let bus = out land 3 = 3 in
    Isa.step m ~inputs:(if bus then 0xFF else 0xFC);
    if c % clkdiv = 0 then line.(c / clkdiv) <- bus;
    Option.iter (Isa.pop_rx m ~thread:0) ~f:(Queue.enqueue host_rx);
    if Option.is_some gauge
    then
      Option.iter (Isa.pop_rx m ~thread:1) ~f:(fun w ->
        if w land 0x80 = 0
        then (
          let a = w land 0x7F in
          (match latency !requests with
           | Some l -> Queue.enqueue replies (c + (l * clkdiv), Firmware.hdq_gauge_reply ~address:a registers.(a))
           | None -> ());
          incr requests)
        else (
          let a = w land 0x7F in
          registers.(a) <- w lsr 8;
          Queue.enqueue writes (a, w lsr 8)))
  done;
  read_wire line, Queue.to_list host_rx, Queue.to_list writes
;;

type result = (exchange list * times, string) Result.t * int list * (int * int) list
[@@deriving sexp_of, equal, compare]

(* What should happen: every read answered with the register as it then
   is, if [answered] says so, and every write stored. *)
let expect ?(answered = fun _ -> true) ~registers ~answer_us commands =
  let r = Array.copy registers in
  let k = ref 0 in
  let exchanges, rx =
    List.map commands ~f:(function
      | Write (a, d) ->
        r.(a) <- d;
        { address = a; write = true; data = Some d }, None
      | Read a ->
        let ok = answered !k in
        incr k;
        ( { address = a; write = false; data = (if ok then Some r.(a) else None) }
        , Some (if ok then r.(a) else 0xFFFF) ))
    |> List.unzip
  in
  let bytes =
    List.concat_map exchanges ~f:(fun e ->
      (e.address lor if e.write then 0x80 else 0) :: Option.to_list e.data)
  in
  let bits = List.concat_map bytes ~f:(fun b -> List.init 8 ~f:(fun k -> (b lsr k) land 1)) in
  let has v = List.mem bits v ~equal:Int.equal in
  let lows = List.filter_opt [ (if has 1 then Some 40 else None); (if has 0 then Some 115 else None); Some 250 ] in
  let answered_any = List.exists exchanges ~f:(fun e -> (not e.write) && Option.is_some e.data) in
  let answers = if answered_any then [ answer_us ] else [] in
  ( Ok (exchanges, { lows; cells = [ 210 ]; recoveries = [ 60 ]; answers })
  , List.filter_map rx ~f:Fn.id
  , List.filter_map commands ~f:(function Write (a, d) -> Some (a, d) | Read _ -> None) )
;;

(* A bq27000's registers: RSOC (0x0B) 85%, VOLT (0x09-0x08) 3944 mV, TEMP
   (0x07-0x06) 1193 quarter kelvin, ID#2 (0x7E) 0xA5. *)
let gauge_registers =
  let r = Array.create ~len:128 0 in
  List.iter [ 0x0B, 0x55; 0x08, 0x68; 0x09, 0x0F; 0x06, 0xA9; 0x07, 0x04; 0x7E, 0xA5 ] ~f:(fun (a, v) ->
    r.(a) <- v);
  r
;;

(* RSOC; VOLT read high, low, high as TI advises for a 16-bit value;
   ID#2, whose last bit is a 1; the at-rate register AR (0x03-0x02)
   written and read back. *)
let session =
  [ Read 0x0B; Read 0x09; Read 0x08; Read 0x09; Read 0x7E; Write (0x02, 0x2C); Write (0x03, 0x01); Read 0x02 ]
;;

(* The driver too slow for the first read: its reply comes 1.5 ms after
   the address, after the gauge has given up and after the next break, so
   the second read finds it before its own and must not answer with it;
   the third is answered. *)
let slow = [ Read 0x0B; Read 0x09; Read 0x08 ]
let slow_latency k = Some (if k = 0 then 300 else 20)
let slow_answered k = k = 2

let%test_unit "programs: 36 and 54 words" =
  [%test_result: int * int]
    (Array.length (Asm.assemble Firmware.hdq_host), Array.length (Asm.assemble Firmware.hdq_gauge))
    ~expect:(36, 54)
;;

let%test_unit "the constants are the labels" =
  [%test_result: int * int]
    (Firmware.hdq_host_none, Firmware.hdq_gauge_brk)
    ~expect:(Asm.label Firmware.hdq_host "none", Asm.label Firmware.hdq_gauge "brk")
;;

let%expect_test "a session at 1 and 4 clocks a tick" =
  [%test_result: result]
    (run ~clkdiv:4 ~registers:gauge_registers session)
    ~expect:(expect ~registers:gauge_registers ~answer_us:300 session);
  let ((wire, rx, writes) as r) = run ~registers:gauge_registers session in
  [%test_result: result] r ~expect:(expect ~registers:gauge_registers ~answer_us:310 session);
  print_s [%sexp (wire : (exchange list * times, string) Result.t)];
  printf "host: %s\nwrites: %s\n"
    (String.concat ~sep:" " (List.map rx ~f:(sprintf "0x%02x")))
    (String.concat ~sep:" " (List.map writes ~f:(fun (a, d) -> sprintf "0x%02x=0x%02x" a d)));
  [%expect {|
    (Ok
     ((((address 11) (write false) (data (85)))
       ((address 9) (write false) (data (15)))
       ((address 8) (write false) (data (104)))
       ((address 9) (write false) (data (15)))
       ((address 126) (write false) (data (165)))
       ((address 2) (write true) (data (44)))
       ((address 3) (write true) (data (1)))
       ((address 2) (write false) (data (44))))
      ((lows (40 115 250)) (cells (210)) (recoveries (60)) (answers (310)))))
    host: 0x55 0x0f 0x68 0x0f 0xa5 0x2c
    writes: 0x02=0x2c 0x03=0x01
    |}]
;;

let%test_unit "a driver too slow: no answer, and its late reply is not taken for another" =
  List.iter [ 1, 310; 4, 300 ] ~f:(fun (clkdiv, answer_us) ->
    [%test_result: result]
      (run ~clkdiv ~latency:slow_latency ~registers:gauge_registers slow)
      ~expect:(expect ~answered:slow_answered ~registers:gauge_registers ~answer_us slow))
;;

let%test_unit "the host alone: no answers, writes as they were" =
  let commands = [ Read 0x0B; Write (0x00, 0xA9); Read 0x01 ] in
  [%test_result: result]
    (run ~gauge:None ~registers:gauge_registers commands)
    ~expect:
      (let w, rx, _ = expect ~answered:(fun _ -> false) ~registers:gauge_registers ~answer_us:0 commands in
       w, rx, [])
;;

let%test_unit "random registers and commands" =
  let gen =
    let open Quickcheck.Generator.Let_syntax in
    let%bind registers = List.gen_with_length 128 (Int.gen_incl 0 255) in
    let%bind k = Int.gen_incl 2 5 in
    let%bind latency = Int.gen_incl 0 40 in
    let%map commands =
      List.gen_with_length
        k
        (let%bind a = Int.gen_incl 0 127 in
         let%bind w = Bool.quickcheck_generator in
         let%map d = Int.gen_incl 0 255 in
         if w then Write (a, d) else Read a)
    in
    Array.of_list registers, latency, commands
  in
  Quickcheck.test
    gen
    ~trials:20
    ~sexp_of:[%sexp_of: int array * int * command list]
    ~f:(fun (registers, latency, commands) ->
      [%test_result: result]
        (run ~clkdiv:4 ~latency:(fun _ -> Some latency) ~registers commands)
        ~expect:(expect ~registers ~answer_us:300 commands))
;;

let%expect_test "planted bugs" =
  let caught ?(host = Firmware.hdq_host) ?(gauge = Firmware.hdq_gauge) () =
    let gauge = Some gauge in
    (not
       ([%equal: result]
          (run ~host ~gauge ~registers:gauge_registers session)
          (expect ~registers:gauge_registers ~answer_us:310 session)))
    || not
         ([%equal: result]
            (run ~host ~gauge ~latency:slow_latency ~registers:gauge_registers slow)
            (expect ~answered:slow_answered ~registers:gauge_registers ~answer_us:310 slow))
  in
  let fw good ~pattern ~with_ =
    let s = String.substr_replace_first good ~pattern ~with_ in
    assert (not (String.equal s good));
    s
  in
  let h = fw Firmware.hdq_host
  and g = fw Firmware.hdq_gauge in
  printf "the programs as they are: %s\n" (if caught () then "WRONG" else "right");
  List.iter
    [ "a break of 150 us", caught ~host:(h ~pattern:"set y, 22" ~with_:"set y, 12") ()
    ; "a break recovery of 15 us", caught ~host:(h ~pattern:"set pins, 1 [9]" ~with_:"set pins, 1 [0]") ()
    ; ( "the host's 1 held 60 us"
      , caught
          ~host:
            (h
               ~pattern:"set pins, 0 [7]         ; 0..7: every bit begins with the line low\n        out pins, 1 [14]"
               ~with_:"set pins, 0 [11]        ; 0..7: every bit begins with the line low\n        out pins, 1 [10]")
          () )
    ; "an address cell 5 us short", caught ~host:(h ~pattern:"jmp y-- bit [1]" ~with_:"jmp y-- bit [0]") ()
    ; "every command sent as a read", caught ~host:(h ~pattern:"mov pins, x [14]" ~with_:"mov pins, null [14]") ()
    ; ( "the host reading the gauge at 35 us"
      , caught ~host:(h ~pattern:"nop [10]\n        in pins, 1" ~with_:"nop [4]\n        in pins, 1") () )
    ; "0 for no answer, not 0xFFFF", caught ~host:(h ~pattern:"not x" ~with_:"nop") ()
    ; ( "the host's 0 let go at 80 us"
      , caught
          ~host:
            (fw
               (h ~pattern:"out pins, 1 [14]        ; 8..22: a 1" ~with_:"out pins, 1 [7]         ; 8..22: a 1")
               ~pattern:"jmp !y last             ; 39"
               ~with_:"jmp !y last [7]         ; 39")
          () )
    ; ( "the host waiting for ever for an answer"
      , caught
          ~host:(h ~pattern:"wait 0 pin 0 timeout    ; the gauge's" ~with_:"wait 0 pin 0            ; the gauge's")
          () )
    ; ( "the gauge answering at 175 us"
      , caught
          ~gauge:(fw (g ~pattern:"read:   nop [9]" ~with_:"read:   nop [0]") ~pattern:"set x, 3" ~with_:"set x, 0")
          () )
    ; ( "the gauge's 1 held 60 us"
      , caught
          ~gauge:
            (fw
               (g ~pattern:"sb:     set pins, 0 [7]" ~with_:"sb:     set pins, 0 [11]")
               ~pattern:"out pins, 1 [14]        ; 8..22: a 1"
               ~with_:"out pins, 1 [10]        ; 8..22: a 1")
          () )
    ; ( "the gauge reading the host at 35 us"
      , caught
          ~gauge:
            (fw
               (g ~pattern:"each bit's fall\n        nop [10]" ~with_:"each bit's fall\n        nop [4]")
               ~pattern:"nop [3]                 ; s+13..s+16"
               ~with_:"nop [9]                 ; s+13..s+16")
          () )
    ; "the address given out a bit off", caught ~gauge:(g ~pattern:"in null, 9" ~with_:"in null, 8") ()
    ; "a write stored at address 0", caught ~gauge:(g ~pattern:"in y, 7" ~with_:"in null, 7") ()
    ; "a write taken for a read", caught ~gauge:(g ~pattern:"jmp !x read " ~with_:"jmp read    ") ()
    ; "the reply's tag not looked at", caught ~gauge:(g ~pattern:"jmp x!=y cmd" ~with_:"nop") ()
    ; ( "late replies kept after a break"
      , caught ~gauge:(g ~pattern:"out null, 16            ; (the OSR" ~with_:"nop                     ; (the OSR") () )
    ; ( "the look for a reply not emptying the OSR"
      , caught ~gauge:(g ~pattern:"out null, 16            ; s+32" ~with_:"out null, 8             ; s+32") () )
    ]
    ~f:(fun (name, c) -> printf "%-44s %s\n" name (if c then "caught" else "MISSED"));
  [%expect {|
    the programs as they are: right
    a break of 150 us                            caught
    a break recovery of 15 us                    caught
    the host's 1 held 60 us                      caught
    an address cell 5 us short                   caught
    every command sent as a read                 caught
    the host reading the gauge at 35 us          caught
    0 for no answer, not 0xFFFF                  caught
    the host's 0 let go at 80 us                 caught
    the host waiting for ever for an answer      caught
    the gauge answering at 175 us                caught
    the gauge's 1 held 60 us                     caught
    the gauge reading the host at 35 us          caught
    the address given out a bit off              caught
    a write stored at address 0                  caught
    a write taken for a read                     caught
    the reply's tag not looked at                caught
    late replies kept after a break              caught
    the look for a reply not emptying the OSR    caught
    |}]
;;
