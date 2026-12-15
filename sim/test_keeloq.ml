(* KeeLoq code hopping, as the HCS300 and HCS301 encoders send it, with the
   cipher computed on the chip: [Firmware.keeloq_cipher] (thread 0),
   [Firmware.keeloq_tx] (thread 1, chained), [Firmware.keeloq_key] (thread
   2) and [Firmware.keeloq_low] (thread 3). They are checked against two
   things written here from the descriptions, not from the firmware:

   - KeeLoq itself, as a 32-bit nonlinear feedback shift register (the new
     bit is NLF(t31, t26, t20, t9, t1) xor t16 xor t0 xor the key's bit n
     mod 64, NLF the table 0x3A5C742E, 528 rounds), with its inverse, and
     the test vector key 0x5CEC6701B79FD949, plaintext 0xF741E2DB,
     ciphertext 0xE44F4CDF;
   - a reader of the RF pin written from the HCS301 data sheet (DS21143):
     a preamble of 12 high pulses of 1 TE with 1 TE low between, a header
     of 10 TE low, 66 bits of 3 TE each (a 1 is 1 TE high and 2 TE low, a 0
     2 TE high and 1 TE low), sent bit 0 first: 32 of hopping code, 28 of
     serial number, S3, S0, S1, S2, VLOW and RPT; then a guard time of 39
     TE low. Every time is checked to the cycle.

   The cocotb test runs the same firmware on the RTL, read by two KeeLoq
   decoders for sigrok that this project did not write. *)

open! Core
module Isa = Pe_model.Isa
module Asm = Pe_model.Asm
module Firmware = Pe_model.Firmware

let nlf = 0x3A5C742E
let bit x n = (x lsr n) land 1
let key_bit key n = Int64.(to_int_exn (shift_right_logical key Int.(n land 63) land 1L))

let encrypt ~key plaintext =
  let x = ref plaintext in
  for n = 0 to 527 do
    let t = !x in
    let f = bit nlf (bit t 1 + (2 * bit t 9) + (4 * bit t 20) + (8 * bit t 26) + (16 * bit t 31)) in
    x := (t lsr 1) lor ((f lxor bit t 16 lxor bit t 0 lxor key_bit key n) lsl 31)
  done;
  !x
;;

(* Round n backwards: the state t(n+1) .. t(n+32) gives back t(n). *)
let decrypt ~key ciphertext =
  let x = ref ciphertext in
  for n = 527 downto 0 do
    let t = !x in
    let f = bit nlf (bit t 0 + (2 * bit t 8) + (4 * bit t 19) + (8 * bit t 25) + (16 * bit t 30)) in
    let t0 = bit t 31 lxor f lxor bit t 15 lxor key_bit key n in
    x := ((t lsl 1) lor t0) land 0xFFFF_FFFF
  done;
  !x
;;

let%test_unit "the KeeLoq test vector, both ways" =
  let key = 0x5CEC6701B79FD949L in
  [%test_result: int] (encrypt ~key 0xF741E2DB) ~expect:0xE44F4CDF;
  [%test_result: int] (decrypt ~key 0xE44F4CDF) ~expect:0xF741E2DB
;;

type word =
  { plaintext : int
  ; serial : int
  ; buttons : int (* S3 S2 S1 S0, S0 in bit 0 *)
  ; vlow : bool
  ; rpt : bool
  }
[@@deriving sexp_of]

(* What the reader finds: a code word, with the guard time after it (the
   low time after its last bit) in cycles when another follows, or what
   was wrong. S3 S2 S1 S0 are [buttons] from bit 3 down. *)
type frame =
  | Code of
      { hop : int
      ; serial : int
      ; buttons : int
      ; vlow : bool
      ; rpt : bool
      ; guard : int option
      }
  | Bad of string
[@@deriving sexp_of, equal, compare]

(* The runs of one level on the pin, as (level, start, length). *)
let runs rf =
  let n = Array.length rf in
  let out = Queue.create () in
  let start = ref 0 in
  for i = 1 to n do
    if i = n || Bool.( <> ) rf.(i) rf.(!start)
    then (
      Queue.enqueue out (rf.(!start), !start, i - !start);
      start := i)
  done;
  Queue.to_array out
