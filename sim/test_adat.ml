(* The ADAT transmitter ([Firmware.adat_frame] on thread 0 building the
   frames, [Firmware.adat_line] on thread 1 putting them on the line)
   against a reader written here from the published descriptions of the
   format, as a receiver reads the stream: NRZI, a 1 where the line turns
   over and a 0 where it does not, so the time between two edges must be
   a whole number of bits, the first a 1 and the rest 0s; ten 0s and a 1
   are the sync, and nowhere else are there more than four 0s in a row;
   after the sync's 1 come the four user bits, then a 1 before every four
   bits, 48 nibbles (eight channels of six, most significant first), and
   the frame's last bit, a 1, is followed by the next sync's ten 0s: 256
   bits from sync to sync. A frame counts once that last 1 has been sent.
   The cocotb test runs the same firmware on the RTL, read by an ADAT
   decoder for sigrok that this project did not write. *)

open! Core
module Isa = Pe_model.Isa
module Asm = Pe_model.Asm
module Firmware = Pe_model.Firmware

type frame =
  { user : int
  ; samples : int list
  }
[@@deriving sexp_of, equal, compare]

(* The bits from the line, sampled once a cycle, [bit] samples to a bit:
   from the first edge after the line was first low, a 1 at each edge and
   a 0 for each bit between two. *)
let bits ~bit (line : bool array) =
  let n = Array.length line in
  match Array.findi line ~f:(fun _ v -> not v) with
  | None -> Error "the line never low"
  | Some (l, _) ->
    let edges = List.filter (List.range (l + 1) n) ~f:(fun t -> Bool.( <> ) line.(t) line.(t - 1)) in
    (match edges with
     | [] -> Error "no edge"
     | first :: _ ->
       let gaps = List.map (List.zip_exn (List.drop_last_exn edges) (List.tl_exn edges)) ~f:(fun (a, b) -> b - a) in
       (match List.findi gaps ~f:(fun _ g -> g % bit <> 0) with
        | Some (k, g) -> Error (sprintf "edges %d samples apart after the %dth, from %d" g k first)
        | None -> Ok (List.concat_map gaps ~f:(fun g -> 1 :: List.init ((g / bit) - 1) ~f:(fun _ -> 0)) @ [ 1 ])))
;;

