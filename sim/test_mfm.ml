(* The MFM floppy writer ([Firmware.mfm_encode] on thread 0 making the
   cells, [Firmware.mfm_write] on thread 1 putting them on the write data
   line) against a reader written here from the IBM System 34 format, as
   a floppy controller's data separator and its sector logic read a disk:
   every transition a pulse on the line, shorter than half a half cell;
   transitions 2, 3 or 4 half cells apart and nothing else, which puts
   every one on one grid of half cells; a field found by the cells 0x4489,
   an A1 with its clock left out, and the bytes read from there, a clock
   and a data cell to a bit, most significant bit first; every clock cell
   a transition exactly when the data bits either side of it are both 0,
   but in a mark; three marks, then the address mark: 0xFE an ID field
   (cylinder, head, sector, size code, two CRC bytes), 0xFB or 0xF8 a data
   field of 128 << size bytes after the last ID's size code and two CRC
   bytes; each CRC CRC-16-CCITT from 0xFFFF over the three A1s, the
   address mark and the bytes after it, the CRC bytes high first; the
   gaps between as runs of bytes. The cocotb test runs the same firmware
   on the RTL, read by an MFM decoder for sigrok that this project did
   not write. *)

open! Core
module Isa = Pe_model.Isa
module Asm = Pe_model.Asm
module Firmware = Pe_model.Firmware

type field =
  | Fill of int * int (* a run of bytes: how many, and the byte *)
  | Id of
      { cylinder : int
      ; head : int
      ; sector : int
      ; size : int
      ; crc_good : bool
      }
  | Data of
      { mark : int
      ; data : int list
      ; crc_good : bool
      }
[@@deriving sexp_of, equal, compare]

(* CRC-16-CCITT as the format defines it: x^16 + x^12 + x^5 + 1, most
   significant bit first, from 0xFFFF. *)
let crc16 bytes =
  List.fold bytes ~init:0xFFFF ~f:(fun c b ->
    Fn.apply_n_times
      ~n:8
      (fun c -> if c land 0x8000 <> 0 then ((c lsl 1) lxor 0x1021) land 0xFFFF else (c lsl 1) land 0xFFFF)
      (c lxor (b lsl 8)))
;;

let%test_unit "CRC-16-CCITT of 123456789 is 0x29B1" =
  [%test_result: int] (crc16 (List.map (String.to_list "123456789") ~f:Char.to_int)) ~expect:0x29B1
;;

let mark_cells = 0x4489

type token =
  | Mark
  | Byte of int

(* The cells, one per half cell from the first transition on, 1 for a
   transition; or what is wrong with the line. [half]: samples to a half
   cell. *)
let cells ~half (line : bool array) =
  let n = Array.length line in
  let falls = List.filter (List.range 1 n) ~f:(fun t -> line.(t - 1) && not line.(t)) in
  let too_long =
    List.find falls ~f:(fun t ->
      let rec low k = if t + k < n && not line.(t + k) then low (k + 1) else k in
      2 * low 0 >= half)
  in
  match falls, too_long with
  | [], _ -> Error "no transition"
  | _, Some t -> Error (sprintf "a pulse at %d longer than half a half cell" t)
  | first :: _, None ->
    let gaps = List.map (List.zip_exn (List.drop_last_exn falls) (List.tl_exn falls)) ~f:(fun (a, b) -> b - a) in
    (match List.findi gaps ~f:(fun _ g -> not (List.mem [ 2 * half; 3 * half; 4 * half ] g ~equal:Int.equal)) with
     | Some (k, g) -> Error (sprintf "transitions %d samples apart after the %dth, at %d" g k first)
     | None ->
       Ok (1 :: List.concat_map gaps ~f:(fun g -> List.init (g / half) ~f:(fun k -> Bool.to_int (k = (g / half) - 1)))))
;;

(* The bytes and marks, aligned on the first mark. Before the first
   transition and after the last the line is idle: cells of 0 there, and
   no clock to check. *)
