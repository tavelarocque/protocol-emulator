(* FDX-B ([Firmware.fdxb]): the tag on thread 2 and the reader on threads
   0 and 1, against a reader of the line written here from ISO 11784 and
   ISO 11785 as published descriptions give them: differential bi-phase,
   the line changing at the start of every bit and in the middle of a 0,
   a bit of 32 periods of 134.2 kHz (here 38 ticks, the chip's: a tick is
   1/38 of 238.45 us); a header of ten 0s and a 1; thirteen blocks of 8
   bits, least significant first, each followed by a control bit of 1;
   the 64-bit identification code (the national code in 38 bits, the
   country in 10, the data block flag, 14 reserved bits, the animal
   flag), its CRC-CCITT in two blocks and a trailer of three. The CRC is
   worked out here from the polynomial, x^16 + x^12 + x^5 + 1 from 0 with
   the bits taken in the order sent. The chip is built to do better than
   the reader needs (every edge exactly 19 or 38 ticks after the one
   before), and that is checked too.

   The reader on the chip reads the tag's pin; then alone, against a tag
   played here: a good telegram, one whose CRC is wrong, one with a
   control bit of 0, a header of nine 0s, one cut short, and good ones 5%
   slow and 5% fast. The cocotb test runs the same firmware on the RTL,
   read by swdee's FDX-B decoder for sigrok, which this project did not
   write. *)

open! Core
module Isa = Pe_model.Isa
module Asm = Pe_model.Asm
module Firmware = Pe_model.Firmware

let bit_ticks = 38

type telegram =
  { at : int (* the bit the header starts at *)
  ; id : int
  ; country : int
  ; data_block : bool
  ; reserved : int
  ; animal : bool
  ; trailer : int
  ; crc_ok : bool
  }
[@@deriving sexp_of, equal]

(* CRC-CCITT of [bits], in the order sent: the register shifts right, so
   its bit 0 is the coefficient of x^15, and 0x8408 is x^16 + x^12 + x^5
   + 1 written that way round. *)
let crc_ccitt bits =
  List.fold bits ~init:0 ~f:(fun r b -> if r land 1 <> b then (r lsr 1) lxor 0x8408 else r lsr 1)
;;

let value bits = List.foldi bits ~init:0 ~f:(fun k v b -> v lor (b lsl k))

(* The bits on a line sampled once a tick, read from its edges: from a
   bit's first edge, the next 33 to 43 ticks later (a 1), or two, 15 to 23
   ticks apart (a 0). The last bit is a 1 if the line then rests a bit's
   time. [exact]: every edge 19 or 38 ticks after the one before. *)
let line_bits (line : bool array) =
  let edges =
    List.filter (List.range 1 (Array.length line)) ~f:(fun i -> Bool.( <> ) line.(i) line.(i - 1))
  in
  let half d = d >= 15 && d <= 23
  and whole d = d >= 33 && d <= 43 in
  let rec go acc = function
    | a :: b :: rest when whole (b - a) -> go (1 :: acc) (b :: rest)
    | a :: b :: c :: rest when half (b - a) && half (c - b) -> go (0 :: acc) (c :: rest)
    | [ a ] when Array.length line - a >= bit_ticks -> Ok (List.rev (1 :: acc))
    | [] | [ _ ] -> Ok (List.rev acc)
    | a :: b :: _ -> Error (sprintf "an edge %d ticks after a bit's first, at %d" (b - a) b)
  in
  let gaps = List.map (List.zip_exn (List.drop_last_exn edges) (List.tl_exn edges)) ~f:(fun (a, b) -> b - a) in
  go [] edges, List.for_all gaps ~f:(fun d -> d = 19 || d = 38)
;;

(* The telegrams in [bits]: each a header, then thirteen blocks with
   their control bits. Errors name the first control bit of 0. *)
