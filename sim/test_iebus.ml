(* IEBus mode 2 with the chip at both ends of one bus: the master
   ([Firmware.iebus_master], thread 0, P0) and a slave unit
   ([Firmware.iebus_slave], thread 1, P1), both open-drain and wired
   together, against a reader of the bus written here from the IEBus
   rules: a start bit, the line driven (low) for 170 us; then bits, each
   starting with the line driven, read 27 us after that edge (still driven:
   a 0, let go: a 1), one every 39 us; the broadcast bit, the master
   address (12 bits and parity), the slave address (12, parity, ACK), the
   control field (4, parity, ACK), the message length (8, parity, ACK) and
   that many data bytes (8, parity, ACK), most significant bit first, with
   even parity. A frame to one unit ends at the first ACK bit that is a 1.
   The reader also checks the master's own times exactly: a 1 driven for
   20 us, a 0 for 32 (an ACK, which the slave drives, 30 to 35). The
   cocotb test runs the same firmware on the RTL, read by sigrok's IEBus
   decoder from pull request 106, which this project did not write. *)

open! Core
module Isa = Pe_model.Isa
module Asm = Pe_model.Asm
module Firmware = Pe_model.Firmware

type field =
  { value : int
  ; parity_ok : bool
  ; ack : bool option (* None: a field without an ACK bit *)
  }
[@@deriving sexp_of, equal, compare]

type frame =
  { broadcast : bool
  ; fields : field list (* the master address, the slave address, control, length, data *)
  }
[@@deriving sexp_of, equal, compare]

(* The frames on [line], one level a microsecond. *)
let read_bus (line : bool array) =
  let n = Array.length line in
  let low t = t < n && not line.(t) in
  let falls_at t = t > 0 && t < n && line.(t - 1) && not line.(t) in
  let low_for t =
    let r = ref t in
    while low !r do
      incr r
    done;
    !r - t
  in
  let exception Bad of string in
  let bad fmt = ksprintf (fun s -> raise (Bad s)) fmt in
  (* One bit from the edge at [e]: its value, after checking its times. *)
  let bit ~ack e =
    if not (falls_at e) then bad "no bit at %d us" e;
    let d = low_for e in
    let v = if low (e + 27) then 0 else 1 in
    (match v, ack with
     | 1, _ when d <> 20 -> bad "a 1 driven for %d us at %d" d e
     | 0, false when d <> 32 -> bad "a 0 driven for %d us at %d" d e
     | 0, true when d < 30 || d > 35 -> bad "an ACK driven for %d us at %d" d e
     | _ -> ());
    v
  in
  let frames = ref [] in
  let t = ref 1 in
  (try
     while !t < n do
       if falls_at !t && low_for !t >= 100
       then (
         let s = !t in
         if low_for s <> 170 then bad "a start bit of %d us at %d" (low_for s) s;
         let e = ref (s + 190) in
         let next ~ack =
           let v = bit ~ack !e in
           e := !e + 39;
           v
         in
         let broadcast = next ~ack:false = 0 in
         let field ~bits ~has_ack =
           let value = List.fold (List.range 0 bits) ~init:0 ~f:(fun a _ -> (a lsl 1) lor next ~ack:false) in
           let p = next ~ack:false in
           let parity_ok = (Int.popcount value + p) % 2 = 0 in
           let ack = if has_ack then Some (next ~ack:true = 0) else None in
           { value; parity_ok; ack }
         in
         let stops f = (not broadcast) && Option.equal Bool.equal f.ack (Some false) in
         let fields = ref [ field ~bits:12 ~has_ack:false ] in
         let add f =
           fields := f :: !fields;
           not (stops f)
         in
         if add (field ~bits:12 ~has_ack:true) && add (field ~bits:4 ~has_ack:true)
         then (
           let len = field ~bits:8 ~has_ack:true in
           if add len
           then (
             let k = ref (if len.value = 0 then 256 else len.value) in
             while !k > 0 && add (field ~bits:8 ~has_ack:true) do
               decr k
             done));
         frames := { broadcast; fields = List.rev !fields } :: !frames;
         t := !e - 39 + 1)
       else incr t
     done;
     Ok (List.rev !frames)
   with
   | Bad s -> Error s)
;;