let tokens cells =
  let word a i = List.fold (List.range i (i + 16)) ~init:0 ~f:(fun v k -> (v lsl 1) lor if k < Array.length a then a.(k) else 0) in
  let a = Array.of_list cells in
  match List.find (List.range 0 (Array.length a)) ~f:(fun i -> word a i = mark_cells) with
  | None -> Error "no mark"
  | Some m ->
    let lead = (16 - (m % 16)) % 16 in
    let a = Array.append (Array.create ~len:lead 0) a in
    let n = Array.length a in
    let last = n - 1 in
    let rec go i prev acc =
      if i >= n
      then Ok (List.rev acc)
      else (
        let w = word a i in
        if w = mark_cells
        then go (i + 16) 1 (Mark :: acc)
        else (
          let bit j = (w lsr (14 - (2 * j))) land 1 in
          let clock j = (w lsr (15 - (2 * j))) land 1 in
          let b = List.fold (List.range 0 8) ~init:0 ~f:(fun v j -> (v lsl 1) lor bit j) in
          let wrong j =
            let before = if j = 0 then prev else bit (j - 1) in
            let p = i + (2 * j) in
            p >= lead && p <= last && clock j <> Bool.to_int (before = 0 && bit j = 0)
          in
          match List.find (List.range 0 8) ~f:wrong with
          | Some j -> Error (sprintf "the clock before bit %d of byte %d is wrong" (7 - j) (i / 16))
          | None -> go (i + 16) (bit 7) (Byte b :: acc)))
    in
    go 0 0 []
;;

(* The fields: three marks and an address mark start one; bytes between
   are runs. *)
let fields tokens =
  let rec take k l acc =
    if k = 0
    then Some (List.rev acc, l)
    else (
      match l with
      | Byte b :: rest -> take (k - 1) rest (b :: acc)
      | _ -> None)
  in
  let rec go size acc = function
    | [] -> Ok (List.rev acc)
    | Mark :: Mark :: Mark :: Byte m :: rest ->
      let a1 = [ 0xA1; 0xA1; 0xA1; m ] in
      let good bytes crc = crc16 (a1 @ bytes) = (List.nth_exn crc 0 lsl 8) lor List.nth_exn crc 1 in
      (match m with
       | 0xFE ->
         (match take 6 rest [] with
          | Some ([ c; h; r; n; k0; k1 ], rest) ->
            go
              (Some n)
              (Id { cylinder = c; head = h; sector = r; size = n; crc_good = good [ c; h; r; n ] [ k0; k1 ] }
               :: acc)
              rest
          | _ -> Error "an ID field cut short")
       | 0xFB | 0xF8 ->
         (match size with
          | Some n when n <= 3 ->
            (match take ((128 lsl n) + 2) rest [] with
             | Some (bytes, rest) ->
               let data = List.take bytes (128 lsl n) in
               let crc = List.drop bytes (128 lsl n) in
               go size (Data { mark = m; data; crc_good = good data crc } :: acc) rest
             | None -> Error "a data field cut short")
          | _ -> Error "a data field with no ID before it")
       | m -> Error (sprintf "address mark 0x%02X" m))
    | Mark :: _ -> Error "marks not in threes"
    | Byte b :: rest ->
      (match acc with
       | Fill (k, v) :: acc' when v = b -> go size (Fill (k + 1, v) :: acc') rest
       | _ -> go size (Fill (1, b) :: acc) rest)
  in
  go None [] tokens
;;

let read ~half line = Result.bind (cells ~half line) ~f:(fun c -> Result.bind (tokens c) ~f:fields)

(* The chip writing [items], thread 1 at [clkdiv] (a half cell is 8 of its
   ticks), the host keeping thread 0's FIFO full: the write data line,
   cycle by cycle, and the samples to a half cell. *)
let line
  ?(encode = Firmware.mfm_encode)
  ?(write = Firmware.mfm_write)
  ?(config = Firmware.mfm_encode_config)
  ?(clkdiv = 1)
  items
  =
  let m =
    Isa.create_separate
      ~programs:[| Asm.assemble encode; Asm.assemble write |]
      ~pin_modes:(Array.init Isa.num_pins ~f:(fun i -> if i = 0 then Isa.Pin_mode.Push_pull else Input))
      ~threads:[ config; Firmware.mfm_write_config ~clkdiv ]
  in
  Isa.set_chain m true;
  let words = Firmware.mfm_words items in
  let pending = Queue.of_list words in
  let cycles = ((List.length words * 3 * 16) + 64) * 8 * max 1 clkdiv in
  let line = Array.create ~len:cycles true in
  for t = 0 to cycles - 1 do
    (match Queue.peek pending with
     | Some v -> if Isa.push_tx m ~thread:0 v then ignore (Queue.dequeue pending : int option)
     | None -> ());
    Isa.step m ~inputs:0;
    line.(t) <- Isa.lines m ~inputs:0 land 1 = 1
  done;
  8 * max 1 clkdiv, line
;;

let run ?encode ?write ?config ?clkdiv items =
  let half, l = line ?encode ?write ?config ?clkdiv items in
  read ~half l
