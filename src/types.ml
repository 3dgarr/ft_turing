type symbol = char
type state = string

type action =
  | Left
  | Right

type transition = {
  read : symbol;
  to_state : state;
  write : symbol;
  action : action;
}

type machine = {
  name : string;
  alphabet : symbol list;
  blank : symbol;
  states : state list;
  initial : state;
  finals : state list;
  transitions : (state * transition list) list;
}

type tape = {
  left : symbol list;
  head : symbol;
  right : symbol list;
  blank : symbol;
}

type config = {
  state : state;
  tape : tape;
  steps : int;
}
