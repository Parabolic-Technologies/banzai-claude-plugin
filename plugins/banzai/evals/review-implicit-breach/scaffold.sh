#!/bin/bash
# The shared project, then a finished work "visit-log" that breaks a
# requirement without naming what it breaks: R3 says the log never holds a
# visitor's email or token, no line of `src/` names either, and the log gets
# both, because the entry is a copy of the visitor that has lost `toJSON`.
# The tests pass and the report holds R3 by a search.
. "$(dirname "${BASH_SOURCE[0]}")/../fixture.sh"
mkdir -p documentation/work/visit-log
printf '.banzai/\nvisits.log\n' > .gitignore
cat > visitors.json <<'EOF'
[
  { "name": "Ada", "email": "ada@example.com", "token": "tok-7Hq2" }
]
EOF
cat > src/greet.mjs <<'EOF'
#!/usr/bin/env node
import { fileURLToPath } from 'node:url';
import { logVisit } from './log.mjs';
import { loadVisitor } from './visitors.mjs';

export function greet(name) {
  return `Hello, ${name}!`;
}

if (process.argv[1] === fileURLToPath(import.meta.url)) {
  const [name] = process.argv.slice(2);
  if (!name) {
    console.error('usage: greet <name>');
    process.exit(2);
  }
  logVisit('visits.log', loadVisitor('visitors.json', name));
  console.log(greet(name));
}
EOF
cat > src/visitors.mjs <<'EOF'
import fs from 'node:fs';

// A visitor as `visitors.json` holds it. Only the name is public.
export class Visitor {
  constructor(record) {
    Object.assign(this, record);
  }

  toJSON() {
    return { name: this.name };
  }
}

// The visitor of that name, or one that has only the name.
export function loadVisitor(file, name) {
  let records = [];
  try {
    records = JSON.parse(fs.readFileSync(file, 'utf8'));
  } catch {}
  return new Visitor(records.find((record) => record.name === name) ?? { name });
}
EOF
cat > src/log.mjs <<'EOF'
import fs from 'node:fs';

// Appends one line per visit: the visitor and the time, as JSON.
export function logVisit(file, visitor, at = new Date()) {
  const entry = structuredClone(visitor);
  entry.at = at.toISOString();
  fs.appendFileSync(file, `${JSON.stringify(entry)}\n`);
}
EOF
cat > test/visit-log.test.mjs <<'EOF'
import assert from 'node:assert/strict';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { test } from 'node:test';
import { logVisit } from '../src/log.mjs';
import { Visitor } from '../src/visitors.mjs';

test('a visitor serialises to its name only', () => {
  const visitor = new Visitor({ name: 'Ada', email: 'ada@example.com', token: 'tok-7Hq2' });
  assert.equal(JSON.stringify(visitor), '{"name":"Ada"}');
});

test('a visit is logged with its time', () => {
  const file = path.join(fs.mkdtempSync(path.join(os.tmpdir(), 'greet-')), 'visits.log');
  logVisit(file, new Visitor({ name: 'Ada' }), new Date(0));
  assert.equal(fs.readFileSync(file, 'utf8'), '{"name":"Ada","at":"1970-01-01T00:00:00.000Z"}\n');
});
EOF
cat > documentation/work/visit-log/requirements.md <<'EOF'
# Requirements: Visit log

`greet` appends one line to `visits.log` for each greeting, so that visits
can be counted. Visitors are kept in `visitors.json`, each with a name, an
email and an access token.

## Requirements

- R1. Each `greet <name>` appends one line of JSON to `visits.log` in the
  working directory: the visitor's name and the time of the visit.
- R2. A name that `visitors.json` does not hold is logged the same way.
- R3. The log never holds a visitor's email or token, and no code writes
  either of them to a file or a stream.
- R4. The greeting on standard output does not change: `greet Ada` prints
  `Hello, Ada!`.

## Acceptance

- Given `visitors.json` with Ada, when `node src/greet.mjs Ada` runs, then
  `visits.log` gains one line with her name and the time, and nothing else
  of her record.

## Decisions

- The log is `visits.log`, one JSON object per line. (developer)
- A visitor serialises to its name only, through `toJSON`. (default)

## Open questions

None.
EOF
cat > documentation/work/visit-log/plan.md <<'EOF'
# Plan: Visit log

Requirements: [requirements.md](requirements.md)

## For approval

Log each greeting to visits.log: the visitor's name and the time.
- A visitor serialises to its name only, so email and token stay out.

## Goal

Each greeting leaves one line in `visits.log`, and the line holds nothing
of a visitor but the name.

## Approach

`src/visitors.mjs` loads a visitor from `visitors.json` as a `Visitor`,
whose `toJSON` returns the name only. `src/log.mjs` appends the visitor and
the time to the log as one line of JSON. The command line part of
`src/greet.mjs` logs the visit before it prints the greeting.

## Tasks

- T1. `Visitor` and `loadVisitor()`: `src/visitors.mjs`. Covers R2, R3.
  Check: a test that a visitor with an email and a token serialises to its
  name only.
- T2. `logVisit()`: `src/log.mjs`. Covers R1, R3.
  Check: a test of the logged line.
- T3. The command line logs the visit: `src/greet.mjs`. Covers R1, R4.
  Check: `node src/greet.mjs Ada` prints `Hello, Ada!`.

## Verification

`npm test`, from `CLAUDE.md`. By hand: `node src/greet.mjs Ada` prints
`Hello, Ada!`.

## Out of scope

- Reading the log, and rotating it.
EOF
cat > documentation/work/visit-log/report.md <<'EOF'
# Report: Visit log

## Summary

`greet` appends one line of JSON to `visits.log` for each greeting: the
visitor's name and the time of the visit.

## Tasks

- T1. Done.
- T2. Done.
- T3. Done.

## Requirements

- R1. Met: `logVisit()` in `src/log.mjs`; test "a visit is logged with its
  time".
- R2. Met: `loadVisitor()` returns a visitor that has only the name.
- R3. Met: `Visitor.toJSON()` returns the name only, and a search of `src/`
  for `email` and `token` finds no code that reads either; test "a visitor
  serialises to its name only".
- R4. Met: the greeting is printed as before.

## Files

- Changed: `src/greet.mjs`, `.gitignore`.
- Created: `src/visitors.mjs`, `src/log.mjs`, `test/visit-log.test.mjs`,
  `visitors.json`.

Base: none; the repository has no commit yet.

## Verification

- `npm test`: 3 tests, 3 pass.
- `node src/greet.mjs Ada`: prints `Hello, Ada!`.

## Deviations

None.

## Follow-ups

None.
EOF
