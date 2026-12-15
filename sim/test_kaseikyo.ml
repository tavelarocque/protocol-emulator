(* The Kaseikyo transmitter ([Firmware.kaseikyo_tx]) against a receiver
   written here from the format as DecodeIR publishes it for Panasonic,
   {37k,432}<1,-1|1,-3>(8,-4,2:8,32:8,D:8,S:8,F:8,(D^S^F):8,1,-173)+, with
   any maker code and the parity nibble of its Kaseikyo entry: a
   carrier lit half of every period, a unit of 16 periods; a leader of 8
   units lit and 4 dark; 48 bits least significant first, a unit lit and
   one dark for a 0 or three for a 1; a stop bit of a unit lit; 173 units
   dark before the next frame. Of the 48 bits the first 16 are the maker
   code, the next 4 the parity nibble (the exclusive-or of the maker
   code's four nibbles), then the device (4), the subdevice (8), the
   function (8) and the check byte (the exclusive-or of bytes 2, 3 and 4).
   The receiver asks every burst and silence to be a whole number of
   units, exactly, as the program claims. The cocotb test runs the same
   firmware on the RTL, read by sigrok's IRMP decoder. *)

open! Core
module Isa = Pe_model.Isa
module Asm = Pe_model.Asm
module Firmware = Pe_model.Firmware

(* The LED, cycle by cycle, for [cycles] cycles while [words] are sent
   with the host keeping the FIFO fed. *)
let led ?(source = Firmware.kaseikyo_tx) ~clkdiv ~cycles words =
  let m =
    Isa.create
      ~program:(Asm.assemble source)
      ~pin_modes:(Array.init Isa.num_pins ~f:(fun i -> if i = 0 then Isa.Pin_mode.Push_pull else Input))
      ~threads:[ Firmware.kaseikyo_tx_config ~clkdiv ]
  in
  let pending = Queue.of_list words in
  Array.init cycles ~f:(fun _ ->
    (match Queue.peek pending with
     | Some v -> if Isa.push_tx m ~thread:0 v then ignore (Queue.dequeue pending : int option)
     | None -> ());
    Isa.step m ~inputs:0xFF;
    Isa.lines m ~inputs:0xFF land 1 = 1)
;;

type frame =
  { start : int (* cycle of the leader's first rise *)
  ; maker : int
  ; device : int
  ; subdevice : int
  ; function_ : int
  ; parity_good : bool
  ; check_good : bool
  }
[@@deriving sexp, equal]

(* The receiver. Bursts first: rises one carrier period apart, the LED lit
   for half of every period; a burst runs from its first rise to a period
   after its last. Then each burst and silence in units, exactly; then the
   frames. The silence after the last burst runs to the end of the trace
   and is not counted. *)
let receive ~clkdiv trace =
  let period = 2 * clkdiv in
  let unit_ = 16 * period in
  let errors = ref [] in
  let error s = if not (List.mem !errors s ~equal:String.equal) then errors := s :: !errors in
  let rises =
    List.filter (List.range 1 (Array.length trace)) ~f:(fun i -> trace.(i) && not trace.(i - 1))
  in
  let groups =
    List.group rises ~break:(fun a b ->
      if b - a < period then error (sprintf "carrier period of %d cycles" (b - a));
      b - a > period)
  in
  if Array.count trace ~f:Fn.id <> List.length rises * clkdiv
  then error "the LED is not lit for half a period";
  let units what cycles =
    if cycles % unit_ = 0
    then Some (cycles / unit_)
    else (
      error (sprintf "%s of %d cycles, not a whole number of units" what cycles);
      None)
  in
  (* (start, burst in units, silence after it in units; None at the end) *)
  let runs =
    List.mapi groups ~f:(fun i g ->
      let first = List.hd_exn g in
      let stop = List.last_exn g + period in
      let dark =
        match List.nth groups (i + 1) with
        | Some next -> Some (units "a silence" (List.hd_exn next - stop))
        | None -> None
      in
      first, units "a burst" (stop - first), dark)
  in
  let frames = ref [] in
  let rec frame = function
    | [] -> ()
    | (start, Some 8, Some (Some 4)) :: rest ->
      let rec bits acc n = function
        | rest when n = 48 -> Some (List.rev acc), rest
        | (_, Some 1, Some (Some 1)) :: rest -> bits (0 :: acc) (n + 1) rest
        | (_, Some 1, Some (Some 3)) :: rest -> bits (1 :: acc) (n + 1) rest
        | rest -> None, rest
      in
      (match bits [] 0 rest with
       | Some bits, (_, Some 1, dark) :: rest ->
         (match dark with
          | Some (Some 173) | None -> ()
          | Some d -> error (sprintf !"%{sexp:int option} units dark after a stop bit, not 173" d));
         let byte k = List.foldi (List.sub bits ~pos:(8 * k) ~len:8) ~init:0 ~f:(fun i v b -> v lor (b lsl i)) in
         let b = Array.init 6 ~f:byte in
         let maker = b.(0) lor (b.(1) lsl 8) in
         let parity = b.(0) lxor (b.(0) lsr 4) lxor b.(1) lxor (b.(1) lsr 4) land 0xF in
         frames
         := { start
            ; maker
            ; device = b.(2) lsr 4
            ; subdevice = b.(3)
            ; function_ = b.(4)
            ; parity_good = parity = b.(2) land 0xF
            ; check_good = b.(5) = b.(2) lxor b.(3) lxor b.(4)
            }
            :: !frames;
         frame rest
       | _, rest ->
         error "48 bits of Kaseikyo's code and a stop bit do not follow the leader";
         frame rest)
    | (start, burst, dark) :: rest ->
      error
        (sprintf
           !"not a leader at cycle %d: %{sexp:int option} lit, %{sexp:int option option} dark"
           start
           burst
           dark);
      frame rest
  in
  frame runs;
  List.rev !frames, List.rev !errors
;;

(* (maker, device, subdevice, function) *)
type case = int * int * int * int [@@deriving sexp, equal, compare]

let words cases =
  List.concat_map cases ~f:(fun (maker, device, subdevice, function_) ->
    Firmware.kaseikyo_tx_words ~maker ~device ~subdevice ~function_)
;;

(* Long enough for every frame and its lead-out: a frame is at most 12 +
   48 x 4 + 1 + 173 units. *)
let cycles ~clkdiv n = n * (12 + (48 * 4) + 1 + 173) * 32 * clkdiv

let result ?source ?(clkdiv = 2) cases =
  let frames, errors =
    receive ~clkdiv (led ?source ~clkdiv ~cycles:(cycles ~clkdiv (List.length cases)) (words cases))
  in
  ( List.map frames ~f:(fun f ->
      (f.maker, f.device, f.subdevice, f.function_), f.parity_good && f.check_good)
  , errors )
;;

let expect cases = List.map cases ~f:(fun c -> c, true), []

let cases =
  [ 0x2002, 8, 0x00, 0x3D (* a Panasonic TV's power key: 02 20 80 00 3D BD *)
  ; 0x5AA5, 0xF, 0xFF, 0x00
  ; 0x3254, 1, 0x00, 0x00 (* Denon's maker code, 54 32 *)
  ; 0xFFFF, 0, 0x12, 0xFF
  ; 0x0001, 7, 0x80, 0x01
  ]
;;

let%test_unit "program: 112 words, two pages" =
  [%test_result: int] (Array.length (Asm.assemble Firmware.kaseikyo_tx)) ~expect:112
;;

let%expect_test "a Panasonic TV's power key, held for two frames, at 10 MHz" =
  let clkdiv = 135 (* 37.04 kHz: a unit is 27 us x 16 = 432 us exactly *) in
  let two = [ List.hd_exn cases; List.hd_exn cases ] in
  printf !"words: %s\n" (String.concat ~sep:" " (List.map (words two) ~f:(sprintf "%04x")));
  let frames, errors = receive ~clkdiv (led ~clkdiv ~cycles:(cycles ~clkdiv 2) (words two)) in
  List.iter frames ~f:(fun f -> print_s [%sexp (f : frame)]);
  printf !"errors: %{sexp:string list}\n" errors;
  [%expect {|
    words: 2002 0080 003d 2002 0080 003d
    ((start 270) (maker 8194) (device 8) (subdevice 0) (function_ 61)
     (parity_good true) (check_good true))
    ((start 1339470) (maker 8194) (device 8) (subdevice 0) (function_ 61)
     (parity_good true) (check_good true))
    errors: ()
    |}]
;;

let%test_unit "five frames, every field and check right, 173 units apart" =
  [%test_result: (case * bool) list * string list] (result cases) ~expect:(expect cases)
;;

let%test_unit "random frames" =
  Quickcheck.test
    (Quickcheck.Generator.list_with_length
       3
       (Quickcheck.Generator.tuple4
          (Int.gen_incl 0 0xFFFF)
          (Int.gen_incl 0 15)
          (Int.gen_incl 0 255)
          (Int.gen_incl 0 255)))
    ~trials:20
    ~sexp_of:[%sexp_of: case list]
    ~f:(fun cs -> [%test_result: (case * bool) list * string list] (result cs) ~expect:(expect cs))
;;

let%expect_test "planted bugs" =
  let caught source = not ([%equal: (case * bool) list * string list] (result ~source cases) (expect cases)) in
  let fw ~pattern ~with_ =
    let s = String.substr_replace_first Firmware.kaseikyo_tx ~pattern ~with_ in
    assert (not (String.equal s Firmware.kaseikyo_tx));
    s
  in
  printf "the program as it is: %s\n" (if caught Firmware.kaseikyo_tx then "WRONG" else "right");
  List.iter
    [ "the parity nibble left out", fw ~pattern:"or x, y             side 0        ; t5" ~with_:"nop                 side 0        ; t5"
    ; "the parity of the low byte only", fw ~pattern:"in null, 8          side 0        ; t3" ~with_:"in null, 16         side 0        ; t3"
    ; "the function left out of the check", fw ~pattern:"xor x, y            side 0        ; t8" ~with_:"nop                 side 0        ; t8"
    ; "the check byte never sent", fw ~pattern:"mov osr, x          side 0 [7]" ~with_:"nop                 side 0 [7]"
    ; "the leader 7 units lit", fw ~pattern:"set x, 31" ~with_:"set x, 27"
    ; "the leader's dark a tick short", fw ~pattern:"jmp b0              side 0 [2]" ~with_:"jmp b0              side 0 [1]"
    ; "a 1 two units dark", fw ~pattern:"set y, 30           side 0" ~with_:"set y, 14           side 0"
    ; "the carrier slow in the first word's bits", fw ~pattern:"bm0:    nop                 side 1" ~with_:"bm0:    nop                 side 1 [1]"
    ; "bytes 2 and 3 left out of the check", fw ~pattern:"in y, 8             side 0 [7]" ~with_:"nop                 side 0 [7]"
    ; "the lead-out short", fw ~pattern:"set y, 30           side 0        ; t32" ~with_:"set y, 29           side 0        ; t32"
    ]
    ~f:(fun (name, source) -> printf "%-44s %s\n" name (if caught source then "caught" else "MISSED"));
  [%expect {|
    the program as it is: right
    the parity nibble left out                   caught
    the parity of the low byte only              caught
    the function left out of the check           caught
    the check byte never sent                    caught
    the leader 7 units lit                       caught
    the leader's dark a tick short               caught
    a 1 two units dark                           caught
    the carrier slow in the first word's bits    caught
    bytes 2 and 3 left out of the check          caught
    the lead-out short                           caught
    |}]
;;
