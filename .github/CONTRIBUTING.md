# Contributing

This repository is the source of the Banzai plugin for Claude Code:
[Parabolic-Technologies/banzai-claude-plugin](https://github.com/Parabolic-Technologies/banzai-claude-plugin).
The product owner is **Parabolic Technologies, Inc. ("Parabolic")**. The author
and maintainer is [Alexander Torosh](https://github.com/alexander-torosh)
([alexander@parabolic.io](mailto:alexander@parabolic.io)). Participation
follows our [Code of Conduct](CODE_OF_CONDUCT.md).

## Issues and proposals

Use [GitHub Issues](https://github.com/Parabolic-Technologies/banzai-claude-plugin/issues)
for reproducible bugs, documentation improvements, and feature proposals.
Search existing issues first. For a bug, include the Banzai version or commit,
the operating system, the Node.js and Claude Code versions, a minimal
reproduction, and expected versus actual behavior. Use synthetic data and
never attach credentials or private project material. Report vulnerabilities
privately through [SECURITY.md](SECURITY.md).

Discuss a new command, or a change to a command name, to the hook's
decisions or to the document layout, with the maintainer before you invest in
an implementation. The last three are breaking changes for projects that use
the plugin. Documentation improvements and small fixes can be proposed
directly.

## Development

The plugin has no dependencies and no build step, and the tests need no
install. The repository's one development dependency is the linter. Use
Node.js 22 or later; CI runs the tests on Node.js 22, 24 and 26.

```bash
npm test
```

```bash
npm ci
```

```bash
npm run lint
```

```bash
claude plugin validate .
```

```bash
claude plugin validate plugins/banzai
```

```bash
PLUGIN="$PWD/plugins/banzai"; cd "$(mktemp -d)" && git init && claude --plugin-dir "$PLUGIN"
```

The first command runs every test. The next two install ESLint and run it:
it fails on a source or test file past 500 lines, on a function with a
complexity over 20 and on a function longer than 50 lines, the limits
`/banzai:setup` recommends to a project, and on a file under
`plugins/banzai/` that imports anything but a `node:` module or a relative
path. The two `claude plugin validate` commands check the marketplace
manifest, the plugin's manifest and the skills. The last one starts Claude
Code with your working copy of the plugin in a new, empty Git project;
type `/banzai:setup` there to switch the hook on.

The behaviour of the commands has its own check, which CI does not run:

```bash
npm run eval
```

It runs the cases in `plugins/banzai/evals/` through `claude plugin eval`:
real Claude Code runs of the commands in a small scratch project, graded by
the files and the tool calls they leave. It needs a signed-in Claude Code,
runs on Opus, takes about 25 minutes and costs about 8 USD. Add
`-- -j 3` to run three cases at a time, in about eight minutes,
`-- --case <name>` to run one case, and `-- --model sonnet` to run on another
model: Sonnet costs about 3 USD. Keep the machine awake while it runs: a
run on a sleeping machine times out (on macOS, `caffeinate -is npm run
eval`). Run it after a change to a skill text or
to the hook's decisions, or say in the pull request that you did not.

The project keeps itself small on purpose. These limits are part of the design:

- the hook and its helper: about 800 lines of plain `.mjs`, with no dependency;
- all tests: under 30 seconds;
- all skill text: about 2,000 lines;
- one [DECISIONS.md](../DECISIONS.md) for decisions that are costly to reverse or
  not obvious: the decision, the reason and what was rejected.

A change that needs more room removes something else or explains why the limit
should move.

## Pull requests

1. Fork the repository and create a focused branch from the default branch.
2. Add or change a test for every change to the hook's behavior. Change the
   skill text, the hook's README (`plugins/banzai/hooks/README.md`) and
   `DECISIONS.md` in the same pull request when the behavior they describe
   changes.
3. Run the tests and both validations above and report their results; CI
   runs the same checks on Linux. Say what you did not check, for example a
   client or a model you could not run.
4. Describe the problem, the resulting behavior and the limits you know of.

Keep code, documentation, interface text, and commit messages in English.
Maintainers review and decide whether to merge; a submitted contribution does
not imply acceptance. The maintainer manages versions, tags, and releases, so
do not change the version as part of a contribution.

AI-assisted contributions are welcome. You remain responsible for understanding
the change, verifying it, and having the right to submit all included material.
Describe AI involvement when it helps reviewers understand the evidence or its
limits; model output is not independent verification by itself.

## Contribution licensing

Unless you explicitly state otherwise, contributions intentionally submitted
for inclusion are offered under Apache-2.0, as described in section 5 of
[LICENSE](../LICENSE). You or the applicable copyright holder retain ownership of
your contribution. No copyright assignment is required. Submit only material you
have the right to license, and identify third-party material with its source,
license, and required notices. Discuss a different license before submitting
such material; acceptance is not automatic.

No separate contributor license agreement or commit sign-off is required by
this project. These contribution rules do not impose extra restrictions on
use of the released software.
