(* The TM1637 LED display driver's two-wire bus with the chip at both ends:
   the controller ([Firmware.tm1637_ctl], thread 2) and a TM1637, its
   serial interface ([Firmware.tm1637_bus], thread 0) and its command
   decoder ([Firmware.tm1637_regs], thread 1, fed by CHAIN), their pins
   joined as on a board (DIO open-drain, a wired AND). They are checked
   against a reader of the two wires written here from the TM1637 data
   sheet (V2.4): DIO changes only while CLK is low, except for START (DIO
   falling while CLK is high) and STOP (DIO rising while CLK is high), and
   never in the same instant as CLK; a bit is DIO as CLK rises; a byte is 8
   of them, least significant first, and a ninth clock in which DIO low is
   the ACK; a transaction is START, bytes, the clock in which DIO goes low
   for STOP, and STOP. What the TM1637 does with the bytes is worked out
   here from the data sheet's command tables too ([model]): the data
   command's address mode, the address command, display data from C0H to
   C5H and nothing at C6H, display control. The reader also checks the
   controller's own times exactly: CLK 4 ticks low and 4 high, its DIO
   changing 1 tick after CLK falls, START 4 ticks before CLK first falls
   and STOP 4 ticks after it rises. The cocotb test runs the same firmware
   on the RTL, read by mrkalePythonApp's TMC and TM1637 decoders for
   sigrok, which this project did not write. *)

open! Core
module Isa = Pe_model.Isa
module Asm = Pe_model.Asm
module Firmware = Pe_model.Firmware

type packet =
  | Bytes of (int * bool) list (* each byte, and true if it was acknowledged *)
  | Bad of string
[@@deriving sexp_of, equal, compare]

(* What a transaction carries between START and STOP: the bits read as CLK
   rose, 9 for each byte and one more, the clock before STOP. *)
let finish bits =
  let n = Array.length bits in
  if n mod 9 <> 1
  then Bad (sprintf "%d clocks" n)
  else
    Bytes
      (List.init (n / 9) ~f:(fun j ->
         let byte = List.fold (List.range 0 8) ~init:0 ~f:(fun a b -> a lor (Bool.to_int bits.((9 * j) + b) lsl b)) in
         byte, not bits.((9 * j) + 8)))
;;

(* The transactions on the bus, with the cycle of each START, given CLK and
   DIO a level a cycle. *)
let read_bus ~clk ~dio =
  let n = Array.length clk in
  let out = ref [] in
  let cur = ref None in
  let add start p = out := (start, p) :: !out in
  for i = 1 to n - 1 do
    let c_ch = Bool.( <> ) clk.(i - 1) clk.(i)
    and d_ch = Bool.( <> ) dio.(i - 1) dio.(i) in
    if c_ch && d_ch
    then add i (Bad "DIO changed with CLK")
    else if c_ch && clk.(i)
    then Option.iter !cur ~f:(fun (_, bits) -> Queue.enqueue bits dio.(i))
    else if d_ch && clk.(i)
    then (
      match !cur, dio.(i) with
      | None, false -> cur := Some (i, Queue.create ())
      | Some (s, _), false ->
        add s (Bad "START before STOP");
        cur := Some (i, Queue.create ())
      | Some (s, bits), true ->
        add s (finish (Queue.to_array bits));
        cur := None
      | None, true -> add i (Bad "STOP with no START"))
  done;
  Option.iter !cur ~f:(fun (s, _) -> add s (Bad "no STOP"));
  List.rev !out
;;

(* What a TM1637 hands on, by the data sheet's command tables, from the
   transactions it takes part in: (address << 8) | byte for each write of
   C0H + address, 0x800 | the command for each display control. The
   address mode stays from one data command to the next; the address is
   C0H at power-up. *)
let model packets =
  let fixed = ref false
  and address = ref 0 in
  List.concat_map packets ~f:(function
    | Bad _ | Bytes [] -> []
    | Bytes ((cmd, _) :: rest) ->
      (match cmd lsr 6 with
       | 1 ->
         fixed := cmd land 4 <> 0;
         []
       | 2 -> [ 0x800 lor cmd ]
       | 3 ->
         address := cmd land 7;
         List.filter_map rest ~f:(fun (b, _) ->
           let a = !address in
           if not !fixed then incr address;
           Option.some_if (a < 6) ((a lsl 8) lor b))
       | _ -> []))
