(* OpenTherm ([Firmware.opentherm]), a room thermostat and a boiler on one
   chip, against a reader of the two lines written here from the OpenTherm
   Protocol Specification v2.2: a line low while idle; a frame that starts
   when it rises; Manchester bits, a falling middle a 1 and a rising one a
   0, each middle 900 to 1150 us after the one before and any edge between
   two middles 400 to 650 us after the first; a start bit, 32 bits and a
   stop bit, both 1; an even number of 1s in the 32. A slave answers 20 to
   800 ms after the request ends, and the master waits 100 ms after an
   answer before its next request. The chip is built to do better than
   the reader allows (every edge exactly 500 or 1000 us after the one
   before), and that is checked too.

   The program runs as the master on thread 0 and the slave on thread 1,
   each reading the other's pin; then each alone, the other end played
   here: a boiler that answers late, wrongly or not at all, and a
   thermostat whose request has a parity error. The cocotb test runs the
   same firmware on the RTL and the gate netlist, read by an OpenTherm
   decoder for sigrok that this project did not write. *)

open! Core
module Isa = Pe_model.Isa
module Asm = Pe_model.Asm
module Firmware = Pe_model.Firmware

let tick_us = 50 (* a tick of the program *)

type frame =
  { at : int (* us: the start bit's first edge *)
  ; until : int (* us: the end of the stop bit *)
  ; bits : (int, string) Result.t (* the 32 bits between start and stop *)
  ; exact : bool (* every edge 500 or 1000 us after the one before *)
  }
[@@deriving sexp_of, equal]

(* The changes of a line sampled once a tick: (us, level after). *)
let edges (line : bool array) =
  List.filter_map (List.range 1 (Array.length line)) ~f:(fun i ->
    if Bool.equal line.(i) line.(i - 1) then None else Some (i * tick_us, line.(i)))
;;

let half_ok d = d >= 400 && d <= 650
let bit_ok d = d >= 900 && d <= 1150
let ones v = Int.popcount (v land 0xFFFF_FFFF)

(* The frames on a line, read as the specification describes them. *)
let frames line =
  let bad at why rest acc = { at; until = at; bits = Error why; exact = false } :: acc, rest in
  (* From a frame's start [s] and the start bit's middle [m]: 33 more
     middles. [gaps] are the times between edges, [bs] the bits so far,
     last first. *)
  let rec middles s m gaps bs rest acc =
    if List.length bs = 34
    then (
      let bs = List.rev bs in
      let v = List.fold (List.sub bs ~pos:1 ~len:32) ~init:0 ~f:(fun v b -> (v lsl 1) lor b) in
      let exact = List.for_all gaps ~f:(fun d -> d = 500 || d = 1000) in
      let bits =
        match rest with
        | _ when List.last_exn bs <> 1 -> Error "stop bit 0"
        | (e, _) :: _ when e - m < 1150 -> Error (sprintf "an edge %d us after the stop bit's middle" (e - m))
        | _ -> if ones v % 2 <> 0 then Error (sprintf "parity: %08x" v) else Ok v
      in
      { at = s; until = m + 500; bits; exact } :: acc, rest)
    else (
      match rest with
      | (e, level) :: rest when bit_ok (e - m) ->
        middles s e ((e - m) :: gaps) (Bool.to_int (not level) :: bs) rest acc
      | (e1, _) :: (e2, level) :: rest when half_ok (e1 - m) && bit_ok (e2 - m) ->
        middles s e2 ((e2 - e1) :: (e1 - m) :: gaps) (Bool.to_int (not level) :: bs) rest acc
      | (e, _) :: _ -> bad s (sprintf "bit %d: an edge %d us after a middle" (List.length bs) (e - m)) rest acc
      | [] -> bad s (sprintf "cut short at bit %d" (List.length bs)) [] acc)
  in
  let rec idle rest acc =
    match rest with
    | [] -> List.rev acc
    | (s, true) :: (m, false) :: rest when half_ok (m - s) ->
      let acc, rest = middles s m [ m - s ] [ 1 ] rest acc in
      idle rest acc
    | (s, true) :: rest ->
      let acc, rest = bad s "no start bit" rest acc in
      idle rest acc
    | (_, false) :: rest -> idle rest acc
  in
  idle (edges line) []
;;

(* The 32 bits of a frame from the host's two words, its parity bit set. *)
let frame_of (hi, lo) =
  let v = ((hi land 0x7FFF) lsl 16) lor lo in
  if ones v % 2 = 0 then v else v lor 0x8000_0000
;;

(* The other end, played here: a frame's levels from [t0] us. *)
let manchester ~t0 ?(stop = 1) v t =
  let bits = (1 :: List.init 32 ~f:(fun k -> (v lsr (31 - k)) land 1)) @ [ stop ] in
  let k = (t - t0) / 1000 in
  if t < t0 || k >= 34 then false else Bool.equal (List.nth_exn bits k = 1) ((t - t0) % 1000 < 500)
;;

let words ~msg_type ~id ~value =
  match Firmware.opentherm_words ~msg_type ~id ~value with
  | [ a; b ] -> a, b
  | _ -> assert false
;;

(* The boiler's host: what it answers to a request. *)
let boiler_answer (hi, lo) =
  let msg_type = (hi lsr 12) land 7
  and id = hi land 0xFF in
  let answer msg_type value = words ~msg_type ~id ~value in
  match msg_type, id with
  | 0, 0 -> answer 4 ((lo land 0xFF00) lor 0x0A) (* its status after the master's: heating, flame on *)
  | 0, 25 -> answer 4 0x2D80 (* the boiler water: 45.5 C *)
  | 0, 3 -> answer 4 0x0100 (* its configuration: hot water present *)
  | 0, _ -> answer 7 lo
  | 1, _ -> answer 5 lo
  | _ -> answer 6 lo
;;

let pairs l =
  List.chunks_of l ~length:2
  |> List.filter_map ~f:(function
    | [ a; b ] -> Some (a, b)
    | _ -> None)
;;

let hex = List.map ~f:(fun (a, b) -> sprintf "%04x %04x" a b)

type run =
  { p0 : frame list (* the master's line *)
  ; p1 : frame list (* the slave's line *)
  ; master_got : (int * int) list
  ; slave_got : (int * int) list
  }
[@@deriving sexp_of, equal]

(* [ms] of the program as [who]: the master and the slave on threads 0
   and 1, or one of them with the other end played by [outside] (the
   levels it puts on the other pin, by the us). The master's host gives
   [requests]; the boiler's host answers each request it gets. *)
let run ?(source = Firmware.opentherm) ?(clkdiv = 1) ?(who = `Both) ?(outside = fun _ -> false) ~ms requests =
  let label = Asm.label source in
  let config master =
    { (Firmware.opentherm_config ~clkdiv ~master) with
      start = (if master then 0 else label "slave")
    ; timeout_vector = label (if master then "late" else "hunt")
    }
  in
  let roles =
    match who with
    | `Both -> [ `Master; `Slave ]
    | `Master -> [ `Master ]
    | `Slave -> [ `Slave ]
  in
  let thread r = Option.value_exn (List.findi roles ~f:(fun _ x -> Poly.equal x r)) |> fst in
  let drives = function
    | `Master -> 0
    | `Slave -> 1
  in
  let m =
    Isa.create
      ~program:(Asm.assemble source)
      ~pin_modes:
        (Array.init Isa.num_pins ~f:(fun i ->
           if List.exists roles ~f:(fun r -> drives r = i) then Isa.Pin_mode.Push_pull else Input))
      ~threads:(List.map roles ~f:(fun r -> config (Poly.equal r `Master)))
  in
  let to_send = Queue.of_list (List.concat_map requests ~f:(fun (a, b) -> [ a; b ])) in
  let answers = Queue.create () in
  let master_got = Queue.create ()
  and slave_got = Queue.create () in
  let ticks = ms * 1000 / tick_us in
  let p0 = Array.create ~len:ticks false
  and p1 = Array.create ~len:ticks false in
  let other_pin = if Poly.equal who `Master then 1 else 0 in
  for c = 0 to (ticks * clkdiv) - 1 do
    let inputs = if Bool.equal (outside (c / clkdiv * tick_us)) true then 1 lsl other_pin else 0 in
    if List.mem roles `Master ~equal:Poly.equal
    then (
      match Queue.peek to_send with
      | Some v -> if Isa.push_tx m ~thread:(thread `Master) v then ignore (Queue.dequeue to_send : int option)
      | None -> ());
    if List.mem roles `Slave ~equal:Poly.equal
    then (
      match Queue.peek answers with
      | Some v -> if Isa.push_tx m ~thread:(thread `Slave) v then ignore (Queue.dequeue answers : int option)
      | None -> ());
    Isa.step m ~inputs;
    if c % clkdiv = 0
    then (
      let l = Isa.lines m ~inputs in
      p0.(c / clkdiv) <- l land 1 = 1;
      p1.(c / clkdiv) <- l land 2 = 2);
    if List.mem roles `Master ~equal:Poly.equal
    then Option.iter (Isa.pop_rx m ~thread:(thread `Master)) ~f:(Queue.enqueue master_got);
    if List.mem roles `Slave ~equal:Poly.equal
    then
      Option.iter (Isa.pop_rx m ~thread:(thread `Slave)) ~f:(fun w ->
        Queue.enqueue slave_got w;
        if Queue.length slave_got % 2 = 0
        then (
          match List.last (pairs (Queue.to_list slave_got)) with
          | Some req ->
            let a, b = boiler_answer req in
            Queue.enqueue answers a;
            Queue.enqueue answers b
          | None -> ()))
  done;
  { p0 = frames p0
  ; p1 = frames p1
  ; master_got = pairs (Queue.to_list master_got)
  ; slave_got = pairs (Queue.to_list slave_got)
  }
;;

(* What a run should show: each request on P0 and its answer on P1, every
   frame good and exact, the slave's host given the requests and the
   master's the answers; the answer 20 to 800 ms after its request, and
   the next request 100 ms or more after it. The problems, if any. *)
let problems requests r =
  let answers = List.map requests ~f:boiler_answer in
  let good fs = List.map fs ~f:(fun f -> f.bits, f.exact) in
  let want vs = List.map vs ~f:(fun v -> Ok (frame_of v), true) in
  List.filter_opt
    [ Option.some_if (not ([%equal: ((int, string) Result.t * bool) list] (good r.p0) (want requests))) "P0"
    ; Option.some_if (not ([%equal: ((int, string) Result.t * bool) list] (good r.p1) (want answers))) "P1"
    ; Option.some_if (not ([%equal: (int * int) list] r.slave_got requests)) "the slave's host"
    ; Option.some_if (not ([%equal: (int * int) list] r.master_got answers)) "the master's host"
    ; Option.some_if
        (List.length r.p0 <> List.length r.p1
         || List.exists2_exn r.p0 r.p1 ~f:(fun q a -> a.at - q.until < 20_000 || a.at - q.until > 800_000))
        "an answer's time"
    ; Option.some_if
        (List.length r.p0 <> List.length r.p1
         || List.exists2_exn (List.tl r.p0 |> Option.value ~default:[]) (List.drop_last r.p1 |> Option.value ~default:[])
              ~f:(fun q a -> q.at - a.until < 100_000))
        "a request's time"
    ]
;;

(* A thermostat's round: its status (central heating and hot water on),
   the boiler's status, a water temperature of 55 C to aim for, and the
   boiler water's temperature, then the slave's configuration. *)
let session =
  List.map [ 0, 0, 0x0300; 0, 25, 0; 1, 1, 0x3700; 0, 3, 0 ] ~f:(fun (msg_type, id, value) ->
    words ~msg_type ~id ~value)
;;

let session_ms = 900

let%test_unit "program: 171 words" = [%test_result: int] (Array.length (Asm.assemble Firmware.opentherm)) ~expect:171

let%test_unit "the driver's addresses" =
  [%test_result: int * int * int]
    (Firmware.opentherm_slave, Firmware.opentherm_late, Firmware.opentherm_hunt)
    ~expect:(128, 113, 129)
;;

let%expect_test "a thermostat and a boiler on one chip, at 1 and 3 clocks a tick" =
  List.iter [ 1; 3 ] ~f:(fun clkdiv ->
    [%test_result: string list] (problems session (run ~clkdiv ~ms:session_ms session)) ~expect:[]);
  let r = run ~ms:session_ms session in
  let show name fs =
    List.iter fs ~f:(fun f ->
      printf
        "%s %7d..%7d us  %s\n"
        name
        f.at
        f.until
        (match f.bits with
         | Ok v -> sprintf "%08x" v
         | Error e -> e))
  in
  show "P0" r.p0;
  show "P1" r.p1;
  List.iter2_exn r.p0 r.p1 ~f:(fun q a -> printf "answered after %d us\n" (a.at - q.until));
  List.iter2_exn (List.tl_exn r.p0) (List.drop_last_exn r.p1) ~f:(fun q a ->
    printf "next request after %d us\n" (q.at - a.until));
  print_s [%sexp (hex r.slave_got : string list)];
  print_s [%sexp (hex r.master_got : string list)];
  [%expect {|
    P0    5300..  39300 us  00000300
    P0  207800.. 241800 us  80190000
    P0  410300.. 444300 us  90013700
    P0  612800.. 646800 us  00030000
    P1   65550..  99550 us  c000030a
    P1  268050.. 302050 us  c0192d80
    P1  470550.. 504550 us  50013700
    P1  673050.. 707050 us  40030100
    answered after 26250 us
    answered after 26250 us
    answered after 26250 us
    answered after 26250 us
    next request after 108250 us
    next request after 108250 us
    next request after 108250 us
    ("0000 0300" "0019 0000" "1001 3700" "0003 0000")
    ("4000 030a" "4019 2d80" "5001 3700" "4003 0100")
    |}]
;;

let%test_unit "random requests" =
  Quickcheck.test
    (Quickcheck.Generator.list_with_length
       3
       (Quickcheck.Generator.tuple3 (Int.gen_incl 0 2) (Int.gen_incl 0 255) (Int.gen_incl 0 0xFFFF)))
    ~trials:20
    ~sexp_of:[%sexp_of: (int * int * int) list]
    ~f:(fun rs ->
      let requests =
        List.map rs ~f:(fun (msg_type, id, value) -> (msg_type lsl 12) lor id, value)
      in
      [%test_result: string list] (problems requests (run ~ms:700 requests)) ~expect:[])
;;

(* The thermostat alone, with a boiler played here that watches P0: when
   a request has ended (P0 low for 2 ms after a frame) it answers as the
   request's place in [replies] says: [Some (ms, frame, stop bit)], that
   many ms later with those 32 bits and that stop bit; [None], not at
   all. *)
let with_boiler ?source replies requests ~ms =
  let replies = Array.of_list replies in
  let p0 = ref (false, 0) (* the level, and since when *)
  and n = ref 0
  and scheduled = ref [] in
  let ended = ref true in
  (* The boiler needs the master's line as it goes, so this runs the chip
     here rather than through [run]. *)
  let source = Option.value source ~default:Firmware.opentherm in
  let label = Asm.label source in
  let m =
    Isa.create
      ~program:(Asm.assemble source)
      ~pin_modes:(Array.init Isa.num_pins ~f:(fun i -> if i = 0 then Isa.Pin_mode.Push_pull else Input))
      ~threads:[ { (Firmware.opentherm_config ~clkdiv:1 ~master:true) with timeout_vector = label "late" } ]
  in
  let to_send = Queue.of_list (List.concat_map requests ~f:(fun (a, b) -> [ a; b ])) in
  let got = Queue.create () in
  let ticks = ms * 1000 / tick_us in
  let line0 = Array.create ~len:ticks false
  and line1 = Array.create ~len:ticks false in
  for c = 0 to ticks - 1 do
    let t = c * tick_us in
    let level1 = List.exists !scheduled ~f:(fun f -> f t) in
    let inputs = if level1 then 2 else 0 in
    (match Queue.peek to_send with
     | Some v -> if Isa.push_tx m ~thread:0 v then ignore (Queue.dequeue to_send : int option)
     | None -> ());
    Isa.step m ~inputs;
    let l = Isa.lines m ~inputs in
    line0.(c) <- l land 1 = 1;
    line1.(c) <- level1;
    Option.iter (Isa.pop_rx m ~thread:0) ~f:(Queue.enqueue got);
    let level, since = !p0 in
    if not (Bool.equal level line0.(c))
    then (
      p0 := line0.(c), t;
      if line0.(c) then ended := false)
    else if (not level) && (not !ended) && t - since >= 2000
    then (
      ended := true;
      let k = !n in
      incr n;
      if k < Array.length replies
      then (
        match replies.(k) with
        | None -> ()
        | Some (after_ms, v, stop) ->
          let t0 = since + 500 + (after_ms * 1000) in
          scheduled := manchester ~t0 ~stop v :: !scheduled))
  done;
  { p0 = frames line0; p1 = frames line1; master_got = pairs (Queue.to_list got); slave_got = [] }
;;

let marker = 0xFFFF, 0xFFFF

(* Answers to four requests: a good one 700 ms late, one with a parity
   error, none, and one whose stop bit is 0. *)
let boiler_replies =
  let flow = frame_of (boiler_answer (List.nth_exn session 1)) in
  [ Some (700, frame_of (boiler_answer (List.hd_exn session)), 1)
  ; Some (30, flow lxor 1, 1)
  ; None
  ; Some (30, flow, 0)
  ]
;;

let boiler_ms = 3800

let boiler_problems r =
  let want_got = [ boiler_answer (List.hd_exn session); marker; marker; marker ] in
  let times =
    (* After an answer the next request waits 100 ms; after none, 800 + 100. *)
    match r.p0 with
    | [ a; b; c; d ] ->
      List.mapi [ a, b; b, c; c, d ] ~f:(fun k (q, next) ->
        let gap = next.at - q.until in
        if k = 2 then gap >= 900_000 else gap >= 100_000)
    | _ -> [ false ]
  in
  List.filter_opt
    [ Option.some_if (not ([%equal: (int * int) list] r.master_got want_got)) "the master's host"
    ; Option.some_if
        (not
           ([%equal: ((int, string) Result.t * bool) list]
              (List.map r.p0 ~f:(fun f -> f.bits, f.exact))
              (List.map (List.take session 4) ~f:(fun v -> Ok (frame_of v), true))))
        "P0"
    ; Option.some_if (not (List.for_all times ~f:Fn.id)) "a request's time"
    ]
;;

let%expect_test "the thermostat alone: an answer 700 ms late, a parity error, none, a stop bit 0" =
  let r = with_boiler boiler_replies session ~ms:boiler_ms in
  List.iter r.p0 ~f:(fun f -> printf "request at %7d us\n" f.at);
  List.iter r.p1 ~f:(fun f ->
    printf "answer  at %7d us  %s\n" f.at (match f.bits with Ok v -> sprintf "%08x" v | Error e -> e));
  print_s [%sexp (hex r.master_got : string list)];
  [%test_result: string list] (boiler_problems r) ~expect:[];
  [%expect {|
    request at    5300 us
    request at  881600 us
    request at 1087950 us
    request at 2038700 us
    answer  at  739300 us  c000030a
    answer  at  945600 us  parity: c0192d81
    answer  at 2102700 us  stop bit 0
    ("4000 030a" "ffff ffff" "ffff ffff" "ffff ffff")
    |}]
;;

(* The boiler alone, with a thermostat played here: a request with a
   parity error at 10 ms, which must go unanswered, then a good one at
   300 ms. *)
let thermostat_requests = [ 10, frame_of (List.hd_exn session) lxor 1; 300, frame_of (List.nth_exn session 1) ]

let thermostat ?source () =
  let outside t = List.exists thermostat_requests ~f:(fun (ms, v) -> manchester ~t0:(ms * 1000) v t) in
  run ?source ~who:`Slave ~outside ~ms:500 []
;;

let thermostat_problems r =
  let req = List.nth_exn session 1 in
  List.filter_opt
    [ Option.some_if (not ([%equal: (int * int) list] r.slave_got [ req ])) "the slave's host"
    ; Option.some_if
        (not
           ([%equal: ((int, string) Result.t * bool) list]
              (List.map r.p1 ~f:(fun f -> f.bits, f.exact))
              [ Ok (frame_of (boiler_answer req)), true ]))
        "P1"
    ; Option.some_if
        (match r.p0, r.p1 with
         | [ _; q ], [ a ] -> a.at - q.until < 20_000 || a.at - q.until > 800_000
         | _ -> true)
        "the answer's time"
    ]
;;

let%expect_test "the boiler alone: a request with a parity error goes unanswered" =
  let r = thermostat () in
  List.iter r.p0 ~f:(fun f ->
    printf "request at %7d us  %s\n" f.at (match f.bits with Ok v -> sprintf "%08x" v | Error e -> e));
  List.iter r.p1 ~f:(fun f -> printf "answer  at %7d us\n" f.at);
  print_s [%sexp (hex r.slave_got : string list)];
  [%test_result: string list] (thermostat_problems r) ~expect:[];
  [%expect {|
    request at   10000 us  parity: 00000301
    request at  300000 us  80190000
    answer  at  360300 us
    ("0019 0000")
    |}]
;;

let%expect_test "planted bugs" =
  let good = Firmware.opentherm in
  let caught source =
    (not (List.is_empty (problems session (run ~source ~ms:session_ms session))))
    || (not (List.is_empty (boiler_problems (with_boiler ~source boiler_replies session ~ms:boiler_ms))))
    || not (List.is_empty (thermostat_problems (thermostat ~source ())))
  in
  let fw ~pattern ~with_ =
    let s = String.substr_replace_first good ~pattern ~with_ in
    assert (not (String.equal s good));
    s
  in
  printf "the program as it is: %s\n" (if caught good then "WRONG" else "right");
  List.iter
    [ ( "a bit's first half a tick long"
      , fw ~pattern:"bit:    mov pins, x [8]" ~with_:"bit:    mov pins, x [9]" )
    ; "no parity bit", fw ~pattern:"mov isr, crc            ; the parity bit" ~with_:"mov isr, null           ; the parity bit"
    ; ( "the parity of the low half only"
      , fw ~pattern:"pull                    ; bits 15-0" ~with_:"pull\n        mov crc, null" )
    ; "no start bit", fw ~pattern:"set x, 1                ; the start bit" ~with_:"set x, 0                ; the start bit"
    ; "a 0 for the stop bit", fw ~pattern:"jmp y-- stop            ; 15" ~with_:"jmp y-- more            ; 15"
    ; "the boiler answers at once", fw ~pattern:"set x, 25               ; 21 ms" ~with_:"set x, 0                ; 21 ms"
    ; "the next request 25 ms after an answer", fw ~pattern:"set y, 3                ; 103 ms" ~with_:"set y, 0                ; 103 ms"
    ; ( "each bit read in the half before"
      , fw ~pattern:"mwait:  nop [9]" ~with_:"mwait:  nop [4]" )
    ; "the answer's parity not checked", fw ~pattern:"jmp !x mgood" ~with_:"jmp mgood"
    ; "the answer's stop bit not checked", fw ~pattern:"jmp !x mbad             ; low" ~with_:"nop                     ; low"
    ; "the answer awaited 100 ms", fw ~pattern:"answer: set x, 31" ~with_:"answer: set x, 3"
    ; "the request's parity not checked", fw ~pattern:"jmp !x sgood" ~with_:"jmp sgood"
    ; "the boiler listening to its own line", fw ~pattern:"set y, 1                ; P0" ~with_:"set y, 2                ; P0"
    ; "an answer taken for a request", fw ~pattern:"jmp !x req" ~with_:"jmp req"
    ]
    ~f:(fun (name, source) -> printf "%-42s %s\n" name (if caught source then "caught" else "MISSED"));
  [%expect {|
    the program as it is: right
    a bit's first half a tick long             caught
    no parity bit                              caught
    the parity of the low half only            caught
    no start bit                               caught
    a 0 for the stop bit                       caught
    the boiler answers at once                 caught
    the next request 25 ms after an answer     caught
    each bit read in the half before           caught
    the answer's parity not checked            caught
    the answer's stop bit not checked          caught
    the answer awaited 100 ms                  caught
    the request's parity not checked           caught
    the boiler listening to its own line       caught
    an answer taken for a request              caught
    |}]
;;
