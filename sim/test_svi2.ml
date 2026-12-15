(* SVI2, the serial VID interface 2.0, with the chip at both ends: the
   processor's clock and commands ([Firmware.svi2_cpu], thread 0) and its
   telemetry reader ([Firmware.svi2_cpu_svt], thread 1), and the voltage
   regulator's command receiver ([Firmware.svi2_vr], thread 2) and its
   telemetry sender ([Firmware.svi2_vr_svt], thread 3), the two ends' pins
   joined as on a board (SVD open-drain, a wired AND). They are checked
   against a reader of the three wires written here from the SVI2 rules
   as the regulator data sheets give them: on SVD and on SVT alike, a
   START is the data line falling while SVC is high and a STOP it rising
   while SVC is high; otherwise data changes only while SVC is low, and
   never in the same instant as SVC; a bit is the level as SVC rises. A
   command is 27 bits (three bytes, each followed by its ACK bit, 0 when
   the regulator holds SVD) and one more clock with SVD low; a report is
   20 bits, or 2 (10, VOTF complete), and one more clock with SVT low.
   The reader also checks the processor's own times exactly: SVC 16 ticks
   a period, 8 low and 8 high, and its SVD changing 2 ticks after SVC
   falls or (START and STOP) 4 ticks after it rises. The cocotb test runs
   the same firmware on the RTL, read by himko9's SVI2 decoder for sigrok,
   which this project did not write. *)

open! Core
module Isa = Pe_model.Isa
module Asm = Pe_model.Asm
module Firmware = Pe_model.Firmware

type packet =
  | Command of
      { bytes : int * int * int
      ; acks : bool * bool * bool (* true: SVD held low, the byte taken *)
      }
  | Votf
  | Report of int
  | Bad of string
[@@deriving sexp_of, equal, compare]

(* What a line carries between a START and a STOP: the bits read as SVC
   rose, the last of them the extra clock, which must be 0. *)
let svd_packet bits =
  let n = Array.length bits in
  if n <> 28
  then Bad (sprintf "a command of %d clocks" n)
  else if bits.(27)
  then Bad "SVD high in the clock before STOP"
  else (
    let byte k = Array.fold (Array.sub bits ~pos:(9 * k) ~len:8) ~init:0 ~f:(fun a b -> (a lsl 1) lor Bool.to_int b) in
    Command { bytes = byte 0, byte 1, byte 2; acks = not bits.(8), not bits.(17), not bits.(26) })
;;

let svt_packet bits =
  let n = Array.length bits in
  let value = Array.fold bits ~init:0 ~f:(fun a b -> (a lsl 1) lor Bool.to_int b) in
  if n >= 1 && bits.(n - 1)
  then Bad "SVT high in the clock before STOP"
  else if n >= 2 && bits.(0) && not bits.(1)
  then if n = 3 then Votf else Bad (sprintf "VOTF complete of %d clocks" n)
  else if n = 21
  then Report (value lsr 1)
  else Bad (sprintf "a report of %d clocks" n)
;;

(* The packets on one data line, with the cycle of each START, given SVC
   and the line a level a cycle. *)
