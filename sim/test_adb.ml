(* The Apple Desktop Bus host ([Firmware.adb_host], thread 0) and keyboard
   ([Firmware.adb_keyboard], threads 1 and 2) on one wire, against a reader
   of the bus written here from Apple's ADB specification (Guide to the
   Macintosh Family Hardware): an attention of 800 us low and a sync of
   65 us high, the host's timing within 3%; a command byte in bit cells of
   100 us (3%), a 1 low for 35 us and a 0 for 65 (5%); a stop bit, a 0;
   then, if the line falls again within the stop-to-start time (140 to
   260 us after the stop bit), a data packet: a start bit (a 1), 2 to 8
   bytes and a stop bit (a 0), within 3% if the host sends it and 30% if a
   device does. The two open-drain pins are joined as on a board, so the
   bus is low when either pulls it. The cocotb test runs the same firmware
   on the RTL, judged by tmk's ADB decoder for sigrok. *)

open! Core
module Isa = Pe_model.Isa
module Asm = Pe_model.Asm
module Firmware = Pe_model.Firmware

type packet =
  { command : int
  ; data : int list option
  ; by_device : bool
  }
[@@deriving sexp_of, equal, compare]

(* Limits in microseconds, as (least, most). *)
type limits =
  { cell : int * int
  ; one : int * int
  ; zero : int * int
  }

let host = { cell = 97, 103; one = 33, 37; zero = 62, 68 }
let device = { cell = 70, 130; one = 25, 45; zero = 46, 84 }
let within (a, b) v = v >= a && v <= b

(* The bus as runs of one level: (low?, first sample, length). *)
let runs (line : bool array) =
  let n = Array.length line in
  let rec go t acc =
    if t >= n
    then List.rev acc
    else (
      let rec stop u = if u < n && Bool.equal line.(u) line.(t) then stop (u + 1) else u in
      let u = stop t in
      go u ((not line.(t), t, u - t) :: acc))
  in
  go 0 []
;;

