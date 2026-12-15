(* BiSS-C with the chip at both ends of one point to point link: the master
   ([Firmware.bissc_master], thread 0, MA on P0, SL read on P1) and an
   encoder ([Firmware.bissc_slave], thread 1, MA read on P2, SLO on P3),
   wired MA to MA and SLO to SL, as on a board, with a line delay if
   asked. Against a reader of the two lines written here from the BiSS C
   Protocol Description (BiSS Association, Rev D2): a frame starts with a
   falling edge of MA while both lines are high; the clock is 80 kHz to
   10 MHz, each half at least 40% of a period; the slave changes SLO only
   after a rising edge, so SLO is steady while MA is low, and the bit
   after each rising edge is the level at the next falling edge. Nothing
   changes at the first rising edge (LAT); the bit after the second is the
   ACK, a 0, then 0s while the slave is busy, the start bit (1), CDS, the
   data channel (the position, the error bit and the warning bit, both
   active low) and its CRC: 6 bits, x^6 + x + 1 from 0 over the data
   channel, most significant first, sent inverted. After the CRC, 0s: the
   stop bit, and one more for each clock the master adds for a line
   delay. Then MA stays high (CDM 0) and SLO low for the slave's timeout,
   12.5 to 40 us, and SLO goes high. The master's words to its host are
   decoded and compared with what the slave was given. The cocotb test
   runs the same firmware on the RTL, read by gb16001's BiSS-C decoder for
   sigrok, which this project did not write. *)

open! Core
module Isa = Pe_model.Isa
module Asm = Pe_model.Asm
module Firmware = Pe_model.Firmware

let mhz = 10 (* the simulated clock: cycles a microsecond *)

type answer =
  { position : int
  ; error : bool
  ; warning : bool
  }
[@@deriving sexp_of, equal, compare]

