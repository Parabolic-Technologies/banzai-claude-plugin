// The skills, the manifests and the READMEs state some facts in more than
// one place. These tests hold the copies equal, and hold the frontmatter that
// decides who can start a skill and what the reviewer may use.
import assert from 'node:assert/strict';
import fs from 'node:fs';
import { test } from 'node:test';

const ROOT = new URL('../', import.meta.url);
const COMMANDS = ['epic', 'feature', 'fix', 'gpt-review', 'plan', 'review', 'setup'];
const READMES = ['README.md', 'plugins/banzai/README.md'];

const read = (rel) => fs.readFileSync(new URL(rel, ROOT), 'utf8');
const skill = (name) => read(`plugins/banzai/skills/${name}/SKILL.md`);
const plugin = JSON.parse(read('plugins/banzai/.claude-plugin/plugin.json'));
const marketplace = JSON.parse(read('.claude-plugin/marketplace.json'));

// The lines between the two `---` that open a skill or an agent.
const frontmatter = (text) => {
  const match = /^---\n([\s\S]*?)\n---\n/.exec(text);
  assert.ok(match, 'the file opens with frontmatter');
  return match[1].split('\n');
};

test('the developer alone starts a command, and the audit is no command', () => {
  // A new skill has to be put on one side or the other.
  const names = fs.readdirSync(new URL('plugins/banzai/skills/', ROOT)).sort();
  assert.deepEqual(names, [...COMMANDS, 'audit'].sort());
  for (const name of COMMANDS) {
    assert.ok(frontmatter(skill(name)).includes('disable-model-invocation: true'), `the model can start ${name}`);
  }
  assert.ok(frontmatter(skill('audit')).includes('user-invocable: false'), 'audit is offered as a command');
});

test('a review starts the reviewer agent, which has no file-writing tool', () => {
  assert.match(skill('review'), /subagent of the type `banzai:reviewer`/);
  const agent = frontmatter(read('plugins/banzai/agents/reviewer.md'));
  assert.ok(agent.includes('name: reviewer'), 'the agent has another name');
  assert.deepEqual(agent.filter((line) => line.startsWith('tools:')), ['tools: Read, Grep, Glob, Bash']);
});

test('the manifests, setup and both READMEs name one install id', () => {
  const id = 'banzai@parabolic-plugins';
  assert.equal(`${plugin.name}@${marketplace.name}`, id);
  assert.deepEqual(marketplace.plugins.map(({ name }) => name), [plugin.name]);
  // `setup` writes the id into a project's settings.
  assert.ok(skill('setup').includes(`enabledPlugins["${id}"]`), 'setup enables another id');
  for (const [where, text] of [['setup', skill('setup')], ...READMES.map((name) => [name, read(name)])]) {
    assert.ok(text.includes(`claude plugin install ${id}`), `${where} does not install ${id}`);
    for (const [command, named] of text.matchAll(/claude plugin [a-z]+ ([\w-]+@[\w-]+)/g)) {
      assert.equal(named, id, `${where}: ${command}`);
    }
  }
});

test('the manifest, both READMEs and CI name one oldest supported Claude Code', () => {
  const oldest = /^>=(\d+\.\d+\.\d+)$/.exec(plugin.engines['claude-code'])?.[1];
  assert.ok(oldest, 'plugin.json names no oldest version');
  for (const name of READMES) {
    const named = [...read(name).matchAll(/Claude Code (\d+\.\d+\.\d+) or later/g)].map((match) => match[1]);
    assert.ok(named.length > 0, `${name} names no oldest version`);
    for (const version of named) assert.equal(version, oldest, name);
  }
  assert.ok(read('.github/workflows/ci.yml').includes(`@anthropic-ai/claude-code@${oldest}\n`), `CI does not install ${oldest}`);
});

test('the plugin carries the licence and the notice of the repository', () => {
  // An installed plugin is a copy of its own directory alone.
  for (const name of ['LICENSE', 'NOTICE']) {
    assert.ok(read(`plugins/banzai/${name}`) === read(name), `plugins/banzai/${name} differs from ${name}`);
  }
});

test('the skill text stays within its budget', () => {
  const skills = new URL('plugins/banzai/skills/', ROOT);
  const files = fs.readdirSync(skills, { recursive: true }).filter((name) => name.endsWith('.md'));
  const lines = files.reduce((sum, name) => sum + fs.readFileSync(new URL(name, skills), 'utf8').split('\n').length - 1, 0);
  // CONTRIBUTING.md: about 2,000 lines.
  assert.ok(lines <= 2050, `${lines} lines of skill text`);
});

test('both audits of a change hold the same items and the rule on a claim that something never happens', () => {
  // `review` gives its reviewer a list of its own; `gpt-review` uses the audit skill's.
  const text = (name) => skill(name).replace(/^> ?/gm, '');
  const flat = (value) => value.replace(/\s+/g, ' ');
  const rule = /^A requirement or a decision that says something never happens [\s\S]*?(?=\n\n)/m.exec(text('audit'));
  assert.ok(rule, 'audit has no such rule');
  assert.ok(flat(text('review')).includes(flat(rule[0])), 'review words the rule differently');
  // Each item of a list as [label, text]: "1. Requirements: ..." up to the next item or a blank line.
  const items = (value) => [...value.matchAll(/^ *\d\. ([A-Z][a-z]+): ([\s\S]*?)(?=\n *\d\. [A-Z]|\n\n)/gm)].map((item) => [item[1], flat(item[2])]);
  const audit = items(text('audit').split('The work is built.')[1]);
  const brief = items(text('review'));
  const labels = ['Requirements', 'Plan', 'Decisions', 'Correctness', 'Security', 'Tests', 'Report', 'Fit', 'Size'];
  assert.deepEqual(brief.map(([label]) => label), labels);
  assert.deepEqual(audit.map(([label]) => label), labels);
  // "Plan" says "as planned" or "as approved", and the audit's "Size" points at its own plan list.
  for (const [index, [label, words]] of brief.entries()) {
    if (label !== 'Plan' && label !== 'Size') assert.equal(words, audit[index][1], label);
  }
});
