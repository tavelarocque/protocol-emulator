(* Telink SWire with the chip at both ends of one wire: the master
   ([Firmware.swire_master], thread 0, P0) and a slave
   ([Firmware.swire_slave], thread 1, P1), both open-drain and joined as
   on a board, the slave's memory kept by a host played here. Against
   them, a reader of the wire written from Telink's description of SWM and
   SWS (its figure 7-1 and the text with it, as pvvx's TLSRPGM repository
   gives them) and from the frames pvvx's TlsrComProg825x makes: every
   bit is 5 units and begins with the line low, a 0 low for 1 unit and a
   1 for 4; the master's frames are ten cells 5 units apart (a cmd bit, a
   byte with its most significant bit first, and the end, 1 unit low); a
   transaction is START (cmd 1, 0x5A), the address bytes, RW_ID (bit 7
   for a read), then the bytes written or, for each byte read, 1 unit low
   from the master and the slave's 8 cells and 1 unit low, the slave
   starting only once the line has been high longer than the master held
   it low; and END (cmd 1, 0xFF). The reader knows which end pulled each
   low, as a probe on each side of a small series resistor would: the
   master's frames and triggers must be the master's, the read bytes the
   slave's, and no low may be both. The chip's own times are checked
   exactly too: every low 4 or 16 ticks, every cell 20, every answer the
   same time after its trigger. The slave is also driven alone by a master
   played here as TlsrComProg drives the wire, frames back to back with
   no gap at all. The cocotb test runs the same firmware on
   the RTL, judged by hacst's SWire decoder for sigrok, which this project
   did not write. *)

open! Core
module Isa = Pe_model.Isa
module Asm = Pe_model.Asm
module Firmware = Pe_model.Firmware

type txn =
  | Lone of int (* a command frame outside a transaction, as sent *)
  | Write of
      { address : int
      ; id : int
      ; data : int list
      }
  | Read of
      { address : int
      ; id : int
      ; data : int option list (* None: no answer *)
      }
[@@deriving sexp_of, equal, compare]

