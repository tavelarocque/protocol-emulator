(* Chip top level: SPI host port, register file, and the four-thread
   protocol-emulator core, mapped onto the Tiny Tapeout pins.

   Pins
     ui_in[0]   SCK    host SPI clock (mode 0, MSB first)
     ui_in[1]   CS_N   host SPI chip select, active low
     ui_in[2]   MOSI
     uo_out[0]  MISO
     uo_out[1]  thread 0 enabled
     uo_out[2]  thread 0 RX FIFO not empty (data waiting for the host)
     uo_out[3]  thread 0 TX FIFO full
     uo_out[4]  thread 1 enabled
     uo_out[5]  thread 1 RX FIFO not empty
     uo_out[6]  thread 1 TX FIFO full
     uo_out[7]  capture done (see CAP_CTRL)
   (Threads 2 and 3 have no status pins; the host reads their STATUS.)
     uio[7:0]   the 8 protocol pins, each input / push-pull / open-drain

   SPI transaction: CS low, 24 bits, CS high.
     bit 23     1 = write, 0 = read
     bits 22:16 register address
     bits 15:0  write data (MOSI) or read data (MISO)

   The SPI inputs are oversampled in the core clock domain through 2-flop
   synchronisers, so SCK must be slow relative to the core clock: each SCK
   phase must last at least 4 core clocks.

   Register map. Thread 0's bank is at 0x40, thread 1's at 0x50, with the
   same layout; offsets 0x0, 0x7 and 0xE hold global registers (0x50 is
   LOAD, 0x57 CAP_CTRL, 0x5E CAP_STATUS). Threads 2 and 3 have banks of the
   same layout at the same addresses: PAIR picks whether the two banks
   reach threads 0 and 1 or threads 2 and 3.
     0x00-0x3F  program memory word (write): word [5:0] of the page, and
                into the memories, that LOAD names
     0x40       CTRL (global): bit 0 = thread 0 enable, bit 1 = thread 1
                enable, bit 3 = thread 2, bit 4 = thread 3. One write starts
                or stops any of them together. Bit 2 = CHAIN: thread 0's RX
                FIFO feeds thread 1's TX FIFO directly, and the host cannot
                pop thread 0 or push thread 1.
     0x47       PIN_MODES (global), 2 bits per pin: 0 input, 1 push-pull,
                2 open-drain
     0x4E       SYNC_BYPASS (global), 1 bit per pin: read that pin's input
                directly instead of through the 2-flop synchroniser (two
                cycles sooner, but only safe for signals known to be stable
                when sampled)
     0x50       LOAD (global): [1:0] = the page program writes go to;
                bits 4 to 7 = write the memory of threads 0 to 3.
                Resets to 0x30: page 0 of threads 0 and 1. A write to the memory of an
                enabled thread is ignored.
     0x57       CAP_CTRL (global): the edge capture into the packet
                buffer (BUF_CTRL mode 3); see docs/isa.md
     0x5E       CAP_STATUS (read): the capture's state
     0x60       PAIR (global): 0 = the banks at 0x40 and 0x50 reach threads
                0 and 1, 1 = threads 2 and 3
     0x65       INJ_CTRL (global): pin, edge filter, arm and edge count
     0x66       INJ_TIME (global): length [7:0] and offset [15:8]
     0x70       INJ_STATUS (read): remaining [11:4], overlap, fired, active, armed
     0x68       BUF_CTRL (global): the packet buffer. [1:0] = 1 play into a
                thread's TX FIFO, 2 record from its RX FIFO, 3 capture
                edges, 0 leave it to the host; [3:2] = which thread
     0x69       BUF_PTR (global): the buffer's pointer, 0 to 1023. A write
                sets it; it reads back as it stands
     0x6A       BUF_END (global): playing and recording stop when the
                pointer gets here
     0x6B       BUF_DATA (global): a write stores at the pointer and a read
                returns the word there, and each moves the pointer on.
                Only while BUF_CTRL leaves the buffer to the host
     0x67       SMP_PRE (global): three more settings of the bit sampler,
                all 0 after reset. [9:0] = its prescaler: 0 for two samples
                a clock cycle, otherwise one sample every that many cycles;
                [12:10] = how many pins on from its own the threads see
                the recovered bit (the pulse on the pin after that);
                [15:13] = stuff bits: the opposite bit after a run of that
                many equal bits is taken out (0: off)
     0x6C       SMP_CTRL (global): the bit sampler. Bit 0 = on; [3:1] =
                its pin (the threads then see the recovered bit there and
                a pulse for each bit on the next pin); bit 4 = invert;
                bit 5 = pass bits on only once SMP_SYNC has been seen;
                [8:6] = bit times without an edge before the carrier is
                lost (7: never)
     0x6D       SMP_TIME (global), in samples, two to a clock cycle:
                [4:0] = the phase from which an edge is accepted,
                [9:5] = the phase at which a bit is taken,
                [14:10] = the phase at which a bit time has gone by
     0x6E       SMP_SYNC (global): the sync word, 8 bits, first bit lowest
     0x6F       SMP_STATUS (read): bit 0 = carrier, bit 1 = sync word seen
     bank + 0x1 START address [7:0]
     bank + 0x2 OUT config: base [2:0], count [7:4]
     bank + 0x3 SET config: base [2:0], count [7:4]
     bank + 0x4 IN base [2:0]
     bank + 0x5 THRESHOLD [4:0] (1..16)
     bank + 0x6 TIMEOUT_VECTOR [7:0]
     bank + 0x8 TX FIFO (write pushes; dropped if full)
     bank + 0x9 RX FIFO (read pops; reads 0 if empty)
     bank + 0xA STATUS (read): [15:8] pc, [7] enable, [6:4] rx level,
                [2:0] tx level
     bank + 0xB TIMEOUT [15:0]: max cycles a [wait ... timeout] stalls
     bank + 0xC SIDESET: base pin [2:0], count [5:4] (0..3 delay bits used)
     bank + 0xD CLKDIV [15:0]: the thread runs one cycle in every CLKDIV
                (0 and 1: every cycle)
     bank + 0xF SHIFT: bit 0 = OUT most significant bit first, bit 1 = IN
                most significant bit first (both 0: LSB first, as before);
                bit 2 = autopull, bit 3 = autopush; bit 4 = the CRC register
                reads inverted, bit 5 = it follows IN's bits, not OUT's
     bank + 0x21, 0x22  CRC_POLY, low and high half: the CRC register's
                polynomial, low power first
     bank + 0x23, 0x24  CRC_INIT, low and high half: what it starts from
   Configuration registers read back what was written; unmapped addresses
   read 0. Pin conflicts: if several threads write a pin in the same cycle,
   the highest-numbered thread wins. *)

