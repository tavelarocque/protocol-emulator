(* The DCC signal generator ([Firmware.dcc]) against a locomotive decoder's
   reading of the track, written here from NMRA S-9.2 and S-9.2.1: the two
   rails always opposite; the signal cut at every change of the P rail into
   half periods, two equal halves to a bit, a 1 of 55 to 61 us and a 0 of
   95 us or more; a packet found after at least 14 ones, read as bytes
   after 0 start bits up to the 1 that ends it, and good only if the
   exclusive or of all its bytes, the error detection byte included, is 0.
   The cocotb test runs the same firmware on the RTL and the gate netlist,
   read by two DCC decoders for sigrok that this project did not write. *)

open! Core
module Isa = Pe_model.Isa
module Asm = Pe_model.Asm
module Firmware = Pe_model.Firmware

type packet =
  { preamble : int
  ; bytes : int list
  ; good : bool
  }
[@@deriving sexp_of, equal, compare]

(* The half periods on [p] and [n] (one level per microsecond), or an
   error: the rails apart, or a half the standard has no bit for. *)
let halves (p : bool array) (n : bool array) =
  let len = Array.length p in
  match List.find (List.range 0 len) ~f:(fun t -> Bool.equal p.(t) n.(t) && t > 3) with
  | Some t -> Error (sprintf "both rails at the same level at %d us" t)
  | None ->
    (* At reset both outputs are high: the first edge is N's fall. *)
    let edges =
      List.filter (List.range 1 len) ~f:(fun t -> Bool.( <> ) p.(t) p.(t - 1) || Bool.( <> ) n.(t) n.(t - 1))
    in
    Ok (List.map (List.zip_exn (List.drop_last_exn edges) (List.tl_exn edges)) ~f:(fun (a, b) -> b - a))
;;

(* The bits: two equal halves each. *)
let bits halves =
  let rec go acc = function
    | a :: b :: rest when a = b && a >= 55 && a <= 61 -> go (1 :: acc) rest
    | a :: b :: rest when a = b && a >= 95 -> go (0 :: acc) rest
    | [] | [ _ ] -> Ok (List.rev acc)
    | a :: b :: _ -> Error (sprintf "halves of %d and %d us" a b)
  in
  go [] halves
;;

(* The packets in [bits], from each run of 14 ones or more. *)
let packets bits =
  let a = Array.of_list bits in
  let n = Array.length a in
  let rec preamble i k = if i < n && a.(i) = 1 then preamble (i + 1) (k + 1) else i, k in
  let rec bytes i acc =
    (* a 0 start bit and 8 bits, or the 1 that ends the packet *)
    if i >= n
    then None
    else if a.(i) = 1
    then Some (List.rev acc, i)
    else if i + 8 >= n
    then None
    else (
      let b = List.fold (List.range 1 9) ~init:0 ~f:(fun v k -> (v lsl 1) lor a.(i + k)) in
      bytes (i + 9) (b :: acc))
  in
  let rec go i acc =
    let j, k = preamble i 0 in
    if j >= n
    then List.rev acc
    else if k < 14
    then go (j + 1) acc
    else (
      match bytes j [] with
      | None -> List.rev acc
      | Some (bs, e) ->
        let good = List.length bs >= 3 && List.fold bs ~init:0 ~f:( lxor ) = 0 in
        (* the end bit may be the next preamble's first: read from it *)
        go e ({ preamble = k; bytes = bs; good } :: acc))
  in
  go 0 []
;;

(* The chip sending [packets_] (each a list of bytes, the error detection
   byte left out), with a 1 us tick at [clkdiv] clocks; the host keeps the
   FIFO fed, as the station's driver does. *)
let run ?(source = Firmware.dcc) ?(clkdiv = 1) packets_ =
  let m =
    Isa.create
      ~program:(Asm.assemble source)
      ~pin_modes:
        (Array.init Isa.num_pins ~f:(fun i -> if i < 2 then Isa.Pin_mode.Push_pull else Input))
      ~threads:[ Firmware.dcc_config ~clkdiv ]
  in
  let pending = Queue.of_list (List.concat_map packets_ ~f:Firmware.dcc_words) in
  let us = List.sum (module Int) packets_ ~f:(fun p -> 2 * ((17 * 58) + ((List.length p + 1) * 9 * 100))) + 4000 in
  let p = Array.create ~len:us false in
  let n = Array.create ~len:us false in
  for t = 0 to (us * clkdiv) - 1 do
    (match Queue.peek pending with
     | Some v -> if Isa.push_tx m ~thread:0 v then ignore (Queue.dequeue pending : int option)
     | None -> ());
    Isa.step m ~inputs:0;
    if t % clkdiv = 0
    then (
      let l = Isa.lines m ~inputs:0 in
      p.(t / clkdiv) <- l land 1 = 1;
      n.(t / clkdiv) <- l land 2 = 2)
  done;
  Result.bind (halves p n) ~f:bits |> Result.map ~f:packets
;;

let with_check bytes = bytes @ [ List.fold bytes ~init:0 ~f:( lxor ) ]

let expect packets_ =
  Ok (List.map packets_ ~f:(fun bs -> { preamble = 17; bytes = with_check bs; good = true }))
;;

(* The packets the station sends, in order: an idle packet, loco 3 to speed
   step 28 forward, function group one on loco 3, and a long-address loco
   (1234) to 128-step speed 100 forward. *)
let session = [ [ 0xFF; 0x00 ]; [ 0x03; 0x7F ]; [ 0x03; 0x91 ]; [ 0xC4; 0xD2; 0x3F; 0xE5 ] ]

(* The chip stops at the last packet's end bit, waiting for the next byte;
   a reader sees the packets before it. *)
let last_cut l = List.map l ~f:(fun p -> { p with preamble = Int.min p.preamble 17 })

let%test_unit "program: 63 words" = [%test_result: int] (Array.length (Asm.assemble Firmware.dcc)) ~expect:63

let%expect_test "four packets, 1 us ticks at 1 MHz and at 10 MHz" =
  List.iter [ 1; 10 ] ~f:(fun clkdiv ->
    let r = Result.map (run ~clkdiv session) ~f:last_cut in
    [%test_result: (packet list, string) Result.t] r ~expect:(expect session));
  print_s [%sexp (Result.map (run session) ~f:last_cut : (packet list, string) Result.t)];
  [%expect {|
    (Ok
     (((preamble 17) (bytes (255 0 255)) (good true))
      ((preamble 17) (bytes (3 127 124)) (good true))
      ((preamble 17) (bytes (3 145 146)) (good true))
      ((preamble 17) (bytes (196 210 63 229 220)) (good true))))
    |}]
;;

let%test_unit "random packets of 2 to 5 bytes" =
  Quickcheck.test
    (Quickcheck.Generator.list_with_length
       3
       (Int.gen_incl 2 5
        |> Quickcheck.Generator.bind ~f:(fun k -> Quickcheck.Generator.list_with_length k (Int.gen_incl 0 255))))
    ~trials:20
    ~sexp_of:[%sexp_of: int list list]
    ~f:(fun ps -> [%test_result: (packet list, string) Result.t] (Result.map (run ps) ~f:last_cut) ~expect:(expect ps))
;;

let%expect_test "planted bugs" =
  let good = Firmware.dcc in
  let caught source =
    not ([%equal: (packet list, string) Result.t] (Result.map (run ~source session) ~f:last_cut) (expect session))
  in
  let fw ~pattern ~with_ =
    let s = String.substr_replace_first good ~pattern ~with_ in
    assert (not (String.equal s good));
    s
  in
  printf "the program as it is: %s\n" (if caught good then "WRONG" else "right");
  List.iter
    [ "a 1's first half a tick long", fw ~pattern:"o1:     jmp x-- o1 [5]" ~with_:"o1:     jmp x-- o1 [6]"
    ; "a 0's first half 86 us", fw ~pattern:"z1:     jmp x-- z1 [5]" ~with_:"z1:     jmp x-- z1 [4]"
    ; "the N rail not driven", fw ~pattern:"set pins, 2 [14]        ; s0..14\n        set x, 4" ~with_:"set pins, 3 [14]        ; s0..14\n        set x, 4"
    ; "a preamble of 13 ones", fw ~pattern:"start:  set y, 16" ~with_:"start:  set y, 12"
    ; "the next preambles 13 ones", fw ~pattern:"set y, 16 [4]" ~with_:"set y, 12 [4]"
    ; "the exclusive or left out", fw ~pattern:"xor y, x                ; 4" ~with_:"nop                     ; 4"
    ; "seven bits to a byte", fw ~pattern:"set y, 7                ; 6" ~with_:"set y, 6                ; 6"
    ; "no start bit before the checksum", fw ~pattern:"jmp sbc                 ; -1" ~with_:"jmp bdm                 ; -1"
    ; "every byte taken as the last", fw ~pattern:"and x, y                ; -5" ~with_:"nop                     ; -5"
    ]
    ~f:(fun (name, source) -> printf "%-42s %s\n" name (if caught source then "caught" else "MISSED"));
  [%expect {|
    the program as it is: right
    a 1's first half a tick long               caught
    a 0's first half 86 us                     caught
    the N rail not driven                      caught
    a preamble of 13 ones                      caught
    the next preambles 13 ones                 caught
    the exclusive or left out                  caught
    seven bits to a byte                       caught
    no start bit before the checksum           caught
    every byte taken as the last               caught
    |}]
;;
