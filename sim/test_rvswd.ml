(* RVSWD, the two-wire debug interface of WCH's CH32V microcontrollers,
   with the chip at both ends: the probe ([Firmware.rvswd_probe], thread 0,
   and its reader [Firmware.rvswd_probe_rx], thread 1) and a debug module
   ([Firmware.rvswd_dm], thread 2, and [Firmware.rvswd_dm_reply], thread
   3), the two ends' pins joined as on a board (SWDIO open-drain, a wired
   AND). They are checked against a reader of the two wires written here
   from the framing of ch32fun's bit-banged probe (MCFWriteReg32 and
   MCFReadReg32 in its RVSWD mode): a START is SWDIO falling while SWCLK
   is high and a STOP it rising while SWCLK is high; otherwise SWDIO
   changes only while SWCLK is low, and never in the same instant; a bit
   is the level as SWCLK rises. A frame is 52 bits and one more clock with
   SWDIO low: the address (7 bits), the op (1 for a write), their even
   parity, three bits nobody drives (1, from the pull-up), two 0s, 32 bits
   of data and their even parity, four more bits nobody drives, and a 0.
   The reader also checks the probe's own times exactly: SWCLK 8 ticks low
   and 8 high, its SWDIO changing 1 tick after SWCLK falls, or (START and
   STOP) 4 ticks before it falls and 4 after it rises. The cocotb test runs
   the same firmware on the RTL, read by perigoso's RVSWD decoder for
   sigrok, which this project did not write. *)

open! Core
module Isa = Pe_model.Isa
module Asm = Pe_model.Asm
module Firmware = Pe_model.Firmware

type frame =
  | Frame of
      { address : int
      ; write : bool
      ; data : int
      ; header_ok : bool (* bits 0-8 even *)
      ; data_ok : bool (* bits 14-46 even *)
      }
  | Bad of string
[@@deriving sexp_of, equal, compare]

let even bits ~pos ~len = Array.count (Array.sub bits ~pos ~len) ~f:Fn.id % 2 = 0

(* A frame from the levels at its rising edges of SWCLK: 52 bits and the
   clock before STOP. *)
let frame bits =
  let n = Array.length bits in
  let field pos len = Array.fold (Array.sub bits ~pos ~len) ~init:0 ~f:(fun a b -> (a lsl 1) lor Bool.to_int b) in
  let fixed = [ 9, true; 10, true; 11, true; 12, false; 13, false; 47, true; 48, true; 49, true; 50, true; 51, false; 52, false ] in
  if n <> 53
  then Bad (sprintf "a frame of %d clocks" n)
  else (
    match List.find fixed ~f:(fun (k, v) -> Bool.( <> ) bits.(k) v) with
    | Some (k, v) -> Bad (sprintf "bit %d is %d" k (Bool.to_int (not v)))
    | None ->
      Frame
        { address = field 0 7
        ; write = bits.(7)
        ; data = field 14 32
        ; header_ok = even bits ~pos:0 ~len:9
        ; data_ok = even bits ~pos:14 ~len:33
        })
;;

(* The frames on the wires, with the cycle of each START, given SWCLK and
   SWDIO a level a cycle. *)
let read_line ~clk ~dio =
  let n = Array.length clk in
  let out = ref [] in
  let cur = ref None in
  let add start p = out := (start, p) :: !out in
  for i = 1 to n - 1 do
    let c_ch = Bool.( <> ) clk.(i - 1) clk.(i)
    and d_ch = Bool.( <> ) dio.(i - 1) dio.(i) in
    if c_ch && d_ch
    then add i (Bad "SWDIO changed with SWCLK")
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
        add s (frame (Queue.to_array bits));
        cur := None
      | None, true -> add i (Bad "STOP with no START"))
  done;
  Option.iter !cur ~f:(fun (s, _) -> add s (Bad "no STOP"));
  List.rev !out
;;

type lines =
  { clk : bool array
  ; dio : bool array
  ; probe_dio : bool array (* what the probe drives on SWDIO *)
  }