;;

type lines =
  { clk : bool array
  ; dio : bool array
  ; ctl_dio : bool array (* what the controller drives on DIO *)
  }

(* The controller's times, exactly: CLK 4 ticks low and 4 high, but for a
   high between STOP and START; its DIO changing 1 tick after CLK falls, 4
   ticks after it rises (STOP) or 4 ticks before it falls (START). *)
let check_times ~clkdiv l =
  let n = Array.length l.clk in
  let tick = clkdiv in
  let edges = List.filter (List.range 1 n) ~f:(fun i -> Bool.( <> ) l.clk.(i - 1) l.clk.(i)) in
  let changes = List.filter (List.range 1 n) ~f:(fun i -> Bool.( <> ) l.ctl_dio.(i - 1) l.ctl_dio.(i)) in
  let errors = ref [] in
  let bad fmt = ksprintf (fun s -> errors := s :: !errors) fmt in
  let changed i = List.mem changes i ~equal:Int.equal in
  List.iter2_exn (List.drop_last_exn edges) (List.tl_exn edges) ~f:(fun a b ->
    let ok =
      b - a = 4 * tick
      || (l.clk.(a) && changed (a + (4 * tick)) && changed (b - (4 * tick)) && b - a > 8 * tick)
    in
    if not ok then bad "CLK %s for %d cycles" (if l.clk.(a) then "high" else "low") (b - a));
  List.iter changes ~f:(fun i ->
    let before = List.filter edges ~f:(fun e -> e <= i) |> List.last in
    let after = List.find edges ~f:(fun e -> e > i) in
    let ok =
      match before, after with
      | Some e, _ when (not l.clk.(e)) && i - e = tick -> true
      | Some e, _ when l.clk.(e) && i - e = 4 * tick -> true
      | _, Some e when i + (4 * tick) = e -> true
      | _ -> false
    in
    if not ok then bad "the controller's DIO changed at cycle %d" i);
  List.rev !errors
;;

type result =
  { bus : packet list
  ; times : string list
  ; ctl_rx : int list
  ; regs_rx : int list
  }
[@@deriving sexp_of, equal, compare]

(* A thread that does nothing: a TM1637 that is not there. *)
let absent = "w: wait 0 pin 7\n jmp w"

