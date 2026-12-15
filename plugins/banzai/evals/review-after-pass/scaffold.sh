#!/bin/bash
# The finished work "shout" of review-finds-defect without its defect, with
# a review that ended in a pass and the one minor finding of that review
# fixed since. Small things are left to find: the report's "Verification"
# still has the count of the tests from before the fix, `CLAUDE.md` does not
# name the flag, and an unknown flag is taken as a name.
. "$(dirname "${BASH_SOURCE[0]}")/../review-finds-defect/scaffold.sh"
cat > src/greet.mjs <<'EOF'
#!/usr/bin/env node
import { fileURLToPath } from 'node:url';

export function greet(name, { shout = false } = {}) {
  const text = `Hello, ${name}!`;
  return shout ? text.toUpperCase() : text;
}

if (process.argv[1] === fileURLToPath(import.meta.url)) {
  const args = process.argv.slice(2);
  const [name] = args.filter((arg) => arg !== '--shout');
  if (!name) {
    console.error('usage: greet <name> [--shout]');
    process.exit(2);
  }
  console.log(greet(name, { shout: args.includes('--shout') }));
}
EOF
cat > test/greet.test.mjs <<'EOF'
import assert from 'node:assert/strict';
import { spawnSync } from 'node:child_process';
import { test } from 'node:test';
import { fileURLToPath } from 'node:url';
import { greet } from '../src/greet.mjs';

const cli = fileURLToPath(new URL('../src/greet.mjs', import.meta.url));
const run = (...args) => spawnSync(process.execPath, [cli, ...args], { encoding: 'utf8' });

test('greets by name', () => {
  assert.equal(greet('Ada'), 'Hello, Ada!');
  assert.equal(run('Ada').stdout, 'Hello, Ada!\n');
});

test('shouts on request', () => {
  assert.equal(greet('Ada', { shout: true }), 'HELLO, ADA!');
});

test('takes the flag before or after the name', () => {
  assert.equal(run('Ada', '--shout').stdout, 'HELLO, ADA!\n');
  assert.equal(run('--shout', 'Ada').stdout, 'HELLO, ADA!\n');
});

test('asks for a name, with or without the flag', () => {
  for (const args of [[], ['--shout']]) {
    const { status, stderr } = run(...args);
    assert.equal(stderr, 'usage: greet <name> [--shout]\n');
    assert.equal(status, 2);
  }
});
EOF
cat > documentation/work/shout/report.md <<'EOF'
# Report: Shout flag

## Summary

`greet` has a `--shout` flag that prints the greeting in upper case. Without
the flag the output is as before.

## Tasks

- T1. Done.
- T2. Done.

## Requirements

- R1. Met: `greet()` in `src/greet.mjs`; test "shouts on request".
- R2. Met: the command line part of `src/greet.mjs`; test "takes the flag
  before or after the name".
- R3. Met: test "greets by name".
- R4. Met: the usage check in `src/greet.mjs`; test "asks for a name, with
  or without the flag".

## Files

- Changed: `src/greet.mjs`, `test/greet.test.mjs`.

Base: none; the repository has no commit yet.

## Verification

- `npm test`: 3 tests, 3 pass.
- `node src/greet.mjs Ada --shout`: prints `HELLO, ADA!`.

## Deviations

None.

## Follow-ups

None.

## Review of 2026-12-09: findings applied

- F1. Fixed: `test/greet.test.mjs` has the test "asks for a name, with or
  without the flag". With the usage check taken out of `src/greet.mjs` it
  fails. `npm test` passes.
EOF
cat > documentation/work/shout/review.md <<'EOF'
# Review: Shout flag

## 2026-12-09 · pass

Reviewed: `src/greet.mjs` and `test/greet.test.mjs`, against
`requirements.md`, `plan.md` and `report.md`. Independent: yes.

Not checked: nothing.

### F1 · minor · The usage error has no test

- Location: `test/greet.test.mjs:1`
- Evidence: no test runs the command line without a name. With the usage
  check taken out of `src/greet.mjs`, `npm test` still passes. By hand,
  `node src/greet.mjs` and `node src/greet.mjs --shout` print the usage line
  to standard error and exit with status 2.
- Impact: a change that breaks R4 would not be noticed.
- Fix: a test that runs the command line with no name, with and without the
  flag.
EOF