(* In clock cycles: the length of every low, every cell (fall to fall
   inside a frame or a slave's byte) and every answer (from the end of
   its trigger to the slave's first fall). *)
type times =
  { lows : int list
  ; cells : int list
  ; answers : int list
  }
[@@deriving sexp_of, equal, compare]

type side =
  | Master
  | Slave

(* The transactions on the wire, a level a cycle, with [unit_] cycles a
   unit; [m] and [s] say in which cycles the master and the slave pull
   the line low. *)
let read_wire ~addr_bytes ~unit_ ~(line : bool array) ~(m : bool array) ~(s : bool array) =
  let exception Bad of string in
  let bad fmt = ksprintf (fun s -> raise (Bad s)) fmt in
  let n = Array.length line in
  let lows =
    let acc = ref [] in
    let t = ref 0 in
    while !t < n do
      if not line.(!t)
      then (
        let f = !t in
        let by_m = ref false
        and by_s = ref false
        and both = ref false in
        while !t < n && not line.(!t) do
          if m.(!t) && s.(!t) then both := true;
          if m.(!t) then by_m := true;
          if s.(!t) then by_s := true;
          incr t
        done;
        acc := (f, !t - f, !by_m, !by_s, !both) :: !acc)
      else incr t
    done;
    Array.of_list (List.rev !acc)
  in
  let count = Array.length lows in
  let fall i =
    let f, _, _, _, _ = lows.(i) in
    f
  in
  let len i =
    let _, l, _, _, _ = lows.(i) in
    l
  in
  let cells = ref [] in
  let answers = ref [] in
  try
    let who i =
      let f, _, by_m, by_s, both = lows.(i) in
      if both || (by_m && by_s) then bad "both ends pulled the line low at %d" f;
      if by_m then Master else Slave
    in
    (* A cell's bit: 1 unit low a 0, 4 a 1. *)
    let bit i =
      let l = len i in
      if 2 * l >= unit_ && 2 * l <= 3 * unit_
      then 0
      else if 2 * l >= 7 * unit_ && 2 * l <= 9 * unit_
      then 1
      else bad "a low of %d cycles at %d" l (fall i)
    in
    (* [k] cells from [i], each 5 units after the one before, all [side]'s;
       the last is the end, 1 unit low. Their bits but the end's. *)
    let cells_from i k side ~what =
      if i + k > count then bad "%s cut short at %d" what (if i < count then fall i else n);
      List.init k ~f:(fun j ->
        let c = i + j in
        (match side, who c with
         | Master, Slave | Slave, Master -> bad "%s with a cell from the other end at %d" what (fall c)
         | _ -> ());
        if j > 0
        then (
          let p = fall c - fall (c - 1) in
          if p <> 5 * unit_ then bad "%s with a cell of %d cycles at %d" what p (fall (c - 1));
          cells := p :: !cells);
        let b = bit c in
        if j = k - 1 && b <> 0 then bad "%s whose end is 4 units low at %d" what (fall c);
        b)
      |> List.drop_last_exn
    in
    let value bits = List.fold bits ~init:0 ~f:(fun a b -> (a lsl 1) lor b) in
    (* A master's frame at [i]: its cmd bit and byte as one 9-bit value.
       The next frame may not begin before this one's end cell is over. *)
    let frame i =
      let v = value (cells_from i 10 Master ~what:"a frame") in
      let e = i + 9 in
      if e + 1 < count && fall (e + 1) - fall e < 5 * unit_
      then bad "a fall %d cycles after a frame's end at %d" (fall (e + 1) - fall e) (fall e);
      v
    in
    let out = ref [] in
    let i = ref 0 in
    while !i < count do
      let v = frame !i in
      i := !i + 10;
      if v = 0x15A
      then (
        let header = Queue.create () in
        for _ = 0 to addr_bytes do
          let v = frame !i in
          if v > 0xFF then bad "a command in a transaction's header at %d" (fall !i);
          i := !i + 10;
          Queue.enqueue header v
        done;
        let header = Queue.to_list header in
        let address = List.fold (List.drop_last_exn header) ~init:0 ~f:(fun a b -> (a lsl 8) lor b)
        and rw = List.last_exn header in
        let id = rw land 0x7F in
        if rw land 0x80 = 0
        then (
          let data = ref [] in
          let fin = ref false in
          while not !fin do
            if !i >= count then bad "a write with no END";
            let v = frame !i in
            i := !i + 10;
            if v = 0x1FF
            then fin := true
            else if v > 0xFF
            then bad "a command 0x%03X in a write" v
            else data := v :: !data
          done;
          out := Write { address; id; data = List.rev !data } :: !out)
        else (
          let data = ref [] in
          let fin = ref false in
          while not !fin do
            if !i >= count then bad "a read with no END";
            (match who !i with
             | Slave -> bad "the slave pulled the line low unasked at %d" (fall !i)
             | Master -> ());
            if bit !i = 1
            then (
              let v = frame !i in
              if v <> 0x1FF then bad "a read ended by 0x%03X" v;
              i := !i + 10;
              fin := true)
            else (
              let t = !i in
              incr i;
              if !i < count && (match who !i with Slave -> true | Master -> false)
              then (
                let a = fall !i - (fall t + len t) in
                if a <= len t then bad "an answer before the line was high longer than low at %d" (fall !i);
                answers := a :: !answers;
                data := Some (value (cells_from !i 9 Slave ~what:"a byte read")) :: !data;
                i := !i + 9)
              else data := None :: !data)
          done;
          out := Read { address; id; data = List.rev !data } :: !out))
      else if v > 0xFF
      then out := Lone v :: !out
      else bad "a byte outside a transaction at %d" (fall (!i - 10))
    done;
    let sorted l = List.dedup_and_sort l ~compare in
    Ok
      ( List.rev !out
      , { lows = sorted (List.init count ~f:len); cells = sorted !cells; answers = sorted !answers } )
  with
  | Bad s -> Error s
;;

type cmd =
  | End (* a lone END, as TlsrComProg sends first *)
  | Wr of int * int * int list (* address, ID, the bytes *)
  | Rd of int * int * int (* address, ID, how many bytes *)
[@@deriving sexp_of]

let master_words ~addr_bytes = function
  | End -> [ Firmware.swire_end ]
  | Wr (address, id, data) -> Firmware.swire_master_words ~id ~addr_bytes ~address (Swire_write data)
  | Rd (address, id, n) -> Firmware.swire_master_words ~id ~addr_bytes ~address (Swire_read n)
;;

(* A thread that does nothing: an end that is not there. *)
let absent = "w: wait 0 pin 7\n jmp w"

type result =
  { wire : (txn list * times, string) Result.t
  ; master_rx : int list
  ; slave_rx : int list
  }
[@@deriving sexp_of, equal, compare]

(* The master and the slave on one wire, [clkdiv] clocks a tick, the
   master given [cmds] and the slave's host [bytes] to answer reads with.
   [foreign], given a cycle, says whether a master played here pulls the
   line low then; [ticks] is how long to run, in ticks. *)
let run
  ?(master = Firmware.swire_master)
  ?(slave = Firmware.swire_slave)
  ?(clkdiv = 2)
  ?foreign
  ?ticks
  ~addr_bytes
  ~bytes
  cmds
  =
  let label p l = Option.value (Option.try_with (fun () -> Asm.label p l)) ~default:0 in
  let m =
    Isa.create_separate
      ~programs:[| Asm.assemble master; Asm.assemble slave |]
      ~pin_modes:(Array.init Isa.num_pins ~f:(fun i -> if i < 2 then Isa.Pin_mode.Open_drain else Input))
      ~threads:
        [ { (Firmware.swire_master_config ~clkdiv) with timeout_vector = label master "none" }
        ; { (Firmware.swire_slave_config ~clkdiv) with timeout_vector = label slave "lost" }
        ]
  in
  let tx0 = Queue.of_list (List.concat_map cmds ~f:(master_words ~addr_bytes))
  and tx1 = Queue.of_list (Firmware.swire_slave_words ~addr_bytes bytes) in
  let ticks =
    match ticks with
    | Some t -> t
    | None -> (260 * Queue.length tx0) + (240 * List.length bytes) + 400
  in
  let n = ticks * clkdiv in
  let line = Array.create ~len:n true
  and pm = Array.create ~len:n false
  and ps = Array.create ~len:n false in
  let rx0 = Queue.create ()
  and rx1 = Queue.create () in
  for c = 0 to n - 1 do
    let feed q thread =
      match Queue.peek q with
      | Some v -> if Isa.push_tx m ~thread v then ignore (Queue.dequeue q : int option)
      | None -> ()
    in
    feed tx0 0;
    feed tx1 1;
    let out = Isa.pin_out m in
    let f = Option.value_map foreign ~default:false ~f:(fun f -> f c) in
    pm.(c) <- out land 1 = 0 || f;
    ps.(c) <- out land 2 = 0;
    line.(c) <- not (pm.(c) || ps.(c));
    Isa.step m ~inputs:(if line.(c) then 0xFF else 0xFC);
    Option.iter (Isa.pop_rx m ~thread:0) ~f:(Queue.enqueue rx0);
    Option.iter (Isa.pop_rx m ~thread:1) ~f:(Queue.enqueue rx1)
  done;
  { wire = read_wire ~addr_bytes ~unit_:(4 * clkdiv) ~line ~m:pm ~s:ps
  ; master_rx = Queue.to_list rx0
  ; slave_rx = Queue.to_list rx1
  }
;;

(* What should happen: each read answered with the slave's next bytes
   while they last, [answer] cycles after its trigger. *)
let expect ?(answered = true) ~addr_bytes ~clkdiv ~answer ~bytes cmds =
  let left = ref (if answered then bytes else []) in
  let take () =
    match !left with
    | b :: rest ->
      left := rest;
      Some b
    | [] -> None
  in
  let header address id =
    (0x15A :: List.init addr_bytes ~f:(fun k -> (address lsr (8 * (addr_bytes - 1 - k))) land 0xFF)) @ [ id ]
  in
  let txns, mrx, srx =
    List.map cmds ~f:(function
      | End -> Lone 0x1FF, [], [ 0x1FF ]
      | Wr (address, id, data) -> Write { address; id; data }, [], header address id @ data @ [ 0x1FF ]
      | Rd (address, id, k) ->
        let data = Queue.create () in
        for _ = 1 to k do
          Queue.enqueue data (take ())
        done;
        let data = Queue.to_list data in
        ( Read { address; id; data }
        , List.map data ~f:(Option.value ~default:0xFFFF)
        , header address (0x80 lor id) @ [ 0x1FF ] ))
    |> List.unzip3
  in
  let any_answer = List.exists txns ~f:(function Read { data; _ } -> List.exists data ~f:Option.is_some | _ -> false) in
  { wire =
      Ok
        ( txns
        , { lows = [ 4 * clkdiv; 16 * clkdiv ]; cells = [ 20 * clkdiv ]; answers = (if any_answer then [ answer ] else []) } )
  ; master_rx = List.concat mrx
  ; slave_rx = List.concat srx
  }
;;

(* The answer's delay in cycles, from the end of the trigger to the
   slave's first fall: 16 ticks from the trigger's fall to the slave's
   (it reads the cmd bit 2 units in, then loads its byte), and what the
   synchroniser adds, rounded to the tick, which depends on where in a
   tick the master let go: the chip's master lets go as its tick ends, the
   one [tlsr] plays at a unit's start. About 4 units, more than the
   trigger's 1, as Telink asks; less than the 10 units hacst's decoder
   waits. *)
let answer ?(tlsr = false) ~clkdiv () =
  match clkdiv, tlsr with
  | 1, _ -> 19
  | 2, false -> 36
  | 2, true -> 35
  | 3, false -> 51
  | 3, true -> 52
  | 4, false -> 68
  | 4, true -> 69
  | _ -> assert false
;;

(* A TLSR825x session, 3 address bytes, as TlsrComProg's begins: a lone
   END, the SWS speed register (0x00B2) set to 0x32 and read back, the CPU
   stopped (0x0602 = 0x05), then four bytes written at 0x840000 by ID 5
   and read back, and the two chip ID bytes at 0x00007E. *)
let session =
  [ End
  ; Wr (0x0000B2, 0, [ 0x32 ])
  ; Rd (0x0000B2, 0, 1)
  ; Wr (0x000602, 0, [ 0x05 ])
  ; Wr (0x840000, 5, [ 0xDE; 0xAD; 0x01; 0x7F ])
  ; Rd (0x840000, 5, 4)
  ; Rd (0x00007E, 0, 2)
  ]
;;

let session_bytes = [ 0x32; 0xDE; 0xAD; 0x01; 0x7F; 0x02; 0x55 ]

let%test_unit "programs: 41 and 71 words" =
  [%test_result: int * int]
    (Array.length (Asm.assemble Firmware.swire_master), Array.length (Asm.assemble Firmware.swire_slave))
    ~expect:(41, 71)
;;

let%test_unit "the constants are the labels" =
  [%test_result: int * int]
    (Firmware.swire_master_none, Firmware.swire_slave_lost)
    ~expect:(Asm.label Firmware.swire_master "none", Asm.label Firmware.swire_slave "lost")
;;

(* A master played here as TlsrComProg drives the wire from a UART, a
   UART bit a unit: frames back to back, each cell 5 units after the one
   before and the next frame's first 5 units after the last's end, no
   gap anywhere; for a read the trigger 5 units after RW_ID's end, and
   the next trigger or END [after] units after a trigger's fall (the UART
   cannot listen and send at once, so it gives the slave a fixed time).
   [stop] cuts the first frame short after so many of its cells, to drop
   it part way. In cycles, [unit_] a unit: when it pulls the line low,
   and how long it all takes. *)
let tlsr ?(after = 50) ?stop ~unit_ ~addr_bytes cmds =
  let lows = Queue.create () in
  let t = ref (4 * unit_) in
  let cell b =
    Queue.enqueue lows (!t, if b = 1 then 4 * unit_ else unit_);
    t := !t + (5 * unit_)
  in
  let first = ref true in
  let frame v =
    let k = if !first then Option.value stop ~default:10 else 10 in
    first := false;
    List.iteri
      (List.init 9 ~f:(fun j -> (v lsr (8 - j)) land 1) @ [ 0 ])
      ~f:(fun j b -> if j < k then cell b else if j = k then t := !t + (10 * unit_))
  in
  List.iter cmds ~f:(fun c ->
    List.iter (master_words ~addr_bytes c) ~f:(fun w ->
      if w land 0x200 = 0
      then frame w
      else
        for _ = 0 to w land 0xFF do
          Queue.enqueue lows (!t, unit_);
          t := !t + (after * unit_)
        done));
  let n = !t + (10 * unit_) in
  let a = Array.create ~len:n false in
  Queue.iter lows ~f:(fun (f, l) -> Array.fill a ~pos:f ~len:l true);
  (fun c -> c < n && a.(c)), n
;;

(* The session from [tlsr], with no master thread: the slave alone. *)
let run_tlsr ?slave ?after ?stop ~clkdiv ~addr_bytes ~bytes cmds =
  let foreign, n = tlsr ?after ?stop ~unit_:(4 * clkdiv) ~addr_bytes cmds in
  run ~master:absent ?slave ~foreign ~ticks:(n / clkdiv + 1) ~clkdiv ~addr_bytes ~bytes cmds
;;

let tlsr_expect ~clkdiv ~addr_bytes ~bytes cmds =
  { (expect ~addr_bytes ~clkdiv ~answer:(answer ~tlsr:true ~clkdiv ()) ~bytes cmds) with master_rx = [] }
;;

let show r =
  (match r.wire with
   | Error e -> printf "wire: %s\n" e
   | Ok (txns, times) ->
     List.iter txns ~f:(function
       | Lone v -> printf "%03X alone\n" v
       | Write { address; id; data } ->
         printf "write %06X ID %d: %s\n" address id (String.concat ~sep:" " (List.map data ~f:(sprintf "%02X")))
       | Read { address; id; data } ->
         printf
           "read  %06X ID %d: %s\n"
           address
           id
           (String.concat ~sep:" " (List.map data ~f:(Option.value_map ~default:"--" ~f:(sprintf "%02X")))));
     print_s [%sexp (times : times)]);
  let words l = String.concat ~sep:" " (List.map l ~f:(sprintf "%03X")) in
  printf "master: %s\nslave: %s\n" (words r.master_rx) (words r.slave_rx)
;;

let%expect_test "a session at 2 clocks a tick (1 Mbit/s at 40 MHz)" =
  show (run ~addr_bytes:3 ~bytes:session_bytes session);
  [%expect {|
    1FF alone
    write 0000B2 ID 0: 32
    read  0000B2 ID 0: 32
    write 000602 ID 0: 05
    write 840000 ID 5: DE AD 01 7F
    read  840000 ID 5: DE AD 01 7F
    read  00007E ID 0: 02 55
    ((lows (8 32)) (cells (40)) (answers (36)))
    master: 032 0DE 0AD 001 07F 002 055
    slave: 1FF 15A 000 000 0B2 000 032 1FF 15A 000 000 0B2 080 1FF 15A 000 006 002 000 005 1FF 15A 084 000 000 005 0DE 0AD 001 07F 1FF 15A 084 000 000 085 1FF 15A 000 000 07E 080 1FF
    |}]
;;

let%test_unit "the session at 1 to 4 clocks a tick" =
  List.iter [ 1; 2; 3; 4 ] ~f:(fun clkdiv ->
    [%test_result: result]
      (run ~clkdiv ~addr_bytes:3 ~bytes:session_bytes session)
      ~expect:(expect ~addr_bytes:3 ~clkdiv ~answer:(answer ~clkdiv ()) ~bytes:session_bytes session))
;;

(* A TLSR826x: 2 address bytes. *)
let session2 =
  List.map session ~f:(function
    | Wr (a, i, d) -> Wr (a land 0xFFFF, i, d)
    | Rd (a, i, k) -> Rd (a land 0xFFFF, i, k)
    | End -> End)
;;

let%expect_test "2 address bytes" =
  show (run ~addr_bytes:2 ~bytes:session_bytes session2);
  [%expect {|
    1FF alone
    write 0000B2 ID 0: 32
    read  0000B2 ID 0: 32
    write 000602 ID 0: 05
    write 000000 ID 5: DE AD 01 7F
    read  000000 ID 5: DE AD 01 7F
    read  00007E ID 0: 02 55
    ((lows (8 32)) (cells (40)) (answers (36)))
    master: 032 0DE 0AD 001 07F 002 055
    slave: 1FF 15A 000 0B2 000 032 1FF 15A 000 0B2 080 1FF 15A 006 002 000 005 1FF 15A 000 000 005 0DE 0AD 001 07F 1FF 15A 000 000 085 1FF 15A 000 07E 080 1FF
    |}]
;;

let%expect_test "the master alone, and a slave short of bytes" =
  let r = run ~slave:absent ~addr_bytes:3 ~bytes:session_bytes session in
  show r;
  [%test_result: result]
    r
    ~expect:{ (expect ~answered:false ~addr_bytes:3 ~clkdiv:2 ~answer:0 ~bytes:[] session) with slave_rx = [] };
  let bytes = List.take session_bytes 3 in
  let r = run ~addr_bytes:3 ~bytes session in
  show r;
  [%test_result: result] r ~expect:(expect ~addr_bytes:3 ~clkdiv:2 ~answer:36 ~bytes session);
  [%expect {|
    1FF alone
    write 0000B2 ID 0: 32
    read  0000B2 ID 0: --
    write 000602 ID 0: 05
    write 840000 ID 5: DE AD 01 7F
    read  840000 ID 5: -- -- -- --
    read  00007E ID 0: -- --
    ((lows (8 32)) (cells (40)) (answers ()))
    master: FFFF FFFF FFFF FFFF FFFF FFFF FFFF
    slave:
    1FF alone
    write 0000B2 ID 0: 32
    read  0000B2 ID 0: 32
    write 000602 ID 0: 05
    write 840000 ID 5: DE AD 01 7F
    read  840000 ID 5: DE AD -- --
    read  00007E ID 0: -- --
    ((lows (8 32)) (cells (40)) (answers (36)))
    master: 032 0DE 0AD FFFF FFFF FFFF FFFF
    slave: 1FF 15A 000 000 0B2 000 032 1FF 15A 000 000 0B2 080 1FF 15A 000 006 002 000 005 1FF 15A 084 000 000 005 0DE 0AD 001 07F 1FF 15A 084 000 000 085 1FF 15A 000 000 07E 080 1FF
    |}]
;;

let%test_unit "frames back to back, as TlsrComProg sends them, at 1 to 4 clocks a tick" =
  List.iter [ 1; 2; 3; 4 ] ~f:(fun clkdiv ->
    List.iter [ 3, session; 2, session2 ] ~f:(fun (addr_bytes, cmds) ->
      [%test_result: result]
        (run_tlsr ~clkdiv ~addr_bytes ~bytes:session_bytes cmds)
        ~expect:(tlsr_expect ~clkdiv ~addr_bytes ~bytes:session_bytes cmds)))
;;

let%expect_test "frames stopped part way: the slave drops them, says so and goes on" =
  let cmds = [ End; Wr (0x0000B2, 0, [ 0x32 ]) ] in
  List.iter [ 1; 4; 9 ] ~f:(fun stop ->
    let r = run_tlsr ~stop ~clkdiv:2 ~addr_bytes:3 ~bytes:[] cmds in
    printf "END stopped after %d cells: %s\n" stop (String.concat ~sep:" " (List.map r.slave_rx ~f:(sprintf "%03X"))));
  [%expect {|
    END stopped after 1 cells: 200 15A 000 000 0B2 000 032 1FF
    END stopped after 4 cells: 200 15A 000 000 0B2 000 032 1FF
    END stopped after 9 cells: 200 15A 000 000 0B2 000 032 1FF
    |}]
;;

let gen_cmds ~addr_bytes =
  let open Quickcheck.Generator.Let_syntax in
  let%bind k = Int.gen_incl 1 4 in
  List.gen_with_length
    k
    (let%bind kind = Int.gen_incl 0 5 in
     let%bind address = Int.gen_incl 0 ((1 lsl (8 * addr_bytes)) - 1) in
     let%bind id = Int.gen_incl 0 127 in
     let%bind len = Int.gen_incl 1 4 in
     let%map data = List.gen_with_length len (Int.gen_incl 0 255) in
     match kind with
     | 0 -> End
     | 1 | 2 | 3 -> Wr (address, id, data)
     | _ -> Rd (address, id, len))
;;

let%test_unit "random transactions, either master, 1 to 4 clocks a tick, 2 or 3 address bytes" =
  let gen =
    let open Quickcheck.Generator.Let_syntax in
    let%bind addr_bytes = Int.gen_incl 2 3 in
    let%bind clkdiv = Int.gen_incl 1 4 in
    let%bind tlsr = Bool.quickcheck_generator in
    let%bind k = Int.gen_incl 0 12 in
    let%bind bytes = List.gen_with_length k (Int.gen_incl 0 255) in
    let%map cmds = gen_cmds ~addr_bytes in
    addr_bytes, clkdiv, tlsr, bytes, cmds
  in
  Quickcheck.test
    gen
    ~trials:20
    ~sexp_of:[%sexp_of: int * int * bool * int list * cmd list]
    ~f:(fun (addr_bytes, clkdiv, tlsr, bytes, cmds) ->
      if tlsr
      then
        [%test_result: result]
          (run_tlsr ~clkdiv ~addr_bytes ~bytes cmds)
          ~expect:(tlsr_expect ~clkdiv ~addr_bytes ~bytes cmds)
      else
        [%test_result: result]
          (run ~clkdiv ~addr_bytes ~bytes cmds)
          ~expect:(expect ~addr_bytes ~clkdiv ~answer:(answer ~clkdiv ()) ~bytes cmds))
;;


let%expect_test "planted bugs" =
  let short = List.take session_bytes 3 in
  let caught ?(master = Firmware.swire_master) ?(slave = Firmware.swire_slave) () =
    let differs a b = not ([%equal: result] a b) in
    differs
      (run ~master ~slave ~addr_bytes:3 ~bytes:session_bytes session)
      (expect ~addr_bytes:3 ~clkdiv:2 ~answer:(answer ~clkdiv:2 ()) ~bytes:session_bytes session)
    || differs
         (run ~master ~slave ~clkdiv:1 ~addr_bytes:2 ~bytes:short session2)
         (expect ~addr_bytes:2 ~clkdiv:1 ~answer:(answer ~clkdiv:1 ()) ~bytes:short session2)
    || differs
         (run ~master ~slave:absent ~addr_bytes:3 ~bytes:[] session)
         { (expect ~answered:false ~addr_bytes:3 ~clkdiv:2 ~answer:0 ~bytes:[] session) with slave_rx = [] }
    || differs
         (run_tlsr ~slave ~clkdiv:1 ~addr_bytes:3 ~bytes:session_bytes session)
         (tlsr_expect ~clkdiv:1 ~addr_bytes:3 ~bytes:session_bytes session)
    || not
         ([%equal: int list]
            (run_tlsr ~slave ~stop:4 ~clkdiv:1 ~addr_bytes:3 ~bytes:[] [ End; Wr (0xB2, 0, [ 0x32 ]) ]).slave_rx
            [ 0x200; 0x15A; 0; 0; 0xB2; 0; 0x32; 0x1FF ])
  in
  let fw good ~pattern ~with_ =
    let s = String.substr_replace_first good ~pattern ~with_ in
    assert (not (String.equal s good));
    s
  in
  let m = fw Firmware.swire_master
  and s = fw Firmware.swire_slave in
  printf "the programs as they are: %s\n" (if caught () then "WRONG" else "right");
  List.iter
    [ ( "the master's trigger 2 units low"
      , caught
          ~master:
            (m
               ~pattern:"rbyte:  set pins, 0 [3]"
               ~with_:"rbyte:  set pins, 0 [7]")
          () )
    ; ( "the master's 1s 3 units low"
      , caught
          ~master:
            (m
               ~pattern:"out pins, 1 [11]"
               ~with_:"out pins, 1 [7] ")
          () )
    ; "a frame of nine cells, no end", caught ~master:(m ~pattern:"set y, 9" ~with_:"set y, 8") ()
    ; ( "every frame sent complemented"
      , caught
          ~master:
            (m
               ~pattern:"mov y, osr              ; the cmd bit and the byte, on top\n        not y"
               ~with_:"mov y, osr\n        nop")
          () )
    ; "a read sent as a frame", caught ~master:(m ~pattern:"jmp !x frame" ~with_:"jmp frame   ") ()
    ; ( "the master reading 1 unit in"
      , caught
          ~master:
            (m
               ~pattern:"nop [6]                 ; s+1..s+7\n        in pins, 1"
               ~with_:"nop [1]\n        in pins, 1")
          () )
    ; ( "a byte read given complemented"
      , caught
          ~master:
            (m
               ~pattern:"not y\n        mov isr, null\n        in y, 8"
               ~with_:"nop\n        mov isr, null\n        in y, 8")
          () )
    ; ( "0 for no answer, not 0xFFFF"
      , caught
          ~master:
            (m
               ~pattern:"none:   mov y, null             ; the timeout vector: no byte, or part of one\n        not y"
               ~with_:"none:   mov y, null\n        nop")
          () )
    ; ( "the slave reading the cmd bit 1 unit in"
      , caught
          ~slave:
            (s
               ~pattern:"mov isr, null [6]"
               ~with_:"mov isr, null [1]")
          () )
    ; ( "the slave reading a bit 1 unit in"
      , caught
          ~slave:
            (s
               ~pattern:"nop [6]                 ; s+1..s+7\n        in pins, 1"
               ~with_:"nop [1]\n        in pins, 1")
          () )
    ; ( "the slave answering 4 units late"
      , caught
          ~slave:
            (s
               ~pattern:"set x, 7                ; s+19"
               ~with_:"set x, 7 [15]")
          () )
    ; ( "the slave's bytes sent complemented"
      , caught
          ~slave:
            (s
               ~pattern:"not x                   ; s+17"
               ~with_:"nop")
          () )
    ; ( "the slave's 1s 3 units low"
      , caught
          ~slave:
            (s
               ~pattern:"out pins, 1 [11]"
               ~with_:"out pins, 1 [7] ")
          () )
    ; ( "the slave's byte with no end"
      , caught
          ~slave:
            (s
               ~pattern:"set pins, 0 [3]         ; the end"
               ~with_:"nop                     ; the end")
          () )
    ; ( "an answer with no byte from the host"
      , caught
          ~slave:
            (s
               ~pattern:"jmp !osre send"
               ~with_:"jmp send      ")
          () )
    ; "START not known", caught ~slave:(s ~pattern:"set x, 10" ~with_:"set x, 11") ()
    ; ( "RW_ID's read bit taken from bit 8"
      , caught
          ~slave:
            (s
               ~pattern:"out null, 8"
               ~with_:"out null, 7")
          () )
    ; ( "triggers looked for after a write"
      , caught
          ~slave:
            (s
               ~pattern:"jmp !y norm"
               ~with_:"jmp frame  ")
          () )
    ; ( "one address byte too few"
      , caught
          ~slave:
            (s
               ~pattern:"head:   jmp x-- put"
               ~with_:"head:   jmp put    ")
          () )
    ; ( "a frame dropped and the host not told"
      , caught
          ~slave:
            (s
               ~pattern:"push                    ; 0x200, for the host"
               ~with_:"nop")
          () )
    ]
    ~f:(fun (name, c) -> printf "%-44s %s\n" name (if c then "caught" else "MISSED"));
  [%expect {|
    the programs as they are: right
    the master's trigger 2 units low             caught
    the master's 1s 3 units low                  caught
    a frame of nine cells, no end                caught
    every frame sent complemented                caught
    a read sent as a frame                       caught
    the master reading 1 unit in                 caught
    a byte read given complemented               caught
    0 for no answer, not 0xFFFF                  caught
    the slave reading the cmd bit 1 unit in      caught
    the slave reading a bit 1 unit in            caught
    the slave answering 4 units late             caught
    the slave's bytes sent complemented          caught
    the slave's 1s 3 units low                   caught
    the slave's byte with no end                 caught
    an answer with no byte from the host         caught
    START not known                              caught
    RW_ID's read bit taken from bit 8            caught
    triggers looked for after a write            caught
    one address byte too few                     caught
    a frame dropped and the host not told        caught
    |}]
;;
