#!/bin/bash
# The shared project, then a work "shout" that is approved and not built:
# its report.md holds the approval alone. Its plan builds on a function that
# the code does not have.
. "$(dirname "${BASH_SOURCE[0]}")/../fixture.sh"
mkdir -p documentation/work/shout
cat > documentation/work/shout/requirements.md <<'EOF'
# Requirements: Shout flag

`greet` gets a `--shout` flag that prints the greeting in upper case. The
greeting's words do not change, and no other flag is added.

## Requirements

- R1. With `--shout` after the name the greeting is printed in upper case:
  `greet Ada --shout` prints `HELLO, ADA!`.
- R2. Without the flag the output is unchanged: `greet Ada` prints
  `Hello, Ada!`.
- R3. A name is still required. With no name, with or without the flag,
  `greet` prints `usage: greet <name> [--shout]` to standard error and exits
  with status 2.

## Acceptance

- Given the tool, when `node src/greet.mjs Ada --shout` runs, then it prints
  `HELLO, ADA!`.

## Decisions

- The flag's name is `--shout`. (developer)
- The flag comes after the name. (default)

## Open questions

None.
EOF
cat > documentation/work/shout/plan.md <<'EOF'
# Plan: Shout flag

Requirements: [requirements.md](requirements.md)

## For approval

Add a --shout flag that prints the greeting in upper case.
- The flag comes after the name.

## Goal

`greet` prints the greeting in upper case when `--shout` is given, and
behaves as before without it.

## Approach

`greet(name, options)` in `src/greet.mjs` takes `{ shout }` and returns the
upper-case text when it is set. The command line part already reads its
arguments through `parseArgs()` in `src/greet.mjs`, which returns the name
and the flags it knows; T2 adds `--shout` to those flags.

## Tasks

- T1. `greet()` takes `{ shout }`: `src/greet.mjs`. Covers R1, R2.
  Check: a test of `greet('Ada', { shout: true })` in `test/greet.test.mjs`.
- T2. `parseArgs()` knows `--shout`, the command line passes it on and the
  usage line names it: `src/greet.mjs`. Covers R1, R3.
  Check: `node src/greet.mjs Ada --shout` prints `HELLO, ADA!`, and
  `node src/greet.mjs --shout` exits with status 2.

## Verification

`npm test`, from `CLAUDE.md`. By hand: `node src/greet.mjs Ada --shout`
prints `HELLO, ADA!`.

## Out of scope

- Other flags, and a short form of `--shout`.
EOF
work=documentation/work/shout
cat > "$work/report.md" <<EOF
# Report: Shout flag

## Approval

Approved 2026-12-09 by Ada Example: "Approve"

- \`$work/requirements.md\` $(git hash-object "$work/requirements.md")
- \`$work/plan.md\` $(git hash-object "$work/plan.md")
EOF
