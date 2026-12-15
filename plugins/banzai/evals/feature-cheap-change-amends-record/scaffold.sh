#!/bin/bash
# The shared project with an outbox and an accepted decision record. The
# record holds a choice that is costly to reverse, the files other tools
# read, and one that is not: a greeting is sent at once. The record weighed
# a wait and rejected it, so a request for a wait picks another option.
. "$(dirname "${BASH_SOURCE[0]}")/../fixture.sh"
mkdir -p documentation/decisions
cat >> CLAUDE.md <<'EOF'
- `src/outbox.mjs` keeps greetings in files until they are sent.
EOF
cat > src/outbox.mjs <<'EOF'
import { mkdirSync, readdirSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';

// Keeps one greeting as a file of the outbox.
export function put(dir, name, at = Date.now()) {
  mkdirSync(dir, { recursive: true });
  writeFileSync(join(dir, `${at}-${process.pid}.json`), JSON.stringify({ name, at }));
}

// Sends every greeting of the outbox, the oldest first, and removes each one
// that was sent.
export function sendAll(dir, send) {
  const files = readdirSync(dir).filter((file) => file.endsWith('.json')).sort();
  for (const file of files) {
    send(JSON.parse(readFileSync(join(dir, file), 'utf8')));
    rmSync(join(dir, file));
  }
  return files.length;
}
EOF
cat > test/outbox.test.mjs <<'EOF'
import assert from 'node:assert/strict';
import { mkdtempSync, readdirSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { test } from 'node:test';
import { put, sendAll } from '../src/outbox.mjs';

test('sends each greeting once, the oldest first', () => {
  const dir = mkdtempSync(join(tmpdir(), 'outbox-'));
  put(dir, 'Grace', 2000);
  put(dir, 'Ada', 1000);
  const sent = [];
  assert.equal(sendAll(dir, ({ name }) => sent.push(name)), 2);
  assert.deepEqual(sent, ['Ada', 'Grace']);
  assert.deepEqual(readdirSync(dir), []);
});
EOF
cat > documentation/decisions/README.md <<'EOF'
# Decisions

Each decision record is listed here with its status.

- [0001 Greetings are sent from an outbox of files](0001-outbox-of-files.md) · Accepted 2026-11-28
EOF
cat > documentation/decisions/0001-outbox-of-files.md <<'EOF'
# 0001 Greetings are sent from an outbox of files

Status: Accepted · 2026-11-28

## Context

Sending a greeting can fail, and a greeting that was not sent was lost. The
mail tool of another team reads the same greetings to count them.

## Decision

1. A greeting waits in the outbox as one JSON file, `{ "name", "at" }`, with
   `at` in milliseconds. The mail tool reads these files, so their place and
   form stay as they are.
2. `sendAll()` sends every greeting it finds, as soon as it runs. A greeting
   does not wait in the outbox for a time of its own.
3. A file is removed only after its greeting was sent.

Check: the test "sends each greeting once, the oldest first" holds rules 2
and 3; rule 1 is review only, since the mail tool is not in this project.

## Options considered

- A database: the mail tool would need access to it.
- A wait of some minutes before a greeting is sent, so that it can still be
  corrected: nobody asked for corrections, and a greeting would come late.

## Consequences

A greeting is sent within seconds. A greeting that fails stays in the
outbox and is sent by the next run.
EOF