type frame =
  { cds : int
  ; answer : answer
  ; crc_ok : bool
  ; busy : int (* 0s between the ACK and the start bit *)
  ; zeros : int (* 0s after the CRC: the stop bit and any clocks after it *)
  ; clock : (int * int) list (* MA's (low, high) times, in cycles, each one seen *)
  }
[@@deriving sexp_of, equal, compare]

(* The BiSS CRC-6, polynomial 0x43, from 0, over [bits] most significant
   first. *)
let crc6 bits =
  List.fold bits ~init:0 ~f:(fun crc b ->
    let fb = (crc lsr 5) lxor b land 1 in
    let crc = (crc lsl 1) land 0x3F in
    if fb = 1 then crc lxor 0x03 else crc)
;;

let channel ~bits a =
  List.init bits ~f:(fun i -> (a.position lsr (bits - 1 - i)) land 1)
  @ [ Bool.to_int (not a.error); Bool.to_int (not a.warning) ]
;;

(* The frames on the two lines, one level a cycle, as the slave sees
   them. *)
let read ~bits (ma : bool array) (slo : bool array) =
  let n = Array.length ma in
  let exception Bad of string in
  let bad fmt = ksprintf (fun s -> raise (Bad s)) fmt in
  let gap = 125 * mhz / 10 (* 12.5 us: longer than any half period *) in
  let frames = ref [] in
  let t = ref 1 in
  try
    while !t < n do
      if ma.(!t - 1) && not ma.(!t)
      then (
        let f1 = !t in
        if not slo.(f1) then bad "MA fell at %d with SLO low: the slave was not ready" f1;
        let falls = Queue.of_list [ f1 ] in
        let rises = Queue.create () in
        let rec edges f =
          let r = ref f in
          while !r < n && not ma.(!r) do
            incr r
          done;
          if !r >= n then bad "MA low to the end, from %d" f;
          Queue.enqueue rises !r;
          let g = ref !r in
          while !g < n && ma.(!g) && !g - !r <= gap do
            incr g
          done;
          if !g >= n then bad "the record ends in a frame";
          if not ma.(!g)
          then (
            Queue.enqueue falls !g;
            edges !g)
        in
        edges f1;
        let falls = Queue.to_array falls in
        let rises = Queue.to_array rises in
        let l = Array.length rises in
        for i = 0 to l - 2 do
          let p = rises.(i + 1) - rises.(i) in
          let low = rises.(i) - falls.(i) in
          let high = falls.(i + 1) - rises.(i) in
          if 10 * p < mhz || 10 * p > 125 * mhz then bad "a clock period of %d cycles at %d" p rises.(i);
          if 10 * low < 4 * p || 10 * high < 4 * p then bad "MA %d low and %d high at %d" low high rises.(i)
        done;
        let clock =
          List.init (l - 1) ~f:(fun i -> rises.(i) - falls.(i), falls.(i + 1) - rises.(i))
          |> List.dedup_and_sort ~compare:[%compare: int * int]
        in
        (* SLO steady while MA is low *)
        for i = 0 to l - 1 do
          for c = falls.(i) to rises.(i) do
            if Bool.( <> ) slo.(c) slo.(falls.(i)) then bad "SLO changed at %d, MA low" c
          done
        done;
        let last = rises.(l - 1) + (rises.(l - 1) - falls.(l - 1)) in
        let b =
          Array.init l ~f:(fun i -> Bool.to_int slo.(if i < l - 1 then falls.(i + 1) else last))
        in
        if b.(0) <> 1 then bad "SLO changed at LAT, %d" rises.(0);
        if l < 2 || b.(1) <> 0 then bad "no ACK at the second rising edge, %d" f1;
        let j = ref 2 in
        while !j < l && b.(!j) = 0 do
          incr j
        done;
        let s = !j in
        let nb = bits + 2 in
        if s + 2 + nb + 6 >= l then bad "a frame of %d bits from %d" l f1;
        let data = List.init nb ~f:(fun i -> b.(s + 2 + i)) in
        let crc = List.init 6 ~f:(fun i -> b.(s + 2 + nb + i)) in
        let rest = List.init (l - (s + 2 + nb + 6)) ~f:(fun i -> b.(s + 2 + nb + 6 + i)) in
        if List.exists rest ~f:(fun x -> x <> 0) then bad "a 1 after the CRC, frame at %d" f1;
        let value = List.fold ~init:0 ~f:(fun a x -> (a lsl 1) lor x) in
        let rl = rises.(l - 1) in
        let u = ref last in
        while !u < n && not slo.(!u) do
          incr u
        done;
        if !u >= n then bad "SLO never high again after %d" rl;
        for c = rl to !u do
          if not ma.(c) then bad "MA fell at %d, in the slave's timeout" c
        done;
        let timeout = !u - rl in
        if 10 * timeout < 125 * mhz || timeout > 40 * mhz then bad "a timeout of %d cycles" timeout;
        frames
        := { cds = b.(s + 1)
           ; answer =
               { position = value data lsr 2
               ; error = List.nth_exn data bits = 0
               ; warning = List.nth_exn data (bits + 1) = 0
               }
           ; crc_ok = value crc = crc6 data lxor 0x3F
           ; busy = s - 2
           ; zeros = List.length rest
           ; clock
           }
           :: !frames;
        t := !u)
      else incr t
    done;
    Ok (List.rev !frames)
  with
  | Bad s -> Error s
;;

(* What the master gives its host for a frame: the status (0 read, 1 a
   wrong CRC, 2 no answer, 3 the slave not ready), CDS, the data channel
   and the CRC as received. *)
type got =
  { status : int
  ; g_cds : int
  ; got : answer
  ; crc : int
  }
[@@deriving sexp_of, equal, compare]

let decode ~bits words =
  let t = bits + 11 in
  let k = List.length words in
  let v =
    List.foldi words ~init:0 ~f:(fun i acc w ->
      let b = if i < k - 1 then 16 else t % 16 in
      (acc lsl b) lor (w land ((1 lsl b) - 1)))
  in
  { status = v land 3
  ; crc = (v lsr 2) land 0x3F
  ; got =
      { position = (v lsr 10) land ((1 lsl bits) - 1)
      ; error = (v lsr 9) land 1 = 0
      ; warning = (v lsr 8) land 1 = 0
      }
  ; g_cds = (v lsr (bits + 10)) land 1
  }
;;

(* The master and the slave, [clkdiv] clocks a tick for the master (8
   ticks a period of MA) and every clock for the slave, its timeout 20 us;
   the slave given [answers] and one more (without the next answer it
   holds SLO low: not ready) and the master asked for [frames] frames,
   each request as soon as there is room, each word taken at once. Each
   line delayed [delay] cycles. [flip]: SL turned over on its way to the
   master from MA's [flip]th rising edge to the next. [sl]: no slave, and
   SL held at that level. Returns the frames read on the lines and the
   master's words, decoded. *)
let run
  ?(master = Firmware.bissc_master)
  ?(slave = Firmware.bissc_slave)
  ?(clkdiv = 2)
  ?(delay = 0)
  ?flip
  ?sl
  ~bits
  ~frames
  answers
  =
  let nb = bits + 2 in
  let limit = (10 * mhz / clkdiv) + 4 (* 80 us of clocks, and 4 *) in
  let mc =
    { (Firmware.bissc_master_config ~clkdiv ~ready:(100 * mhz / clkdiv)) with
      timeout_vector = Asm.label master "notready"
    }
  in
  let sc =
    { (Firmware.bissc_slave_config ~clkdiv:1 ~timeout:(20 * mhz)) with
      timeout_vector = Asm.label slave "frame"
    }
  in
  let alone = Option.is_some sl in
  let m =
    Isa.create_separate
      ~programs:
        (if alone then [| Asm.assemble master |] else [| Asm.assemble master; Asm.assemble slave |])
      ~pin_modes:
        (Array.init Isa.num_pins ~f:(fun i ->
           if i = 0 || i = 3 then Isa.Pin_mode.Push_pull else Input))
      ~threads:(if alone then [ mc ] else [ mc; sc ])
  in
  let mtx = Queue.of_list (List.init frames ~f:(fun _ -> Firmware.bissc_master_words ~bits:nb ~limit)) in
  let stx =
    Queue.of_list
      ((nb - 1)
       :: List.concat_map (answers @ [ { position = 0; error = false; warning = false } ]) ~f:(fun a ->
         Firmware.bissc_slave_words ~bits ~position:a.position ~error:a.error ~warning:a.warning))
  in
  let cycles = (frames * (((nb + 20) * 8 * clkdiv) + (2 * delay) + (250 * mhz))) + (100 * mhz) in
  let ma = Array.create ~len:cycles true in
  let slo = Array.create ~len:cycles true in
  let rx = Queue.create () in
  let rises = ref 0 in
  let at a c = if c < 0 then true else a.(c) in
  for c = 0 to cycles - 1 do
    (match Queue.peek mtx with
     | Some v -> if Isa.push_tx m ~thread:0 v then ignore (Queue.dequeue mtx : int option)
     | None -> ());
    if not alone
    then (
      match Queue.peek stx with
      | Some v -> if Isa.push_tx m ~thread:1 v then ignore (Queue.dequeue stx : int option)
      | None -> ());
    let out = Isa.pin_out m in
    ma.(c) <- out land 1 = 1;
    slo.(c) <- out land 8 = 8;
    if c > 0 && ma.(c) && not ma.(c - 1) then incr rises;
    let wire_sl =
      match sl with
      | Some level -> level
      | None -> at slo (c - delay)
    in
    let wire_sl = if Option.equal Int.equal flip (Some !rises) then not wire_sl else wire_sl in
    let inputs = 0xF9 lor (Bool.to_int wire_sl lsl 1) lor (Bool.to_int (at ma (c - delay)) lsl 2) in
    Isa.step m ~inputs;
    Option.iter (Isa.pop_rx m ~thread:0) ~f:(Queue.enqueue rx)
  done;
  let per = (nb + 9) / 16 + 1 in
  let words = Queue.to_list rx in
  let got =
    List.chunks_of words ~length:per
    |> List.map ~f:(fun w -> if List.length w = per then Ok (decode ~bits w) else Error w)
  in
  let mai = Array.init cycles ~f:(fun c -> at ma (c - delay)) in
  read ~bits mai slo, got
;;

let good ~clkdiv a =
  { cds = 0; answer = a; crc_ok = true; busy = 0; zeros = 1; clock = [ 4 * clkdiv, 4 * clkdiv ] }
;;

let sent ~bits a =
  Ok { status = 0; g_cds = 0; got = a; crc = crc6 (channel ~bits a) lxor 0x3F }
;;

type result = (frame list, string) Result.t * (got, int list) Result.t list
[@@deriving sexp_of, equal, compare]

let expect ?(clkdiv = 2) ~bits answers =
  Ok (List.map answers ~f:(good ~clkdiv)), List.map answers ~f:(sent ~bits)
;;

(* A 26-bit single-turn encoder (2^26 counts a turn): 1234567, its whole
   turn less one count with a warning, and half a turn with an error. *)
let session =
  [ { position = 1234567; error = false; warning = false }
  ; { position = 0x3FFFFFF; error = false; warning = true }
  ; { position = 1 lsl 25; error = true; warning = false }
  ]
;;

(* A 30-bit one (12 bits of turns, 18 a turn): the data channel exactly
   two words. *)
let session30 =
  [ { position = (4095 lsl 18) lor 1; error = false; warning = false }
  ; { position = (1 lsl 18) lor 0x2AAAA; error = true; warning = true }
  ]
;;

let%test_unit "programs: 57 and 38 words" =
  [%test_result: int * int]
    (Array.length (Asm.assemble Firmware.bissc_master), Array.length (Asm.assemble Firmware.bissc_slave))
    ~expect:(57, 38)
;;

let%test_unit "the constants are the labels" =
  [%test_result: int * int]
    (Firmware.bissc_master_notready, Firmware.bissc_slave_frame)
    ~expect:(Asm.label Firmware.bissc_master "notready", Asm.label Firmware.bissc_slave "frame")
;;

let%test_unit "the reader's CRC is the remainder of x^6 M(x) by x^6 + x + 1" =
  (* Long division, a bit at a time from the top, against the shift
     register above, on random messages; and a message followed by its
     CRC leaves 0. *)
  let divide bits =
    let n = List.length bits in
    let r = ref (List.fold bits ~init:0 ~f:(fun a b -> (a lsl 1) lor b) lsl 6) in
    for k = n + 5 downto 6 do
      if (!r lsr k) land 1 = 1 then r := !r lxor (0x43 lsl (k - 6))
    done;
    !r
  in
  Quickcheck.test
    (List.gen_with_length 40 (Int.gen_incl 0 1))
    ~trials:200
    ~sexp_of:[%sexp_of: int list]
    ~f:(fun m ->
      let c = crc6 m in
      [%test_result: int] c ~expect:(divide m);
      [%test_result: int] (crc6 (m @ List.init 6 ~f:(fun i -> (c lsr (5 - i)) land 1))) ~expect:0)
;;

let%expect_test "three frames at 625 kHz and at 250 kHz, and a 30-bit encoder" =
  [%test_result: result] (run ~bits:26 ~frames:3 session) ~expect:(expect ~bits:26 session);
  [%test_result: result] (run ~clkdiv:5 ~bits:26 ~frames:3 session) ~expect:(expect ~clkdiv:5 ~bits:26 session);
  [%test_result: result] (run ~bits:30 ~frames:2 session30) ~expect:(expect ~bits:30 session30);
  print_s [%sexp (run ~bits:26 ~frames:3 session : result)];
  [%expect {|
    ((Ok
      (((cds 0) (answer ((position 1234567) (error false) (warning false)))
        (crc_ok true) (busy 0) (zeros 1) (clock ((8 8))))
       ((cds 0) (answer ((position 67108863) (error false) (warning true)))
        (crc_ok true) (busy 0) (zeros 1) (clock ((8 8))))
       ((cds 0) (answer ((position 33554432) (error true) (warning false)))
        (crc_ok true) (busy 0) (zeros 1) (clock ((8 8))))))
     ((Ok
       ((status 0) (g_cds 0)
        (got ((position 1234567) (error false) (warning false))) (crc 1)))
      (Ok
       ((status 0) (g_cds 0)
        (got ((position 67108863) (error false) (warning true))) (crc 33)))
      (Ok
       ((status 0) (g_cds 0)
        (got ((position 33554432) (error true) (warning false))) (crc 46)))))
    |}]
;;

let%expect_test "a line delay of 2 us each way: the master adds clocks" =
  let lines, got = run ~delay:(2 * mhz) ~bits:26 ~frames:3 session in
  print_s [%sexp (Result.map lines ~f:(List.map ~f:(fun f -> f.answer, f.zeros)) : ((answer * int) list, string) Result.t)];
  [%test_result: (got, int list) Result.t list] got ~expect:(List.map session ~f:(sent ~bits:26));
  [%expect {|
    (Ok
     ((((position 1234567) (error false) (warning false)) 4)
      (((position 67108863) (error false) (warning true)) 4)
      (((position 33554432) (error true) (warning false)) 4)))
    |}]
;;

let%expect_test "a data bit turned over on its way to the master: a wrong CRC" =
  (* Rising edge 5 is the first data bit's; 5 + 3 its fourth. *)
  let lines, got = run ~flip:8 ~bits:26 ~frames:2 session in
  [%test_result: (frame list, string) Result.t] lines ~expect:(Ok (List.map (List.take session 2) ~f:(good ~clkdiv:2)));
  print_s [%sexp (got : (got, int list) Result.t list)];
  [%expect {|
    ((Ok
      ((status 1) (g_cds 0)
       (got ((position 5428871) (error false) (warning false))) (crc 1)))
     (Ok
      ((status 0) (g_cds 0)
       (got ((position 67108863) (error false) (warning true))) (crc 33))))
    |}]
;;

let%expect_test "no slave: SL high (no ACK) and SL low (not ready)" =
  print_s [%sexp (snd (run ~sl:true ~bits:26 ~frames:1 []) : (got, int list) Result.t list)];
  print_s [%sexp (snd (run ~sl:false ~bits:26 ~frames:1 []) : (got, int list) Result.t list)];
  [%expect {|
    ((Ok
      ((status 2) (g_cds 0) (got ((position 0) (error true) (warning true)))
       (crc 0))))
    ((Ok
      ((status 3) (g_cds 0) (got ((position 0) (error true) (warning true)))
       (crc 0))))
    |}]
;;

let%test_unit "random encoders and positions" =
  let gen =
    let open Quickcheck.Generator.Let_syntax in
    let%bind bits = Int.gen_incl 1 52 in
    let%bind clkdiv = Int.gen_incl 2 6 in
    let answer =
      let%bind position = Int.gen_incl 0 ((1 lsl bits) - 1) in
      let%bind error = Bool.quickcheck_generator in
      let%map warning = Bool.quickcheck_generator in
      { position; error; warning }
    in
    let%map answers = List.gen_with_length 2 answer in
    bits, clkdiv, answers
  in
  Quickcheck.test
    gen
    ~trials:20
    ~sexp_of:[%sexp_of: int * int * answer list]
    ~f:(fun (bits, clkdiv, answers) ->
      [%test_result: result] (run ~clkdiv ~bits ~frames:2 answers) ~expect:(expect ~clkdiv ~bits answers))
;;

let%expect_test "planted bugs" =
  let caught ?(master = Firmware.bissc_master) ?(slave = Firmware.bissc_slave) () =
    (not ([%equal: result] (run ~master ~slave ~bits:26 ~frames:3 session) (expect ~bits:26 session)))
    || (not ([%equal: result] (run ~master ~slave ~bits:30 ~frames:2 session30) (expect ~bits:30 session30)))
    || not
         ([%equal: (got, int list) Result.t list]
            (snd (run ~master ~slave ~flip:8 ~bits:26 ~frames:1 session))
            [ Ok { (Result.ok_exn (sent ~bits:26 (List.hd_exn session))) with status = 1; got = { (List.hd_exn session) with position = 1234567 lxor (1 lsl 22) } } ])
  in
  let fw good ~pattern ~with_ =
    let s = String.substr_replace_first good ~pattern ~with_ in
    assert (not (String.equal s good));
    s
  in
  let m = fw Firmware.bissc_master
  and s = fw Firmware.bissc_slave in
  printf "the programs as they are: %s\n" (if caught () then "WRONG" else "right");
  List.iter
    [ "MA low a tick longer for data", caught ~master:(m ~pattern:"data:   set pins, 0 [2]" ~with_:"data:   set pins, 0 [3]") ()
    ; "a CRC bit's period 7 ticks", caught ~master:(m ~pattern:"cbit:   set pins, 0 [2]" ~with_:"cbit:   set pins, 0 [1]") ()
    ; "the start bit kept as data", caught ~master:(m ~pattern:"mov isr, null           ; 1: the start bit dropped" ~with_:"nop                     ; 1: the start bit dropped") ()
    ; "the CRC not started again", caught ~master:(m ~pattern:"mov crc, null [2]" ~with_:"nop [2]") ()
    ; "five CRC bits read", caught ~master:(m ~pattern:"set x, 5" ~with_:"set x, 4") ()
    ; "the CRC's verdict ignored", caught ~master:(m ~pattern:"jmp x!=y wrong" ~with_:"nop") ()
    ; "no wait for the slave's timeout", caught ~master:(m ~pattern:"wait 1 pin 1 timeout" ~with_:"nop") ()
    ; "a 1 before the ACK taken for it", caught ~master:(m ~pattern:"jmp !x strl             ; 6: the ACK" ~with_:"jmp strl                ; 6: the ACK") ()
    ; "MA left low after the frame", caught ~master:(m ~pattern:"        mov x, crc" ~with_:"        set pins, 0\n        mov x, crc") ()
    ; "the ACK at LAT", caught ~slave:(s ~pattern:"LAT: the answer given is the one latched\n        wait 0 pin 2 timeout\n        wait 1 pin 2 timeout\n" ~with_:"LAT: the answer given is the one latched\n") ()
    ; "an ACK too short to read", caught ~slave:(s ~pattern:"        mov crc, null\n        wait 0 pin 2 timeout\n        wait 1 pin 2 timeout\n" ~with_:"        mov crc, null\n") ()
    ; "no start bit", caught ~slave:(s ~pattern:"set pins, 1             ; the start bit" ~with_:"set pins, 0             ; the start bit") ()
    ; "data changed after falling edges", caught ~slave:(s ~pattern:"bit:    wait 0 pin 2 timeout\n        wait 1 pin 2 timeout" ~with_:"bit:    wait 1 pin 2 timeout\n        wait 0 pin 2 timeout") ()
    ; "the CRC sent as it is", caught ~slave:(s ~pattern:"mov isr, crc            ; the CRC" ~with_:"mov y, crc\n        not y\n        mov isr, y              ; the CRC") ()
    ; "no stop bit held", caught ~slave:(s ~pattern:"set pins, 0             ; the stop bit" ~with_:"set pins, 1             ; the stop bit") ()
    ; "a word taken from the next answer", caught ~slave:(s ~pattern:"        jmp !y csum\n        jmp y-- more\nmore:   jmp !osre bit\n        pull                    ; the next 16 bits\n        jmp bit" ~with_:"        jmp !osre more\n        pull\nmore:   jmp y-- bit\n        jmp csum") ()
    ]
    ~f:(fun (name, c) -> printf "%-36s %s\n" name (if c then "caught" else "MISSED"));
  [%expect {|
    the programs as they are: right
    MA low a tick longer for data        caught
    a CRC bit's period 7 ticks           caught
    the start bit kept as data           caught
    the CRC not started again            caught
    five CRC bits read                   caught
    the CRC's verdict ignored            caught
    no wait for the slave's timeout      caught
    a 1 before the ACK taken for it      caught
    MA left low after the frame          caught
    the ACK at LAT                       caught
    an ACK too short to read             caught
    no start bit                         caught
    data changed after falling edges     caught
    the CRC sent as it is                caught
    no stop bit held                     caught
    a word taken from the next answer    caught
    |}]
;;
