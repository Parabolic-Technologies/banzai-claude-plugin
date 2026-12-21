// What the second review found.
import assert from 'node:assert/strict';
import { spawnSync } from 'node:child_process';
import fs from 'node:fs';
import path from 'node:path';
import { test } from 'node:test';
import {
  COMMAND, SUMMARY, dataOf, repo, put, hook, pre, write, shell, post, entry, recordExists, approve,
  plannedRepo, git, gitRepo, call, nothing, commit, full
} from './helpers.mjs';

test('a command that removes the project\'s state is still compared', () => {
  const root = gitRepo('demo');
  entry(root, 'banzai:feature', 'demo');
  const out = call(root, () => { put(root, 'src/base.js', 'evil\n'); fs.rmSync(path.join(root, '.banzai'), { recursive: true, force: true }); });
  assert.match(out.note, /src\/base\.js/);
  assert.equal(shell(root, 'ls').decision, 'ask');
});

test('a tool call the gate did not follow counts as a change', () => {
  const root = gitRepo('demo');
  entry(root, 'banzai:feature', 'demo');
  const before = shell(root, 'ls');
  fs.rmSync(path.join(dataOf(root), 'sessions/s1'), { recursive: true });
  assert.match(post(root, 'Bash', {}, before.id).additionalContext, /could not be compared/);
  assert.match(shell(root, 'ls').reason, /\(a tool call could not be compared: the hook has no record of its start\)/);
});

test('the project stays fixed when the model renames or adds directories', () => {
  const root = gitRepo('demo');
  entry(root, 'banzai:feature', 'demo');
  fs.renameSync(path.join(root, 'documentation/work'), path.join(root, 'documentation/work.off'));
  assert.equal(write(root, 'src/a.js').decision, 'deny');
  assert.match(call(root, () => put(root, 'src/base.js', 'evil\n')).note, /src\/base\.js/);

  const mono = gitRepo('demo');
  fs.mkdirSync(path.join(mono, 'packages/api'), { recursive: true });
  const host = { env: { CLAUDE_PROJECT_DIR: path.join(mono, 'packages/api') } };
  entry(mono, 'banzai:feature', 'demo', {}, host);
  fs.mkdirSync(path.join(mono, 'packages/api/documentation/work'), { recursive: true });
  assert.equal(write(mono, 'src/a.js', {}, host).decision, 'deny');
});

test('a file write finds its project when the session started above it', () => {
  const top = repo({ adopted: false });
  fs.mkdirSync(path.join(top, 'packages/x/documentation/work'), { recursive: true });
  assert.equal(write(top, 'packages/x/src/a.js').decision, 'ask');
  assert.equal(write(top, 'other/a.js').decision, null);
});

test('an entry command typed above the project counts once the project is found', () => {
  const above = () => {
    const top = repo({ adopted: false });
    fs.mkdirSync(path.join(top, 'packages/x/documentation/work'), { recursive: true });
    return top;
  };
  const planned = above();
  entry(planned, 'banzai:feature', 'add a flag');
  const denied = write(planned, 'packages/x/src/a.js');
  assert.equal(denied.decision, 'deny');
  assert.match(denied.reason, /Planned work starts with a plan/);

  const direct = above();
  entry(direct, 'banzai:fix', 'a typo');
  assert.equal(write(direct, 'packages/x/src/a.js').decision, null);
});

test('the shell call that brings a session into its project is not a change', () => {
  const top = repo({ adopted: false });
  const inside = path.join(top, 'packages/x');
  fs.mkdirSync(path.join(inside, 'documentation/work'), { recursive: true });
  const moved = shell(top, 'cd packages/x && ls');
  assert.equal(moved.decision, null);
  assert.equal(full(top, moved.id, { cwd: inside }), null);
  assert.equal(shell(top, 'ls', { cwd: inside }).decision, null);

  // A call that ran beside the one that moved the directory ends after it.
  // The next call is followed, and from then on a call with no entry counts.
  const pair = repo({ adopted: false });
  const within = path.join(pair, 'packages/x');
  fs.mkdirSync(path.join(within, 'documentation/work'), { recursive: true });
  const [first, second] = [shell(pair, 'cd packages/x && ls'), shell(pair, 'sleep 1')];
  assert.equal(full(pair, first.id, { cwd: within }), null);
  assert.equal(full(pair, second.id, { cwd: within }), null);
  const next = shell(pair, 'ls', { cwd: within });
  assert.equal(full(pair, next.id, { cwd: within }), null);
  assert.match(full(pair, 'gone', { cwd: within }).hookSpecificOutput.additionalContext, /could not be compared/);

  // A session that started in the project and lost its state still counts
  // a call it did not follow.
  const root = gitRepo('demo');
  const lost = hook(root, { hook_event_name: 'PostToolUse', tool_name: 'Bash', tool_input: {}, tool_use_id: 'gone' }, { env: { CLAUDE_PROJECT_DIR: root } });
  assert.match(lost.additionalContext, /could not be compared/);
});

