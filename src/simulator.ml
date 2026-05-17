open Types

let is_final machine state = List.exists (( = ) state) machine.finals

let find_transition machine state symbol =
  Option.bind
    (List.assoc_opt state machine.transitions)
    (fun transitions ->
      List.find_opt (fun transition -> transition.read = symbol) transitions)

let apply_transition transition tape =
  tape
  |> Tape.write transition.write
  |> Tape.move transition.action

let step machine config =
  match find_transition machine config.state config.tape.head with
  | None -> Error config
  | Some transition ->
      Printer.print_step config transition;
      let tape = apply_transition transition config.tape in
      Ok { state = transition.to_state; tape; steps = config.steps + 1 }

let rec run machine config =
  if is_final machine config.state then Printer.print_halted config
  else
    match step machine config with
    | Ok next -> run machine next
    | Error blocked -> Printer.print_blocked blocked

let run_input (machine : machine) input =
  let tape = Tape.of_input machine.blank input in
  run machine { state = machine.initial; tape; steps = 0 }
