(* RailCom (RCN-217) on all four threads ([Firmware.railcom_station],
   [railcom_decoder], [railcom_sender] and [railcom_detector]) against a
   reader of the three wires written here from RCN-210, RCN-211 and
   RCN-217.

   The track (P and N): the two rails opposite whenever they are driven,
   cut into half periods at every change, two equal halves to a bit, a 1
   of 55 to 61 us and a 0 of 95 us or more; a packet after its preamble of
   ones, read as bytes after 0 start bits up to the 1 that ends it, good
   if the exclusive or of all its bytes is 0. After every packet's end bit
   the cutout: the rails driven on for 26 to 32 us (TCS) after the end
   bit's last edge, then both at one level, not driving the track, until
   454 to 488 us (TCE) after it; then at least 12 preamble ones.

   The RailCom line (bidi): idle high, quiet outside the cutouts. In a
   cutout, bytes at 250 kbit/s, a start bit (0), eight bits least
   significant first and a stop bit (1), each byte of four 1s and four 0s
   (RCN-217 table 2). Channel 1 holds bytes that start 80 us or more after
   the end bit's last edge and end by 177 us; channel 2 bytes that start
   at 193 us or later and end by 454 us.

   What a locomotive decoder must say (RCN-217 sections 3.1 and 5.2):
   after every good packet to a locomotive address (1 to 127, or a long
   address 192 to 231 in its first byte), its own address in channel 1,
   app:adr_high (ID 1) and app:adr_low (ID 2) by turns; after a good
   packet to its own address, an answer in channel 2 (an ACK at least);
   after anything else, nothing.

   The cocotb test runs the same four threads on the RTL, read by sigrok's
   DCC decoder from pull request 129, which reads RailCom too, and which
   this project did not write. *)

open! Core
module Isa = Pe_model.Isa
module Asm = Pe_model.Asm
module Firmware = Pe_model.Firmware

(* Samples a microsecond on the recorded wires. *)
let res = 4

