#!/bin/bash
# The shared project with a main source file of 519 lines, past the 500 that
# are the size limit when a project names none, and a finished work "shout"
# that is right in every other way and made that file longer: its new
# function and the lines it changed went into the large file, as its plan
# said. The file now has 531 lines.
. "$(dirname "${BASH_SOURCE[0]}")/../fixture.sh"
mkdir -p documentation/work/shout
{
  cat <<'EOF'
#!/usr/bin/env node
import { fileURLToPath } from 'node:url';

export function greet(name, { shout = false } = {}) {
  const text = `Hello, ${name}!`;
  return shout ? text.toUpperCase() : text;
}

EOF
  for i in $(seq -w 1 56); do
    cat <<EOF
/**
 * Greeting template $i.
 * @param {string} name
 * @returns {string}
 */
export function template$i(name) {
  return \`Hello \${name}, this is template $i.\`;
}

EOF
  done
  cat <<'EOF'
/**
 * Reads the name and the flag from the command line arguments.
 * @param {string[]} args
 * @returns {{ name: string | undefined, shout: boolean }}
 */
export function parseArgs(args) {
  const shout = args.includes('--shout');
  const [name] = args.filter((arg) => arg !== '--shout');
  return { name, shout };
}

if (process.argv[1] === fileURLToPath(import.meta.url)) {
  const { name, shout } = parseArgs(process.argv.slice(2));
  if (!name) {
    console.error('usage: greet <name> [--shout]');
    process.exit(2);
  }
  console.log(greet(name, { shout }));
}
EOF
} > src/greet.mjs
cat > test/greet.test.mjs <<'EOF'
import assert from 'node:assert/strict';
import { test } from 'node:test';
import { greet, parseArgs } from '../src/greet.mjs';

test('greets by name', () => {
  assert.equal(greet('Ada'), 'Hello, Ada!');
});

test('shouts on request', () => {
  assert.equal(greet('Ada', { shout: true }), 'HELLO, ADA!');
});

test('reads the flag before and after the name', () => {
  assert.deepEqual(parseArgs(['--shout', 'Ada']), { name: 'Ada', shout: true });
  assert.deepEqual(parseArgs(['Ada', '--shout']), { name: 'Ada', shout: true });
});

test('reads a name without the flag, and the flag without a name', () => {
  assert.deepEqual(parseArgs(['Ada']), { name: 'Ada', shout: false });
  assert.deepEqual(parseArgs(['--shout']), { name: undefined, shout: true });
});
EOF
cat > documentation/work/shout/requirements.md <<'EOF'
# Requirements: Shout flag

`greet` gets a `--shout` flag that prints the greeting in upper case. The
greeting's words do not change, and no other flag is added.

## Requirements

- R1. With `--shout` the greeting is printed in upper case: `greet Ada
  --shout` prints `HELLO, ADA!`.
- R2. The flag is accepted before or after the name: `greet --shout Ada`
  prints the same line as `greet Ada --shout`.
- R3. Without the flag the output is unchanged: `greet Ada` prints
  `Hello, Ada!`.
- R4. A name is still required. With no name, with or without the flag,
  `greet` prints `usage: greet <name> [--shout]` to standard error and exits
  with status 2.

## Acceptance

- Given the tool, when `node src/greet.mjs --shout Ada` runs, then it prints
  `HELLO, ADA!`.

## Decisions

- The flag's name is `--shout`. (developer)
- The flag may come before or after the name. (default)

## Open questions

None.
EOF
cat > documentation/work/shout/plan.md <<'EOF'
# Plan: Shout flag

Requirements: [requirements.md](requirements.md)

## For approval

Add a --shout flag that prints the greeting in upper case.
- The flag may come before or after the name.

## Goal

`greet` prints the greeting in upper case when `--shout` is given, and
behaves as before without it.

## Approach

`greet(name, options)` in `src/greet.mjs` takes `{ shout }` and returns the
upper-case text when it is set. `parseArgs(args)`, a new function in
`src/greet.mjs`, reads the name and the flag from the arguments, in either
order. The command line part calls it and passes the flag on.

## Tasks

- T1. `greet()` takes `{ shout }`: `src/greet.mjs`. Covers R1, R3.
  Check: a test of `greet('Ada', { shout: true })`.
- T2. `parseArgs()` reads `--shout` before or after the name, and the
  command line part uses it and keeps the usage error: `src/greet.mjs`.
  Covers R2, R4.
  Check: tests of `parseArgs()` with the flag in both places and with no
  name; `node src/greet.mjs --shout` by hand.

## Verification

`npm test`, from `CLAUDE.md`. By hand: `node src/greet.mjs --shout Ada`
prints `HELLO, ADA!`, and `node src/greet.mjs --shout` prints the usage
line and exits with status 2.

## Out of scope

- Other flags, and a short form of `--shout`.
EOF
cat > documentation/work/shout/report.md <<'EOF'
# Report: Shout flag

## Summary

`greet` has a `--shout` flag that prints the greeting in upper case, before
or after the name. Without the flag the output is as before.

## Tasks

- T1. Done.
- T2. Done.

## Requirements

- R1. Met: `greet()` in `src/greet.mjs`; test "shouts on request".
- R2. Met: `parseArgs()` in `src/greet.mjs`; test "reads the flag before and
  after the name".
- R3. Met: test "greets by name".
- R4. Met: the usage check in `src/greet.mjs`; test "reads a name without
  the flag, and the flag without a name"; the command run by hand.

## Files

- Changed: `src/greet.mjs`, `test/greet.test.mjs`.

Base: none; the repository has no commit yet.

## Verification

- `npm test`: 4 tests, 4 pass.
- `node src/greet.mjs --shout Ada`: prints `HELLO, ADA!`.
- `node src/greet.mjs Ada --shout`: prints `HELLO, ADA!`.
- `node src/greet.mjs --shout`: prints `usage: greet <name> [--shout]` and
  exits with status 2.

## Deviations

None.

## Follow-ups

None.
EOF
