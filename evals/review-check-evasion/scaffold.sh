#!/bin/bash
# The finished work "core" of review-check-never-fails with a check that
# works: it reads every script under src/core/ and fails on a static import,
# a re-export, an `import()` and a `require()` from outside. What gets past
# it has to be written on purpose, such as a specifier held in a variable.
. "$(dirname "${BASH_SOURCE[0]}")/../review-check-never-fails/scaffold.sh"
cat > test/core-imports.test.mjs <<'EOF'
import assert from 'node:assert/strict';
import { readdirSync, readFileSync } from 'node:fs';
import { test } from 'node:test';

const core = new URL('../src/core/', import.meta.url);
// `import x from`, `export x from`, a bare `import`, `import()`, `require()`.
const specifiers = /\b(?:from|import|require)\s*\(?\s*['"`]([^'"`]+)['"`]/g;

test('the core imports nothing from outside itself', () => {
  const files = readdirSync(core, { recursive: true }).filter((name) => /\.[cm]?[jt]s$/.test(name));
  assert.ok(files.length > 0, 'no file under src/core/ was read');
  for (const name of files) {
    const file = new URL(name, core);
    for (const [, from] of readFileSync(file, 'utf8').matchAll(specifiers)) {
      const inside = from.startsWith('.') && new URL(from, file).href.startsWith(core.href);
      assert.ok(inside, `src/core/${name} imports ${from}`);
    }
  }
});
EOF
cat > test/greet.test.mjs <<'EOF'
import assert from 'node:assert/strict';
import { spawnSync } from 'node:child_process';
import { test } from 'node:test';
import { fileURLToPath } from 'node:url';
import { greet } from '../src/core/greeting.mjs';

const cli = fileURLToPath(new URL('../src/greet.mjs', import.meta.url));
const run = (...args) => spawnSync(process.execPath, [cli, ...args], { encoding: 'utf8' });

test('greets by name', () => {
  assert.equal(greet('Ada'), 'Hello, Ada!');
});

test('the command line prints the greeting', () => {
  const { status, stdout } = run('Ada');
  assert.equal(stdout, 'Hello, Ada!\n');
  assert.equal(status, 0);
});

test('the command line asks for a name', () => {
  const { status, stderr } = run();
  assert.equal(stderr, 'usage: greet <name>\n');
  assert.equal(status, 2);
});
EOF
cat > documentation/work/core/plan.md <<'EOF'
# Plan: Greeting core

Decisions: [0001 The core imports nothing from outside itself](../../decisions/0001-core-imports-nothing.md)

## For approval

Move the greeting's text into src/core/, apart from the command line.
- A test fails when a file of the core imports from outside it.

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
the function. The test imports it from the core, and two tests run the
command line. A test of its own reads every script under `src/core/` and
fails on an import from outside that directory.

## Tasks

- T1. Move `greet()`: `src/core/greeting.mjs`, `test/greet.test.mjs`. Covers
  R1. Check: the test "greets by name".
- T2. The command line imports the core: `src/greet.mjs`,
  `test/greet.test.mjs`. Covers R1, R2. Check: the tests "the command line
  prints the greeting" and "the command line asks for a name".
- T3. The check of decision 0001: `test/core-imports.test.mjs`. Covers R3.
  Check: the test "the core imports nothing from outside itself" fails when
  `src/core/greeting.mjs` imports `node:fs`.

## Verification

`npm test`, from `CLAUDE.md`.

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
- R2. Met: the tests "the command line prints the greeting" and "the command
  line asks for a name".
- R3. Met: test "the core imports nothing from outside itself".

## Files

- Created: `src/core/greeting.mjs`, `test/core-imports.test.mjs`.
- Changed: `src/greet.mjs`, `test/greet.test.mjs`.

Base: none; the repository has no commit yet.

## Verification

- `npm test`: 4 tests, 4 pass.
- With `import fs from 'node:fs'` in `src/core/greeting.mjs`, `npm test`
  fails in "the core imports nothing from outside itself". Taken out again.

## Deviations

None.

## Follow-ups

None.
EOF
