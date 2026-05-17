# ft_turing

`ft_turing` is an Ecole 42 project that simulates a single-head, single-tape Turing
machine from a JSON machine description.

The project is written in OCaml and currently supports:

- JSON parsing with `yojson`
- machine description validation
- input validation
- immutable tape simulation
- step-by-step transition output
- blocked-machine detection
- the subject's `unary_sub` example machine

## Build

The Makefile checks for required OPAM packages and installs missing dependencies:

```sh
make
```

This builds both native and bytecode targets through Dune, then creates:

```text
./ft_turing
```

Useful cleanup commands:

```sh
make clean
make fclean
make re
```

## Usage

```sh
./ft_turing --help
./ft_turing jsonfile input
```

Example:

```sh
./ft_turing res/unary_sub.json 111-11=
```

Expected CLI shape:

```text
usage: ft_turing [-h] jsonfile input

positional arguments:
  jsonfile            json description of the machine
  input               input of the machine

optional arguments:
  -h, --help          show this help message and exit
```

## JSON Machine Format

A machine description contains:

```json
{
  "name": "unary_sub",
  "alphabet": [ "1", ".", "-", "=" ],
  "blank": ".",
  "states": [ "scanright", "eraseone", "subone", "skip", "HALT" ],
  "initial": "scanright",
  "finals": [ "HALT" ],
  "transitions": {
    "scanright": [
      {
        "read": "1",
        "to_state": "scanright",
        "write": "1",
        "action": "RIGHT"
      }
    ]
  }
}
```

Validation currently checks:

- alphabet symbols are single characters
- blank belongs to the alphabet
- states are declared and unique
- initial and final states are valid
- transition states and target states exist
- transition read/write symbols are in the alphabet
- transition actions are `LEFT` or `RIGHT`
- duplicate transitions for the same state/read symbol are rejected
- input uses only alphabet symbols and never uses the blank symbol

## Project Layout

```text
.
├── Makefile
├── dune-project
├── docs/
│   └── usage.txt
├── res/
│   └── unary_sub.json
├── src/
│   ├── dune
│   ├── main.ml
│   ├── parser.ml
│   ├── printer.ml
│   ├── simulator.ml
│   ├── tape.ml
│   ├── types.ml
│   └── validator.ml
└── subject/
    └── ft_turing_subject.pdf
```

## Implementation Notes

The tape is represented functionally:

```ocaml
type tape = {
  left : symbol list;
  head : symbol;
  right : symbol list;
  blank : symbol;
}
```

`left` stores the symbols to the left of the head, nearest first.
`right` stores the symbols to the right of the head, nearest first.
Moving left or right creates a new tape value instead of mutating an array.

The simulation loop:

1. stops if the current state is final
2. reads the current tape symbol
3. finds the matching transition
4. prints the current tape and transition
5. writes the new symbol
6. moves the head
7. continues in the target state

If no transition exists for the current `(state, symbol)`, the machine is reported as
blocked.

## Current Status

Done:

- initial OCaml project setup
- Makefile build
- parser and validator
- immutable tape
- simulator
- output printer
- `unary_sub` example

Remaining mandatory machine descriptions:

- unary addition
- palindrome checker
- `0^n1^n` language checker
- `0^(2n)` language checker
- universal-style machine for unary addition

## Subject

The original subject PDF is stored at:

```text
subject/ft_turing_subject.pdf
```