(* The probe's times, exactly: SWCLK 8 ticks low, and 8 high unless a STOP
   and a START come in between; its SWDIO changing 1 tick after SWCLK
   falls, 4 ticks after it rises (STOP) or 4 ticks before it falls
   (START). *)
let check_times ~clkdiv l =
  let t = clkdiv in
  let n = Array.length l.clk in
  let changed a i = i >= 1 && i < n && Bool.( <> ) a.(i - 1) a.(i) in
  let edges = List.filter (List.range 1 n) ~f:(changed l.clk) in
  let errors = ref [] in
  let bad fmt = ksprintf (fun s -> errors := s :: !errors) fmt in
  let stop_at i = changed l.probe_dio i && l.probe_dio.(i) in
  let start_at i = changed l.probe_dio i && not l.probe_dio.(i) in
  List.iter2_exn (List.drop_last_exn edges) (List.tl_exn edges) ~f:(fun a b ->
    if not l.clk.(a)
    then (if b - a <> 8 * t then bad "SWCLK low for %d cycles" (b - a))
    else if b - a <> 8 * t && not (stop_at (a + (4 * t)) && start_at (b - (4 * t)))
    then bad "SWCLK high for %d cycles" (b - a));
  let last = ref None in
  let next_fall i = List.find edges ~f:(fun e -> e > i && not l.clk.(e)) in
  for i = 1 to n - 1 do
    if changed l.clk i then last := Some (i, l.clk.(i));
    if changed l.probe_dio i
    then (
      match !last with
      | Some (e, false) when i - e = t -> ()
      | Some (e, true) when l.probe_dio.(i) && i - e = 4 * t -> ()
      | (None | Some (_, true)) when (not l.probe_dio.(i)) && [%equal: int option] (next_fall i) (Some (i + (4 * t))) -> ()
      | _ -> bad "the probe's SWDIO changed at cycle %d" i)
  done;
  List.rev !errors
;;

type result =
  { frames : frame list
  ; times : string list
  ; probe_rx : int list
  ; dm_rx : int list
  }
[@@deriving sexp_of, equal, compare]

(* What the debug module's host has loaded for a read: the value to give,
   nothing, or a reply for another address. *)
type reply =
  | Answer of int
  | No_reply
  | Reply_for of int * int
[@@deriving sexp_of]

type op =
  | Write of int * int
  | Read of int * reply
[@@deriving sexp_of]

(* A thread that does nothing: a debug module that is not there. *)
let absent = "w: wait 0 pin 7\n jmp w"

(* The four threads, [clkdiv] clocks a tick, the probe given [ops]. The
   debug module's host loads the reply for the k-th read once the probe's
   host has the answers to the reads before it. [faults] hold SWDIO at a
   level from one cycle to before another, as something else on the wire
   would. Returns the lines and what threads 1 and 2 gave their hosts. *)