let telegrams bits =
  let a = Array.of_list bits in
  let n = Array.length a in
  let rec go i zeros acc =
    if i >= n
    then Ok (List.rev acc)
    else if a.(i) = 0
    then go (i + 1) (zeros + 1) acc
    else if zeros < 10
    then go (i + 1) 0 acc
    else if i + 117 > n
    then Ok (List.rev acc)
    else (
      let blocks = List.init 13 ~f:(fun k -> List.init 8 ~f:(fun j -> a.(i + 1 + (9 * k) + j))) in
      match List.find (List.range 0 13) ~f:(fun k -> a.(i + 9 + (9 * k)) <> 1) with
      | Some k -> Error (sprintf "the control bit after block %d of the telegram at bit %d is 0" k (i - 10))
      | None ->
        let code = List.concat (List.take blocks 8) in
        let field pos len = value (List.sub code ~pos ~len) in
        let t =
          { at = i - 10
          ; id = field 0 38
          ; country = field 38 10
          ; data_block = field 48 1 = 1
          ; reserved = field 49 14
          ; animal = field 63 1 = 1
          ; trailer = value (List.concat (List.drop blocks 10))
          ; crc_ok = crc_ccitt code = value (List.concat (List.sub blocks ~pos:8 ~len:2))
          }
        in
        go (i + 117) 0 (t :: acc))
  in
  go 0 0 []
;;

type sent =
  { s_id : int
  ; s_country : int
  ; s_data_block : bool
  ; s_reserved : int
  ; s_animal : bool
  ; s_trailer : int
  }
[@@deriving sexp_of]

let words s =
  Firmware.fdxb_words
    ~data_block:s.s_data_block
    ~animal:s.s_animal
    ~reserved:s.s_reserved
    ~trailer:s.s_trailer
    ~country:s.s_country
    ~id:s.s_id
    ()
;;

let tag ?(data_block = false) ?(animal = true) ?(reserved = 0) ?(trailer = 0) country id =
  { s_id = id; s_country = country; s_data_block = data_block; s_reserved = reserved; s_animal = animal; s_trailer = trailer }
;;

(* What the line should carry: the telegrams back to back from bit 0. *)
let expect_line sent =
  Ok
    (List.mapi sent ~f:(fun k s ->
       { at = 128 * k
       ; id = s.s_id
       ; country = s.s_country
       ; data_block = s.s_data_block
       ; reserved = s.s_reserved
       ; animal = s.s_animal
       ; trailer = s.s_trailer
       ; crc_ok = true
       }))
;;

(* What the reader should hand the host: each telegram's eleven bytes
   and 0xFFFF. *)
let expect_reader sent = List.concat_map sent ~f:(fun s -> words s @ [ 0xFFFF ])

type run =
  { line : (telegram list, string) Result.t
  ; exact : bool
  ; reader : int list
  }
[@@deriving sexp_of, equal]

(* The three threads for [ticks], [clkdiv] clocks a tick: the tag given
   [sent], the reader on the tag's pin; or, with [outside], the reader
   alone on a line played here (its level at each tick). *)
let run ?(source = Firmware.fdxb) ?(clkdiv = 1) ?outside ~ticks sent =
  let label = Asm.label source in
  let config role =
    let c = Firmware.fdxb_config ~clkdiv role in
    match role with
    | `Tag -> { c with start = label "tag" }
    | `Line -> { c with start = label "line"; timeout_vector = label "lost" }
    | `Frame -> { c with start = label "frame" }
  in
  let program = Asm.assemble source in
  let m =
    Isa.create_separate
      ~programs:[| program; program; program |]
      ~pin_modes:
        (Array.init Isa.num_pins ~f:(fun i ->
           if i = 0 && Option.is_none outside then Isa.Pin_mode.Push_pull else Input))
      ~threads:[ config `Line; config `Frame; config `Tag ]
  in
  Isa.set_chain m true;
  let pending = Queue.of_list (List.concat_map sent ~f:words) in
  let got = Queue.create () in
  let line = Array.create ~len:ticks false in
  for c = 0 to (ticks * clkdiv) - 1 do
    (match Queue.peek pending with
     | Some v -> if Isa.push_tx m ~thread:2 v then ignore (Queue.dequeue pending : int option)
     | None -> ());
    let inputs =
      match outside with
      | Some f -> Bool.to_int (f (c / clkdiv))
      | None -> 0
    in
    Isa.step m ~inputs;
    (* The pin is high until the tag's first instruction: on a board it is
       an input until then, and the line rests low. *)
    if c % clkdiv = 0 then line.(c / clkdiv) <- c > 0 && Isa.lines m ~inputs land 1 = 1;
    Option.iter (Isa.pop_rx m ~thread:1) ~f:(Queue.enqueue got)
  done;
  let bits, exact = line_bits line in
  { line = Result.bind bits ~f:telegrams; exact; reader = Queue.to_list got }
