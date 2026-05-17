open Types

let string_of_symbol symbol = String.make 1 symbol

let string_of_action = function
  | Left -> "LEFT"
  | Right -> "RIGHT"

let join_strings values = String.concat ", " values

let print_rule state transition =
  Printf.printf
    "(%s, %s) -> (%s, %s, %s)\n"
    state
    (string_of_symbol transition.read)
    transition.to_state
    (string_of_symbol transition.write)
    (string_of_action transition.action)

let line = String.make 80 '*'

let print_header machine =
  print_endline line;
  Printf.printf "*%*s%*s*\n" 39 "" 39 "";
  let name = machine.name in
  let padding = max 0 (78 - String.length name) in
  let left = padding / 2 in
  let right = padding - left in
  Printf.printf "*%s%s%s*\n" (String.make left ' ') name (String.make right ' ');
  Printf.printf "*%*s%*s*\n" 39 "" 39 "";
  print_endline line;
  Printf.printf
    "Alphabet: [ %s ]\n"
    (machine.alphabet |> List.map string_of_symbol |> join_strings);
  Printf.printf "States  : [ %s ]\n" (join_strings machine.states);
  Printf.printf "Initial : %s\n" machine.initial;
  Printf.printf "Finals  : [ %s ]\n" (join_strings machine.finals);
  List.iter
    (fun (state, transitions) ->
      List.iter (fun transition -> print_rule state transition) transitions)
    machine.transitions;
  print_endline line

let render_tape tape =
  let left = List.rev tape.left |> List.map string_of_symbol |> String.concat "" in
  let right =
    let visible_right = tape.right @ List.init 15 (fun _ -> tape.blank) in
    visible_right |> List.map string_of_symbol |> String.concat ""
  in
  "[" ^ left ^ "<" ^ string_of_symbol tape.head ^ ">" ^ right ^ "]"

let print_step config transition =
  Printf.printf "%s " (render_tape config.tape);
  print_rule config.state transition

let print_halted config =
  Printf.printf "Machine halted in final state %s after %d step(s).\n" config.state config.steps

let print_blocked config =
  Printf.printf
    "Machine blocked in state %s on symbol %s after %d step(s).\n"
    config.state
    (string_of_symbol config.tape.head)
    config.steps