let run_lines
  ?(probe = Firmware.rvswd_probe)
  ?(probe_rx = Firmware.rvswd_probe_rx)
  ?(dm = Firmware.rvswd_dm)
  ?(dm_reply = Firmware.rvswd_dm_reply)
  ?(clkdiv = 2)
  ?(faults = [])
  ops
  =
  let pin_modes =
    Array.init Isa.num_pins ~f:(function
      | 0 -> Isa.Pin_mode.Push_pull
      | 1 | 3 -> Open_drain
      | _ -> Input)
  in
  let m =
    Isa.create_separate
      ~programs:(Array.map [| probe; probe_rx; dm; dm_reply |] ~f:Asm.assemble)
      ~pin_modes
      ~threads:
        [ Firmware.rvswd_probe_config ~clkdiv
        ; Firmware.rvswd_probe_rx_config ~clkdiv
        ; Firmware.rvswd_dm_config ~clkdiv
        ; Firmware.rvswd_dm_reply_config ~clkdiv
        ]
  in
  let tx0 =
    Queue.of_list
      (List.concat_map ops ~f:(function
        | Write (a, v) -> Firmware.rvswd_write_words a v
        | Read (a, _) -> Firmware.rvswd_read_words a))
  in
  let replies =
    Queue.of_list
      (List.filter_mapi
         (List.filter_map ops ~f:(function
           | Read (_, r) -> Some r
           | Write _ -> None))
         ~f:(fun k -> function
           | Answer v ->
             (* the address is the read's own: found below *)
             Some (k, `Own v)
           | No_reply -> None
           | Reply_for (a, v) -> Some (k, `Other (a, v))))
  in
  let read_addresses =
    Array.of_list
      (List.filter_map ops ~f:(function
        | Read (a, _) -> Some a
        | Write _ -> None))
  in
  let pending = Queue.create () in
  let n = ((List.length ops * 900) + 300) * clkdiv in
  let clk = Array.create ~len:n true
  and dio = Array.create ~len:n true
  and probe_dio = Array.create ~len:n true in
  let rx1 = Queue.create ()
  and rx2 = Queue.create () in
  let forced c = List.find_map faults ~f:(fun (a, b, level) -> Option.some_if (c >= a && c < b) level) in
  for c = 0 to n - 1 do
    (match Queue.peek tx0 with
     | Some v -> if Isa.push_tx m ~thread:0 v then ignore (Queue.dequeue tx0 : int option)
     | None -> ());
    (if Queue.is_empty pending
     then
       match Queue.peek replies with
       | Some (k, r) when Queue.length rx1 >= 3 * k ->
         ignore (Queue.dequeue replies : _ option);
         let a, v =
           match r with
           | `Own v -> read_addresses.(k), v
           | `Other (a, v) -> a, v
         in
         List.iter (Firmware.rvswd_reply_words a v) ~f:(Queue.enqueue pending)
       | _ -> ());
    (match Queue.peek pending with
     | Some v -> if Isa.push_tx m ~thread:3 v then ignore (Queue.dequeue pending : int option)
     | None -> ());
    let out = Isa.pin_out m in
    let bit k = (out lsr k) land 1 = 1 in
    let c_clk = bit 0
    and c_dio = Option.value (forced c) ~default:(bit 1 && bit 3) in
    clk.(c) <- c_clk;
    dio.(c) <- c_dio;
    probe_dio.(c) <- bit 1;
    let b k v = Bool.to_int v lsl k in
    Isa.step m ~inputs:(0xF0 lor b 0 c_clk lor b 1 c_dio lor b 2 c_clk lor b 3 c_dio);
    Option.iter (Isa.pop_rx m ~thread:1) ~f:(Queue.enqueue rx1);
    Option.iter (Isa.pop_rx m ~thread:2) ~f:(Queue.enqueue rx2)
  done;
  { clk; dio; probe_dio }, Queue.to_list rx1, Queue.to_list rx2
;;

let run ?probe ?probe_rx ?dm ?dm_reply ?(clkdiv = 2) ?faults ops =
  let l, probe_rx, dm_rx = run_lines ?probe ?probe_rx ?dm ?dm_reply ~clkdiv ?faults ops in
  { frames = List.map (read_line ~clk:l.clk ~dio:l.dio) ~f:snd
  ; times = check_times ~clkdiv l
  ; probe_rx
  ; dm_rx
  }
;;

(* What each op should give: its frame, the probe's words for a read, and
   the debug module's words. *)
let expected_frame = function
  | Write (address, data) -> Frame { address; write = true; data; header_ok = true; data_ok = true }
  | Read (address, Answer data) -> Frame { address; write = false; data; header_ok = true; data_ok = true }
  | Read (address, (No_reply | Reply_for _)) ->
    Frame { address; write = false; data = 0xFFFF_FFFF; header_ok = true; data_ok = false }
;;

let expected_probe_rx = function
  | Write _ -> []
  | Read (_, Answer v) -> [ v lsr 16; v land 0xFFFF; 0 ]
  | Read (_, (No_reply | Reply_for _)) -> [ 0xFFFF; 0xFFFF; 1 ]
;;

let expected_dm_rx = function
  | Write (a, v) -> [ Firmware.rvswd_header a ~write:true; v lsr 16; v land 0xFFFF ]
  | Read (a, _) -> [ Firmware.rvswd_header a ~write:false ]
;;

let expect_ok ops =
  { frames = List.map ops ~f:expected_frame
  ; times = []
  ; probe_rx = List.concat_map ops ~f:expected_probe_rx
  ; dm_rx = List.concat_map ops ~f:expected_dm_rx
  }
;;

(* Registers of a RISC-V debug module as minichlink uses them: DMCONTROL
   (0x10) written with haltreq and dmactive; DMSTATUS (0x11) read; an
   abstract command (COMMAND, 0x17) copying x8 to DATA0; ABSTRACTCS (0x16)
   read; 0x7F, where WCH keeps a chip's own register; HARTINFO (0x12) read
   with nothing loaded for it; DATA0 (0x04) read with the reply loaded for
   DATA1 (0x05), which is dropped, read again and answered, and written. *)
let ops =
  [ Write (0x10, 0x8000_0001)
  ; Read (0x11, Answer 0x004C_0382)
  ; Write (0x17, 0x0022_1008)
  ; Read (0x16, Answer 0x0800_0302)
  ; Read (0x7F, Answer 0x0030_0500)
  ; Read (0x12, No_reply)
  ; Read (0x04, Reply_for (0x05, 0x0000_0001))
  ; Read (0x04, Answer 0x0000_F00D)
  ; Write (0x04, 0x0000_CAFE)
  ]
;;

let session ?probe ?probe_rx ?dm ?dm_reply ?clkdiv ?faults () = run ?probe ?probe_rx ?dm ?dm_reply ?clkdiv ?faults ops

(* Where the faults go, found on a clean run at [clkdiv]: the falling and
   rising edges of SWCLK after each frame's START. *)
let edges ~clkdiv =
  let l, _, _ = run_lines ~clkdiv ops in
  let starts = List.map (read_line ~clk:l.clk ~dio:l.dio) ~f:fst in
  let n = Array.length l.clk in
  let after s level = List.filter (List.range (s + 1) n) ~f:(fun i -> Bool.( <> ) l.clk.(i - 1) l.clk.(i) && Bool.equal l.clk.(i) level) in
  List.map starts ~f:(fun s -> Array.of_list (after s false), Array.of_list (after s true))
;;

(* Four faults on SWDIO, at [clkdiv]: (a) bit 21 of the COMMAND write (a
   1) held low through its clock: its data parity is wrong and the debug
   module drops it; (b) bit 27 of the ABSTRACTCS answer (a 1) held low:
   the probe reads 0x00000302 and finds the parity wrong; (c) the parity
   bit of the read of 0x7F (a 1) held low: the debug module leaves the
   frame alone and does not answer, and the reply loaded for it is
   dropped at the next read, which has none of its own; (d) SWDIO held
   high from bit 51 of the DATA0 write through its STOP: no STOP, and the
   debug module drops it. Each holds the line from a little after one fall
   of SWCLK to a little after the next, so it changes only while SWCLK is
   low; (d) ends while SWCLK is high, with the line high either way. *)
let faulted ?probe ?probe_rx ?dm ?dm_reply ~clkdiv () =
  let e = Array.of_list (edges ~clkdiv) in
  let hold frame bit level =
    let falls, _ = e.(frame) in
    falls.(bit) + (2 * clkdiv), falls.(bit + 1) + (2 * clkdiv), level
  in
  let stop_hold =
    let falls, rises = e.(8) in
    falls.(51), rises.(52) + (5 * clkdiv), true
  in
  let faults = [ hold 2 (14 + 31 - 21) false; hold 3 (14 + 31 - 27) false; hold 4 8 false; stop_hold ] in
  session ?probe ?probe_rx ?dm ?dm_reply ~clkdiv ~faults ()
;;

let faulted_ok =
  let ok = expect_ok ops in
  let nth = List.nth_exn ok.frames in
  let with_data k data =
    match nth k with
    | Frame f -> Frame { f with data; data_ok = false }
    | Bad _ -> assert false
  in
  { frames =
      [ nth 0
      ; nth 1
      ; with_data 2 0x0002_1008
      ; with_data 3 0x0000_0302
      ; Frame { address = 0x7F; write = false; data = 0xFFFF_FFFF; header_ok = false; data_ok = false }
      ; nth 5
      ; nth 6
      ; nth 7
      ; Bad "no STOP"
      ]
  ; times = []
  ; probe_rx =
      [ 0x004C; 0x0382; 0; 0x0000; 0x0302; 1; 0xFFFF; 0xFFFF; 1; 0xFFFF; 0xFFFF; 1; 0xFFFF; 0xFFFF; 1; 0x0000; 0xF00D; 0 ]
  ; dm_rx = List.concat_map [ 0; 1; 3; 5; 6; 7 ] ~f:(fun k -> expected_dm_rx (List.nth_exn ops k))
  }
;;

let unanswered = function
  | Read (a, _) -> Read (a, No_reply)
  | w -> w
;;

let absent_ok ops = { (expect_ok (List.map ops ~f:unanswered)) with dm_rx = [] }

let%test_unit "programs: 61, 31, 61 and 50 words" =
  [%test_result: int list]
    (List.map
       [ Firmware.rvswd_probe; Firmware.rvswd_probe_rx; Firmware.rvswd_dm; Firmware.rvswd_dm_reply ]
       ~f:(fun p -> Array.length (Asm.assemble p)))
    ~expect:[ 61; 31; 61; 50 ]
;;

let show r =
  List.iter r.frames ~f:(function
    | Frame { address; write; data; header_ok; data_ok } ->
      let p ok = if ok then "ok" else "BAD" in
      printf
        "%s 0x%02X %08X  header parity %s, data parity %s\n"
        (if write then "write" else "read ")
        address
        data
        (p header_ok)
        (p data_ok)
    | p -> print_s [%sexp (p : frame)]);
  List.iter r.times ~f:print_endline;
  let words l = String.concat ~sep:" " (List.map l ~f:(sprintf "%04X")) in
  printf "probe: %s\ndebug module: %s\n" (words r.probe_rx) (words r.dm_rx)
;;

let%expect_test "three writes and six reads, at 1 to 6 and 10 clocks a tick" =
  List.iter [ 1; 2; 3; 4; 5; 6; 10 ] ~f:(fun clkdiv ->
    [%test_result: result] (session ~clkdiv ()) ~expect:(expect_ok ops));
  show (session ());
  [%expect {|
    write 0x10 80000001  header parity ok, data parity ok
    read  0x11 004C0382  header parity ok, data parity ok
    write 0x17 00221008  header parity ok, data parity ok
    read  0x16 08000302  header parity ok, data parity ok
    read  0x7F 00300500  header parity ok, data parity ok
    read  0x12 FFFFFFFF  header parity ok, data parity BAD
    read  0x04 FFFFFFFF  header parity ok, data parity BAD
    read  0x04 0000F00D  header parity ok, data parity ok
    write 0x04 0000CAFE  header parity ok, data parity ok
    probe: 004C 0382 0000 0800 0302 0000 0030 0500 0000 FFFF FFFF 0001 FFFF FFFF 0001 0000 F00D 0000
    debug module: 0042 8000 0001 0044 005F 0022 1008 0059 01FD 0048 0011 0011 0012 0000 CAFE
    |}]
;;

let%expect_test "faults on SWDIO, at 2 and 5 clocks a tick" =
  List.iter [ 2; 5 ] ~f:(fun clkdiv -> [%test_result: result] (faulted ~clkdiv ()) ~expect:faulted_ok);
  show (faulted ~clkdiv:2 ());
  [%expect {|
    write 0x10 80000001  header parity ok, data parity ok
    read  0x11 004C0382  header parity ok, data parity ok
    write 0x17 00021008  header parity ok, data parity BAD
    read  0x16 00000302  header parity ok, data parity BAD
    read  0x7F FFFFFFFF  header parity BAD, data parity BAD
    read  0x12 FFFFFFFF  header parity ok, data parity BAD
    read  0x04 FFFFFFFF  header parity ok, data parity BAD
    read  0x04 0000F00D  header parity ok, data parity ok
    (Bad "no STOP")
    probe: 004C 0382 0000 0000 0302 0001 FFFF FFFF 0001 FFFF FFFF 0001 FFFF FFFF 0001 0000 F00D 0000
    debug module: 0042 8000 0001 0044 0059 0048 0011 0011
    |}]
;;

let%test_unit "no debug module: no answer, nothing taken" =
  List.iter [ 2; 5 ] ~f:(fun clkdiv ->
    [%test_result: result] (session ~dm:absent ~dm_reply:absent ~clkdiv ()) ~expect:(absent_ok ops))
;;

let%test_unit "random reads and writes" =
  let gen_op =
    let open Quickcheck.Generator.Let_syntax in
    let value = Int.gen_incl 0 0xFFFF_FFFF in
    let address = Int.gen_incl 0 127 in
    match%bind Int.gen_incl 0 5 with
    | 0 | 1 ->
      let%map a = address
      and v = value in
      Write (a, v)
    | 2 ->
      let%map a = address in
      Read (a, No_reply)
    | 3 ->
      let%map a = address
      and b = address
      and v = value in
      Read (a, if a = b then No_reply else Reply_for (b, v))
    | _ ->
      let%map a = address
      and v = value in
      Read (a, Answer v)
  in
  Quickcheck.test
    (Quickcheck.Generator.both (Int.gen_incl 1 6) (List.gen_with_length 6 gen_op))
    ~trials:20
    ~sexp_of:[%sexp_of: int * op list]
    ~f:(fun (clkdiv, ops) -> [%test_result: result] (run ~clkdiv ops) ~expect:(expect_ok ops))
;;

let%expect_test "planted bugs" =
  let caught ?probe ?probe_rx ?dm ?dm_reply () =
    (not ([%equal: result] (session ?probe ?probe_rx ?dm ?dm_reply ()) (expect_ok ops)))
    || (not ([%equal: result] (faulted ?probe ?probe_rx ?dm ?dm_reply ~clkdiv:2 ()) faulted_ok))
    || not ([%equal: result] (session ?probe ?probe_rx ~dm:absent ~dm_reply:absent ()) (absent_ok ops))
  in
  let fw good ~pattern ~with_ =
    let s = String.substr_replace_first good ~pattern ~with_ in
    assert (not (String.equal s good));
    s
  in
  let p = fw Firmware.rvswd_probe
  and r = fw Firmware.rvswd_probe_rx
  and d = fw Firmware.rvswd_dm
  and a = fw Firmware.rvswd_dm_reply in
  printf "the programs as they are: %s\n" (if caught () then "WRONG" else "right");
  List.iter
    [ "header parity always 0", caught ~probe:(p ~pattern:"mov x, crc      side 0        ; bit 8" ~with_:"mov x, null     side 0        ; bit 8") ()
    ; "data parity not started again", caught ~probe:(p ~pattern:"mov crc, null   side 1 [7]" ~with_:"nop             side 1 [7]") ()
    ; "SWDIO changed as SWCLK falls", caught ~probe:(p ~pattern:"hdr:    nop             side 0        ; 0: SWCLK falls\n        out pins, 1     side 0 [6]" ~with_:"hdr:    out pins, 1     side 0        ; 0: SWCLK falls\n        nop             side 0 [6]") ()
    ; "no STOP", caught ~probe:(p ~pattern:"set pins, 1     side 1 [3]    ; 12..15: STOP" ~with_:"nop             side 1 [3]    ; 12..15: STOP") ()
    ; "bits 12 and 13 sent as 1", caught ~probe:(p ~pattern:"set pins, 0     side 0 [6]    ; 1..7: 0, for bits 12" ~with_:"set pins, 1     side 0 [6]    ; 1..7: 0, for bits 12") ()
    ; "a read one clock short", caught ~probe:(p ~pattern:"set x, 31" ~with_:"set x, 30") ()
    ; "a write's bits 15-0 not sent", caught ~probe:(p ~pattern:"mov osr, isr    side 1 [7]" ~with_:"nop             side 1 [7]") ()
    ; "a read taken for a write", caught ~probe:(p ~pattern:"jmp !y read     side 1" ~with_:"nop             side 1") ()
    ; "reader: parity not checked", caught ~probe_rx:(r ~pattern:"mov y, crc" ~with_:"mov y, null") ()
    ; "reader: writes read too", caught ~probe_rx:(r ~pattern:"wait 0 pin 1 timeout" ~with_:"nop") ()
    ; "reader: one clock short before the data", caught ~probe_rx:(r ~pattern:"set y, 5" ~with_:"set y, 4") ()
    ; "module: header parity not checked", caught ~dm:(d ~pattern:"jmp !y good" ~with_:"jmp good") ()
    ; "module: write parity not checked", caught ~dm:(d ~pattern:"wait 1 pin 3 timeout    ; 1, or" ~with_:"nop                     ; 1, or") ()
    ; "module: clock before STOP not checked", caught ~dm:(d ~pattern:"wait 0 pin 3 timeout    ; ...with SWDIO low" ~with_:"nop                     ; ...with SWDIO low") ()
    ; "module: the parity bit taken for the op", caught ~dm:(d ~pattern:"set y, 2" ~with_:"set y, 1") ()
    ; "module: bits 31-16 one clock late", caught ~dm:(d ~pattern:"set y, 4\ngap" ~with_:"set y, 5\ngap") ()
    ; "answers: address not compared", caught ~dm_reply:(a ~pattern:"jmp x!=y wrong" ~with_:"nop") ()
    ; "answers: parity of nothing", caught ~dm_reply:(a ~pattern:"in x, 1" ~with_:"in null, 1") ()
    ; "answers: SWDIO not let go", caught ~dm_reply:(a ~pattern:"set pins, 1             ; bit 47" ~with_:"nop                     ; bit 47") ()
    ; "answers: a dropped reply's value kept", caught ~dm_reply:(a ~pattern:"dropped,\n        out null, 16            ; with its value\n        out null, 16\n" ~with_:"dropped,\n") ()
    ; "answers: the op counted in the parity", caught ~dm_reply:(a ~pattern:"wait 1 pin 2            ; bit 7, the op, left out:" ~with_:"wait 1 pin 2            ; bit 7, the op, left out:\n        in pins, 1") ()
    ; "answers: header parity not checked", caught ~dm_reply:(a ~pattern:"jmp !y good" ~with_:"jmp good") ()
    ]
    ~f:(fun (name, c) -> printf "%-42s %s\n" name (if c then "caught" else "MISSED"));
  [%expect {|
    the programs as they are: right
    header parity always 0                     caught
    data parity not started again              caught
    SWDIO changed as SWCLK falls               caught
    no STOP                                    caught
    bits 12 and 13 sent as 1                   caught
    a read one clock short                     caught
    a write's bits 15-0 not sent               caught
    a read taken for a write                   caught
    reader: parity not checked                 caught
    reader: writes read too                    caught
    reader: one clock short before the data    caught
    module: header parity not checked          caught
    module: write parity not checked           caught
    module: clock before STOP not checked      caught
    module: the parity bit taken for the op    caught
    module: bits 31-16 one clock late          caught
    answers: address not compared              caught
    answers: parity of nothing                 caught
    answers: SWDIO not let go                  caught
    answers: a dropped reply's value kept      caught
    answers: the op counted in the parity      caught
    answers: header parity not checked         caught
    |}]
;;
