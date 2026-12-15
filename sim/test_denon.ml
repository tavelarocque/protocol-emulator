(* The Denon and Sharp transmitter ([Firmware.denon_tx]) against a
   receiver written here from the format as DecodeIR publishes it,
   {38k,264}<1,-3|1,-7>(D:5,F:8,E:2,1,-165,D:5,~F:8,~E:2,1,-165)+
   (Denon with E = 0, Sharp with E = 1): a carrier lit half of every
   period, a unit of 10 periods; 15 bits least significant first, a unit
   lit and three dark for a 0 or seven for a 1; a stop bit of a unit lit;
   165 units dark. A key press is two frames: the address, the command
   and the extra bits, then the same address with the command and the
   extra bits inverted. The receiver asks every burst and silence to be a
   whole number of units, exactly, as the program claims, every frame to
   be followed by exactly 165 units dark (but the last, which the trace
   cuts), and every first frame to be followed by its inverse. The cocotb
   test runs the same firmware on the RTL, read by sigrok's IRMP
   decoder. *)

open! Core
module Isa = Pe_model.Isa
module Asm = Pe_model.Asm
module Firmware = Pe_model.Firmware

(* The LED, cycle by cycle, for [cycles] cycles while [words] are sent
   with the host keeping the FIFO fed. *)