(* The two threads on one bus, [clkdiv] clocks a microsecond, the master
   given [frames] (each (broadcast, master, slave, control, data)) and the
   slave the address [unit_]. [fault], if given, is a bit edge (counted
   from the first on the bus, 0 for the first): from 20 to 32 us after it
   something else on the bus holds it driven, as if a 0 were sent. Returns what is read on the
   bus, the master's RX words and the slave's. *)
let run
  ?(master = Firmware.iebus_master)
  ?(slave = Firmware.iebus_slave)
  ?(clkdiv = 1)
  ?(unit_ = 0x123)
  ?fault
  frames
  =
  let m =
    Isa.create_separate
      ~programs:[| Asm.assemble master; Asm.assemble slave |]
      ~pin_modes:(Array.init Isa.num_pins ~f:(fun i -> if i < 2 then Isa.Pin_mode.Open_drain else Input))
      ~threads:
        [ { (Firmware.iebus_master_config ~clkdiv) with timeout_vector = Asm.label master "done" }
        ; { (Firmware.iebus_slave_config ~clkdiv) with timeout_vector = Asm.label slave "sstart" }
        ]
  in
  let words =
    List.concat_map frames ~f:(fun (broadcast, master, slave, control, data) ->
      Firmware.iebus_master_words ~broadcast ~master ~slave ~control data)
  in
  let pending = Queue.of_list words in
  let us =
    List.sum (module Int) frames ~f:(fun (_, _, _, _, d) -> 190 + (39 * (34 + (10 * List.length d))) + 200) + 2000
  in
  let line = Array.create ~len:us true in
  let master_rx = Queue.create () in
  let slave_rx = Queue.create () in
  ignore (Isa.push_tx m ~thread:1 unit_ : bool);
  let edges = ref 0 in
  let held = ref None in
  let prev = ref true in
  for c = 0 to (us * clkdiv) - 1 do
    (match Queue.peek pending with
     | Some v -> if Isa.push_tx m ~thread:0 v then ignore (Queue.dequeue pending : int option)
     | None -> ());
    let out = Isa.pin_out m in
    let faulted = Option.value_map !held ~default:false ~f:(fun (a, b) -> c >= a && c < b) in
    let bus = out land 1 = 1 && out land 2 = 2 && not faulted in
    if !prev && not bus
    then (
      if Option.equal Int.equal fault (Some !edges) then held := Some (c + (20 * clkdiv), c + (32 * clkdiv));
      incr edges);
    prev := bus;
    let inputs = if bus then 0xFF else 0xFC in
    Isa.step m ~inputs;
    if c % clkdiv = 0 then line.(c / clkdiv) <- bus;
    Option.iter (Isa.pop_rx m ~thread:0) ~f:(Queue.enqueue master_rx);
    Option.iter (Isa.pop_rx m ~thread:1) ~f:(Queue.enqueue slave_rx)
  done;
  read_bus line, Queue.to_list master_rx, Queue.to_list slave_rx
;;

(* What a frame should look like on the bus, if [acked] (the unit is
   there, the frame is to it and arrives intact) or as a broadcast. *)
let expect ~acked (broadcast, master, slave, control, data) =
  let f ?ack value = { value; parity_ok = true; ack } in
  let ack = Some acked in
  { broadcast
  ; fields =
      (f master :: f ?ack slave :: f ?ack control :: f ?ack (List.length data) :: List.map data ~f:(f ?ack))
      |> fun l -> if broadcast || acked then l else List.take l 2
  }
;;

