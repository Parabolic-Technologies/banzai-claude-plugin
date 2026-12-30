// The plugin is text that Claude Code reads. It ships nothing that runs code
// on a user's machine by itself.
import assert from 'node:assert/strict';
import fs from 'node:fs';
import { test } from 'node:test';

const PLUGIN = new URL('../plugins/banzai/', import.meta.url);

test('the plugin ships no hook, server or executable', () => {
  for (const name of ['hooks', 'bin', 'monitors', '.mcp.json', '.lsp.json']) {
    assert.ok(!fs.existsSync(new URL(name, PLUGIN)), `plugins/banzai/${name} exists`);
  }
  const manifest = JSON.parse(fs.readFileSync(new URL('.claude-plugin/plugin.json', PLUGIN), 'utf8'));
  for (const key of ['hooks', 'mcpServers', 'lspServers']) assert.ok(!(key in manifest), `plugin.json declares ${key}`);
});

test('no skill or agent declares a hook', () => {
  const texts = fs.readdirSync(PLUGIN, { recursive: true }).filter((name) => /^(skills|agents)\/.*\.md$/.test(name));
  assert.ok(texts.length > 0);
  for (const name of texts) {
    const text = fs.readFileSync(new URL(name, PLUGIN), 'utf8');
    const frontmatter = /^---\n([\s\S]*?)\n---/.exec(text);
    assert.ok(!/^hooks:/m.test(frontmatter ? frontmatter[1] : ''), `${name} declares a hook`);
  }
});

// What the plugin directory (the catalog) refuses from an organization that
// is not Verified, as its validator reported on 2026-12-29.
test('the plugin holds nothing that the plugin directory refuses', () => {
  const files = fs.readdirSync(PLUGIN, { recursive: true, withFileTypes: true }).filter((entry) => entry.isFile());
  for (const { name } of files) assert.match(name, /^(LICENSE|NOTICE|.+\.(md|json|png))$/, `${name} is of another type`);
  const manifest = JSON.parse(fs.readFileSync(new URL('.claude-plugin/plugin.json', PLUGIN), 'utf8'));
  // The validator does not know these two, though Claude Code reads them.
  for (const key of ['engines', 'network']) assert.ok(!(key in manifest), `plugin.json has ${key}`);
  for (const name of fs.readdirSync(new URL('skills/', PLUGIN))) {
    const text = fs.readFileSync(new URL(`skills/${name}/SKILL.md`, PLUGIN), 'utf8');
    assert.doesNotMatch(text.split('\n---\n')[0], /^(allowed-tools|context|agent):/m, `${name} has a key the directory refuses`);
    assert.doesNotMatch(text, /\$\{?PWD\b/, `${name} reads PWD`);
  }
});
