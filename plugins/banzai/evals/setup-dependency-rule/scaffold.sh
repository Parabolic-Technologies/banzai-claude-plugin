#!/bin/bash
# The host takes a scaffold script from the case's own directory only.
. "$(dirname "${BASH_SOURCE[0]}")/../fixture.sh"

# A project that was never set up. Its instructions state one dependency
# rule. Its linter sets every limit as an error and does not check the rule.
rm -rf documentation .gitignore
mkdir -p src/core
cat > CLAUDE.md <<'EOF'
# greet

A small command line tool: `node src/greet.mjs <name>` prints a greeting.

- Run the tests: `npm test`
- Run the linter: `npm run lint`
- Node.js 26, ES modules.
- Source and test files stay within 500 lines.
- `src/core/` imports nothing from the rest of `src/`: the command line
  depends on the core, never the other way.
EOF
cat > package.json <<'EOF'
{
  "name": "greet",
  "private": true,
  "type": "module",
  "scripts": {
    "test": "node --test",
    "lint": "eslint ."
  },
  "devDependencies": {
    "@eslint/js": "^10.0.0",
    "eslint": "^10.0.0"
  }
}
EOF
cat > eslint.config.mjs <<'EOF'
import js from '@eslint/js';

export default [
  js.configs.recommended,
  { rules: { 'max-lines': ['error', 500], complexity: ['error', 20], 'max-lines-per-function': ['error', 50] } },
  { files: ['test/**'], rules: { 'max-lines-per-function': 'off' } },
];
EOF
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
