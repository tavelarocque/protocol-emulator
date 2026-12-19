(* An independent specification of the whole two-thread core: everything in
   [Pe_core.create] (program memory, input synchronisers, pin levels, clock
   dividers, FIFOs, CHAIN, the order the threads write the shared pin
   register, the pads), with the spec datapath ([Spec_step]) for each
   thread.

   It is written from docs/isa.md and the reference model's [Isa.step], not
   from the RTL, and in a different style: plain functional next-state
   equations instead of [Always] blocks, every rule stated the way the
   documentation states it. What it shares with the RTL is only what the
   equivalence checker needs to line the two up: the register names and
   widths, and the FIFO's state encoding (write pointer, read pointer, level,
   four storage words). Hardcaml's checker cuts both circuits at their
   registers and pairs them by name, so the two must hold the same state in
   the same form; the logic that computes the next state from it is what is
   compared.

   sim/test_formal.ml proves the RTL core equal to this, for every state of
   every register and every input, in one clock. *)

open! Core
open! Hardcaml
open! Signal
module P = Pe_hw.Pe_core
module Spec = Spec_step.Make (Signal)

let depth = 4
let bit s p = select s p p

(* A FIFO of [depth] words, from the documented rules: a push into a full
   FIFO and a pop from an empty one do nothing; full, empty, level and the
   head are as they were at the start of the cycle. *)
module Fifo = struct
  type t =
    { head : Signal.t
    ; level : Signal.t
    ; full : Signal.t
    ; empty : Signal.t
    }

  let create spec ~name ~push ~data ~pop =
    let named s n = s -- sprintf "%s_%s" name n in
    let wr_next = wire 2
    and rd_next = wire 2
    and level_next = wire 3 in
    let wr = named (reg spec wr_next) "wr"
    and rd = named (reg spec rd_next) "rd"
    and level = named (reg spec level_next) "level" in
    let full = level ==:. depth
    and empty = level ==:. 0 in
    let accepted = push &: ~:full
    and taken = pop &: ~:empty in
    wr_next <== mux2 accepted (wr +:. 1) wr;
    rd_next <== mux2 taken (rd +:. 1) rd;
    (* one in and none out: one more; one out and none in: one fewer *)
    level_next
    <== mux2 (accepted ^: taken) (mux2 accepted (level +:. 1) (level -:. 1)) level;
    let words =
      List.init depth ~f:(fun k ->
        named (reg spec ~enable:(accepted &: (wr ==:. k)) data) (sprintf "mem_%d" k))
    in
    { head = mux rd words; level; full; empty }
  ;;
end