let read_line ~svc ~data ~finish =
  let n = Array.length svc in
  let out = ref [] in
  let cur = ref None in
  let add start p = out := (start, p) :: !out in
  for i = 1 to n - 1 do
    let c_ch = Bool.( <> ) svc.(i - 1) svc.(i)
    and d_ch = Bool.( <> ) data.(i - 1) data.(i) in
    if c_ch && d_ch
    then add i (Bad "data changed with SVC")
    else if c_ch && svc.(i)
    then Option.iter !cur ~f:(fun (_, bits) -> Queue.enqueue bits data.(i))
    else if d_ch && svc.(i)
    then (
      match !cur, data.(i) with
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

type lines =
  { svc : bool array
  ; svd : bool array
  ; svt : bool array
  ; cpu_svd : bool array (* what the processor drives on SVD *)
  }

(* The processor's times, exactly: SVC 8 ticks low and 8 high from its
   first fall, its SVD changing 2 ticks after a fall or 4 after a rise. *)
let check_times ~clkdiv l =
  let n = Array.length l.svc in
  let edges = List.filter (List.range 1 n) ~f:(fun i -> Bool.( <> ) l.svc.(i - 1) l.svc.(i)) in
  let errors = ref [] in
  let bad fmt = ksprintf (fun s -> errors := s :: !errors) fmt in
  List.iter2_exn (List.drop_last_exn edges) (List.tl_exn edges) ~f:(fun a b ->
    if b - a <> 8 * clkdiv then bad "SVC %s for %d cycles" (if l.svc.(a) then "high" else "low") (b - a));
  let since = ref None in
  for i = 1 to n - 1 do
    if Bool.( <> ) l.svc.(i - 1) l.svc.(i) then since := Some (i, l.svc.(i));
    if Bool.( <> ) l.cpu_svd.(i - 1) l.cpu_svd.(i)
    then (
      match !since with
      | Some (e, false) when i - e = 2 * clkdiv -> ()
      | Some (e, true) when i - e = 4 * clkdiv -> ()
      | _ -> bad "the processor's SVD changed at cycle %d" i)
  done;
  List.rev !errors
;;

type result =
  { svd : packet list
  ; svt : packet list
  ; times : string list
  ; cpu_rx : int list
  ; cpu_svt_rx : int list
  ; vr_rx : int list
  }
[@@deriving sexp_of, equal, compare]

(* A thread that does nothing: a regulator that is not there. *)
let absent = "w: wait 0 pin 7\n jmp w"

(* The four threads, [clkdiv] clocks a tick, the processor given
   [commands] (each its two TX words) and the regulator [reports] (each
   its TX words). [faults] hold a wire at a level from one cycle to
   before another, as something else on it would. Returns the lines and
   what each thread gave its host. *)
let run_lines
  ?(cpu = Firmware.svi2_cpu)
  ?(cpu_svt = Firmware.svi2_cpu_svt)
  ?(vr = Firmware.svi2_vr)
  ?(vr_svt = Firmware.svi2_vr_svt)
  ?(clkdiv = 2)
  ?(faults = [])
  ~commands
  ~reports
  ()
  =
  let pin_modes =
    Array.init Isa.num_pins ~f:(function
      | 0 | 5 -> Isa.Pin_mode.Push_pull
      | 1 | 4 -> Open_drain
      | _ -> Input)
  in
  let m =
    Isa.create_separate
      ~programs:(Array.map [| cpu; cpu_svt; vr; vr_svt |] ~f:Asm.assemble)
      ~pin_modes
      ~threads:
        [ Firmware.svi2_cpu_config ~clkdiv
        ; Firmware.svi2_cpu_svt_config ~clkdiv
        ; Firmware.svi2_vr_config ~clkdiv
        ; Firmware.svi2_vr_svt_config ~clkdiv
        ]
  in
  let tx0 = Queue.of_list (List.concat commands)
  and tx3 = Queue.of_list (List.concat reports) in
  let periods = (34 * List.length commands) + (24 * List.length reports) + 12 in
  let n = periods * 16 * clkdiv in
  let svc = Array.create ~len:n true
  and svd = Array.create ~len:n true
  and svt = Array.create ~len:n true
  and cpu_svd = Array.create ~len:n true in
  let rx = Array.init 3 ~f:(fun _ -> Queue.create ()) in
  let forced wire c =
    List.find_map faults ~f:(fun (w, a, b, level) -> Option.some_if (String.equal w wire && c >= a && c < b) level)
  in
  for c = 0 to n - 1 do
    let feed q thread =
      match Queue.peek q with
      | Some v -> if Isa.push_tx m ~thread v then ignore (Queue.dequeue q : int option)
      | None -> ()
    in
    feed tx0 0;
    feed tx3 3;
    let out = Isa.pin_out m in
    let bit k = (out lsr k) land 1 = 1 in
    let wire name level = Option.value (forced name c) ~default:level in
    let c_svc = bit 0
    and c_svd = wire "svd" (bit 1 && bit 4)
    and c_svt = wire "svt" (bit 5) in
    svc.(c) <- c_svc;
    svd.(c) <- c_svd;
    svt.(c) <- c_svt;
    cpu_svd.(c) <- bit 1;
    let b k v = Bool.to_int v lsl k in
    let inputs = 0xC1 lor b 1 c_svd lor b 2 c_svt lor b 3 c_svc lor b 4 c_svd lor b 5 true in
    Isa.step m ~inputs;
    List.iter [ 0, 0; 1, 1; 2, 2 ] ~f:(fun (thread, k) -> Option.iter (Isa.pop_rx m ~thread) ~f:(Queue.enqueue rx.(k)))
  done;
  { svc; svd; svt; cpu_svd }, Array.map rx ~f:Queue.to_list
;;

let run ?cpu ?cpu_svt ?vr ?vr_svt ?(clkdiv = 2) ?faults ~commands ~reports () =
  let l, rx = run_lines ?cpu ?cpu_svt ?vr ?vr_svt ~clkdiv ?faults ~commands ~reports () in
  let packets data finish = List.map (read_line ~svc:l.svc ~data ~finish) ~f:snd in
  { svd = packets l.svd svd_packet
  ; svt = packets l.svt svt_packet
  ; times = check_times ~clkdiv l
  ; cpu_rx = rx.(0)
  ; cpu_svt_rx = rx.(1)
  ; vr_rx = rx.(2)
  }
;;

(* A command as the processor's host gives it, and the bytes SVI2 says it
   makes: 11000, VDD1, VDD2, 0; PSI0_L, VID 7-1; VID 0, PSI1_L, TFN, the
   load-line trim, the offset trim. *)
type command =
  { vdd1 : bool
  ; vdd2 : bool
  ; vid : int
  ; psi0_l : bool
  ; psi1_l : bool
  ; tfn : bool
  ; load_line : int
  ; offset : int
  }

let words c =
  Firmware.svi2_cpu_words
    ~psi0_l:c.psi0_l
    ~psi1_l:c.psi1_l
    ~tfn:c.tfn
    ~load_line:c.load_line
    ~offset:c.offset
    ~vdd1:c.vdd1
    ~vdd2:c.vdd2
    c.vid
;;

let bytes c =
  let b = Bool.to_int in
  ( 0b11000000 lor (b c.vdd1 lsl 2) lor (b c.vdd2 lsl 1)
  , (b c.psi0_l lsl 7) lor (c.vid lsr 1)
  , ((c.vid land 1) lsl 7) lor (b c.psi1_l lsl 6) lor (b c.tfn lsl 5) lor (c.load_line lsl 2) lor c.offset )
;;

let taken c = Command { bytes = bytes c; acks = true, true, true }

let vr_words c =
  let b1, b2, b3 = bytes c in
  [ b1; (b2 lsl 8) lor b3 ]
;;

(* A report: [`Votf] or its 20 bits. *)
let report_words = function
  | `Votf -> [ Firmware.svi2_votf ]
  | `Report r -> Firmware.svi2_report_words r
;;

let report_packet = function
  | `Votf -> Votf
  | `Report r -> Report r
;;

let report_rx = function
  | `Votf -> [ 0x8000 ]
  | `Report r -> [ r lsr 4; r land 0xF ]
;;

let cmd ?(vdd1 = false) ?(vdd2 = false) ?(psi0_l = true) ?(psi1_l = true) ?(tfn = false) ?(load_line = 3) ?(offset = 2) vid =
  { vdd1; vdd2; vid; psi0_l; psi1_l; tfn; load_line; offset }
;;

(* VDD1 to 1.15 V; VDD2 to 1.0 V in power state 0, telemetry on; both to
   0.75 V with the load line 20% steeper and 25 mV more; and a report of
   each kind while they go. *)
let commands =
  [ cmd ~vdd1:true 0x40
  ; cmd ~vdd2:true ~psi0_l:false ~tfn:true 0x58
  ; cmd ~vdd1:true ~vdd2:true ~load_line:4 ~offset:3 0x7F
  ]
;;

let reports =
  [ `Report (Firmware.svi2_report ~vdd2:false ~voltage:0x140 ~current:0x80)
  ; `Report (Firmware.svi2_report ~vdd2:true ~voltage:0x158 ~current:0x2A)
  ; `Votf
  ; `Report (Firmware.svi2_report_voltages ~vdd1:0x17F ~vdd2:0x0F0)
  ]
;;

let expect_ok commands reports =
  { svd = List.map commands ~f:taken
  ; svt = List.map reports ~f:report_packet
  ; times = []
  ; cpu_rx = List.map commands ~f:(fun _ -> 0)
  ; cpu_svt_rx = List.concat_map reports ~f:report_rx
  ; vr_rx = List.concat_map commands ~f:vr_words
  }
;;

let session ?cpu ?cpu_svt ?vr ?vr_svt ?clkdiv ?faults () =
  run
    ?cpu
    ?cpu_svt
    ?vr
    ?vr_svt
    ?clkdiv
    ?faults
    ~commands:(List.map commands ~f:words)
    ~reports:(List.map reports ~f:report_words)
    ()
;;

(* Where the faults go, found on a clean run: the cycle of each command's
   START and of each report's STOP, at [clkdiv]. *)
let starts ~clkdiv =
  let l, _ =
    run_lines
      ~clkdiv
      ~commands:(List.map commands ~f:words)
      ~reports:(List.map reports ~f:report_words)
      ()
  in
  let svd = List.map (read_line ~svc:l.svc ~data:l.svd ~finish:svd_packet) ~f:fst in
  let svt = List.map (read_line ~svc:l.svc ~data:l.svt ~finish:svt_packet) ~f:fst in
  svd, svt, l
;;

(* Four faults, each on the line as something else on it would make it,
   at [clkdiv]: (a) the second fixed bit of command 1 held low through its
   clock: byte 1 reads 0x84, and the regulator takes none of its bytes;
   (b) the last bit of byte 1 of command 2 (always 0) held high: the
   regulator takes none of it; (c) SVD held high from the low half of
   command 3's clock before STOP to the next clock: no STOP, so the
   regulator drops it, and the reader finds it run into nothing; (d) SVT
   held high through the clock before the last report's STOP: the
   processor drops it. *)
let faulted ?cpu ?cpu_svt ?vr ?vr_svt ~clkdiv () =
  let svd, svt, l = starts ~clkdiv in
  let tick = clkdiv in
  (* A command's START is at tick 12 of a period: its bit k (from 1) is
     driven in the period starting 4 + 16 (k - 1) ticks later. *)
  let bit s k = s + (tick * (4 + (16 * (k - 1)))) in
  let s1, s2, s3 = List.nth_exn svd 0, List.nth_exn svd 1, List.nth_exn svd 2 in
  let last_report = List.last_exn svt in
  (* The SVT STOP of the last report: the first rise of SVT after its
     START with SVC high. *)
  let stop = ref (last_report + 1) in
  while not ((not l.svt.(!stop - 1)) && l.svt.(!stop) && l.svc.(!stop)) do
    incr stop
  done;
  let fall = ref !stop in
  while not (l.svc.(!fall - 1) && not l.svc.(!fall)) do
    decr fall
  done;
  let faults =
    [ "svd", bit s1 2 + tick, bit s1 3 + tick, false
    ; "svd", bit s2 8 + tick, bit s2 9 + tick, true
    ; "svd", bit s3 28 + (3 * tick), bit s3 29 + tick, true
    ; "svt", !fall + 1, !fall + (14 * tick), true
    ]
  in
  session ?cpu ?cpu_svt ?vr ?vr_svt ~clkdiv ~faults ()
;;

let faulted_ok =
  let c1, c2 = List.nth_exn commands 0, List.nth_exn commands 1 in
  let _, b2, b3 = bytes c1 in
  let r = List.take reports 3 in
  { svd =
      [ Command { bytes = 0x84, b2, b3; acks = false, false, false }
      ; (let b1, b2, b3 = bytes c2 in
         Command { bytes = b1 lor 1, b2, b3; acks = false, false, false })
      ; Bad "no STOP"
      ]
  ; svt = List.map r ~f:report_packet @ [ Bad "no STOP" ]
  ; times = []
  ; cpu_rx = [ 7; 7; 0 ]
  ; cpu_svt_rx = List.concat_map r ~f:report_rx
  ; vr_rx = []
  }
;;

let absent_ok commands =
  { svd = List.map commands ~f:(fun c -> Command { bytes = bytes c; acks = false, false, false })
  ; svt = []
  ; times = []
  ; cpu_rx = List.map commands ~f:(fun _ -> 7)
  ; cpu_svt_rx = []
  ; vr_rx = []
  }
;;

let%test_unit "programs: 53, 52, 58 and 36 words" =
  [%test_result: int list]
    (List.map
       [ Firmware.svi2_cpu; Firmware.svi2_cpu_svt; Firmware.svi2_vr; Firmware.svi2_vr_svt ]
       ~f:(fun p -> Array.length (Asm.assemble p)))
    ~expect:[ 53; 52; 58; 36 ]
;;

let show r =
  List.iter r.svd ~f:(function
    | Command { bytes = a, b, c; acks = x, y, z } ->
      let k v = if v then "ACK" else "NAK" in
      printf "SVD  %02X %s %02X %s %02X %s\n" a (k x) b (k y) c (k z)
    | p -> print_s [%sexp "SVD", (p : packet)]);
  List.iter r.svt ~f:(function
    | Report v -> printf "SVT  %05X\n" v
    | p -> print_s [%sexp "SVT", (p : packet)]);
  List.iter r.times ~f:print_endline;
  let words l = String.concat ~sep:" " (List.map l ~f:(sprintf "%04X")) in
  printf "processor: ACKs %s; reports %s\nregulator: %s\n" (words r.cpu_rx) (words r.cpu_svt_rx) (words r.vr_rx)
;;

let%expect_test "three commands and four reports, at 1 to 6 and 10 clocks a tick" =
  List.iter [ 1; 2; 3; 4; 5; 6; 10 ] ~f:(fun clkdiv ->
    [%test_result: result] (session ~clkdiv ()) ~expect:(expect_ok commands reports));
  show (session ());
  [%expect {|
    SVD  C4 ACK A0 ACK 4E ACK
    SVD  C2 ACK 2C ACK 6E ACK
    SVD  C6 ACK BF ACK D3 ACK
    SVT  28080
    SVT  6B02A
    (SVT Votf)
    SVT  EFEF0
    processor: ACKs 0000 0000 0000; reports 2808 0000 6B02 000A 8000 EFEF 0000
    regulator: 00C4 A04E 00C2 2C6E 00C6 BFD3
    |}]
;;

let%expect_test "faults on the wires, at 2 and 5 clocks a tick" =
  List.iter [ 2; 5 ] ~f:(fun clkdiv -> [%test_result: result] (faulted ~clkdiv ()) ~expect:faulted_ok);
  show (faulted ~clkdiv:2 ());
  [%expect {|
    SVD  84 NAK A0 NAK 4E NAK
    SVD  C3 NAK 2C NAK 6E NAK
    (SVD (Bad "no STOP"))
    SVT  28080
    SVT  6B02A
    (SVT Votf)
    (SVT (Bad "no STOP"))
    processor: ACKs 0007 0007 0000; reports 2808 0000 6B02 000A 8000
    regulator:
    |}]
;;

let%test_unit "no regulator: no ACK, no report" =
  List.iter [ 2; 5 ] ~f:(fun clkdiv ->
    [%test_result: result] (session ~vr:absent ~vr_svt:absent ~clkdiv ()) ~expect:{ (absent_ok commands) with svt = [] })
;;

let%test_unit "random commands and reports" =
  let gen_command =
    let open Quickcheck.Generator.Let_syntax in
    let b = Bool.quickcheck_generator in
    let%map vdd1 = b
    and vdd2 = b
    and vid = Int.gen_incl 0 255
    and psi0_l = b
    and psi1_l = b
    and tfn = b
    and load_line = Int.gen_incl 0 7
    and offset = Int.gen_incl 0 3 in
    { vdd1; vdd2; vid; psi0_l; psi1_l; tfn; load_line; offset }
  in
  let gen_report =
    let open Quickcheck.Generator.Let_syntax in
    match%bind Int.gen_incl 0 3 with
    | 0 -> return `Votf
    | 3 ->
      let%map a = Int.gen_incl 0 511
      and b = Int.gen_incl 0 511 in
      `Report (Firmware.svi2_report_voltages ~vdd1:a ~vdd2:b)
    | k ->
      let%map v = Int.gen_incl 0 511
      and i = Int.gen_incl 0 255 in
      `Report (Firmware.svi2_report ~vdd2:(k = 2) ~voltage:v ~current:i)
  in
  Quickcheck.test
    (Quickcheck.Generator.tuple3
       (Int.gen_incl 1 6)
       (List.gen_with_length 3 gen_command)
       (List.gen_with_length 3 gen_report))
    ~trials:20
    ~sexp_of:(fun (k, _, _) -> [%sexp (k : int)])
    ~f:(fun (clkdiv, commands, reports) ->
      [%test_result: result]
        (run
           ~clkdiv
           ~commands:(List.map commands ~f:words)
           ~reports:(List.map reports ~f:report_words)
           ())
        ~expect:(expect_ok commands reports))
;;

let%expect_test "planted bugs" =
  let caught ?cpu ?cpu_svt ?vr ?vr_svt () =
    (not ([%equal: result] (session ?cpu ?cpu_svt ?vr ?vr_svt ()) (expect_ok commands reports)))
    || (not ([%equal: result] (faulted ?cpu ?cpu_svt ?vr ?vr_svt ~clkdiv:2 ()) faulted_ok))
    || not
         ([%equal: result]
            (session ?cpu ?cpu_svt ~vr:absent ~vr_svt:absent ())
            { (absent_ok commands) with svt = [] })
  in
  let fw good ~pattern ~with_ =
    let s = String.substr_replace_first good ~pattern ~with_ in
    assert (not (String.equal s good));
    s
  in
  let c = fw Firmware.svi2_cpu
  and t = fw Firmware.svi2_cpu_svt
  and v = fw Firmware.svi2_vr
  and s = fw Firmware.svi2_vr_svt in
  printf "the programs as they are: %s\n" (if caught () then "WRONG" else "right");
  List.iter
    [ "fixed bits 11001", caught ~cpu:(c ~pattern:"set y, 24" ~with_:"set y, 25") ()
    ; "a select bit dropped", caught ~cpu:(c ~pattern:"in x, 2 " ~with_:"in x, 1 ") ()
    ; "no START", caught ~cpu:(c ~pattern:"set pins, 0     side 1        ; 12: START" ~with_:"nop             side 1        ; 12: START") ()
    ; "SVD changed as SVC rises", caught ~cpu:(c ~pattern:"b2:     nop             side 0 [1]\n        out pins, 1     side 0 [5]" ~with_:"b2:     nop             side 0 [6]\n        out pins, 1     side 1 [0]") ()
    ; "SVD not let go for an ACK", caught ~cpu:(c ~pattern:"set pins, 1     side 0 [5]    ; 2..7: SVD let go" ~with_:"set pins, 0     side 0 [5]    ; 2..7: SVD let go") ()
    ; "the ACKs not read", caught ~cpu:(c ~pattern:"in pins, 1      side 1        ; 10: 0 if" ~with_:"in null, 1      side 1        ; 10: 0 if") ()
    ; "no clock with SVD low before STOP", caught ~cpu:(c ~pattern:"set pins, 0     side 0 [5]    ; 2..7: SVD low" ~with_:"set pins, 1     side 0 [5]    ; 2..7: SVD low") ()
    ; "SVC 17 ticks while idle", caught ~cpu:(c ~pattern:"jmp idle        side 1 [3]" ~with_:"jmp idle        side 1 [4]") ()
    ; "reader: VOTF read as a report", caught ~cpu_svt:(t ~pattern:"jmp x!=y long" ~with_:"jmp long") ()
    ; "reader: clock before STOP not checked", caught ~cpu_svt:(t ~pattern:"jmp !x low" ~with_:"jmp low") ()
    ; "reader: bits 3-0 one short", caught ~cpu_svt:(t ~pattern:"set y, 3" ~with_:"set y, 2") ()
    ; "regulator: fixed bits not checked", caught ~vr:(v ~pattern:"jmp x!=y hunt" ~with_:"nop") ()
    ; "regulator: the 0 in byte 1 not checked", caught ~vr:(v ~pattern:"jmp !x good" ~with_:"jmp good") ()
    ; "regulator: no ACK", caught ~vr:(v ~pattern:"set pins, 0             ; SVD held low" ~with_:"set pins, 1             ; SVD held low") ()
    ; "regulator: ACK held a clock too long", caught ~vr:(v ~pattern:"wait 0 pin 3\n        set pins, 1             ; let go" ~with_:"wait 0 pin 3\n        wait 1 pin 3\n        wait 0 pin 3\n        set pins, 1             ; let go") ()
    ; "regulator: clock before STOP not checked", caught ~vr:(v ~pattern:"jmp !x low" ~with_:"jmp low") ()
    ; "sender: VOTF sent as a report", caught ~vr_svt:(s ~pattern:"jmp x!=y long" ~with_:"jmp long") ()
    ; "sender: a bit put on SVT with SVC high", caught ~vr_svt:(s ~pattern:"nop [1]\n        out pins, 1" ~with_:"nop [12]\n        out pins, 1") ()
    ; "sender: no clock with SVT low", caught ~vr_svt:(s ~pattern:"set pins, 0             ; SVT low" ~with_:"set pins, 1             ; SVT low") ()
    ; "sender: bits 3-0 not moved up", caught ~vr_svt:(s ~pattern:"out null, 12" ~with_:"out null, 8") ()
    ]
    ~f:(fun (name, c) -> printf "%-42s %s\n" name (if c then "caught" else "MISSED"));
  [%expect {|
    the programs as they are: right
    fixed bits 11001                           caught
    a select bit dropped                       caught
    no START                                   caught
    SVD changed as SVC rises                   caught
    SVD not let go for an ACK                  caught
    the ACKs not read                          caught
    no clock with SVD low before STOP          caught
    SVC 17 ticks while idle                    caught
    reader: VOTF read as a report              caught
    reader: clock before STOP not checked      caught
    reader: bits 3-0 one short                 caught
    regulator: fixed bits not checked          caught
    regulator: the 0 in byte 1 not checked     caught
    regulator: no ACK                          caught
    regulator: ACK held a clock too long       caught
    regulator: clock before STOP not checked   caught
    sender: VOTF sent as a report              caught
    sender: a bit put on SVT with SVC high     caught
    sender: no clock with SVT low              caught
    sender: bits 3-0 not moved up              caught
    |}]
;;