;;

(* What a sector should read as: [gap] and [gap3] bytes of 0x4E, the 12
   zeros before each field, 22 bytes of 0x4E between them. *)
let sector_fields ?(gap = 50) ?(gap3 = 54) ~cylinder ~head ~sector ~size data =
  [ Fill (gap, 0x4E)
  ; Fill (12, 0)
  ; Id { cylinder; head; sector; size; crc_good = true }
  ; Fill (22, 0x4E)
  ; Fill (12, 0)
  ; Data { mark = 0xFB; data; crc_good = true }
  ; Fill (gap3, 0x4E)
  ]
;;

(* Runs of the same byte next to each other are one. *)
let rec merged = function
  | Fill (a, v) :: Fill (b, w) :: rest when v = w -> merged (Fill (a + b, v) :: rest)
  | x :: rest -> x :: merged rest
  | [] -> []
;;

(* Two sectors: 128 bytes starting with a 1 before a 0 (a clock that must
   not be written), an A1 that is no mark, 0xFF and the gap's own byte;
   then 256 bytes counting down. *)
let data1 = [ 0x01; 0x00; 0xA1; 0xFF; 0x4E; 0x80 ] @ List.init 122 ~f:(fun i -> ((i + 6) * 37) land 0xFF)
let data2 = List.init 256 ~f:(fun i -> 0xFF - i)
let session = [ 0, 0, 1, 0, data1; 79, 1, 18, 1, data2 ]

let session_items =
  List.concat_map session ~f:(fun (cylinder, head, sector, size, data) ->
    Firmware.mfm_sector ~cylinder ~head ~sector ~size data)
;;

let session_ok =
  Ok
    (merged
       (List.concat_map session ~f:(fun (cylinder, head, sector, size, data) ->
          sector_fields ~cylinder ~head ~sector ~size data)))
;;

let%test_unit "programs: 58 and 3 words" =
  [%test_result: int list]
    [ Array.length (Asm.assemble Firmware.mfm_encode); Array.length (Asm.assemble Firmware.mfm_write) ]
    ~expect:[ 58; 3 ]
;;

let%test_unit "the ID field of a PC disk's first sector, 00 00 01 02, ends CA 6F" =
  let half, l = line (Firmware.mfm_gap 4 @ Firmware.mfm_field ~mark:0xFE [ 0; 0; 1; 2 ] @ Firmware.mfm_gap 2) in
  let bytes =
    Result.bind (cells ~half l) ~f:tokens
    |> Result.ok_or_failwith
    |> List.filter_map ~f:(function
      | Byte b -> Some b
      | Mark -> None)
  in
  [%test_result: int list]
    (List.take (List.drop bytes 17) 6)
    ~expect:[ 0x00; 0x00; 0x01; 0x02; 0xCA; 0x6F ]
;;

(* The first four bytes of each data field are enough to show. *)
let short = function
  | Data d -> Data { d with data = List.take d.data 4 }
  | f -> f
;;

let%expect_test "two sectors, a half cell of 8 ticks at 1 and 5 clocks a tick" =
  List.iter [ 1; 5 ] ~f:(fun clkdiv ->
    [%test_result: (field list, string) Result.t] (run ~clkdiv session_items) ~expect:session_ok);
  print_s [%sexp (Result.map (run session_items) ~f:(List.map ~f:short) : (field list, string) Result.t)];
  [%expect {|
    (Ok
     ((Fill 50 78) (Fill 12 0)
      (Id (cylinder 0) (head 0) (sector 1) (size 0) (crc_good true)) (Fill 22 78)
      (Fill 12 0) (Data (mark 251) (data (1 0 161 255)) (crc_good true))
      (Fill 104 78) (Fill 12 0)
      (Id (cylinder 79) (head 1) (sector 18) (size 1) (crc_good true))
      (Fill 22 78) (Fill 12 0)
      (Data (mark 251) (data (255 254 253 252)) (crc_good true)) (Fill 54 78)))
    |}]
;;

