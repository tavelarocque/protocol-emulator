(* The tour (docs/tour.html): one page a reader opens first, with what the
   chip is, why to believe the claims and where each proof is.

     tour_page.exe page.html plex.css architecture.svg glitch.svg test.py > tour.html

   The page is tour/page.html with the type (demo/vendor/plex.css, as the
   demo and the playground carry it) and the block diagram
   (docs/img/architecture.svg) and the wrong-bit figure (docs/img/glitch.svg),
   the two figures the README shows, put in, so it
   is one file that fetches nothing but the layout viewer it embeds. A
   link to a chip-level test is written [{{test:NAME}}] in the page and
   becomes the line of test/test.py that defines it, so it cannot drift.

   The page's words follow the README's rules, and the build fails on a
   word that breaks one: no em dash, nothing that says the chip has been
   made, and no names of the tools used to write the repository. One
   sentence is let through, once and word for word: [census_authors], which
   says who wrote the blind programs. *)

open! Core

let forbidden =
  [ "\xe2\x80\x94", "an em dash"
  ; "Claude", "Claude"
  ; "Anthropic", "Anthropic"
  ; "Codex", "Codex"
  ; "Gemini", "Gemini"
  ; "GPT", "GPT"
  ; "taped out", "\"taped out\""
  ; "fabricated", "\"fabricated\""
  ; "silicon-proven", "\"silicon-proven\""
  ; "runs at", "\"runs at\""
  ; "endorse", "\"endorse\""
  ]
;;

(* "AI" as a word: letters on neither side. *)
let has_word_ai text =
  let n = String.length text in
  let is_letter i = i >= 0 && i < n && Char.is_alpha text.[i] in
  List.exists (String.substr_index_all text ~may_overlap:false ~pattern:"AI") ~f:(fun i ->
    (not (is_letter (i - 1))) && not (is_letter (i + 2)))
;;

let census_authors =
  "The programs were written by AI agents given only a task sheet, the instruction manual \
   and a simulator."
;;

let check ~what text =
  let text = String.substr_replace_first text ~pattern:census_authors ~with_:"" in
  List.iter forbidden ~f:(fun (pattern, name) ->
    if String.is_substring text ~substring:pattern
    then failwithf "%s contains %s, which the tour must not" what name ());
  if has_word_ai text then failwithf "%s contains the word AI, which the tour must not" what ()
;;

let fill page (marker, text) =
  if List.length (String.substr_index_all page ~may_overlap:false ~pattern:marker) <> 1
  then failwithf "tour/page.html must have the marker %s exactly once" marker ();
  String.substr_replace_first page ~pattern:marker ~with_:text
;;

(* The SVG inline, scaled to its box; its title element names it for
   screen readers. *)
let figure ~id svg =
  let svg = String.strip svg in
  if not (String.is_prefix svg ~prefix:"<svg ") then failwith "the figure is not an SVG";
  if not (String.is_substring svg ~substring:"<title>")
  then failwith "the figure has no <title> to name it";
  let svg =
    String.substr_replace_first
      svg
      ~pattern:"<svg "
      ~with_:(sprintf "<svg role=\"img\" aria-labelledby=\"%s\" " id)
  in
  String.substr_replace_first svg ~pattern:"<title>" ~with_:(sprintf "<title id=\"%s\">" id)
;;

(* Each [{{test:NAME}}] becomes the line in test/test.py of [async def NAME(]. *)
let test_lines page ~test_py =
  let lines = String.split_lines test_py in
  let line name =
    match
      List.findi lines ~f:(fun _ l -> String.is_prefix l ~prefix:(sprintf "async def %s(" name))
    with
    | Some (i, _) -> Int.to_string (i + 1)
    | None -> failwithf "test/test.py has no %s" name ()
  in
  let rec go page =
    match String.substr_index page ~pattern:"{{test:" with
    | None -> page
    | Some i ->
      (match String.substr_index ~pos:i page ~pattern:"}}" with
       | None -> failwith "tour/page.html: {{test: without }}"
       | Some j ->
         let name = String.sub page ~pos:(i + 7) ~len:(j - i - 7) in
         go (String.prefix page i ^ line name ^ String.drop_prefix page (j + 2)))
  in
  go page
;;

let () =
  match Sys.get_argv () with
  | [| _; template; fonts; svg; glitch; test_py |] ->
    let template = In_channel.read_all template in
    let svg = In_channel.read_all svg in
    let glitch = In_channel.read_all glitch in
    if not (String.is_substring template ~substring:census_authors)
    then failwith "tour/page.html does not say who wrote the blind programs";
    check ~what:"tour/page.html" template;
    check ~what:"docs/img/architecture.svg" svg;
    check ~what:"docs/img/glitch.svg" glitch;
    print_string
      (List.fold
         [ "/*FONTS*/", In_channel.read_all fonts
         ; "<!--FIGURE-->", figure ~id:"archtitle" svg
         ; "<!--GLITCH-->", figure ~id:"glitchtitle" glitch
         ]
         ~init:(test_lines template ~test_py:(In_channel.read_all test_py))
         ~f:fill)
  | _ ->
    prerr_endline "usage: tour_page.exe page.html plex.css architecture.svg glitch.svg test.py";
    exit 2
;;
