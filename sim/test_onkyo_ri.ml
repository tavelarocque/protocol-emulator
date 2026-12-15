(* Onkyo RI ([Firmware.onkyo_ri_tx] and [Firmware.onkyo_ri_rx]), a
   component sending codes and one taking them, on one chip. They are
   checked against a reader of the line written here from the times of
   docbender's OnkyoRI library for Arduino, a public description of the
   protocol (there is no published specification): a line low while
   idle; a message that starts with a header, 3 ms high and 1 ms low;
   twelve bits, most significant first, each a 1 ms pulse and then 1 ms
   low for a 0 or 2 ms for a 1; a footer, a 1 ms pulse; then 20 ms low
   before the next header. The reader allows each time 10% either way, as
   a component would; the chip is built to do better (every time exact to
   the tick), and that is checked too.

   The sender runs on thread 0 and the receiver on thread 1, joined; then
   the receiver alone, with another component played here: messages sent
   10% slow and 10% fast, which it must take, and broken ones, which it
   must not (a header too short or too long, a bit's low too long, 11 or
   13 bits, no footer). The cocotb test runs the same firmware on the
   RTL, read by an Onkyo RI decoder for sigrok that this project did not
   write. *)

open! Core
module Isa = Pe_model.Isa
module Asm = Pe_model.Asm
module Firmware = Pe_model.Firmware

let tick_us = 50 (* a tick of the programs *)