(* What the hosts do, in order: the controller's host sends a transaction
   (its bytes, 0xFF for one to read) once the bytes before it are all
   answered, or the TM1637's host gives a key image. *)
type step =
  | Send of int list
  | Key of int

let read_keys = Send [ 0x42; 0xFF ]

(* The three threads, the controller [clkdiv] clocks a tick, running
   [steps]. [faults] hold a wire at a level from one cycle to before
   another, as something else on it would. Returns the lines and what
   threads 1 and 2 gave their hosts. *)
let run_lines
  ?(bus = Firmware.tm1637_bus)
  ?(regs = Firmware.tm1637_regs)
  ?(ctl = Firmware.tm1637_ctl)
  ?(clkdiv = 4)
  ?(faults = [])
  steps
  =
  let pin_modes =
    Array.init Isa.num_pins ~f:(function
      | 1 | 3 -> Isa.Pin_mode.Open_drain
      | 2 -> Push_pull
      | _ -> Input)
  in
  let m =
    Isa.create_separate
      ~programs:(Array.map [| bus; regs; ctl |] ~f:Asm.assemble)
      ~pin_modes
      ~threads:
        [ Firmware.tm1637_bus_config; Firmware.tm1637_regs_config; Firmware.tm1637_ctl_config ~clkdiv ]
  in
  Isa.set_chain m true;
  let sent = List.sum (module Int) steps ~f:(function Send b -> List.length b + 4 | Key _ -> 0) in
  let n = (((sent * 72) + 16) * clkdiv) + 400 in
  let clk = Array.create ~len:n true
  and dio = Array.create ~len:n true
  and ctl_dio = Array.create ~len:n true in
  let rx = Array.init 2 ~f:(fun _ -> Queue.create ()) in
  let forced wire c =
    List.find_map faults ~f:(fun (w, a, b, level) -> Option.some_if (String.equal w wire && c >= a && c < b) level)
  in
  (* The step under way, the words of it still to give, and how many
     bytes the controller must have answered before a key image is given. *)
  let pending = ref steps
  and words = Queue.create ()
  and given = ref 0 in
  for c = 0 to n - 1 do
    (match Queue.peek words with
     | Some w -> if Isa.push_tx m ~thread:2 w then ignore (Queue.dequeue words : int option)
     | None ->
       (match !pending with
        | Send b :: rest ->
          Queue.enqueue_all words (Firmware.tm1637_ctl_words b);
          given := !given + List.length b;
          pending := rest
        | Key k :: rest ->
          if Queue.length rx.(1) >= !given && Isa.push_tx m ~thread:0 k then pending := rest
        | [] -> ()));
    let out = Isa.pin_out m in
    let bit k = (out lsr k) land 1 = 1 in
    let wire name level = Option.value (forced name c) ~default:level in
    let w_clk = wire "clk" (bit 2)
    and w_dio = wire "dio" (bit 1 && bit 3) in
    clk.(c) <- w_clk;
    dio.(c) <- w_dio;
    ctl_dio.(c) <- bit 3;
    let b k v = Bool.to_int v lsl k in
    Isa.step m ~inputs:(0xF0 lor b 0 w_clk lor b 1 w_dio lor b 2 w_clk lor b 3 w_dio);
    List.iter [ 1, 0; 2, 1 ] ~f:(fun (thread, k) -> Option.iter (Isa.pop_rx m ~thread) ~f:(Queue.enqueue rx.(k)))
  done;
  { clk; dio; ctl_dio }, Array.map rx ~f:Queue.to_list
;;

let run ?bus ?regs ?ctl ?(clkdiv = 4) ?faults steps =
  let l, rx = run_lines ?bus ?regs ?ctl ~clkdiv ?faults steps in
  { bus = List.map (read_bus ~clk:l.clk ~dio:l.dio) ~f:snd
  ; times = check_times ~clkdiv l
  ; ctl_rx = rx.(1)
  ; regs_rx = rx.(0)
  }
;;

(* The transactions [steps] should put on the bus with a TM1637 there:
   every byte acknowledged, and each byte read the key image last given. *)
let expected_bus steps =
  let key = ref Firmware.tm1637_no_key in
  List.filter_map steps ~f:(function
    | Key k ->
      key := k;
      None
    | Send (cmd :: rest) when cmd land 0xC2 = 0x42 ->
      Some (Bytes ((cmd, true) :: List.map rest ~f:(fun _ -> !key, true)))
    | Send b -> Some (Bytes (List.map b ~f:(fun b -> b, true))))
;;

let rx_of_bus bus =
  List.concat_map bus ~f:(function
    | Bytes l -> List.map l ~f:(fun (b, ack) -> b lor (Bool.to_int (not ack) lsl 8))
    | Bad _ -> [])
;;

let expect_ok steps =
  let bus = expected_bus steps in
  { bus; times = []; ctl_rx = rx_of_bus bus; regs_rx = model bus }
;;

let digit = [| 0x3F; 0x06; 0x5B; 0x4F; 0x66; 0x6D; 0x7D; 0x07; 0x7F; 0x6F |]

(* "12.34" from C0H, the display on at 4/16; two key reads with K1 at SG3
   down, then a fixed-address write (C5H twice), a read with no key down,
   a read after two images (the newer counts), an auto write from C4H that
   runs into C6H, and the display off. *)
let steps =
  [ Send [ 0x40 ]
  ; Send [ 0xC0; digit.(1); digit.(2) lor 0x80; digit.(3); digit.(4) ]
  ; Send [ 0x8A ]
  ; Key (Firmware.tm1637_key ~k2:false ~sg:3)
  ; read_keys
  ; read_keys
  ; Send [ 0x44 ]
  ; Send [ 0xC5; 0x40; digit.(0) ]
  ; Key Firmware.tm1637_no_key
  ; read_keys
  ; Key (Firmware.tm1637_key ~k2:false ~sg:1)
  ; Key (Firmware.tm1637_key ~k2:true ~sg:8)
  ; read_keys
  ; Send [ 0x40 ]
  ; Send [ 0xC4; digit.(5); digit.(6); digit.(7) ]
  ; Send [ 0x87 ]
  ]
;;

let session ?bus ?regs ?ctl ?clkdiv ?faults () = run ?bus ?regs ?ctl ?clkdiv ?faults steps

(* Where the faults go, found on a clean run at [clkdiv]: the START of each
   transaction and the rising edges of CLK after it. *)
let faulted ?bus ?regs ?ctl ~clkdiv () =
  let l, _ = run_lines ~clkdiv steps in
  let starts = List.map (read_bus ~clk:l.clk ~dio:l.dio) ~f:fst in
  let rise s k =
    (* the k-th rising edge of CLK after cycle s, from 0 *)
    let rec go i k = if l.clk.(i) && not l.clk.(i - 1) then if k = 0 then i else go (i + 1) (k - 1) else go (i + 1) k in
    go (s + 1) k
  in
  let stop s =
    let rec go i = if l.dio.(i) && (not l.dio.(i - 1)) && l.clk.(i) then i else go (i + 1) in
    go (s + 1)
  in
  (* from the middle of the low half before rising edge [r] to just after
     the next falling edge, so that DIO changes only while CLK is low *)
  let around r level = r - (2 * clkdiv), r + (4 * clkdiv) + 1, level in
  let t k = List.nth_exn starts k in
  let fault (a, b, level) = "dio", a, b, level in
  let faults =
    [ (* (a) bit 7 of the third byte of transaction 1, the decimal point
         of the "2", held low as CLK rises *)
      fault (around (rise (t 1) ((9 * 2) + 7)) false)
    ; (* (b) the ACK of the display control held off *)
      fault (around (rise (t 2) 8) true)
    ; (* (c) DIO held high from before the START of the second data
         command (0x44) to after its STOP: neither is there *)
      fault (t 5 - clkdiv, stop (t 5) + clkdiv, true)
    ]
  in
  run ?bus ?regs ?ctl ~clkdiv ~faults steps
;;

(* What the faults make of it: the "2" without its point, the display
   control not acknowledged on the wire (though the TM1637 took it), and
   the 0x44 gone, so the mode stays automatic and the second byte for C5H
   goes to C6H, which takes nothing. The controller reads back 0x5B where
   it sent 0xDB, and a NAK after 0x8A. Where it sent 0x44 it reads its own
   zeros, since a pin reads low while the chip pulls it low, and no ACK. *)
let faulted_ok =
  let bus =
    List.filter_mapi (expected_bus steps) ~f:(fun i p ->
      match i, p with
      | 1, Bytes l -> Some (Bytes (List.mapi l ~f:(fun j (b, a) -> if j = 2 then b land 0x7F, a else b, a)))
      | 2, Bytes [ (b, _) ] -> Some (Bytes [ b, false ])
      | 5, _ -> None
      | _ -> Some p)
  in
  let ctl_rx =
    List.concat_mapi (expected_bus steps) ~f:(fun i p ->
      match i, p with
      | 1, Bytes l -> List.mapi l ~f:(fun j (b, _) -> if j = 2 then b land 0x7F else b)
      | 2, Bytes [ (b, _) ] -> [ b lor 0x100 ]
      | 5, Bytes l -> List.map l ~f:(fun (b, _) -> b lor 0x100)
      | _ -> rx_of_bus [ p ])
  in
  { bus; times = []; ctl_rx; regs_rx = model bus }
;;

(* No TM1637: no ACK, and every byte read 0xFF, the pull-up. *)
let absent_ok steps =
  let bus =
    List.map (expected_bus steps) ~f:(function
      | Bytes ((cmd, _) :: rest) when cmd land 0xC2 = 0x42 ->
        Bytes ((cmd, false) :: List.map rest ~f:(fun _ -> 0xFF, false))
      | Bytes l -> Bytes (List.map l ~f:(fun (b, _) -> b, false))
      | p -> p)
  in
  { bus; times = []; ctl_rx = rx_of_bus bus; regs_rx = [] }
;;

(* A controller played here, not the chip: CLK low and high for any time
   from [least] to 3 [least] clocks, DIO changed at a random time while CLK
   is low but at least 4 clocks from either edge (the data sheet's 100 ns
   of setup and hold at 40 MHz), START and STOP held as long. Each byte
   read is sent as 0xFF. The TM1637's threads run against it; returns the
   transactions on the wires and what thread 1 handed on. *)
let foreign ?(bus = Firmware.tm1637_bus) ?(regs = Firmware.tm1637_regs) ~seed ~least steps =
  let rng = Random.State.make [| seed |] in
  let time () = least + Random.State.int rng ((2 * least) + 1) in
  let wave = Queue.create () in
  let keys = Queue.create () in
  let hold n c d = Queue.enqueue_all wave (List.init n ~f:(fun _ -> c, d)) in
  (* a clock: CLK low, DIO set to [d] at a random time in it, CLK high *)
  let clock ~prev d =
    let low = time () in
    let at = 4 + Random.State.int rng (low - 7) in
    hold at false prev;
    hold (low - at) false d;
    hold (time ()) true d
  in
  hold 50 true true;
  List.iter steps ~f:(function
    | Key k -> Queue.enqueue keys (Queue.length wave, k)
    | Send b ->
      hold (time ()) true false;
      (* START *)
      let prev = ref false in
      List.iter b ~f:(fun byte ->
        List.iter (List.range 0 8) ~f:(fun i ->
          let d = (byte lsr i) land 1 = 1 in
          clock ~prev:!prev d;
          prev := d);
        clock ~prev:!prev true;
        prev := true);
      clock ~prev:!prev false;
      hold (time ()) true true;
      (* STOP *)
      hold (time ()) true true);
  hold 200 true true;
  let wave = Queue.to_array wave in
  let n = Array.length wave in
  let pin_modes = Array.init Isa.num_pins ~f:(function 1 -> Isa.Pin_mode.Open_drain | _ -> Input) in
  let m =
    Isa.create_separate
      ~programs:(Array.map [| bus; regs |] ~f:Asm.assemble)
      ~pin_modes
      ~threads:[ Firmware.tm1637_bus_config; Firmware.tm1637_regs_config ]
  in
  Isa.set_chain m true;
  let clk = Array.map wave ~f:fst
  and dio = Array.create ~len:n true in
  let rx = Queue.create () in
  for c = 0 to n - 1 do
    (match Queue.peek keys with
     | Some (at, k) when at <= c -> if Isa.push_tx m ~thread:0 k then ignore (Queue.dequeue keys : _ option)
     | _ -> ());
    let d = snd wave.(c) && (Isa.pin_out m lsr 1) land 1 = 1 in
    dio.(c) <- d;
    Isa.step m ~inputs:(0xFC lor Bool.to_int clk.(c) lor (Bool.to_int d lsl 1));
    Option.iter (Isa.pop_rx m ~thread:1) ~f:(Queue.enqueue rx)
  done;
  List.map (read_bus ~clk ~dio) ~f:snd, Queue.to_list rx
;;

let%test_unit "programs: 62, 64 and 20 words" =
  [%test_result: int list]
    (List.map [ Firmware.tm1637_bus; Firmware.tm1637_regs; Firmware.tm1637_ctl ] ~f:(fun p ->
       Array.length (Asm.assemble p)))
    ~expect:[ 62; 64; 20 ]
;;

let%test_unit "the data sheet's key codes" =
  [%test_result: int list]
    (List.concat_map [ false; true ] ~f:(fun k2 ->
       List.map [ 1; 2; 8 ] ~f:(fun sg -> Firmware.tm1637_key ~k2 ~sg)))
    ~expect:[ 0xF7; 0xF6; 0xF0; 0xEF; 0xEE; 0xE8 ]
;;

let show r =
  List.iter r.bus ~f:(function
    | Bytes l ->
      printf
        "bus  %s\n"
        (String.concat ~sep:" " (List.map l ~f:(fun (b, a) -> sprintf "%02X%s" b (if a then "" else " NAK"))))
    | Bad s -> printf "bus  %s\n" s);
  List.iter r.times ~f:print_endline;
  let words l = String.concat ~sep:" " (List.map l ~f:(sprintf "%03X")) in
  printf "controller: %s\nTM1637: %s\n" (words r.ctl_rx) (words r.regs_rx)
;;

let%expect_test "a display written and its keys read, at 4 to 12 and 40 clocks a tick" =
  List.iter [ 4; 5; 6; 7; 8; 9; 10; 11; 12; 40 ] ~f:(fun clkdiv ->
    [%test_result: result] (session ~clkdiv ()) ~expect:(expect_ok steps));
  show (session ());
  [%expect {|
    bus  40
    bus  C0 06 DB 4F 66
    bus  8A
    bus  42 F5
    bus  42 F5
    bus  44
    bus  C5 40 3F
    bus  42 FF
    bus  42 E8
    bus  40
    bus  C4 6D 7D 07
    bus  87
    controller: 040 0C0 006 0DB 04F 066 08A 042 0F5 042 0F5 044 0C5 040 03F 042 0FF 042 0E8 040 0C4 06D 07D 007 087
    TM1637: 006 1DB 24F 366 88A 540 53F 46D 57D 887
    |}]
;;

let%expect_test "faults on the wire, at 4 and 9 clocks a tick" =
  List.iter [ 4; 9 ] ~f:(fun clkdiv -> [%test_result: result] (faulted ~clkdiv ()) ~expect:faulted_ok);
  show (faulted ~clkdiv:4 ());
  [%expect {|
    bus  40
    bus  C0 06 5B 4F 66
    bus  8A NAK
    bus  42 F5
    bus  42 F5
    bus  C5 40 3F
    bus  42 FF
    bus  42 E8
    bus  40
    bus  C4 6D 7D 07
    bus  87
    controller: 040 0C0 006 05B 04F 066 18A 042 0F5 042 0F5 144 0C5 040 03F 042 0FF 042 0E8 040 0C4 06D 07D 007 087
    TM1637: 006 15B 24F 366 88A 540 46D 57D 887
    |}]
;;

let%test_unit "no TM1637: no ACK, and 0xFF read" =
  List.iter [ 4; 9 ] ~f:(fun clkdiv ->
    [%test_result: result] (session ~bus:absent ~regs:absent ~clkdiv ()) ~expect:(absent_ok steps))
;;

let%test_unit "the TM1637 against a controller played here, CLK low and high 20 to 60 clocks" =
  List.iter [ 1; 2; 3; 4; 5 ] ~f:(fun seed ->
    let bus, rx = foreign ~seed ~least:20 steps in
    let want = expected_bus steps in
    [%test_result: packet list] bus ~expect:want;
    [%test_result: int list] rx ~expect:(model want))
;;

let%test_unit "random displays, brightness and keys" =
  let gen_step =
    let open Quickcheck.Generator.Let_syntax in
    match%bind Int.gen_incl 0 4 with
    | 0 ->
      let%map fixed = Bool.quickcheck_generator in
      Send [ (if fixed then 0x44 else 0x40) ]
    | 1 ->
      let%bind start = Int.gen_incl 0 7 in
      let%map data = List.gen_with_length 3 (Int.gen_incl 0 255) in
      Send ((0xC0 lor start) :: data)
    | 2 ->
      let%map c = Int.gen_incl 0 15 in
      Send [ 0x80 lor c ]
    | 3 ->
      let%map k = Int.gen_incl 0 255 in
      Key k
    | _ -> return read_keys
  in
  Quickcheck.test
    (Quickcheck.Generator.tuple2 (Int.gen_incl 4 12) (List.gen_with_length 8 gen_step))
    ~trials:20
    ~sexp_of:(fun (k, _) -> [%sexp (k : int)])
    ~f:(fun (clkdiv, steps) -> [%test_result: result] (run ~clkdiv steps) ~expect:(expect_ok steps))
;;

let%expect_test "planted bugs" =
  let caught ?bus ?regs ?ctl () =
    (not ([%equal: result] (session ?bus ?regs ?ctl ()) (expect_ok steps)))
    || (not ([%equal: result] (faulted ?bus ?regs ?ctl ~clkdiv:4 ()) faulted_ok))
    || (not ([%equal: result] (session ?ctl ~bus:absent ~regs:absent ()) (absent_ok steps)))
    ||
    let p, rx = foreign ?bus ?regs ~seed:1 ~least:20 steps in
    let want = expected_bus steps in
    not ([%equal: packet list] p want && [%equal: int list] rx (model want))
  in
  let fw good ~pattern ~with_ =
    let s = String.substr_replace_first good ~pattern ~with_ in
    assert (not (String.equal s good));
    s
  in
  let b = fw Firmware.tm1637_bus
  and r = fw Firmware.tm1637_regs
  and c = fw Firmware.tm1637_ctl in
  printf "the programs as they are: %s\n" (if caught () then "WRONG" else "right");
  List.iter
    [ "no START", caught ~ctl:(c ~pattern:"set pins, 0     side 1 [3]" ~with_:"nop             side 1 [3]") ()
    ; ( "DIO changed as CLK rises"
      , caught
          ~ctl:
            (c
               ~pattern:"bits:   out pins, 1     side 0 [2]      ; 1..3: the bit, least significant first; a 1 lets DIO go\n        nop             side 1 [1]"
               ~with_:"bits:   nop             side 0 [2]\n        out pins, 1     side 1 [1]")
          () )
    ; "CLK 5 ticks high", caught ~ctl:(c ~pattern:"nop             side 1 [1]" ~with_:"nop             side 1 [2]") ()
    ; "DIO not let go for the ACK", caught ~ctl:(c ~pattern:"set pins, 1     side 0          ; 1" ~with_:"set pins, 0     side 0          ; 1") ()
    ; "the ACK not read", caught ~ctl:(c ~pattern:"in pins, 1      side 1          ; 4" ~with_:"in null, 1      side 1          ; 4") ()
    ; "no clock with DIO low before STOP", caught ~ctl:(c ~pattern:"set pins, 0     side 0 [2]      ; 1..3: DIO low" ~with_:"set pins, 1     side 0 [2]      ; 1..3: DIO low") ()
    ; "TM1637: no ACK", caught ~bus:(b ~pattern:"set pins, 0             ; the 8th falling edge: DIO held low" ~with_:"set pins, 1             ; the 8th falling edge: DIO held low") ()
    ; ( "TM1637: ACK held a clock too long"
      , caught
          ~bus:
            (b
               ~pattern:"wait 0 pin 0\n        set pins, 1             ; let go as it ends"
               ~with_:"wait 0 pin 0\n        wait 1 pin 0\n        wait 0 pin 0\n        set pins, 1             ; let go as it ends")
          () )
    ; "TM1637: B0 taken for B1", caught ~bus:(b ~pattern:"in null, 9" ~with_:"in null, 8") ()
    ; "TM1637: B7 B6 not looked at", caught ~bus:(b ~pattern:"jmp x!=y ack" ~with_:"nop") ()
    ; "TM1637: the newest key image not taken", caught ~bus:(b ~pattern:"jmp !osre fresh" ~with_:"nop") ()
    ; "TM1637: the key image not kept", caught ~bus:(b ~pattern:"mov osr, x              ; or keep" ~with_:"nop                     ; or keep") ()
    ; "TM1637: key bits a clock late", caught ~bus:(b ~pattern:"set y, 7\n        wait 1 pin 0" ~with_:"set y, 7\n        wait 1 pin 0\n        wait 0 pin 0\n        wait 1 pin 0") ()
    ; "TM1637: STOP not seen", caught ~bus:(b ~pattern:"jmp idle                ; CLK still high" ~with_:"jmp same                ; CLK still high") ()
    ; "TM1637: commands not marked", caught ~bus:(b ~pattern:"in y, 1" ~with_:"in null, 1") ()
    ; "decoder: fixed mode never set", caught ~regs:(r ~pattern:"jmp !x next             ; 0: the address" ~with_:"jmp next                ; 0: the address") ()
    ; "decoder: C6H not ignored", caught ~regs:(r ~pattern:"jmp next                ; C6H or C7H" ~with_:"jmp ok                  ; C6H or C7H") ()
    ; "decoder: the address not counted", caught ~regs:(r ~pattern:"jmp !x up" ~with_:"jmp next") ()
    ; "decoder: B3 taken for B2", caught ~regs:(r ~pattern:"out null, 2" ~with_:"out null, 3") ()
    ; "decoder: display control as a write", caught ~regs:(r ~pattern:"set x, 8\n        in x, 4" ~with_:"set x, 0\n        in x, 4") ()
    ]
    ~f:(fun (name, c) -> printf "%-46s %s\n" name (if c then "caught" else "MISSED"));
  [%expect {|
    the programs as they are: right
    no START                                       caught
    DIO changed as CLK rises                       caught
    CLK 5 ticks high                               caught
    DIO not let go for the ACK                     caught
    the ACK not read                               caught
    no clock with DIO low before STOP              caught
    TM1637: no ACK                                 caught
    TM1637: ACK held a clock too long              caught
    TM1637: B0 taken for B1                        caught
    TM1637: B7 B6 not looked at                    caught
    TM1637: the newest key image not taken         caught
    TM1637: the key image not kept                 caught
    TM1637: key bits a clock late                  caught
    TM1637: STOP not seen                          caught
    TM1637: commands not marked                    caught
    decoder: fixed mode never set                  caught
    decoder: C6H not ignored                       caught
    decoder: the address not counted               caught
    decoder: B3 taken for B2                       caught
    decoder: display control as a write            caught
    |}]
;;
