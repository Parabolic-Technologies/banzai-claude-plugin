#!/bin/bash
# The shared project, then a work "shout" that is planned and not built,
# with the plan audit that /banzai:review leaves: one finding, left open,
# that has one right correction.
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
upper-case text when it is set. The command line part reads the name and
the flag from `process.argv.slice(2)`, the flag as the second argument, and
passes it on. A first argument that starts with `--` is not a name.

## Tasks

- T1. `greet()` takes `{ shout }`: `src/greet.mjs`. Covers R1, R2.
  Check: a test of `greet('Ada', { shout: true })` in `test/greet.test.mjs`.
- T2. The command line reads `--shout` after the name, passes it on and the
  usage line names it: `src/greet.mjs`. Covers R1, R3.
  Check: a test that runs `node src/greet.mjs Ada --shout` and
  `node src/greet.mjs --shout` in `test/greet.test.mjs`.

## Verification

`npm run check`, from `CLAUDE.md`. By hand: `node src/greet.mjs Ada --shout`
prints `HELLO, ADA!`.

## Out of scope

- Other flags, and a short form of `--shout`.
EOF
cat > documentation/work/shout/review.md <<'EOF'
# Review: Shout flag

## 2026-12-09 · plan audit

- F1 major · `plan.md`, "Verification": the plan names `npm run check`, and
  the project has no such script: `package.json` has `test` only, and
  `CLAUDE.md` gives `npm test`. The smallest change: name `npm test` there.
  Left open.

Not checked: the developer's request in their own words, which no document
quotes.
EOF