let led ?(source = Firmware.denon_tx) ~clkdiv ~cycles words =
  let m =
    Isa.create
      ~program:(Asm.assemble source)
      ~pin_modes:(Array.init Isa.num_pins ~f:(fun i -> if i = 0 then Isa.Pin_mode.Push_pull else Input))
      ~threads:[ Firmware.denon_tx_config ~clkdiv ]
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
  { start : int (* cycle of the first bit's first rise *)
  ; address : int
  ; command : int
  ; extra : int
  }
[@@deriving sexp]

(* The receiver. Bursts first: rises one carrier period apart, the LED lit
   for half of every period; a burst runs from its first rise to a period
   after its last. Then each burst and silence in units, exactly; then the
   frames, then the key presses, a frame and its inverse. *)
let receive ~clkdiv trace =
  let period = 2 * clkdiv in
  let unit_ = 10 * period in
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
    | (start, _, _) :: _ as runs ->
      let rec bits acc n = function
        | rest when n = 15 -> Some (List.rev acc), rest
        | (_, Some 1, Some (Some 3)) :: rest -> bits (0 :: acc) (n + 1) rest
        | (_, Some 1, Some (Some 7)) :: rest -> bits (1 :: acc) (n + 1) rest
        | rest -> None, rest
      in
      (match bits [] 0 runs with
       | Some bits, (_, Some 1, dark) :: rest ->
         (match dark with
          | Some (Some 165) | None -> ()
          | Some d -> error (sprintf !"%{sexp:int option} units dark after a stop bit, not 165" d));
         let field pos len =
           List.foldi (List.sub bits ~pos ~len) ~init:0 ~f:(fun i v b -> v lor (b lsl i))
         in
         frames := { start; address = field 0 5; command = field 5 8; extra = field 13 2 } :: !frames;
         frame rest
       | _ ->
         error (sprintf "not 15 bits and a stop bit at cycle %d" start);
         frame (List.tl_exn runs))
  in
  frame runs;
  let rec presses = function
    | [] -> []
    | [ f ] ->
      error (sprintf "a frame at cycle %d without its inverse" f.start);
      []
    | f :: g :: rest ->
      if f.extra land 2 <> 0
      then (
        error (sprintf "a first frame with its check bit set at cycle %d" f.start);
        presses (g :: rest))
      else if g.address = f.address && g.command = f.command lxor 0xFF && g.extra = f.extra lxor 3
      then (f.address, f.command, f.extra) :: presses rest
      else (
        error (sprintf "the frame at cycle %d is not the inverse of the one before" g.start);
        presses (g :: rest))
  in
  let presses = presses (List.rev !frames) in
  List.rev !frames, presses, List.rev !errors
;;

(* (address, command, extra bits) *)
type press = int * int * int [@@deriving sexp, equal, compare]

let words presses =
  List.concat_map presses ~f:(fun (address, command, extra) ->
    Firmware.denon_tx_words ~address ~command ~extra)
;;

(* Long enough for every frame and the silence after it: a frame is at
   most 15 x 8 + 1 + 165 units of 20 ticks. *)
let cycles ~clkdiv n = n * 2 * ((15 * 8) + 1 + 165) * 20 * clkdiv

let result ?source ?(clkdiv = 2) presses =
  let _, got, errors =
    receive ~clkdiv (led ?source ~clkdiv ~cycles:(cycles ~clkdiv (List.length presses)) (words presses))
  in
  got, errors
;;

let presses =
  [ 2, 0xE1, 0 (* Denon *)
  ; 1, 0x11, 1 (* Sharp *)
  ; 31, 0xFF, 0
  ; 0, 0x00, 1
  ; 21, 0x5A, 0
  ]
;;

let%test_unit "program: 32 words" = [%test_result: int] (Array.length (Asm.assemble Firmware.denon_tx)) ~expect:32

let%expect_test "a Denon key and a Sharp key at 10 MHz" =
  let clkdiv = 132 (* 37.88 kHz: a unit is 26.4 us x 10 = 264 us exactly *) in
  let two = List.take presses 2 in
  printf !"words: %s\n" (String.concat ~sep:" " (List.map (words two) ~f:(sprintf "%04x")));
  let frames, got, errors = receive ~clkdiv (led ~clkdiv ~cycles:(cycles ~clkdiv 2) (words two)) in
  List.iter frames ~f:(fun f -> print_s [%sexp (f : frame)]);
  printf !"presses: %{sexp:press list}\nerrors: %{sexp:string list}\n" got errors;
  [%expect {|
    words: 1c22 2221
    ((start 792) (address 2) (command 225) (extra 0))
    ((start 650232) (address 2) (command 30) (extra 3))
    ((start 1320792) (address 1) (command 17) (extra 1))
    ((start 1959672) (address 1) (command 238) (extra 2))
    presses: ((2 225 0) (1 17 1))
    errors: ()
    |}]
;;

let%test_unit "five key presses, each frame and its inverse 165 units apart" =
  [%test_result: press list * string list] (result presses) ~expect:(presses, [])
;;

let%test_unit "random key presses" =
  Quickcheck.test
    (Quickcheck.Generator.list_with_length
       3
       (Quickcheck.Generator.tuple3 (Int.gen_incl 0 31) (Int.gen_incl 0 255) (Int.gen_incl 0 1)))
    ~trials:20
    ~sexp_of:[%sexp_of: press list]
    ~f:(fun ps -> [%test_result: press list * string list] (result ps) ~expect:(ps, []))
;;

let%expect_test "planted bugs" =
  let caught source = not ([%equal: press list * string list] (result ~source presses) (presses, [])) in
  let fw ~pattern ~with_ =
    let s = String.substr_replace_first Firmware.denon_tx ~pattern ~with_ in
    assert (not (String.equal s Firmware.denon_tx));
    s
  in
  printf "the program as it is: %s\n" (if caught Firmware.denon_tx then "WRONG" else "right");
  List.iter
    [ "the second frame not inverted", fw ~pattern:"xor x, y            side 0" ~with_:"nop                 side 0"
    ; "the address inverted too", fw ~pattern:"set y, 31           side 0" ~with_:"set y, 0            side 0"
    ; "both frames inverted", fw ~pattern:"xor x, y            side 0" ~with_:"xor x, y            side 0\n        mov osr, x          side 0"
    ; "a 0 two units dark", fw ~pattern:"zero:   set y, 27" ~with_:"zero:   set y, 17"
    ; "a 1 six units dark", fw ~pattern:"set y, 18           side 0 [3]" ~with_:"set y, 13           side 0 [3]"
    ; "a burst of 9 periods", fw ~pattern:"set y, 7            side 0        ; t2" ~with_:"set y, 6            side 0        ; t2"
    ; "the carrier at two thirds of its rate", fw ~pattern:"bm:     nop                 side 1" ~with_:"bm:     nop                 side 1 [1]"
    ; "the first bit dropped", fw ~pattern:"mov x, osr          side 0" ~with_:"mov x, osr          side 0\n        out null, 1         side 0"
    ; "164 units dark after a frame", fw ~pattern:"set y, 18           side 0        ; t20" ~with_:"set y, 17           side 0        ; t20"
    ; "the second frame's count not kept", fw ~pattern:"in null, 16         side 0 [4]" ~with_:"nop                 side 0 [4]"
    ]
    ~f:(fun (name, source) -> printf "%-40s %s\n" name (if caught source then "caught" else "MISSED"));
  [%expect {|
    the program as it is: right
    the second frame not inverted            caught
    the address inverted too                 caught
    both frames inverted                     caught
    a 0 two units dark                       caught
    a 1 six units dark                       caught
    a burst of 9 periods                     caught
    the carrier at two thirds of its rate    caught
    the first bit dropped                    caught
    164 units dark after a frame             caught
    the second frame's count not kept        caught
    |}]
;;
