(* How long each loop of a program takes, worked out from the program alone.

   An instruction takes one tick and then its delay field's ticks
   (docs/isa.md, "Cycle semantics"); a tick is one clock cycle, or [clkdiv]
   cycles. Nothing else changes how long an instruction takes except a
   stall: a [wait] until its pin matches, a [pull] on an empty TX FIFO, a
   [push] on a full RX FIFO, and an [out] or [in] whose autopull or autopush
   finds the FIFO empty or full. So once those are set aside, the time from
   one instruction to another along a path through the program is a sum
   that can be read off the listing, and the same for every input.

   This module follows every path from a label back to that label (one turn
   of a loop) and adds up its ticks. A counted loop inside it, a straight
   run of instructions closed by [jmp x-- head] (or [y--]) that does not
   write the counter, takes (counter + 1) times its body; the counter's
   value is followed through [set], [mov] and [jmp x--], as a number or as
   [x] or [y], the register's value when the turn starts. A turn's time is
   therefore a number, or a sum like [y + 4]: with Y = 46 there, that turn
   takes 50 ticks.

   A loop is reported as taking a fixed time when every path through it
   takes the same, whatever branch the data takes, when the FIFOs keep up.
   A path that waits on a pin, or whose time depends on a value the program
   reads (a counter loaded from the OSR, say), has no fixed time, and the
   loop is reported as such.

   A comment [; @period EXPR] on a label's line declares that loop's time;
   [check] fails with the paths that disagree, so a timing mistake is an
   assembly error ([pe_sim asm] runs it).

   The analysis follows the instruction set's documented rules. Whether the
   chip keeps them is what the formal proof of the RTL against its
   specification shows (docs/design-and-verification.md, section 3); the
   inline tests below check this module against the reference model on
   random programs. *)

open! Core
open Pe_model
open Isa

