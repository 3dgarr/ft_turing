open Types

let of_input blank input =
  if String.length input = 0 then { left = []; head = blank; right = []; blank }
  else
    let chars = List.init (String.length input) (String.get input) in
    match chars with
    | [] -> { left = []; head = blank; right = []; blank }
    | head :: right -> { left = []; head; right; blank }

let write symbol tape = { tape with head = symbol }

let move_left tape =
  match tape.left with
  | [] -> { tape with head = tape.blank; right = tape.head :: tape.right }
  | head :: left -> { tape with left; head; right = tape.head :: tape.right }

let move_right tape =
  match tape.right with
  | [] -> { tape with left = tape.head :: tape.left; head = tape.blank }
  | head :: right -> { tape with left = tape.head :: tape.left; head; right }

let move action tape =
  match action with
  | Left -> move_left tape
  | Right -> move_right tape
