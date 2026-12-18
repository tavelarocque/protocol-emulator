(* Command-line tools for writing firmware without the rest of the project:

     pe_sim asm PROGRAM.s
       assembles PROGRAM.s and prints one hex word per line, as the
       firmware images in test/ are. A comment [; @period EXPR] on a
       label's line declares how many ticks one turn of the loop there
       takes, as [y + 4] or [64]; if any path through the loop takes
       another time, assembly fails and says which (timing/timing.ml)

     pe_sim timing PROGRAM.s
       prints, for every label that starts a loop, how long one turn takes:
       a number of ticks, a sum of the X and Y values at the label, the
       times that differ, or why it is not fixed

     pe_sim run PROGRAM.s [-config k=v,...] [-mode P=pp|od|in ...]
                [-tx FILE] [-cycles N] [-inputs HEX] [-stimulus FILE]
       runs it on thread 0 of the reference model (model/isa.ml, the model
       the RTL is checked against every cycle). TX words (one per line,
       decimal or 0x hex) are pushed whenever the TX FIFO has room. Prints
       every change of the 8 protocol pins' output as "pins CYCLE XX" (bit
       k = pin Pk as driven; an open-drain 1 and an input read as 1), and
       every word the thread pushes as "rx CYCLE WORD". Pins that are inputs
       read [-inputs] (default 0xFF). [-stimulus FILE] changes those levels
       as the run goes: each line is "CYCLE HEX", meaning that from that
       cycle on the input pins read HEX (bit k = pin Pk), until the next
       line's cycle. Lines must be in increasing cycle order; blank lines
       and lines starting with # are skipped.

       [-lines] prints the level on each wire instead, as "lines CYCLE XX":
       inputs as the stimulus has them, open-drain pins as the wired AND.
       [-bypass HEX] sets SYNC_BYPASS: those input pins are read without
       the two-cycle synchroniser. [-thread1 PROGRAM.s] runs a second
       program on thread 1, from its own program memory, with [-config1]
       and [-tx1]; its RX words print as "rx1 CYCLE WORD". [-thread2] and
       [-thread3], with their own -config and -tx flags, do the same for
       threads 2 and 3 (each needs the threads before it).

     The run itself is Pe_model.Sim_run (model/sim_run.ml), which the
     playground (docs/playground.html) runs too, compiled to JavaScript.

   -config keys are the thread configuration's fields, as in docs/isa.md:
   start, out_base, out_count, set_base, set_count, in_base, threshold,
   timeout_vector, timeout, sideset_base, sideset_count, clkdiv,
   out_msb_first, in_msb_first (0 or 1). *)

open! Core
module Isa = Pe_model.Isa
module Asm = Pe_model.Asm
module Sim_run = Pe_model.Sim_run
module Timing = Pe_timing.Timing

(* An error in what the user gave (a program that does not assemble, a bad
   flag, a missing file) prints as one line and exits 1. [user_error]
   recognises only those; any other exception means a bug in the tools, is
   never caught here, and is raised as usual with its backtrace. *)
let user_error exn =
  match exn with
  | Failure msg | Sys_error msg -> Some msg
  | _ ->
    (match Exn.sexp_of_t exn with
     | Sexp.List
         [ Sexp.Atom "assembly error"
         ; Sexp.List [ Sexp.Atom "line"; Sexp.Atom line ]
         ; Sexp.List [ Sexp.Atom "msg"; Sexp.Atom msg ]
         ] -> Some (sprintf "line %s: %s" line msg)
     | Sexp.List
         [ Sexp.Atom "assembly error"
         ; Sexp.List [ Sexp.Atom "line"; Sexp.Atom line ]
         ; Sexp.Atom msg
         ; (Sexp.Atom arg | Sexp.List [ _; Sexp.Atom arg ])
         ] -> Some (sprintf "line %s: %s %S" line msg (String.strip arg))
     | Sexp.List
         [ Sexp.Atom "assembly error"
         ; Sexp.List [ Sexp.Atom "line"; Sexp.Atom line ]
         ; Sexp.Atom msg
         ] -> Some (sprintf "line %s: %s" line msg)
     | Sexp.List
         [ Sexp.Atom "program does not fit"
         ; Sexp.List [ Sexp.Atom "origin"; Sexp.Atom origin ]
         ; Sexp.List [ Sexp.Atom "instructions"; Sexp.Atom count ]
         ; Sexp.List [ Sexp.Atom "program_size"; Sexp.Atom size ]
         ] ->
       Some
         (sprintf
            "program does not fit: %s instructions from address %s, program memory \
             holds %s"
            count
            origin
            size)
     | Sexp.List (Sexp.Atom "assembly error" :: _) as sexp ->
       Some (Sexp.to_string_mach sexp)
     | _ -> None)
;;

let is_user_error exn = Option.is_some (user_error exn)
let user_error_exn exn = Option.value_exn (user_error exn)

let run_clean ?file f =
  try f () with
  | exn when is_user_error exn ->
    let msg = user_error_exn exn in
    (match file with
     | Some file when String.is_prefix msg ~prefix:(file ^ ": ") -> eprintf "%s\n" msg
     | Some file -> eprintf "%s: %s\n" file msg
     | None -> eprintf "pe_sim: %s\n" msg);
    exit 1
;;

let asm_cmd =
  Command.basic
    ~summary:"assemble a program; one hex word per line"
    (let%map_open.Command file = anon ("PROGRAM.s" %: string) in
     fun () ->
       run_clean ~file (fun () ->
         let source = In_channel.read_all file in
         let program = Asm.assemble source in
         match Timing.check source with
         | [] -> Array.iter program ~f:(fun i -> printf "%04x\n" (Isa.Instruction.encode i))
         | errors ->
           List.iter errors ~f:(fun e -> eprintf "%s: %s\n" file e);
           exit 1))
