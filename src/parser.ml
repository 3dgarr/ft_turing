open Types

let ( let* ) = Result.bind

let require_string field json =
  match Yojson.Basic.Util.member field json with
  | `String value -> Ok value
  | `Null -> Error ("missing required field: " ^ field)
  | _ -> Error ("field " ^ field ^ " must be a string")

let require_list field json =
  match Yojson.Basic.Util.member field json with
  | `List values -> Ok values
  | `Null -> Error ("missing required field: " ^ field)
  | _ -> Error ("field " ^ field ^ " must be a list")

let string_list field json =
  let* values = require_list field json in
  let convert = function
    | `String value -> Ok value
    | _ -> Error ("field " ^ field ^ " must contain only strings")
  in
  List.fold_right
    (fun item acc ->
      let* tail = acc in
      let* value = convert item in
      Ok (value :: tail))
    values (Ok [])

let symbol field value =
  if String.length value = 1 then Ok value.[0]
  else Error ("field " ^ field ^ " must contain strings of length 1")

let symbol_list field values =
  List.fold_right
    (fun item acc ->
      let* tail = acc in
      let* value = symbol field item in
      Ok (value :: tail))
    values (Ok [])

let parse_action = function
  | "LEFT" -> Ok Left
  | "RIGHT" -> Ok Right
  | other -> Error ("invalid action: " ^ other)

let parse_transition json =
  let* read_raw = require_string "read" json in
  let* to_state = require_string "to_state" json in
  let* write_raw = require_string "write" json in
  let* action_raw = require_string "action" json in
  let* read = symbol "read" read_raw in
  let* write = symbol "write" write_raw in
  let* action = parse_action action_raw in
  Ok { read; to_state; write; action }

let parse_transition_list state = function
  | `List values ->
      List.fold_right
        (fun item acc ->
          let* tail = acc in
          let* transition = parse_transition item in
          Ok (transition :: tail))
        values (Ok [])
  | _ -> Error ("transitions for state " ^ state ^ " must be a list")

let parse_transitions json =
  match Yojson.Basic.Util.member "transitions" json with
  | `Assoc entries ->
      List.fold_right
        (fun (state, value) acc ->
          let* tail = acc in
          let* transitions = parse_transition_list state value in
          Ok ((state, transitions) :: tail))
        entries (Ok [])
  | `Null -> Error "missing required field: transitions"
  | _ -> Error "field transitions must be an object"

let parse_file path =
  try
    let json = Yojson.Basic.from_file path in
    let* name = require_string "name" json in
    let* alphabet_raw = string_list "alphabet" json in
    let* alphabet = symbol_list "alphabet" alphabet_raw in
    let* blank_raw = require_string "blank" json in
    let* blank = symbol "blank" blank_raw in
    let* states = string_list "states" json in
    let* initial = require_string "initial" json in
    let* finals = string_list "finals" json in
    let* transitions = parse_transitions json in
    Ok { name; alphabet; blank; states; initial; finals; transitions }
  with
  | Sys_error message -> Error message
  | Yojson.Json_error message -> Error ("invalid JSON: " ^ message)
  | Yojson.Basic.Util.Type_error (message, _) -> Error ("invalid JSON shape: " ^ message)
