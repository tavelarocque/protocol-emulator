(* The RC-MM transmitter ([Firmware.rc_mm]) against a receiver written here
   from RC-MM as it is described in public (SB-Projects' page among
   others): a 36 kHz carrier lit a quarter of each period; a header of 15
   periods lit and 10 dark; then the bits two at a time, most significant
   first, each pair 6 periods lit and 10, 16, 22 or 28 dark for 00, 01, 10
   and 11; a last mark of 6 periods; 12, 24 or 32 bits. The LED is read a
   tick at a time (a quarter of a period): every mark must be whole
   periods, lit one tick in four, and every mark and space exactly its
   length. Frames of one length must start 1000 periods (27.778 ms) apart,
   the 36 frames a second the description allows at most. The cocotb test
   runs the same firmware on the RTL with IRMP (sigrok's ir_irmp) reading
   what a receiver module makes of the LED. *)

open! Core
module Isa = Pe_model.Isa
module Asm = Pe_model.Asm
module Firmware = Pe_model.Firmware

let period = 4 (* ticks *)
let frame_period = 4000 (* 1000 periods, 27.778 ms *)

(* The LED, tick by tick (CLKDIV 1: a step of the model is a tick), while
   [words] are sent, each as soon as the FIFO has room. *)
let led ?(source = Firmware.rc_mm) ~ticks words =
  let m =
    Isa.create
      ~program:(Asm.assemble source)
      ~pin_modes:(Array.init Isa.num_pins ~f:(fun i -> if i = 0 then Isa.Pin_mode.Push_pull else Input))
      ~threads:[ { (Firmware.rc_mm_config ~clkdiv:1) with timeout_vector = Asm.label source "fill" } ]
  in
  let pending = Queue.of_list words in
  Array.init ticks ~f:(fun _ ->
    (match Queue.peek pending with
     | Some v -> if Isa.push_tx m ~thread:0 v then ignore (Queue.dequeue pending : int option)
     | None -> ());
    Isa.step m ~inputs:0;
    Isa.lines m ~inputs:0 land 1 = 1)
;;

type frame =
  { start : int (* the tick the header's mark begins *)
  ; bits : int
  ; value : int
  }
[@@deriving sexp_of, equal, compare]

(* The receiver: marks (in periods) and the spaces after them, then the
   frames, and any error found. *)
let receive trace =
  let errors = ref [] in
  let error s = if not (List.mem !errors s ~equal:String.equal) then errors := s :: !errors in
  let n = Array.length trace in
  let rises = List.filter (List.range 1 n) ~f:(fun i -> trace.(i) && not trace.(i - 1)) in
  List.iter rises ~f:(fun r -> if r + 1 < n && trace.(r + 1) then error "lit for more than a quarter period");
  let marks = List.group rises ~break:(fun a b -> b - a > period) in
  List.iter marks ~f:(fun g ->
    List.iter (List.zip_exn (List.drop_last_exn g) (List.tl_exn g)) ~f:(fun (a, b) ->
      if b - a <> period then error (sprintf "a carrier period of %d ticks" (b - a))));
  (* (start, periods lit, periods dark after; None: the last, or longer
     than any space in a frame) *)
  let runs =
    List.mapi marks ~f:(fun i g ->
      let first = List.hd_exn g in
      let stop = List.last_exn g + period in
      let lit = (stop - first) / period in
      match List.nth marks (i + 1) with
      | Some next ->
        let dark = List.hd_exn next - stop in
        if dark % period <> 0 then error (sprintf "a space of %d ticks" dark);
        first, lit, if dark > 28 * period then None else Some (dark / period)
      | None -> first, lit, None)
  in
  let frames = ref [] in
  let rec frame = function
    | [] -> ()
    | (start, 15, Some 10) :: rest ->
      let rec pairs acc = function
        | (_, 6, Some d) :: rest when d >= 10 && d <= 28 && (d - 10) % 6 = 0 -> pairs (((d - 10) / 6) :: acc) rest
        | (_, 6, None) :: rest -> Some (List.rev acc), rest
        | rest -> None, rest
      in
      (match pairs [] rest with
       | Some ps, rest ->
         let bits = 2 * List.length ps in
         if bits = 12 || bits = 24 || bits = 32
         then frames := { start; bits; value = List.fold ps ~init:0 ~f:(fun v p -> (v lsl 2) lor p) } :: !frames
         else error (sprintf "a frame of %d bits" bits);
         frame rest
       | None, rest ->
         error "a pair that is not RC-MM's";
         frame rest)
    | (start, lit, dark) :: rest ->
      error (sprintf !"not a header at tick %d: %d lit, %{sexp:int option} dark" start lit dark);
      frame rest
  in
  frame runs;
  List.rev !frames, List.rev !errors
;;

let words frames = List.concat_map frames ~f:(fun (bits, value) -> Firmware.rc_mm_words ~bits value)

(* When each frame should start: the first after the 34-period turns for
   the pairs it leaves out of 16 and 11 ticks of the program's own; each
   next a frame period after the one before, less 34 periods for each pair
   it has fewer than the one before. *)
let expected frames =
  let pre bits = 11 + (136 * (16 - (bits / 2))) in
  let _, l =
    List.fold frames ~init:(None, []) ~f:(fun (last, acc) (bits, value) ->
      let start =
        match last with
        | None -> pre bits
        | Some (s, b) -> s + frame_period - pre b + pre bits
      in
      Some (start, bits), { start; bits; value } :: acc)
  in
  List.rev l
;;

let result ?source frames =
  receive (led ?source ~ticks:((List.length frames * frame_period) + 2000) (words frames))
;;

(* A 12-bit keyboard code (mode 10, address 01, data 0xA5), a 24-bit OEM
   code (000011, customer 100000, payload 0x123), a 32-bit one, the same
   32 bits again (repeated, 1000 periods apart), and one with every pair
   00 and every pair 11. *)
let frames =
  [ 12, 0x9A5
  ; 24, 0x0E0123
  ; 32, 0x8E0A1234
  ; 32, 0x8E0A1234
  ; 12, 0x000
  ; 24, 0xFFFFFF
  ]
;;

let%test_unit "program: 78 instructions, and a nop that fills page 0" =
  [%test_result: int] (Array.length (Asm.assemble Firmware.rc_mm)) ~expect:79

(* host/misc_protocols.py's RcMmTx.FILL *)
let%test_unit "the timeout vector is fill, word 6" =
  [%test_result: int list] [ Firmware.rc_mm_fill; Asm.label Firmware.rc_mm "fill" ] ~expect:[ 6; 6 ]
;;

let%expect_test "six frames: the words, the frames, their times" =
  printf "words: %s\n" (String.concat ~sep:" " (List.map (words frames) ~f:(sprintf "%04x")));
  let got, errors = result frames in
  List.iter got ~f:(fun f -> printf "%7d  %d bits  %0*x\n" f.start f.bits (f.bits / 4) f.value);
  printf !"errors: %{sexp:string list}\n" errors;
  [%test_result: frame list] got ~expect:(expected frames);
  [%expect {|
    words: 000c 9a50 0018 0e01 2300 0020 8e0a 1234 0020 8e0a 1234 000c 0000 0018 ffff ff00
       1371  12 bits  9a5
       4555  24 bits  0e0123
       8011  32 bits  8e0a1234
      12011  32 bits  8e0a1234
      17371  12 bits  000
      20555  24 bits  ffffff
    errors: ()
    |}]
;;

let%test_unit "random frames of 12, 24 and 32 bits" =
  Quickcheck.test
    (Quickcheck.Generator.list_with_length
       3
       (let open Quickcheck.Generator.Let_syntax in
        let%bind bits = Quickcheck.Generator.of_list [ 12; 24; 32 ] in
        let%map value = Int.gen_incl 0 ((1 lsl bits) - 1) in
        bits, value))
    ~trials:20
    ~sexp_of:[%sexp_of: (int * int) list]
    ~f:(fun fs -> [%test_result: frame list * string list] (result fs) ~expect:(expected fs, []))
;;

let%expect_test "planted bugs" =
  let some = [ 12, 0x9A5; 32, 0x8E0A1234; 24, 0xFFFFFF ] in
  let caught source = not ([%equal: frame list * string list] (result ~source some) (expected some, [])) in
  let fw ~pattern ~with_ =
    let s = String.substr_replace_first Firmware.rc_mm ~pattern ~with_ in
    assert (not (String.equal s Firmware.rc_mm));
    s
  in
  printf "the program as it is: %s\n" (if caught Firmware.rc_mm then "WRONG" else "right");
  List.iter
    [ "a header of 14 periods", fw ~pattern:"set x, 14           side 0" ~with_:"set x, 13           side 0"
    ; "the header's space a tick short", fw ~pattern:"set x, 6            side 0 [1]" ~with_:"set x, 6            side 0 [0]"
    ; "the carrier lit half of each period", fw ~pattern:"m3:     nop                 side 1" ~with_:"m3:     nop                 side 1 [1]"
    ; "a 01 sent as 00", fw ~pattern:"d1:     jmp !x p1" ~with_:"d1:     jmp !x p0"
    ; "an 11's space a period long", fw ~pattern:"set x, 11           side 0 [3]" ~with_:"set x, 12           side 0 [3]"
    ; "no last mark", fw ~pattern:"lm:     nop                 side 1" ~with_:"lm:     nop                 side 0"
    ; "a 00 owes the period two units", fw ~pattern:"j0:     jmp y-- i0" ~with_:"j0:     jmp i0     "
    ; "the 24-bit frame's second word never taken", fw ~pattern:"jmp !osre have      side 0" ~with_:"jmp have            side 0"
    ; "the turns before a frame a tick long", fw ~pattern:"skip:   in null, 1          side 0" ~with_:"skip:   in null, 1          side 0 [1]"
    ; "the length taken as it is: never starts", fw ~pattern:"jmp y-- y1          side 0" ~with_:"jmp y1              side 0"
    ]
    ~f:(fun (name, source) -> printf "%-44s %s\n" name (if caught source then "caught" else "MISSED"));
  [%expect {|
    the program as it is: right
    a header of 14 periods                       caught
    the header's space a tick short              caught
    the carrier lit half of each period          caught
    a 01 sent as 00                              caught
    an 11's space a period long                  caught
    no last mark                                 caught
    a 00 owes the period two units               caught
    the 24-bit frame's second word never taken   caught
    the turns before a frame a tick long         caught
    the length taken as it is: never starts      caught
    |}]
;;
