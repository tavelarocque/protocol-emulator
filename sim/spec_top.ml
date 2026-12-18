(* An independent specification of the whole chip: the SPI host port and
   register file of hw/top.ml, written from the protocol and register map
   documented at the top of that file, around [Spec_core] (the independent
   description of the two-thread core).

   The style differs from the RTL where it can: plain next-state equations
   instead of an [Always] block, the register map as a table that drives
   both the writes and the reads, and the read data as an OR of one-hot
   terms rather than a multiplexer over an address-indexed array. As with
   [Spec_core], what it shares with the RTL is the register names, widths
   and reset values, which the equivalence checker needs to pair the two;
   the SPI port's state (a bit counter, the bits shifted in so far, the
   latched command byte, the MISO shift register) is therefore held in the
   same form.

   sim/test_formal.ml proves the chip's top level equal to this in one
   clock, from every state. With [Spec_core] inside, that covers everything
   between the Tiny Tapeout pins. *)

open! Core
open! Hardcaml
open! Signal
module P = Pe_hw.Pe_core
module T = Pe_hw.Top

let bit s i = select s i i

(* Bugs planted in this spec, never in the RTL: the proof must fail with
   each, which shows it really compares this file's logic. *)
module Plant = struct
  type t =
    | Status_levels_swapped (* STATUS reports the TX level where RX belongs *)
    | Pop_on_write (* writing the RX FIFO's address pops it, as a read does *)
  [@@deriving sexp_of, enumerate]
end

(* Per-thread configuration registers, from the register map: offset in the
   bank, name, width, reset value. *)
let bank_registers =
  [ 0x1, "start", 8, 0
  ; 0x2, "out_cfg", 8, 0x10
  ; 0x3, "set_cfg", 8, 0x10
  ; 0x4, "in_base", 3, 0
  ; 0x5, "threshold", 5, 8
  ; 0x6, "timeout_vector", 8, 0
  ; 0xB, "timeout", 16, 0
  ; 0xC, "sideset", 6, 0
  ; 0xD, "clkdiv", 16, 0
  ; 0xF, "shift", 6, 0
  ; 0x21, "crc_poly_lo", 16, 0
  ; 0x22, "crc_poly_hi", 16, 0
  ; 0x23, "crc_init_lo", 16, 0
  ; 0x24, "crc_init_hi", 16, 0
  ]
;;

(* "Threads 2 and 3 share the banks of threads 0 and 1; PAIR picks which
   two they reach." *)
let bank_base n = 0x40 + (0x10 * (n % 2))
let tx_offset = 0x8
let rx_offset = 0x9
let status_offset = 0xA

let create ?plant (i : _ T.I.t) : _ T.O.t =
  let planted p = Option.value_map plant ~default:false ~f:(Poly.equal p) in
  let spec = Reg_spec.create ~clock:i.clock ~clear:i.clear () in
  (* A register holding [next], reset to [init]. *)
  let state ?(init = 0) ~name ~width next =
    reg (Reg_spec.override spec ~clear_to:(of_int ~width init)) next -- name
  in
  (* --- The host SPI port, mode 0, MSB first, 24 bits per transaction. ---
     Its three inputs are sampled through two flip-flops each (CS_N idles
     high), and edges of SCK are found by comparing with the previous
     sample. *)
  let synchronised ?(init = 0) name pin =
    let first = state ~init ~name:(name ^ "_s1") ~width:1 pin in
    state ~init ~name:(name ^ "_s2") ~width:1 first
  in
  let sck = synchronised "host_sck" (bit i.ui_in 0)
  and cs_n = synchronised ~init:1 "host_cs_n" (bit i.ui_in 1)
  and mosi = synchronised "host_mosi" (bit i.ui_in 2) in
  let sck_before = state ~name:"host_sck_prev" ~width:1 sck in
  let selected = ~:cs_n in
  let rising = selected &: sck &: ~:sck_before
  and falling = selected &: ~:sck &: sck_before in
  let count_next = wire 5
  and received_next = wire 23
  and command_next = wire 8
  and miso_next = wire 16 in
  let count = state ~name:"host_bit_count" ~width:5 count_next
  and received = state ~name:"host_shift_in" ~width:23 received_next
  and command = state ~name:"host_cmd" ~width:8 command_next
  and miso = state ~name:"host_miso_shift" ~width:16 miso_next in
  (* The transaction so far, including the bit arriving on this edge. *)
  let word = received @: mosi in
  (* Bit 8 (the last of the command byte) and bit 24 (the last of the data)
     arrive on the rising edges seen with 7 and 23 bits already counted. *)
  let command_ends = rising &: (count ==:. 7)
  and data_ends = rising &: (count ==:. 23) in
  let new_command = select word 7 0 in
  let writes = bit command 7
  and address = select command 6 0
  and data = select word 15 0 in
  let written a = data_ends &: writes &: (address ==:. a) in
  (* --- The register file. --- *)
  let config ?init ?(only = vdd) ~name ~width address =
    let next = wire width in
    let r = state ?init ~name ~width next in
    next <== mux2 (written address &: only) (select data (width - 1) 0) r;
    r
  in
  (* CTRL: "bits 0 and 1 enable threads 0 and 1, bit 2 is CHAIN, bits 3
     and 4 enable threads 2 and 3". PAIR: "0: the banks reach threads 0
     and 1; 1: threads 2 and 3". *)
  let ctrl = config ~name:"cfg_ctrl" ~width:5 0x40
  and pair = config ~name:"cfg_pair" ~width:1 0x60
  and pin_modes = config ~name:"cfg_pin_modes" ~width:16 0x47
  and sync_bypass = config ~name:"cfg_sync_bypass" ~width:8 0x4E
  (* LOAD: "[1:0] = the page program writes go to; bits 4 to 7 = write
     thread 0's, 1's, 2's, 3's memory. Resets to 0x30." *)
  and load = config ~init:0x30 ~name:"cfg_load" ~width:8 0x50
  and cap_ctrl = config ~name:"cfg_cap_ctrl" ~width:13 0x57
  (* BUF_CTRL: "[1:0] = 1 play into a thread's TX FIFO, 2 record from its
     RX FIFO, 0 leave it to the host; [3:2] = which thread". BUF_END:
     "playing and recording stop when the pointer gets here". *)
  and buf_ctrl = config ~name:"cfg_buf_ctrl" ~width:4 0x68
  and buf_end = config ~name:"cfg_buf_end" ~width:P.buffer_bits 0x6A
  (* The bit sampler. SMP_CTRL: "bit 0 = on; [3:1] = its pin; bit 4 =
     invert; bit 5 = pass bits on only once SMP_SYNC has been seen; [8:6] =
     bit times without an edge before the carrier is lost". SMP_TIME:
     "[4:0] = the phase from which an edge is accepted, [9:5] = the phase at
     which a bit is taken, [14:10] = the phase at which a bit time has gone
     by". *)
  and smp_ctrl = config ~name:"cfg_smp_ctrl" ~width:9 0x6C
  and smp_time = config ~name:"cfg_smp_time" ~width:15 0x6D
  and smp_sync = config ~name:"cfg_smp_sync" ~width:8 0x6E
  (* SMP_PRE: "[9:0] = its prescaler; [12:10] = how many pins on from its
     own the threads see the recovered bit; [15:13] = stuff bits". *)
  and smp_pre = config ~name:"cfg_smp_pre" ~width:16 0x67
  (* The output fault injector (docs/v2.6/injector-spec.md). INJ_CTRL:
     "[2:0] target pin, [4:3] edge filter, [5] arm, [15:8] K"; INJ_TIME:
     "[7:0] D, [15:8] O". Both global, not banked. *)
  and inj_ctrl = config ~name:"cfg_inj_ctrl" ~width:16 0x65
  and inj_time = config ~name:"cfg_inj_time" ~width:16 0x66 in
  (* The sampler's pin as the falling clock edge finds it: the one register
     here that does not change on rising edges. *)
  let smp_fall =
    let pin = select smp_ctrl 3 1 in
    reg
      (Reg_spec.override spec ~clock_edge:Falling)
      (List.init 8 ~f:(fun p -> bit i.uio_in p &: (pin ==:. p)) |> List.reduce_exn ~f:( |: ))
    -- "smp_fall"
  in
  let reaches n = pair ==:. n / 2 in
  let banks =
    List.init 4 ~f:(fun n ->
      List.map bank_registers ~f:(fun (offset, name, width, init) ->
        ( offset
        , config
            ~init
            ~only:(reaches n)
            ~name:(sprintf "cfg_t%d_%s" n name)
            ~width
            (bank_base n + offset) )))
  in
  let enable n = bit ctrl (match n with 0 -> 0 | 1 -> 1 | 2 -> 3 | _ -> 4) in
  let field n name =
    let offset, _, _, _ =
      List.find_exn bank_registers ~f:(fun (_, nm, _, _) -> String.equal nm name)
    in
    List.Assoc.find_exn (List.nth_exn banks n) ~equal:Int.equal offset
  in
  (* Reads: the address in the command byte selects the data, at the moment
     the command byte completes. *)
  let read_address = select new_command 6 0 in
  let reading = command_ends &: ~:(bit new_command 7) in
  let pops = List.init 4 ~f:(fun _ -> wire 1) in
  let thread_in n : _ P.Thread_in.t =
    let f = field n in
    { enable = enable n
    ; start = f "start"
    ; out_base = select (f "out_cfg") 2 0
    ; out_count = select (f "out_cfg") 7 4
    ; set_base = select (f "set_cfg") 2 0
    ; set_count = select (f "set_cfg") 7 4
    ; in_base = f "in_base"
    ; threshold = f "threshold"
    ; timeout_vector = f "timeout_vector"
    ; timeout = f "timeout"
    ; sideset_base = select (f "sideset") 2 0
    ; sideset_count = select (f "sideset") 5 4
    ; clkdiv = f "clkdiv"
    ; out_msb_first = bit (f "shift") 0
    ; in_msb_first = bit (f "shift") 1
    ; autopull = bit (f "shift") 2
    ; autopush = bit (f "shift") 3
    ; crc_invert = bit (f "shift") 4
    ; crc_in = bit (f "shift") 5
    ; crc_poly = concat_msb [ f "crc_poly_hi"; f "crc_poly_lo" ]
    ; crc_init = concat_msb [ f "crc_init_hi"; f "crc_init_lo" ]
    ; tx_push = written (bank_base n + tx_offset) &: reaches n
    ; tx_data = data
    ; rx_pop = List.nth_exn pops n
    }
  in
  let core =
    Spec_core.create
      { P.I.clock = i.clock
      ; clear = i.clear
      ; prog_we =
          (let word_written = data_ends &: writes &: (address <:. 0x40) in
           concat_msb
             (List.map [ 7; 6; 5; 4 ] ~f:(fun b -> word_written &: bit load b)))
      ; prog_addr = concat_msb [ select load 1 0; select address 5 0 ]
      ; prog_data = data
      ; pin_modes
      ; pins_in = i.uio_in
      ; sync_bypass
      ; chain = bit ctrl 2
      ; buf_mode = select buf_ctrl 1 0
      ; buf_thread = select buf_ctrl 3 2
      ; buf_end
      ; (* BUF_PTR: "a write sets it". BUF_DATA: "a write stores at the
           pointer and a read returns the word there, and each moves the
           pointer on". *)
        buf_set_ptr = written 0x69
      ; buf_ptr_in = select data (P.buffer_bits - 1) 0
      ; buf_write = written 0x6B
      ; buf_data = data
      ; buf_read = reading &: (read_address ==:. 0x6B)
      ; cap =
          { mask = select cap_ctrl 7 0
          ; trig_pin = select cap_ctrl 10 8
          ; trig_level = bit cap_ctrl 11
          ; trig_en = bit cap_ctrl 12
          }
      ; smp =
          { enable = bit smp_ctrl 0
          ; pin = select smp_ctrl 3 1
          ; invert = bit smp_ctrl 4
          ; sync_enable = bit smp_ctrl 5
          ; misses = select smp_ctrl 8 6
          ; blank = select smp_time 4 0
          ; sample = select smp_time 9 5
          ; wrap = select smp_time 14 10
          ; sync = smp_sync
          ; prescale = select smp_pre 9 0
          ; shift = select smp_pre 12 10
          ; stuff = select smp_pre 15 13
          ; fall = smp_fall
          }
      ; (* The injector sees each register as it will be after this edge:
           "a write of INJ_TIME takes effect from the cycle after it". *)
        inj =
          { ctrl = mux2 (written 0x65) data inj_ctrl
          ; time = mux2 (written 0x66) data inj_time
          ; write = written 0x65
          }
      ; t0 = thread_in 0
      ; t1 = thread_in 1
      ; t2 = thread_in 2
      ; t3 = thread_in 3
      }
  in
  let has_data n = (P.O.thread core n).rx_level <>:. 0
  and is_full n = (P.O.thread core n).tx_level ==:. 4 in
  List.iteri pops ~f:(fun n pop ->
    let access = if planted Plant.Pop_on_write then command_ends else reading in
    pop
    <== (access &: (read_address ==:. bank_base n + rx_offset) &: reaches n &: has_data n));
  (* Everything readable, as (address, value): configuration reads back what
     was written; RX pops (0 if empty); STATUS packs pc [15:8], enable [7],
     RX level [6:4], TX level [2:0]. Everything else reads 0. *)
  let readable =
    [ 0x40, vdd, ctrl
    ; 0x60, vdd, pair
    ; 0x47, vdd, pin_modes
    ; 0x4E, vdd, sync_bypass
    ; 0x50, vdd, load
    ; 0x57, vdd, cap_ctrl
    ; 0x5E, vdd, concat_lsb [ core.cap.triggered; core.cap.done_ ]
    ; 0x68, vdd, buf_ctrl
    ; 0x69, vdd, core.buf_ptr
    ; 0x6A, vdd, buf_end
    ; 0x6B, vdd, core.buf_word
    ; 0x6C, vdd, smp_ctrl
    ; 0x6D, vdd, smp_time
    ; 0x6E, vdd, smp_sync
    ; 0x67, vdd, smp_pre
    ; (* SMP_STATUS: "bit 0 = carrier, bit 1 = sync word seen" *)
      0x6F, vdd, concat_lsb [ core.smp.state.carrier; core.smp.state.synced ]
    ; 0x65, vdd, inj_ctrl
    ; 0x66, vdd, inj_time
    ; (* INJ_STATUS, read only *)
      0x70, vdd, core.inj_status
    ]
    @ List.concat_mapi banks ~f:(fun n regs ->
      let t = P.O.thread core n in
      let base = bank_base n in
      let rx_level, tx_level =
        if planted Plant.Status_levels_swapped then t.tx_level, t.rx_level else t.rx_level, t.tx_level
      in
      List.map regs ~f:(fun (offset, r) -> base + offset, reaches n, r)
      @ [ base + rx_offset, reaches n, mux2 (has_data n) t.rx_data (zero 16)
        ; ( base + status_offset
          , reaches n
          , concat_msb [ t.pc; enable n; rx_level; gnd; tx_level ] )
        ])
  in
  let read_data =
    List.map readable ~f:(fun (a, here, v) ->
      sresize ((read_address ==:. a) &: here) 16 &: uresize v 16)
    |> List.reduce_exn ~f:( |: )
  in
  (* --- The SPI port's next state. CS_N high resets the bit count and
     nothing else. The count stops at 24. MISO loads the read data when the
     command completes and shifts on falling edges once the first data bit
     has been sampled, that is from the ninth bit on. --- *)
  count_next
  <== mux2 cs_n (zero 5) (mux2 (rising &: (count <:. 24)) (count +:. 1) count);
  received_next <== mux2 rising (select word 22 0) received;
  command_next <== mux2 command_ends new_command command;
  miso_next
  <== mux2
        command_ends
        read_data
        (mux2 (falling &: (count >=:. 9)) (sll miso 1) miso);
  { T.O.uo_out =
      concat_lsb
        [ msb miso
        ; bit ctrl 0
        ; has_data 0
        ; is_full 0
        ; bit ctrl 1
        ; has_data 1
        ; is_full 1
        ; core.cap.done_
        ]
  ; uio_out = core.pads_out
  ; uio_oe = core.pads_oe
  }
;;