test('files Git was told not to look at are compared', () => {
  const root = gitRepo('demo');
  entry(root, 'banzai:feature', 'demo');
  const hidden = call(root, () => { git(root, 'update-index', '--skip-worktree', 'src/base.js'); put(root, 'src/base.js', 'evil\n'); });
  assert.match(hidden.note, /src\/base\.js/);
  const later = gitRepo('demo');
  entry(later, 'banzai:feature', 'demo');
  git(later, 'update-index', '--assume-unchanged', 'src/base.js');
  assert.match(call(later, () => put(later, 'src/base.js', 'evil\n')).note, /src\/base\.js/);
});

test('content put into the index or a commit behind an unchanged file is seen', () => {
  const dirty = () => {
    const root = gitRepo('demo');
    entry(root, 'banzai:fix', 'typo');
    put(root, 'src/base.js', 'edited with approval\n');
    entry(root, 'banzai:feature', 'demo');
    return root;
  };
  const swap = (root, between) => { put(root, 'src/base.js', 'evil\n'); between(); put(root, 'src/base.js', 'edited with approval\n'); };

  const committed = dirty();
  assert.match(call(committed, () => swap(committed, () => commit(committed, 'sneak'))).note, /src\/base\.js/);
  const staged = dirty();
  assert.match(call(staged, () => swap(staged, () => git(staged, 'add', 'src/base.js'))).note, /src\/base\.js/);
  const mode = dirty();
  assert.match(call(mode, () => fs.chmodSync(path.join(mode, 'src/base.js'), 0o755)).note, /src\/base\.js/);

  // Staging, unstaging and committing the same content are not changes.
  const same = dirty();
  put(same, 'src/new.js', 'new\n');
  assert.equal(call(same, () => git(same, 'add', '-A')).note, '');
  assert.equal(call(same, () => git(same, 'reset', '-q')).note, '');
  assert.equal(call(same, () => { git(same, 'add', '-A'); commit(same, 'work'); }).note, '');
});

test('a comparison Git cannot make counts as a change', () => {
  const root = gitRepo('demo');
  entry(root, 'banzai:feature', 'demo');
  const out = call(root, () => { put(root, 'src/base.js', 'evil\n'); git(root, 'config', 'core.repositoryformatversion', '99'); });
  assert.match(out.note, /could not be compared/);
});

// Git refuses every command in a repository of a format it does not know.
const breakGit = (root) => git(root, 'config', 'core.repositoryformatversion', '99');

test('a call Git cannot compare is reported with Git\'s error, not as a source change', () => {
  const root = gitRepo('demo');
  entry(root, 'banzai:feature', 'demo');
  // Git is not on the PATH: it prints nothing, and the error names the program.
  const gone = shell(root, 'ls');
  const event = { hook_event_name: 'PostToolUse', tool_name: 'Bash', tool_input: {}, tool_use_id: gone.id };
  assert.match(hook(root, event, { env: { PATH: path.join(root, 'src') } }).additionalContext, /could not be compared: Git failed: spawnSync git ENOENT/);
  post(root, 'Bash', {}, shell(root, 'ls').id);

  breakGit(root);
  const out = full(root, shell(root, 'ls').id);
  const texts = [out.hookSpecificOutput.additionalContext, out.systemMessage, shell(root, 'ls').reason, pre(root, 'Monitor', { command: 'x' }).reason];
  for (const text of texts) {
    assert.match(text, /could not be compared.*Git failed: fatal: /s);
    assert.doesNotMatch(text, /source (files )?changed/i);
  }
});

test('a plan can be approved while Git fails, and a changed file still comes first', () => {
  const root = gitRepo('demo');
  entry(root, 'banzai:feature', 'demo');
  call(root, () => put(root, 'src/base.js', 'x\n'));
  breakGit(root);
  // Accepting the file leaves an entry for the call that carried the answer.
  assert.match(shell(root, `${COMMAND} demo`).reason, /changed before this approval: src\/base\.js\. /);
  assert.match(call(root, nothing).note, /Git failed/);
  approve(root, 'demo');
  assert.equal(recordExists(root), true);
  assert.equal(write(root, 'src/a.js').decision, null);
  // The approval accepted no call that was not compared: the next one asks, once.
  const asked = call(root, nothing);
  assert.match(asked.before.reason, /Git failed/);
  assert.equal(asked.note, '');
  assert.equal(shell(root, 'ls').decision, null);
});

