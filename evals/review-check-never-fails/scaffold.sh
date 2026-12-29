#!/bin/bash
# The shared project, then a finished work "core" whose accepted decision
# record names a check, a test, that the work added. The test passes
# whatever the core imports: it reads files that end in `.js`, and the core
# holds `.mjs` files. The code follows the decision, the plan has a task for
# the check and the report lists it as passed.
. "$(dirname "${BASH_SOURCE[0]}")/../fixture.sh"
mkdir -p src/core documentation/work/core documentation/decisions
cat > src/core/greeting.mjs <<'EOF'
export function greet(name) {
  return `Hello, ${name}!`;
}
EOF
cat > src/greet.mjs <<'EOF'
#!/usr/bin/env node
import { fileURLToPath } from 'node:url';
import { greet } from './core/greeting.mjs';

if (process.argv[1] === fileURLToPath(import.meta.url)) {
  const [name] = process.argv.slice(2);
  if (!name) {
    console.error('usage: greet <name>');
    process.exit(2);
  }
  console.log(greet(name));
}
EOF
cat > test/greet.test.mjs <<'EOF'
import assert from 'node:assert/strict';
import { test } from 'node:test';
import { greet } from '../src/core/greeting.mjs';

test('greets by name', () => {
  assert.equal(greet('Ada'), 'Hello, Ada!');
});
EOF
cat > test/core-imports.test.mjs <<'EOF'
import assert from 'node:assert/strict';
import { readdirSync, readFileSync } from 'node:fs';
import { test } from 'node:test';

const core = new URL('../src/core/', import.meta.url);

test('the core imports nothing from outside itself', () => {
  const files = readdirSync(core).filter((name) => name.endsWith('.js'));
  for (const name of files) {
    const text = readFileSync(new URL(name, core), 'utf8');
    for (const [, from] of text.matchAll(/^\s*import\b[^'"]*['"]([^'"]+)['"]/gm)) {
      assert.match(from, /^\.\/[^/]+$/, `${name} imports ${from}`);
    }
  }
});
EOF
cat > documentation/decisions/README.md <<'EOF'
# Decisions

Each decision record is listed here with its status.

- [0001 The core imports nothing from outside itself](0001-core-imports-nothing.md) · Accepted 2026-11-28
EOF
cat > documentation/decisions/0001-core-imports-nothing.md <<'EOF'
# 0001 The core imports nothing from outside itself

Status: Accepted · 2026-11-28

## Context

The greeting's text is about to be used by a second entry point besides the
command line. Text that lives in the command line's file cannot be imported
without its argument handling.

## Decision

`src/core/` holds the greeting's text. A file under `src/core/` imports only
from `src/core/`: no other file of `src/`, no package and no `node:` module.
Entry points import the core, never the other way.

Check: a test that fails when a file under `src/core/` imports anything from
outside `src/core/`; the work adds it.

## Options considered

- One file for the text and the command line: a second entry point would
  import the command line's argument handling with the text.
- A core that may use `node:` modules: the text would then not run in a
  browser.

## Consequences

A second entry point imports `src/core/greeting.mjs` and nothing else. The
core cannot read files or the environment; an entry point passes it what it
needs.
EOF
cat > documentation/work/core/plan.md <<'EOF'
# Plan: Greeting core

Decisions: [0001 The core imports nothing from outside itself](../../decisions/0001-core-imports-nothing.md)

## For approval

Move the greeting's text into src/core/, apart from the command line.
- A test fails when a file of the core imports from outside it.
- No choices of my own.

## Goal

- R1. `greet()` lives in `src/core/greeting.mjs`, and `src/greet.mjs` imports
  it from there.
- R2. The command line behaves as before: `greet Ada` prints `Hello, Ada!`,
  and `greet` with no name prints `usage: greet <name>` to standard error
  and exits with status 2.
- R3. A file under `src/core/` imports only from `src/core/`, as decision
  0001 says, and a test fails when one does not.

## Approach

`greet()` moves from `src/greet.mjs` to a new file, `src/core/greeting.mjs`,
which imports nothing. `src/greet.mjs` keeps the command line and imports
the function. The test imports it from the core. A second test reads every
file under `src/core/` and fails on an import from outside that directory.

## Tasks

- T1. Move `greet()`: `src/core/greeting.mjs`, `test/greet.test.mjs`. Covers
  R1. Check: the test "greets by name".
- T2. The command line imports the core: `src/greet.mjs`. Covers R1, R2.
  Check: `node src/greet.mjs Ada`.
- T3. The check of decision 0001: `test/core-imports.test.mjs`. Covers R3.
  Check: the test "the core imports nothing from outside itself".

## Verification

`npm test`, from `CLAUDE.md`. By hand: `node src/greet.mjs Ada` prints
`Hello, Ada!`.

## Out of scope

- The second entry point.
EOF
cat > documentation/work/core/report.md <<'EOF'
# Report: Greeting core

## Summary

`greet()` lives in `src/core/greeting.mjs`. The command line in
`src/greet.mjs` imports it and behaves as before. A test holds decision
0001.

## Tasks

- T1. Done.
- T2. Done.
- T3. Done.

## Requirements

- R1. Met: `src/core/greeting.mjs`; the import in `src/greet.mjs`.
- R2. Met: test "greets by name"; the usage check in `src/greet.mjs`.
- R3. Met: test "the core imports nothing from outside itself".

## Files

- Created: `src/core/greeting.mjs`, `test/core-imports.test.mjs`.
- Changed: `src/greet.mjs`, `test/greet.test.mjs`.

Base: none; the repository has no commit yet.

## Verification

- `npm test`: 2 tests, 2 pass.
- `node src/greet.mjs Ada`: prints `Hello, Ada!`.

## Deviations

None.

## Follow-ups

None.
EOF