;;

let timing_cmd =
  Command.basic
    ~summary:"how long one turn of each loop takes, from the program alone"
    (let%map_open.Command file = anon ("PROGRAM.s" %: string) in
     fun () ->
       run_clean ~file (fun () ->
         List.iter (Timing.report (In_channel.read_all file)) ~f:(fun (label, addr, v) ->
           printf "%-12s %3d  %s\n" label addr (Timing.describe v))))
;;

let run_cmd =
  Command.basic
    ~summary:"run a program on the reference model"
    (let%map_open.Command file = anon ("PROGRAM.s" %: string)
     and config =
       flag
         "-config"
         (optional_with_default "" string)
         ~doc:
           "k=v,... thread config: start out_base out_count set_base set_count in_base \
            threshold timeout_vector timeout sideset_base sideset_count clkdiv \
            out_msb_first in_msb_first autopull autopush crc_poly crc_init crc_invert crc_in"
     and modes = flag "-mode" (listed string) ~doc:"P=pp|od|in pin mode (default in)"
     and tx = flag "-tx" (optional string) ~doc:"FILE TX words, one per line"
     and cycles = flag "-cycles" (optional_with_default 100_000 int) ~doc:"N cycles to run"
     and inputs = flag "-inputs" (optional_with_default "0xFF" string) ~doc:"HEX input pin levels"
     and stimulus =
       flag
         "-stimulus"
         (optional string)
         ~doc:"FILE input pin levels over time, one \"CYCLE HEX\" per line"
     and lines =
       flag
         "-lines"
         no_arg
         ~doc:" print the level on each wire (\"lines CYCLE XX\") instead of the output register"
     and bypass =
       flag
         "-bypass"
         (optional_with_default "0" string)
         ~doc:"HEX input pins read without the two-cycle synchroniser (SYNC_BYPASS)"
     and inject =
       flag
         "-inject"
         (optional string)
         ~doc:"pin=P,edge=E,count=K,offset=O,length=D arm at cycle 0 (E: either, rising, falling or 0..3)"
     and sampler =
       flag
         "-sampler"
         (optional_with_default "" string)
         ~doc:
           "k=v,... bit sampler config: enable pin invert sync_enable misses blank sample wrap \
            sync prescale shift stuff"
     and thread1 =
       flag "-thread1" (optional string) ~doc:"PROGRAM.s run this on thread 1 too, from its own memory"
     and config1 =
       flag "-config1" (optional_with_default "" string) ~doc:"k=v,... thread 1's config"
     and tx1 = flag "-tx1" (optional string) ~doc:"FILE thread 1's TX words (its RX words print as rx1)"
     and thread2 =
       flag "-thread2" (optional string) ~doc:"PROGRAM.s run this on thread 2 too (needs -thread1)"
     and config2 =
       flag "-config2" (optional_with_default "" string) ~doc:"k=v,... thread 2's config"
     and tx2 = flag "-tx2" (optional string) ~doc:"FILE thread 2's TX words (its RX words print as rx2)"
     and thread3 =
       flag "-thread3" (optional string) ~doc:"PROGRAM.s run this on thread 3 too (needs -thread2)"
     and config3 =
       flag "-config3" (optional_with_default "" string) ~doc:"k=v,... thread 3's config"
     and tx3 = flag "-tx3" (optional string) ~doc:"FILE thread 3's TX words (its RX words print as rx3)"
     in
     fun () ->
       run_clean (fun () ->
         let read_words = Option.value_map ~default:[] ~f:(fun f -> Sim_run.words_of_string (In_channel.read_all f)) in
         let assemble file =
           let source = In_channel.read_all file in
           try Asm.assemble source with
           | exn when is_user_error exn -> failwithf "%s: %s" file (user_error_exn exn) ()
         in
         let thread file config tx =
           { Sim_run.program = assemble file
           ; config = Sim_run.config_of_string config
           ; tx = read_words tx
           }
         in
         (* The threads after thread 0, in order: one cannot be left out
            while a later one is given. *)
         let rec later = function
           | [] -> []
           | (None, _, _, _) :: rest ->
             (match List.find rest ~f:(fun (f, _, _, _) -> Option.is_some f) with
              | Some (_, _, _, n) -> failwithf "-thread%d needs -thread%d" n (n - 1) ()
              | None -> [])
           | (Some f, config, tx, _) :: rest -> thread f config tx :: later rest
         in
         Sim_run.run
           ~lines
           ?inject:(Option.map inject ~f:Sim_run.injector_of_string)
           ~sync_bypass:(Sim_run.parse_int bypass)
           ~sampler:(Sim_run.sampler_of_string sampler)
           ~threads:
             (thread file config tx
              :: later
                   [ thread1, config1, tx1, 1; thread2, config2, tx2, 2; thread3, config3, tx3, 3 ])
           ~pin_modes:(Sim_run.modes_of_flags modes)
           ~cycles
           ~inputs:(Sim_run.parse_int inputs)
           ~stimulus:
             (Option.value_map stimulus ~default:[] ~f:(fun f ->
                Sim_run.stimulus_of_string (In_channel.read_all f)))
           ~emit:print_endline
           ()))
;;

let () =
  Command_unix.run
    (Command.group ~summary:"protocol emulator firmware tools" [ "asm", asm_cmd; "run", run_cmd; "timing", timing_cmd ])
;;
