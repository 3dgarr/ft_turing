let print_usage () =
  let current_dir = Sys.getcwd () in
  let usage_file = Filename.concat current_dir "./docs/usage.txt" in
  let ic = open_in usage_file in
  let usage_content = really_input_string ic (in_channel_length ic) in
  close_in ic;
  print_endline usage_content

let run jsonfile input =
  match Parser.parse_file jsonfile with
  | Error message ->
      prerr_endline ("error: " ^ message);
      exit 1
  | Ok machine -> (
      match Validator.validate_machine machine with
      | Error message ->
          prerr_endline ("error: invalid machine description: " ^ message);
          exit 1
      | Ok () -> (
          match Validator.validate_input machine input with
          | Error message ->
              prerr_endline ("error: invalid input: " ^ message);
              exit 1
          | Ok () ->
              Printer.print_header machine;
              Simulator.run_input machine input))

let () =
  match Array.to_list Sys.argv with
  | [ _; "-h" ] | [ _; "--help" ] -> print_usage ()
  | [ _; jsonfile; input ] -> run jsonfile input
  | _ ->
      print_usage ();
      exit 1