(* [planted_chain_bug] plants a bug in this spec, not in the RTL: the CHAIN
   mover ignores a full destination FIFO. The proof must then fail, which
   shows it really compares the RTL with this file's composition logic. *)
(* The bit sampler given one sample of its pin, from the model's rules, in
   the order the model states them:

   - an edge is a sample that differs from the one before; it is accepted if
     the phase is not below [blank], and the phase then starts again;
   - otherwise, if the phase is not below [wrap], a bit time has gone by.
     With the carrier there and a miss still allowed ([misses] 7 allows any
     number) the phase starts again and the miss is counted; if not, the
     carrier is lost;
   - otherwise the phase moves on by one;
   - with no carrier there is no sync and no history;
   - a sample that leaves the phase at [sample], with the carrier there, is
     a bit: it enters the history, the history may now be the sync word,
     and the bit is passed on if the sync word had been seen before it, or
     is not asked for. *)
let sampler_sample (c : _ P.Sampler_in.t) (s : _ P.Sampler_state.t) level =
  let changed = level <>: s.last in
  let accepted = changed &: ~:(s.phase <: c.blank) in
  let bit_time_gone = ~:accepted &: ~:(s.phase <: c.wrap) in
  let counted = c.misses <>:. 7 in
  let allowed = ~:counted |: (s.missed <: c.misses) in
  let carried = bit_time_gone &: s.carrier &: allowed in
  let lost = bit_time_gone &: ~:carried in
  let moves_on = ~:accepted &: ~:bit_time_gone in
  let phase =
    priority_select_with_default
      [ { valid = accepted |: carried; value = zero 5 }
      ; { valid = moves_on; value = s.phase +:. 1 }
      ]
      ~default:s.phase
  in
  let missed =
    priority_select_with_default
      [ { valid = accepted; value = zero 3 }
      ; { valid = carried &: counted; value = s.missed +:. 1 }
      ]
      ~default:s.missed
  in
  let carrier = accepted |: (s.carrier &: ~:lost) in
  let is_taken = carrier &: (phase ==: c.sample) in
  let value = mux2 c.invert ~:level level in
  (* "The sampler counts the run of equal recovered bits. A bit that follows
     a run of exactly n and is the opposite of them is a stuff bit: it is
     not passed on, does not enter the history, and counts as the first bit
     of the next run." A bit that is the same as the run adds to it, up to
     n + 1; with no carrier there is no run. *)
  let limit = uresize c.stuff 4 in
  let differs = value ^: s.slevel in
  let stuffing = reduce ~f:( |: ) (bits_lsb c.stuff) in
  let stuff_bit = is_taken &: stuffing &: differs &: (s.run ==: limit) in
  let run =
    priority_select_with_default
      [ { valid = ~:carrier; value = zero 4 }
      ; { valid = ~:is_taken; value = s.run }
      ; { valid = differs; value = of_int ~width:4 1 }
      ; { valid = s.run >: limit; value = s.run }
      ]
      ~default:(s.run +:. 1)
  in
  let slevel =
    priority_select_with_default
      [ { valid = ~:carrier; value = gnd }; { valid = is_taken; value } ]
      ~default:s.slevel
  in
  let is_bit = is_taken &: ~:stuff_bit in
  let history = mux2 is_bit (concat_lsb [ select s.history 7 1; value ]) s.history in
  let passed = is_bit &: mux2 c.sync_enable s.synced vdd in
  ( { P.Sampler_state.last = level
    ; phase
    ; missed
    ; carrier
    ; synced = mux2 carrier (s.synced |: (is_bit &: (history ==: c.sync))) gnd
    ; history = mux2 carrier history (zero 8)
    ; pre = s.pre
    ; run
    ; slevel
    ; data = mux2 passed value s.data
    }
  , passed )
;;

(* The injector. Each clock is one of four cases, taken in this order: a
   write of INJ_CTRL; the phase after the K-th edge; counting edges while
   armed; idle. [c] and [t] are INJ_CTRL and INJ_TIME as they will be after
   this edge, [l] the pin register and [l'] its next value. [next] returns
   the next state and whether the pad is inverted in the next clock. Written
   from that section, but by someone who had already read the RTL's
   injector, so it is a separate description and not a blind one.
   formal/legacy_mode.py checks one property without this file. *)
module Injector = struct
  module State = struct
    type 'a t =
      { remaining : 'a [@bits 8]
      ; elapsed : 'a [@bits 9]
      ; armed : 'a
      ; after : 'a
      ; fired : 'a
      ; overlap : 'a
      }
    [@@deriving hardcaml]
  end

  let next (s : _ State.t) (inj : _ P.Injector_in.t) ~l ~l' =
    let { State.remaining; elapsed; armed; after; fired; overlap } = s in
    let c = inj.ctrl and t = inj.time in
    let p = select c 2 0 and filter = select c 4 3 and k = select c 15 8 in
    let o = uresize (select t 15 8) 9 and d = uresize (select t 7 0) 9 in
    let end_ = o +: d in
    let level = mux p (bits_lsb l) and level' = mux p (bits_lsb l') in
    let e = level ^: level' in
    let passes = mux filter [ vdd; level ==:. 0; level ==:. 1; vdd ] in
    (* After the K-th edge: c counts up from it, stopping at 511. *)
    let count = mux2 (elapsed ==:. 511) elapsed (elapsed +:. 1) in
    let done_after = count >=: end_ in
    (* Counting: the K-th edge is the one that takes [remaining] from 1. *)
    let counted = e &: passes in
    let kth = counted &: (remaining ==:. 1) in
    let arming = select c 5 5 &: (k <>:. 0) in
    let is_write = inj.write
    and is_after = ~:(inj.write) &: after
    and is_counting = ~:(inj.write) &: ~:after &: armed in
    let case ~write ~after:a ~counting ~idle =
      mux2 is_write write (mux2 is_after a (mux2 is_counting counting idle))
    in
    let armed' =
      case ~write:arming ~after:(armed &: ~:done_after)
        ~counting:(~:(kth &: (end_ ==:. 0))) ~idle:armed
    and after' =
      case ~write:gnd ~after:(~:done_after) ~counting:(kth &: (end_ <>:. 0)) ~idle:gnd
    and elapsed' =
      case ~write:(zero 9) ~after:(mux2 done_after (zero 9) count) ~counting:(zero 9)
        ~idle:(zero 9)
    and remaining' =
      case ~write:(mux2 arming k remaining) ~after:remaining
        ~counting:(mux2 counted (remaining -:. 1) remaining) ~idle:remaining
    and fired' =
      case ~write:(fired &: ~:arming) ~after:(fired |: done_after)
        ~counting:(fired |: (kth &: (end_ ==:. 0))) ~idle:fired
    and overlap' =
      case ~write:(overlap &: ~:arming) ~after:(overlap |: (e &: (count <: end_)))
        ~counting:overlap ~idle:overlap
    and w' =
      case ~write:gnd ~after:((o <=: count) &: (count <: end_))
        ~counting:(kth &: (o ==:. 0) &: (d <>:. 0)) ~idle:gnd
    in
    ( { State.remaining = remaining'
      ; elapsed = elapsed'
      ; armed = armed'
      ; after = after'
      ; fired = fired'
      ; overlap = overlap'
      }
    , w' )
  ;;

  (* The chip keeps that state in another form, as late as its registers
     allow: [base] is the state as if the pin had not moved in the last
     clock, and three flags say what its moving changed. The proof of the
     whole chip pairs registers by name, so this side has to keep them the
     same way. [now] gives the state itself, and [step] is written with
     [next] above, not from the RTL. test_formal.ml proves that the two
     forms always agree: now (step f) = next (now f). *)
  module Late = struct
    type 'a t =
      { base : 'a State.t [@rtlprefix "base_"]
      ; seen : 'a (* an edge was counted *)
      ; nil : 'a (* offset + length was 0 *)
      ; also : 'a (* an edge fell after the K-th and before the end *)
      }
    [@@deriving hardcaml]
  end

  let now (f : _ Late.t) : _ State.t =
    let kth = f.seen &: (f.base.remaining ==:. 1) in
    { remaining = mux2 f.seen (f.base.remaining -:. 1) f.base.remaining
    ; elapsed = f.base.elapsed
    ; armed = mux2 (kth &: f.nil) gnd f.base.armed
    ; after = mux2 (kth &: ~:(f.nil)) vdd f.base.after
    ; fired = mux2 (kth &: f.nil) vdd f.base.fired
    ; overlap = mux2 f.also vdd f.base.overlap
    }
  ;;

  let step (f : _ Late.t) inj ~l ~l' : _ Late.t * _ =
    let s = now f in
    let still, _ = next s inj ~l ~l':l in
    (* With [overlap] low before, whether it goes high is this clock's doing. *)
    let moved, w' = next { s with overlap = gnd } inj ~l ~l' in
    ( { base = still
      ; seen = moved.remaining <>: still.remaining
      ; nil = inj.time ==:. 0
      ; also = moved.overlap
      }
    , w' )
  ;;
end

(* Returns P and INJ_STATUS. *)
let injector spec ~high (inj : _ P.Injector_in.t) ~l ~l' =
  let f' = Injector.Late.Of_signal.wires () in
  let r name d = reg spec d -- name in
  let f : _ Injector.Late.t =
    { base =
        { remaining = r "inj_remaining" f'.base.remaining
        ; elapsed = r "inj_elapsed" f'.base.elapsed
        ; armed = r "inj_armed" f'.base.armed
        ; after = r "inj_after" f'.base.after
        ; fired = r "inj_fired" f'.base.fired
        ; overlap = r "inj_overlap" f'.base.overlap
        }
    ; seen = r "inj_seen" f'.seen
    ; nil = r "inj_nil" f'.nil
    ; also = r "inj_also" f'.also
    }
  in
  let stepped, w' = Injector.step f inj ~l ~l' in
  Injector.Late.Of_signal.( <== ) f' stepped;
  let pads' = wire P.num_pins in
  let pads = reg high pads' -- "inj_pads" in
  let one_hot =
    mux (select inj.ctrl 2 0)
      (List.init P.num_pins ~f:(fun q -> of_int ~width:P.num_pins (1 lsl q)))
  in
  pads' <== (l' ^: (one_hot &: repeat w' P.num_pins));
  let s = Injector.now f in
  pads, s.remaining @: s.overlap @: s.fired @: (pads <>: l) @: s.armed
;;

let create ?(planted_chain_bug = false) (i : _ P.I.t) : _ P.O.t =
  let spec = Reg_spec.create ~clock:i.clock ~clear:i.clear () in
  let high = Reg_spec.override spec ~clear_to:(ones P.num_pins) in
  (* Program memory, one per thread. "A write to the memory of an enabled
     thread is ignored": word [a] of thread n's memory takes [prog_data]
     when the host writes [a] there and the thread is disabled. Reset does
     not touch a memory.

     A memory answers a cycle late: [dout] is the word at the address it
     was given the cycle before. It is given the pc the thread is about to
     have, so [dout] is the instruction at the pc the thread has. In a cycle
     with a write it reads nothing, which is why "the thread is held in its
     initial state for the cycle after a write": [loaded] remembers it. *)
  let unreset = Reg_spec.create ~clock:i.clock () in
  let memory n (c : _ P.Thread_in.t) ~next_pc =
    let written = select i.prog_we n n &: (c.enable ==:. 0) in
    let words =
      List.init P.program_size ~f:(fun a ->
        reg unreset ~enable:(written &: (i.prog_addr ==:. a)) i.prog_data
        -- sprintf "t%d_prog_%d" n a)
    in
    let dout_next = wire 16 in
    let dout = reg unreset dout_next -- sprintf "t%d_prog_dout" n in
    dout_next <== mux2 written dout (mux next_pc words);
    let loaded = reg spec written -- sprintf "t%d_loaded" n in
    dout, c.enable &: (loaded ==:. 0)
  in
  (* "A level that arrives during cycle t is seen by the threads in cycle
     t + 2", except on the pins in SYNC_BYPASS, which are read directly. *)
  let sync1 = reg high i.pins_in -- "pins_sync1" in
  let sync2 = reg high sync1 -- "pins_sync2" in
  let external_ =
    concat_lsb
      (List.init P.num_pins ~f:(fun p ->
         mux2 (bit i.sync_bypass p) (bit i.pins_in p) (bit sync2 p)))
  in
  let pin_out_next = wire P.num_pins in
  let pin_out = reg high pin_out_next -- "pin_out" in
  let mode p = select i.pin_modes ((2 * p) + 1) (2 * p) in
  let push_pull p = mode p ==:. 1
  and open_drain p = mode p ==:. 2 in
  (* Pin levels table: input: the external level; push-pull: the output
     register; open-drain: low if either side pulls it low. Mode 3 is
     reserved and reads as an input. *)
  let phys_lines =
    concat_lsb
      (List.init P.num_pins ~f:(fun p ->
         let ext = bit external_ p
         and out = bit pin_out p in
         mux2 (push_pull p) out (mux2 (open_drain p) (out &: ext) ext)))
  in
  let lines = phys_lines in
  (* The bit sampler. "The sampler's two samples of this cycle, half a cycle
     apart: the pin at the rising edge two cycles back, from the
     synchroniser, and at the falling edge after it." A disabled sampler is
     held at its initial state, which is all zeros; the flip-flop that
     brings in the falling-edge sample follows it always. *)
  let smp_mid = reg spec i.smp.fall -- "smp_mid" in
  let smp, smp_strobe =
    let next = P.Sampler_state.map P.Sampler_state.port_widths ~f:wire in
    let now =
      P.Sampler_state.map2 next P.Sampler_state.port_names ~f:(fun d name ->
        reg spec d -- ("smp_" ^ name))
    in
    let on = i.smp.enable in
    let early = bit (log_shift srl sync2 i.smp.pin) 0 in
    let between, first_passed = sampler_sample i.smp now early in
    let after, second_passed = sampler_sample i.smp between smp_mid in
    (* "Or with [prescale] the earlier one alone, in one cycle of every
       [prescale]": the cycle in which the count of cycles is 0. The count
       goes up by one a cycle and back to 0 when one more would reach
       [prescale]; an eleventh bit keeps that sum from wrapping. *)
    let divided = reduce ~f:( |: ) (bits_lsb i.smp.prescale) in
    let turn = now.pre ==:. 0 in
    let one_more = uresize now.pre 11 +:. 1 in
    let counted = mux2 (one_more <: uresize i.smp.prescale 11) (select one_more 9 0) (zero 10) in
    let chosen =
      P.Sampler_state.map3 now between after ~f:(fun held one both ->
        priority_select_with_default
          [ { valid = ~:divided; value = both }; { valid = turn; value = one } ]
          ~default:held)
    in
    let chosen = { chosen with pre = counted &: repeat divided 10 } in
    (* "The pulse for a bit then lasts until the next sample." *)
    let pulse = wire 1 in
    let pulse_now = reg spec pulse -- "smp_strobe" in
    pulse
    <== (on
         &: priority_select_with_default
              [ { valid = ~:divided; value = first_passed |: second_passed }
              ; { valid = turn; value = first_passed }
              ]
              ~default:pulse_now);
    P.Sampler_state.iter2 next chosen ~f:(fun d v -> d <== (v &: repeat on (width v)));
    now, pulse_now
  in
  (* "With the bit sampler enabled, two pins show the threads what it has
     recovered instead of their own levels": the bit on its pin, the pulse on
     the pin after it, counting round from 7 to 0. With [shift], both are
     that many pins further round. *)
  let lines =
    let shows_bit =
      log_shift rotl (binary_to_onehot i.smp.pin) i.smp.shift &: repeat i.smp.enable P.num_pins
    in
    let shows_pulse = rotl shows_bit 1 in
    (shows_bit &: repeat smp.data P.num_pins)
    |: (shows_pulse &: repeat smp_strobe P.num_pins)
    |: (lines &: ~:(shows_bit |: shows_pulse))
  in
  (* Thread state, one register per field, except the pin register, which
     is shared. *)
  let thread_regs n =
    let next = P.Thread_state.map P.Thread_state.port_widths ~f:wire in
    let fields = P.Thread_state.map2 next P.Thread_state.port_names ~f:(fun d name ->
      if String.equal name "pin_out" then d else reg spec d -- sprintf "t%d_%s" n name)
    in
    next, fields
  in
  (* "Four threads", numbered 0 to 3. *)
  let threads = List.init 4 ~f:Fn.id in
  let ins = List.map threads ~f:(P.I.thread i) in
  let regs = List.map threads ~f:thread_regs in
  let next_of n = fst (List.nth_exn regs n)
  and state_of n = snd (List.nth_exn regs n)
  and in_of n = List.nth_exn ins n in
  (* "The thread runs one cycle in every clkdiv (0 and 1: every cycle).
     Its first tick is the first cycle it is enabled." *)
  let memories =
    List.map threads ~f:(fun n -> memory n (in_of n) ~next_pc:(next_of n).pc)
  in
  let instr_of n = fst (List.nth_exn memories n)
  and enabled n = snd (List.nth_exn memories n) in
  let divider n (c : _ P.Thread_in.t) =
    let count_next = wire 16 in
    let count = reg spec count_next -- sprintf "t%d_div_count" n in
    let tick = count ==:. 0 in
    let period_minus_one = mux2 (c.clkdiv <=:. 1) (zero 16) (c.clkdiv -:. 1) in
    count_next
    <== mux2 (~:(enabled n)) (zero 16) (mux2 tick period_minus_one (count -:. 1));
    count, tick
  in
  let dividers = List.map threads ~f:(fun n -> divider n (in_of n)) in
  (* FIFOs. The threads' own strobes come from their steps below. *)
  let strobes = List.map threads ~f:(fun _ -> wire 1, wire 1, wire 16) in
  let pull_of n = Tuple3.get1 (List.nth_exn strobes n)
  and push_of n = Tuple3.get2 (List.nth_exn strobes n)
  and value_of n = Tuple3.get3 (List.nth_exn strobes n) in
  (* CHAIN: "in any cycle that starts with the first non-empty and the
     second not full, one word moves across. While chained, the host cannot
     pop thread 0's RX FIFO or push to thread 1's TX FIFO." Threads 2 and 3
     take no part in it. *)
  let moves = wire 1 in
  let host_ok = ~:(i.chain) in
  (* The packet buffer: "[Play] makes it the source of one thread's TX FIFO:
     while the pointer has not reached the end and that FIFO has room, one
     word a cycle moves from the buffer into it. [Record] makes it the sink
     of one thread's RX FIFO in the same way." While it does either, the
     host cannot use that end of that FIFO. *)
  let plays = wire 1
  and records = wire 1
  and buf_word = wire 16 in
  let playing n = (i.buf_mode ==:. 1) &: (i.buf_thread ==:. n)
  and recording n = (i.buf_mode ==:. 2) &: (i.buf_thread ==:. n) in
  let played n = plays &: (i.buf_thread ==:. n)
  and recorded n = records &: (i.buf_thread ==:. n) in
  let rx0_head = wire 16 in
  let fifo_pair n =
    let c = in_of n in
    let host_push = c.tx_push &: ~:(playing n) in
    let host_pop = c.rx_pop &: ~:(recording n) in
    let tx =
      Fifo.create
        spec
        ~name:(sprintf "t%d_tx" n)
        ~push:
          (match n with
           | 1 -> moves |: played 1 |: (host_ok &: host_push)
           | _ -> played n |: host_push)
        ~data:
          (let own = mux2 (played n) buf_word c.tx_data in
           if n = 1 then mux2 moves rx0_head own else own)
        ~pop:(pull_of n)
    in
    let rx =
      Fifo.create
        spec
        ~name:(sprintf "t%d_rx" n)
        ~push:(push_of n)
        ~data:(value_of n)
        ~pop:
          (match n with
           | 0 -> moves |: recorded 0 |: (host_ok &: host_pop)
           | _ -> recorded n |: host_pop)
    in
    tx, rx
  in
  let fifos = List.map threads ~f:fifo_pair in
  let tx_of n = fst (List.nth_exn fifos n)
  and rx_of n = snd (List.nth_exn fifos n) in
  rx0_head <== (rx_of 0).head;
  moves
  <== (i.chain &: ~:((rx_of 0).empty) &: if planted_chain_bug then vdd else ~:((tx_of 1).full));
  (* The buffer's own state: the pointer, the memory, and whether it was
     written in the last cycle. "An end the chain owns is not the
     buffer's": thread 1's TX FIFO and thread 0's RX FIFO. "Nothing is
     played in the cycle after a write." The host stores and takes words
     only while the buffer is neither playing nor recording. *)
  let buf_ptr, cap_out =
    let next = wire P.buffer_bits in
    let ptr = reg spec next -- "buf_ptr" in
    let stores = wire 1 in
    let wrote = reg spec stores -- "buf_wrote" in
    (* The buffer's thread's signal, picked one thread at a time. *)
    let of_thread f =
      List.fold threads ~init:(f 0) ~f:(fun acc n ->
        mux2 (i.buf_thread ==:. n) (f n) acc)
    in
    let not_at_end = ptr <>: i.buf_end in
    plays
    <== ((i.buf_mode ==:. 1)
         &: not_at_end
         &: (wrote ==:. 0)
         &: ~:(i.chain &: (i.buf_thread ==:. 1))
         &: ~:(of_thread (fun n -> (tx_of n).full)));
    records
    <== ((i.buf_mode ==:. 2)
         &: not_at_end
         &: ~:(i.chain &: (i.buf_thread ==:. 0))
         &: ~:(of_thread (fun n -> (rx_of n).empty)));
    let cap_trig_d = wire 1
    and cap_prev_d = wire 8
    and cap_delta_d = wire 8 in
    let cap_trig = reg spec cap_trig_d -- "cap_triggered"
    and cap_prev = reg spec cap_prev_d -- "cap_prev"
    and cap_delta = reg spec cap_delta_d -- "cap_delta" in
    let capturing = i.buf_mode ==:. 3 in
    let trig_pin_val = bit (log_shift srl phys_lines i.cap.trig_pin) 0 in
    let trigger_met = mux2 i.cap.trig_en (trig_pin_val ==: i.cap.trig_level) vdd in
    let diff_masked = reduce ~f:( |: ) (bits_lsb ((phys_lines ^: cap_prev) &: i.cap.mask)) in
    let cap_sample =
      capturing
      &: not_at_end
      &: mux2 cap_trig (diff_masked |: (cap_delta ==:. 255)) trigger_met
    in
    cap_trig_d <== mux2 capturing (cap_trig |: cap_sample) gnd;
    cap_prev_d <== mux2 capturing (mux2 cap_sample phys_lines cap_prev) (zero 8);
    cap_delta_d
    <== priority_select_with_default
          [ { valid = ~:capturing; value = zero 8 }
          ; { valid = cap_sample; value = zero 8 }
          ; { valid = not_at_end &: cap_trig; value = cap_delta +:. 1 }
          ]
          ~default:cap_delta;
    let cap_done = capturing &: ~:not_at_end in
    let hosts = i.buf_mode ==:. 0 in
    let host_stores = hosts &: i.buf_write
    and host_takes = hosts &: i.buf_read in
    stores <== (records |: cap_sample |: host_stores);
    let moves_on = plays |: records |: cap_sample |: host_stores |: host_takes in
    next <== mux2 i.buf_set_ptr i.buf_ptr_in (mux2 moves_on (ptr +:. 1) ptr);
    (* The memory itself is not described here: it is named. The proof
       gives this side and the RTL the same arbitrary word out of it in
       every cycle and requires everything driven into it to be equal, so
       what is specified is how it is used: it is written at the pointer
       with the word being stored, and otherwise asked for the word the
       pointer is about to be at, since "it answers a cycle after it is
       asked". The rest of its pins are held as the chip holds them. *)
    let stored =
      priority_select_with_default
        [ { valid = records; value = of_thread (fun n -> (rx_of n).head) }
        ; { valid = cap_sample; value = concat_msb [ cap_delta; phys_lines ] }
        ]
        ~default:i.buf_data
    in
    let memory =
      Instantiation.create
        ()
        ~instance:"sram_buf"
        ~name:(sprintf "RM_IHPSG13_1P_%dx16_c2_bm_bist" P.buffer_size)
        ~inputs:
          [ "A_CLK", i.clock
          ; "A_MEN", vdd
          ; "A_WEN", stores
          ; "A_REN", stores ==:. 0
          ; "A_ADDR", mux2 stores ptr next
          ; "A_DIN", stored
          ; "A_DLY", vdd
          ; "A_BM", ones 16
          ; "A_BIST_CLK", gnd
          ; "A_BIST_EN", gnd
          ; "A_BIST_MEN", gnd
          ; "A_BIST_WEN", gnd
          ; "A_BIST_REN", gnd
          ; "A_BIST_ADDR", zero P.buffer_bits
          ; "A_BIST_DIN", zero 16
          ; "A_BIST_BM", zero 16
          ]
        ~outputs:[ "A_DOUT", 16 ]
    in
    buf_word <== Map.find_exn memory "A_DOUT";
    ( ptr
    , { P.Capture_out.triggered = cap_trig
      ; done_ = cap_done
      ; prev = cap_prev
      ; delta = cap_delta
      } )
  in
  (* "If two threads write the same pin in the same cycle, the
     higher-numbered thread wins": each thread steps from the pins the
     threads below it leave. *)
  let step n ~pins =
    let state = state_of n
    and (c : _ P.Thread_in.t) = in_of n
    and tx = tx_of n
    and rx = rx_of n in
    Spec.step
      { state with pin_out = pins }
      { P.Step_in.enable = enabled n
      ; tick = snd (List.nth_exn dividers n)
      ; instr = instr_of n
      ; lines
      ; tx_empty = tx.empty
      ; tx_head = tx.head
      ; rx_full = rx.full
      ; start = c.start
      ; out_base = c.out_base
      ; out_count = c.out_count
      ; set_base = c.set_base
      ; set_count = c.set_count
      ; in_base = c.in_base
      ; threshold = c.threshold
      ; timeout_vector = c.timeout_vector
      ; timeout = c.timeout
      ; sideset_base = c.sideset_base
      ; sideset_count = c.sideset_count
      ; out_msb_first = c.out_msb_first
      ; in_msb_first = c.in_msb_first
      ; autopull = c.autopull
      ; autopush = c.autopush
      ; crc_poly = c.crc_poly
      ; crc_init = c.crc_init
      ; crc_invert = c.crc_invert
      ; crc_in = c.crc_in
      }
  in
  let final_pins =
    List.fold threads ~init:pin_out ~f:(fun pins n ->
      let (s : _ P.Step_out.t) = step n ~pins in
      P.Thread_state.iter2 (next_of n) { s.next with pin_out = zero P.num_pins } ~f:( <== );
      pull_of n <== s.pull;
      push_of n <== s.push;
      value_of n <== s.push_value;
      s.next.pin_out)
  in
  pin_out_next <== final_pins;
  (* The output fault injector, from docs/v2.6/injector-spec.md, "Register-
     level definition". The pads are driven from its register P, which is
     the pin register with at most one bit inverted. *)
  let inj_pads, inj_status = injector spec ~high i.inj ~l:pin_out ~l':final_pins in
  (* Pads: "push-pull drives the bit; open-drain drives low only for a 0",
     of P. *)
  let pads_oe =
    concat_lsb
      (List.init P.num_pins ~f:(fun p ->
         push_pull p |: (open_drain p &: (bit inj_pads p ==:. 0))))
  and pads_out =
    concat_lsb (List.init P.num_pins ~f:(fun p -> mux2 (push_pull p) (bit inj_pads p) gnd))
  in
  let out (s : _ P.Thread_state.t) ~div ~(tx : Fifo.t) ~(rx : Fifo.t) : _ P.Thread_out.t =
    { rx_data = rx.head
    ; tx_level = tx.level
    ; rx_level = rx.level
    ; pc = s.pc
    ; page = s.page
    ; x = s.x
    ; y = s.y
    ; isr = s.isr
    ; isr_count = s.isr_count
    ; osr = s.osr
    ; osr_count = s.osr_count
    ; delay_left = s.delay_left
    ; waiting = s.waiting
    ; wait_count = s.wait_count
    ; div_count = div
    ; crc = s.crc
    ; crc_run = s.crc_run
    }
  in
  let out' n =
    out (state_of n) ~div:(fst (List.nth_exn dividers n)) ~tx:(tx_of n) ~rx:(rx_of n)
  in
  { P.O.pin_out
  ; pads_out
  ; pads_oe
  ; buf_ptr
  ; buf_word
  ; cap = cap_out
  ; smp = { state = smp; strobe = smp_strobe; mid = smp_mid }
  ; inj_status
  ; t0 = out' 0
  ; t1 = out' 1
  ; t2 = out' 2
  ; t3 = out' 3
  }
;;
