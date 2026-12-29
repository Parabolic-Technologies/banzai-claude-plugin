// The skills, the manifests, the READMEs and docs/ state some facts in more than
// one place. These tests hold the copies equal, and hold the frontmatter that
// decides who can start a skill and what the reviewer may use.
import assert from 'node:assert/strict';
import fs from 'node:fs';
import { test } from 'node:test';

const ROOT = new URL('../', import.meta.url);
const COMMANDS = ['epic', 'feature', 'fix', 'gpt-review', 'plan', 'review', 'setup'];
const READMES = ['README.md', 'plugins/banzai/README.md'];
// The pages that repeat the install commands and the oldest version.
const INSTALL_PAGES = [...READMES, 'docs/install.md'];
const PAGES = ['README.md', 'docs/commands.md', 'docs/install.md', 'docs/limits.md', '.github/SECURITY.md'];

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

test('the developer alone starts a skill', () => {
  const names = fs.readdirSync(new URL('plugins/banzai/skills/', ROOT)).sort();
  assert.deepEqual(names, COMMANDS);
  for (const name of COMMANDS) {
    assert.ok(frontmatter(skill(name)).includes('disable-model-invocation: true'), `the model can start ${name}`);
  }
});

test('a review starts the reviewer agent, which has no file-writing tool', () => {
  assert.match(skill('review'), /subagent of the type `banzai:reviewer`/);
  const agent = frontmatter(read('plugins/banzai/agents/reviewer.md'));
  assert.ok(agent.includes('name: reviewer'), 'the agent has another name');
  assert.deepEqual(agent.filter((line) => line.startsWith('tools:')), ['tools: Read, Grep, Glob, Bash']);
});

test('the manifests, setup, both READMEs and the install page name one install id', () => {
  const id = 'banzai@parabolic-plugins';
  assert.equal(`${plugin.name}@${marketplace.name}`, id);
  assert.deepEqual(marketplace.plugins.map(({ name }) => name), [plugin.name]);
  // `setup` writes the id into a project's settings.
  assert.ok(skill('setup').includes(`enabledPlugins["${id}"]`), 'setup enables another id');
  for (const [where, text] of [['setup', skill('setup')], ...INSTALL_PAGES.map((name) => [name, read(name)])]) {
    assert.ok(text.includes(`claude plugin install ${id}`), `${where} does not install ${id}`);
    for (const [command, named] of text.matchAll(/claude plugin [a-z]+ ([\w-]+@[\w-]+)/g)) {
      assert.equal(named, id, `${where}: ${command}`);
    }
  }
});

test('the manifest, both READMEs, the install page and CI name one oldest supported Claude Code', () => {
  const oldest = /^>=(\d+\.\d+\.\d+)$/.exec(marketplace.plugins[0].engines['claude-code'])?.[1];
  assert.ok(oldest, 'marketplace.json names no oldest version');
  for (const name of INSTALL_PAGES) {
    const named = [...read(name).matchAll(/Claude Code (\d+\.\d+\.\d+) or later/g)].map((match) => match[1]);
    assert.ok(named.length > 0, `${name} names no oldest version`);
    for (const version of named) assert.equal(version, oldest, name);
  }
  assert.ok(read('.github/workflows/ci.yml').includes(`@anthropic-ai/claude-code@${oldest}\n`), `CI does not install ${oldest}`);
});

test('a link from the README or docs/ leads to a file and a heading that exist', () => {
  const anchors = (text) => [...text.matchAll(/^#+ (.*)$/gm)].map(([, title]) => title.toLowerCase().replace(/[^a-z0-9 -]/g, '').replaceAll(' ', '-'));
  for (const page of PAGES) {
    const links = [...read(page).matchAll(/\]\(([^)]+)\)|href="([^"]+)"/g)].map((match) => match[1] ?? match[2]);
    for (const link of links.filter((target) => !/^(https?|mailto):/.test(target))) {
      const [path, anchor] = link.split('#');
      const target = new URL(path, new URL(page, ROOT));
      assert.ok(fs.existsSync(target), `${page} links to ${link}`);
      if (anchor) assert.ok(anchors(fs.readFileSync(target, 'utf8')).includes(anchor), `${page} links to ${link}`);
    }
  }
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

test('one file holds the list for the audit of a change, and the briefs are made from it', () => {
  const flat = (value) => value.replace(/^> ?/gm, '').replace(/\s+/g, ' ');
  const section = /^## `change`\n([\s\S]*)/m.exec(read('plugins/banzai/skills/review/audit.md'))?.[1];
  assert.ok(section, 'audit.md has no section `change`');
  const labels = [...section.matchAll(/^\d\. ([A-Z][a-z]+): /gm)].map((match) => match[1]);
  assert.deepEqual(labels, ['Requirements', 'Plan', 'Decisions', 'Correctness', 'Security', 'Tests', 'Report', 'Fit', 'Size']);
  // `review` names the paragraph after the list by these words.
  const start = 'A requirement or a decision';
  const list = /^1\. [\s\S]*?\n\n(A requirement or a decision that says something never happens [\s\S]*?)\n\n/m.exec(section);
  assert.ok(list, 'the rule on what never happens does not follow the list');
  assert.ok(flat(skill('review')).includes(`starts "${start}"`), 'review does not name the paragraph');
  assert.ok(flat(skill('review')).includes('Put the text itself in the brief'), 'review may pass the path in place of the list');
  for (const name of ['review', 'gpt-review']) {
    const text = flat(skill(name));
    assert.match(text, /`\$\{CLAUDE_PLUGIN_ROOT\}\/skills\/review\/audit\.md`[^;]* word for word\b/, `${name} does not copy the list word for word`);
    assert.ok(text.includes('There is no work directory. Skip the items that need its documents, and name them under "Not checked"'), `${name} skips no items without a work directory`);
  }
  for (const name of ['review', 'plan']) {
    assert.ok(flat(skill(name)).includes('"The audit of a plan" in `${CLAUDE_PLUGIN_ROOT}/skills/review/audit.md`'), `${name} does not name how a plan is audited`);
  }
  // A copy, or a part of one, shares a run of twelve words with the list.
  const words = flat(list[0]).trim().split(' ');
  const runs = words.slice(11).map((_, at) => words.slice(at, at + 12).join(' '));
  const files = ['skills/', 'agents/'].flatMap((dir) => fs.readdirSync(new URL(`plugins/banzai/${dir}`, ROOT), { recursive: true }).map((name) => dir + name));
  for (const name of files) {
    if (!name.endsWith('.md') || name === 'skills/review/audit.md') continue;
    const text = flat(read(`plugins/banzai/${name}`));
    assert.deepEqual(runs.filter((run) => text.includes(run)), [], `${name} has a copy of the list`);
    for (const label of labels) assert.doesNotMatch(text, new RegExp(`\\d\\. ${label}: `), `${name} has an item of its own`);
  }
});

test('the brief of a review carries the limits and the format of a finding', () => {
  // The general subagent that stands in for the reviewer does not read reviewer.md.
  const brief = skill('review').split('\n').filter((line) => line.startsWith('>')).map((line) => line.slice(2)).join(' ');
  for (const words of ["Do not change the project's files", 'Stay inside the working copy', '`.env`', 'A finding needs all four', '`blocker`', '`major`', '`minor`']) {
    assert.ok(brief.includes(words), `the brief lacks: ${words}`);
  }
});