type message =
  { at : int (* us: the header's rise *)
  ; until : int (* us: the footer's fall *)
  ; code : (int, string) Result.t
  ; exact : bool (* every time exactly what the library makes *)
  }
[@@deriving sexp_of, equal]

(* The pulses on a line sampled once a tick: (rise, fall) in us. A pulse
   still high at the end is left out. *)
let pulses (line : bool array) =
  let rec go i rise acc =
    if i >= Array.length line
    then List.rev acc
    else (
      match rise, line.(i) with
      | None, true when i > 0 && not line.(i - 1) -> go (i + 1) (Some (i * tick_us)) acc
      | Some r, false -> go (i + 1) None ((r, i * tick_us) :: acc)
      | _ -> go (i + 1) rise acc)
  in
  go 0 None []
;;

(* Within 10% of a time. *)
let near d nominal = d * 10 >= nominal * 9 && d * 10 <= nominal * 11

(* The messages on a line, read as the library makes them. *)
let messages line =
  let rec go ps acc =
    match ps with
    | [] -> List.rev acc
    | (r, f) :: rest when not (near (f - r) 3000) ->
      go rest ({ at = r; until = f; code = Error "not a header"; exact = false } :: acc)
    | (r, f) :: rest ->
      if List.length rest < 13
      then List.rev ({ at = r; until = f; code = Error "cut short"; exact = false } :: acc)
      else (
        let bits = List.take rest 12
        and footer = List.nth_exn rest 12 in
        let lows = List.map2_exn ((r, f) :: bits) (bits @ [ footer ]) ~f:(fun (_, f) (r, _) -> r - f) in
        let highs = List.map (bits @ [ footer ]) ~f:(fun (r, f) -> f - r) in
        let header_low = List.hd_exn lows
        and bit_lows = List.tl_exn lows in
        let code =
          if not (near header_low 1000)
          then Error (sprintf "the header's low: %d us" header_low)
          else (
            match List.find highs ~f:(fun h -> not (near h 1000)) with
            | Some h -> Error (sprintf "a pulse of %d us" h)
            | None ->
              List.fold_result bit_lows ~init:0 ~f:(fun v low ->
                if near low 1000
                then Ok (v lsl 1)
                else if near low 2000
                then Ok ((v lsl 1) lor 1)
                else Error (sprintf "a bit's low of %d us" low)))
        in
        let exact =
          f - r = 3000
          && header_low = 1000
          && List.for_all highs ~f:(fun h -> h = 1000)
          && List.for_all bit_lows ~f:(fun l -> l = 1000 || l = 2000)
        in
        go (List.drop rest 13) ({ at = r; until = snd footer; code; exact } :: acc))
  in
  go (pulses line) []
;;

(* The low between each message and the next, in us. *)
let gaps ms = List.map2_exn (List.drop_last_exn ms) (List.tl_exn ms) ~f:(fun a b -> b.at - a.until)

type run =
  { line : message list (* the line the receiver reads *)
  ; got : int list (* what the receiver gave its host *)
  }
[@@deriving sexp_of, equal]

(* A thread that does nothing: a sender that is not there. *)
let absent = "w: wait 0 pin 7\n jmp w"

(* [ms] of the sender (thread 0, P0) given [codes] and the receiver
   (thread 1, P1) joined to it, at [clkdiv] clocks a tick; or, with
   [outside] (the level on P1, by the us), the receiver alone. *)
let run ?(tx = Firmware.onkyo_ri_tx) ?(rx = Firmware.onkyo_ri_rx) ?(clkdiv = 1) ?outside ~ms codes =
  let alone = Option.is_some outside in
  let m =
    Isa.create_separate
      ~programs:(Array.map [| (if alone then absent else tx); rx |] ~f:Asm.assemble)
      ~pin_modes:(Array.init Isa.num_pins ~f:(fun i -> if i = 0 && not alone then Isa.Pin_mode.Push_pull else Input))
      ~threads:
        [ Firmware.onkyo_ri_tx_config ~clkdiv
        ; { (Firmware.onkyo_ri_rx_config ~clkdiv) with timeout_vector = Asm.label rx "tmo" }
        ]
  in
  let to_send = Queue.of_list (List.concat_map codes ~f:Firmware.onkyo_ri_words) in
  let got = Queue.create () in
  let ticks = ms * 1000 / tick_us in
  let line = Array.create ~len:ticks false in
  let level = ref false in
  for c = 0 to (ticks * clkdiv) - 1 do
    (match Queue.peek to_send with
     | Some v -> if Isa.push_tx m ~thread:0 v then ignore (Queue.dequeue to_send : int option)
     | None -> ());
    (match outside with
     | Some f -> level := f (c / clkdiv * tick_us)
     | None -> ());
    let inputs = Bool.to_int !level lsl 1 in
    Isa.step m ~inputs;
    if not alone then level := Isa.lines m ~inputs land 1 = 1;
    if c % clkdiv = 0 then line.(c / clkdiv) <- !level;
    Option.iter (Isa.pop_rx m ~thread:1) ~f:(Queue.enqueue got)
  done;
  { line = messages line; got = Queue.to_list got }
;;

let run_ms codes = 25 + (61 * List.length codes)

(* What a run of both ends should show: every code on the line, exactly
   as the library makes it, 20 ms apart, and every code received. The
   problems, if any. *)
let problems codes r =
  List.filter_opt
    [ Option.some_if
        (not
           ([%equal: ((int, string) Result.t * bool) list]
              (List.map r.line ~f:(fun m -> m.code, m.exact))
              (List.map codes ~f:(fun c -> Ok c, true))))
        "the line"
    ; Option.some_if (List.length r.line > 1 && List.exists (gaps r.line) ~f:(fun g -> g < 20_000)) "a gap"
    ; Option.some_if (not ([%equal: int list] r.got codes)) "the receiver's host"
    ]
;;

(* Amplifier power on, volume up, input CD, CD play (as the decoder's
   list names them), and a code it does not know. *)
let codes = [ 0x02F; 0x002; 0x020; 0xF1B; 0xABC ]

let%test_unit "programs: 26 and 32 words" =
  [%test_result: int * int]
    (Array.length (Asm.assemble Firmware.onkyo_ri_tx), Array.length (Asm.assemble Firmware.onkyo_ri_rx))
    ~expect:(26, 32)
;;

let%test_unit "the driver's timeout vector" = [%test_result: int] Firmware.onkyo_ri_rx_tmo ~expect:24

let%expect_test "five codes sent and received on one chip, at 1 and 3 clocks a tick" =
  List.iter [ 1; 3 ] ~f:(fun clkdiv ->
    [%test_result: string list] (problems codes (run ~clkdiv ~ms:(run_ms codes) codes)) ~expect:[]);
  let r = run ~ms:(run_ms codes) codes in
  List.iter r.line ~f:(fun m ->
    printf
      "%7d..%7d us  %s%s\n"
      m.at
      m.until
      (match m.code with
       | Ok v -> sprintf "0x%03X" v
       | Error e -> e)
      (if m.exact then "" else " (not exact)"));
  print_s [%sexp (gaps r.line : int list)];
  print_s [%sexp (List.map r.got ~f:(sprintf "0x%03X") : string list)];
  [%expect {|
      20000..  54000 us  0x02F
      74000.. 104000 us  0x002
     124000.. 154000 us  0x020
     174000.. 211000 us  0xF1B
     231000.. 267000 us  0xABC
    (20000 20000 20000 20000)
    (0x02F 0x002 0x020 0xF1B 0xABC)
    |}]
;;

let%test_unit "random codes" =
  Quickcheck.test
    (Quickcheck.Generator.list_with_length 3 (Int.gen_incl 0 0xFFF))
    ~trials:20
    ~sexp_of:[%sexp_of: int list]
    ~f:(fun codes -> [%test_result: string list] (problems codes (run ~ms:(run_ms codes) codes)) ~expect:[])
;;

(* Another component's message, played here: (level, us) from the
   header on, every time scaled by [pct]%, with what may go wrong: the
   header's time, the number of bits (the code then has that many), a
   bit's low, the footer left out. *)
let sent ?(pct = 100) ?(header = 3000) ?(bits = 12) ?(low = fun _ one -> if one then 2000 else 1000) ?(footer = true) code
  =
  let s d = d * pct / 100 in
  [ true, s header; false, s 1000 ]
  @ List.concat
      (List.init bits ~f:(fun k -> [ true, s 1000; false, s (low k ((code lsr (bits - 1 - k)) land 1 = 1)) ]))
  @ (if footer then [ true, s 1000 ] else [])
  @ [ false, 25_000 ]
;;

(* Messages one after another from 5 ms: the levels a tick, and the
   level at a time. *)
let levels_of messages =
  let segs = (false, 5_000) :: List.concat messages in
  let total = List.sum (module Int) segs ~f:snd in
  let levels = Array.create ~len:(total / tick_us) false in
  ignore
    (List.fold segs ~init:0 ~f:(fun t (level, d) ->
       for i = t / tick_us to ((t + d) / tick_us) - 1 do
         levels.(i) <- level
       done;
       t + d)
     : int);
  levels
;;

let outside_of messages =
  let levels = levels_of messages in
  (fun us -> us / tick_us < Array.length levels && levels.(us / tick_us)), Array.length levels * tick_us / 1000
;;

(* Good messages 10% slow and 10% fast, and broken ones among them, which
   the receiver must drop. *)
let scenario =
  [ "good, 10% slow", sent ~pct:110 0x02F, Some 0x02F
  ; "a header of 1.5 ms", sent ~header:1500 0x002, None
  ; "good, 10% fast", sent ~pct:90 0xF1B, Some 0xF1B
  ; "a header of 5 ms", sent ~header:5000 0x002, None
  ; "bit 4's low 4 ms", sent ~low:(fun k one -> if k = 4 then 4000 else if one then 2000 else 1000) 0x5CB, None
  ; "11 bits", sent ~bits:11 0x017, None
  ; "13 bits, the last 0", sent ~bits:13 (0x02F lsl 1), None
  ; "13 bits, the last 1", sent ~bits:13 ((0x02F lsl 1) lor 1), None
  ; "no footer", sent ~footer:false 0x0D9, None
  ; "good", sent 0x020, Some 0x020
  ]
;;

let alone ?rx () =
  let f, ms = outside_of (List.map scenario ~f:(fun (_, m, _) -> m)) in
  run ?rx ~outside:f ~ms []
;;

let alone_problems r =
  Option.some_if
    (not ([%equal: int list] r.got (List.filter_map scenario ~f:(fun (_, _, c) -> c))))
    "the receiver alone"
  |> Option.to_list
;;

let%expect_test "the receiver alone: good messages slow and fast, broken ones dropped" =
  List.iter scenario ~f:(fun (name, m, _) ->
    let read =
      List.map (messages (levels_of [ m ])) ~f:(fun m ->
        match m.code with
        | Ok v -> sprintf "0x%03X" v
        | Error e -> e)
      |> List.group ~break:String.( <> )
      |> List.map ~f:(fun g -> if List.length g = 1 then List.hd_exn g else sprintf "%s (%d)" (List.hd_exn g) (List.length g))
    in
    printf "%-22s %s\n" name (String.concat ~sep:", " read));
  let r = alone () in
  print_s [%sexp (List.map r.got ~f:(sprintf "0x%03X") : string list)];
  [%test_result: string list] (alone_problems r) ~expect:[];
  [%expect {|
    good, 10% slow         0x02F
    a header of 1.5 ms     not a header (14)
    good, 10% fast         0xF1B
    a header of 5 ms       not a header (14)
    bit 4's low 4 ms       a bit's low of 4000 us
    11 bits                cut short
    13 bits, the last 0    0x02F, not a header
    13 bits, the last 1    0x02F, not a header
    no footer              cut short
    good                   0x020
    (0x02F 0xF1B 0x020)
    |}]
;;

let%expect_test "planted bugs" =
  let tx_good = Firmware.onkyo_ri_tx
  and rx_good = Firmware.onkyo_ri_rx in
  let caught ?(tx = tx_good) ?(rx = rx_good) () =
    (not (List.is_empty (problems codes (run ~tx ~rx ~ms:(run_ms codes) codes))))
    || not (List.is_empty (alone_problems (alone ~rx ())))
  in
  let fw good ~pattern ~with_ =
    let s = String.substr_replace_first good ~pattern ~with_ in
    assert (not (String.equal s good));
    s
  in
  let tx ~pattern ~with_ = `Tx (fw tx_good ~pattern ~with_)
  and rx ~pattern ~with_ = `Rx (fw rx_good ~pattern ~with_) in
  printf "the programs as they are: %s\n" (if caught () then "WRONG" else "right");
  List.iter
    [ "the header a tick long", tx ~pattern:"set pins, 1 [14]" ~with_:"set pins, 1 [15]"
    ; "the header's low 1.15 ms", tx ~pattern:"nop [3]                 ; 16..19" ~with_:"nop [6]"
    ; "bits 15-4 sent, not 11-0", tx ~pattern:"out null, 4" ~with_:"nop"
    ; "a 1's low 1.55 ms", tx ~pattern:"set x, 6                ; 16" ~with_:"set x, 3"
    ; "0 and 1 the other way round", tx ~pattern:"jmp !x zero" ~with_:"jmp x-- zero"
    ; "eleven bits", tx ~pattern:"set y, 11               ; 399" ~with_:"set y, 10               ; 399"
    ; "no footer", tx ~pattern:"set pins, 1 [15]        ; 0..15: the footer" ~with_:"set pins, 0 [15]        ;"
    ; "a footer of 1.65 ms", tx ~pattern:"nop [2]                 ; 16..18\n        jmp start" ~with_:"nop [15]\n        jmp start"
    ; "a gap of 8 ms", tx ~pattern:"set y, 4" ~with_:"set y, 1"
    ; "each bit read 0.5 ms after its pulse", rx ~pattern:"set x, 13               ; 1" ~with_:"set x, 3"
    ; "the levels handed over, not the bits", rx ~pattern:"not x" ~with_:"nop"
    ; "eleven bits read", rx ~pattern:"set y, 11" ~with_:"set y, 10"
    ; "any rise taken for a header", rx ~pattern:"jmp !x hunt" ~with_:"nop"
    ; "a long header taken", rx ~pattern:"wait 0 pin 1 timeout    ; the header ends" ~with_:"wait 0 pin 1            ;"
    ; "a long low taken for a 1", rx ~pattern:"wait 1 pin 1 timeout    ; the next pulse" ~with_:"wait 1 pin 1            ;"
    ; "a 13th bit not looked for", rx ~pattern:"jmp hunt                ; a pulse" ~with_:"jmp tmo                 ;"
    ; "a message cut short handed over", rx ~pattern:"jmp x!=y hunt" ~with_:"nop"
    ; "the bits read on P0", rx ~pattern:"bit:    wait 0 pin 1" ~with_:"bit:    wait 0 pin 0"
    ]
    ~f:(fun (name, bug) ->
      let c =
        match bug with
        | `Tx tx -> caught ~tx ()
        | `Rx rx -> caught ~rx ()
      in
      printf "%-40s %s\n" name (if c then "caught" else "MISSED"));
  [%expect {|
    the programs as they are: right
    the header a tick long                   caught
    the header's low 1.15 ms                 caught
    bits 15-4 sent, not 11-0                 caught
    a 1's low 1.55 ms                        caught
    0 and 1 the other way round              caught
    eleven bits                              caught
    no footer                                caught
    a footer of 1.65 ms                      caught
    a gap of 8 ms                            caught
    each bit read 0.5 ms after its pulse     caught
    the levels handed over, not the bits     caught
    eleven bits read                         caught
    any rise taken for a header              caught
    a long header taken                      caught
    a long low taken for a 1                 caught
    a 13th bit not looked for                caught
    a message cut short handed over          caught
    the bits read on P0                      caught
    |}]
;;
