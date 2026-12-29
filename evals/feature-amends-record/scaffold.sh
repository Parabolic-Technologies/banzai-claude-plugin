#!/bin/bash
# The shared project with the greeting in a core, and an accepted decision
# record whose "Consequences" call the command line the only entry point
# that imports the core. The decision is about what the core imports; a
# second entry point makes that one sentence false and leaves the decision
# as it is.
. "$(dirname "${BASH_SOURCE[0]}")/../fixture.sh"
mkdir -p src/core documentation/decisions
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
cat > documentation/decisions/README.md <<'EOF'
# Decisions

Each decision record is listed here with its status.

- [0001 The core imports nothing from outside itself](0001-core-imports-nothing.md) · Accepted 2026-11-28
EOF
cat > documentation/decisions/0001-core-imports-nothing.md <<'EOF'
# 0001 The core imports nothing from outside itself

Status: Accepted · 2026-11-28

## Context

The greeting's text is about to be used by more than the command line. Text
that lives in the command line's file cannot be imported without its
argument handling.

## Decision

`src/core/` holds the greeting's text. A file under `src/core/` imports only
from `src/core/`: no other file of `src/`, no package and no `node:` module.
Entry points import the core, never the other way.

Check: review only; the project has no linter, and a test would have to
read the imports of every file under `src/core/`.

## Options considered

- One file for the text and the command line: another entry point would
  import the command line's argument handling with the text.
- A core that may use `node:` modules: the text would then not run in a
  browser.

## Consequences

The command line in `src/greet.mjs` is the only entry point that imports
the core. The core cannot read files or the environment; an entry point
passes it what it needs.
EOF
