(* Directed scenarios for coverage closure.

   Each scenario here was written by an AI assistant from the
   cross-coverage report of the random differential test: the report listed
   the bins random programs hit rarely or never, and the assistant wrote a
   small two-thread program and stimulus aimed at each. Nothing here is
   trusted on its own say-so. Every scenario runs through the same lockstep
   harness as the random trials (sim/lockstep.ml), so the reference model
   judges every cycle; sim/test_closure.ml checks which bins each scenario
   actually hit and which planted RTL bugs it catches. A scenario that hits
   nothing new or catches nothing would show up there.

   [target] records what the scenario was written to reach, so the report
   can show whether it did. *)

open! Core
module Isa = Pe_model.Isa
module Asm = Pe_model.Asm
module Scenario = Lockstep.Scenario

type t =
  { scenario : Scenario.t
  ; target : string list (* the bins or bugs it was written for *)
  }

let all_push_pull = Array.create ~len:Isa.num_pins Isa.Pin_mode.Push_pull
let all_input = Array.create ~len:Isa.num_pins Isa.Pin_mode.Input

(* Two programs, each assembled at its origin and given its own config
   (with [start] set to the origin), linked into one image, loaded into both threads' memories. *)
let make
  ?(chain = false)
  ?(sync_bypass = 0)
  ?(modes = all_push_pull)
  ?(enabled = [| true; true |])
  ?(enables = Scenario.Script [])
  ?(writes = [])
  ?(rates = [ 0, 0; 0, 0 ])
  ?(buffer = Scenario.no_buffer)
  ?(sampler = Isa.Sampler_config.off)
  ?(capture = Isa.Capture_config.off)
  ?(pins = Scenario.Random_pins)
  ?(inj_script = [])
  ?(cycles = 400)
  ~name
  ~target
  threads
  =
  let assembled =
    List.map threads ~f:(fun (origin, source, (config : Isa.Thread_config.t)) ->
      origin, Asm.assemble ~origin source, { config with start = origin })
  in
  let image = Asm.link (List.map assembled ~f:(fun (o, p, _) -> o, p)) in
  let words =
    Array.init Isa.program_size ~f:(fun a ->
      if a < Array.length image then Isa.Instruction.encode image.(a) else 0)
  in
  { scenario =
      { Scenario.name
      ; words = Array.init Lockstep.Rtl.num_threads ~f:(fun _ -> Array.copy words)
      ; configs =
          (* A scenario names the threads it uses; the rest stay disabled
             with their reset configuration. *)
          List.map assembled ~f:(fun (_, _, c) -> c)
          @ List.init
              (Lockstep.Rtl.num_threads - List.length assembled)
              ~f:(fun _ -> Isa.Thread_config.default)
      ; modes
      ; chain
      ; sync_bypass
      ; enabled =
          Array.append
            enabled
            (Array.create ~len:(Lockstep.Rtl.num_threads - Array.length enabled) false)
      ; enables
      ; writes
      ; rates = rates @ List.init (Lockstep.Rtl.num_threads - List.length rates) ~f:(fun _ -> 0, 0)
      ; buffer
      ; capture
      ; sampler
      ; sampler_random = false
      ; pins
      ; inj_script
      ; inj_random = false
      ; cycles
      }
  ; target
  }
;;

let cfg = Isa.Thread_config.default

let pin_fight =
  make
    ~name:"pins: two threads fight over overlapping pins"
    ~target:[ "pins: both threads write the same pin"; "Pin_priority_inverted" ]
    [ ( 0
      , {|
lp:     set pins, 21
        set pins, 10
        jmp lp
|}
      , { cfg with set_base = 2; set_count = 5 } )
    ; ( 3
      , {|
lp:     set pins, 10 [1]
        mov pins, null
        jmp lp
|}
      , { cfg with set_base = 3; set_count = 5; out_base = 0; out_count = 8 } )
    ]
;;

(* A producer pushing every 3 cycles into a consumer pulling every 15: the
   chain backs up, so thread 1's TX FIFO passes through every level and
   then thread 0's PUSH stalls behind it. *)
let chain_backpressure =
  make
    ~name:"chain: fast producer, slow divided consumer"
    ~target:
      [ "chain: move into thread 1 TX holding 0"
      ; "chain: move into thread 1 TX holding 1"
      ; "chain: move into thread 1 TX holding 2"
      ; "chain: move into thread 1 TX holding 3"
      ; "chain: thread 0 PUSH stalled behind a full chain"
      ; "Chain_ignores_full"
      ]
    ~chain:true
    [ ( 0
      , {|
lp:     in x, 16
        push
        jmp x-- lp
        set x, 31
        jmp lp
|}
      , cfg )
    ; ( 5
      , {|
lp:     pull
        out y, 16 [2]
        jmp lp
|}
      , { cfg with clkdiv = 3 } )
    ]
;;

(* Producer and consumer at similar rates, so words are moving, being
   pushed and being pulled in the same cycles. Both loops are bursty on
   purpose: the first version used two-instruction loops on both sides,
   which ran phase-locked (moves always on odd cycles, pushes and pulls on
   even ones), and the closure check rejected it for missing its targets. *)
let chain_streaming ~consumer_clkdiv =
  make
    ~name:(sprintf "chain: streaming, consumer CLKDIV %d" consumer_clkdiv)
    ~target:
      [ "chain: move in a cycle thread 1 pulls"; "chain: move in a cycle thread 0 pushes" ]
    ~chain:true
    [ ( 0
      , {|
lp:     push
        push
        push
        jmp lp
|}
      , cfg )
    ; ( 4
      , {|
lp:     pull
        pull
        jmp lp
|}
      , { cfg with clkdiv = consumer_clkdiv } )
    ]
;;

let divided_timing =
  make
    ~name:"divider: timeouts, delays and side-set on divided threads"
    ~target:
      [ "divider: timed wait expires on a divided thread"
      ; "divider: delay counted on a divided thread"
      ; "divider: side-set on a divided thread"
      ; "side-set: driven during a stall"
      ]
    ~modes:
      (Array.init Isa.num_pins ~f:(fun p ->
         if p < 2 then Isa.Pin_mode.Input else Push_pull))
    ~pins:(Square { period = 7; mask = 0b10 })
    ~rates:[ 0, 0; 0, 50 ]
    [ ( 0
      , {|
        .side_set 1
top:    set pins, 1             side 1 [3]
        wait 1 pin 0 timeout    side 0
        jmp top                 side 1
|}
      , { cfg with
          clkdiv = 3
        ; sideset_base = 7
        ; sideset_count = 1
        ; set_base = 6
        ; timeout = 4
        ; timeout_vector = 0
        } )
    ; ( 3
      , {|
        .side_set 2
top:    wait 1 pin 1 timeout    side 3 [1]
        in pins, 2              side 0
        push                    side 1
        jmp top                 side 2
|}
      , { cfg with
          clkdiv = 2
        ; sideset_base = 4
        ; sideset_count = 2
        ; timeout = 7
        ; timeout_vector = 3
        } )
    ]
;;

let enable_mid_flight =
  make
    ~name:"enable: threads disabled mid-delay, mid-wait and between ticks"
    ~target:
      [ "enable: disabled during a delay"
      ; "enable: disabled during a timed wait"
      ; "enable: disabled between divider ticks"
      ]
    ~modes:all_input
    ~pins:(Constant 0)
    ~enables:
      (Script
         [ 20, 0, false; 30, 0, true; 47, 0, false; 55, 0, true; 61, 0, false; 70, 0, true
         ; 25, 1, false; 40, 1, true; 90, 1, false; 100, 1, true
         ])
    ~cycles:200
    [ 0, {|
top:    nop [15]
        jmp top
|}, { cfg with clkdiv = 3 }
    ; ( 2
      , {|
top:    wait 1 pin 0 timeout
        jmp top
|}
      , { cfg with timeout = 1000; timeout_vector = 2 } )
    ]
;;

let both_fifos_stalled =
  make
    ~name:"fifo: one thread starved, the other blocked"
    ~target:[ "fifo: both threads stalled on FIFOs" ]
    [ 0, {|
lp:     pull
        jmp lp
|}, cfg
    ; 2, {|
lp:     push
        jmp lp
|}, cfg
    ]
;;

(* Exercises in thread 1 exactly the datapath behaviours the planted bugs
   corrupt, while thread 0 runs different code at a different address. *)
let thread1_datapath =
  make
    ~name:"thread 1: X decrement, delays, SET width, partial PUSH, timed wait"
    ~target:
      [ "Xdec_never_decrements"
      ; "Wait_timeout_ignores_budget"
      ; "Delay_field_ignored"
      ; "Set_pins_count_off_by_one"
      ; "Push_not_right_justified"
      ; "Fetch_port_crossed"
      ]
    ~modes:all_input
    ~pins:(Constant 0)
    ~rates:[ 0, 0; 0, 100 ]
    [ 0, {|
lp:     set y, 1
        nop
        jmp lp
|}, cfg
    ; ( 3
      , {|
top:    set x, 3
lp:     jmp x-- lp
        set pins, 5 [2]
        in x, 5
        push
        wait 1 pin 0 timeout
        jmp top
|}
      , { cfg with set_base = 2; set_count = 3; threshold = 16; timeout = 3; timeout_vector = 3 }
      )
    ]
;;

(* Reads every pin, every cycle, into X and Y, so the cycle a level is seen
   is directly visible in the compared state. Half the pins bypass the
   synchroniser, half do not. Added after the first eight scenarios all
   missed a planted synchroniser bug: none of them read pins in a way where
   two cycles of delay changed the outcome. *)
let synchroniser_timing =
  make
    ~name:"synchroniser: pins read every cycle, half of them bypassed"
    ~target:[ "Sync_bypass_inverted" ]
    ~modes:all_input
    ~sync_bypass:0x0F
    [ 0, {|
lp:     mov x, pins
        mov y, pins
        jmp lp
|}, cfg
    ; 3, {|
lp:     in pins, 8
        mov y, isr
        jmp lp
|}, { cfg with in_base = 2 }
    ]
;;

(* Thread 1 runs MSB first in both directions: OUT from the top of words the
   host pushes, IN into the bottom, partial words pushed. *)
let msb_first =
  make
    ~name:"thread 1: MSB-first OUT, IN and partial PUSH"
    ~target:[ "Push_ignores_in_direction" ]
    ~modes:all_input
    ~rates:[ 0, 0; 30, 100 ]
    [ 0, {|
lp:     nop
        jmp lp
|}, cfg
    ; ( 2
      , {|
top:    pull
        out x, 5
        in x, 5
        out y, 3
        in y, 3
        push
        jmp top
|}
      , { cfg with out_msb_first = true; in_msb_first = true; threshold = 16 } )
    ]
;;

(* Thread 0 jumps to the next page and back with [set page]. Thread 1
   starts near the end of page 1 and runs off it into page 2, where its
   jump must still land in page 1: PAGE is the page START is in, not the
   page the pc has reached. *)
let pages =
  make
    ~name:"pages: a jump lands in PAGE, set by START and by set page"
    ~target:[ "Jump_ignores_page" ]
    [ ( 62
      , {|
back:   set page, 1
        jmp far
far:    set pins, 5
        set page, 0
        jmp back
|}
      , { cfg with set_base = 0; set_count = 3 } )
    ; ( 122
      , {|
top:    set pins, 1
        nop
        nop
        nop
        nop
        nop
        set pins, 2
        jmp top
|}
      , { cfg with set_base = 4; set_count = 2 } )
    ]
;;

(* The host rewrites thread 1's first instruction three times. While the
   thread is stopped the write lands, and enabling it on the very next
   cycle must still run the new word, a cycle later than it would
   otherwise start. While it runs, the write must change nothing. *)
let program_writes =
  let word source = Isa.Instruction.encode (Asm.assemble source).(0) in
  make
    ~name:"program writes: stopped thread, running thread, and the hold after"
    ~target:[ "Write_lands_while_running"; "No_hold_after_write" ]
    ~enabled:[| true; false |]
    ~enables:(Script [ 11, 1, true; 60, 1, false; 81, 1, true ])
    ~writes:
      [ 10, 0b10, 8, word "set pins, 2"
      ; 40, 0b10, 8, word "set pins, 1"
      ; 41, 0b10, 9, word "jmp 8"
      ; 80, 0b11, 8, word "set pins, 3"
      ]
    ~cycles:160
    [ ( 0
      , {|
lp:     set pins, 1
        set pins, 0
        jmp lp
|}
      , { cfg with set_base = 0; set_count = 1 } )
    ; ( 8
      , {|
lp:     set pins, 0
        set y, 3
        jmp lp
|}
      , { cfg with set_base = 4; set_count = 2 } )
    ]
;;

(* Thread 1 has no pull or push anywhere: autopull and autopush move the
   words. The host is slow at both ends, so the OUT finds the TX FIFO empty
   and the IN finds the RX FIFO full, again and again. *)
let autos =
  make
    ~name:"thread 1: autopull and autopush with a slow host at both ends"
    ~target:[ "Autopull_ignores_empty"; "Autopush_ignores_full" ]
    ~modes:all_input
    ~rates:[ 0, 0; 20, 20 ]
    [ 0, {|
lp:     nop
        jmp lp
|}, cfg
    ; ( 2
      , {|
lp:     out x, 4
        in x, 4
        jmp lp
|}
      , { cfg with threshold = 8; autopull = true; autopush = true } )
    ]
;;

(* Thread 1's CRC register follows OUT, MSB first and several bits at a
   time, so the first bit shifted is not the lowest. It is read, which must
   stop it, shifted past, and started again. *)
let crc =
  make
    ~name:"thread 1: the CRC register followed, read, stopped and restarted"
    ~target:[ "Crc_ignores_direction"; "Crc_read_keeps_running" ]
    ~modes:all_input
    ~rates:[ 0, 0; 40, 0 ]
    [ 0, {|
lp:     nop
        jmp lp
|}, cfg
    ; ( 2
      , {|
top:    pull
        out x, 3
        out y, 5
        mov x, crc
        out y, 4
        mov crc, null
        out x, 2
        jmp top
|}
      , { cfg with
          threshold = 16
        ; out_msb_first = true
        ; crc_poly = 0xEDB88320
        ; crc_init = 0x1234_5678
        ; crc_invert = true
        } )
    ]
;;

(* The buffer plays twelve words into a thread that takes one every
   eighteen cycles, so the FIFO is full most of the time, and the words
   run off the end of the memory and round to its start. Then it must
   stop. *)
let buffer_plays =
  make
    ~name:"buffer: plays into a slow thread, across the end of the memory, and stops"
    ~target:[ "Play_ignores_full"; "Play_past_end" ]
    ~buffer:
      { Scenario.no_buffer with
        mode = Play
      ; thread = 0
      ; first = Isa.buffer_size - 4
      ; loaded = List.init 12 ~f:(fun k -> 0x1100 + k)
      ; length = 12
      }
    [ 0, {|
lp:     pull [7]
        mov x, osr [7]
        jmp lp
|}, { cfg with threshold = 16 }
    ; 3, {|
lp:     nop
        jmp lp
|}, cfg
    ]
;;

(* Thread 1 pushes a count and the buffer records it, while the host keeps
   trying to pop the same FIFO, which is no longer its to pop. *)
let buffer_records =
  make
    ~name:"buffer: records from thread 1 while the host tries to pop it"
    ~target:[ "Record_keeps_host_pop" ]
    ~rates:[ 0, 0; 0, 50 ]
    ~buffer:{ Scenario.no_buffer with mode = Record; thread = 1; first = 100; length = 20 }
    [ 0, {|
lp:     nop
        jmp lp
|}, cfg
    ; ( 2
      , {|
        set x, 31
lp:     in x, 16
        push
        jmp x-- lp
end:    jmp end
|}
      , { cfg with threshold = 16 } )
    ]
;;

(* The host stores a word and sets the buffer playing in the very next
   cycle. The memory was not asked for a word in the cycle of the write, so
   that cycle has nothing to play. *)
let buffer_write_then_play =
  make
    ~name:"buffer: set playing in the cycle after a write"
    ~target:[ "Play_after_write" ]
    ~buffer:
      { Scenario.no_buffer with
        first = 10
      ; loaded = [ 0x2201; 0x2202; 0x2203 ]
      ; length = 8
      ; script = [ 20, Write 0x22AA; 21, Mode (Play, 0) ]
      }
    [ 0, {|
lp:     pull
        mov x, osr
        jmp lp
|}, { cfg with threshold = 16 }
    ; 3, {|
lp:     nop
        jmp lp
|}, cfg
    ]
;;

(* The bit sampler in front of the Ethernet receive program: a short
   Manchester transmission on pin 2, eight samples to the bit, starting on a
   falling clock edge so that edges fall on either sample of a cycle. It is
   a preamble byte, the delimiter 0xD5 and three bytes of data. One edge
   between two bits shows a sample late, at the fifth sample after the
   middle edge, which is the last place it is still ignored. Then the line
   stays high and the carrier is lost.

   The recovered bits reach thread 0 as a level on pin 2 and a pulse on pin
   3; it shifts them in and the buffer records the words. Thread 1 watches
   the same pulse, so a pulse on the wrong pin is seen at once. *)
let sampler_receives =
  let pin = Pe_model.Firmware.eth_rx_data_pin in
  let bits_of byte = List.init 8 ~f:(fun k -> (byte lsr k) land 1) in
  let bits = List.concat_map [ 0x55; 0xD5; 0xA7; 0x00; 0xFF ] ~f:bits_of in
  let samples =
    (* a 1 is low then high, a 0 high then low; four samples to the half *)
    List.concat_map bits ~f:(fun b -> List.init 4 ~f:(fun _ -> b = 0) @ List.init 4 ~f:(fun _ -> b = 1))
    @ List.init 24 ~f:(fun _ -> true)
    |> Array.of_list
  in
  (* The delimiter ends 1, 1: the line falls where the second begins. That
     is sample 8 * 15; it now shows at the next one. *)
  samples.(8 * 15) <- samples.((8 * 15) - 1);
  let quiet = List.init 21 ~f:(fun _ -> false) in
  let levels = Array.of_list (quiet @ Array.to_list samples @ quiet) in
  let at k = if k < Array.length levels && levels.(k) then 1 lsl pin else 0 in
  let wave = Array.init ((Array.length levels + 1) / 2) ~f:(fun c -> at (2 * c), at ((2 * c) + 1)) in
  make
    ~name:"sampler: a Manchester line recovered, taken by a thread and recorded"
    ~target:
      [ "Sampler_samples_swapped"
      ; "Sampler_blank_one_short"
      ; "Sampler_passes_before_sync"
      ; "Sampler_keeps_carrier"
      ; "Sampler_pulse_on_wrong_pin"
      ]
    ~modes:all_input
    ~sampler:Pe_model.Firmware.eth_rx_sampler
    ~buffer:{ Scenario.no_buffer with mode = Record; thread = 0; first = 0; length = 64 }
    ~pins:(Wave wave)
    ~cycles:(Array.length wave + 60)
    [ Pe_model.Firmware.eth_rx_origin, Pe_model.Firmware.eth_rx, Pe_model.Firmware.eth_rx_config
    ; ( 20
      , {|
lp:     wait 1 pin 3
        in pins, 1
        jmp lp
|}
      , { cfg with in_base = pin; threshold = 16; autopush = true } )
    ]
;;

(* The sampler as a slow line with one level to the bit and stuff bits needs
   it, CAN for one: a line on pin 0, a sample every 3 cycles, 8 samples to
   the bit, so a bit is 24 cycles. Every edge restarts the phase, the bit is
   taken 3 samples on, and runs of equal bits are kept time through. One
   edge comes a cycle late, between two samples.

   No more than five equal bits in a row, so the bit after five is a stuff
   bit and is taken out: after five 0s, then after the four 1s that follow
   that stuff bit (it counts as the first of them), and not after seven 1s,
   where the sixth is the same again and so nothing is stuffing until the
   next 0.

   What is left shows on pins 2 and 3, two on from the input: thread 0
   waits for the pulse on 3, which lasts the 3 cycles of a sample, lets it
   go, and takes the bit from 2, 16 to a word. Thread 1 keeps reading
   pin 0, which must still be the line itself. *)
let sampler_prescaled =
  let bits =
    [ 1; 1; 1 ]
    @ [ 0; 0; 0; 0; 0 ] @ [ 1 ] (* stuff *)
    @ [ 1; 1; 1; 1 ] @ [ 0 ] (* stuff *)
    @ [ 0; 1; 0 ]
    @ [ 1; 1; 1; 1; 1; 1; 1 ] (* too long to be stuffing *)
    @ [ 0; 1; 0; 0; 1; 1; 0; 1; 0; 1; 1; 1 ]
  in
  let levels = Array.of_list (List.concat_map bits ~f:(fun b -> List.init 24 ~f:(fun _ -> b = 1))) in
  (* the edge into the fourth bit, late *)
  levels.(24 * 3) <- levels.((24 * 3) - 1);
  let at k = if k < Array.length levels && not levels.(k) then 0 else 1 in
  let wave = Array.init (Array.length levels + 40) ~f:(fun c -> at c, at c) in
  make
    ~name:"sampler: a slow line through the prescaler, stuff bits taken out, shown on shifted pins"
    ~target:
      [ "Sampler_prescale_one_long"
      ; "Sampler_prescaled_takes_both"
      ; "Sampler_shift_ignored"
      ; "Sampler_pulse_not_held"
      ; "Sampler_stuff_one_late"
      ; "Sampler_stuff_drops_any"
      ; "Sampler_stuff_bit_not_counted"
      ]
    ~modes:all_input
    ~sampler:
      { Isa.Sampler_config.off with
        enable = true
      ; pin = 0
      ; misses = 7
      ; blank = 0
      ; sample = 3
      ; wrap = 7
      ; prescale = 3
      ; shift = 2
      ; stuff = 5
      }
    ~pins:(Wave wave)
    ~cycles:(Array.length wave)
    [ ( 0
      , {|
lp:     wait 1 pin 3
        in pins, 1
        wait 0 pin 3
        jmp lp
|}
      , { cfg with in_base = 2; threshold = 16; autopush = true } )
    ; ( 20
      , {|
lp:     in pins, 1 [6]
        jmp lp
|}
      , { cfg with in_base = 0; threshold = 16; autopush = true } )
    ]
;;

(* v2.4's bitwise ALU on both threads, with X and Y sharing 1 bits so that
   XOR, AND and OR all give different answers, each result fed to the next
   and shown on the pins. Thread 0 writes X, thread 1 writes Y. *)
let alu =
  make
    ~name:"alu: xor, and, or and not on overlapping values, both threads"
    ~target:[ "Alu_xor_uses_or" ]
    [ ( 0
      , {|
lp:     set x, 21
        set y, 15
        xor x, y
        and y, x
        or x, y
        not y
        xor y, x
        mov pins, x
        jmp lp
|}
      , { cfg with out_base = 0; out_count = 4 } )
    ; ( 20
      , {|
lp:     set y, 27
        set x, 14
        xor y, x
        or x, y
        and y, x
        not x, y
        xor x, x
        mov pins, y
        jmp lp
|}
      , { cfg with out_base = 4; out_count = 4 } )
    ]
;;

(* v2.4's on-chip capture of the pins into the packet buffer, watching
   pins 0 and 7 and waiting for pin 7 to go high. In turn: 30 cycles with
   pin 7 low, which must not start it; pin 7 high, which does; pin 0
   toggling, a word for each edge; pin 1 toggling, which is not watched and
   must write nothing; then the pins held for 320 cycles, so that the only
   word is the one after 256 quiet cycles. The threads read the pins and
   are not in the way: capture uses no FIFO. *)
let capture =
  let level c =
    if c < 30
    then 0
    else if c < 60
    then 0x80
    else if c < 100
    then 0x80 lor ((c / 5) land 1)
    else if c < 140
    then 0x80 lor (((c / 5) land 1) lsl 1)
    else 0x80
  in
  let wave = Array.init 460 ~f:(fun c -> level c, level c) in
  make
    ~name:"capture: a trigger, watched and unwatched edges, then a long quiet"
    ~target:[ "Capture_ignores_mask"; "Capture_ignores_trigger"; "Capture_delta_wraps_early" ]
    ~modes:all_input
    ~buffer:{ Scenario.no_buffer with mode = Capture; first = 0; length = 64 }
    ~capture:{ mask = 0x81; trig_pin = 7; trig_level = true; trig_en = true }
    ~pins:(Wave wave)
    ~cycles:(Array.length wave)
    [ ( 0
      , {|
lp:     in pins, 8
        jmp lp
|}
      , { cfg with in_base = 0; threshold = 16; autopush = true } )
    ; 20, {|
lp:     jmp lp
|}, cfg
    ]
;;

(* The output fault injector, armed over and over by the host on an
   unchanged firmware that toggles pins 0 and 1: either edge, rising,
   falling, an open-drain target, an edge inside a window, a disarm in the
   middle of a window, a zero-length window, and a count too large to
   finish. *)
let injector =
  let ctrl ~pin ~filter ~k = Scenario.Inj_ctrl ((k lsl 8) lor 0x20 lor (filter lsl 3) lor pin)
  and time ~offset ~length = Scenario.Inj_time ((offset lsl 8) lor length) in
  make
    ~name:"injector: armed, fired, overlapped, disarmed and rearmed on a running firmware"
    ~target:
      [ "Inj_count_early"; "Inj_count_late"; "Inj_filter_inverted"; "Inj_wrong_pin"
      ; "Inj_window_short"; "Inj_window_long"; "Inj_offset_early"; "Inj_counts_pads"
      ; "Inj_rearms"; "Inj_disarm_ignored"; "Inj_drain_high"; "Inj_off_lags"
      ; "Inj_misses_overlap"; "Inj_leaks_into_logical" ]
    ~modes:(Array.init Isa.num_pins ~f:(fun p -> if p = 1 then Isa.Pin_mode.Open_drain else Push_pull))
    ~inj_script:
      [ 5, time ~offset:0 ~length:3
      ; 6, ctrl ~pin:0 ~filter:0 ~k:2
      ; 40, time ~offset:2 ~length:3
      ; 41, ctrl ~pin:0 ~filter:1 ~k:3
      ; 90, ctrl ~pin:1 ~filter:2 ~k:1
      ; 130, time ~offset:1 ~length:20
      ; 131, ctrl ~pin:0 ~filter:0 ~k:1
      ; 140, Inj_ctrl 0
      ; 170, ctrl ~pin:0 ~filter:0 ~k:1
      ; 230, time ~offset:0 ~length:0
      ; 231, ctrl ~pin:0 ~filter:0 ~k:1
      ; 260, ctrl ~pin:0 ~filter:0 ~k:255
      ]
    [ ( 0
      , {|
lp:     set pins, 3 [2]
        set pins, 0 [4]
        set pins, 1 [1]
        set pins, 2 [6]
        jmp lp
|}
      , { cfg with set_base = 0; set_count = 2 } )
    ; 20, {|
lp:     jmp lp
|}, cfg
    ]
;;

let all =
  [ pin_fight
  ; chain_backpressure
  ; chain_streaming ~consumer_clkdiv:1
  ; chain_streaming ~consumer_clkdiv:2
  ; divided_timing
  ; enable_mid_flight
  ; both_fifos_stalled
  ; thread1_datapath
  ; synchroniser_timing
  ; msb_first
  ; pages
  ; program_writes
  ; autos
  ; crc
  ; buffer_plays
  ; buffer_records
  ; buffer_write_then_play
  ; sampler_receives
  ; sampler_prescaled
  ; alu
  ; capture
  ; injector
  ]
;;

(* Each scenario runs under a few seeds (the seed drives whatever the
   scenario leaves random: pin inputs, host push values). *)
let seeds = [ 1; 2; 3 ]

let run ?coverage ?mutation (d : t) ~seed =
  Lockstep.run ?coverage ?mutation ~rs:(Random.State.make [| seed; 7919 |]) d.scenario
;;
