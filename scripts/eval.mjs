// Runs the eval cases against the plugin. The cases stay out of the plugin's
// directory, because the plugin directory (the catalog) takes no scripts
// there. `claude plugin eval` accepts only cases inside the plugin and refuses
// a link to them, so this puts both into a temporary copy.
import { spawnSync } from 'node:child_process';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const root = fileURLToPath(new URL('../', import.meta.url));
const results = path.join(root, 'evals', 'results');
const temp = fs.mkdtempSync(path.join(os.tmpdir(), 'banzai-eval-'));
const plugin = path.join(temp, 'banzai');

fs.cpSync(path.join(root, 'plugins', 'banzai'), plugin, { recursive: true });
fs.cpSync(path.join(root, 'evals'), path.join(plugin, 'evals'), {
  recursive: true,
  filter: (source) => source !== results,
});

// Ctrl+C reaches the child too. This process stays to keep the results.
process.on('SIGINT', () => {});
// Every copy has a new path, which the host has not been told to trust.
const run = spawnSync('claude', ['plugin', 'eval', plugin, '--trust-plugin', ...process.argv.slice(2)], { stdio: 'inherit' });
if (run.error) console.error(run.error.message);

const made = path.join(plugin, 'evals', 'results');
if (fs.existsSync(made)) {
  fs.cpSync(made, results, { recursive: true });
  console.log(`Results: ${results}`);
}
fs.rmSync(temp, { recursive: true, force: true });
process.exitCode = run.status ?? 1;