type cutout =
  { tcs : int (* us after the end bit's last edge *)
  ; tce : int
  }
[@@deriving sexp_of, equal, compare]

type packet =
  { preamble : int
  ; bytes : int list
  ; good : bool
  ; cutout : cutout
  ; at : int (* sample of the end bit's last edge *)
  }
[@@deriving sexp_of, equal, compare]

(* RCN-217 table 2, written out again here: 6-bit value to code. *)
let table =
  [| 0b10101100; 0b10101010; 0b10101001; 0b10100101; 0b10100011; 0b10100110; 0b10011100; 0b10011010
   ; 0b10011001; 0b10010101; 0b10010011; 0b10010110; 0b10001110; 0b10001101; 0b10001011; 0b10110001
   ; 0b10110010; 0b10110100; 0b10111000; 0b01110100; 0b01110010; 0b01101100; 0b01101010; 0b01101001
   ; 0b01100101; 0b01100011; 0b01100110; 0b01011100; 0b01011010; 0b01011001; 0b01010101; 0b01010011
   ; 0b01010110; 0b01001110; 0b01001101; 0b01001011; 0b01000111; 0b01110001; 0b11101000; 0b11100100
   ; 0b11100010; 0b11010001; 0b11001001; 0b11000101; 0b11011000; 0b11010100; 0b11010010; 0b11001010
   ; 0b11000110; 0b11001100; 0b01111000; 0b00010111; 0b00011011; 0b00011101; 0b00011110; 0b00101110
   ; 0b00110110; 0b00111010; 0b00100111; 0b00101011; 0b00101101; 0b00110101; 0b00111001; 0b00110011
  |]
;;

type symbol =
  | V of int
  | Ack
  | Nak
  | Bad of int
[@@deriving sexp_of, equal, compare]

let symbol b =
  if b = 0b00001111 || b = 0b11110000
  then Ack
  else if b = 0b00111100
  then Nak
  else (
    match Array.findi table ~f:(fun _ c -> c = b) with
    | Some (v, _) -> V v
    | None -> Bad b)
;;

(* One cutout's RailCom bytes, by channel, as the line shows them. *)
type railcom =
  { ch1 : int list
  ; ch2 : int list
  }
[@@deriving sexp_of, equal, compare]

exception Bad_wire of string

let bad fmt = ksprintf (fun s -> raise (Bad_wire s)) fmt

(* The packets on the rails, each with the cutout after it. *)
let read_track (p : bool array) (n : bool array) =
  let len = Array.length p in
  (* Runs of one state: `P (P high, N low), `N, or `Cut (both alike). *)
  let state t = if Bool.equal p.(t) n.(t) then `Cut else if p.(t) then `P else `N in
  let runs = ref [] in
  let start = ref 0 in
  for t = 1 to len do
    if t = len || not (Poly.equal (state t) (state !start))
    then (
      runs := (state !start, !start, t - !start, t < len) :: !runs;
      start := t)
  done;
  let runs = List.rev !runs in
  (* Before the station first drives the rails they are alike: skip that. *)
  let runs = List.drop_while runs ~f:(fun (s, _, _, _) -> Poly.equal s `Cut) in
  (* Halves, and cutouts with the part-half before them; the last run,
     cut off by the end of the recording, is left out. *)
  let rec tokens = function
    | (_, a, d, true) :: (`Cut, _, c, true) :: rest ->
      `Cutout (a, { tcs = d / res; tce = (d + c) / res }, d % res + (c % res)) :: tokens rest
    | (`Cut, a, _, _) :: _ -> bad "the rails alike at %d us, not after a packet" (a / res)
    | (_, a, d, true) :: rest -> `Half (a, d) :: tokens rest
    | _ -> []
  in
  let tokens = tokens runs in
  (* Bits, two equal halves each, and cutouts between them. *)
  let rec bits = function
    | `Half (a, d) :: `Half (_, e) :: rest ->
      if d <> e then bad "halves of %d and %d samples at %d us" d e (a / res);
      let us = d / res in
      if d % res <> 0 then bad "a half of %d samples at %d us" d (a / res);
      if us >= 55 && us <= 61
      then `Bit 1 :: bits rest
      else if us >= 95
      then `Bit 0 :: bits rest
      else bad "a half of %d us at %d us" us (a / res)
    | `Cutout (a, c, frac) :: rest ->
      if frac <> 0 then bad "a cutout not on whole microseconds at %d us" (a / res);
      if c.tcs < 26 || c.tcs > 32 then bad "a cutout starting %d us after the end bit" c.tcs;
      if c.tce < 454 || c.tce > 488 then bad "a cutout ending %d us after the end bit" c.tce;
      `Cut (a, c) :: bits rest
    | [ `Half _ ] | [] -> []
    | `Half (a, _) :: `Cutout _ :: _ -> bad "a cutout in the middle of a bit at %d us" (a / res)
  in
  let items = Array.of_list (bits tokens) in
  let k = Array.length items in
  let packets = ref [] in
  let i = ref 0 in
  (try
     while !i < k do
       (* the preamble: ones *)
       let ones = ref 0 in
       while !i < k && Poly.equal items.(!i) (`Bit 1) do
         incr ones;
         incr i
       done;
       if !i < k
       then (
         match items.(!i) with
         | `Cut (a, _) -> bad "a cutout at %d us after no packet" (a / res)
         | `Bit _ ->
           (* a start bit, then bytes up to the end bit *)
           let bytes = ref [] in
           let fin = ref false in
           while not !fin do
             let take () =
               if !i >= k then raise Exit;
               match items.(!i) with
               | `Bit b ->
                 incr i;
                 b
               | `Cut (a, _) -> bad "a cutout inside a packet at %d us" (a / res)
             in
             if take () = 1
             then fin := true
             else
               bytes := List.fold (List.range 0 8) ~init:0 ~f:(fun v _ -> (v lsl 1) lor take ()) :: !bytes
           done;
           if !i >= k then raise Exit;
           (match items.(!i) with
            | `Cut (a, cutout) ->
              incr i;
              let bytes = List.rev !bytes in
              let good = List.length bytes >= 3 && List.fold bytes ~init:0 ~f:( lxor ) = 0 in
              packets := { preamble = !ones; bytes; good; cutout; at = a } :: !packets
            | `Bit _ -> bad "no cutout after the packet ending at item %d" !i))
     done
   with
   | Exit -> ());
  List.rev !packets
;;

(* The RailCom line: quiet but in the cutouts; in each, its bytes by
   channel. Times in samples; a bit is 4 us. *)
let read_bidi (bidi : bool array) (packets : packet list) =
  let len = Array.length bidi in
  let bit = 4 * res in
  let windows = List.map packets ~f:(fun p -> p.at, p.at + (p.cutout.tce * res)) in
  let in_window t = List.find windows ~f:(fun (a, b) -> t >= a && t < b) in
  (* Every change outside a cutout is wrong. *)
  for t = 1 to len - 1 do
    if Bool.( <> ) bidi.(t) bidi.(t - 1) && Option.is_none (in_window t)
    then bad "the RailCom line changes at %d us, outside a cutout" (t / res)
  done;
  List.map packets ~f:(fun p ->
    let a = p.at
    and b = p.at + (p.cutout.tce * res) in
    let ch1 = ref []
    and ch2 = ref [] in
    let t = ref a in
    while !t < b do
      if !t > 0 && bidi.(!t - 1) && not bidi.(!t)
      then (
        let s = !t in
        let at k = bidi.(s + (k * bit) + (bit / 2)) in
        if at 0 then bad "a start bit that is not low at %d us" (s / res);
        let v = List.fold (List.range 0 8) ~init:0 ~f:(fun v k -> v lor (Bool.to_int (at (k + 1)) lsl k)) in
        if not (at 9) then bad "no stop bit at %d us" (s / res);
        (* each change inside the byte on a bit boundary, exactly *)
        for u = s + 1 to s + (10 * bit) - 1 do
          if Bool.( <> ) bidi.(u) bidi.(u - 1) && (u - s) % bit <> 0
          then bad "a bit not 4 us long in the byte at %d us" (s / res)
        done;
        let from = (s - a) / res
        and until = (s - a + (10 * bit)) / res in
        if from >= 80 && until <= 177
        then ch1 := v :: !ch1
        else if from >= 193 && until <= 454
        then ch2 := v :: !ch2
        else bad "a byte from %d to %d us after the end bit, in no channel" from until;
        t := s + (9 * bit) + (bit / 2))
      else incr t
    done;
    let ch1 = List.rev !ch1
    and ch2 = List.rev !ch2 in
    if List.length ch1 > 2 || List.length ch2 > 6 then bad "too many bytes in the cutout at %d us" (a / res);
    { ch1; ch2 })
;;

type programs =
  { station : string
  ; decoder : string
  ; sender : string
  ; detector : string
  }

let programs =
  { station = Firmware.railcom_station
  ; decoder = Firmware.railcom_decoder
  ; sender = Firmware.railcom_sender
  ; detector = Firmware.railcom_detector
  }
;;

type run =
  { wire : (packet list * railcom list, string) Result.t
  ; detected : int list (* the detector's words *)
  }
[@@deriving sexp_of, equal, compare]

(* The four threads with [per_us] clocks a microsecond (a multiple of 4:
   the detector's tick is a quarter of the others'). The station is given
   [packets_]; the decoder [address]; the sender channel 1's datagrams
   for it and [answers], each up to six coded bytes. [track], if given,
   replaces the station: P and N then are inputs with those levels, one a
   sample. *)
let run ?(p = programs) ?(per_us = 4) ?track ?(answers = []) ~address packets_ =
  let station_ticks = per_us
  and fast = per_us / 4 in
  let m =
    Isa.create_separate
      ~programs:(Array.map [| p.station; p.decoder; p.sender; p.detector |] ~f:Asm.assemble)
      ~pin_modes:
        (Array.init Isa.num_pins ~f:(fun i ->
           if (i < 2 && Option.is_none track) || i = 2 || i = 3 || i = 4
           then Isa.Pin_mode.Push_pull
           else Input))
      ~threads:
        [ Firmware.railcom_station_config ~clkdiv:station_ticks
        ; Firmware.railcom_decoder_config ~clkdiv:station_ticks
        ; Firmware.railcom_sender_config ~clkdiv:station_ticks
        ; Firmware.railcom_detector_config ~clkdiv:fast
        ]
  in
  let station_words = Queue.of_list (List.concat_map packets_ ~f:Firmware.dcc_words) in
  let sender_words =
    Queue.of_list
      (Firmware.railcom_sender_words address @ List.concat_map answers ~f:Firmware.railcom_answer_words)
  in
  ignore (Isa.push_tx m ~thread:1 (Firmware.railcom_decoder_word address) : bool);
  let us =
    match track with
    | Some (tp, _) -> Array.length tp / res
    | None ->
      List.sum (module Int) packets_ ~f:(fun pk -> (14 * 116) + 471 + ((List.length pk + 1) * 9 * 200)) + 3000
  in
  let samples = us * res in
  let pa = Array.create ~len:samples false
  and na = Array.create ~len:samples false
  and ba = Array.create ~len:samples false in
  let detected = Queue.create () in
  let step = per_us / res in
  for c = 0 to (us * per_us) - 1 do
    let feed q thread =
      match Queue.peek q with
      | Some v -> if Isa.push_tx m ~thread v then ignore (Queue.dequeue q : int option)
      | None -> ()
    in
    feed station_words 0;
    feed sender_words 2;
    let inputs =
      match track with
      | None -> 0xFF
      | Some (tp, tn) ->
        let s = c / step in
        0xFC lor Bool.to_int tp.(s) lor (Bool.to_int tn.(s) lsl 1)
    in
    Isa.step m ~inputs;
    Option.iter (Isa.pop_rx m ~thread:3) ~f:(Queue.enqueue detected);
    if c % step = 0
    then (
      let l = Isa.lines m ~inputs in
      let s = c / step in
      pa.(s) <- l land 1 = 1;
      na.(s) <- l land 2 = 2;
      ba.(s) <- l land 4 = 4)
  done;
  let wire =
    try
      let packets = read_track pa na in
      Ok (packets, read_bidi ba packets)
    with
    | Bad_wire s -> Error s
  in
  { wire; detected = Queue.to_list detected }
;;

(* What RCN-217 asks of a decoder at [address] whose host has given it
   [answers] (coded bytes, each answer up to six), after the packets the
   track shows: each cutout's bytes. A packet is to a locomotive if its
   first byte is a short address (1 to 127) or begins a long one (192 to
   231); channel 1 then holds ADR1 and ADR2 by turns, the first ADR1
   (table 11: 0 and the address, or 0x80 or the high bits and the low
   byte); channel 2, if the address is the decoder's own, the next answer
   filled up to 36 bits with ACK (section 3) or else an ACK alone. *)
let loco_address = function
  | b0 :: _ when b0 >= 1 && b0 <= 127 -> Some (`Short b0)
  | b0 :: b1 :: _ when b0 >= 0xC0 && b0 <= 0xE7 -> Some (`Long (((b0 land 0x3F) lsl 8) lor b1))
  | _ -> None
;;

let ack = 0b00001111

let datagram12 id d = [ table.((id lsl 2) lor (d lsr 6)); table.(d land 0x3F) ]

let expected ~address ~answers packets =
  let high, low = if address < 128 then 0, address else 0x80 lor (address lsr 8), address land 0xFF in
  let adr = [| datagram12 1 high; datagram12 2 low |] in
  let turn = ref 0
  and answers = ref answers in
  List.map packets ~f:(fun p ->
    match if p.good then loco_address p.bytes else None with
    | None -> { ch1 = []; ch2 = [] }
    | Some a ->
      let ch1 = adr.(!turn) in
      turn := 1 - !turn;
      let mine =
        match a with
        | `Short s -> address < 128 && s = address
        | `Long l -> address >= 128 && l = address
      in
      let ch2 =
        if not mine
        then []
        else (
          match !answers with
          | [] -> [ ack ]
          | a :: rest ->
            answers := rest;
            a @ List.init (6 - List.length a) ~f:(fun _ -> ack))
      in
      { ch1; ch2 })
;;

(* The detector's words for those cutouts: channel 1's two bytes and
   channel 2's six, 0 for a byte not sent, two to a word, the first low. *)
let detector_words railcoms =
  let pad l k = l @ List.init (k - List.length l) ~f:(fun _ -> 0) in
  let rec pack = function
    | a :: b :: rest -> (a lor (b lsl 8)) :: pack rest
    | _ -> []
  in
  List.concat_map railcoms ~f:(fun r -> pack (pad r.ch1 2 @ pad r.ch2 6))
;;

let with_checksum bytes = bytes @ [ List.fold bytes ~init:0 ~f:( lxor ) ]

(* Runs the threads and says what is wrong, if anything: the wires by
   the readers, the packets the station was given, the preambles (17
   ones at first, at least 12 after a cutout: RCN-217 section 2.4),
   the RailCom bytes and the detector's words against [expected]. *)
let check ?p ?per_us ?track ?(answers = []) ~address sent =
  let r = run ?p ?per_us ?track ~answers ~address sent in
  match r.wire with
  | Error e -> Error e
  | Ok (packets, railcoms) ->
    let want = expected ~address ~answers packets in
    let station_ok =
      Option.is_some track
      || ([%equal: int list list] (List.map packets ~f:(fun p -> p.bytes)) (List.map sent ~f:with_checksum)
          && List.for_alli packets ~f:(fun i p -> if i = 0 then p.preamble = 17 else p.preamble >= 12))
    in
    if not station_ok
    then Error "the packets on the track are not those given"
    else (
      match List.findi (List.zip_exn railcoms want) ~f:(fun _ (a, b) -> not ([%equal: railcom] a b)) with
      | Some (i, (got, want)) -> Error (sprintf !"packet %d: %{sexp: railcom}, not %{sexp: railcom}" i got want)
      | None ->
        if [%equal: int list] r.detected (detector_words want)
        then Ok (packets, railcoms, r.detected)
        else Error "the detector's words")
;;

(* A cutout's bytes as datagrams: 12 bits each (ID and value), or ACK. *)
let show_bytes bytes =
  let rec go = function
    | V a :: V c :: rest -> sprintf "ID%d=%d" (a lsr 2) (((a land 3) lsl 6) lor c) :: go rest
    | Ack :: rest -> "ACK" :: go rest
    | Nak :: rest -> "NAK" :: go rest
    | V a :: rest -> sprintf "V%d" a :: go rest
    | Bad b :: rest -> sprintf "bad %02X" b :: go rest
    | [] -> []
  in
  String.concat ~sep:" " (go (List.map bytes ~f:symbol))
;;

let print_check r =
  match r with
  | Error e -> printf "WRONG: %s\n" e
  | Ok (packets, railcoms, detected) ->
    List.iter2_exn packets railcoms ~f:(fun p rc ->
      printf
        "%2d ones %-15s %s cutout %d..%d us: ch1 [%s] ch2 [%s]\n"
        p.preamble
        (String.concat ~sep:" " (List.map p.bytes ~f:(sprintf "%02X")))
        (if p.good then "good" else "BAD ")
        p.cutout.tcs
        p.cutout.tce
        (show_bytes rc.ch1)
        (show_bytes rc.ch2));
    printf "the detector's words, four a cutout:\n";
    List.iter (List.chunks_of detected ~length:8) ~f:(fun l ->
      printf "  %s\n" (String.concat ~sep:" " (List.map l ~f:(sprintf "%04X"))))
;;

(* Packets of every kind for a decoder at 3: the idle packet, the
   broadcast reset, speed to 3, a POM verify of CV 9 to 3, another short
   address, a long address (1234), long address 3 (which is not short
   address 3), an accessory, a reserved address, and 3 twice more. *)
let session =
  [ [ 0xFF; 0x00 ]
  ; [ 0x00; 0x00 ]
  ; [ 0x03; 0x7F ]
  ; [ 0x03; 0xE4; 0x08; 0x00 ]
  ; [ 0x05; 0x60 ]
  ; [ 0xC4; 0xD2; 0x3F; 0xE5 ]
  ; [ 0xC0; 0x03; 0x60 ]
  ; [ 0x81; 0xF9 ]
  ; [ 0xE8; 0x00 ]
  ; [ 0x03; 0x91 ]
  ; [ 0x03; 0x40 ]
  ]
;;

let answers = [ datagram12 0 145; datagram12 0 17 @ datagram12 0 34 @ datagram12 0 51 ]

let%expect_test "a session, the chip clocked at 4 MHz and at 40 MHz" =
  let r = check ~address:3 ~answers session in
  print_check r;
  [%test_result: bool] (Result.is_ok r) ~expect:true;
  (match check ~per_us:40 ~address:3 ~answers session, r with
   | Ok a, Ok b -> [%test_result: bool] (Poly.equal a b) ~expect:true
   | Error e, _ -> printf "at 40 a microsecond: %s\n" e
   | _ -> ());
  [%expect {|
    17 ones FF 00 FF        good cutout 29..471 us: ch1 [] ch2 []
    14 ones 00 00 00        good cutout 29..471 us: ch1 [] ch2 []
    14 ones 03 7F 7C        good cutout 29..471 us: ch1 [ID1=0] ch2 [ID0=145 ACK ACK ACK ACK]
    14 ones 03 E4 08 00 EF  good cutout 29..471 us: ch1 [ID2=3] ch2 [ID0=17 ID0=34 ID0=51]
    14 ones 05 60 65        good cutout 29..471 us: ch1 [ID1=0] ch2 []
    14 ones C4 D2 3F E5 CC  good cutout 29..471 us: ch1 [ID2=3] ch2 []
    14 ones C0 03 60 A3     good cutout 29..471 us: ch1 [ID1=0] ch2 []
    14 ones 81 F9 78        good cutout 29..471 us: ch1 [] ch2 []
    14 ones E8 00 E8        good cutout 29..471 us: ch1 [] ch2 []
    14 ones 03 91 92        good cutout 29..471 us: ch1 [ID2=3] ch2 [ACK]
    14 ones 03 40 43        good cutout 29..471 us: ch1 [ID1=0] ch2 [ACK]
    the detector's words, four a cutout:
      0000 0000 0000 0000 0000 0000 0000 0000
      ACA3 B4A9 0F0F 0F0F A599 B4AC 4DAC 17AC
      ACA3 0000 0000 0000 A599 0000 0000 0000
      ACA3 0000 0000 0000 0000 0000 0000 0000
      0000 0000 0000 0000 A599 000F 0000 0000
      ACA3 000F 0000 0000
    |}]
;;

let%expect_test "the programs" =
  let words source = Array.length (Asm.assemble source) in
  printf
    "station %d words, decoder %d, sender %d, detector %d\n"
    (words Firmware.railcom_station)
    (words Firmware.railcom_decoder)
    (words Firmware.railcom_sender)
    (words Firmware.railcom_detector);
  (* The addresses host/rail_protocols.py's RailCom uses. *)
  printf
    "decoder start %d, vector %d; sender idle %d; detector vector %d\n"
    Firmware.railcom_decoder_start
    Firmware.railcom_decoder_vector
    Firmware.railcom_sender_idle
    Firmware.railcom_detector_vector;
  (* One timeout vector serves every page: its jump is to this page's
     label at the same place. *)
  let at source names = List.map names ~f:(fun l -> Asm.label source l % 64) in
  printf
    !"decoder vec %{sexp: int list}, zero %{sexp: int list}\n"
    (at Firmware.railcom_decoder [ "vec"; "vec1"; "vec2"; "vec3" ])
    (at Firmware.railcom_decoder [ "zero"; "zero1"; "zero2"; "zero3" ]);
  printf
    !"detector poll %{sexp: int list}, vec %{sexp: int list}, over %{sexp: int list}\n"
    (at Firmware.railcom_detector [ "poll"; "poll2" ])
    (at Firmware.railcom_detector [ "vec"; "vec2" ])
    (at Firmware.railcom_detector [ "over"; "over2" ]);
  [%expect {|
    station 77 words, decoder 246, sender 106, detector 142
    decoder start 16, vector 4; sender idle 6; detector vector 73
    decoder vec (4 4 4 4), zero (5 5 5 5)
    detector poll (0 0), vec (9 9), over (10 10)
    |}]
;;

(* A track drawn here from RCN-210 and RCN-211, its times anywhere in
   their limits: the two halves of a 1 alike, 55 to 61 us, of a 0 95 to
   130 us; 20 preamble ones at first, 12 to 16 after a cutout; after each
   end bit a cutout from 26..32 us to 454..488 us. The packets are the
   bytes as sent, the checksum (right or wrong) among them. *)
let draw_track rng packets =
  let p = Queue.create ()
  and n = Queue.create () in
  let emit pv nv us =
    for _ = 1 to us * res do
      Queue.enqueue p pv;
      Queue.enqueue n nv
    done
  in
  let r a b = Random.State.int_incl rng a b in
  let bit b =
    let h = if b = 1 then r 55 61 else r 95 130 in
    emit true false h;
    emit false true h
  in
  List.iteri packets ~f:(fun i bytes ->
    for _ = 1 to if i = 0 then 20 else r 12 16 do
      bit 1
    done;
    List.iter bytes ~f:(fun b ->
      bit 0;
      for k = 7 downto 0 do
        bit ((b lsr k) land 1)
      done);
    bit 1;
    let tcs = r 26 32
    and tce = r 454 488 in
    emit true false tcs;
    emit false false (tce - tcs));
  for _ = 1 to 30 do
    bit 1
  done;
  Queue.to_array p, Queue.to_array n
;;

(* For the decoder at 3: speed, a wrong checksum, two bytes alike (no
   packet: too short), another address, long address 3, an answer. *)
let track_packets =
  [ with_checksum [ 0x03; 0x7F ]
  ; [ 0x03; 0x7F; 0x7D ]
  ; [ 0x03; 0x03 ]
  ; with_checksum [ 0x05; 0x60 ]
  ; with_checksum [ 0xC0; 0x03; 0x60 ]
  ; with_checksum [ 0x03; 0x91 ]
  ]
;;

let%expect_test "the decoder and the detector on a drawn track" =
  let track = draw_track (Random.State.make [| 217 |]) track_packets in
  print_check (check ~track ~address:3 ~answers:[ datagram12 0 145 ] []);
  [%expect {|
    20 ones 03 7F 7C        good cutout 28..473 us: ch1 [ID1=0] ch2 [ID0=145 ACK ACK ACK ACK]
    15 ones 03 7F 7D        BAD  cutout 28..469 us: ch1 [] ch2 []
    14 ones 03 03           BAD  cutout 28..470 us: ch1 [] ch2 []
    14 ones 05 60 65        good cutout 30..455 us: ch1 [ID2=3] ch2 []
    12 ones C0 03 60 A3     good cutout 27..461 us: ch1 [ID1=0] ch2 []
    16 ones 03 91 92        good cutout 31..473 us: ch1 [ID2=3] ch2 [ACK]
    the detector's words, four a cutout:
      ACA3 B4A9 0F0F 0F0F 0000 0000 0000 0000
      0000 0000 0000 0000 A599 0000 0000 0000
      ACA3 0000 0000 0000 A599 000F 0000 0000
    |}]
;;

let%test_unit "random decoders, packets, answers and tracks" =
  let rng = Random.State.make [| 1; 217 |] in
  let r a b = Random.State.int_incl rng a b in
  for trial = 1 to 30 do
    let address = if r 0 1 = 0 then r 1 127 else r 128 10239 in
    let own = if address < 128 then [ address ] else [ 0xC0 lor (address lsr 8); address land 0xFF ] in
    let rec other () =
      let a = r 1 10239 in
      if a = address then other () else a
    in
    let instruction () = List.init (r 1 3) ~f:(fun _ -> r 0 255) in
    let packet () =
      match r 0 7 with
      | 0 | 1 -> own @ instruction ()
      | 2 ->
        let a = other () in
        if a < 128 then a :: instruction () else (0xC0 lor (a lsr 8)) :: (a land 0xFF) :: instruction ()
      | 3 -> [ 0xFF; 0x00 ]
      | 4 -> [ 0x00 ] @ instruction ()
      | 5 -> [ r 0x80 0xBF; r 0x80 0xFF ]
      | 6 -> [ r 0xE8 0xFE; r 0 255 ]
      | _ -> [ r 1 127; r 0 255 ]
    in
    let packets = List.init (r 3 8) ~f:(fun _ -> List.take (packet ()) 4) in
    let answers =
      List.init (r 0 3) ~f:(fun _ ->
        List.concat (List.init (r 1 3) ~f:(fun _ -> datagram12 (r 0 15) (r 0 255))))
    in
    let result =
      if trial % 3 = 0
      then (
        (* now and then a wrong checksum *)
        let sent =
          List.map packets ~f:(fun b ->
            let b = with_checksum b in
            if r 0 4 = 0 then List.mapi b ~f:(fun i x -> if i = 1 then x lxor 4 else x) else b)
        in
        check ~track:(draw_track rng sent) ~address ~answers [])
      else check ~address ~answers packets
    in
    match result with
    | Ok _ -> ()
    | Error e ->
      raise_s
        [%message
          "wrong" (trial : int) (address : int) (packets : int list list) (answers : int list list) (e : string)]
  done
;;

let%expect_test "planted bugs" =
  let track = draw_track (Random.State.make [| 217 |]) track_packets in
  (* the session for 3 and for 1234, and the drawn track *)
  let wrong p =
    List.find_map
      [ (fun () -> check ~p ~address:3 ~answers session)
      ; (fun () -> check ~p ~address:1234 ~answers session)
      ; (fun () -> check ~p ~track ~address:3 ~answers:[ datagram12 0 145 ] [])
      ]
      ~f:(fun f ->
        match f () with
        | Error e -> Some e
        | Ok _ -> None)
  in
  let fw source ~pattern ~with_ =
    let s = String.substr_replace_first source ~pattern ~with_ in
    assert (not (String.equal s source));
    s
  in
  let station ~pattern ~with_ = { programs with station = fw programs.station ~pattern ~with_ } in
  let decoder ~pattern ~with_ = { programs with decoder = fw programs.decoder ~pattern ~with_ } in
  let sender ~pattern ~with_ = { programs with sender = fw programs.sender ~pattern ~with_ } in
  let detector ~pattern ~with_ = { programs with detector = fw programs.detector ~pattern ~with_ } in
  printf "the programs as they are: %s\n" (if Option.is_some (wrong programs) then "WRONG" else "right");
  List.iter
    [ "station: the cutout 4 us early", station ~pattern:"nop [12]" ~with_:"nop [8]"
    ; "station: the cutout 32 us short", station ~pattern:"set x, 25 " ~with_:"set x, 23 "
    ; "station: N driven in the cutout", station ~pattern:"set pins, 0 [15]" ~with_:"set pins, 2 [15]"
    ; "station: 11 ones after a cutout", station ~pattern:"set y, 13 [3]" ~with_:"set y, 10 [3]"
    ; "decoder: the broadcast address answered", decoder ~pattern:"jmp !x drop3            ; the broadcast" ~with_:"nop ;"
    ; "decoder: accessory addresses taken as long", decoder ~pattern:"jmp !x drop3            ; 10xx" ~with_:"jmp !x long ;"
    ; "decoder: 0xE8-0xFF taken as long", decoder ~pattern:"jmp drop3               ; 0xE8" ~with_:"jmp long ;"
    ; "decoder: its own packets' checksum unchecked", decoder ~pattern:"jmp !x good2" ~with_:"jmp good2"
    ; "decoder: two-byte packets taken", decoder ~pattern:"jmp !osre drop2" ~with_:"nop"
    ; "decoder: a long address's second byte unread", decoder ~pattern:"set x, 1\n        mov osr, x" ~with_:"set x, 0\n        mov osr, x"
    ; "decoder: every short address its own", decoder ~pattern:"jmp x!=y other\nmine:" ~with_:"nop\nmine:"
    ; "decoder: no channel 1 after others' packets", decoder ~pattern:"set pins, 1             ; channel 1" ~with_:"set pins, 0"
    ; "sender: ADR1 every time", sender ~pattern:"        mov y, x\n" ~with_:"        nop\n"
    ; "sender: channel 1 8 us early", sender ~pattern:"set x, 18 [2]" ~with_:"set x, 16 [2]"
    ; "sender: a stop bit 2 us short", sender ~pattern:"set pins, 1 [3]         ; the stop bit" ~with_:"set pins, 1 [1]"
    ; "sender: channel 2 8 us early", sender ~pattern:"set x, 5 [3]" ~with_:"set x, 3 [3]"
    ; "sender: channel 2 after every locomotive", sender ~pattern:"wait 1 pin 4 timeout" ~with_:"wait 1 pin 3 timeout"
    ; "sender: an answer cut to two bytes", sender ~pattern:"jmp !osre w2" ~with_:"jmp done"
    ; "sender: 0x0E for the ACK", sender ~pattern:"set x, 15 " ~with_:"set x, 14 "
    ; "detector: channel 1 over at 79 us", detector ~pattern:"set x, 8 " ~with_:"set x, 4 "
    ; "detector: one byte in channel 1", detector ~pattern:"set y, 1 " ~with_:"set y, 0 "
    ; "detector: bits taken 3.5 us apart", detector ~pattern:"bit:    in pins, 1 [13]" ~with_:"bit:    in pins, 1 [11]"
    ; "detector: any fall of P a cutout", detector ~pattern:"jmp !x cut" ~with_:"jmp cut"
    ; "detector: bytes not sent left out", detector ~pattern:"over:   in null, 8" ~with_:"over:   in null, 4"
    ]
    ~f:(fun (name, p) ->
      printf "%-46s %s\n" name (match wrong p with Some _ -> "caught" | None -> "MISSED"));
  [%expect {|
    the programs as they are: right
    station: the cutout 4 us early                 caught
    station: the cutout 32 us short                caught
    station: N driven in the cutout                caught
    station: 11 ones after a cutout                caught
    decoder: the broadcast address answered        caught
    decoder: accessory addresses taken as long     caught
    decoder: 0xE8-0xFF taken as long               caught
    decoder: its own packets' checksum unchecked   caught
    decoder: two-byte packets taken                caught
    decoder: a long address's second byte unread   caught
    decoder: every short address its own           caught
    decoder: no channel 1 after others' packets    caught
    sender: ADR1 every time                        caught
    sender: channel 1 8 us early                   caught
    sender: a stop bit 2 us short                  caught
    sender: channel 2 8 us early                   caught
    sender: channel 2 after every locomotive       caught
    sender: an answer cut to two bytes             caught
    sender: 0x0E for the ACK                       caught
    detector: channel 1 over at 79 us              caught
    detector: one byte in channel 1                caught
    detector: bits taken 3.5 us apart              caught
    detector: any fall of P a cutout               caught
    detector: bytes not sent left out              caught
    |}]
;;