(* What was on the bus: every exchange, or the first thing the
   specification has no place for. [us] samples a microsecond;
   [device_low] says when the keyboard's pin was pulling. *)
let read ~us ~(device_low : bool array) line =
  let r = Array.of_list (runs line) in
  let n = Array.length r in
  (* A run's length in microseconds; the line high at the end is idle. *)
  let len i =
    if i >= n
    then Int.max_value
    else (
      let low, _, l = r.(i) in
      if i = n - 1 && not low then Int.max_value else l / us)
  in
  let start i =
    let _, s, _ = r.(i) in
    s / us
  in
  (* One bit at run [i] (a low), with its high after it: the bit, and
     whether it was the last before the line went idle. *)
  let bit lim i ~last_ok =
    let l = len i
    and h = len (i + 1) in
    let v = if within lim.one l then Some 1 else if within lim.zero l then Some 0 else None in
    match v with
    | None -> Error (sprintf "a low of %d us at %d" l (start i))
    | Some v ->
      if h > 260 && last_ok
      then Ok (v, true)
      else if within lim.cell (l + h)
      then Ok (v, false)
      else Error (sprintf "a cell of %d us at %d" (l + h) (start i))
  in
  let rec exchanges i acc =
    if i >= n
    then Ok (List.rev acc)
    else (
      let low, _, _ = r.(i) in
      if not low
      then exchanges (i + 1) acc
      else if not (within (776, 824) (len i))
      then Error (sprintf "a low of %d us at %d, not an attention" (len i) (start i))
      else if not (within (63, 67) (len (i + 1)))
      then Error (sprintf "a sync of %d us" (len (i + 1)))
      else (
        let rec command k i v =
          if k = 8
          then Ok (v, i)
          else
            Result.bind (bit host i ~last_ok:false) ~f:(fun (b, _) -> command (k + 1) (i + 2) ((v lsl 1) lor b))
        in
        match command 0 (i + 2) 0 with
        | Error e -> Error e
        | Ok (command, i) ->
          if not (within host.zero (len i))
          then Error (sprintf "a stop bit %d us low" (len i))
          else (
            let gap = len (i + 1) in
            if gap > 260
            then exchanges (i + 2) ({ command; data = None; by_device = false } :: acc)
            else if gap < 140
            then Error (sprintf "a stop-to-start time of %d us" gap)
            else (
              let i = i + 2 in
              let by_device = (let _, s, _ = r.(i) in device_low.(s)) in
              let lim = if by_device then device else host in
              let rec bits i got =
                match bit lim i ~last_ok:true with
                | Error e -> Error e
                | Ok (b, true) -> Ok (List.rev (b :: got), i + 2)
                | Ok (b, false) -> bits (i + 2) (b :: got)
              in
              match bits i [] with
              | Error e -> Error e
              | Ok (bs, i) ->
                let k = List.length bs in
                if List.hd_exn bs <> 1
                then Error "a start bit of 0"
                else if List.last_exn bs <> 0
                then Error "a stop bit of 1"
                else if (k - 2) % 8 <> 0 || k < 18 || k > 66
                then Error (sprintf "%d bits in a data packet" k)
                else (
                  let body = Array.of_list (List.sub bs ~pos:1 ~len:(k - 2)) in
                  let data =
                    List.init ((k - 2) / 8) ~f:(fun j ->
                      List.fold (List.range 0 8) ~init:0 ~f:(fun v b -> (v lsl 1) lor body.((8 * j) + b)))
                  in
                  exchanges i ({ command; data = Some data; by_device } :: acc))))))
  in
  exchanges 0 []
;;

type step =
  | Talk of int * int (* address, register *)
  | Listen of int * int * int list
  | Flush of int
  | Keys of int * int (* a reply for the keyboard *)

(* The chip as host and keyboard, [us] clocks a microsecond (CLKDIV 5 us):
   the bus as the reader sees it, the host's RX words and the keyboard's. *)
let simulate
  ?(host_source = Firmware.adb_host)
  ?(keyboard_source = Firmware.adb_keyboard ~address:2)
  ?(us = 1)
  steps
  =
  let hp = Asm.assemble host_source
  and kp = Asm.assemble keyboard_source in
  let clkdiv = 5 * us in
  let m =
    Isa.create_separate
      ~programs:[| hp; kp; kp |]
      ~pin_modes:
        (Array.init Isa.num_pins ~f:(function
          | 0 | 1 -> Isa.Pin_mode.Open_drain
          | 2 -> Push_pull
          | _ -> Input))
      ~threads:
        [ { (Firmware.adb_host_config ~clkdiv) with timeout_vector = Asm.label host_source "tmo" }
        ; { (Firmware.adb_keyboard_config ~clkdiv) with
            start = Asm.label keyboard_source "start"
          ; timeout_vector = Asm.label keyboard_source "attn"
          }
        ; Firmware.adb_mailbox_config ~clkdiv
        ]
  in
  let tx = Array.init 3 ~f:(fun _ -> Queue.create ()) in
  let pushed = Array.create ~len:3 0 in
  let line = Queue.create ()
  and dev = Queue.create ()
  and host_rx = Queue.create ()
  and kb_rx = Queue.create () in
  let cycle () =
    for th = 0 to 2 do
      (* The mailbox's word only after the reply it stands for. *)
      if th < 2 || pushed.(2) < pushed.(1)
      then (
        match Queue.peek tx.(th) with
        | Some v when Isa.push_tx m ~thread:th v ->
          ignore (Queue.dequeue tx.(th) : int option);
          pushed.(th) <- pushed.(th) + 1
        | _ -> ())
    done;
    let out = Isa.pin_out m in
    let bus = out land 3 = 3 in
    Queue.enqueue line bus;
    Queue.enqueue dev (out land 2 = 0);
    Isa.step m ~inputs:(if bus then 0xFF else 0xFC);
    Option.iter (Isa.pop_rx m ~thread:0) ~f:(Queue.enqueue host_rx);
    Option.iter (Isa.pop_rx m ~thread:1) ~f:(Queue.enqueue kb_rx)
  in
  let run_until ~max f =
    let rec go k = if k < max && not (f ()) then (cycle (); go (k + 1)) in
    go 0
  in
  let ms = 1000 * us in
  List.iter steps ~f:(function
    | Keys (a, b) ->
      let w1, w2 = Firmware.adb_keyboard_words a b in
      Queue.enqueue tx.(1) w1;
      Queue.enqueue tx.(2) w2
    | step ->
      let command, data =
        match step with
        | Talk (a, r) -> (a lsl 4) lor 0xC lor r, []
        | Listen (a, r, d) -> (a lsl 4) lor 0x8 lor r, d
        | Flush a -> (a lsl 4) lor 1, []
        | Keys _ -> assert false
      in
      Queue.enqueue_all tx.(0) (Firmware.adb_host_words ~data command);
      (match step with
       | Talk _ ->
         let seen = Queue.length host_rx in
         run_until ~max:(20 * ms) (fun () ->
           List.exists (List.drop (Queue.to_list host_rx) seen) ~f:(fun w -> w > 0xFF))
       | _ ->
         run_until ~max:(20 * ms) (fun () -> Queue.is_empty tx.(0));
         run_until ~max:(5 * ms) (fun () -> false)));
  run_until ~max:(2 * ms) (fun () -> false);
  Queue.to_array line, Queue.to_array dev, Queue.to_list host_rx, Queue.to_list kb_rx
;;

let run ?host_source ?keyboard_source ?(us = 1) steps =
  let line, device_low, host_rx, kb_rx = simulate ?host_source ?keyboard_source ~us steps in
  read ~us ~device_low line, host_rx, kb_rx
;;

(* H and I pressed; Caps Lock's light on; both let go; nothing new; a
   Talk to address 3, where nothing is; Shift pressed. ADB key codes:
   0x04 H, 0x22 I, 0x38 Shift, bit 7 set when a key goes up. *)
let session =
  [ Keys (0x04, 0x22)
  ; Keys (0x84, 0xA2)
  ; Talk (2, 0)
  ; Listen (2, 2, [ 0xFF; 0xFD ])
  ; Talk (2, 0)
  ; Talk (2, 0)
  ; Talk (3, 0)
  ; Keys (0x38, 0xFF)
  ; Talk (2, 0)
  ]
;;

let reply n = 0xFFFD - (8 * n)

let expected =
  ( Ok
      [ { command = 0x2C; data = Some [ 0x04; 0x22 ]; by_device = true }
      ; { command = 0x2A; data = Some [ 0xFF; 0xFD ]; by_device = false }
      ; { command = 0x2C; data = Some [ 0x84; 0xA2 ]; by_device = true }
      ; { command = 0x2C; data = None; by_device = false }
      ; { command = 0x3C; data = None; by_device = false }
      ; { command = 0x2C; data = Some [ 0x38; 0xFF ]; by_device = true }
      ]
  , [ 0x04; 0x22; reply 2; 0x84; 0xA2; reply 2; 0xFFFF; 0xFFFF; 0x38; 0xFF; reply 2 ]
  , [ 0xFFFD ] )
;;

type result = (packet list, string) Result.t * int list * int list [@@deriving sexp_of, equal, compare]

let%test_unit "the driver's constants" =
  [%test_result: int list]
    [ Firmware.adb_host_tmo; Firmware.adb_keyboard_start; Firmware.adb_keyboard_attn ]
    ~expect:[ 42; 5; 8 ]
;;

let%test_unit "programs: 45 and 61 words" =
  [%test_result: int list]
    [ Array.length (Asm.assemble Firmware.adb_host); Array.length (Asm.assemble (Firmware.adb_keyboard ~address:2)) ]
    ~expect:[ 45; 61 ]
;;

let%expect_test "a keyboard session, at 1 and 2 clocks a microsecond" =
  List.iter [ 1; 2 ] ~f:(fun us -> [%test_result: result] (run ~us session) ~expect:expected);
  let r, h, k = run session in
  (match r with
   | Error e -> print_endline e
   | Ok ps ->
     List.iter ps ~f:(fun p ->
       printf
         "%02X %-6s %s\n"
         p.command
         (match p.data with
          | None -> ""
          | Some _ -> if p.by_device then "device" else "host")
         (Option.value_map p.data ~default:"" ~f:(fun d -> String.concat ~sep:" " (List.map d ~f:(sprintf "%02X"))))));
  printf "host RX: %s\n" (String.concat ~sep:" " (List.map h ~f:(sprintf "%02X")));
  printf "keyboard RX: %s\n" (String.concat ~sep:" " (List.map k ~f:(sprintf "%04X")));
  (* Every low on the bus, and each stop-to-start time: from a stop bit's
     rise to the data packet's fall. *)
  let line, _, _, _ = simulate session in
  let rs = runs line in
  let lows = List.filter_map rs ~f:(fun (low, _, l) -> Option.some_if low l) in
  printf "lows (us): %s\n" (String.concat ~sep:" " (List.map (List.dedup_and_sort lows ~compare) ~f:Int.to_string));
  let gaps =
    List.filter_map rs ~f:(fun (low, _, l) -> Option.some_if ((not low) && l > 100 && l < 300) l)
  in
  printf "stop-to-start (us): %s\n" (String.concat ~sep:" " (List.map gaps ~f:Int.to_string));
  [%expect {|
    2C device 04 22
    2A host   FF FD
    2C device 84 A2
    2C
    3C
    2C device 38 FF
    host RX: 04 22 FFED 84 A2 FFED FFFF FFFF 38 FF FFED
    keyboard RX: FFFD
    lows (us): 35 65 800
    stop-to-start (us): 200 200 200 200
    |}]
;;

let%test_unit "random keys, lights and Listen data for others" =
  Quickcheck.test
    (Quickcheck.Generator.tuple3
       (Quickcheck.Generator.list_with_length 4 (Int.gen_incl 0 255))
       (Quickcheck.Generator.list_with_length 8 (Int.gen_incl 0 255))
       (Int.gen_incl 2 8))
    ~trials:12
    ~sexp_of:[%sexp_of: int list * int list * int]
    ~f:(fun (keys, data, n) ->
      let k = Array.of_list keys in
      let others = List.take data n in
      let steps =
        [ Keys (k.(0), k.(1)); Talk (2, 0); Listen (2, 2, [ k.(2); k.(3) ]); Listen (5, 1, others); Flush (2); Talk (2, 0) ]
      in
      [%test_result: result]
        (run steps)
        ~expect:
          ( Ok
              [ { command = 0x2C; data = Some [ k.(0); k.(1) ]; by_device = true }
              ; { command = 0x2A; data = Some [ k.(2); k.(3) ]; by_device = false }
              ; { command = 0x59; data = Some others; by_device = false }
              ; { command = 0x21; data = None; by_device = false }
              ; { command = 0x2C; data = None; by_device = false }
              ]
          , [ k.(0); k.(1); reply 2; 0xFFFF ]
          , [ (k.(2) lsl 8) lor k.(3) ] ))
;;

let%expect_test "planted bugs" =
  let caught ?(host_source = Firmware.adb_host) ?(keyboard_source = Firmware.adb_keyboard ~address:2) () =
    not ([%equal: result] (run ~host_source ~keyboard_source session) expected)
  in
  let fw good ~pattern ~with_ =
    let s = String.substr_replace_first good ~pattern ~with_ in
    assert (not (String.equal s good));
    s
  in
  let host ~pattern ~with_ = `Host (fw Firmware.adb_host ~pattern ~with_) in
  let kb ~pattern ~with_ = `Keyboard (fw (Firmware.adb_keyboard ~address:2) ~pattern ~with_) in
  printf "the programs as they are: %s\n" (if caught () then "WRONG" else "right");
  List.iter
    [ "host: an attention of 700 us", host ~pattern:"set y, 14 " ~with_:"set y, 12 "
    ; "host: a sync of 75 us", host ~pattern:"set pins, 1 [10]" ~with_:"set pins, 1 [12]"
    ; "host: every cell 105 us", host ~pattern:"bit:    set pins, 0 [5]" ~with_:"bit:    set pins, 0 [6]"
    ; "host: a 0 only 60 us low", host ~pattern:"zero:   nop [5]" ~with_:"zero:   nop [4]"
    ; "host: the stop bit a 1", host ~pattern:"set pins, 0 [12]" ~with_:"set pins, 0 [6]"
    ; "host: Listen data 120 us after the stop bit", host ~pattern:"        nop [15]                ; 22..37\n" ~with_:""
    ; "host: a Listen's start bit a 0", host ~pattern:"set x, 1                ; 20" ~with_:"set x, 0                ; 20"
    ; "host: a reply read 25 us into each bit", host ~pattern:"jmp y-- rd [7]" ~with_:"jmp y-- rd [3]"
    ; "host: the end word a cell short", host ~pattern:"tmo:    jmp y-- fin" ~with_:"tmo:    jmp fin"
    ; "keyboard: built for address 3", `Keyboard (Firmware.adb_keyboard ~address:3)
    ; "keyboard: a reply 125 us after the stop bit", kb ~pattern:"set x, 1 [15]" ~with_:"set x, 1 [0]"
    ; "keyboard: a command read 25 us into each bit", kb ~pattern:"nop [8]" ~with_:"nop [4]"
    ; "keyboard: a 1 held low 50 us", kb ~pattern:"set pins, 1 [5]" ~with_:"nop [2]\n        set pins, 1 [2]"
    ; "keyboard: no stop bit after a reply", kb ~pattern:"        set pins, 0 [12]        ; 0..12: the stop bit, a 0\n        set pins, 1             ; 13\n" ~with_:""
    ; "keyboard: no look for a waiting reply", kb ~pattern:"jmp !x start            ; 12" ~with_:"nop                     ; 12"
    ; "keyboard: P2 left high when a reply is taken", kb ~pattern:"mov pins, null" ~with_:"nop"
    ; "keyboard: the lights read a bit short", kb ~pattern:"set y, 15" ~with_:"set y, 14"
    ; "keyboard: Listen 3 taken for Listen 2", kb ~pattern:"set x, 6" ~with_:"set x, 5"
    ]
    ~f:(fun (name, source) ->
      let c =
        match source with
        | `Host host_source -> caught ~host_source ()
        | `Keyboard keyboard_source -> caught ~keyboard_source ()
      in
      printf "%-46s %s\n" name (if c then "caught" else "MISSED"));
  [%expect {|
    the programs as they are: right
    host: an attention of 700 us                   caught
    host: a sync of 75 us                          caught
    host: every cell 105 us                        caught
    host: a 0 only 60 us low                       caught
    host: the stop bit a 1                         caught
    host: Listen data 120 us after the stop bit    caught
    host: a Listen's start bit a 0                 caught
    host: a reply read 25 us into each bit         caught
    host: the end word a cell short                caught
    keyboard: built for address 3                  caught
    keyboard: a reply 125 us after the stop bit    caught
    keyboard: a command read 25 us into each bit   caught
    keyboard: a 1 held low 50 us                   caught
    keyboard: no stop bit after a reply            caught
    keyboard: no look for a waiting reply          caught
    keyboard: P2 left high when a reply is taken   caught
    keyboard: the lights read a bit short          caught
    keyboard: Listen 3 taken for Listen 2          caught
    |}]
;;
