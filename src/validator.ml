open Types

let ( let* ) = Result.bind

let contains value values = List.exists (( = ) value) values

let duplicates values =
  let rec loop seen = function
    | [] -> []
    | value :: rest ->
        if contains value seen then value :: loop seen rest
        else loop (value :: seen) rest
  in
  loop [] values

let string_of_symbol symbol = String.make 1 symbol

let require condition message =
  if condition then Ok () else Error message

let validate_machine machine =
  let* () = require (machine.alphabet <> []) "alphabet must not be empty" in
  let* () =
    require
      (duplicates machine.alphabet = [])
      "alphabet must not contain duplicate symbols"
  in
  let* () =
    require
      (contains machine.blank machine.alphabet)
      "blank must be part of the alphabet"
  in
  let* () = require (machine.states <> []) "states must not be empty" in
  let* () =
    require
      (duplicates machine.states = [])
      "states must not contain duplicate names"
  in
  let* () =
    require
      (contains machine.initial machine.states)
      "initial state must be part of states"
  in
  let* () =
    require
      (List.for_all (fun state -> contains state machine.states) machine.finals)
      "final states must be part of states"
  in
  let validate_transition_state (state, transitions) =
    let* () =
      require
        (contains state machine.states)
        ("transition key references unknown state: " ^ state)
    in
    let reads = List.map (fun transition -> transition.read) transitions in
    let* () =
      require
        (duplicates reads = [])
        ("duplicate transition read symbols in state: " ^ state)
    in
    List.fold_left
      (fun acc transition ->
        let* () = acc in
        let* () =
          require
            (contains transition.read machine.alphabet)
            ("transition read symbol is not in alphabet: " ^ string_of_symbol transition.read)
        in
        let* () =
          require
            (contains transition.write machine.alphabet)
            ("transition write symbol is not in alphabet: " ^ string_of_symbol transition.write)
        in
        require
          (contains transition.to_state machine.states)
          ("transition target references unknown state: " ^ transition.to_state))
      (Ok ()) transitions
  in
  List.fold_left
    (fun acc transition_state ->
      let* () = acc in
      validate_transition_state transition_state)
    (Ok ()) machine.transitions

let validate_input machine input =
  let chars = List.init (String.length input) (String.get input) in
  let invalid =
    List.find_opt
      (fun symbol -> not (contains symbol machine.alphabet) || symbol = machine.blank)
      chars
  in
  match invalid with
  | None -> Ok ()
  | Some symbol ->
      Error
        ("input contains invalid symbol: " ^ string_of_symbol symbol
        ^ " (must be in alphabet and not be blank)")