(* A linear sum c + kx·x + ky·y of the registers' values at the label. *)
module Lin = struct
  type t =
    { c : int
    ; x : int
    ; y : int
    }
  [@@deriving sexp_of, compare, equal]

  let const c = { c; x = 0; y = 0 }
  let zero = const 0
  let add a b = { c = a.c + b.c; x = a.x + b.x; y = a.y + b.y }
  let scale k a = { c = k * a.c; x = k * a.x; y = k * a.y }
  let is_const a = a.x = 0 && a.y = 0
  let eval a ~x ~y = a.c + (a.x * x) + (a.y * y)

  let to_string a =
    let term k name =
      match k with
      | 0 -> None
      | 1 -> Some name
      | k -> Some (sprintf "%d*%s" k name)
    in
    let terms = List.filter_opt [ term a.y "y"; term a.x "x" ] in
    match terms, a.c with
    | [], c -> Int.to_string c
    | ts, 0 -> String.concat ~sep:" + " ts
    | ts, c when c > 0 -> String.concat ~sep:" + " ts ^ sprintf " + %d" c
    | ts, c -> String.concat ~sep:" + " ts ^ sprintf " - %d" (-c)
  ;;

  (* "y + 4", "2*x + 3*y - 1", "17": terms of a number, x, y or k*name. *)
  let of_string s =
    let s = String.filter s ~f:(Fn.non Char.is_whitespace) |> String.lowercase in
    let s = String.substr_replace_all s ~pattern:"-" ~with_:"+-" in
    let term t =
      let sign, t = if String.is_prefix t ~prefix:"-" then -1, String.drop_prefix t 1 else 1, t in
      let k, name =
        match String.lsplit2 t ~on:'*' with
        | Some (k, name) -> Int.of_string_opt k, name
        | None ->
          (match Int.of_string_opt t with
           | Some n -> Some n, ""
           | None -> Some 1, t)
      in
      match k, name with
      | Some k, "" -> Some (const (sign * k))
      | Some k, "x" -> Some { zero with x = sign * k }
      | Some k, "y" -> Some { zero with y = sign * k }
      | _ -> None
    in
    String.split s ~on:'+'
    |> List.filter ~f:(Fn.non String.is_empty)
    |> List.map ~f:term
    |> Option.all
    |> Option.map ~f:(List.fold ~init:zero ~f:add)
  ;;
end

(* A register's value along a path: a linear sum of the values at the
   label, or something read from outside. *)
type value =
  | Known of Lin.t
  | Read

let dec = function
  | Known v -> Known (Lin.add v (Lin.const (-1)))
  | Read -> Read
;;

(* How one path that leaves the label ends. *)
type ending =
  | Back of Lin.t (* back at the label: this many ticks *)
  | Waits of int (* reaches a [wait] at this address *)
  | Data_dependent of int (* a counted loop at this address runs a count read from outside *)
  | Uncounted_loop of int (* revisits this address by a loop it cannot count *)
  | Leaves (* never comes back: runs into another part of the program *)
[@@deriving sexp_of]

type path =
  { ending : ending
  ; through : int list (* addresses, in order *)
  }
[@@deriving sexp_of]

(* The program, with what the listing says about each word. *)
type program =
  { instrs : Instruction.t array
  ; delay : int array (* the delay field without its side-set bits *)
  ; page : int array (* PAGE when the listing reaches this word *)
  ; line : int array (* the source line it was assembled from *)
  ; labels : (string * int) list
  ; declared : (string * int * Lin.t * int) list (* label, address, @period, line *)
  }

let program_of_source ?(origin = 0) source =
  let instrs, labels = Asm.assemble_with_labels ~origin source in
  let n = Array.length instrs in
  let page = Array.create ~len:n (origin / page_size) in
  let line_of = Array.create ~len:n 0 in
  let side_set = ref 0 in
  let declared = ref [] in
  (* The assembler's own walk down the listing, for PAGE and .side_set:
     model/asm.ml, pass 1 and pass 2. *)
  let count = ref 0 in
  let cur = ref (origin / page_size) in
  List.iteri (String.split_lines source) ~f:(fun i raw ->
    let line = i + 1 in
    let code, comment =
      match String.lsplit2 raw ~on:';' with
      | Some (code, comment) -> code, Some comment
      | None -> raw, None
    in
    let toks = Asm.tokens (String.lowercase (String.strip code)) in
    match toks with
    | [ ".side_set"; k ] -> side_set := Int.of_string k
    | [ ".align" ] ->
      while (origin + !count) % page_size <> 0 do
        incr count
      done;
      cur := (origin + !count) / page_size
    | [ ".page"; k ] -> cur := Int.of_string k
    | _ ->
      let rest, label =
        match String.lsplit2 (String.strip code) ~on:':' with
        | Some (lbl, rest) when Asm.is_label (String.strip lbl) ->
          rest, Some (String.lowercase (String.strip lbl))
        | _ -> code, None
      in
      (match label, comment with
       | Some lbl, Some comment ->
         let comment = String.strip comment in
         (match String.chop_prefix comment ~prefix:"@period" with
          | Some expr ->
            (match Lin.of_string expr with
             | Some period ->
               let addr = List.Assoc.find_exn labels lbl ~equal:String.equal in
               declared := (lbl, addr, period, line) :: !declared
             | None ->
               raise_s [%message "assembly error" (line : int) "cannot read @period" expr])
          | None -> ())
       | None, Some comment when String.is_prefix (String.strip comment) ~prefix:"@period" ->
         raise_s [%message "assembly error" (line : int) "@period must be on a label's line"]
       | _ -> ());
      let rest = String.strip rest in
      if not (String.is_empty rest)
      then (
        let k = !count in
        if k < n
        then (
          page.(k) <- !cur;
          line_of.(k) <- line);
        (match instrs.(k).op with
         | Set { dst = Page; value } -> cur := value % num_pages
         | _ -> ());
        incr count));
  let delay =
    Array.map instrs ~f:(fun i -> i.delay land ((1 lsl (4 - !side_set)) - 1))
  in
  { instrs; delay; page; line = line_of; labels; declared = List.rev !declared }
;;

let ticks p a = 1 + p.delay.(a)

(* [jmp]'s absolute target, with the thread's PAGE. *)
let target ~page addr = (page * page_size) + addr

(* The registers an instruction writes, as far as timing cares. *)
let writes_x_or_y (i : Instruction.t) =
  match i.op with
  | Set { dst = X | Y; _ } -> true
  | Mov { dst = X | Y; _ } -> true
  | Out { dst = X | Y; _ } -> true
  | Jmp { cond = X_dec | Y_dec; _ } -> true
  | Alu _ -> true
  | _ -> false
;;

(* If [h] starts a counted loop (a straight run of instructions that do not
   jump, wait or touch X or Y, closed by [jmp x-- h] or [jmp y-- h]), the
   address of that jump, its counter and the ticks of one turn. *)
let counted_loop p ~page h =
  let n = Array.length p.instrs in
  let rec go a body =
    if a >= n
    then None
    else (
      let i = p.instrs.(a) in
      match i.op with
      | Jmp { cond = (X_dec | Y_dec) as cond; addr } when target ~page addr = h ->
        Some (a, (if Cond.equal cond X_dec then `X else `Y), body + ticks p a)
      | Jmp _ | Wait _ -> None
      | _ when writes_x_or_y i -> None
      | _ -> go (a + 1) (body + ticks p a))
  in
  go h 0
;;

(* The static successors of each word: where a jump can go, with the PAGE
   the listing gives that word, and the next word. *)
let successors p a =
  let n = Array.length p.instrs in
  let next = if a + 1 < n then [ a + 1 ] else [] in
  match p.instrs.(a).op with
  | Jmp { cond = Always; addr } -> [ target ~page:p.page.(a) addr ]
  | Jmp { addr; _ } -> target ~page:p.page.(a) addr :: next
  | Set { dst = Page; value } ->
    (* the next word is reached with the new PAGE; its listing page says so *)
    ignore value;
    next
  | _ -> next
;;

(* The loop that [l] heads, as a compiler sees it: [l] and every word that
   can come back to [l] by a back edge (a jump or fall to [l] from a word
   that only runs after [l] has), without passing [l]. Dominators are
   counted from word 0, where every program here starts. A turn of the loop
   at [l] stays inside this set; a path that leaves it, into an enclosing
   loop say, is not a turn. *)
let natural_loop p l =
  let n = Array.length p.instrs in
  let preds = Array.create ~len:n [] in
  for a = 0 to n - 1 do
    List.iter (successors p a) ~f:(fun b -> if b < n then preds.(b) <- a :: preds.(b))
  done;
  (* Reachable from 0. *)
  let reach = Array.create ~len:n false in
  let rec mark a =
    if a < n && not reach.(a)
    then (
      reach.(a) <- true;
      List.iter (successors p a) ~f:mark)
  in
  mark 0;
  if not reach.(l)
  then None
  else (
    (* dom.(a): the words on every path from 0 to a, by iteration. *)
    let all = Int.Set.of_list (List.filter (List.range 0 n) ~f:(fun a -> reach.(a))) in
    let dom = Array.create ~len:n all in
    dom.(0) <- Int.Set.singleton 0;
    let changed = ref true in
    while !changed do
      changed := false;
      for a = 1 to n - 1 do
        if reach.(a)
        then (
          let ps = List.filter preds.(a) ~f:(fun b -> reach.(b)) in
          let d =
            match ps with
            | [] -> Int.Set.singleton a
            | q :: qs ->
              Set.add (List.fold qs ~init:dom.(q) ~f:(fun acc b -> Set.inter acc dom.(b))) a
          in
          if not (Set.equal d dom.(a))
          then (
            dom.(a) <- d;
            changed := true))
      done
    done;
    let latches = List.filter preds.(l) ~f:(fun u -> reach.(u) && Set.mem dom.(u) l) in
    let body = ref (Int.Set.singleton l) in
    let rec back a =
      if not (Set.mem !body a)
      then (
        body := Set.add !body a;
        List.iter preds.(a) ~f:(fun b -> if reach.(b) then back b))
    in
    List.iter latches ~f:back;
    Some !body)
;;

let max_paths = 4096

(* Every path that leaves [start], until it comes back or ends. *)
let paths p start =
  let n = Array.length p.instrs in
  let inside =
    match natural_loop p start with
    | Some body -> fun a -> Set.mem body a
    | None -> fun _ -> true
  in
  let found = ref [] in
  let count = ref 0 in
  let rec walk a ~page ~x ~y ~time ~seen ~through =
    if !count >= max_paths
    then ()
    else if a = start && not (List.is_empty through)
    then (
      incr count;
      found := { ending = Back time; through = List.rev through } :: !found)
    else if a >= n || not (inside a)
    then found := { ending = Leaves; through = List.rev through } :: !found
    else if Set.mem seen a
    then found := { ending = Uncounted_loop a; through = List.rev (a :: through) } :: !found
    else (
      let seen = Set.add seen a in
      let through' = a :: through in
      let time' = Lin.add time (Lin.const (ticks p a)) in
      let next ~x ~y = walk (a + 1) ~page ~x ~y ~time:time' ~seen ~through:through' in
      let jump addr ~x ~y =
        walk (target ~page addr) ~page ~x ~y ~time:time' ~seen ~through:through'
      in
      (* A counted loop, unless it is the loop being measured. *)
      match if a = start then None else counted_loop p ~page a with
      | Some (close, counter, body) ->
        let c = if Poly.equal counter `X then x else y in
        (match c with
         | Read ->
           found := { ending = Data_dependent a; through = List.rev through' } :: !found
         | Known c ->
           let time = Lin.add time (Lin.scale body (Lin.add c (Lin.const 1))) in
           (* The counter wraps to 0xFFFF on the way out. *)
           let x, y =
             if Poly.equal counter `X
             then Known (Lin.const 0xFFFF), y
             else x, Known (Lin.const 0xFFFF)
           in
           let rec span k acc = if k > close then List.rev acc else span (k + 1) (k :: acc) in
           walk
             (close + 1)
             ~page
             ~x
             ~y
             ~time
             ~seen:(List.fold (span a []) ~init:seen ~f:Set.add)
             ~through:(List.rev_append (span a []) through))
      | None ->
        let i = p.instrs.(a) in
        (match i.op with
         | Wait _ -> found := { ending = Waits a; through = List.rev through' } :: !found
         | Nop | Push | Pull | In _ -> next ~x ~y
         | Alu { alu_op; dst; src } ->
           let const_of = function
             | Known v when Lin.is_const v -> Some (v.c land word_mask)
             | _ -> None
           in
           let va = match dst with X -> const_of x | Y -> const_of y in
           let vb = match src with X -> const_of x | Y -> const_of y in
           let res =
             match alu_op, va, vb with
             | Xor, Some a, Some b -> Known (Lin.const ((a lxor b) land word_mask))
             | And, Some a, Some b -> Known (Lin.const ((a land b) land word_mask))
             | Or, Some a, Some b -> Known (Lin.const ((a lor b) land word_mask))
             | Not, _, Some b -> Known (Lin.const (lnot b land word_mask))
             | _ -> Read
           in
           (match dst with
            | X -> next ~x:res ~y
            | Y -> next ~x ~y:res)
         | Out { dst = X; _ } -> next ~x:Read ~y
         | Out { dst = Y; _ } -> next ~x ~y:Read
         | Out _ -> next ~x ~y
         | Set { dst = X; value } -> next ~x:(Known (Lin.const value)) ~y
         | Set { dst = Y; value } -> next ~x ~y:(Known (Lin.const value))
         | Set { dst = Page; value } ->
           walk
             (a + 1)
             ~page:(value % num_pages)
             ~x
             ~y
             ~time:time'
             ~seen
             ~through:through'
         | Set { dst = Pins; _ } -> next ~x ~y
         | Mov { dst; src } ->
           let v =
             match src with
             | X -> x
             | Y -> y
             | Null -> Known Lin.zero
             | Pins | Isr | Osr | Crc -> Read
           in
           (match dst with
            | X -> next ~x:v ~y
            | Y -> next ~x ~y:v
            | _ -> next ~x ~y)
         | Jmp { cond; addr } ->
           let const_of = function
             | Known v when Lin.is_const v -> Some (v.c land word_mask)
             | _ -> None
           in
           let branch holds ~taken:(tx, ty) ~fall:(fx, fy) =
             match holds with
             | Some true -> jump addr ~x:tx ~y:ty
             | Some false -> next ~x:fx ~y:fy
             | None ->
               jump addr ~x:tx ~y:ty;
               next ~x:fx ~y:fy
           in
           (match cond with
            | Always -> jump addr ~x ~y
            | X_zero -> branch (Option.map (const_of x) ~f:(( = ) 0)) ~taken:(x, y) ~fall:(x, y)
            | Y_zero -> branch (Option.map (const_of y) ~f:(( = ) 0)) ~taken:(x, y) ~fall:(x, y)
            | X_dec ->
              let x' = Option.value_map (const_of x) ~default:(dec x) ~f:(fun c ->
                Known (Lin.const ((c - 1) land word_mask)))
              in
              (* Falling through means X was 0, so it is now 0xFFFF. *)
              branch
                (Option.map (const_of x) ~f:(( <> ) 0))
                ~taken:(x', y)
                ~fall:(Known (Lin.const 0xFFFF), y)
            | Y_dec ->
              let y' = Option.value_map (const_of y) ~default:(dec y) ~f:(fun c ->
                Known (Lin.const ((c - 1) land word_mask)))
              in
              branch
                (Option.map (const_of y) ~f:(( <> ) 0))
                ~taken:(x, y')
                ~fall:(x, Known (Lin.const 0xFFFF))
            | X_ne_y ->
              let holds =
                match const_of x, const_of y with
                | Some a, Some b -> Some (a <> b)
                | _ -> None
              in
              branch holds ~taken:(x, y) ~fall:(x, y)
            | Osr_not_empty | Isr_not_full -> branch None ~taken:(x, y) ~fall:(x, y))))
  in
  walk
    start
    ~page:p.page.(start)
    ~x:(Known { Lin.zero with x = 1 })
    ~y:(Known { Lin.zero with y = 1 })
    ~time:Lin.zero
    ~seen:Int.Set.empty
    ~through:[];
  List.rev !found
;;

(* What one turn of the loop at a label takes. *)
type verdict =
  | Counted of string * int (* a counted loop: its counter, and ticks a turn *)
  | Fixed of Lin.t (* every path back takes this *)
  | Varies of Lin.t list (* paths back take these, all known *)
  | Not_fixed of string (* some path back waits, or counts a value read from outside *)
  | Not_a_loop (* no path comes back *)
[@@deriving sexp_of]

let verdict paths =
  let back = List.filter_map paths ~f:(fun p -> match p.ending with Back t -> Some t | _ -> None) in
  let waits = List.exists paths ~f:(fun p -> match p.ending with Waits _ -> true | _ -> false) in
  let data =
    List.exists paths ~f:(fun p -> match p.ending with Data_dependent _ -> true | _ -> false)
  in
  let uncounted =
    List.exists paths ~f:(fun p -> match p.ending with Uncounted_loop _ -> true | _ -> false)
  in
  if List.is_empty back && not (waits || data || uncounted)
  then Not_a_loop
  else if List.is_empty back
  then Not_a_loop
  else if waits
  then Not_fixed "waits for a pin"
  else if data
  then Not_fixed "counts a value read from outside"
  else if uncounted
  then Not_fixed "contains a loop it cannot count"
  else (
    match List.dedup_and_sort back ~compare:Lin.compare with
    | [ t ] -> Fixed t
    | ts -> Varies ts)
;;

let describe = function
  | Counted (counter, body) ->
    sprintf "counted loop: %d tick%s a turn, %s + 1 turns" body (if body = 1 then "" else "s") counter
  | Fixed t -> sprintf "%s ticks" (Lin.to_string t)
  | Varies ts -> "varies: " ^ String.concat ~sep:", " (List.map ts ~f:Lin.to_string) ^ " ticks"
  | Not_fixed why -> "not fixed: " ^ why
  | Not_a_loop -> "not a loop"
;;

(* Every label that starts a loop, with what one turn takes. *)
let report ?origin source =
  let p = program_of_source ?origin source in
  List.sort p.labels ~compare:(fun (_, a) (_, b) -> Int.compare a b)
  |> List.filter_map ~f:(fun (label, addr) ->
    if addr >= Array.length p.instrs
    then None
    else (
      match counted_loop p ~page:p.page.(addr) addr with
      | Some (_, counter, body) ->
        Some (label, addr, Counted ((if Poly.equal counter `X then "x" else "y"), body))
      | None ->
        (match verdict (paths p addr) with
         | Not_a_loop -> None
         | v -> Some (label, addr, v))))
;;

(* The [@period] declarations that do not hold, each with a message. *)
let check ?origin source =
  let p = program_of_source ?origin source in
  List.filter_map p.declared ~f:(fun (label, addr, want, line) ->
    let all = paths p addr in
    let fail why = Some (sprintf "line %d: %s: @period %s, but %s" line label (Lin.to_string want) why) in
    match verdict all with
    | Fixed t when Lin.equal t want -> None
    | Fixed t -> fail (sprintf "every turn takes %s ticks" (Lin.to_string t))
    | Varies _ ->
      let wrong =
        List.filter_map all ~f:(fun path ->
          match path.ending with
          | Back t when not (Lin.equal t want) ->
            Some
              (sprintf
                 "%s ticks through lines %s"
                 (Lin.to_string t)
                 (List.map path.through ~f:(fun a -> p.line.(a))
                  |> List.remove_consecutive_duplicates ~equal:Int.equal
                  |> List.map ~f:Int.to_string
                  |> String.concat ~sep:" "))
          | _ -> None)
      in
      fail ("some turns differ: " ^ String.concat ~sep:"; " wrong)
    | Not_fixed why -> fail ("its time is not fixed: it " ^ why)
    | Counted _ | Not_a_loop -> fail "no path comes back to it")
;;

(* Checks against the reference model, on random programs that never
   stall: straight runs of instructions with random delays, counted loops,
   and branches on X, Y and constants, closed by a jump to the top. The
   model runs each for many turns; every turn's length, from one execution
   of the top to the next, must be one the analysis gives for that turn,
   evaluated with X and Y as they are at the top, and the only one when the
   analysis says the loop is fixed. *)
let%test_module "against the reference model" =
  (module struct
    let random_program rng =
      let r k = Random.State.int rng k in
      let d () = if r 3 = 0 then sprintf " [%d]" (r 16) else "" in
      let lines = Queue.create () in
      let add fmt = ksprintf (Queue.enqueue lines) fmt in
      add "top: set y, %d%s" (r 32) (d ());
      let blocks = 2 + r 5 in
      for b = 0 to blocks - 1 do
        match r 6 with
        | 0 -> add "set x, %d%s" (r 8) (d ())
        | 1 ->
          add "set x, %d" (r 6);
          add "l%d: nop%s" b (d ());
          add "jmp x-- l%d%s" b (d ())
        | 2 ->
          add "mov x, y%s" (d ());
          add "m%d: jmp x-- m%d%s" b b (d ())
        | 3 ->
          let c = List.nth_exn [ "!x"; "!y"; "x!=y"; "x--"; "y--" ] (r 5) in
          add "jmp %s s%d%s" c b (d ());
          add "nop%s" (d ());
          add "set pins, 1%s" (d ());
          add "s%d: nop%s" b (d ())
        | 4 -> add "mov y, x%s" (d ())
        | _ -> add "set pins, %d%s" (r 2) (d ())
      done;
      add "jmp top%s" (d ());
      String.concat ~sep:"\n" (Queue.to_list lines)
    ;;

    let run source =
      let p = program_of_source source in
      let all = paths p 0 in
      let v = verdict all in
      let model =
        Isa.create
          ~program:p.instrs
          ~pin_modes:(Array.create ~len:num_pins Pin_mode.Push_pull)
          ~threads:[ Thread_config.default ]
      in
      let th = Isa.thread model 0 in
      let starts = Queue.create () in
      for cycle = 0 to 20_000 do
        if th.pc = 0 && th.delay_left = 0 then Queue.enqueue starts (cycle, th.x, th.y);
        Isa.step model ~inputs:0xFF
      done;
      let starts = Queue.to_list starts in
      let turns = List.zip_exn (List.drop_last_exn starts) (List.tl_exn starts) in
      List.iter turns
        ~f:(fun ((c0, x, y), (c1, _, _)) ->
          let took = c1 - c0 in
          let possible =
            List.filter_map all ~f:(fun path ->
              match path.ending with
              | Back t -> Some (Lin.eval t ~x ~y)
              | _ -> None)
          in
          if not (List.mem possible took ~equal:Int.equal)
          then
            raise_s
              [%message "a turn took a time the analysis does not give" source (took : int) (possible : int list)];
          match v with
          | Fixed t when Lin.eval t ~x ~y <> took ->
            raise_s [%message "a fixed loop took another time" source (took : int)]
          | _ -> ());
      List.length turns, v
    ;;

    let%expect_test "random programs" =
      let rng = Random.State.make [| 2026 |] in
      let turns = ref 0 and fixed = ref 0 and varies = ref 0 in
      for _ = 1 to 300 do
        let t, v = run (random_program rng) in
        turns := !turns + t;
        match v with
        | Fixed _ -> incr fixed
        | Varies _ -> incr varies
        | _ -> ()
      done;
      printf "300 programs, %d turns compared; %d loops fixed, %d varying\n" !turns !fixed !varies;
      [%expect {| 300 programs, 190550 turns compared; 239 loops fixed, 61 varying |}]
    ;;

    let%expect_test "UART transmitter: start bit and data bits" =
      let source =
        {|        set pins, 1
        pull
        mov y, osr
next:   pull
        set pins, 0 [1]
        mov x, y
start:  jmp x-- start
bit:    out pins, 1         ; @period y + 4
        mov x, y
hold:   jmp x-- hold
        jmp !osre bit
        set pins, 1
        mov x, y
stop:   jmp x-- stop
        jmp next|}
      in
      List.iter (report source) ~f:(fun (l, _, v) -> printf "%s: %s\n" l (describe v));
      print_s [%sexp (check source : string list)];
      [%expect
        {|
        next: not fixed: contains a loop it cannot count
        start: counted loop: 1 tick a turn, x + 1 turns
        bit: y + 4 ticks
        hold: counted loop: 1 tick a turn, x + 1 turns
        stop: counted loop: 1 tick a turn, x + 1 turns
        ()
        |}]
    ;;

    let%expect_test "a declared period that does not hold" =
      let source =
        {|top:    set x, 3        ; @period 12
        jmp !y skip
        nop [2]
skip:   nop
loop:   jmp x-- loop
        jmp top|}
      in
      print_s [%sexp (check source : string list)];
      [%expect {| ("line 1: top: @period 12, but some turns differ: 8 ticks through lines 1 2 4 5 6; 11 ticks through lines 1 2 3 4 5 6") |}]
    ;;
  end)
;;
