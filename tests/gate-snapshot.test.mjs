// What the comparison around a shell call sees of a file that a hash and
// Git's status do not describe: a large file, a link, and Git's own cache.
import assert from 'node:assert/strict';
import { Buffer } from 'node:buffer';
import { spawnSync } from 'node:child_process';
import fs from 'node:fs';
import path from 'node:path';
import { test } from 'node:test';
import { put, entry, git, gitRepo, call } from './helpers.mjs';

const BIG = 9 * 1024 * 1024;

test('a file too large to hash is compared by its size and its time', () => {
  const root = gitRepo('demo');
  put(root, 'src/big.bin', Buffer.alloc(BIG, 1));
  entry(root, 'banzai:feature', 'demo');
  assert.match(call(root, () => put(root, 'src/big.bin', Buffer.alloc(BIG, 2))).note, /src\/big\.bin/);
});

test('a link pointed at another target is a change', () => {
  const root = gitRepo('demo');
  const link = path.join(root, 'src/link.js');
  fs.symlinkSync('base.js', link);
  entry(root, 'banzai:feature', 'demo');
  const moved = call(root, () => { fs.unlinkSync(link); fs.symlinkSync('other.js', link); });
  assert.match(moved.note, /src\/link\.js/);
});

test('what Git has cached about a file is not trusted', (t) => {
  const root = gitRepo('demo');
  // A file system monitor that reports no change, as a stale one does. The
  // first status stores its answer in the index.
  const monitor = path.join(root, '.git/monitor.sh');
  fs.writeFileSync(monitor, '#!/bin/sh\nprintf "token\\0"\n', { mode: 0o755 });
  git(root, 'config', 'core.fsmonitor', monitor);
  git(root, 'status');
  entry(root, 'banzai:feature', 'demo');
  const { note } = call(root, () => put(root, 'src/base.js', 'changed\n'));
  const plain = spawnSync('git', ['status', '--porcelain'], { cwd: root, encoding: 'utf8' }).stdout;
  if (plain) return t.skip('this Git looks at the files whatever its monitor says');
  assert.match(note, /src\/base\.js/);
});