(* The slave's words for a frame it takes. *)
let slave_words (_, master, _, control, data) = (0x1000 lor master) :: control :: List.length data :: data

let me = 0x123

(* A command to this unit (write data, 0xF), one to a unit that is not
   there, and a broadcast that carries this unit's address: only the first
   is this unit's to take. *)
let session =
  [ false, 0x0A5, me, 0xF, [ 0x12; 0x34; 0xAB ]
  ; false, 0x0A5, 0x456, 0xE, [ 0x01 ]
  ; true, 0x7FF, me, 0xF, [ 0x00; 0xFF ]
  ]
;;

let session_ok =
  ( Ok (List.mapi session ~f:(fun i fr -> expect ~acked:(i = 0) fr))
  , [ 6; 0; 5 ]
  , slave_words (List.hd_exn session) )
;;

(* The first data byte of the first frame (0x12) has its bit 3 turned into
   a 0 by something else on the bus: the slave finds the parity wrong,
   does not acknowledge, and the master stops there. Before that bit's
   edge: the start bit's and the broadcast bit's, 13 for the master
   address, 14 for the slave address, 6 for the control field, 10 for the
   length and 3 for the byte's first bits. *)
let faulted_edge = 2 + 13 + 14 + 6 + 10 + 3

let faulted_ok =
  let f0 = List.nth_exn session 0 in
  let good = expect ~acked:true f0 in
  let first = List.take good.fields 4 @ [ { value = 0x02; parity_ok = false; ack = Some false } ] in
  ( Ok ({ good with fields = first } :: List.map (List.tl_exn session) ~f:(expect ~acked:false))
  , [ 3; 0; 5 ]
  , List.take (slave_words f0) 3 )
;;

type result = (frame list, string) Result.t * int list * int list [@@deriving sexp_of, equal, compare]

let%test_unit "programs: 57 and 72 words" =
  [%test_result: int * int]
    (Array.length (Asm.assemble Firmware.iebus_master), Array.length (Asm.assemble Firmware.iebus_slave))
    ~expect:(57, 72)
;;

let%test_unit "the constants are the labels" =
  [%test_result: int * int]
    (Firmware.iebus_master_done, Firmware.iebus_slave_start)
    ~expect:(Asm.label Firmware.iebus_master "done", Asm.label Firmware.iebus_slave "sstart")
;;

let%expect_test "three frames at 1 MHz and at 10 MHz" =
  List.iter [ 1; 10 ] ~f:(fun clkdiv -> [%test_result: result] (run ~clkdiv session) ~expect:session_ok);
  let bus, master, slave = run session in
  print_s [%sexp (bus : (frame list, string) Result.t)];
  printf "master: %s\nslave: %s\n"
    (String.concat ~sep:" " (List.map master ~f:Int.to_string))
    (String.concat ~sep:" " (List.map slave ~f:(sprintf "0x%x")));
  [%expect {|
    (Ok
     (((broadcast false)
       (fields
        (((value 165) (parity_ok true) (ack ()))
         ((value 291) (parity_ok true) (ack (true)))
         ((value 15) (parity_ok true) (ack (true)))
         ((value 3) (parity_ok true) (ack (true)))
         ((value 18) (parity_ok true) (ack (true)))
         ((value 52) (parity_ok true) (ack (true)))
         ((value 171) (parity_ok true) (ack (true))))))
      ((broadcast false)
       (fields
        (((value 165) (parity_ok true) (ack ()))
         ((value 1110) (parity_ok true) (ack (false))))))
      ((broadcast true)
       (fields
        (((value 2047) (parity_ok true) (ack ()))
         ((value 291) (parity_ok true) (ack (false)))
         ((value 15) (parity_ok true) (ack (false)))
         ((value 2) (parity_ok true) (ack (false)))
         ((value 0) (parity_ok true) (ack (false)))
         ((value 255) (parity_ok true) (ack (false))))))))
    master: 6 0 5
    slave: 0x10a5 0xf 0x3 0x12 0x34 0xab
    |}]
;;

let%test_unit "a data bit hit on the bus: no ACK, and the master stops" =
  List.iter [ 1; 10 ] ~f:(fun clkdiv ->
    [%test_result: result] (run ~clkdiv ~fault:faulted_edge session) ~expect:faulted_ok)
;;

let%test_unit "random frames" =
  let gen =
    let open Quickcheck.Generator.Let_syntax in
    let%bind broadcast = Bool.quickcheck_generator in
    let%bind master = Int.gen_incl 0 0xFFF in
    let%bind to_me = Bool.quickcheck_generator in
    let%bind other = Int.gen_incl 0 0xFFF in
    let%bind control = Quickcheck.Generator.of_list [ 0xA; 0xB; 0xE; 0xF ] in
    let%bind k = Int.gen_incl 1 6 in
    let%map data = List.gen_with_length k (Int.gen_incl 0 255) in
    broadcast, master, (if to_me || other = me then me else other), control, data
  in
  Quickcheck.test
    (List.gen_with_length 2 gen)
    ~trials:20
    ~sexp_of:[%sexp_of: (bool * int * int * int * int list) list]
    ~f:(fun frames ->
      let taken (b, _, s, _, _) = (not b) && s = me in
      [%test_result: result]
        (run frames)
        ~expect:
          ( Ok (List.map frames ~f:(fun fr -> expect ~acked:(taken fr) fr))
          , List.map frames ~f:(fun ((b, _, _, _, d) as fr) -> if b || taken fr then List.length d + 3 else 0)
          , List.concat_map (List.filter frames ~f:taken) ~f:slave_words ))
;;

let%expect_test "planted bugs" =
  let caught ?(master = Firmware.iebus_master) ?(slave = Firmware.iebus_slave) () =
    (not ([%equal: result] (run ~master ~slave session) session_ok))
    || not ([%equal: result] (run ~master ~slave ~fault:faulted_edge session) faulted_ok)
  in
  let fw good ~pattern ~with_ =
    let s = String.substr_replace_first good ~pattern ~with_ in
    assert (not (String.equal s good));
    s
  in
  let m = fw Firmware.iebus_master
  and s = fw Firmware.iebus_slave in
  printf "the programs as they are: %s\n" (if caught () then "WRONG" else "right");
  List.iter
    [ "a start bit of 90 us", caught ~master:(m ~pattern:"set y, 20" ~with_:"set y, 10") ()
    ; "a bit 1 us long", caught ~master:(m ~pattern:"set pins, 1 [4]         ; 32..36\n        nop" ~with_:"set pins, 1 [5]         ; 32..36\n        nop") ()
    ; "a 1 let go at 19 us", caught ~master:(m ~pattern:"nop [3]                 ; 16..19\n        out pins, 1 [11]        ; 20..31: the bit:" ~with_:"nop [2]                 ; 16..19\n        out pins, 1 [12]        ; 20..31: the bit:") ()
    ; "no parity bit made", caught ~master:(m ~pattern:"mov pins, crc [11]" ~with_:"mov pins, null [11]") ()
    ; "the parity not started again", caught ~master:(m ~pattern:"mov crc, null [15]" ~with_:"nop [15]") ()
    ; "the ACK not looked at", caught ~master:(m ~pattern:"wait 0 pin 0 timeout" ~with_:"nop") ()
    ; "every frame a broadcast", caught ~master:(m ~pattern:"in null, 16" ~with_:"nop") ()
    ; "the fields not counted", caught ~master:(m ~pattern:"jmp x-- went            ; 29" ~with_:"jmp went                ; 29") ()
    ; "the slave reads at 20 us", caught ~slave:(s ~pattern:"nop [7]\n        in pins, 1\n        wait 1 pin 1 timeout\n        jmp !isrf fbit" ~with_:"nop [0]\n        in pins, 1\n        wait 1 pin 1 timeout\n        jmp !isrf fbit") ()
    ; "the slave not checking parity", caught ~slave:(s ~pattern:"jmp y-- look            ; e+4" ~with_:"nop                     ; e+4") ()
    ; "the slave taking any address", caught ~slave:(s ~pattern:"jmp x!=y look" ~with_:"nop") ()
    ; "the slave taking broadcasts", caught ~slave:(s ~pattern:"jmp !y look" ~with_:"nop") ()
    ; "the slave's ACK let go at 25 us", caught ~slave:(s ~pattern:"nop [7]                 ; e+24..e+31" ~with_:"nop [0]                 ; e+24..e+31") ()
    ; "the control field read as 8 bits", caught ~slave:(s ~pattern:"in null, 4\n        jmp pad" ~with_:"nop\n        jmp pad") ()
    ]
    ~f:(fun (name, c) -> printf "%-36s %s\n" name (if c then "caught" else "MISSED"));
  [%expect {|
    the programs as they are: right
    a start bit of 90 us                 caught
    a bit 1 us long                      caught
    a 1 let go at 19 us                  caught
    no parity bit made                   caught
    the parity not started again         caught
    the ACK not looked at                caught
    every frame a broadcast              caught
    the fields not counted               caught
    the slave reads at 20 us             caught
    the slave not checking parity        caught
    the slave taking any address         caught
    the slave taking broadcasts          caught
    the slave's ACK let go at 25 us      caught
    the control field read as 8 bits     caught
    |}]
;;
