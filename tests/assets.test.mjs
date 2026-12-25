// The images in assets/ name commands as text. A command that is renamed or
// removed must leave them too.
import assert from 'node:assert/strict';
import fs from 'node:fs';
import { test } from 'node:test';

const ASSETS = new URL('../assets/', import.meta.url);
const SKILLS = new URL('../plugins/banzai/skills/', import.meta.url);

const isCommand = (name) => {
  const skill = new URL(`${name}/SKILL.md`, SKILLS);
  return fs.existsSync(skill) && !/^user-invocable: false$/m.test(fs.readFileSync(skill, 'utf8'));
};

test('every command that an image names exists', () => {
  const images = fs.readdirSync(ASSETS).filter((name) => name.endsWith('.svg'));
  assert.ok(images.includes('ways-of-working.svg'));
  for (const image of images) {
    const text = fs.readFileSync(new URL(image, ASSETS), 'utf8');
    for (const [command, name] of text.matchAll(/\/banzai:([a-z-]+)/g)) {
      assert.ok(isCommand(name), `assets/${image} names ${command}, which is not a command`);
    }
  }
});