open! Core
open! Hardcaml
open! Signal

module I = struct
  type 'a t =
    { clock : 'a
    ; clear : 'a
    ; ui_in : 'a [@bits 8]
    ; uio_in : 'a [@bits 8]
    }
  [@@deriving hardcaml]
end

module O = struct
  type 'a t =
    { uo_out : 'a [@bits 8]
    ; uio_out : 'a [@bits 8]
    ; uio_oe : 'a [@bits 8]
    }
  [@@deriving hardcaml]
end

module Addr = struct
  let program_words = 0x40

  (* Global registers. *)
  let ctrl = 0x40
  let pin_modes = 0x47
  let sync_bypass = 0x4E
  let load = 0x50
  let cap_ctrl = 0x57
  let cap_status = 0x5E
  let pair = 0x60
  let inj_ctrl = 0x65
  let inj_time = 0x66
  let inj_status = 0x70
  let buf_ctrl = 0x68
  let buf_ptr = 0x69
  let buf_end = 0x6A
  let buf_data = 0x6B
  let smp_pre = 0x67
  let smp_ctrl = 0x6C
  let smp_time = 0x6D
  let smp_sync = 0x6E
  let smp_status = 0x6F

  (* Thread 0's per-thread registers; [for_thread n] moves one into thread
     n's bank. *)
  let start = 0x41
  let out_cfg = 0x42
  let set_cfg = 0x43
  let in_base = 0x44
  let threshold = 0x45
  let timeout_vector = 0x46
  let tx_fifo = 0x48
  let rx_fifo = 0x49
  let status = 0x4A
  let timeout = 0x4B
  let sideset = 0x4C
  let clkdiv = 0x4D
  let shift = 0x4F
  let crc_poly_lo = 0x61
  let crc_poly_hi = 0x62
  let crc_init_lo = 0x63
  let crc_init_hi = 0x64
  let bank_size = 0x10
  let for_thread n a = a + (bank_size * n)
  let last = for_thread 1 crc_init_hi
end

let bit s i = select s i i

(* Planted bugs, as in [Pe_core.Mutation]. Production builds use none (the
   generated Verilog is identical either way); the test suite builds each one
   and asserts that the chip-level tests and the formal proof catch it. *)
module Mutation = struct
  type t =
    | Miso_shifts_early (* MISO moves on the falling edge before the first data bit *)
    | Load_writes_both (* a program write goes to all four memories whatever LOAD says *)
  [@@deriving sexp_of, enumerate, equal]
end

let create ?mutation ?memory (i : _ I.t) : _ O.t =
  let is m = Option.value_map mutation ~default:false ~f:(Mutation.equal m) in
  let spec = Reg_spec.create ~clock:i.clock ~clear:i.clear () in
  let spec_to v = Reg_spec.override spec ~clear_to:v in
  (* Every register here is named, so the formal proof can pair it with its
     counterpart in an independently written spec (sim/spec_top.ml). *)
  (* --- SPI pins into the core clock domain. CS_N resets high (idle). --- *)
  let sync ?(init = gnd) name s =
    let s1 = reg (spec_to init) s -- (name ^ "_s1") in
    reg (spec_to init) s1 -- (name ^ "_s2")
  in
  let sck = sync "host_sck" (bit i.ui_in 0) in
  let cs_n = sync ~init:vdd "host_cs_n" (bit i.ui_in 1) in
  let mosi = sync "host_mosi" (bit i.ui_in 2) in
  let sck_prev = reg spec sck -- "host_sck_prev" in
  let rise = sck &: ~:sck_prev &: ~:cs_n in
  let fall = ~:sck &: sck_prev &: ~:cs_n in
  let open Always in
  let named name (v : Variable.t) =
    ignore (v.value -- name : Signal.t);
    v
  in
  let bit_count = Variable.reg spec ~width:5 |> named "host_bit_count" in
  let shift_in = Variable.reg spec ~width:23 |> named "host_shift_in" in
  let cmd = Variable.reg spec ~width:8 |> named "host_cmd" in
  let miso_shift = Variable.reg spec ~width:16 |> named "host_miso_shift" in
  (* The word as it stands after this rising edge's bit is shifted in. *)
  let shifted = shift_in.value @: mosi in
  let cmd_now = select shifted 7 0 in
  let data_now = select shifted 15 0 in
  let cmd_done = rise &: (bit_count.value ==:. 7) in
  let data_done = rise &: (bit_count.value ==:. 23) in
  let is_write = bit cmd.value 7 in
  let addr = select cmd.value 6 0 in
  let write_to a = data_done &: is_write &: (addr ==:. a) in
  (* --- Configuration registers. --- *)
  let config ?(init = 0) name width =
    Variable.reg (spec_to (of_int ~width init)) ~width |> named name
  in
  let ctrl = config "cfg_ctrl" 5 in
  let pair = config "cfg_pair" 1 in
  let pin_modes = config "cfg_pin_modes" 16 in
  let sync_bypass = config "cfg_sync_bypass" 8 in
  let load = config ~init:0x30 "cfg_load" 8 in
  let inj_ctrl = config "cfg_inj_ctrl" 16 in
  let inj_time = config "cfg_inj_time" 16 in
  let cap_ctrl = config "cfg_cap_ctrl" 13 in
  let buf_ctrl = config "cfg_buf_ctrl" 4 in
  let buf_end = config "cfg_buf_end" Pe_core.buffer_bits in
  let smp_ctrl = config "cfg_smp_ctrl" 9 in
  let smp_time = config "cfg_smp_time" 15 in
  let smp_sync = config "cfg_smp_sync" 8 in
  let smp_pre = config "cfg_smp_pre" 16 in
  (* --- The one flip-flop on the falling clock edge: the bit sampler's pin,
     half a cycle after the synchroniser's first stage took it and half a
     cycle before it does again. The core takes it from here on a rising
     edge, so it has half a cycle to settle. --- *)
  let smp_pin = select smp_ctrl.value 3 1 in
  let smp_fall =
    reg
      (Reg_spec.override
         (Reg_spec.create ~clock:i.clock ~clear:i.clear ())
         ~clock_edge:Edge.Falling)
      (mux smp_pin (bits_lsb i.uio_in))
    -- "smp_fall"
  in
  (* CTRL: bits 0 and 1 enable threads 0 and 1, bit 2 is CHAIN, bits 3 and
     4 enable threads 2 and 3. *)
  let enable_bit n = bit ctrl.value (if n < 2 then n else n + 1) in
  (* One bank of per-thread registers. Returns its writes as (address,
     register, write rule), its RX pop strobe, and the thread's core inputs. *)
  let bank n =
    (* Threads 2 and 3 share the addresses of threads 0 and 1: PAIR picks
       which two the banks reach. *)
    let a = Addr.for_thread (n land 1) in
    let here = pair.value ==:. n / 2 in
    let write_to addr = write_to addr &: here in
    let config ?init name width = config ?init (sprintf "cfg_t%d_%s" n name) width in
    let start = config "start" Pe_core.pc_bits in
    let out_cfg = config ~init:0x10 "out_cfg" 8 in
    let set_cfg = config ~init:0x10 "set_cfg" 8 in
    let in_base = config "in_base" 3 in
    let threshold = config ~init:8 "threshold" 5 in
    let timeout_vector = config "timeout_vector" Pe_core.pc_bits in
    let timeout = config "timeout" 16 in
    let sideset = config "sideset" 6 in
    let clkdiv = config "clkdiv" 16 in
    let shift = config "shift" 6 in
    let crc_poly_lo = config "crc_poly_lo" 16 in
    let crc_poly_hi = config "crc_poly_hi" 16 in
    let crc_init_lo = config "crc_init_lo" 16 in
    let crc_init_hi = config "crc_init_hi" 16 in
    let writes =
      List.map
        [ Addr.start, start
        ; Addr.out_cfg, out_cfg
        ; Addr.set_cfg, set_cfg
        ; Addr.in_base, in_base
        ; Addr.threshold, threshold
        ; Addr.timeout_vector, timeout_vector
        ; Addr.timeout, timeout
        ; Addr.sideset, sideset
        ; Addr.clkdiv, clkdiv
        ; Addr.shift, shift
        ; Addr.crc_poly_lo, crc_poly_lo
        ; Addr.crc_poly_hi, crc_poly_hi
        ; Addr.crc_init_lo, crc_init_lo
        ; Addr.crc_init_hi, crc_init_hi
        ]
        ~f:(fun (offset, (r : Variable.t)) ->
          let addr = a offset in
          addr, r, when_ (write_to addr) [ r <-- select data_now (width r.value - 1) 0 ])
    in
    let rx_pop = wire 1 in
    let core_in =
      { Pe_core.Thread_in.enable = enable_bit n
      ; start = start.value
      ; out_base = select out_cfg.value 2 0
      ; out_count = select out_cfg.value 7 4
      ; set_base = select set_cfg.value 2 0
      ; set_count = select set_cfg.value 7 4
      ; in_base = in_base.value
      ; threshold = threshold.value
      ; timeout_vector = timeout_vector.value
      ; timeout = timeout.value
      ; sideset_base = select sideset.value 2 0
      ; sideset_count = select sideset.value 5 4
      ; clkdiv = clkdiv.value
      ; out_msb_first = bit shift.value 0
      ; in_msb_first = bit shift.value 1
      ; autopull = bit shift.value 2
      ; autopush = bit shift.value 3
      ; crc_invert = bit shift.value 4
      ; crc_in = bit shift.value 5
      ; crc_poly = crc_poly_hi.value @: crc_poly_lo.value
      ; crc_init = crc_init_hi.value @: crc_init_lo.value
      ; tx_push = write_to (a Addr.tx_fifo)
      ; tx_data = data_now
      ; rx_pop
      }
    in
    writes, rx_pop, core_in
  in
  let banks = List.init Pe_core.num_threads ~f:bank in
  let bank_in n =
    let _, _, core_in = List.nth_exn banks n in
    core_in
  in
  let buf_read = wire 1 in
  let live (r : Variable.t) a = mux2 (write_to a) data_now r.value in
  let core =
    Pe_core.create
      ?memory
      { Pe_core.I.clock = i.clock
      ; clear = i.clear
      ; prog_we =
          repeat (data_done &: is_write &: (addr <:. Addr.program_words)) Pe_core.num_threads
          &: (if is Load_writes_both then ones Pe_core.num_threads else select load.value 7 4)
      ; prog_addr = select load.value (Pe_core.page_bits - 1) 0 @: select addr 5 0
      ; prog_data = data_now
      ; pin_modes = pin_modes.value
      ; pins_in = i.uio_in
      ; sync_bypass = sync_bypass.value
      ; chain = bit ctrl.value 2
      ; buf_mode = select buf_ctrl.value 1 0
      ; buf_thread = select buf_ctrl.value 3 2
      ; buf_end = buf_end.value
      ; buf_set_ptr = write_to Addr.buf_ptr
      ; buf_ptr_in = select data_now (Pe_core.buffer_bits - 1) 0
      ; buf_write = write_to Addr.buf_data
      ; buf_data = data_now
      ; buf_read
      ; cap =
          { mask = select cap_ctrl.value 7 0
          ; trig_pin = select cap_ctrl.value 10 8
          ; trig_level = bit cap_ctrl.value 11
          ; trig_en = bit cap_ctrl.value 12
          }
      ; smp =
          { enable = bit smp_ctrl.value 0
          ; pin = smp_pin
          ; invert = bit smp_ctrl.value 4
          ; sync_enable = bit smp_ctrl.value 5
          ; misses = select smp_ctrl.value 8 6
          ; blank = select smp_time.value 4 0
          ; sample = select smp_time.value 9 5
          ; wrap = select smp_time.value 14 10
          ; sync = smp_sync.value
          ; prescale = select smp_pre.value 9 0
          ; shift = select smp_pre.value 12 10
          ; stuff = select smp_pre.value 15 13
          ; fall = smp_fall
          }
      ; inj =
          { ctrl = live inj_ctrl Addr.inj_ctrl
          ; time = live inj_time Addr.inj_time
          ; write = write_to Addr.inj_ctrl
          }
      ; t0 = bank_in 0
      ; t1 = bank_in 1
      ; t2 = bank_in 2
      ; t3 = bank_in 3
      }
  in
  let rx_nonempty n = (Pe_core.O.thread core n).rx_level <>:. 0 in
  let tx_full n = (Pe_core.O.thread core n).tx_level ==:. Tiny_fifo.depth in
  (* Read data, selected by the address in the command byte as it completes. *)
  let read_addr = select cmd_now 6 0 in
  let table = Array.create ~len:(Addr.last + 2) (zero 16) in
  table.(Addr.ctrl) <- uresize ctrl.value 16;
  table.(Addr.inj_ctrl) <- inj_ctrl.value;
  table.(Addr.inj_time) <- inj_time.value;
  table.(Addr.inj_status) <- uresize core.inj_status 16;
  table.(Addr.pair) <- uresize pair.value 16;
  table.(Addr.pin_modes) <- pin_modes.value;
  table.(Addr.sync_bypass) <- uresize sync_bypass.value 16;
  table.(Addr.load) <- uresize load.value 16;
  table.(Addr.cap_ctrl) <- uresize cap_ctrl.value 16;
  table.(Addr.cap_status) <- uresize (core.cap.done_ @: core.cap.triggered) 16;
  table.(Addr.buf_ctrl) <- uresize buf_ctrl.value 16;
  table.(Addr.buf_ptr) <- uresize core.buf_ptr 16;
  table.(Addr.buf_end) <- uresize buf_end.value 16;
  table.(Addr.buf_data) <- core.buf_word;
  table.(Addr.smp_ctrl) <- uresize smp_ctrl.value 16;
  table.(Addr.smp_time) <- uresize smp_time.value 16;
  table.(Addr.smp_sync) <- uresize smp_sync.value 16;
  table.(Addr.smp_pre) <- uresize smp_pre.value 16;
  table.(Addr.smp_status) <- uresize (core.smp.state.synced @: core.smp.state.carrier) 16;
  (* A bank address reads thread n's register, or thread n + 2's when
     PAIR is set. *)
  let bank_entries n =
    let writes, _, _ = List.nth_exn banks n in
    let a = Addr.for_thread (n land 1) in
    let t = Pe_core.O.thread core n in
    List.map writes ~f:(fun (addr, (r : Variable.t), _) -> addr, uresize r.value 16)
    @ [ a Addr.rx_fifo, mux2 (rx_nonempty n) t.rx_data (zero 16)
      ; a Addr.status, concat_msb [ t.pc; enable_bit n; t.rx_level; gnd; t.tx_level ]
      ]
  in
  List.iter [ 0; 1 ] ~f:(fun n ->
    List.iter2_exn (bank_entries n) (bank_entries (n + 2)) ~f:(fun (addr, low) (_, high) ->
      table.(addr) <- mux2 pair.value high low));
  (* The last entry is zero, and mux repeats it for higher addresses. *)
  let read_value = mux read_addr (Array.to_list table) in
  buf_read <== (cmd_done &: ~:(bit cmd_now 7) &: (read_addr ==:. Addr.buf_data));
  List.iteri banks ~f:(fun n (_, rx_pop, _) ->
    rx_pop
    <== (cmd_done
         &: ~:(bit cmd_now 7)
         &: (read_addr ==:. Addr.for_thread (n land 1) Addr.rx_fifo)
         &: (pair.value ==:. n / 2)
         &: rx_nonempty n));
  compile
    ([ if_
         cs_n
         [ bit_count <--. 0 ]
         [ when_
             rise
             [ shift_in <-- select shifted 22 0
             ; when_ (bit_count.value <:. 24) [ bit_count <-- bit_count.value +:. 1 ]
             ; when_ (bit_count.value ==:. 7) [ cmd <-- cmd_now; miso_shift <-- read_value ]
             ]
         ; (* MISO changes on falling edges, once the host has sampled the
              first data bit. *)
           when_
             (fall &: (bit_count.value >=:. if is Miso_shifts_early then 8 else 9))
             [ miso_shift <-- sll miso_shift.value 1 ]
         ]
     ; when_ (write_to Addr.ctrl) [ ctrl <-- select data_now 4 0 ]
     ; when_ (write_to Addr.inj_ctrl) [ inj_ctrl <-- data_now ]
     ; when_ (write_to Addr.inj_time) [ inj_time <-- data_now ]
     ; when_ (write_to Addr.pair) [ pair <-- select data_now 0 0 ]
     ; when_ (write_to Addr.pin_modes) [ pin_modes <-- data_now ]
     ; when_ (write_to Addr.sync_bypass) [ sync_bypass <-- select data_now 7 0 ]
     ; when_ (write_to Addr.load) [ load <-- select data_now 7 0 ]
     ; when_ (write_to Addr.cap_ctrl) [ cap_ctrl <-- select data_now 12 0 ]
     ; when_ (write_to Addr.buf_ctrl) [ buf_ctrl <-- select data_now 3 0 ]
     ; when_
         (write_to Addr.buf_end)
         [ buf_end <-- select data_now (Pe_core.buffer_bits - 1) 0 ]
     ; when_ (write_to Addr.smp_ctrl) [ smp_ctrl <-- select data_now 8 0 ]
     ; when_ (write_to Addr.smp_time) [ smp_time <-- select data_now 14 0 ]
     ; when_ (write_to Addr.smp_sync) [ smp_sync <-- select data_now 7 0 ]
     ; when_ (write_to Addr.smp_pre) [ smp_pre <-- data_now ]
     ]
     @ List.concat_map banks ~f:(fun (writes, _, _) ->
       List.map writes ~f:(fun (_, _, w) -> w)));
  { O.uo_out =
      concat_lsb
        [ msb miso_shift.value
        ; bit ctrl.value 0
        ; rx_nonempty 0
        ; tx_full 0
        ; bit ctrl.value 1
        ; rx_nonempty 1
        ; tx_full 1
        ; core.cap.done_
        ]
  ; uio_out = core.pads_out
  ; uio_oe = core.pads_oe
  }
;;