;;

let ticks_for sent = ((List.length sent * 128) + 4) * bit_ticks

let problems sent r =
  List.filter_opt
    [ Option.some_if
        (not ([%equal: (telegram list, string) Result.t] r.line (expect_line sent)))
        "the line"
    ; Option.some_if (not r.exact) "an edge not 19 or 38 ticks after the one before"
    ; Option.some_if (not ([%equal: int list] r.reader (expect_reader sent))) "the reader"
    ]
;;

(* A cat in France, a dog in the United Kingdom, and a manufacturer's
   tag with the data block flag set and a trailer. *)
let session =
  [ tag 250 269_500_001_234
  ; tag 826 98_100_000_123
  ; tag ~data_block:true ~reserved:0x2A5 ~trailer:0x123456 985 1
  ]
;;

let show_line r =
  (match r.line with
   | Ok ts ->
     List.iter ts ~f:(fun t ->
       printf
         "bit %4d: %03d %012d%s%s reserved %04x trailer %06x CRC %s\n"
         t.at
         t.country
         t.id
         (if t.animal then " animal" else "")
         (if t.data_block then " data" else "")
         t.reserved
         t.trailer
         (if t.crc_ok then "good" else "WRONG"))
   | Error e -> print_endline e);
  printf "exact: %b\n" r.exact;
  print_endline (String.concat ~sep:" " (List.map r.reader ~f:(sprintf "%02x")))
;;

let%test_unit "program: 174 words" = [%test_result: int] (Array.length (Asm.assemble Firmware.fdxb)) ~expect:174

let%test_unit "the driver's addresses" =
  [%test_result: int * int * int * int]
    (Firmware.fdxb_tag, Firmware.fdxb_line, Firmware.fdxb_lost, Firmware.fdxb_frame)
    ~expect:(0, 64, 71, 128)
;;

(* The check value of the CRC called CRC-16/KERMIT, the same polynomial,
   start and order: 0x2189 for the bytes of "123456789", each least
   significant bit first. *)
let%test_unit "the CRC, against a published check value" =
  [%test_result: int]
    (crc_ccitt (List.concat_map (String.to_list "123456789") ~f:(fun c -> List.init 8 ~f:(fun j -> (Char.to_int c lsr j) land 1))))
    ~expect:0x2189
;;

let%test_unit "the words of a telegram" =
  [%test_result: int list]
    (Firmware.fdxb_words ~data_block:true ~reserved:0x3FFF ~trailer:0xABCDEF ~country:0x3FF ~id:((1 lsl 38) - 1) ())
    ~expect:[ 0xFF; 0xFF; 0xFF; 0xFF; 0xFF; 0xFF; 0xFF; 0xFF; 0xEF; 0xCD; 0xAB ];
  [%test_result: int list]
    (Firmware.fdxb_words ~animal:false ~country:1 ~id:0 ())
    ~expect:[ 0; 0; 0; 0; 0x40; 0; 0; 0; 0; 0; 0 ]
;;

let%expect_test "three telegrams, read on the line and by the reader, at 1 and 3 clocks a tick" =
  List.iter [ 1; 3 ] ~f:(fun clkdiv ->
    [%test_result: string list] (problems session (run ~clkdiv ~ticks:(ticks_for session) session)) ~expect:[]);
  show_line (run ~ticks:(ticks_for session) session);
  [%expect {|
    bit    0: 250 269500001234 animal reserved 0000 trailer 000000 CRC good
    bit  128: 826 098100000123 animal reserved 0000 trailer 000000 CRC good
    bit  256: 985 000000000001 animal data reserved 02a5 trailer 123456 CRC good
    exact: true
    d2 ab 73 bf be 3e 00 80 00 00 00 ffff 7b 35 37 d7 96 ce 00 80 00 00 00 ffff 01 00 00 00 40 f6 4b 85 56 34 12 ffff
    |}]
;;

let gen_tag =
  let open Quickcheck.Generator.Let_syntax in
  let%map id = Int.gen_incl 0 ((1 lsl 38) - 1)
  and country = Int.gen_incl 0 1023
  and data_block = Bool.quickcheck_generator
  and animal = Bool.quickcheck_generator
  and reserved = Int.gen_incl 0 ((1 lsl 14) - 1)
  and trailer = Int.gen_incl 0 ((1 lsl 24) - 1) in
  tag ~data_block ~animal ~reserved ~trailer country id
