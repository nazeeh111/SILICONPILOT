open Signalforge

let run () =
  let program, dir, c =
    match Sys.argv with
    | [|_; src; dst; frac; lanes; stage; depth|] ->
      let staged = match stage with
        | "1" -> true | "0" -> false | _ -> invalid_arg "stage must be 0 or 1" in
      src, dst, { frac = int_of_string frac; lanes = int_of_string lanes;
                  staged; depth = int_of_string depth }
    | _ -> invalid_arg "usage: signalforge PROGRAM.json NEW_DIR FRAC LANES STAGE DEPTH"
  in
  let source = Yojson.Basic.from_file program in
  let p = parse source in
  let summary = report p c in
  Unix.mkdir dir 0o755;
  let path = Filename.concat dir in
  Yojson.Basic.to_file (path "program.json") source;
  Yojson.Basic.to_file (path "report.json") summary;
  print_endline (Yojson.Basic.pretty_to_string summary);
  if failures p c <> [] then exit 2;
  Hardcaml.Rtl.output ~output_mode:(To_file (path "design.v")) Verilog (circuit p c)

let () =
  try run () with exn ->
    prerr_endline ("signalforge: " ^ Printexc.to_string exn);
    exit 1