(* The frames. The stream starts with a 1, the end of the frame before
   the first, and then a sync; each frame runs from the first of its
   sync's 0s to its last 1. A frame the line stopped inside is not one. *)
let frames bits =
  let a = Array.of_list bits in
  let n = Array.length a in
  let field i k = List.fold (List.range i (i + k)) ~init:0 ~f:(fun v j -> (v lsl 1) lor a.(j)) in
  let rec runs i run =
    if i >= n
    then Ok ()
    else if a.(i) = 0
    then runs (i + 1) (run + 1)
    else if run > 4 && run <> 10
    then Error (sprintf "%d 0s in a row before bit %d" run i)
    else runs (i + 1) 0
  in
  let rec go i acc =
    if i + 256 > n
    then Ok (List.rev acc)
    else if field i 11 <> 1
    then Error (sprintf "no sync at bit %d" i)
    else (
      let groups = List.init 48 ~f:(fun g -> i + 15 + (5 * g)) in
      match List.find groups ~f:(fun p -> a.(p) <> 1) with
      | Some p -> Error (sprintf "a 0 where the 1 before a nibble belongs, bit %d" p)
      | None when a.(i + 255) <> 1 -> Error (sprintf "a frame not ended by a 1, bit %d" (i + 255))
      | None ->
        let samples =
          List.map groups ~f:(fun p -> field (p + 1) 4)
          |> List.chunks_of ~length:6
          |> List.map ~f:(List.fold ~init:0 ~f:(fun v x -> (v lsl 4) lor x))
        in
        go (i + 256) ({ user = field (i + 11) 4; samples } :: acc))
  in
  if n = 0 || a.(0) <> 1
  then Error "the stream does not start with a 1"
  else Result.bind (runs 0 0) ~f:(fun () -> go 1 [])
;;

(* A frame after the ones asked for, so that the last of those is ended
   by its 1: the line stops inside this one, where the host's words end. *)
let silence = { user = 0; samples = List.init 8 ~f:(fun _ -> 0) }

(* The chip sending [frames], thread 1 at [clkdiv], the host keeping
   thread 0's FIFO full: the line, cycle by cycle, and the samples to a
   bit. *)
let line
  ?(frame = Firmware.adat_frame)
  ?(line = Firmware.adat_line)
  ?(config = Firmware.adat_frame_config)
  ?(line_config = Firmware.adat_line_config)
  ?(clkdiv = 1)
  frames
  =
  let m =
    Isa.create_separate
      ~programs:[| Asm.assemble frame; Asm.assemble line |]
      ~pin_modes:(Array.init Isa.num_pins ~f:(fun i -> if i = 0 then Isa.Pin_mode.Push_pull else Input))
      ~threads:[ config; line_config ~clkdiv ]
  in
  Isa.set_chain m true;
  let words = Firmware.adat_words (List.map (frames @ [ silence ]) ~f:(fun f -> f.user, f.samples)) in
  let pending = Queue.of_list words in
  let cycles = ((List.length frames + 2) * 256 * 5 * clkdiv) + 400 in
  let line = Array.create ~len:cycles true in
  for t = 0 to cycles - 1 do
    (match Queue.peek pending with
     | Some v -> if Isa.push_tx m ~thread:0 v then ignore (Queue.dequeue pending : int option)
     | None -> ());
    Isa.step m ~inputs:0;
    line.(t) <- Isa.lines m ~inputs:0 land 1 = 1
  done;
  5 * clkdiv, line
;;

let run ?frame ?line:l ?config ?line_config ?clkdiv fs =
  let bit, samples = line ?frame ?line:l ?config ?line_config ?clkdiv fs in
  Result.bind (bits ~bit samples) ~f:frames
;;

(* Three frames: the extremes of a 24-bit sample, every nibble value,
   runs of four 0s, and each user bit. *)
let known =
  [ { user = 0b0001
    ; samples = [ 0x000000; 0x7FFFFF; 0x800000; 0xFFFFFF; 0x123456; 0xABCDEF; 0x000001; 0x555555 ]
    }
  ; { user = 0b1010; samples = List.init 8 ~f:(fun i -> (i + 1) * 0x111111) }
  ; { user = 0b1111
    ; samples = [ 0xF00000; 0x0F0000; 0x00F000; 0x000F00; 0x0000F0; 0x00000F; 0xFEDCBA; 0x010203 ]
    }
  ]
;;

let%test_unit "programs: 63 and 5 words" =
  [%test_result: int list]
    [ Array.length (Asm.assemble Firmware.adat_frame); Array.length (Asm.assemble Firmware.adat_line) ]
    ~expect:[ 63; 5 ]
;;

let%test_unit "the reader: a frame of 0s by hand" =
  (* 1, ten 0s, 1, user 0000, then 48 times 1 0000, then the next 1. *)
  let frame = [ 1 ] @ List.init 10 ~f:(fun _ -> 0) @ [ 1; 0; 0; 0; 0 ] @ List.concat (List.init 48 ~f:(fun _ -> [ 1; 0; 0; 0; 0 ])) in
  [%test_result: (frame list, string) Result.t] (frames (frame @ [ 1 ])) ~expect:(Ok [ silence ]);
  [%test_result: (frame list, string) Result.t] (frames frame) ~expect:(Ok []);
  [%test_result: bool] (Result.is_error (frames (frame @ [ 1; 0; 0; 0; 0; 0 ] @ frame))) ~expect:true
;;

let%expect_test "three frames, a bit of 5 ticks at 1, 2 and 5 clocks a tick" =
  List.iter [ 1; 2; 5 ] ~f:(fun clkdiv ->
    [%test_result: (frame list, string) Result.t] (run ~clkdiv known) ~expect:(Ok known));
  (match run known with
   | Error e -> print_endline e
   | Ok fs ->
     List.iter fs ~f:(fun f ->
       printf "user %s:" (String.init 4 ~f:(fun k -> if f.user land (8 lsr k) <> 0 then '1' else '0'));
       List.iter f.samples ~f:(printf " %06X");
       print_endline ""));
  [%expect {|
    user 0001: 000000 7FFFFF 800000 FFFFFF 123456 ABCDEF 000001 555555
    user 1010: 111111 222222 333333 444444 555555 666666 777777 888888
    user 1111: F00000 0F0000 00F000 000F00 0000F0 00000F FEDCBA 010203
    |}]
;;

let%test_unit "the line changes only on a bit's first tick, 5 ticks a bit" =
  let bit, l = line ~clkdiv:3 known in
  let low = fst (Option.value_exn (Array.findi l ~f:(fun _ v -> not v))) in
  let edges = List.filter (List.range (low + 1) (Array.length l)) ~f:(fun t -> Bool.( <> ) l.(t) l.(t - 1)) in
  let first = List.hd_exn edges in
  [%test_result: int list] (List.filter edges ~f:(fun t -> (t - first) % bit <> 0)) ~expect:[];
  (* Three frames, then the frame of silence up to its last nibble's 1:
     the host's words end there. *)
  [%test_result: int] ((List.last_exn edges - first) / bit) ~expect:((3 * 256) + 251)
;;

let%test_unit "random frames" =
  let gen =
    let open Quickcheck.Generator.Let_syntax in
    let%bind user = Int.gen_incl 0 15 in
    let%map samples = List.gen_with_length 8 (Int.gen_incl 0 0xFFFFFF) in
    { user; samples }
  in
  Quickcheck.test
    (List.gen_with_length 3 gen)
    ~trials:20
    ~sexp_of:[%sexp_of: frame list]
    ~f:(fun fs -> [%test_result: (frame list, string) Result.t] (run fs) ~expect:(Ok fs))
;;

let%expect_test "planted bugs" =
  let caught ?frame ?line ?config ?line_config () =
    not ([%equal: (frame list, string) Result.t] (run ?frame ?line ?config ?line_config known) (Ok known))
  in
  let fw good ~pattern ~with_ =
    let s = String.substr_replace_first good ~pattern ~with_ in
    assert (not (String.equal s good));
    s
  in
  let f = fw Firmware.adat_frame
  and l = fw Firmware.adat_line in
  let c = Firmware.adat_frame_config in
  printf "the programs as they are: %s\n" (if caught () then "WRONG" else "right");
  List.iter
    [ "a sync of nine 0s", caught ~frame:(f ~pattern:"in null, 10" ~with_:"in null, 9") ()
    ; "no 1 after the sync", caught ~frame:(f ~pattern:"        in x, 1                 ; its 1\n" ~with_:"") ()
    ; "the user bits never sent", caught ~frame:(f ~pattern:"; the user bits\n        in y, 4" ~with_:"; the user bits\n        in null, 4") ()
    ; "X even: 0s before the nibbles", caught ~frame:(f ~pattern:"set x, 5" ~with_:"set x, 4") ()
    ; "two blocks of 80 bits", caught ~frame:(f ~pattern:"set x, 5" ~with_:"set x, 3") ()
    ; "one decrement a block", caught ~frame:(f ~pattern:"jmp x-- dec" ~with_:"jmp dec") ()
    ; "a nibble across a word's end whole", caught ~frame:(f ~pattern:"        out y, 1\n        in y, 1                 ; 31: a word\n        out y, 3\n        in y, 3" ~with_:"        out y, 4\n        in y, 4") ()
    ; "a split nibble split 1 and 3", caught ~frame:(f ~pattern:"        out y, 3\n        in y, 3                 ; 61-63: a word\n        out y, 1\n        in y, 1" ~with_:"        out y, 1\n        in y, 1\n        out y, 3\n        in y, 3") ()
    ; "a nibble from X", caught ~frame:(f ~pattern:"in y, 4                 ; 36-39" ~with_:"in x, 4                 ; 36-39") ()
    ; "the frame built LSB first", caught ~config:{ c with in_msb_first = false } ()
    ; "the host's nibbles LSB first", caught ~config:{ c with out_msb_first = false } ()
    ; "the words sent LSB first", caught ~line_config:(fun ~clkdiv -> { (Firmware.adat_line_config ~clkdiv) with out_msb_first = false }) ()
    ; "NRZ, not NRZI", caught ~line:(l ~pattern:"xor y, x" ~with_:"mov y, x") ()
    ; "a bit of 4 ticks", caught ~line:(l ~pattern:"mov pins, y [1]" ~with_:"mov pins, y") ()
    ; "a bit of 6 ticks", caught ~line:(l ~pattern:"mov pins, y [1]" ~with_:"mov pins, y [2]") ()
    ; "the line not set low first", caught ~line:(l ~pattern:"mov pins, null" ~with_:"nop") ()
    ]
    ~f:(fun (name, c) -> printf "%-38s %s\n" name (if c then "caught" else "MISSED"));
  [%expect {|
    the programs as they are: right
    a sync of nine 0s                      caught
    no 1 after the sync                    caught
    the user bits never sent               caught
    X even: 0s before the nibbles          caught
    two blocks of 80 bits                  caught
    one decrement a block                  caught
    a nibble across a word's end whole     caught
    a split nibble split 1 and 3           caught
    a nibble from X                        caught
    the frame built LSB first              caught
    the host's nibbles LSB first           caught
    the words sent LSB first               caught
    NRZ, not NRZI                          caught
    a bit of 4 ticks                       caught
    a bit of 6 ticks                       caught
    the line not set low first             caught
    |}]
;;