;;

(* Code words on the RF pin, [te] cycles to a TE. The pin before the
   first rising edge is not looked at. *)
let read ~te rf =
  let r = runs rf in
  let n = Array.length r in
  let out = Queue.create () in
  let level i = let l, _, _ = r.(i) in l
  and start i = let _, s, _ = r.(i) in s
  and len i = let _, _, l = r.(i) in l in
  (* A code word from run [i], a rising edge: [Ok (frame, next run)]. *)
  let word i =
    let fail k msg = Error (k, sprintf "at %d: %s" (if k < n then start k else -1) msg) in
    let rec preamble k p =
      if k >= n
      then fail k "cut off"
      else if p = 23
      then
        if level k || len k <> 10 * te
        then fail k "no header of 10 TE low"
        else Ok (k + 1)
      else if len k <> te || Bool.( <> ) (level k) (p % 2 = 0)
      then fail k (sprintf "preamble: element %d not 1 TE" p)
      else preamble (k + 1) (p + 1)
    in
    let v = Array.create ~len:66 0 in
    let rec bits k b =
      if b = 66
      then Ok k
      else if k + 1 >= n
      then fail k "cut off"
      else (
        let h = len k
        and l = len (k + 1) in
        let last = b = 65 in
        if not (level k)
        then fail k "bit not high"
        else if h <> te && h <> 2 * te
        then fail k (sprintf "bit %d high for %d cycles" b h)
        else if (not last) && h + l <> 3 * te
        then fail k (sprintf "bit %d of %d cycles" b (h + l))
        else if last && h + l < 3 * te
        then fail k "last bit short"
        else (
          v.(b) <- Bool.to_int (h = te);
          bits (k + 2) (b + 1)))
    in
    match preamble i 0 with
    | Error e -> Error e
    | Ok k ->
      (match bits k 0 with
       | Error e -> Error e
       | Ok k ->
         (* Bits [lo] to [lo + w - 1], the first the least significant. *)
         let f lo w = List.foldi (Array.to_list (Array.sub v ~pos:lo ~len:w)) ~init:0 ~f:(fun j a b -> a lor (b lsl j)) in
         let guard = if k >= n then None else Some (len (k - 2) + len (k - 1) - (3 * te)) in
         Ok
           ( Code
               { hop = f 0 32
               ; serial = f 32 28
               ; buttons = (f 60 1 lsl 3) lor (f 63 1 lsl 2) lor (f 62 1 lsl 1) lor f 61 1
               ; vlow = f 64 1 = 1
               ; rpt = f 65 1 = 1
               ; guard
               }
           , k ))
  in
  let rec go i =
    if i < n
    then
      if not (level i)
      then go (i + 1)
      else (
        match word i with
        | Ok (frame, k) ->
          Queue.enqueue out frame;
          go k
        | Error (k, msg) ->
          Queue.enqueue out (Bad msg);
          go (max (i + 1) k))
  in
  (* Skip the pin's level before the transmitter first drives it low. *)
  go (if n > 0 && level 0 then 1 else 0);
  Queue.to_list out
;;

let configs ~cipher ~key_ring ~clkdiv ~tx_clkdiv =
  [ { (Firmware.keeloq_cipher_config ~clkdiv) with
      start = Asm.label cipher "start"
    ; timeout_vector = Asm.label cipher "done"
    }
  ; Firmware.keeloq_tx_config ~clkdiv:tx_clkdiv
  ; { (Firmware.keeloq_key_config ~clkdiv) with timeout_vector = Asm.label key_ring "done" }
  ; Firmware.keeloq_low_config ~clkdiv
  ]
;;

(* The RF pin, a level a cycle, for code words sent with [key]. *)
let run_rf
  ?(cipher = Firmware.keeloq_cipher)
  ?(tx = Firmware.keeloq_tx)
  ?(key_ring = Firmware.keeloq_key)
  ?(low = Firmware.keeloq_low)
  ?(clkdiv = 1)
  ?(tx_clkdiv = 8)
  ~key
  ~words
  ()
  =
  let pin_modes =
    Array.init Isa.num_pins ~f:(fun i -> if i < 7 then Isa.Pin_mode.Push_pull else Input)
  in
  let m =
    Isa.create_separate
      ~programs:(Array.map [| cipher; tx; key_ring; low |] ~f:Asm.assemble)
      ~pin_modes
      ~threads:(configs ~cipher ~key_ring ~clkdiv ~tx_clkdiv)
  in
  Isa.set_chain m true;
  let tx0 = Queue.create ()
  and tx2 = Queue.of_list (Firmware.keeloq_key_words key)
  and tx3 = Queue.create () in
  List.iter words ~f:(fun w ->
    let a, b =
      Firmware.keeloq_words ~vlow:w.vlow ~rpt:w.rpt ~serial:w.serial ~buttons:w.buttons w.plaintext
    in
    List.iter a ~f:(Queue.enqueue tx0);
    List.iter b ~f:(Queue.enqueue tx3));
  let te = 16 * tx_clkdiv in
  let n = (600 * clkdiv) + (530 * 36 * clkdiv) + (List.length words * 270 * te) + (2 * te) in
  let rf = Array.create ~len:n false in
  for c = 0 to n - 1 do
    let feed q thread =
      match Queue.peek q with
      | Some v -> if Isa.push_tx m ~thread v then ignore (Queue.dequeue q : int option)
      | None -> ()
    in
    feed tx0 0;
    feed tx2 2;
    feed tx3 3;
    rf.(c) <- (Isa.pin_out m lsr 6) land 1 = 1;
    Isa.step m ~inputs:0
  done;
  rf, te
;;

let run ?cipher ?tx ?key_ring ?low ?clkdiv ?tx_clkdiv ~key ~words () =
  let rf, te = run_rf ?cipher ?tx ?key_ring ?low ?clkdiv ?tx_clkdiv ~key ~words () in
  read ~te rf
;;

(* What the reader should find: each word, encrypted with [key], 39 TE of
   guard time after each but the last. *)
let expect ?(tx_clkdiv = 8) ~key words =
  List.mapi words ~f:(fun i w ->
    Code
      { hop = encrypt ~key w.plaintext
      ; serial = w.serial
      ; buttons = w.buttons
      ; vlow = w.vlow
      ; rpt = w.rpt
      ; guard = (if i = List.length words - 1 then None else Some (39 * 16 * tx_clkdiv))
      })
;;

let key = 0x5CEC6701B79FD949L

let words =
  [ { plaintext = Firmware.keeloq_plaintext ~buttons:0b0010 ~disc:0x2E5 0x0005
    ; serial = 0x5A1C2E5
    ; buttons = 0b0010
    ; vlow = false
    ; rpt = false
    }
  ; { plaintext = Firmware.keeloq_plaintext ~buttons:0b0010 ~disc:0x2E5 0x0006
    ; serial = 0x5A1C2E5
    ; buttons = 0b0010
    ; vlow = false
    ; rpt = true
    }
  ; { plaintext = 0xF741E2DB
    ; serial = 0x0000001
    ; buttons = 0b1111
    ; vlow = true
    ; rpt = false
    }
  ]
;;

let show ?(tx_clkdiv = 8) frames =
  let te = 16 * tx_clkdiv in
  List.iter frames ~f:(function
    | Code c ->
      let p = decrypt ~key c.hop in
      printf
        "hop %08X serial %07X S3-S0 %d%d%d%d VLOW %d RPT %d guard %s; plaintext %08X\n"
        c.hop
        c.serial
        (bit c.buttons 3)
        (bit c.buttons 2)
        (bit c.buttons 1)
        (bit c.buttons 0)
        (Bool.to_int c.vlow)
        (Bool.to_int c.rpt)
        (Option.value_map c.guard ~default:"-" ~f:(fun g ->
           if g % te = 0 then sprintf "%d TE" (g / te) else sprintf "%d cycles" g))
        p
    | Bad s -> printf "BAD %s\n" s)
;;

let%expect_test "three code words, the test vector's among them" =
  let frames = run ~key ~words () in
  show frames;
  [%test_result: frame list] frames ~expect:(expect ~key words);
  [%expect {|
    hop 17050CCE serial 5A1C2E5 S3-S0 0010 VLOW 0 RPT 0 guard 39 TE; plaintext 42E50005
    hop 014EBADA serial 5A1C2E5 S3-S0 0010 VLOW 0 RPT 1 guard 39 TE; plaintext 42E50006
    hop E44F4CDF serial 0000001 S3-S0 1111 VLOW 1 RPT 0 guard -; plaintext F741E2DB
    |}]
;;

(* The cipher's round fills its first page but for one word, a [nop]
   that is never run: the rest of it is in the second page, where it
   starts. The host driver (host/coded_protocols.py) has the addresses
   printed here. *)
let%expect_test "programs: 93 + 38 + 35 + 41 instructions" =
  let cipher = Asm.assemble Firmware.keeloq_cipher in
  printf "word 63 of the cipher: %s\n" (Isa.Instruction.to_string cipher.(63));
  printf
    "cipher %d + 1, tx %d, key %d, low %d\n"
    (Array.length cipher - 1)
    (Array.length (Asm.assemble Firmware.keeloq_tx))
    (Array.length (Asm.assemble Firmware.keeloq_key))
    (Array.length (Asm.assemble Firmware.keeloq_low));
  printf
    "cipher starts at %d, timeout vector %d; key timeout vector %d\n"
    Firmware.keeloq_cipher_start
    Firmware.keeloq_cipher_done
    Firmware.keeloq_key_done;
  [%expect {|
    word 63 of the cipher: nop
    cipher 93 + 1, tx 38, key 35, low 41
    cipher starts at 64, timeout vector 66; key timeout vector 25
    |}]
;;

let%expect_test "the cipher threads at CLKDIV 1 to 4" =
  List.iter [ 1; 2; 3; 4 ] ~f:(fun clkdiv ->
    let tx_clkdiv = 8 * clkdiv in
    let frames = run ~clkdiv ~tx_clkdiv ~key ~words () in
    printf "CLKDIV %d: %s\n" clkdiv (if [%equal: frame list] frames (expect ~tx_clkdiv ~key words) then "right" else "WRONG"));
  [%expect {|
    CLKDIV 1: right
    CLKDIV 2: right
    CLKDIV 3: right
    CLKDIV 4: right
    |}]
;;

let%expect_test "no code words: RF stays low" =
  let rf, _ = run_rf ~key ~words:[] () in
  printf "rising edges after the first cycles: %d\n" (Array.count (Array.filteri rf ~f:(fun i v -> i > 100 && v && not rf.(i - 1))) ~f:Fn.id);
  [%expect {| rising edges after the first cycles: 0 |}]
;;

let gen_word =
  let open Quickcheck.Let_syntax in
  let%map plaintext = Int.gen_incl 0 0xFFFF_FFFF
  and serial = Int.gen_incl 0 0xFFF_FFFF
  and buttons = Int.gen_incl 0 15
  and vlow = Bool.quickcheck_generator
  and rpt = Bool.quickcheck_generator in
  { plaintext; serial; buttons; vlow; rpt }
;;

let%test_unit "random keys and code words" =
  Quickcheck.test
    (Quickcheck.Generator.tuple3
       Int64.quickcheck_generator
       (Quickcheck.Generator.list_with_length 2 gen_word)
       (Int.gen_incl 1 2))
    ~trials:20
    ~sexp_of:[%sexp_of: Int64.t * word list * int]
    ~f:(fun (key, words, clkdiv) ->
      let tx_clkdiv = 8 * clkdiv in
      [%test_result: frame list]
        (run ~clkdiv ~tx_clkdiv ~key ~words ())
        ~expect:(expect ~tx_clkdiv ~key words))
;;

let%expect_test "planted bugs" =
  let caught ?cipher ?tx ?key_ring ?low () =
    not ([%equal: frame list] (run ?cipher ?tx ?key_ring ?low ~key ~words ()) (expect ~key words))
  in
  let fw good ~pattern ~with_ =
    let s = String.substr_replace_first good ~pattern ~with_ in
    assert (not (String.equal s good));
    s
  in
  let c = fw Firmware.keeloq_cipher
  and t = fw Firmware.keeloq_tx
  and k = fw Firmware.keeloq_key
  and l = fw Firmware.keeloq_low in
  printf "the programs as they are: %s\n" (if caught () then "WRONG" else "right");
  List.iter
    [ "NLF: 1 1 1 gives 2, not 3", caught ~cipher:(c ~pattern:"set y, 3                ; 12" ~with_:"set y, 2                ; 12") ()
    ; "b is t(n+25)", caught ~cipher:(c ~pattern:"out null, 5             ; 6" ~with_:"out null, 4             ; 6") ()
    ; "e is t(n)", caught ~cipher:(c ~pattern:"set y, 4                ; 16" ~with_:"set y, 2                ; 16") ()
    ; "t(n+16) not added", caught ~cipher:(c ~pattern:"out null, 1             ; 29" ~with_:"nop                     ; 29") ()
    ; "the key bit not added", caught ~cipher:(c ~pattern:"out null, 1             ; 31" ~with_:"nop                     ; 31") ()
    ; "a round a cycle short for 0 0 0", caught ~cipher:(c ~pattern:"set y, 14 [1]" ~with_:"set y, 14") ()
    ; "VLOW and RPT not moved up", caught ~cipher:(c ~pattern:"in null, 14\n        in x, 2" ~with_:"in x, 2\n        in null, 14") ()
    ; "low: d is t(n+8) after round 0", caught ~low:(l ~pattern:"out null, 9\n        out x, 1\n        jmp !x zero" ~with_:"out null, 8\n        out x, 1\n        jmp !x zero") ()
    ; "low: 272 rounds", caught ~low:(l ~pattern:"in null, 10" ~with_:"in null, 11") ()
    ; "low: the ciphertext sent 2 cycles early", caught ~low:(l ~pattern:"set pins, 0 [8]" ~with_:"set pins, 0 [6]") ()
    ; "key: the words turned the wrong way", caught ~key_ring:(k ~pattern:"mov osr, x              ; 16 bits" ~with_:"mov osr, y              ; 16 bits") ()
    ; "key: not turned back after a code word", caught ~key_ring:(k ~pattern:"mov crc, null\nback:" ~with_:"jmp ready\nback:") ()
    ; "tx: 11 preamble pulses", caught ~tx:(t ~pattern:"set x, 11" ~with_:"set x, 10") ()
    ; "tx: a header of 143 ticks, not 160", caught ~tx:(t ~pattern:"set x, 7 " ~with_:"set x, 6 ") ()
    ; "tx: a 0 high a tick short", caught ~tx:(t ~pattern:"zero:   nop [15]" ~with_:"zero:   nop [14]") ()
    ; "tx: a short guard time", caught ~tx:(t ~pattern:"set x, 18" ~with_:"set x, 17") ()
    ; "tx: VLOW sent as RPT", caught ~tx:(t ~pattern:"out null, 14" ~with_:"out null, 13") ()
    ]
    ~f:(fun (name, c) -> printf "%-42s %s\n" name (if c then "caught" else "MISSED"));
  [%expect {|
    the programs as they are: right
    NLF: 1 1 1 gives 2, not 3                  caught
    b is t(n+25)                               caught
    e is t(n)                                  caught
    t(n+16) not added                          caught
    the key bit not added                      caught
    a round a cycle short for 0 0 0            caught
    VLOW and RPT not moved up                  caught
    low: d is t(n+8) after round 0             caught
    low: 272 rounds                            caught
    low: the ciphertext sent 2 cycles early    caught
    key: the words turned the wrong way        caught
    key: not turned back after a code word     caught
    tx: 11 preamble pulses                     caught
    tx: a header of 143 ticks, not 160         caught
    tx: a 0 high a tick short                  caught
    tx: a short guard time                     caught
    tx: VLOW sent as RPT                       caught
    |}]
;;