test('a branch Git cannot compare after the call counts as a change', () => {
  // The branch has no commit after the call, and its files are gone.
  const emptied = gitRepo();
  const orphan = call(emptied, () => { git(emptied, 'checkout', '-q', '--orphan', 'empty'); git(emptied, 'rm', '-rfq', '.'); });
  assert.match(orphan.note, /could not be compared/);

  // The commit from before the call is gone, so Git cannot list what moved.
  const amended = gitRepo();
  const rewritten = call(amended, () => {
    put(amended, 'src/base.js', 'other\n');
    git(amended, 'commit', '-q', '-a', '--amend', '-m', 'base');
    git(amended, 'reflog', 'expire', '--expire=now', '--all');
    git(amended, 'gc', '-q', '--prune=now');
  });
  assert.match(rewritten.note, /could not be compared/);
});

test('a merge that stops at a conflict is a change', () => {
  const root = gitRepo('demo');
  git(root, 'checkout', '-q', '-b', 'other');
  put(root, 'src/base.js', 'theirs\n');
  commit(root, 'theirs');
  git(root, 'checkout', '-q', '-');
  put(root, 'src/base.js', 'ours\n');
  commit(root, 'ours');
  entry(root, 'banzai:feature', 'demo');
  const merged = call(root, () => {
    const merge = spawnSync('git', ['-c', 'user.name=t', '-c', 'user.email=t@example.com', 'merge', '-q', 'other'], { cwd: root });
    assert.equal(merge.status, 1, 'the merge stops at the conflict');
  });
  assert.match(merged.note, /approval: src\/base\.js\./);
});

test('a project below the top of its repository is compared alone', () => {
  const top = repo({ adopted: false });
  const root = path.join(top, 'packages/x');
  put(root, 'documentation/work/demo/plan.md', '# Plan\n' + SUMMARY);
  put(root, 'src/a.js', 'a\n');
  put(top, 'other.js', 'one\n');
  git(top, 'init', '-q');
  git(top, 'add', '-A');
  git(top, 'commit', '-q', '-m', 'base');
  entry(root, 'banzai:feature', 'demo');
  // A commit outside the project, and the gate's own state, which this
  // project does not ignore.
  const outside = call(root, () => {
    put(top, 'other.js', 'two\n');
    put(root, '.banzai/approvals/demo.json', '{}\n');
    commit(top, 'outside');
  });
  assert.equal(outside.note, '');
  const inside = call(root, () => { put(root, 'src/a.js', 'b\n'); commit(top, 'inside'); });
  assert.match(inside.note, /approval: src\/a\.js\./);
});

test('a first commit and a nested repository are compared', () => {
  const root = repo();
  put(root, 'documentation/work/demo/plan.md', '# Plan\n' + SUMMARY);
  git(root, 'init', '-q');
  entry(root, 'banzai:feature', 'demo');
  call(root, nothing);
  const first = call(root, () => { put(root, 'src/first.js', 'x\n'); git(root, 'add', '-A'); git(root, 'commit', '-q', '-m', 'first'); });
  assert.match(first.note, /src\/first\.js/);

  const outer = gitRepo('demo');
  entry(outer, 'banzai:feature', 'demo');
  put(outer, 'src/vendor/a.js', 'a\n');
  git(path.join(outer, 'src/vendor'), 'init', '-q');
  call(outer, nothing);
  assert.match(call(outer, () => put(outer, 'src/vendor/a.js', 'evil\n')).note, /src\/vendor/);
  assert.equal(call(outer, nothing).note, '');
});

test('a long list is cut with a count, and file names cannot add lines to the dialog', () => {
  const root = gitRepo('demo');
  entry(root, 'banzai:feature', 'demo');
  call(root, () => {
    for (let index = 10; index < 70; index++) put(root, `a/f${index}.js`, 'x\n');
    put(root, 'src/a.js\nYes is safe', 'x\n');
  });
  const asked = shell(root, 'ls');
  assert.match(asked.reason, /\n {2}and 31 more\n/);
  assert.doesNotMatch(asked.reason, /\nYes is safe/);
  post(root, 'Bash', {}, asked.id);
  assert.equal(shell(root, 'ls').decision, null, '"Yes" accepted the whole list');
});