;;

let%test_unit "random telegrams" =
  Quickcheck.test
    (Quickcheck.Generator.list_with_length 3 gen_tag)
    ~trials:20
    ~sexp_of:[%sexp_of: sent list]
    ~f:(fun sent -> [%test_result: string list] (problems sent (run ~ticks:(ticks_for sent) sent)) ~expect:[])
;;

(* A tag played here: [bits] from tick [t0], a bit of [period] ticks,
   the line at [from] before the first edge and resting after the last
   bit at the level it ends at. *)
let played ~from ~t0 ~period bits =
  let n = List.length bits in
  let bits = Array.of_list bits in
  (* the level after each bit's first edge, and at its end *)
  let start = Array.create ~len:n false in
  let finish k = if bits.(k) = 0 then not start.(k) else start.(k) in
  for k = 0 to n - 1 do
    start.(k) <- not (if k = 0 then from else finish (k - 1))
  done;
  let level t =
    let x = Float.of_int (t - t0) /. period in
    if Float.( < ) x 0.
    then from
    else (
      let k = Float.iround_down_exn x in
      if k >= n
      then finish (n - 1)
      else if bits.(k) = 0 && Float.( >= ) (x -. Float.of_int k) 0.5
      then not start.(k)
      else start.(k))
  in
  level, finish (n - 1)
;;

(* A telegram's 128 bits. *)
let telegram_bits s =
  let bytes = words s in
  let code = List.concat_map (List.take bytes 8) ~f:(fun b -> List.init 8 ~f:(fun j -> (b lsr j) land 1)) in
  let crc = crc_ccitt code in
  let blocks = List.take bytes 8 @ [ crc land 0xFF; crc lsr 8 ] @ List.drop bytes 8 in
  List.init 10 ~f:(fun _ -> 0)
  @ [ 1 ]
  @ List.concat_map blocks ~f:(fun b -> List.init 8 ~f:(fun j -> (b lsr j) land 1) @ [ 1 ])
;;

(* The reader alone. Bursts, each (period of a bit in ticks, bits), with
   the line resting 200 ticks between them: a good telegram; one with a
   CRC bit turned over; one whose control bit after block 3 is 0; a
   header of nine 0s and a good telegram's blocks; a telegram cut short
   in block 5; then good telegrams 5% slow and 5% fast. *)
let outside_bursts =
  let a = List.nth_exn session 0
  and b = List.nth_exn session 1
  and c = List.nth_exn session 2 in
  let flip k bits = List.mapi bits ~f:(fun i x -> if i = k then 1 - x else x) in
  [ 38., telegram_bits a
  ; 38., flip (11 + (9 * 8) + 2) (telegram_bits b)
  ; 38., flip (11 + (9 * 3) + 8) (telegram_bits c)
  ; 38., List.drop (telegram_bits a) 1
  ; 38., List.take (telegram_bits b) (11 + (9 * 5) + 4)
  ; 38. *. 1.05, telegram_bits c
  ; 38. /. 1.05, telegram_bits b
  ]
;;

let outside_reader ?source () =
  (* each burst from the level the one before rests at *)
  let (ticks, _), parts =
    List.fold_map outside_bursts ~init:(100, false) ~f:(fun (t0, from) (period, bits) ->
      let level, rest = played ~from ~t0 ~period bits in
      (t0 + Float.iround_up_exn (period *. Float.of_int (List.length bits)) + 200, rest), (t0, level))
  in
  let outside t =
    match List.last (List.filter parts ~f:(fun (t0, _) -> t >= t0)) with
    | Some (_, level) -> level t
    | None -> false
  in
  (run ?source ~outside ~ticks:(ticks + 200) []).reader
;;

(* What it should hand the host: [a]'s bytes and 0xFFFF; [b]'s code and
   0xFFFE (its CRC is wrong); [c]'s first three blocks and 0xFFFE; nothing
   for the header of nine 0s; [b]'s first five blocks and 0xFFFE; [c] and
   [b] whole. *)
let outside_expect =
  let w k = words (List.nth_exn session k) in
  w 0
  @ [ 0xFFFF ]
  @ List.take (w 1) 8
  @ [ 0xFFFE ]
  @ List.take (w 2) 3
  @ [ 0xFFFE ]
  @ List.take (w 1) 5
  @ [ 0xFFFE ]
  @ w 2
  @ [ 0xFFFF ]
  @ w 1
  @ [ 0xFFFF ]
;;

let%expect_test "the reader alone, against a tag played here" =
  let got = outside_reader () in
  print_endline (String.concat ~sep:" " (List.map got ~f:(sprintf "%02x")));
  [%test_result: int list] got ~expect:outside_expect;
  [%expect {| d2 ab 73 bf be 3e 00 80 00 00 00 ffff 7b 35 37 d7 96 ce 00 80 fffe 01 00 00 fffe 7b 35 37 d7 96 fffe 01 00 00 00 40 f6 4b 85 56 34 12 ffff 7b 35 37 d7 96 ce 00 80 00 00 00 ffff |}]
;;

let%expect_test "planted bugs" =
  let good = Firmware.fdxb in
  let caught source =
    (not (List.is_empty (problems session (run ~source ~ticks:(ticks_for session) session))))
    || not ([%equal: int list] (outside_reader ~source ()) outside_expect)
  in
  let fw ~pattern ~with_ =
    let s = String.substr_replace_first good ~pattern ~with_ in
    assert (not (String.equal s good));
    s
  in
  printf "the program as it is: %s\n" (if caught good then "WRONG" else "right");
  List.iter
    [ "a header 0 a tick long", fw ~pattern:"mov pins, x [15]        ; 0..15: its first edge" ~with_:"mov pins, x [15]        ; 0..15: its first edge\n        nop"
    ; "nine 0s in the header", fw ~pattern:"set y, 9 [15]" ~with_:"set y, 8 [15]"
    ; "twelve blocks", fw ~pattern:"set y, 12 [15]" ~with_:"set y, 11 [15]"
    ; "a 1 with an edge in its middle", fw ~pattern:"jmp !x dz               ; 15" ~with_:"jmp dz                  ; 15"
    ; "the CRC not started again", fw ~pattern:"mov crc, null           ; 3: the CRC from 0" ~with_:"nop                     ; 3"
    ; "the CRC read again for its high byte", fw ~pattern:"mov osr, osr [15]" ~with_:"mov osr, crc [15]"
    ; "the CRC sent two blocks late", fw ~pattern:"c1:     set x, 4" ~with_:"c1:     set x, 2"
    ; ( "looked at before the middle after a fall"
      , fw ~pattern:"at0:    set y, 0 [15]" ~with_:"at0:    set y, 0 [3] " )
    ; "the line lost passed on as a 0", fw ~pattern:"lost:   set x, 2" ~with_:"lost:   set x, 0"
    ; "a 0 passed on as a 1", fw ~pattern:"lzero:  in null, 16" ~with_:"lzero:  in y, 16   "
    ; "nine 0s taken for a header", fw ~pattern:"frame:  set y, 10" ~with_:"frame:  set y, 9 "
    ; "the CRC not checked", fw ~pattern:"jmp !x fcrc" ~with_:"jmp fcrc   "
    ; "a control bit of 0 taken", fw ~pattern:"jmp !x bad              ; a 0" ~with_:"nop                     ; a 0"
    ; "the CRC's bytes handed to the host", fw ~pattern:"mov isr, null           ; block 8" ~with_:"push                    ; block 8"
    ; "the line lost in a block not noticed", fw ~pattern:"jmp !x fok" ~with_:"jmp fok   "
    ]
    ~f:(fun (name, source) -> printf "%-42s %s\n" name (if caught source then "caught" else "MISSED"));
  [%expect {|
    the program as it is: right
    a header 0 a tick long                     caught
    nine 0s in the header                      caught
    twelve blocks                              caught
    a 1 with an edge in its middle             caught
    the CRC not started again                  caught
    the CRC read again for its high byte       caught
    the CRC sent two blocks late               caught
    looked at before the middle after a fall   caught
    the line lost passed on as a 0             caught
    a 0 passed on as a 1                       caught
    nine 0s taken for a header                 caught
    the CRC not checked                        caught
    a control bit of 0 taken                   caught
    the CRC's bytes handed to the host         caught
    the line lost in a block not noticed       caught
    |}]
;;
