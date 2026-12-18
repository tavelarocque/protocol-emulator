(* The LEGO Power Functions IR transmitter ([Firmware.lego_pf]) against a
   receiver written here from LEGO's "LEGO Power Functions RC" document,
   version 1.20. The LED, a tick at a time (half a period of 38 kHz), is
   cut into marks; every mark must be 6 whole periods of the carrier, lit
   half of each. As the document's receiver does, each bit is timed from
   the start of one mark to the start of the next and taken by its ranges:
   316 to 526 us a 0, 526 to 947 us a 1, 947 to 1579 us a start or stop
   bit. A message is a start bit, 16 bits most significant first and a stop
   bit, and is good when its last nibble is 0xF xor the other three. Then
   the document's rules for sending: five equal messages for a key, the
   first (4 - Ch) tm after it, then 5 tm, 5 tm, (6 + 2 Ch) tm and
   (6 + 2 Ch) tm start to start, tm being 16 ms; the program claims these
   exactly, in ticks. The cocotb test runs the same firmware on the RTL
   with IRMP (sigrok's ir_irmp) reading what a receiver module makes of
   the LED. *)

open! Core
module Isa = Pe_model.Isa
module Asm = Pe_model.Asm
module Firmware = Pe_model.Firmware

let tick_us = 1e6 /. 76_000. (* half a period of 38 kHz *)
let tm = 1216 (* 16 ms: 608 periods, in ticks *)

(* The LED, tick by tick (CLKDIV 1: a step of the model is a tick), while
   [words] are sent, each as soon as the FIFO has room. *)
let led ?(source = Firmware.lego_pf) ~ticks words =
  let m =
    Isa.create
      ~program:(Asm.assemble source)
      ~pin_modes:(Array.init Isa.num_pins ~f:(fun i -> if i = 0 then Isa.Pin_mode.Push_pull else Input))
      ~threads:[ { (Firmware.lego_pf_config ~clkdiv:1) with timeout_vector = Asm.label source "tv" } ]
  in
  let pending = Queue.of_list words in
  Array.init ticks ~f:(fun _ ->
    (match Queue.peek pending with
     | Some v -> if Isa.push_tx m ~thread:0 v then ignore (Queue.dequeue pending : int option)
     | None -> ());
    Isa.step m ~inputs:0;
    Isa.lines m ~inputs:0 land 1 = 1)
;;

type message =
  { start : int (* the tick its start bit's mark begins *)
  ; toggle : int (* the first bit: the address bit in Combo PWM mode *)
  ; escape : int
  ; channel : int (* 1 to 4 *)
  ; nibble2 : int
  ; nibble3 : int
  ; lrc_ok : bool
  }
[@@deriving sexp_of, equal, compare]

(* The receiver: the marks, then the messages, then any error found. *)
let receive trace =
  let errors = ref [] in
  let error s = if not (List.mem !errors s ~equal:String.equal) then errors := s :: !errors in
  let n = Array.length trace in
  let rises = List.filter (List.range 1 n) ~f:(fun i -> trace.(i) && not trace.(i - 1)) in
  (* A mark: rises two ticks apart, each lit for one tick. *)
  List.iter rises ~f:(fun r -> if r + 1 < n && trace.(r + 1) then error "lit for more than half a period");
  let marks = List.group rises ~break:(fun a b -> b - a > 2) in
  List.iter marks ~f:(fun g ->
    if List.length g <> 6 then error (sprintf "a mark of %d periods" (List.length g)));
  let starts = Array.of_list (List.map marks ~f:List.hd_exn) in
  let kind i =
    (* from mark i to the next, by the document's ranges *)
    if i + 1 >= Array.length starts
    then `Stop
    else (
      let us = Float.of_int (starts.(i + 1) - starts.(i)) *. tick_us in
      if Float.(us >= 316. && us < 526.)
      then `Bit 0
      else if Float.(us >= 526. && us < 947.)
      then `Bit 1
      else if Float.(us >= 947. && us <= 1579.)
      then `Start
      else if Float.(us > 1579.)
      then `Stop
      else `Bad)
  in
  let messages = ref [] in
  let rec go i =
    if i < Array.length starts
    then (
      match kind i with
      | `Start ->
        let bits = List.init 16 ~f:(fun k -> kind (i + 1 + k)) in
        if List.for_all bits ~f:(function `Bit _ -> true | _ -> false)
           && (match kind (i + 17) with `Start | `Stop -> true | _ -> false)
        then (
          let v = List.fold bits ~init:0 ~f:(fun acc b -> match b with `Bit b -> (acc lsl 1) lor b | _ -> acc) in
          let nib k = (v lsr (12 - (4 * k))) land 0xF in
          messages
          := { start = starts.(i)
             ; toggle = v lsr 15
             ; escape = (v lsr 14) land 1
             ; channel = ((v lsr 12) land 3) + 1
             ; nibble2 = nib 1
             ; nibble3 = nib 2
             ; lrc_ok = nib 3 = 0xF lxor nib 0 lxor nib 1 lxor nib 2
             }
             :: !messages;
          go (i + 18))
        else (
          error (sprintf "a message that is not 16 bits at tick %d" starts.(i));
          go (i + 1))
      | _ ->
        error (sprintf "a mark that is not a message's at tick %d" starts.(i));
        go (i + 1))
  in
  go 0;
  List.rev !messages, List.rev !errors
;;

(* Each key press: its 12 bits, and the five messages the document asks
   for, timed from the first: the first (4 - Ch) tm and 21 ticks after the
   word is taken (the program's work on it), then 5, 5, 6 + 2 Ch and
   6 + 2 Ch tm. [at]: the tick the word is taken. *)
let schedule ~at ch =
  let first = at + ((4 - ch) * tm) + 21 in
  List.folding_map [ 0; 5; 5; 6 + (2 * ch); 6 + (2 * ch) ] ~init:first ~f:(fun t g ->
    let t = t + (g * tm) in
    t, t)
;;

type key =
  { toggle : bool
  ; escape : bool
  ; channel : int (* 1 to 4 *)
  ; nibble2 : int
  ; nibble3 : int
  }
[@@deriving sexp_of]

let words keys =
  List.concat_map keys ~f:(fun (k : key) ->
    Firmware.lego_pf_words
      ~toggle:k.toggle
      ~escape:k.escape
      ~channel:(k.channel - 1)
      ~nibble2:k.nibble2
      ~nibble3:k.nibble3)
;;

(* The messages a key's word should become: [at] is when the word is
   taken, and the next word is taken 1197 ticks (15.75 ms) after the fifth
   message starts, when its stop bit and the time to read it again are
   over. *)
let expected keys =
  let _, l =
    List.fold keys ~init:(0, []) ~f:(fun (at, acc) (k : key) ->
      let starts = schedule ~at k.channel in
      let ms =
        List.map starts ~f:(fun start ->
          { start
          ; toggle = Bool.to_int k.toggle
          ; escape = Bool.to_int k.escape
          ; channel = k.channel
          ; nibble2 = k.nibble2
          ; nibble3 = k.nibble3
          ; lrc_ok = true
          })
      in
      List.last_exn starts + 1197, List.rev_append ms acc)
  in
  List.rev l
;;

(* Long enough for every key's five messages and the quiet after. *)
let ticks keys = List.sum (module Int) keys ~f:(fun (k : key) -> (4 - k.channel + 26 + (4 * k.channel)) * tm) + 4000

let result ?source keys = receive (led ?source ~ticks:(ticks keys) (words keys))

(* Combo direct on channel 1 (B forward, A backward), Single output PWM on
   channel 2 (B, forward step 5) with the address bit set, Combo PWM on
   channel 4 (B float, A backward step 1), and Extended mode's increment on
   channel 3 with the toggle bit set. *)
let keys =
  [ { toggle = false; escape = false; channel = 1; nibble2 = 0b0001; nibble3 = 0b0110 }
  ; { toggle = true; escape = false; channel = 2; nibble2 = 0b1101; nibble3 = 0b0101 }
  ; { toggle = false; escape = true; channel = 4; nibble2 = 0b0000; nibble3 = 0b1111 }
  ; { toggle = true; escape = false; channel = 3; nibble2 = 0b0000; nibble3 = 0b0001 }
  ]
;;

let%test_unit "program: 85 instructions, and 9 nops that fill page 0" =
  [%test_result: int] (Array.length (Asm.assemble Firmware.lego_pf)) ~expect:94

(* host/misc_protocols.py's LegoPfTx.TV *)
let%test_unit "the timeout vector is tv, word 19" =
  [%test_result: int list] [ Firmware.lego_pf_tv; Asm.label Firmware.lego_pf "tv" ] ~expect:[ 19; 19 ]
;;

let%expect_test "four keys: the words, the messages, and their times" =
  printf "words: %s\n" (String.concat ~sep:" " (List.map (words keys) ~f:(sprintf "%04x")));
  let messages, errors = result keys in
  List.iter messages ~f:(fun (m : message) ->
    printf
      "%7d  T%d E%d channel %d  %x %x  LRC %s\n"
      m.start
      m.toggle
      m.escape
      m.channel
      m.nibble2
      m.nibble3
      (if m.lrc_ok then "good" else "BAD"));
  printf !"errors: %{sexp:string list}\n" errors;
  [%test_result: message list] messages ~expect:(expected keys);
  [%expect {|
    words: 0160 9d50 70f0 a010
       3669  T0 E0 channel 1  1 6  LRC good
       9749  T0 E0 channel 1  1 6  LRC good
      15829  T0 E0 channel 1  1 6  LRC good
      25557  T0 E0 channel 1  1 6  LRC good
      35285  T0 E0 channel 1  1 6  LRC good
      38935  T1 E0 channel 2  d 5  LRC good
      45015  T1 E0 channel 2  d 5  LRC good
      51095  T1 E0 channel 2  d 5  LRC good
      63255  T1 E0 channel 2  d 5  LRC good
      75415  T1 E0 channel 2  d 5  LRC good
      76633  T0 E1 channel 4  0 f  LRC good
      82713  T0 E1 channel 4  0 f  LRC good
      88793  T0 E1 channel 4  0 f  LRC good
     105817  T0 E1 channel 4  0 f  LRC good
     122841  T0 E1 channel 4  0 f  LRC good
     125275  T1 E0 channel 3  0 1  LRC good
     131355  T1 E0 channel 3  0 1  LRC good
     137435  T1 E0 channel 3  0 1  LRC good
     152027  T1 E0 channel 3  0 1  LRC good
     166619  T1 E0 channel 3  0 1  LRC good
    errors: ()
    |}]
;;

let%test_unit "random keys, every message where the document puts it" =
  Quickcheck.test
    (Quickcheck.Generator.list_with_length
       2
       (let open Quickcheck.Generator.Let_syntax in
        let%map toggle = Bool.quickcheck_generator
        and escape = Bool.quickcheck_generator
        and channel = Int.gen_incl 1 4
        and nibble2 = Int.gen_incl 0 15
        and nibble3 = Int.gen_incl 0 15 in
        { toggle; escape; channel; nibble2; nibble3 }))
    ~trials:20
    ~sexp_of:[%sexp_of: key list]
    ~f:(fun ks -> [%test_result: message list * string list] (result ks) ~expect:(expected ks, []))
;;

let%expect_test "planted bugs" =
  let two = [ List.nth_exn keys 0; List.nth_exn keys 2 ] in
  let caught source =
    not ([%equal: message list * string list] (result ~source two) (expected two, []))
  in
  let fw ~pattern ~with_ =
    let s = String.substr_replace_first Firmware.lego_pf ~pattern ~with_ in
    assert (not (String.equal s Firmware.lego_pf));
    s
  in
  printf "the program as it is: %s\n" (if caught Firmware.lego_pf then "WRONG" else "right");
  List.iter
    [ "the LRC without its 0xF", fw ~pattern:"set y, 15           side 0" ~with_:"set y, 0            side 0"
    ; "the LRC without nibble 3", fw ~pattern:"xor y, x            side 0      ; Y: the LRC" ~with_:"nop                 side 0      ; Y: the LRC"
    ; "a 1's pause a period short", fw ~pattern:"set x, 8            side 0 [2]" ~with_:"set x, 8            side 0 [0]"
    ; "a 0's mark of 5 periods", fw ~pattern:"zero:   set x, 4 " ~with_:"zero:   set x, 3 "
    ; "the carrier lit three quarters", fw ~pattern:"sm:     nop                 side 1" ~with_:"sm:     nop                 side 1 [1]"
    ; "the start bit's pause short", fw ~pattern:"set x, 17           side 0 [1]" ~with_:"set x, 16           side 0 [1]"
    ; "four messages, not five", fw ~pattern:"set x, 4            side 0      ; the ISR" ~with_:"set x, 8            side 0      ; the ISR"
    ; "every gap 5 tm", fw ~pattern:"jmp !x long         side 0" ~with_:"nop                 side 0"
    ; "the long gap blind to the channel", fw ~pattern:"and x, y            side 0" ~with_:"set x, 0            side 0"
    ; "a 0 not counted after the message", fw ~pattern:"zz:     set x, 6 " ~with_:"zz:     set x, 5 "
    ; "no wait before the first message", fw ~pattern:"out x, 2            side 0      ; X: 3 - CC" ~with_:"set x, 0            side 0      ; X: 3 - CC"
    ; "a unit a tick long", fw ~pattern:"jmp x-- wt          side 0" ~with_:"jmp x-- wt          side 0 [1]"
    ]
    ~f:(fun (name, source) -> printf "%-36s %s\n" name (if caught source then "caught" else "MISSED"));
  [%expect {|
    the program as it is: right
    the LRC without its 0xF              caught
    the LRC without nibble 3             caught
    a 1's pause a period short           caught
    a 0's mark of 5 periods              caught
    the carrier lit three quarters       caught
    the start bit's pause short          caught
    four messages, not five              caught
    every gap 5 tm                       caught
    the long gap blind to the channel    caught
    a 0 not counted after the message    caught
    no wait before the first message     caught
    a unit a tick long                   caught
    |}]
;;