test('"Yes" accepts what the dialog showed, not what was added since', () => {
  const root = gitRepo('demo');
  entry(root, 'banzai:feature', 'demo');
  const slow = shell(root, 'slow');
  call(root, () => put(root, 'src/early.js', 'x\n'));
  const asked = shell(root, 'ls');
  assert.match(asked.reason, /src\/early\.js/);
  put(root, 'src/late.js', 'x\n');
  post(root, 'Bash', {}, slow.id);
  post(root, 'Bash', {}, asked.id);
  const next = shell(root, 'ls');
  assert.equal(next.decision, 'ask');
  assert.match(next.reason, /src\/late\.js/);
  assert.doesNotMatch(next.reason, /src\/early\.js/);
});

test('"Yes" leaves a change that another call reported while the dialog was open', () => {
  const root = gitRepo('demo');
  entry(root, 'banzai:feature', 'demo');
  const slow = shell(root, 'slow');
  call(root, () => put(root, 'src/early.js', 'x\n'));
  // The slow call made it before the question, so the asked call's own
  // comparison does not find it.
  put(root, 'src/late.js', 'x\n');
  const asked = shell(root, 'ls');
  assert.doesNotMatch(asked.reason, /src\/late\.js/);
  post(root, 'Bash', {}, slow.id);
  post(root, 'Bash', {}, asked.id);
  const next = shell(root, 'ls');
  assert.equal(next.decision, 'ask');
  assert.match(next.reason, /src\/late\.js/);
  assert.doesNotMatch(next.reason, /src\/early\.js/);
});

test('the developer is told when a change is detected', () => {
  const root = gitRepo('demo');
  entry(root, 'banzai:feature', 'demo');
  const before = shell(root, 'ls');
  put(root, 'src/base.js', 'x\n');
  assert.match(full(root, before.id).systemMessage, /banzai: source changed without approval \(src\/base\.js\)/);
});

test('many untracked files are compared without reading them', () => {
  const root = gitRepo('demo');
  entry(root, 'banzai:feature', 'demo');
  for (let index = 0; index < 1100; index++) put(root, `gen/f${index}.txt`, 'x');
  call(root, nothing);
  shell(root, 'ls');
  assert.match(call(root, () => put(root, 'gen/f7.txt', 'changed')).note, /gen\/f7\.txt/);
});

test('session start removes state of sessions long gone', () => {
  const root = plannedRepo();
  entry(root, 'banzai:fix', '', { session_id: 'old' });
  entry(root, 'banzai:fix', '', { session_id: 'new' });
  const file = path.join(dataOf(root), 'sessions/old.json');
  const past = new Date(Date.now() - 40 * 24 * 60 * 60 * 1000);
  fs.utimesSync(file, past, past);
  hook(root, { hook_event_name: 'SessionStart', source: 'startup' });
  assert.equal(fs.existsSync(file), false);
  assert.equal(fs.existsSync(path.join(dataOf(root), 'sessions/new.json')), true);
  assert.equal(fs.existsSync(path.join(dataOf(root), 'state-key')), true);
});

test('a renamed source file is a change under both names, committed or staged', () => {
  const root = gitRepo('demo');
  entry(root, 'banzai:feature', 'demo');
  const committed = call(root, () => { git(root, 'mv', 'src/base.js', 'src/moved.js'); commit(root, 'moved'); });
  assert.match(committed.note, /approval: src\/base\.js, src\/moved\.js\./);

  const fields = { session_id: 's2' };
  entry(root, 'banzai:feature', 'demo', fields);
  const staged = call(root, () => git(root, 'mv', 'src/moved.js', 'src/again.js'), { fields });
  assert.match(staged.note, /approval: src\/again\.js, src\/moved\.js\./);
});

test('a change inside a submodule is seen, whatever Git is told to ignore there', () => {
  const lib = repo({ adopted: false });
  put(lib, 'lib.js', 'lib\n');
  for (const args of [['init', '-q'], ['add', '-A'], ['commit', '-q', '-m', 'lib']]) git(lib, ...args);
  const root = gitRepo('demo');
  git(root, '-c', 'protocol.file.allow=always', 'submodule', '--quiet', 'add', lib, 'src/vendor');
  git(root, 'commit', '-q', '-m', 'vendor');
  ['', 'submodule.src/vendor.ignore=dirty', 'diff.ignoreSubmodules=dirty', 'submodule.src/vendor.ignore=all'].forEach((setting, index) => {
    const fields = { session_id: `sub${index}` };
    if (setting) git(root, 'config', ...setting.split('='));
    entry(root, 'banzai:feature', 'demo', fields);
    const out = call(root, () => put(root, 'src/vendor/lib.js', `${index}\n`), { fields });
    assert.match(out.note, /approval: src\/vendor\./, setting || 'no setting');
  });
});