let%test_unit "random sectors" =
  let gen =
    let open Quickcheck.Generator.Let_syntax in
    let%bind cylinder = Int.gen_incl 0 255 in
    let%bind head = Int.gen_incl 0 255 in
    let%bind sector = Int.gen_incl 0 255 in
    let%bind gap = Int.gen_incl 1 8 in
    let%bind gap3 = Int.gen_incl 1 8 in
    let%map data = List.gen_with_length 128 (Int.gen_incl 0 255) in
    cylinder, head, sector, gap, gap3, data
  in
  Quickcheck.test
    (List.gen_with_length 2 gen)
    ~trials:20
    ~sexp_of:[%sexp_of: (int * int * int * int * int * int list) list]
    ~f:(fun sectors ->
      let items =
        List.concat_map sectors ~f:(fun (cylinder, head, sector, gap, gap3, data) ->
          Firmware.mfm_sector ~gap ~gap3 ~cylinder ~head ~sector ~size:0 data)
      in
      [%test_result: (field list, string) Result.t]
        (run items)
        ~expect:
          (Ok
             (merged
                (List.concat_map sectors ~f:(fun (cylinder, head, sector, gap, gap3, data) ->
                   sector_fields ~gap ~gap3 ~cylinder ~head ~sector ~size:0 data)))))
;;

let%expect_test "planted bugs" =
  let caught ?encode ?write ?config () =
    not ([%equal: (field list, string) Result.t] (run ?encode ?write ?config session_items) session_ok)
  in
  let fw good ~pattern ~with_ =
    let s = String.substr_replace_first good ~pattern ~with_ in
    assert (not (String.equal s good));
    s
  in
  let e = fw Firmware.mfm_encode
  and w = fw Firmware.mfm_write in
  let c = Firmware.mfm_encode_config in
  printf "the programs as they are: %s\n" (if caught () then "WRONG" else "right");
  List.iter
    [ "the clock from this bit alone (FM)", caught ~encode:(e ~pattern:"or x, y                 ; the clock" ~with_:"mov x, y                ; the clock") ()
    ; "the data cells not inverted", caught ~encode:(e ~pattern:"not x, y                ; the data" ~with_:"mov x, y                ; the data") ()
    ; "the last bit lost between bytes", caught ~encode:(e ~pattern:"mov y, osr\n        in y, 2" ~with_:"mov x, osr\n        in x, 2") ()
    ; "the kind read from bit 0 alone", caught ~encode:(e ~pattern:"in y, 2\n        in null, 14" ~with_:"in y, 1\n        in null, 15") ()
    ; "the marks written with their clock", caught ~encode:(e ~pattern:"set x, 14" ~with_:"set x, 10") ()
    ; "two marks", caught ~encode:(e ~pattern:"set y, 2                ; three marks" ~with_:"set y, 1                ; three marks") ()
    ; "the CRC not started at the marks", caught ~encode:(e ~pattern:"marks:  mov crc, null" ~with_:"marks:  nop") ()
    ; "the CRC started after each mark", caught ~encode:(e ~pattern:"        push\n        jmp y-- a1" ~with_:"        mov crc, null\n        push\n        jmp y-- a1") ()
    ; "the CRC not turned round", caught ~encode:(e ~pattern:"r1:     out y, 1" ~with_:"        jmp c1\nr1:     out y, 1") ()
    ; "the CRC's low byte left out", caught ~encode:(e ~pattern:"        push\n        mov osr, osr" ~with_:"        push\n        jmp next") ()
    ; "the polynomial not reversed", caught ~config:{ c with crc_poly = 0x1021 } ()
    ; "the CRC from 0", caught ~config:{ c with crc_init = 0 } ()
    ; "the bits least significant first", caught ~config:{ c with out_msb_first = false } ()
    ; "a half cell of 7 ticks", caught ~write:(w ~pattern:"set pins, 1 [4]" ~with_:"set pins, 1 [3]") ()
    ; "a pulse a half cell long", caught ~write:(w ~pattern:"out pins, 1 [1]         ; 0..1: a transition is a pulse low\n        set pins, 1 [4]" ~with_:"out pins, 1 [4]         ; 0..1: a transition is a pulse low\n        set pins, 1 [1]") ()
    ; "the line left low", caught ~write:(w ~pattern:"set pins, 1 [4]" ~with_:"set pins, 0 [4]") ()
    ]
    ~f:(fun (name, c) -> printf "%-38s %s\n" name (if c then "caught" else "MISSED"));
  [%expect {|
    the programs as they are: right
    the clock from this bit alone (FM)     caught
    the data cells not inverted            caught
    the last bit lost between bytes        caught
    the kind read from bit 0 alone         caught
    the marks written with their clock     caught
    two marks                              caught
    the CRC not started at the marks       caught
    the CRC started after each mark        caught
    the CRC not turned round               caught
    the CRC's low byte left out            caught
    the polynomial not reversed            caught
    the CRC from 0                         caught
    the bits least significant first       caught
    a half cell of 7 ticks                 caught
    a pulse a half cell long               caught
    the line left low                      caught
    |}]
;;
